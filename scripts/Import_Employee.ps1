$EmployeeUsernames = @(
    "ama.mensah",
    "kofi.asare",
    "kwame.boateng",
    "yaa.appiah",
    "kojo.owusu",
    "abena.frimpong",
    "esi.darko",
    "nana.osei",
    "akua.addo",
    "kwaku.antwi",
    "akosua.owusu",
    "adwoa.asante",
    "efua.nyarko",
    "mabel.quartey",
    "sena.arthur"
)

foreach ($Username in $EmployeeUsernames) {

    $User = Get-ADUser -Identity $Username -ErrorAction SilentlyContinue

    if ($User) {
        Add-ADGroupMember `
            -Identity "GG_JumpCloud_ADI_Import" `
            -Members $User `
            -ErrorAction Stop

        Write-Host "$Username added to JumpCloud import scope." -ForegroundColor Green
    }
    else {
        Write-Host "$Username does not exist. Skipping." -ForegroundColor Yellow
    }
}