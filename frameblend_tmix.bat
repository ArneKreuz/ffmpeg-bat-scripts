@echo off
setlocal

:: ============================================================
::  FRAME BLEND - TMIX (Average blend, 180fps or 360fps -> 60fps)
::  Drag and drop an MP4 onto this .bat file to process it.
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
set OUTPUT=%OUTDIR%%BASENAME%_tmix_60fps.mp4

echo Input:  %INPUT%
echo Output: %OUTPUT%
echo.

:: ---- Choose your source framerate by uncommenting one block ----

:: 180fps -> 60fps (blend 3 frames equally)
set FRAMES=3
set WEIGHTS=1 1 1

:: 360fps -> 60fps (blend 6 frames equally) - uncomment below and comment above
:: set FRAMES=6
:: set WEIGHTS=1 1 1 1 1 1

:: ----------------------------------------------------------------

echo Running tmix frame blend (%FRAMES% frames)...
echo.

ffmpeg -i "%INPUT%" ^
  -vf "tmix=frames=%FRAMES%:weights='%WEIGHTS%',fps=60" ^
  -c:v libx264 ^
  -crf 18 ^
  -preset slow ^
  -pix_fmt yuv420p ^
  -movflags +faststart ^
  "%OUTPUT%"

if %errorlevel%==0 (
    echo.
    echo Done! Output saved to:
    echo %OUTPUT%
) else (
    echo.
    echo FFmpeg encountered an error. Make sure ffmpeg.exe is in your PATH.
)

pause
