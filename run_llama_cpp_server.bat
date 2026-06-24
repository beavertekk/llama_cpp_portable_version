@echo off
setlocal EnableDelayedExpansion
title Llama.cpp Portable Server (Dynamic Router Mode)

:: ======== Configuration ========
set "LLAMA_BIN=%~dp0bin"
:: ======== Models path ========
set "LLAMA_MODELS=models"

set "LLAMA_HOST=0.0.0.0"
set "LLAMA_PORT=11434"
set "CUDA_VISIBLE_DEVICES=0"
set "GPU_LAYERS=99"

:: Fictitious user profile for complete isolation
set "USERPROFILE=%~dp0fake_userprofile"

cls
echo ==================================================
echo     Llama.cpp Portable Server - Router Mode
echo ==================================================
echo.

:: Checking for the existence of templates (at the root or in subfolders)
set "MODEL_FOUND=0"
for /r "%LLAMA_MODELS%" %%f in (*.gguf) do (
    set "MODEL_FOUND=1"
)

if "!MODEL_FOUND!"=="0" (
    echo [!] No .gguf files founded in %LLAMA_MODELS% or subdirectory.
    echo Remember to copy your templates there before relaunching.
    echo.
    pause
    exit /b
)

echo Detected models that will be available in the UI :
echo --------------------------------------------------
:: Recursive scan to also display patterns in subfolders
for /r "%LLAMA_MODELS%" %%f in (*.gguf) do (
    :: Avoid displaying the mmproj file if it ends with .gguf
    echo %%~nxf | findstr /i "mmproj" >nul
    if errorlevel 1 (
        echo [-] %%~nxf
    )
)
echo --------------------------------------------------
echo.

:: ======== Launch in Router Mode ========
echo ==================================================
echo     Starting Llama.cpp Portable (GPU Enabled)
echo ==================================================
echo [+] Server Host : %LLAMA_HOST%:%LLAMA_PORT%
echo [+] Directory   : %LLAMA_MODELS%
echo [!] Models will be loaded dynamically by Open WebUI.
echo [!] Keep this window open.
echo ==================================================
echo.

:: Note: The `--mmproj` argument has been removed. Use `--models-autoload`,
:: llama-server automatically searches for "mmproj-model-f16.gguf"
:: in the same folder as the loaded .gguf file.
"%LLAMA_BIN%\llama-server.exe" ^
--host %LLAMA_HOST% ^
--port %LLAMA_PORT% ^
--models-dir "%LLAMA_MODELS%" ^
--models-autoload ^
--models-max 1 ^
--gpu-layers %GPU_LAYERS% ^
--flash-attn auto ^
-c 8192 ^
-n -1 ^
-np 1

echo.
echo ==================================================
echo Server stopped.
echo ==================================================
pause
