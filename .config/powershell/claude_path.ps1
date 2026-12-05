# Finds alternative Claude CLI locations and adds them to the PATH
# Locations are added at the end of the PATH, so any previously added locations will take precedence

# Load the Add-PathEntry function
. (Join-Path $PSScriptRoot Add-PathEntry.ps1)

# Check for older version of PowerShell that doesn't support Sort-Object -Top
if ($PSVersionTable.PSVersion -lt [version]'6.0.0') {
    # Support older Windows Powershell
    function Add-LatestClaudePathEntry($p) {
        if ($(Get-Item -ErrorAction SilentlyContinue $p).Length -gt 0) {
            Add-PathEntry((Get-Item $p | Sort-Object -Descending { [version]$_.VersionInfo.FileVersion } | Select-Object -First 1).Directory)
        }
    }
} else {
    # Support modern Powershell (7+)
    function Add-LatestClaudePathEntry($p) {
        if ($(Get-Item -ErrorAction SilentlyContinue $p).Length -gt 0) {
            Add-PathEntry((Get-Item $p | Sort-Object -Descending { [version]$_.VersionInfo.FileVersion } -Top 1).Directory)
        }
    }
}

# Add Claude Desktop's code CLI executable to the PATH
# User-installed app
Add-LatestClaudePathEntry(Join-Path (Join-Path (Join-Path (Join-Path (Join-Path $env:APPDATA Claude) claude-code) *) *) claude.exe)
# Global-installed app
Add-LatestClaudePathEntry(Join-Path (Join-Path (Join-Path (Join-Path (Join-Path (Join-Path $env:LOCALAPPDATA Claude-Data) claude_*) claude-code) *) *) claude.exe)

# Add VSCode's Claude extension's executable to the PATH
Add-LatestClaudePathEntry(Join-Path (Join-Path (Join-Path (Join-Path (Join-Path (Join-Path $env:USERPROFILE .vscode) extensions) anthropic.claude-code*) resources) native-binary) claude.exe)
