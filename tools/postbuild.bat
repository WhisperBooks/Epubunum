@echo off
rem Post-build step of EpubReader and EpubBuilder on Win64 (their .dproj's
rem PostBuildEvent): the libraries the program needs are copied next to
rem it, so its output folder is complete - for a Steam depot as it is.
rem
rem   tools\postbuild.bat PROGRAM CONFIG OUTPUT_FOLDER [PROJECT_FOLDER]
rem
rem   OUTPUT_FOLDER may be relative ($(OUTPUTDIR) is .\Win64\Steam\ when
rem   the project's output path is): it is taken from PROJECT_FOLDER, else
rem   from the current folder.
rem
rem   EpubReader   FFmpeg (av*, sw*, postproc*) and its licence texts, and
rem                its Steam Input files (demos\EpubReader\steaminput ->
rem                steaminput\ beside the program; every configuration)
rem   EpubBuilder  the same Steam Input files (its pad uses the reader's
rem                actions); whisper.cpp, ggml, FFmpeg and their licences:
rem                Steam / SteamDebug - the CPU and Vulkan backends only
rem                (CUDA and ROCm are to be free DLC; owner 2026-11-17);
rem                Debug / Release - all of redistributable_bin\Win64,
rem                CUDA and ROCm included (for testing every device)
rem   Steam / SteamDebug also get steam_api64.dll
rem   EpubReader also gets the pads' pictures (tools\render_pad.py renders
rem   them into art\pads\render - git-ignored) as pads\ beside it, every
rem   configuration (zip 622); none rendered: a warning
rem   EpubBuilder also gets the repository's media\ folder - its reference
rem   texts, recordings and their EPUBs (the builder looks in media\
rem   beside the program first) - in every configuration, mirrored: files
rem   no longer in the repository's media\ leave the output's too
rem
rem CUDA and ROCm files are told apart by the names tools\redist-package.ps1
rem uses for its cuda and rocm parts. Copies are robocopy's: files already
rem there and unchanged are not copied again.
rem A missing redistributable_bin\Win64 fails the Steam configurations (a
rem depot must be complete) and is a warning only in Debug / Release (the
rem libraries may be on PATH).
setlocal
rem the repository's folder, without "tools\.." in the messages
for %%I in ("%~dp0..") do set "ROOT=%%~fI"
set "SRC=%ROOT%\redistributable_bin\Win64"
set "PROG=%~1"
set "CFG=%~2"
set "OUT=%~3"
set "PROJ=%~4"
if "%OUT%"=="" goto usage
rem a relative output folder is the project's (not the IDE's current one)
if not "%PROJ%"=="" if not "%OUT:~1,1%"==":" if not "%OUT:~0,2%"=="\\" set "OUT=%PROJ%\%OUT%"
rem the full name, without ".\" and without the trailing backslash robocopy
rem would read as escaping the closing quote
if not "%OUT:~-1%"=="\" set "OUT=%OUT%\"
for %%I in ("%OUT%.") do set "OUT=%%~fI"
if not exist "%OUT%\" (
  echo postbuild: no folder %OUT%
  exit /b 1
)
set STEAM=0
if /i "%CFG:~0,5%"=="Steam" set STEAM=1
set "RC=/njh /njs /nfl /ndl /np"

rem both programs, every configuration, libraries or not: Steam reads the
rem Steam Input files from the depot (one manifest per Steam app - the
rem builder's pad uses the reader's actions, zip 148)
if /i "%PROG%"=="EpubReader" call :steaminput
if /i "%PROG%"=="EpubBuilder" call :steaminput
rem the reader's pads' pictures for its Controls page (zip 622)
if /i "%PROG%"=="EpubReader" call :pads

if not exist "%SRC%\avutil-60.dll" goto nolibs
if /i "%PROG%"=="EpubReader" goto reader
if /i "%PROG%"=="EpubBuilder" goto builder
goto usage

:reader
set "STEP=FFmpeg's DLLs"
robocopy "%SRC%" "%OUT%" av*.dll sw*.dll postproc*.dll %RC% >nul
if errorlevel 8 goto failed
call :licences FFmpeg-*
echo postbuild: FFmpeg copied to %OUT%
goto steam

