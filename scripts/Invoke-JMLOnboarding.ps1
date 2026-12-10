
<#
.SYNOPSIS
    Automates employee onboarding in Active Directory.

.DESCRIPTION
    Imports employee records from CSV, validates the records,
    checks existing usernames and email addresses, creates
    AD accounts, assigns department security groups, and logs
    onboarding results.

.AUTHOR
    Enterprise IAM Lifecycle Lab

.DOMAIN
    asap.corp.com
#>

[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [string]$CsvPath = "C:\Enterprise-IAM-Lab\data\hr_newhires_sample.csv",

    [string]$LogPath = "C:\Enterprise-IAM-Lab\logs\onboarding-log.csv"
)

$ErrorActionPreference = "Stop"

# ------------------------------------------------------------
# 1. LOAD ACTIVE DIRECTORY MODULE
# ------------------------------------------------------------

try {
    Import-Module ActiveDirectory -ErrorAction Stop
    $Domain = Get-ADDomain -ErrorAction Stop
}
catch {
    throw "Unable to load Active Directory module or discover domain. $($_.Exception.Message)"
}

$DomainDN = $Domain.DistinguishedName
$DomainDNS = $Domain.DNSRoot

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host " ENTERPRISE IAM - EMPLOYEE ONBOARDING" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Domain: $DomainDNS"
Write-Host ""

# ------------------------------------------------------------
# 2. CONFIGURE DEPARTMENT MAPPINGS
# ------------------------------------------------------------

$DepartmentMap = @{
    "IT" = @{
        OU = "OU=IT,OU=EnterpriseUsers,$DomainDN"
        Group = "GRP_IT_Users"
    }

    "Finance" = @{
        OU = "OU=Finance,OU=EnterpriseUsers,$DomainDN"
        Group = "GRP_Finance_Users"
    }

    "HR" = @{
        OU = "OU=HR,OU=EnterpriseUsers,$DomainDN"
        Group = "GRP_HR_Staff"
    }
}

# ------------------------------------------------------------
# 3. INITIALIZE LOGGING
# ------------------------------------------------------------

$LogDirectory = Split-Path -Path $LogPath -Parent

if (-not (Test-Path $LogDirectory)) {
    New-Item -ItemType Directory -Path $LogDirectory -Force |
        Out-Null
}

function Write-OnboardingLog {
    param(
        [string]$Username,
        [string]$Email,
        [string]$Department,
        [string]$Status,
        [string]$Details
    )

    $LogEntry = [PSCustomObject]@{
        Timestamp  = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
        Username   = $Username
        Email      = $Email
        Department = $Department
        Status     = $Status
        Details    = $Details
    }

    $LogEntry |
        Export-Csv -Path $LogPath -NoTypeInformation -Append -Encoding UTF8
}

# ------------------------------------------------------------
# 4. VERIFY CSV FILE
# ------------------------------------------------------------

if (-not (Test-Path $CsvPath)) {
    throw "CSV file not found: $CsvPath"
}

$RequiredColumns = @(
    "FirstName",
    "LastName",
    "Department",
    "Email"
)

$Employees = @(Import-Csv -Path $CsvPath)

if ($Employees.Count -eq 0) {
    throw "The CSV file contains no employee records."
}

$ActualColumns = @($Employees[0].PSObject.Properties.Name)

foreach ($Column in $RequiredColumns) {
    if ($Column -notin $ActualColumns) {
        throw "Required CSV column is missing: $Column"
    }
}

Write-Host "Imported $($Employees.Count) employee records." -ForegroundColor Green

# ------------------------------------------------------------
# 5. LOAD EXISTING AD USERS
# ------------------------------------------------------------

$ExistingUsers = @(
    Get-ADUser -Filter * -Properties mail, SamAccountName
)

$ExistingUsernames = @(
    $ExistingUsers |
        ForEach-Object { $_.SamAccountName.ToLowerInvariant() }
)

$ExistingEmails = @(
    $ExistingUsers |
        Where-Object { -not [string]::IsNullOrWhiteSpace($_.mail) } |
        ForEach-Object { $_.mail.Trim().ToLowerInvariant() }
)

# ------------------------------------------------------------
# 6. VERIFY REQUIRED OUs AND GROUPS
# ------------------------------------------------------------

