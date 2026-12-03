# Source Microsoft.PowerShell_profile.ps1 when running in VSCode
if (Test-Path -Path (Join-Path $PSScriptRoot Microsoft.PowerShell_profile.ps1)) {
    . (Join-Path $PSScriptRoot Microsoft.PowerShell_profile.ps1)
}
