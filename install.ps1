# RandomAI Studio: the installer for Windows.
#
#   irm https://raw.githubusercontent.com/SattThegod/randomai-studio/main/install.ps1 | iex
#
# What it does, and nothing else:
#   1. looks up the newest version;
#   2. downloads the Windows package and checks it against the published SHA-256;
#   3. puts the app into %LOCALAPPDATA%\Programs\RandomAI Studio (your own user folder: no administrator needed);
#   4. adds a Start menu and a Desktop shortcut and an entry under "Installed apps", and opens the app.
# It installs no other software and changes nothing outside the app's own folder and those shortcuts.
# (The app itself keeps its settings, its log and the Skool login in ".randomai-studio" in your user folder.)
# It is safe to run again: it updates an older copy, and leaves an up-to-date one alone.
#
# Switches (environment variables), all optional:
#   RAS_BASE_URL     take checksums.txt and the package from this address instead of the GitHub release
#   RAS_INSTALL_DIR  put the app in this folder
#   RAS_FORCE=1      install again even when this version is already there (repair)
#   RAS_QUIT_APP=1   if the app is open, close it first (only after the person agreed)
#   RAS_NO_OPEN=1    do not open the app at the end
#
# Everything is inside one function that is called on the last line, so a download that stopped halfway runs
# nothing. Run from a file (powershell -File) a failure ends with exit code 1. Run through "irm | iex" it never
# calls "exit", because that would close the person's own window.
#
# Written for Windows PowerShell 5.1, the one built into Windows 10 and 11. Keep this file plain ASCII: version 5.1
# reads a file without a byte-order mark in the system's own code page, where other characters break the parsing.

