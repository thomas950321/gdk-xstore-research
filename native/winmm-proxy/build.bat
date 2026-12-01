@echo off
setlocal
cd /d "%~dp0"

set "VSWHERE=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe"
set "VCVARS="
if exist "%VSWHERE%" (
    for /f "usebackq delims=" %%I in (`"%VSWHERE%" -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath`) do (
        if exist "%%I\VC\Auxiliary\Build\vcvars64.bat" set "VCVARS=%%I\VC\Auxiliary\Build\vcvars64.bat"
    )
)
if not defined VCVARS (
    echo [ERROR] Could not locate Visual Studio x64 build tools ^(vcvars64.bat^).
    exit /b 1
)

call "%VCVARS%" >nul
ml64.exe /c /nologo /Fo"winmm_proxy.obj" "winmm_proxy.asm" || exit /b 1
cl /nologo /c /O2 /Fo"winmm_proxy_c.obj" "winmm_proxy.c" || exit /b 1
link /nologo /DLL /DEF:"winmm_proxy.def" /OUT:"winmm.dll" "winmm_proxy.obj" "winmm_proxy_c.obj" kernel32.lib user32.lib || exit /b 1
echo [OK] Built winmm.dll