foreach ($Department in $DepartmentMap.Keys) {

    $TargetOU = $DepartmentMap[$Department].OU
    $TargetGroup = $DepartmentMap[$Department].Group

    if (-not (Get-ADOrganizationalUnit -Identity $TargetOU -ErrorAction SilentlyContinue)) {
        throw "Required OU does not exist: $TargetOU"
    }

    if (-not (Get-ADGroup -Identity $TargetGroup -ErrorAction SilentlyContinue)) {
        throw "Required security group does not exist: $TargetGroup"
    }
}

Write-Host "Department OUs and security groups verified." -ForegroundColor Green

# ------------------------------------------------------------
# 7. VALIDATE EMPLOYEE RECORDS
# ------------------------------------------------------------

$ValidatedEmployees = @()

$CsvUsernames = @{}
$CsvEmails = @{}

foreach ($Employee in $Employees) {

    $FirstName = ([string]$Employee.FirstName).Trim()
    $LastName = ([string]$Employee.LastName).Trim()
    $Department = ([string]$Employee.Department).Trim()
    $Email = ([string]$Employee.Email).Trim().ToLowerInvariant()

    $Errors = @()

    if ([string]::IsNullOrWhiteSpace($FirstName)) {
        $Errors += "FirstName is required"
    }

    if ([string]::IsNullOrWhiteSpace($LastName)) {
        $Errors += "LastName is required"
    }

    if ([string]::IsNullOrWhiteSpace($Department)) {
        $Errors += "Department is required"
    }

    if ([string]::IsNullOrWhiteSpace($Email)) {
        $Errors += "Email is required"
    }

    if ($Department -notin $DepartmentMap.Keys) {
        $Errors += "Invalid department: $Department"
    }

    if (-not [string]::IsNullOrWhiteSpace($FirstName) -and
        $FirstName -notmatch '^[a-zA-Z][a-zA-Z .''-]*$') {
        $Errors += "Invalid FirstName format"
    }

    if (-not [string]::IsNullOrWhiteSpace($LastName) -and
        $LastName -notmatch '^[a-zA-Z][a-zA-Z .''-]*$') {
        $Errors += "Invalid LastName format"
    }

    if (-not [string]::IsNullOrWhiteSpace($Email)) {
        try {
            $ParsedEmail = [System.Net.Mail.MailAddress]::new($Email)

            if ($ParsedEmail.Address -ne $Email) {
                $Errors += "Invalid email address"
            }
        }
        catch {
            $Errors += "Invalid email address"
        }
    }

    $Username = $null

    if (-not [string]::IsNullOrWhiteSpace($FirstName) -and
        -not [string]::IsNullOrWhiteSpace($LastName)) {

        $Username = (
            ($FirstName -replace '[^a-zA-Z0-9]', '') +
            "." +
            ($LastName -replace '[^a-zA-Z0-9]', '')
        ).ToLowerInvariant()

        if ($Username.Length -gt 20) {
            $Errors += "Generated username exceeds the 20-character sAMAccountName limit"
        }

        if ($Username -notmatch '^[a-z0-9][a-z0-9._-]*$') {
            $Errors += "Generated username contains invalid characters"
        }
    }

    if ($Username) {

        if ($ExistingUsernames -contains $Username) {
            $Errors += "Username already exists in Active Directory"
        }

        if ($CsvUsernames.ContainsKey($Username)) {
            $Errors += "Duplicate username in CSV"
        }
        else {
            $CsvUsernames[$Username] = $true
        }
    }

    if ($Email) {

        if ($ExistingEmails -contains $Email) {
            $Errors += "Email address already exists in Active Directory"
        }

        if ($CsvEmails.ContainsKey($Email)) {
            $Errors += "Duplicate email address in CSV"
        }
        else {
            $CsvEmails[$Email] = $true
        }
    }

    if ($Errors.Count -gt 0) {

        $Reason = $Errors -join "; "

        Write-Host "VALIDATION FAILED: $Username - $Reason" -ForegroundColor Red

        Write-OnboardingLog `
            -Username $Username `
            -Email $Email `
            -Department $Department `
            -Status "VALIDATION_FAILED" `
            -Details $Reason

        continue
    }

    $ValidatedEmployees += [PSCustomObject]@{
        FirstName = $FirstName
        LastName = $LastName
        Department = $Department
        Email = $Email
        Username = $Username
    }
}

Write-Host ""
Write-Host "Validation completed." -ForegroundColor Cyan
Write-Host "Valid employees: $($ValidatedEmployees.Count)" -ForegroundColor Green
Write-Host "Rejected employees: $($Employees.Count - $ValidatedEmployees.Count)" -ForegroundColor Yellow

if ($ValidatedEmployees.Count -eq 0) {
    Write-Host "No valid employees available for onboarding." -ForegroundColor Red
    return
}

# ------------------------------------------------------------
# 8. CREATE ACTIVE DIRECTORY ACCOUNTS
# ------------------------------------------------------------

$Successful = 0
$Failed = 0
$WhatIfCount = 0

foreach ($Employee in $ValidatedEmployees) {

    $Username = $Employee.Username
    $FirstName = $Employee.FirstName
    $LastName = $Employee.LastName
    $Department = $Employee.Department
    $Email = $Employee.Email

    $TargetOU = $DepartmentMap[$Department].OU
    $TargetGroup = $DepartmentMap[$Department].Group

    $UserPrincipalName = "$Username@$DomainDNS"

    Write-Host ""
    Write-Host "Processing: $FirstName $LastName ($Username)" -ForegroundColor Cyan

    try {

        if ($PSCmdlet.ShouldProcess(
            $Username,
            "Create AD user and add to $TargetGroup"
        )) {

            Write-Host "Enter an initial password for $Username." -ForegroundColor Yellow

            $InitialPassword = Read-Host `
                -Prompt "Initial password" `
                -AsSecureString

            if ($InitialPassword.Length -lt 1) {
                throw "An empty initial password was supplied."
            }

            # Create AD account

            New-ADUser `
                -Name "$FirstName $LastName" `
                -GivenName $FirstName `
                -Surname $LastName `
                -DisplayName "$FirstName $LastName" `
                -SamAccountName $Username `
                -UserPrincipalName $UserPrincipalName `
                -EmailAddress $Email `
                -Department $Department `
                -Path $TargetOU `
                -AccountPassword $InitialPassword `
                -Enabled $true `
                -ChangePasswordAtLogon $true `
                -Description "Employee account | Department: $Department" `
                -ErrorAction Stop

            Write-Host "Account created successfully." -ForegroundColor Green

            # Add employee to department security group

            Add-ADGroupMember `
                -Identity $TargetGroup `
                -Members $Username `
                -ErrorAction Stop

            Write-Host "Added to security group: $TargetGroup" -ForegroundColor Green

            Write-OnboardingLog `
                -Username $Username `
                -Email $Email `
                -Department $Department `
                -Status "SUCCESS" `
                -Details "Account created and added to $TargetGroup"

            $Successful++
        }
        else {
            Write-Host "WhatIf: No changes made for $Username." -ForegroundColor Yellow

            Write-OnboardingLog `
                -Username $Username `
                -Email $Email `
                -Department $Department `
                -Status "WHATIF" `
                -Details "Creation and group assignment previewed; no changes made"

            $WhatIfCount++
        }
    }
    catch {

        $ErrorMessage = $_.Exception.Message

        Write-Host "ONBOARDING FAILED: $Username" -ForegroundColor Red
        Write-Host $ErrorMessage -ForegroundColor Red

        Write-OnboardingLog `
            -Username $Username `
            -Email $Email `
            -Department $Department `
            -Status "FAILED" `
            -Details $ErrorMessage

        $Failed++
    }
}

# ------------------------------------------------------------
# 9. FINAL SUMMARY
# ------------------------------------------------------------

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host " ONBOARDING SUMMARY" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

Write-Host "CSV records:          $($Employees.Count)"
Write-Host "Validated records:    $($ValidatedEmployees.Count)"
Write-Host "Successful:           $Successful" -ForegroundColor Green
Write-Host "Failed:               $Failed" -ForegroundColor Red
Write-Host "WhatIf previews:      $WhatIfCount"
Write-Host ""
Write-Host "Log file: $LogPath"
Write-Host "========================================" -ForegroundColor Cyan
