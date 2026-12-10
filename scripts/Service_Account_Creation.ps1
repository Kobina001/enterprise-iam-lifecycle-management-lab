$ServiceAccounts = @(
    @{
        Username = "svc_jc_adsync"
        DisplayName = "JumpCloud AD Integration Service"
        Owner = "IT Operations"
        Purpose = "JumpCloud Active Directory Integration"
    },
    @{
        Username = "svc_app01"
        DisplayName = "Application Service Account 01"
        Owner = "Application Support"
        Purpose = "Enterprise application service identity"
    },
    @{
        Username = "svc_backup01"
        DisplayName = "Backup Service Account 01"
        Owner = "Infrastructure and Backup Team"
        Purpose = "Enterprise backup service identity"
    }
)

foreach ($Account in $ServiceAccounts) {

    $Username = $Account.Username

    Write-Host ""
    Write-Host "Processing $Username" -ForegroundColor Cyan

    # Do not overwrite an existing account.
    if (Get-ADUser -Identity $Username -ErrorAction SilentlyContinue) {
        Write-Host "$Username already exists. Skipping creation." -ForegroundColor Yellow
        continue
    }

    # Request a unique password for this account.
    $Password = Read-Host `
        -Prompt "Enter a unique initial password for $Username" `
        -AsSecureString

    if ($Password.Length -lt 1) {
        Write-Host "Empty password supplied. Account not created." -ForegroundColor Red
        continue
    }

    $Description = "Owner: $($Account.Owner) | Purpose: $($Account.Purpose) | Managed service identity"

    try {

        New-ADUser `
            -Name $Account.DisplayName `
            -DisplayName $Account.DisplayName `
            -SamAccountName $Username `
            -UserPrincipalName "$Username@asap.corp.com" `
            -Path $ServiceOU `
            -Description $Description `
            -AccountPassword $Password `
            -Enabled $true `
            -ChangePasswordAtLogon $false `
            -PasswordNeverExpires $false `
            -CannotChangePassword $false `
            -ErrorAction Stop

        Add-ADGroupMember `
            -Identity "GRP_ServiceAccounts" `
            -Members $Username `
            -ErrorAction Stop

        Write-Host "$Username created and classified successfully." -ForegroundColor Green

    }
    catch {
        Write-Host "Error processing $Username : $($_.Exception.Message)" -ForegroundColor Red
    }
}