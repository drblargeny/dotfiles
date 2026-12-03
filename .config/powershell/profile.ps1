## Map PSDrives to other registry hives
## But only when a Registry provider exists
if (!(Test-Path HKCR:) -and (Get-PSProvider Registry -ErrorAction Ignore)) {
    $null = New-PSDrive -Name HKCR -PSProvider Registry -Root HKEY_CLASSES_ROOT
    $null = New-PSDrive -Name HKU -PSProvider Registry -Root HKEY_USERS
}

# Cache if the user is running as an admin in $isAdminRole
if ($true -eq $isWindows) {
  $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
  $principal = [Security.Principal.WindowsPrincipal] $identity
  $adminRole = [Security.Principal.WindowsBuiltInRole]::Administrator
  $isAdminRole = $principal.IsInRole($adminRole)
} else {
  $isAdminRole = (id -u) -eq 0
}
## Customize the prompt
function prompt {
    $prefix = $PSStyle.Foreground.BrightBlue + ([DateTime]::Now).toString("s")
    if (Test-Path Variable:/PSDebugContext) { 
        $prefix = "[DBG]: ${prefix}"
    }
    $jobs = $PSStyle.Foreground.Red + @(Get-Job | Where-Object { $_.State -ne 'Completed' -and $_.State -ne 'Failed' }).Count
    $username = [Environment]::UserName + '@' + [Environment]::MachineName + $PSStyle.Reset
    if ([Environment]::UserDomainName -ne [Environment]::MachineName) {
        $username = [Environment]::UserDomainName + "+${username}"
    }
    if ($isAdminRole) {
        $prefix = $PSStyle.Foreground.Red + "[ADMIN]:${prefix} " + $PSStyle.Foreground.Red + "$jobs $username"
    } else {
        $prefix += $PSStyle.Foreground.Red + " $jobs " + $PSStyle.Foreground.Green + $username
    }
    $body = 'PS ' + $PSStyle.Foreground.Yellow + $PWD.path + $PSStyle.Reset
    $suffix = $(if ($NestedPromptLevel -ge 1) { '>>' }) + '> '
    "${prefix}`n${body}${suffix}"
}
function preprompt {
    $date = $PSStyle.Foreground.Cyan + ([DateTime]::Now).toString("s")
    $history = @(Get-History)
    $historySize = $PSStyle.Foreground.Green + ($history.Count + 1)
    $lastId = if ($history.Count -gt 0) {
        $history[$history.Count - 1].Id + 1
    } else {
        1
    }
    $lastId = $PSStyle.Foreground.Yellow + $lastId
    $suffix = $PSStyle.Foreground.Magenta + ">>>" + $PSStyle.Reset
    "${date} ${historySize} ${lastId} ${suffix}"
}

# Override PSConsoleHostReadLine to provide functionality similar to bash PS0
# See: https://github.com/PowerShell/PowerShell/issues/14484#issuecomment-751779615
function PSConsoleHostReadLine {
  # Prompt the user for a command line to submit, save it in a variable and
  # pass it through, by enclosing it in (...)
  ($line = [Microsoft.PowerShell.PSConsoleReadLine]::ReadLine($Host.Runspace, $ExecutionContext, $true))

  if ($line.Trim()) { # Only react to non-blank lines.
    # Synthesize status info.
    preprompt | Out-Host
  }

}

## Create $PSStyle if running on a version older than 7.2
## - Add other ANSI color definitions as needed

if ($PSVersionTable.PSVersion -lt [version]'7.2.0') {
    # define escape char since "`e" may not be supported
    $esc = [char]0x1b
    $PSStyle = [pscustomobject]@{
        Dim = "${esc}[2m"
        Italic = "${esc}[3m"
        Reset = "${esc}[0m"
        Foreground = @{
            Black = "${esc}[30m"
            Blue = "${esc}[34m"
            BrightBlack = "${esc}[90m"
            BrightBlue = "${esc}[94m"
            BrightCyan = "${esc}[96m"
            BrightGreen = "${esc}[92m"
            BrightMagenta = "${esc}[95m"
            BrightRed = "${esc}[91m"
            BrightWhite = "${esc}[97m"
            BrightYellow = "${esc}[93m"
            Cyan = "${esc}[36m"
            Green = "${esc}[32m"
            Magenta = "${esc}[35m"
            Red = "${esc}[31m"
            White = "${esc}[37m"
            Yellow = "${esc}[33m"
        }
        Background = @{
            Black = "${esc}[40m"
            BrightBlack = "${esc}[100m"
            White = "${esc}[47m"
            BrightWhite = "${esc}[107m"
            Red = "${esc}[41m"
            BrightRed = "${esc}[101m"
            Magenta = "${esc}[45m"
            BrightMagenta = "${esc}[105m"
            Blue = "${esc}[44m"
            BrightBlue = "${esc}[104m"
            Cyan = "${esc}[46m"
            BrightCyan = "${esc}[106m"
            Green = "${esc}[42m"
            BrightGreen = "${esc}[102m"
            Yellow = "${esc}[43m"
            BrightYellow = "${esc}103m"
        }
    }
}

