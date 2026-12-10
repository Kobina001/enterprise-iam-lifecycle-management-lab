
# ============================================================
# Enterprise IAM Lab - Active Directory Audit
# Domain: asap.corp.com
# Purpose: Collect AD evidence for IAM audit and GitHub project
# ============================================================

Import-Module ActiveDirectory -ErrorAction Stop

$ErrorActionPreference = "Continue"

# -----------------------------
# CONFIGURATION
# -----------------------------

$Domain = Get-ADDomain
$DomainDN = $Domain.DistinguishedName

$OutputRoot = Join-Path (Split-Path -Parent $PSScriptRoot) "reports\AD-Evidence"
$RunFolder = Join-Path $OutputRoot (Get-Date -Format "yyyyMMdd-HHmmss")

New-Item -ItemType Directory -Path $RunFolder -Force | Out-Null

$GeneratedAt = Get-Date

Write-Host "`nStarting Active Directory IAM audit..." -ForegroundColor Cyan
Write-Host "Domain: $($Domain.DNSRoot)"
Write-Host "Output: $RunFolder"

# -----------------------------
# CSV EXPORT FUNCTION
# -----------------------------

function Export-Report {
    param(
        [object[]]$Rows,
        [string]$FileName,
        [string[]]$Headers
    )

    $Path = Join-Path $RunFolder $FileName

    if ($Rows -and $Rows.Count -gt 0) {
        $Rows | Export-Csv -Path $Path -NoTypeInformation -Encoding UTF8
    }
    else {
        Set-Content -Path $Path -Value ($Headers -join ",") -Encoding UTF8
    }

    Write-Host "Created: $FileName" -ForegroundColor Green
}

# -----------------------------
# 1. ALL AD USERS
# -----------------------------

Write-Host "`nCollecting all AD users..."

