# Finds alternative Claude CLI locations and adds them to the PATH
# Locations are added at the end of the PATH, so any previously added locations will take precedence

# Add Claude Desktop's code CLI executable to the PATH
# User-installed app
if ($(Get-Item -ErrorAction SilentlyContinue $env:APPDATA\Claude\claude-code\*\*\claude.exe).Length -gt 0) {
    $env:PATH += "$([IO.Path]::PathSeparator)$((Get-Item $env:APPDATA\Claude\claude-code\*\*\claude.exe | Sort-Object -Descending VersionInfo -Top 1).Directory)"
}
# Global-installed app
if ($(Get-Item -ErrorAction SilentlyContinue $env:LOCALAPPDATA\Claude-Data\claude_*\claude-code\*\*\claude.exe).Length -gt 0) {
    $env:PATH += "$([IO.Path]::PathSeparator)$((Get-Item $env:LOCALAPPDATA\Claude-Data\claude_*\claude-code\*\*\claude.exe | Sort-Object -Descending VersionInfo -Top 1).Directory)"
}

# Add VSCode's Claude extension's executable to the PATH
if ($(Get-Item -ErrorAction SilentlyContinue $env:USERPROFILE\.vscode\extensions\anthropic.claude-code*\resources\native-binary\claude.exe).Length -gt 0) {
    $env:PATH += "$([IO.Path]::PathSeparator)$((Get-Item $env:USERPROFILE\.vscode\extensions\anthropic.claude-code*\resources\native-binary\claude.exe|Sort-Object -Descending VersionInfo -Top 1).Directory)"
}
