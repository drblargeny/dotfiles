# Function to add entries to $env:PATH
function Add-PathEntry($p) {
    if ((Test-Path $p) -and ($env:PATH -split [IO.Path]::PathSeparator) -notcontains "$p") {
        $env:PATH += [IO.Path]::PathSeparator + $p
    }
}