function Install-RandomAIStudio {
    $ErrorActionPreference = 'Stop'
    $ProgressPreference = 'SilentlyContinue'   # the progress bar of Windows PowerShell 5 makes downloads many times slower

    $Repo = 'SattThegod/randomai-studio'
    $AppName = 'RandomAI Studio'
    $Exe = 'RandomAI Studio.exe'
    $Base = if ($env:RAS_BASE_URL) { $env:RAS_BASE_URL } else { "https://github.com/$Repo/releases/latest/download" }
    $Base = $Base.TrimEnd('/')

    function Say([string]$Text) { Write-Host $Text }
    function Ok([string]$Text) { Write-Host "[ok] $Text" -ForegroundColor Green }

    # A folder that was just written can be held for a few seconds by an antivirus scan or by the search index,
    # and a folder with an open file in it cannot be renamed. So: try again for a while before giving up.
    function Rename-Retry([string]$Path, [string]$Leaf) {
        for ($i = 1; $i -le 8; $i++) {
            try { Rename-Item -LiteralPath $Path -NewName $Leaf; return }
            catch { if ($i -eq 8) { throw }; Start-Sleep -Seconds 2 }
        }
    }

    # Opens the app through Windows' own shell (explorer.exe), the way a click in the Start menu does, and not
    # as a child of this script. The reason: this script is mostly run by Claude Code inside the Claude desktop
    # app, and Windows keeps every program started from in there, however deep, inside that app's private
    # container, with its own view of AppData and of the registry (measured on 3 December 2026: the app opened by
    # this script and the app opened from the Desktop kept two separate sets of data). The shell is outside it.
    # A program that was just unpacked can wait on a virus scan before it starts, so this waits up to 40 seconds
    # for the app to show up. If it does not, the app is started directly, as before; a copy of the app that finds
    # itself inside a container starts itself again through the shell (electron/win-data.js in the app).
    # explorer.exe reads a comma as the end of the path, so a folder with a comma in its name is started directly.
    function Open-App([string]$ExePath, [string]$Dir) {
        $sys = $env:SystemRoot
        if (-not $sys) { $sys = 'C:\Windows' }
        $explorer = Join-Path $sys 'explorer.exe'
        $up = $false
        if ((Test-Path -LiteralPath $explorer) -and -not $ExePath.Contains(',')) {
            try {
                Start-Process -FilePath $explorer -ArgumentList ('"' + $ExePath + '"')
                for ($i = 0; $i -lt 80; $i++) {
                    if (@(Get-Process -Name 'RandomAI Studio' -ErrorAction SilentlyContinue).Count -gt 0) { $up = $true; break }
                    Start-Sleep -Milliseconds 500
                }
            } catch { }
        }
        if (-not $up) {
            Say 'The app did not come up through the Windows shell. Starting it directly.'
            Start-Process -FilePath $ExePath -WorkingDirectory $Dir
        }
    }

    # Downloads one file. First with Windows' own curl.exe (in Windows 10 since 2018): GitHub answers from several
    # server addresses, on some networks one of them cannot be reached, and curl moves on to the next after a few
    # seconds. If curl.exe is missing or fails, PowerShell's own download, three tries. Every reason is kept, so
    # a failure says what really happened.
    function Fetch([string]$Url, [string]$Out) {
        $problems = @()
        $sys = $env:SystemRoot
        if (-not $sys) { $sys = 'C:\Windows' }
        $curl = Join-Path $sys 'System32\curl.exe'
        if (Test-Path -LiteralPath $curl) {
            $said = "$Out.curl-said"
            # no redirection of curl's messages by PowerShell here: version 5.1 turns those into errors of its own
            & $curl -fsSL --connect-timeout 10 --retry 2 --retry-delay 2 --stderr $said -o $Out $Url
            $code = $LASTEXITCODE
            if ($code -eq 0 -and (Test-Path -LiteralPath $Out)) { return }
            $why = ''
            try { $why = ((Get-Content -LiteralPath $said -ErrorAction SilentlyContinue) -join ' ').Trim() } catch { }
            $problems += "curl.exe ended with code $code $why".Trim()
            if (Test-Path -LiteralPath $Out) { Remove-Item -LiteralPath $Out -Force -ErrorAction SilentlyContinue }
        }
        for ($try = 1; $try -le 3; $try++) {
            try {
                Invoke-WebRequest -Uri $Url -OutFile $Out -UseBasicParsing
                return
            } catch {
                $problems += ('PowerShell download, try ' + $try + ': ' + $_.Exception.Message)
                if ($try -lt 3) { Start-Sleep -Seconds 3 }
            }
        }
        throw ($problems -join ' | ')
    }

    # -- this computer ---------------------------------------------------------------------------------------
    if ($env:OS -ne 'Windows_NT') { throw 'This installer is for Windows. On a Mac, use install.sh instead.' }
    $arch = $env:PROCESSOR_ARCHITEW6432
    if (-not $arch) { $arch = $env:PROCESSOR_ARCHITECTURE }
    if ($arch -ne 'AMD64' -and $arch -ne 'ARM64') { throw "RandomAI Studio needs 64-bit Windows. This computer reports $arch." }
    $build = [Environment]::OSVersion.Version.Build
    if ([Environment]::OSVersion.Version.Major -lt 10) { throw 'RandomAI Studio needs Windows 10 or 11.' }
    # the app is built for Intel and AMD processors; an ARM computer runs it only on Windows 11
    if ($arch -eq 'ARM64' -and $build -lt 22000) { throw 'On a computer with an ARM processor RandomAI Studio needs Windows 11.' }
    if (($Repo -eq 'OWNER/REPO' -or $Repo -like '__REPO*') -and -not $env:RAS_BASE_URL) {
        throw "This copy of the installer has no download address yet. Use the command from the community's Install lesson."
    }
    try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch { }

    $Dest = if ($env:RAS_INSTALL_DIR) { $env:RAS_INSTALL_DIR } else { Join-Path $env:LOCALAPPDATA "Programs\$AppName" }
    $Dest = [IO.Path]::GetFullPath($Dest.TrimEnd('\', '/'))
    $fresh = "$Dest.new"
    $old = "$Dest.old"
    $Tmp = Join-Path ([IO.Path]::GetTempPath()) ("randomai-studio-" + [Guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $Tmp -Force | Out-Null

    try {
        # -- the newest version ------------------------------------------------------------------------------
        Say "RandomAI Studio installer (Windows, build $build)"
        Say 'Looking up the newest version...'
        $sumsFile = Join-Path $Tmp 'checksums.txt'
        try {
            Fetch "$Base/checksums.txt" $sumsFile
        } catch {
            throw ("The download address could not be reached ($Base). Check the internet connection and try again. What happened: " + $_.Exception.Message)
        }
        $lines = Get-Content -LiteralPath $sumsFile
        $version = $null
        $pick = $null
        foreach ($l in $lines) {
            $parts = $l.Trim() -split '\s+'
            if ($parts.Count -eq 2 -and $parts[0] -eq 'version') { $version = $parts[1] }
            elseif ($parts.Count -eq 3 -and $parts[2] -match '^RandomAI-Studio-.*-win-x64\.zip$') { $pick = $parts }
        }
        if (-not $version -or -not $pick) { throw "The release has no package for Windows. Tell the community's support." }
        $wantSha = $pick[0].ToLower()
        $wantSize = [int64]$pick[1]
        $file = $pick[2]
        if ($file -match '[\\/]' -or $file -match '\.\.') { throw 'The release names a file outside its own folder. Nothing was installed.' }

        # -- already there? ----------------------------------------------------------------------------------
        # an earlier run that was stopped between its two renames leaves the app only as "<folder>.old": put it back
        if (-not (Test-Path -LiteralPath (Join-Path $Dest $Exe)) -and (Test-Path -LiteralPath (Join-Path $old $Exe))) {
            if (Test-Path -LiteralPath $Dest) { Remove-Item -LiteralPath $Dest -Recurse -Force }
            Rename-Retry $old (Split-Path -Leaf $Dest)
            Say 'An earlier install had stopped halfway. The copy from before it was put back first.'
        }
        # RAS_INSTALL_DIR may name a folder that holds other things: such a folder is never replaced
        if ((Test-Path -LiteralPath $Dest) -and -not (Test-Path -LiteralPath (Join-Path $Dest $Exe)) -and -not (Test-Path -LiteralPath (Join-Path $Dest 'version.txt'))) {
            if (@(Get-ChildItem -LiteralPath $Dest -Force | Select-Object -First 1).Count -gt 0) {
                throw "The folder $Dest already holds other files. Nothing was installed. Name a folder of its own for the app."
            }
        }
        # version.txt holds the version and the SHA-256 of the package it came from, so a rebuilt package with the
        # same version number still counts as new
        $have = $null
        $haveSha = $null
        $versionFile = Join-Path $Dest 'version.txt'
        if ((Test-Path -LiteralPath (Join-Path $Dest $Exe)) -and (Test-Path -LiteralPath $versionFile)) {
            $first = @(([string](Get-Content -LiteralPath $versionFile -TotalCount 1)).Trim() -split '\s+')
            $have = $first[0]
            if ($first.Count -gt 1) { $haveSha = $first[1].ToLower() }
        }
        if ($have -eq $version -and (-not $haveSha -or $haveSha -eq $wantSha) -and $env:RAS_FORCE -ne '1') {
            Ok "RandomAI Studio $version is already installed in $Dest"
            if ($env:RAS_NO_OPEN -ne '1') {
                try { Open-App (Join-Path $Dest $Exe) $Dest }
                catch { Say ('The app is installed, but Windows did not start it: ' + $_.Exception.Message) }
            }
            Say 'Next: in the window that opens, press "Log in with Skool".'
            return
        }

        # an open app cannot be replaced: it is never closed without being asked to
        $running = @(Get-Process -Name 'RandomAI Studio' -ErrorAction SilentlyContinue)
        if ($running.Count -gt 0) {
            if ($env:RAS_QUIT_APP -eq '1') {
                Say 'Closing RandomAI Studio...'
                foreach ($p in $running) { try { [void]$p.CloseMainWindow() } catch { } }
                for ($i = 0; $i -lt 20; $i++) {
                    if (@(Get-Process -Name 'RandomAI Studio' -ErrorAction SilentlyContinue).Count -eq 0) { break }
                    Start-Sleep -Seconds 1
                }
                Get-Process -Name 'RandomAI Studio' -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
                Start-Sleep -Seconds 1
            }
            if (@(Get-Process -Name 'RandomAI Studio' -ErrorAction SilentlyContinue).Count -gt 0) {
                throw 'RandomAI Studio is open. Close it (wait for any video it is making), then run this again.'
            }
        }

        # -- download and check ------------------------------------------------------------------------------
        Say ("Downloading RandomAI Studio $version (" + [math]::Round($wantSize / 1MB) + ' MB)...')
        $zip = Join-Path $Tmp $file
        try {
            Fetch "$Base/$file" $zip
        } catch {
            throw ('The download did not finish. Check the internet connection and try again. What happened: ' + $_.Exception.Message)
        }
        $gotSize = (Get-Item -LiteralPath $zip).Length
        $gotSha = (Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash.ToLower()
        if ($gotSha -ne $wantSha -or $gotSize -ne $wantSize) {
            throw ("The downloaded file does not match the published one (expected " + $wantSha.Substring(0, 12) + '..., got ' + $gotSha.Substring(0, 12) + "...). Nothing was installed. Try again; if it happens twice, tell the community's support.")
        }
        Ok ('Downloaded and checked (SHA-256 ' + $gotSha.Substring(0, 12) + '...)')

        # -- unpack beside the final place, then swap ----------------------------------------------------------
        $parent = Split-Path -Parent $Dest
        New-Item -ItemType Directory -Path $parent -Force | Out-Null
        foreach ($d in @($fresh, $old)) { if (Test-Path -LiteralPath $d) { Remove-Item -LiteralPath $d -Recurse -Force } }
        Say 'Unpacking...'
        $unpacked = $false
        $unpackSaid = ''
        try {
            Add-Type -AssemblyName System.IO.Compression.FileSystem
            [IO.Compression.ZipFile]::ExtractToDirectory($zip, $fresh)
            $unpacked = $true
        } catch { $unpackSaid = $_.Exception.Message }
        if (-not $unpacked) {
            # Windows' own tar.exe (in Windows 10 since 2018) reads zip files too
            $sys = $env:SystemRoot
            if (-not $sys) { $sys = 'C:\Windows' }
            $tar = Join-Path $sys 'System32\tar.exe'
            if (Test-Path -LiteralPath $tar) {
                if (Test-Path -LiteralPath $fresh) { Remove-Item -LiteralPath $fresh -Recurse -Force }
                New-Item -ItemType Directory -Path $fresh -Force | Out-Null
                & $tar -xf $zip -C $fresh
                if ($LASTEXITCODE -eq 0) { $unpacked = $true } else { $unpackSaid = "$unpackSaid | tar.exe ended with code $LASTEXITCODE" }
            }
        }
        if (-not $unpacked) {
            if (Test-Path -LiteralPath $fresh) { Remove-Item -LiteralPath $fresh -Recurse -Force -ErrorAction SilentlyContinue }
            throw "The package could not be unpacked. Nothing was installed. If a protection program showed a message, note its exact words. What happened: $unpackSaid"
        }
        if (-not (Test-Path -LiteralPath (Join-Path $fresh $Exe))) {
            Remove-Item -LiteralPath $fresh -Recurse -Force -ErrorAction SilentlyContinue
            throw "The package does not hold $Exe. Nothing was installed. If an antivirus removed it, allow RandomAI Studio there and run this again."
        }
        Set-Content -LiteralPath (Join-Path $fresh 'version.txt') -Value "$version $wantSha" -Encoding ASCII

        # the two renames, one right after the other, so a run that is stopped has little chance to land between them
        if (Test-Path -LiteralPath $Dest) {
            try { Rename-Retry $Dest (Split-Path -Leaf $old) } catch {
                $why = $_.Exception.Message
                Remove-Item -LiteralPath $fresh -Recurse -Force -ErrorAction SilentlyContinue
                throw "The older copy could not be replaced. Close RandomAI Studio and any window that shows its folder, then try again. What happened: $why"
            }
        }
        try { Rename-Retry $fresh (Split-Path -Leaf $Dest) } catch {
            $why = $_.Exception.Message
            $back = 'There was no older copy.'
            if (Test-Path -LiteralPath $old) {
                try { Rename-Retry $old (Split-Path -Leaf $Dest); $back = 'The older copy is back in place.' }
                catch { $back = ('The older copy is still in "' + $old + '": ' + $_.Exception.Message) }
            }
            throw "The app could not be put into $parent. $back What happened: $why"
        }
        if (Test-Path -LiteralPath $old) { Remove-Item -LiteralPath $old -Recurse -Force -ErrorAction SilentlyContinue }
        $exePath = Join-Path $Dest $Exe

        # -- shortcuts, and an entry under "Installed apps" ------------------------------------------------------
        # from here on the app is in place: nothing below may turn a finished install into a failed one
        try {
            $shell = New-Object -ComObject WScript.Shell
            foreach ($place in @('Programs', 'Desktop')) {
                $folder = [Environment]::GetFolderPath($place)
                if (-not $folder) { continue }
                $lnk = Join-Path $folder "$AppName.lnk"
                try {
                    $s = $shell.CreateShortcut($lnk)
                    $s.TargetPath = $exePath
                    $s.WorkingDirectory = $Dest
                    $s.Description = 'Make videos with your own Claude'
                    $s.Save()
                } catch { Say "A shortcut could not be made at $lnk (the app is installed all the same)." }
            }
        } catch { Say ('Shortcuts could not be made (the app is installed all the same): ' + $_.Exception.Message) }
        $uninstall = @'
# Removes RandomAI Studio from this computer. Your videos (in "RandomAI Studio" in your user folder) and the
# app's settings stay where they are.
$ErrorActionPreference = 'SilentlyContinue'
$dir = Split-Path -Parent $MyInvocation.MyCommand.Path
Get-Process -Name 'RandomAI Studio' | Stop-Process -Force
Start-Sleep -Seconds 1
Remove-Item -LiteralPath (Join-Path ([Environment]::GetFolderPath('Programs')) 'RandomAI Studio.lnk') -Force
Remove-Item -LiteralPath (Join-Path ([Environment]::GetFolderPath('Desktop')) 'RandomAI Studio.lnk') -Force
Remove-Item -LiteralPath 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\RandomAIStudio' -Recurse -Force
Set-Location -LiteralPath $env:TEMP
# the folder holds this script, so it is removed a moment later by a separate command
$after = '/c timeout /t 2 /nobreak >nul & rmdir /s /q "' + $dir + '"'
Start-Process -FilePath 'cmd.exe' -ArgumentList $after -WindowStyle Hidden
'@
        try { Set-Content -LiteralPath (Join-Path $Dest 'uninstall.ps1') -Value $uninstall -Encoding ASCII }
        catch { Say 'The uninstall script could not be written (the app is installed all the same).' }
        try {
            $key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\RandomAIStudio'
            New-Item -Path $key -Force | Out-Null
            Set-ItemProperty -Path $key -Name 'DisplayName' -Value $AppName
            Set-ItemProperty -Path $key -Name 'DisplayVersion' -Value $version
            Set-ItemProperty -Path $key -Name 'Publisher' -Value 'RandomAI Community'
            Set-ItemProperty -Path $key -Name 'InstallLocation' -Value $Dest
            Set-ItemProperty -Path $key -Name 'DisplayIcon' -Value $exePath
            Set-ItemProperty -Path $key -Name 'UninstallString' -Value ('powershell.exe -NoProfile -ExecutionPolicy Bypass -File "' + (Join-Path $Dest 'uninstall.ps1') + '"')
            Set-ItemProperty -Path $key -Name 'NoModify' -Value 1 -Type DWord
            Set-ItemProperty -Path $key -Name 'NoRepair' -Value 1 -Type DWord
        } catch { Say 'The entry under "Installed apps" could not be written (the app is installed all the same).' }

        $was = if ($have) { " (it was $have)" } else { '' }
        Ok "RandomAI Studio $version is installed in $Dest$was"
        if ($env:RAS_NO_OPEN -ne '1') {
            try { Open-App $exePath $Dest }
            catch { Say ('The app is installed, but Windows did not start it: ' + $_.Exception.Message + ' If a protection program (Smart App Control, Defender, an antivirus) showed a message, note its exact words.') }
        }
        Say 'Next: in the window that opens, press "Log in with Skool".'
    } finally {
        Remove-Item -LiteralPath $Tmp -Recurse -Force -ErrorAction SilentlyContinue
    }
}

try {
    Install-RandomAIStudio
} catch {
    Write-Host ("[x] " + $_.Exception.Message) -ForegroundColor Red
    # run from a file, a failure must be visible in the exit code; "irm | iex" has no file and must not exit
    if ($PSCommandPath) { exit 1 }
}
