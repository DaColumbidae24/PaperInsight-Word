@echo off
title PaperInsight_Launcher

echo ========================================================
echo   Checking if PaperInsight is already running...
echo ========================================================
tasklist /V /FI "IMAGENAME eq cmd.exe" 2>NUL | findstr /I /L /C:"PaperInsight-Word Agent" >NUL
if %ERRORLEVEL% EQU 0 (
    echo [WARNING] PaperInsight-Word is already running. Do not launch duplicates!
    timeout /t 5 >nul
    exit /b 0
)

echo ========================================================
echo   Creating a backup...
echo ========================================================
cd /d "%~dp0" || exit /b 1
:: Create a fresh backup directory and reject directory links.
powershell.exe -NoProfile -NonInteractive -Command ^
    "$ErrorActionPreference = 'Stop';" ^
    "$links = [IO.FileAttributes]::ReparsePoint;" ^
    "if ((Get-Item -LiteralPath . -Force).Attributes -band $links) { exit 1 };" ^
    "$parent = [IO.Directory]::CreateDirectory((Join-Path $PWD.Path 'Backups'));" ^
    "if ($parent.Attributes -band $links) { exit 1 };" ^
    "$name = (Get-Date -Format 'yyyyMMdd_HHmmss_') + [guid]::NewGuid().ToString('N');" ^
    "$backup = New-Item -ItemType Directory -Path (Join-Path $parent.FullName $name);" ^
    "if ($backup.Attributes -band $links) { exit 1 };" ^
    "robocopy.exe . $backup.FullName /E /XJ /R:1 /W:1 /NFL /NDL /NJH /NJS /XD .git Backups Outputs temp __pycache__;" ^
    "if ($LASTEXITCODE -ge 8) { exit 1 }; exit 0"
if errorlevel 1 (
    echo [ERROR] Backup failed. Check directory permissions, links, and available space.
    exit /b 1
)
echo Backup completed.

echo Follow AGENTS.md to process each PDF in Inputs. Skip completed papers unless I request regeneration. Match templates by paper type. Use Codex native vision to inspect the figures and every rendered document page. Extract the original PDF legends independently and cross-check the evidence. Continue authorized local work when verifiable. Ask if classification is ambiguous or additional authorization is needed. Report the Word file and any pending checks for each paper.| clip
if errorlevel 1 (
    echo [ERROR] Could not copy the prompt to the clipboard.
    exit /b 1
)

echo Paste the prompt with Ctrl+V in Codex and press Enter.
set "PATH=%PATH%;C:\Program Files\nodejs;%APPDATA%\npm"

cd /d "%~dp0"

title PaperInsight-Word Agent

call "%APPDATA%\npm\codex.cmd"
pause
