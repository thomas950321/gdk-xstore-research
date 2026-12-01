@echo off
setlocal
cd /d "%~dp0"
set "MH=%~dp0minhook"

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
cl /nologo /c /O2 /EHsc /I"%MH%\include" /I"%~dp0." /Fo"OnlineFix64.obj" "OnlineFix64.cpp" || exit /b 1
cl /nologo /c /O2 /I"%MH%\include" /Fo"hook.obj" "%MH%\src\hook.c" || exit /b 1
cl /nologo /c /O2 /I"%MH%\include" /Fo"buffer.obj" "%MH%\src\buffer.c" || exit /b 1
cl /nologo /c /O2 /I"%MH%\include" /Fo"trampoline.obj" "%MH%\src\trampoline.c" || exit /b 1
cl /nologo /c /O2 /I"%MH%\include" /Fo"hde64.obj" "%MH%\src\hde\hde64.c" || exit /b 1
link /nologo /DLL /OUT:"OnlineFix64.dll" OnlineFix64.obj hook.obj buffer.obj trampoline.obj hde64.obj kernel32.lib user32.lib || exit /b 1
echo [OK] Built OnlineFix64.dll
