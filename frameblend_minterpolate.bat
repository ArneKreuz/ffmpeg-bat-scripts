@echo off
setlocal

:: ============================================================
::  FRAME BLEND - MINTERPOLATE (Motion-compensated blend -> 60fps)
::  Drag and drop an MP4 onto this .bat file to process it.
::
::  NOTE: This is significantly slower than tmix.
::        Best for cinematic/film-like motion blur.
::        May produce artifacts on complex/fast scenes.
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
set OUTPUT=%OUTDIR%%BASENAME%_minterp_60fps.mp4

echo Input:  %INPUT%
echo Output: %OUTPUT%
echo.
echo WARNING: minterpolate is slow. Large files will take a long time.
echo.

:: ----------------------------------------------------------------
::  Filter breakdown:
::    fps=60        - target output framerate
::    mi_mode=blend - blend frames rather than insert interpolated ones
::    mc_mode=aobmc - Adaptive Overlapped Block Motion Compensation
::    me_mode=bidir - bidirectional motion estimation (uses future frames too)
::    vsbmc=1       - variable-size block motion compensation (more detail)
:: ----------------------------------------------------------------

echo Running minterpolate frame blend...
echo.

ffmpeg -i "%INPUT%" ^
  -vf "minterpolate=fps=60:mi_mode=blend:mc_mode=aobmc:me_mode=bidir:vsbmc=1" ^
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
