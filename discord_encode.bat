@echo off
setlocal enabledelayedexpansion

:: ============================================================
::  DISCORD ENCODE - 2-Pass, file-size targeted
::  Drag and drop an MP4 onto this .bat file to process it.
::
::  Targets 16MB by default.
::  Change TARGET_MB below if you want a different size.
::  Audio is kept at 128k AAC (subtracted from budget).
:: ============================================================

if "%~1"=="" (
    echo No file dragged onto this script.
    echo Please drag and drop an MP4 file onto this .bat
    pause
    exit /b
)

set INPUT=%~1
set BASENAME=%~n1
set OUTDIR=%~dp1
set OUTPUT=%OUTDIR%%BASENAME%_discord.mp4

:: ---- Config ----
set TARGET_MB=16
set AUDIO_KBPS=128
:: ----------------

echo Input:  %INPUT%
echo Output: %OUTPUT%
echo Target: %TARGET_MB%MB
echo.

:: Get duration in seconds using ffprobe
for /f "delims=" %%A in ('ffprobe -v error -show_entries format^=duration -of default^=noprint_wrappers^=1:nokey^=1 "%INPUT%"') do set DURATION_RAW=%%A

:: Round duration to integer seconds (ceiling)
for /f "tokens=1 delims=." %%A in ("!DURATION_RAW!") do set DURATION=%%A
set /a DURATION+=1

echo Detected duration: %DURATION% seconds
echo.

:: Calculate target video bitrate
:: Formula: ((TARGET_MB * 8000) / duration) - audio_kbps
set /a TOTAL_KBPS=(%TARGET_MB% * 8000) / %DURATION%
set /a VIDEO_KBPS=%TOTAL_KBPS% - %AUDIO_KBPS%

if %VIDEO_KBPS% LEQ 0 (
    echo ERROR: Clip is too long to fit in %TARGET_MB%MB with audio.
    echo Try increasing TARGET_MB or trimming the clip.
    pause
    exit /b
)

echo Target total bitrate: %TOTAL_KBPS% kbps
echo Target video bitrate: %VIDEO_KBPS% kbps
echo Target audio bitrate: %AUDIO_KBPS% kbps
echo.

:: Temp passlog location
set PASSLOG=%TEMP%\ffmpeg2pass_%BASENAME%

echo Running Pass 1...
ffmpeg -y -i "%INPUT%" ^
  -c:v libx264 ^
  -b:v %VIDEO_KBPS%k ^
  -pass 1 ^
  -passlogfile "%PASSLOG%" ^
  -an ^
  -f null NUL

if %errorlevel% neq 0 (
    echo Pass 1 failed.
    pause
    exit /b
)

echo.
echo Running Pass 2...
ffmpeg -i "%INPUT%" ^
  -c:v libx264 ^
  -b:v %VIDEO_KBPS%k ^
  -pass 2 ^
  -passlogfile "%PASSLOG%" ^
  -c:a aac ^
  -b:a %AUDIO_KBPS%k ^
  -pix_fmt yuv420p ^
  -movflags +faststart ^
  -profile:v high ^
  -level 4.1 ^
  -vf scale=1280:720 ^
  "%OUTPUT%"

:: Clean up pass log files
del "%PASSLOG%-0.log" 2>nul
del "%PASSLOG%-0.log.mbtree" 2>nul

if %errorlevel%==0 (
    echo.
    echo Done! Output saved to:
    echo %OUTPUT%
    echo.
    echo Estimated size: ~%TARGET_MB%MB ^(actual may vary slightly^)
) else (
    echo.
    echo FFmpeg encountered an error. Make sure ffmpeg.exe is in your PATH.
)

pause
