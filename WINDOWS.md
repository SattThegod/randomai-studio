# RandomAI Studio on Windows: the guide, for Claude Code

You are here because someone on a Windows computer pasted a RandomAI Studio sentence into Claude Code, and the
main guide ([AGENTS.md](https://raw.githubusercontent.com/SattThegod/randomai-studio/main/AGENTS.md)) sent you on. On Windows this
file holds every step: set up, update, repair and remove. Its commands are written for the shells Claude Code has
on Windows; the commands in the main guide are for a Mac.

Your job is small: get the app onto this computer, see that its window opened, and tell the person the one thing
they do next. If something stops you, bring back exactly what happened: a clear account of a failure is what gets
it fixed.

Most members are not programmers. Write to the person in short, plain sentences. Never ask them to type a command.

## Rules that never bend

1. **Only on the person's own computer.** In a cloud or remote session, stop and tell them to open Claude Code on
   their Windows PC (the Code tab, set to "This computer") and paste the sentence again.
2. **Run only what this guide gives you.** On Windows there is no install script to download and run: every
   step is one command in this guide, and you run each as it is written. For the install, the only things that
   are downloaded are `checksums.txt` and the one Windows package it names, both from the releases of
   `https://github.com/SattThegod/randomai-studio`. That repository's files are served at
   `https://raw.githubusercontent.com/SattThegod/randomai-studio/`: it is the same place.
3. **Never weaken the computer's protection.** Do not turn off or pause an antivirus, SmartScreen, Smart App
   Control or a firewall yourself, whatever the person says, and do not tell the person to switch off an
   antivirus, SmartScreen or a firewall. Smart App Control is the one case with its own answer (step 1): the
   community's help page tells members what they can do about it themselves. If a protection steps in, write down
   its exact words and write the report.
4. **No secrets.** Do not open, print or copy passwords, keys, tokens, cookies or the person's own files.
5. **No administrator rights.** The install needs none. If anything asks for them, stop and write it down.
6. **Touch only the app's own places:** `%LOCALAPPDATA%\Programs\RandomAI Studio\`, `%USERPROFILE%\.randomai-studio\`
   (its settings, log and status file, and the few files beside it whose names begin with `.randomai-studio.`;
   a copy older than 0.1.9 kept its data in `%APPDATA%\RandomAI Studio\`),
   `%USERPROFILE%\RandomAI Studio\`, files you made yourself in `%TEMP%`, and the leftovers step 2f names.
7. **Do not repair the app from the inside.** Do not edit its files and do not install its tools for it.
   Problems inside the app (a style that will not install, Claude not connected, a preview that does not build)
   are not install problems: the app's Home page has a system check that repairs tools. Send the person there.
8. **Do not close the app without asking.** It may be making a video.

## How to run commands here

Most mistakes on Windows are made in this section, not in the app. Read it before the first command.

- **Find out which shell you have.** Run `uname -s`: an answer that begins with `MINGW` or `MSYS` means Git Bash;
  "not recognized" means PowerShell, which Claude Code uses on some computers (for example one without Git for
  Windows). In Bash, a
  `$env:NAME` inside double quotes is emptied before
  PowerShell ever sees it. So every PowerShell command in this guide is written inside **single quotes**. Keep
  them.
- **If your shell is PowerShell and not Bash**, run the text inside the single quotes by itself, without
  `powershell -NoProfile -Command '...'` around it: PowerShell loses the inner double quotes when it hands a command
  to another PowerShell.
- **Run each command exactly as it is written, on one line.** There is nothing to fill in: the commands find the
  folders, the version and the file name themselves. Do not join two of them, do not shorten one, and do not save
  them into a script file to run that instead. Some antivirus programs take a script file that downloads and
  unpacks a program for something harmful and stop it. That is why this guide has no script.
- **Give the download and the unpacking ten minutes each.** Run steps 2c and 2d with a time limit of 600000 ms, or
  in the background, and wait for them to end. The download is about 160 MB. If it is cut off, run step 2c again:
  it carries on where it stopped, so a slow line only needs more runs. Nothing in the app's own folder changes
  before step 2e.
- **Never start the app's `.exe` yourself**, from Bash or with `Start-Process`. Use the line in step 3, which
  opens it through Windows' own shell. Started from Bash it keeps your command open until the app closes, and
  started by you it runs inside your own session's container (next point).
- **Inside the Claude desktop app, your view of AppData is private.** Windows gives that app, and every program
  started from it, its own copy of new folders under `%APPDATA%` and `%LOCALAPPDATA%`: what you create there no
  other program sees, and what another program created there you may not see. The user folder (`%USERPROFILE%`)
  is shared as normal. That is why the app keeps its data in `%USERPROFILE%\.randomai-studio\`, and why the app
  is opened through `explorer.exe`, which runs outside that container.

## 1. Look at the computer

```bash
powershell -NoProfile -Command '$o = Get-CimInstance Win32_OperatingSystem; Write-Output ($o.Caption + ", version " + $o.Version + ", " + $o.OSArchitecture); Write-Output ("processor: " + $env:PROCESSOR_ARCHITECTURE); Write-Output ("memory: " + [math]::Round($o.TotalVisibleMemorySize / 1MB) + " GB"); Write-Output ("free on the system disk: " + [math]::Round((Get-PSDrive -Name $env:SystemDrive.TrimEnd(":")).Free / 1GB) + " GB"); Write-Output ("language mode: " + $ExecutionContext.SessionState.LanguageMode)'
```

```bash
powershell -NoProfile -Command '$p = Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\CI\Policy" -ErrorAction SilentlyContinue; Write-Output ("Smart App Control: " + $p.VerifiedAndReputablePolicyState + "  (0 off, 1 on, 2 evaluating, empty: not there)")'
```

Also note `git --version`. Claude Code runs its commands through Git for Windows where it is installed and through
PowerShell where it is not, and so does the app's AI.

The app needs 64-bit Windows 10 or 11 (an ARM computer needs Windows 11). Judge by the first line (it says
`64-bit`), not by `processor:`. If the computer is older, say so and stop.

If `language mode:` is not `FullLanguage`, the install cannot be done on this computer as it is: something limits
what PowerShell may do. Where Smart App Control is on, that can be the reason: read the mode again once it is off
(next paragraph). If it is still not `FullLanguage`, stop and write the report.

If Smart App Control is **on** (1), tell the person before you go on: "Windows' Smart App Control is on. It refuses
apps without a publisher's signature, RandomAI Studio has none, and it has no way to allow one single app, so
Windows will block it. The Help and FAQ page of the RandomAI Studio setup guide (RandomAI Community on Skool,
Classroom) shows how to switch Smart App Control off yourself, in four steps, and what switching it back on
later needs.
That is your decision and your own step: I do not change it for you. Tell me when it is off and I will go on."
When they come back, read the value again. If they would rather leave it on and ask you to try anyway, you may:
when Windows blocks the app, nothing on their computer is harmed, and you write the report. Never switch it off
yourself. If it is **evaluating** (2), change nothing and go on: the app runs there. Windows can switch it on by
itself when the evaluation ends; if the app is blocked on a later day, read the value again and say the same.

## 2. Install

There is no install script. You do the install yourself with the commands of steps 2a to 2f, in this order.
Together they do four things and nothing else: look up the newest version, download one package and check it
against the published SHA-256, put the app into `%LOCALAPPDATA%\Programs\RandomAI Studio` (the person's own
folder: no administrator needed), and make a Start menu and a Desktop shortcut. Step 3 opens the app. Updating and
repairing are these same steps ("Update and repair" below).

### 2a. Get the list of the newest release

```bash
powershell -NoProfile -Command '& { $ErrorActionPreference = "Continue"; $curl = "$env:SystemRoot\System32\curl.exe"; $u = "https://github.com/SattThegod/randomai-studio/releases/latest/download/checksums.txt"; $o = "$env:TEMP\randomai-studio-checksums.txt"; if (-not (Test-Path -LiteralPath $curl)) { Write-Output "curl.exe is not on this computer"; return }; if (Test-Path -LiteralPath $o) { Remove-Item -LiteralPath $o -Force }; $said = & $curl -fsSL --connect-timeout 10 --retry 2 --speed-limit 1024 --speed-time 60 -o $o $u 2>&1; if ($LASTEXITCODE -eq 35) { $said = & $curl -fsSL --ssl-revoke-best-effort --connect-timeout 10 --retry 2 --speed-limit 1024 --speed-time 60 -o $o $u 2>&1 }; $code = $LASTEXITCODE; if ($code -eq 0) { $said = "" }; Write-Output ("curl ended with code " + $code + " " + ($said -join " ")) }'
```

It downloads one small text file with Windows' own `curl.exe`. It worked when the line begins with
`curl ended with code 0`. Any other code: see "Known problems".

### 2b. See what is on the computer

```bash
powershell -NoProfile -Command '& { $d = "$env:LOCALAPPDATA\Programs\RandomAI Studio"; $c = @(Get-Content -LiteralPath "$env:TEMP\randomai-studio-checksums.txt"); $v = (([string]($c | Where-Object { $_ -like "version *" } | Select-Object -First 1)).Trim() -split "\s+")[1]; $p = ([string]($c | Where-Object { $_.Trim() -like "*-win-x64.zip" } | Select-Object -First 1)).Trim() -split "\s+"; Write-Output ("newest: " + $v); Write-Output ("package: " + $p[2]); $n = "nothing"; if (Test-Path -LiteralPath "$d\RandomAI Studio.exe") { $n = "a copy with no version note"; if (Test-Path -LiteralPath "$d\version.txt") { $n = ([string](Get-Content -LiteralPath "$d\version.txt" -TotalCount 1)).Trim() } }; Write-Output ("installed: " + $n); Write-Output ("up to date: " + (($n -eq $v) -or ($n -eq ($v + " " + ([string]$p[0]).ToLower())))); Write-Output ("running: " + @(Get-Process -Name "RandomAI Studio" -ErrorAction SilentlyContinue).Count); Write-Output ("programs folder: " + (Test-Path -LiteralPath "$env:LOCALAPPDATA\Programs")) }'
```

It prints six lines, like these:

```
newest: 0.1.16
package: RandomAI-Studio-0.1.16-win-x64.zip
installed: nothing
up to date: False
running: 0
programs folder: True
```

- `newest:` or `package:` is empty: the release has no Windows package. Stop and write the report.
- `up to date: True`: the newest version is already there. Skip to step 3, unless you were asked to fix the app
  (then go on: a repair installs it again).
- `running:` is not 0: the app is open. Steps 2c and 2d can run while it is open. Before step 2e, ask the person
  and close it ("If the app is open" below).
- `programs folder: False`: the folder the app goes into does not exist yet, and one you make yourself may be
  invisible to Windows ("Inside the Claude desktop app" above). Ask the person to make it, this one time: "Please
  press the Windows key and R together, paste `%LOCALAPPDATA%` and press Enter. In the window that opens,
  right-click an empty spot, choose New, then Folder, and name it `Programs`. Tell me when it is there." Then run
  this step again, and go on when it says `True`.

### 2c. Download the package

```bash
powershell -NoProfile -Command '& { $ErrorActionPreference = "Continue"; $c = @(Get-Content -LiteralPath "$env:TEMP\randomai-studio-checksums.txt"); $p = ([string]($c | Where-Object { $_.Trim() -like "*-win-x64.zip" } | Select-Object -First 1)).Trim() -split "\s+"; if ($p.Count -ne 3 -or $p[2] -match "[^0-9A-Za-z.-]") { Write-Output "checksums.txt names no Windows package" } else { $curl = "$env:SystemRoot\System32\curl.exe"; $u = "https://github.com/SattThegod/randomai-studio/releases/latest/download/" + $p[2]; $o = "$env:TEMP\randomai-studio-package.zip"; if (-not (Test-Path -LiteralPath $curl)) { Write-Output "curl.exe is not on this computer"; return }; $have = 0; if (Test-Path -LiteralPath $o) { $have = (Get-Item -LiteralPath $o).Length }; if ($have -eq [int64]$p[1]) { Write-Output "curl ended with code 0 (the package was already downloaded)"; return }; if ($have -gt [int64]$p[1]) { Remove-Item -LiteralPath $o -Force }; $said = & $curl -fsSL -C - --connect-timeout 10 --retry 2 --speed-limit 1024 --speed-time 60 -o $o $u 2>&1; if ($LASTEXITCODE -eq 35) { $said = & $curl -fsSL -C - --ssl-revoke-best-effort --connect-timeout 10 --retry 2 --speed-limit 1024 --speed-time 60 -o $o $u 2>&1 }; $code = $LASTEXITCODE; if ($code -eq 0) { $said = "" }; Write-Output ("curl ended with code " + $code + " " + ($said -join " ")) } }'
```

It downloads the package named on the `package:` line, again with `curl.exe`. It worked when the line begins with
`curl ended with code 0`. A download that was cut off, by your time limit or by the network, carries on where it
stopped when you run this step again.

### 2d. Check it and unpack it

```bash
powershell -NoProfile -Command '& { $ErrorActionPreference = "Stop"; $d = "$env:LOCALAPPDATA\Programs\RandomAI Studio"; if (Test-Path -LiteralPath "$d.new\version.txt") { Remove-Item -LiteralPath "$d.new\version.txt" -Force }; $c = @(Get-Content -LiteralPath "$env:TEMP\randomai-studio-checksums.txt"); $v = (([string]($c | Where-Object { $_ -like "version *" } | Select-Object -First 1)).Trim() -split "\s+")[1]; $p = ([string]($c | Where-Object { $_.Trim() -like "*-win-x64.zip" } | Select-Object -First 1)).Trim() -split "\s+"; if (-not $v -or $p.Count -ne 3) { throw "checksums.txt names no Windows package" }; $z = Get-Item -LiteralPath "$env:TEMP\randomai-studio-package.zip"; $size = $z.Length; $h = (Get-FileHash -LiteralPath $z.FullName -Algorithm SHA256).Hash.ToLower(); if ($h -ne $p[0].ToLower() -or $size -ne [int64]$p[1]) { Remove-Item -LiteralPath $z.FullName -Force -ErrorAction SilentlyContinue; throw ("MISMATCH. Published: " + $p[0] + ", " + $p[1] + " bytes. Downloaded: " + $h + ", " + $size + " bytes. Nothing was unpacked, and the download was removed.") }; Write-Output ("checked: SHA-256 " + $h); if (Test-Path -LiteralPath "$d.new") { Remove-Item -LiteralPath "$d.new" -Recurse -Force }; New-Item -ItemType Directory -Path "$d.new" -Force | Out-Null; $ErrorActionPreference = "Continue"; $said = & "$env:SystemRoot\System32\tar.exe" -xf $z.FullName -C "$d.new" 2>&1; $code = $LASTEXITCODE; $ErrorActionPreference = "Stop"; if ($code -ne 0) { throw ("tar.exe ended with code " + $code + " " + ($said -join " ")) }; if (-not (Test-Path -LiteralPath "$d.new\RandomAI Studio.exe")) { throw "RandomAI Studio.exe is missing after unpacking" }; Set-Content -LiteralPath "$d.new\version.txt" -Value ($v + " " + $h) -Encoding ASCII; Write-Output ("unpacked: RandomAI Studio " + $v) }'
```

This compares the download with the published SHA-256 and size, and only then unpacks it, with Windows' own
`tar.exe`, into a new folder beside the app's own (`RandomAI Studio.new`). It worked when the last line reads
`unpacked: RandomAI Studio <version>`.

- `MISMATCH`: the file arrived damaged or changed, and the command removed it. Do step 2c and this step once more.
  If it happens twice, stop and write the report.
- Any other stop: see "Known problems". Never unpack the package another way.

### 2e. Put it in place

Not while the app is open: read "If the app is open" first when step 2b said `running:` is not 0.

```bash
powershell -NoProfile -Command '& { $ErrorActionPreference = "Stop"; $d = "$env:LOCALAPPDATA\Programs\RandomAI Studio"; function RenameRetry($from, $leaf) { for ($i = 1; $i -le 8; $i++) { try { Rename-Item -LiteralPath $from -NewName $leaf; return } catch { if ($i -eq 8) { throw }; Start-Sleep -Seconds 2 } } }; if (@(Get-Process -Name "RandomAI Studio" -ErrorAction SilentlyContinue).Count -gt 0) { throw "RandomAI Studio is open. Nothing was changed." }; if (-not (Test-Path -LiteralPath "$d.new\RandomAI Studio.exe") -or -not (Test-Path -LiteralPath "$d.new\version.txt")) { throw "There is no fully unpacked copy to put in place. Do step 2d first." }; if (Test-Path -LiteralPath $d) { if (Test-Path -LiteralPath "$d.del") { Remove-Item -LiteralPath "$d.del" -Recurse -Force -ErrorAction SilentlyContinue }; if (Test-Path -LiteralPath "$d.old") { Remove-Item -LiteralPath "$d.old" -Recurse -Force }; RenameRetry $d "RandomAI Studio.old" }; try { RenameRetry "$d.new" "RandomAI Studio" } catch { $e = $_; if ((Test-Path -LiteralPath "$d.old") -and -not (Test-Path -LiteralPath $d)) { Rename-Item -LiteralPath "$d.old" -NewName "RandomAI Studio" -ErrorAction SilentlyContinue }; throw $e }; if (Test-Path -LiteralPath "$d.old") { Rename-Item -LiteralPath "$d.old" -NewName "RandomAI Studio.del" -ErrorAction SilentlyContinue }; if (Test-Path -LiteralPath "$d.del") { Remove-Item -LiteralPath "$d.del" -Recurse -Force -ErrorAction SilentlyContinue }; Write-Output ("in place: " + (Test-Path -LiteralPath "$d\RandomAI Studio.exe") + ", version " + ([string](Get-Content -LiteralPath "$d\version.txt" -TotalCount 1)).Trim()) }'
```

It moves an older copy aside, moves the new one in, and removes the older one. If the new one cannot be moved in,
it puts the older copy back. It worked when the line reads `in place: True, version ...`. If it says a folder is
in use or access is denied, a file of the app is still open, often a File Explorer window on its folder: close
that, and run the same command again. If a second run says there is no fully unpacked copy, run step 2b: with
`up to date: True` this step was already done.

### 2f. Shortcuts, and tidy up

```bash
powershell -NoProfile -Command '& { $d = "$env:LOCALAPPDATA\Programs\RandomAI Studio"; $s = $null; try { $s = New-Object -ComObject WScript.Shell } catch { Write-Output ("no shortcuts: " + $_.Exception.Message) }; if ($s) { foreach ($place in "Programs", "Desktop") { $f = [Environment]::GetFolderPath($place); if ($f) { $l = Join-Path $f "RandomAI Studio.lnk"; try { $k = $s.CreateShortcut($l); $k.TargetPath = "$d\RandomAI Studio.exe"; $k.WorkingDirectory = $d; $k.Description = "Make videos with your own Claude"; $k.Save(); Write-Output ("shortcut: " + $l) } catch { Write-Output ("no shortcut at " + $l + ": " + $_.Exception.Message) } } } } }'
```

```bash
powershell -NoProfile -Command '& { foreach ($x in "$env:TEMP\randomai-studio-checksums.txt", "$env:TEMP\randomai-studio-package.zip", "$env:TEMP\randomai-studio-install.ps1", "$env:TEMP\ras-manual.ps1", "$env:TEMP\ras-manual") { if (Test-Path -LiteralPath $x) { Remove-Item -LiteralPath $x -Recurse -Force -ErrorAction SilentlyContinue } }; Write-Output "tidied" }'
```

```bash
powershell -NoProfile -Command 'Remove-Item -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\RandomAIStudio" -Recurse -Force -ErrorAction SilentlyContinue; Write-Output "done"'
```

The first makes the Start menu and the Desktop shortcut. A line that begins with `no shortcut` is not a failed
install: note it, tell the person the app is in place without that shortcut, and go on. The second removes the two
files you downloaded, and an install script that an older install may have left in the temp folder. The third
removes an "Installed apps" entry that older installs made: it pointed at a script the app's folder no longer
holds.

### If the app is open

Ask first: "RandomAI Studio is open. I need to close it, and a video it is making right now would be lost. May I
close it now? If it is making a video, let it finish and tell me when it is done." Run the line below only when
the person says in so many words that you may close it. If they say a video is being made, or they are not sure,
wait, and ask again when they tell you it is done.

```bash
powershell -NoProfile -Command '& { $n = "RandomAI Studio"; foreach ($x in @(Get-Process -Name $n -ErrorAction SilentlyContinue)) { try { [void]$x.CloseMainWindow() } catch { } }; for ($i = 0; $i -lt 20; $i++) { if (@(Get-Process -Name $n -ErrorAction SilentlyContinue).Count -eq 0) { break }; Start-Sleep -Seconds 1 }; Get-Process -Name $n -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue; Start-Sleep -Seconds 1; Write-Output ("still running: " + @(Get-Process -Name $n -ErrorAction SilentlyContinue).Count) }'
```

It asks the app to close, waits up to 20 seconds, and ends what is still there. Go on when it prints
`still running: 0`.

## 3. Open it, and see that its window is there

Open the app through Windows' own shell, the way a click in the Start menu does (`[char]34` is a double quote: the
path has a space in it). If the app is already open, this brings its window forward:

```bash
powershell -NoProfile -Command 'Start-Process -FilePath "$env:SystemRoot\explorer.exe" -ArgumentList ([char]34 + "$env:LOCALAPPDATA\Programs\RandomAI Studio\RandomAI Studio.exe" + [char]34); Write-Output "asked Windows to open it"'
```

The app writes a small status file when it starts. Read it:

```bash
powershell -NoProfile -Command '& { $s = Get-Content -Raw -LiteralPath "$env:USERPROFILE\.randomai-studio\status.json" | ConvertFrom-Json; $on = [bool]($s.pid -and (Get-Process -Id $s.pid -ErrorAction SilentlyContinue | Where-Object { $_.ProcessName -eq "RandomAI Studio" })); Write-Output ("window: " + $s.window + ", version: " + $s.version + ", app running: " + $on) }'
```

It prints one line, like `window: gate, version: 0.1.16, app running: True`. Wait up to two minutes, reading
it every few seconds, for `app running: True` together with `window: gate` (the Skool login window is on screen)
or `window: main` (the person was already logged in). `window: starting` means it is still coming up: a program
that was just unpacked can wait on a virus scan before it starts. After an install or an update, `version:` must
be the newest one. A line with `app running: False`, or an error that the file is not there or cannot be read,
was not written by the app that is open now: wait and read again.

If it never gets there, run the line that opens the app once more and wait again.

Then read the end of the app's log. Lines that begin with `crash:` say what broke:

```bash
powershell -NoProfile -Command 'Get-Content "$env:USERPROFILE\.randomai-studio\logs\main.log" -Tail 60'
```

The start that sets the data folder up (the first one on version 0.1.9 or later) writes a line that begins with
`data folder:`. It says whether the data of an older copy was carried over, and from where. Later starts and later
updates write no such line, and that is not a fault. A line that begins with `host:` means the app was started
inside another app's container and could not leave it. Quote the ones that are there in the report.

A start that ended before the app's log was open (it handed over to a copy outside your container, or it asked
the person for a normal start) leaves its reason in a small file beside the data folder. If it exists, read it too:

```bash
powershell -NoProfile -Command 'Get-Content "$env:USERPROFILE\.randomai-studio.start.log" -Tail 20'
```

Ask the person: "Do you see the RandomAI Studio window? Does it look right: text readable, nothing black, white
or cut off?" Note their answer in their own words. If a window from Windows or from an antivirus appeared, ask
what it said.

## 4. Tell the person what to do next

Say this, in your own words:

> RandomAI Studio is installed and open. In its window, press **Log in with Skool** and sign in with the account
> you use for RandomAI Community. After that, the Home page walks you through the rest: it checks your tools,
> connects your Claude, and installs your first style.

Do not log in for them and do not open Skool yourself.

**If the person says they are testing the app for the community**, give them these eight things to try, in order,
and tell them not to fight a step that fails: note what they saw and go on to the next one if they can.

> 1. Press **Log in with Skool** and sign in with the account you use for RandomAI Community.
> 2. On Home, **Check your tools**: let the app install what is missing.
> 3. **Connect Claude**: press Sign in and approve it in your browser.
> 4. **Install a style**: choose "Vox-style Motion Graphics with Claude".
> 5. **New project** in that style, about anything. Wait for the preview.
> 6. In the chat, ask for one change, for example "Change the headline to: Hello from Windows".
> 7. **Export**, then **Draft**. A percentage should count up while it exports: note it if none shows.
> 8. Close the app and open it again from the Start menu. See whether you are still logged in and your project
>    is still there.

When a tester comes back, follow **"Test report"** in the main guide
(`https://raw.githubusercontent.com/SattThegod/randomai-studio/main/AGENTS.md`). Add at the end of the report, in a few lines of
their own, what this guide made you note: the language mode, the antivirus ("For a report: the antivirus's name"
below), Smart App Control, which install step failed if one did, and everything that step printed.

## Update and repair

- **Update:** do steps 2a and 2b. With `up to date: True` the copy on the computer is the newest: leave it alone,
  say so, and do step 3 only if the app is not open. Otherwise go on with steps 2c to 2f and step 3. If the app is
  open, ask before step 2e, as "If the app is open" says.
- **Repair:** read the last 60 lines of the log first. If they show a problem inside the app (a tool, Claude not
  connected, a preview that does not build), send the person to Home's system check and do not install again
  (rule 7). Otherwise do steps 2a to 2f also when step 2b says `up to date: True`, and step 3. If the window still
  does not come up, write the report ("The report, when you cannot fix it" in the main guide).
- **After an update, the app's own card may still say a new version is out** until it has looked again: it looks a
  little after it starts and every four hours. The version in the status file is the one that counts.
- The person's videos, settings and Skool login are kept: they live outside the app's own folder.

## Known problems

| What you see | What it means | What to do |
|---|---|---|
| Red text from PowerShell about one of this guide's commands | A mistake in the command, or it was changed on the way | Run it once more exactly as written, on one line. If it is the same, copy the red text exactly and write the report |
| `This script contains malicious content and has been blocked by your antivirus software`, or an antivirus window names one of your commands | The antivirus stopped that one command | Do not try another way around it and do not disable it. Note the step, the antivirus's name and its exact words. Write the report |
| An antivirus names a file `install.ps1` or `randomai-studio-install.ps1` | Until December 2026 the install ran a PowerShell script. Some antivirus programs took it for something harmful, because it downloaded and unpacked a program. This guide no longer uses it | Nothing to allow and nothing to run. A copy an antivirus keeps in quarantine can stay there. Go on with the steps of this guide |
| `curl ended with code 2`, `6`, `7`, `18`, `23`, `28`, `35` or `56` | No connection, GitHub blocked, a network that cuts long downloads, or an earlier download that is still running | Check the connection, wait a minute and run the same step again (step 2c carries on where it stopped; on a slow line that can take a few runs). If it does not get further, the report, with the whole line in it. On an office or school network, say that its proxy may be the cause |
| `curl ended with code 60` | Something on this network or computer reads secure connections, and Windows does not trust its certificate | Do not work around it. Write the report, with the whole line in it |
| `curl ended with code 22` with `404` | The release is being replaced at this moment, or the list from step 2a is stale | Wait a few minutes, then do steps 2a to 2c again |
| `curl.exe is not on this computer` | A Windows 10 older than version 1803: it has no `curl.exe` and no `tar.exe` | Say so plainly and stop: Windows needs its updates first |
| `MISMATCH` | The file arrived damaged or changed (step 2d removed it) | Download it once more (step 2c, then 2d). Twice: stop and write the report. Never install a file that failed this check |
| `tar.exe ended with code`, `RandomAI Studio.exe is missing after unpacking`, or the program is gone after the install | A protection program removed it, or the disk is full (step 1 printed the free space) | Do not disable it and do not unpack another way. Tell the person which program it was: they can restore RandomAI Studio from its quarantine and allow it there themselves (the community's help page shows how). Then do steps 2c to 2f again. If it happens again, write the report |
| The line of step 3 that opens the app ends in an error, or a window says "Smart App Control blocked an app that may be unsafe" | Windows refuses apps without a publisher's signature | It cannot be allowed for one app. Tell the person what step 1 says about the community's help page. If Smart App Control is off and Windows still blocks the app, write the report |
| A window says Windows cannot find `RandomAI Studio.exe`, although step 2e said `in place: True` | The app went into a copy of the folder that only your own session sees ("Inside the Claude desktop app") | Write the report, with the six lines of step 2b in it |
| A blue window "Windows protected your PC" | SmartScreen. Not expected here: files fetched this way carry no download mark | Note its words. What to press is the person's own decision |
| `RandomAI Studio is open. Nothing was changed.` | The app is running | Ask, then close it as "If the app is open" shows, then step 2e again |
| Step 2e or the Remove command says a folder is in use, or access is denied | A file of the app is still open, often a File Explorer window on its folder | Close the app and that window. Run the same command again: it goes on with what is left |
| The app's folder is gone and a folder `RandomAI Studio.old` lies beside where it was | An earlier install was cut off between its two moves | Do steps 2a to 2f: they put a fresh copy in place. If nothing can be downloaded right now, the line under this table puts the earlier copy back |
| The status file says `gate` or `main` but the person sees no window | The window is behind others or on another screen | Run the line of step 3 that opens the app: it brings its window forward |
| A small window says "Please open RandomAI Studio from the Start menu or from its Desktop icon this one time" | The app was started inside your session's container and could not get out of it by itself, and there is older data it will not carry over from in there | Ask the person to do exactly that: open it from the Start menu or the Desktop icon. Then read the status file again. Put the window's words in the report |
| After closing and opening again the app asks for the Skool login again, or its projects and settings are gone | Versions up to 0.1.8 kept their data in AppData, where the app the installer opened and the app opened from the Desktop each got their own copy ("How to run commands here") | Update (above): from version 0.1.9 the data is in the user folder and the older data is carried over at the first start. If it still happens after the update, write the report and quote the log's `data folder:` and `host:` lines |
| The window is all white or all black | The app started but did not draw | Note it. Send the last 60 lines of the log |
| The log has lines that begin with `crash:` | Something inside the app broke | Quote them in the report |
| In the app's chat the AI says it cannot run commands: "This tool is not available inside RandomAI Studio" | Version 0.1.4 refused PowerShell, which Claude Code uses for commands on a computer without Git for Windows | Update (above): from version 0.1.5 the app allows it. If it still happens after the update, write the report and quote the log lines that contain `refused the tool` |
| In the app, "Set up transcription" ends with "Transcription is set up" but the step on Home still offers **Set up** | Versions up to 0.1.5 looked for the speech model in the wrong folder. Transcription itself works | Update (above): from version 0.1.6 the step shows as done by itself. No new set-up is needed |

The line that puts the earlier copy back, for the row about `RandomAI Studio.old`:

```bash
powershell -NoProfile -Command '& { $d = "$env:LOCALAPPDATA\Programs\RandomAI Studio"; if ((Test-Path -LiteralPath "$d.old\RandomAI Studio.exe") -and -not (Test-Path -LiteralPath $d)) { Rename-Item -LiteralPath "$d.old" -NewName "RandomAI Studio"; Write-Output "the earlier copy is back in place" } else { Write-Output "nothing to put back" } }'
```

## For a report: the antivirus's name

Only when you write a report, or after a protection program stepped in:

```bash
powershell -NoProfile -Command 'Write-Output ("antivirus: " + ((Get-CimInstance -Namespace root/SecurityCenter2 -ClassName AntiVirusProduct -ErrorAction SilentlyContinue).displayName -join ", "))'
```

## Remove

Ask first. If the app is open, ask whether you may close it, as "If the app is open" says, and close it. Then:

```bash
powershell -NoProfile -Command '& { $ErrorActionPreference = "Stop"; $d = "$env:LOCALAPPDATA\Programs\RandomAI Studio"; if (@(Get-Process -Name "RandomAI Studio" -ErrorAction SilentlyContinue).Count -gt 0) { throw "RandomAI Studio is open. Nothing was removed." }; foreach ($place in "Programs", "Desktop") { $f = [Environment]::GetFolderPath($place); if ($f) { $l = Join-Path $f "RandomAI Studio.lnk"; if (Test-Path -LiteralPath $l) { Remove-Item -LiteralPath $l -Force } } }; foreach ($x in "$d.old", "$d.del", "$d.new", $d) { if (Test-Path -LiteralPath $x) { Remove-Item -LiteralPath $x -Recurse -Force } }; Remove-Item -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\RandomAIStudio" -Recurse -Force -ErrorAction SilentlyContinue; Write-Output ("app folder still there: " + (Test-Path -LiteralPath $d)) }'
```

It removes the app's folder, its two shortcuts and its "Installed apps" entry if an older install made one, and
ends with `app folder still there: False`. Leave `%USERPROFILE%\RandomAI Studio\` (their videos) and
`%USERPROFILE%\.randomai-studio\` (the app's data; an older copy's is in `%APPDATA%\RandomAI Studio\`) alone
unless they ask in so many words to delete them too.
