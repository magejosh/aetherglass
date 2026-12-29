@echo off
setlocal
for %%G in (godot4.exe godot.exe) do if not defined GODOT set "GODOT=%%~$PATH:G"
if not defined GODOT if exist "C:\Godot\4.8-stable\Godot_v4.8-stable_win64.exe" set "GODOT=C:\Godot\4.8-stable\Godot_v4.8-stable_win64.exe"
for %%V in (dev7 dev6) do if not defined GODOT (
  if exist "C:\Godot\4.8-%%V-mono\Godot_v4.8-%%V_mono_win64\Godot_v4.8-%%V_mono_win64.exe" set "GODOT=C:\Godot\4.8-%%V-mono\Godot_v4.8-%%V_mono_win64\Godot_v4.8-%%V_mono_win64.exe"
)
if not exist "%GODOT%" (
  echo Set GODOT to the full path of your Godot 4 executable or open demo/showcase/showcase.tscn in your installed editor.
  pause
  exit /b 1
)
if /I "%~1"=="--editor" (
  echo Opening the Widget Showcase in the Godot editor. Press F6 to play.
  start "" "%GODOT%" --path "%~dp0." %* res://demo/showcase/showcase.tscn
  exit /b
)
findstr /C:"AetherglassProgressBar" "%~dp0.godot\global_script_class_cache.cfg" >nul 2>&1
if not errorlevel 1 if exist "%~dp0.godot\imported\aetherglass.png-*.ctex" if exist "%~dp0.godot\imported\patterns.webp-*.ctex" goto play
echo Importing Aetherglass for first use or upgrade...
start "" /wait "%GODOT%" --headless --editor --path "%~dp0." --import --quit
if errorlevel 1 (
  echo Import failed. Run this launcher with --editor for details.
  pause
  exit /b 1
)
:play
echo Starting the Widget Showcase. Use --editor to edit it instead.
start "" "%GODOT%" --path "%~dp0." %*