## Set PSReadLine options and keybindings
$PSROptions = @{
    ContinuationPrompt = '  '
    Colors             = @{
        #Operator         = $PSStyle.Foreground.Magenta
        #Parameter        = $PSStyle.Foreground.Magenta
        #Selection        = $PSStyle.Background.BrightBlack
        #InLinePrediction = $PSStyle.Foreground.BrightYellow + $PSStyle.Background.BrightBlack
        Command                = $PSStyle.Foreground.BrightYellow
        Comment                = $PSStyle.Foreground.Green
        ContinuationPrompt     = $PSStyle.Foreground.White
        #DefaultToken           = $PSStyle.Foreground.White
        Emphasis               = $PSStyle.Foreground.BrightCyan
        Error                  = $PSStyle.Foreground.BrightRed
        InlinePrediction       = $PSStyle.Foreground.BrightWhite + $PSStyle.Dim + $PSStyle.Italic
        #InlinePrediction       = "`e[38;5;238m"
        #InlinePrediction       = $PSStyle.Foreground.White + $PSStyle.Dim
        Keyword                = $PSStyle.Foreground.BrightGreen
        ListPrediction         = $PSStyle.Foreground.Yellow
        ListPredictionSelected = $PSStyle.Foreground.BrightWhite + $PSStyle.Background.BrightBlack
        #ListPredictionSelected = "`e[48;5;238m"
        ListPredictionTooltip  = $PSStyle.Foreground.BrightWhite + $PSStyle.Dim + $PSStyle.Italic
        Member                 = $PSStyle.Foreground.White
        Number                 = $PSStyle.Foreground.BrightWhite
        Operator               = $PSStyle.Foreground.BrightBlack
        Parameter              = $PSStyle.Foreground.BrightBlack
        Selection              = $PSStyle.Foreground.Black + $PSStyle.Background.White
        String                 = $PSStyle.Foreground.Cyan
        Type                   = $PSStyle.Foreground.White
        Variable               = $PSStyle.Foreground.BrightGreen
    }
}
Set-PSReadLineOption @PSROptions
Set-PSReadLineKeyHandler -Chord 'Ctrl+f' -Function ForwardWord
Set-PSReadLineKeyHandler -Chord 'Enter' -Function ValidateAndAcceptLine

## Add argument completer for the dotnet CLI tool
if (Get-Command -ErrorAction Ignore dotnet) {
    $scriptblock = {
        param($wordToComplete, $commandAst, $cursorPosition)
        dotnet complete --position $cursorPosition $commandAst.ToString() |
            ForEach-Object {
                [System.Management.Automation.CompletionResult]::new($_, $_, 'ParameterValue', $_)
            }
    }
    Register-ArgumentCompleter -Native -CommandName dotnet -ScriptBlock $scriptblock
}

# Change to UTF-8 (with BOM in PowerShell 5.1, without BOM in 6+)
# For Out-File, >, and >>
$PSDefaultParameterValues['Out-File:Encoding'] = 'utf8' 
# For all cmdlets
$PSDefaultParameterValues['*:Encoding'] = 'utf8'

# Load the Add-PathEntry function
. (Join-Path $PSScriptRoot Add-PathEntry.ps1)

# Add PS profile scripts (~/.config/my-scripts) to PATH
# From: https://stackoverflow.com/questions/1011243/where-to-put-powershell-scripts
$PSProfileRoot = (Split-Path -Parent $MyInvocation.MyCommand.Path)
Add-PathEntry(Join-Path $PSProfileRoot my-scripts)

# Add ~/.local/bin utilities to PATH
Add-PathEntry(Join-Path $HOME .local bin)
# Include the path from the HOME environment variable, if different
if ($null -ne $env:HOME -and $env:HOME -ne $HOME){
    Add-PathEntry(Join-Path $env:HOME .local bin)
}
