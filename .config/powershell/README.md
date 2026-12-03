# PowerShell

Per [PowerShell $PROFILE](https://learn.microsoft.com/en-us/powershell/scripting/learn/shell/creating-profiles#the-profile-variable) standards:
* Preferences/settings for all hosts are in [profile.ps1](profile.ps1), which is versioned to be applied everywhere.
* Local variations should be added in a `Microsoft.PowerShell_profile.ps1` (or otherwise) file
* Variations when running within VSCode should be defined in `Microsoft.VSCode_profile.ps1`, and the [vscode_profile_shim.ps1](vscode_profile_shim.ps1) exists to have it load `Microsoft.PowerShell_profile.ps1`, see below

## My best practices for paths

* Use [`$HOME`](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_automatic_variables#home) user's home directory.

    ⚠ WARNING: The value of [`$HOME`](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_automatic_variables#home) doesn't always match `$env:HOME`

    * On Unix, it defaults to `$env:HOME`, so it should match
    * On Windows, it's `$Env:USERPROFILE` and isn't overridden by an existing `$env:HOME`.
    
        If it's critical that `$env:HOME` path is used in Windows, I have two approaches:

        * use a Junction or Symbolic-Link to map the `$HOME\Path` to `$env:HOME\Path`
        * design your script to default `$env:HOME` to `$HOME` when unset, and use `$env:HOME` in the script.

* Use [$PSScriptRoot](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_automatic_variables#psscriptroot) for the current script's directory

* Use [Join-Path](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.management/join-path) to append parts to a path using system-appropriate delimiters.  Example:

    ```shell
    Join-Path $HOME parent child
    ```

* Use [`[IO.Path]::PathSeparator`](https://learn.microsoft.com/en-us/dotnet/api/system.io.path.pathseparator#system-io-path-pathseparator) for system-appropriate path delimiters.

    ```shell
    $env:PATH += "$([IO.Path]::PathSeparator)$(Join-Path $HOME path to bin)"
    ```

## XDG Profile Shim

Including xdg_profile_shim.ps1 in a Windows PowerShell `$PROFILE` location configures PowerShell to source the corresponding XDG_CONFIG_HOME profile location where the XDG_CONFIG_HOME environment variable is set.

Use these commands to install the feature:

```shell
cp $env:XDG_CONFIG_HOME\powershell\xdg_profile_shim.ps1 $PROFILE.CurrentUserAllHosts
cp $env:XDG_CONFIG_HOME\powershell\xdg_profile_shim.ps1 $PROFILE.CurrentUserCurrentHost
```

## VSCode Profile Shim

Including vscode_profile_shim.ps1 in a Windows PowerShell \$PROFILE.CurrentUserCurrentHost location configures PowerShell to source the corresponding Microsoft.PowerShell_profile.ps1 profile.

This installation command assumes that the XDG_CONFIG_HOME is defined, and you're running PowerShell within VSCode:

```shell
cp $env:XDG_CONFIG_HOME\powershell\vscode_profile_shim.ps1 $PROFILE.CurrentUserCurrentHost
```

## Adding Claude CLI to the PATH

When Claude CLI is installed, it should installed to the XDG PATH location by default (`~/.local/bin`).  However, Claude CLI is included in other Claude products and doesn't need to be installed more than once.

The [claude_path.ps1](claude_path.ps1) script can be sourced from the `Microsoft.PowerShell_profile.ps1` file to detect and add alternative Claude CLI paths to the PATH.

```shell
# Include alternative Claude paths
. (Join-Path $PSScriptRoot claude_path.ps1)
```