$ADUsers = @(
    Get-ADUser -Filter * -Properties `
        whenCreated,
        Enabled,
        LastLogonDate,
        Department,
        Title,
        Mail,
        GivenName,
        Surname,
        PasswordLastSet,
        PasswordNeverExpires,
        PasswordNotRequired,
        PasswordExpired,
        AccountExpirationDate,
        Description,
        DistinguishedName,
        PrimaryGroupID
)

$UserInventory = foreach ($User in $ADUsers) {

    [PSCustomObject]@{
        Username              = $User.SamAccountName
        FirstName             = $User.GivenName
        LastName              = $User.Surname
        DisplayName           = $User.Name
        Email                 = $User.Mail
        Department            = $User.Department
        JobTitle              = $User.Title
        AccountCreated        = $User.whenCreated
        AccountStatus         = if ($User.Enabled) { "Enabled" } else { "Disabled" }
        LastLogonDate         = $User.LastLogonDate
        PasswordLastSet       = $User.PasswordLastSet
        PasswordNeverExpires  = $User.PasswordNeverExpires
        PasswordNotRequired   = $User.PasswordNotRequired
        PasswordExpired       = $User.PasswordExpired
        AccountExpirationDate = $User.AccountExpirationDate
        Description           = $User.Description
        PrimaryGroupID        = $User.PrimaryGroupID
        OrganizationalUnit    = $User.DistinguishedName
    }
}

Export-Report $UserInventory `
    "01-AD-User-Inventory.csv" `
    @("Username","FirstName","LastName","DisplayName","Email","Department","JobTitle","AccountCreated","AccountStatus","LastLogonDate","PasswordLastSet","PasswordNeverExpires","PasswordNotRequired","PasswordExpired","AccountExpirationDate","Description","PrimaryGroupID","OrganizationalUnit")

# -----------------------------
# 2. SERVICE ACCOUNT INVENTORY
# -----------------------------

Write-Host "`nCollecting service accounts..."

$ServiceOU = "OU=ServiceAccounts,$DomainDN"

$ServiceUsers = @(
    $ADUsers | Where-Object {
        $_.DistinguishedName -like "*$ServiceOU" -or
        $_.SamAccountName -like "svc_*"
    }
)

$ServiceInventory = foreach ($User in $ServiceUsers) {

    $Groups = @(
        Get-ADPrincipalGroupMembership -Identity $User -ErrorAction SilentlyContinue |
        Select-Object -ExpandProperty Name
    )

    [PSCustomObject]@{
        Username             = $User.SamAccountName
        Description          = $User.Description
        AccountCreated       = $User.whenCreated
        AccountStatus        = if ($User.Enabled) { "Enabled" } else { "Disabled" }
        PasswordLastSet      = $User.PasswordLastSet
        PasswordNeverExpires = $User.PasswordNeverExpires
        LastLogonDate        = $User.LastLogonDate
        GroupMemberships     = $Groups -join "; "
        DistinguishedName    = $User.DistinguishedName
    }
}

Export-Report $ServiceInventory `
    "02-AD-Service-Account-Inventory.csv" `
    @("Username","Description","AccountCreated","AccountStatus","PasswordLastSet","PasswordNeverExpires","LastLogonDate","GroupMemberships","DistinguishedName")

# -----------------------------
# 3. AD GROUP INVENTORY
# -----------------------------

Write-Host "`nCollecting AD groups..."

$ADGroups = @(Get-ADGroup -Filter * -Properties Description,GroupScope,GroupCategory,whenCreated,DistinguishedName)

$GroupInventory = foreach ($Group in $ADGroups) {

    [PSCustomObject]@{
        GroupName        = $Group.Name
        GroupCategory    = $Group.GroupCategory
        GroupScope       = $Group.GroupScope
        Description      = $Group.Description
        Created          = $Group.whenCreated
        DistinguishedName = $Group.DistinguishedName
    }
}

Export-Report $GroupInventory `
    "03-AD-Group-Inventory.csv" `
    @("GroupName","GroupCategory","GroupScope","Description","Created","DistinguishedName")

# -----------------------------
# 4. ALL DIRECT GROUP MEMBERSHIPS
# -----------------------------

Write-Host "`nCollecting group memberships..."

$MembershipRecords = @()

foreach ($Group in $ADGroups) {

    $Members = @(
        Get-ADGroupMember -Identity $Group -ErrorAction SilentlyContinue
    )

    foreach ($Member in $Members) {

        $MembershipRecords += [PSCustomObject]@{
            GroupName        = $Group.Name
            MemberName       = $Member.Name
            MemberUsername   = $Member.SamAccountName
            MemberType       = $Member.objectClass
            MemberDN         = $Member.DistinguishedName
        }
    }
}

Export-Report $MembershipRecords `
    "04-AD-Group-Membership.csv" `
    @("GroupName","MemberName","MemberUsername","MemberType","MemberDN")

# -----------------------------
# 5. PRIVILEGED GROUP MEMBERSHIP
# -----------------------------

Write-Host "`nChecking privileged groups..."

$PrivilegedGroups = @(
    "Domain Admins",
    "Enterprise Admins",
    "Schema Admins",
    "Account Operators",
    "Backup Operators",
    "Server Operators",
    "Group Policy Creator Owners",
    "S-1-5-32-544"
)

$PrivilegedRecords = @()

foreach ($GroupName in $PrivilegedGroups) {

    try {
        $Group = Get-ADGroup -Identity $GroupName -ErrorAction Stop

        $Members = @(
            Get-ADGroupMember -Identity $Group -Recursive -ErrorAction SilentlyContinue
        )

        foreach ($Member in $Members) {

            $PrivilegedRecords += [PSCustomObject]@{
                PrivilegedGroup = $Group.Name
                MemberName      = $Member.Name
                MemberUsername  = $Member.SamAccountName
                MemberType      = $Member.objectClass
                MemberDN        = $Member.DistinguishedName
            }
        }
    }
    catch {
        Write-Host "Could not inspect group: $GroupName" -ForegroundColor Yellow
    }
}

Export-Report $PrivilegedRecords `
    "05-AD-Privileged-Group-Membership.csv" `
    @("PrivilegedGroup","MemberName","MemberUsername","MemberType","MemberDN")

# -----------------------------
# 6. DISABLED ACCOUNTS
# -----------------------------

Write-Host "`nIdentifying disabled accounts..."

$DisabledAccounts = @(
    $ADUsers |
    Where-Object { $_.Enabled -eq $false } |
    Select-Object SamAccountName,Name,Department,whenCreated,LastLogonDate,DistinguishedName
)

Export-Report $DisabledAccounts `
    "06-AD-Disabled-Accounts.csv" `
    @("SamAccountName","Name","Department","whenCreated","LastLogonDate","DistinguishedName")

# -----------------------------
# 7. INACTIVE ACCOUNTS (90 DAYS)
# -----------------------------

Write-Host "`nIdentifying inactive accounts..."

$CutoffDate = (Get-Date).AddDays(-90)

$InactiveAccounts = @(
    $ADUsers |
    Where-Object {
        $_.Enabled -eq $true -and
        (
            !$_.LastLogonDate -or
            $_.LastLogonDate -lt $CutoffDate
        )
    } |
    ForEach-Object {

        [PSCustomObject]@{
            Username           = $_.SamAccountName
            Name               = $_.Name
            Department         = $_.Department
            LastLogonDate      = $_.LastLogonDate
            InactivityCategory = if ($_.LastLogonDate) { "No logon in 90+ days" } else { "No recorded LastLogonDate" }
            AccountCreated     = $_.whenCreated
            DistinguishedName  = $_.DistinguishedName
        }
    }
)

Export-Report $InactiveAccounts `
    "07-AD-Inactive-Accounts-90-Days.csv" `
    @("Username","Name","Department","LastLogonDate","InactivityCategory","AccountCreated","DistinguishedName")

# -----------------------------
# 8. MISSING USER ATTRIBUTES
# -----------------------------

Write-Host "`nChecking missing attributes..."

$MissingAttributes = @(
    $ADUsers |
    Where-Object {
        $_.DistinguishedName -like "*OU=EnterpriseUsers,*"
    } |
    ForEach-Object {

        $Missing = @()

        if ([string]::IsNullOrWhiteSpace($_.Department)) { $Missing += "Department" }
        if ([string]::IsNullOrWhiteSpace($_.Mail))       { $Missing += "Email" }
        if ([string]::IsNullOrWhiteSpace($_.GivenName))  { $Missing += "FirstName" }
        if ([string]::IsNullOrWhiteSpace($_.Surname))    { $Missing += "LastName" }
        if ([string]::IsNullOrWhiteSpace($_.Title))      { $Missing += "JobTitle" }

        if ($Missing.Count -gt 0) {
            [PSCustomObject]@{
                Username          = $_.SamAccountName
                Name              = $_.Name
                Department        = $_.Department
                MissingAttributes = $Missing -join "; "
                AccountStatus     = if ($_.Enabled) { "Enabled" } else { "Disabled" }
            }
        }
    }
)

Export-Report $MissingAttributes `
    "08-AD-Missing-Attributes.csv" `
    @("Username","Name","Department","MissingAttributes","AccountStatus")

# -----------------------------
# 9. ORGANIZATIONAL UNIT INVENTORY
# -----------------------------

Write-Host "`nCollecting organizational units..."

$OUs = @(Get-ADOrganizationalUnit -Filter * -Properties Description,whenCreated)

$OUInventory = foreach ($OU in $OUs) {

    [PSCustomObject]@{
        OUName             = $OU.Name
        Description        = $OU.Description
        Created            = $OU.whenCreated
        DistinguishedName  = $OU.DistinguishedName
    }
}

Export-Report $OUInventory `
    "09-AD-OU-Inventory.csv" `
    @("OUName","Description","Created","DistinguishedName")

# -----------------------------
# 10. DOMAIN PASSWORD POLICY
# -----------------------------

Write-Host "`nCollecting domain password policy..."

$PasswordPolicy = Get-ADDefaultDomainPasswordPolicy

$PasswordPolicyReport = @(
    [PSCustomObject]@{
        Domain                  = $Domain.DNSRoot
        MinimumPasswordLength   = $PasswordPolicy.MinPasswordLength
        PasswordHistoryCount    = $PasswordPolicy.PasswordHistoryCount
        ComplexityEnabled        = $PasswordPolicy.ComplexityEnabled
        MaximumPasswordAge      = $PasswordPolicy.MaxPasswordAge
        MinimumPasswordAge      = $PasswordPolicy.MinPasswordAge
        LockoutThreshold        = $PasswordPolicy.LockoutThreshold
        LockoutDuration         = $PasswordPolicy.LockoutDuration
        LockoutObservationWindow = $PasswordPolicy.LockoutObservationWindow
        ReversibleEncryption    = $PasswordPolicy.ReversibleEncryptionEnabled
    }
)

Export-Report $PasswordPolicyReport `
    "10-AD-Domain-Password-Policy.csv" `
    @("Domain","MinimumPasswordLength","PasswordHistoryCount","ComplexityEnabled","MaximumPasswordAge","MinimumPasswordAge","LockoutThreshold","LockoutDuration","LockoutObservationWindow","ReversibleEncryption")

# -----------------------------
# 11. FINE-GRAINED PASSWORD POLICIES
# -----------------------------

Write-Host "`nChecking fine-grained password policies..."

$FineGrainedPolicies = @()

try {
    $FineGrainedPolicies = @(
        Get-ADFineGrainedPasswordPolicy -Filter * |
        Select-Object Name,Precedence,MinPasswordLength,PasswordHistoryCount,ComplexityEnabled,MaxPasswordAge,MinPasswordAge,LockoutThreshold,LockoutDuration
    )
}
catch {
    Write-Host "Fine-grained policy query unavailable." -ForegroundColor Yellow
}

Export-Report $FineGrainedPolicies `
    "11-AD-Fine-Grained-Password-Policies.csv" `
    @("Name","Precedence","MinPasswordLength","PasswordHistoryCount","ComplexityEnabled","MaxPasswordAge","MinPasswordAge","LockoutThreshold","LockoutDuration")

# -----------------------------
# 12. GROUP POLICY OBJECT INVENTORY
# -----------------------------

Write-Host "`nChecking Group Policy Objects..."

$GPOInventory = @()

if (Get-Command Get-GPO -ErrorAction SilentlyContinue) {

    try {
        Import-Module GroupPolicy -ErrorAction Stop

        $GPOInventory = @(
            Get-GPO -All |
            Select-Object DisplayName,Id,GpoStatus,CreationTime,ModificationTime,Description
        )
    }
    catch {
        Write-Host "Could not collect GPO inventory." -ForegroundColor Yellow
    }
}
else {
    Write-Host "GroupPolicy module unavailable; GPO inventory skipped." -ForegroundColor Yellow
}

Export-Report $GPOInventory `
    "12-AD-GPO-Inventory.csv" `
    @("DisplayName","Id","GpoStatus","CreationTime","ModificationTime","Description")

# -----------------------------
# 13. AUDIT SUMMARY
# -----------------------------

Write-Host "`nGenerating audit summary..."

$Summary = @(
    [PSCustomObject]@{
        AuditDate              = $GeneratedAt
        Domain                 = $Domain.DNSRoot
        TotalADUsers           = $ADUsers.Count
        EnabledUsers           = @($ADUsers | Where-Object Enabled).Count
        DisabledUsers          = @($ADUsers | Where-Object { !$_.Enabled }).Count
        ServiceAccounts        = $ServiceUsers.Count
        TotalADGroups          = $ADGroups.Count
        TotalGroupMemberships  = $MembershipRecords.Count
        PrivilegedMemberships  = $PrivilegedRecords.Count
        InactiveAccounts       = $InactiveAccounts.Count
        MissingAttributeUsers  = $MissingAttributes.Count
        OrganizationalUnits    = $OUs.Count
        GPOs                   = $GPOInventory.Count
        FineGrainedPolicies    = $FineGrainedPolicies.Count
    }
)

Export-Report $Summary `
    "13-AD-Audit-Summary.csv" `
    @("AuditDate","Domain","TotalADUsers","EnabledUsers","DisabledUsers","ServiceAccounts","TotalADGroups","TotalGroupMemberships","PrivilegedMemberships","InactiveAccounts","MissingAttributeUsers","OrganizationalUnits","GPOs","FineGrainedPolicies")

# -----------------------------
# COMPLETION
# -----------------------------

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "ACTIVE DIRECTORY AUDIT COMPLETED" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan

Write-Host "Reports saved to:"
Write-Host $RunFolder -ForegroundColor Yellow

Write-Host "`nReview the CSV reports before adding them to GitHub."