:builder
if "%STEAM%"=="1" goto buildercore
set "STEP=the libraries"
rem no programs: whisper.cpp and FFmpeg are used through their DLLs only
rem (ffmpeg.exe, ffplay.exe, ffprobe.exe and whisper's tools are never run)
robocopy "%SRC%" "%OUT%" /e /xf README.md *.exe %RC% >nul
if errorlevel 8 goto failed
echo postbuild: whisper.cpp (every backend) and FFmpeg copied to %OUT%
call :media
goto steam

:buildercore
rem CPU + Vulkan: everything but the cuda and rocm parts (their DLLs,
rem rocBLAS / hipBLASLt kernel folders and licence texts)
set "STEP=the libraries (CPU and Vulkan)"
robocopy "%SRC%" "%OUT%" /e /xd rocblas hipblaslt /xf README.md *.exe ggml-cuda.dll cudart64_*.dll cublas64_*.dll cublasLt64_*.dll nvrtc*.dll ggml-hip.dll amdhip64*.dll amd_comgr*.dll hiprtc*.dll hipblas*.dll hipblaslt*.dll rocblas*.dll rocsolver*.dll libhipblas*.dll CUDA-* ROCm-* %RC% >nul
if errorlevel 8 goto failed
echo postbuild: whisper.cpp (CPU and Vulkan) and FFmpeg copied to %OUT%
call :media
goto steam

:nolibs
if "%STEAM%"=="1" (
  echo postbuild: no libraries in %SRC% - run tools\redist.bat collect first
  exit /b 1
)
echo postbuild: warning - no libraries in %SRC%, none copied; tools\redist.bat collect fills it
goto steam

:steam
if "%STEAM%"=="0" exit /b 0
if not exist "%ROOT%\redistributable_bin\steam\win64\steam_api64.dll" (
  echo postbuild: no redistributable_bin\steam\win64\steam_api64.dll - copy it from TSteamAPI's redistributable_bin\win64
  exit /b 1
)
set "STEP=steam_api64.dll"
copy /y "%ROOT%\redistributable_bin\steam\win64\steam_api64.dll" "%OUT%\" >nul || goto failed
echo postbuild: steam_api64.dll copied to %OUT%
exit /b 0

:failed
rem robocopy: 8 = some files not copied (in use? the program still
rem running), 16 = a folder missing or not readable
echo postbuild: copying %STEP% from %SRC% to %OUT% failed (code %errorlevel%)
exit /b 1

:media
rem EpubBuilder's reference texts (uCalibration's REFERENCE_TEXTS): the
rem repository's media\ folder - the recordings git-ignored (the owner's
rem copies), their EPUBs committed - mirrored, so no file is named here
rem and one taken out of the repository leaves the output too. A warning
rem when there is no recording: the calibration then asks for one
if not exist "%ROOT%\media\*.m4b" (
  echo postbuild: warning - no recordings in %ROOT%\media: the calibration will ask for one
  exit /b 0
)
robocopy "%ROOT%\media" "%OUT%\media" /mir /xf .gitignore %RC% >nul
if errorlevel 8 (
  echo postbuild: warning - media\ not copied ^(code %errorlevel%^)
  exit /b 0
)
echo postbuild: media\ ^(the reference texts^) copied to %OUT%\media
exit /b 0

:pads
rem the Controls page's pictures of the pads (art\pads\README.md): rendered
rem by the owner, mirrored - a picture no longer rendered leaves pads\ too
if not exist "%ROOT%\art\pads\render\*.png" (
  echo postbuild: warning - no pictures in %ROOT%\art\pads\render: the Controls page shows no pad ^(tools\render_pad.py^)
  exit /b 0
)
robocopy "%ROOT%\art\pads\render" "%OUT%\pads" *.png /mir %RC% >nul
if errorlevel 8 (
  echo postbuild: warning - pads not copied ^(code %errorlevel%^)
  exit /b 0
)
echo postbuild: pads ^(the Controls page's pictures^) copied to %OUT%\pads
exit /b 0

:steaminput
rem EpubReader's action manifest and layouts (tools\gen_reader_input.py):
rem in the depot, where the partner site's "Custom Configuration (Bundled
rem with Game)" names them - Steam may read them before the program runs
if not exist "%ROOT%\demos\EpubReader\steaminput\epubreader_controllers.vdf" (
  echo postbuild: warning - no demos\EpubReader\steaminput: run tools\gen_reader_input.py
  exit /b 0
)
robocopy "%ROOT%\demos\EpubReader\steaminput" "%OUT%\steaminput" /e %RC% >nul
if errorlevel 8 (
  echo postbuild: warning - steaminput not copied ^(code %errorlevel%^)
  exit /b 0
)
echo postbuild: steaminput copied to %OUT%\steaminput
exit /b 0

:licences
rem the licence texts matching %1, when redistributable_bin\Win64 has a
rem licences folder (tools\redist.bat collect makes it; a folder filled
rem by hand may have none - a warning, not a failure)
if not exist "%SRC%\licences\" (
  echo postbuild: warning - no %SRC%\licences, no licence texts copied ^(tools\redist.bat collect adds them^)
  exit /b 0
)
robocopy "%SRC%\licences" "%OUT%\licences" %1 %RC% >nul
if errorlevel 8 echo postbuild: warning - licence texts not copied ^(code %errorlevel%^)
exit /b 0

:usage
echo tools\postbuild.bat EpubReader^|EpubBuilder CONFIG OUTPUT_FOLDER [PROJECT_FOLDER]
exit /b 1
