@echo off
echo ========================================================
echo running
echo ========================================================

"C:\Program Files\Microsoft Visual Studio\2022\Community\MSBuild\Current\Bin\MSBuild.exe" output\c\codegen\main.sln /p:Configuration=Release /p:Platform=x64
if %errorlevel% neq 0 (
    echo [ERROR] MSBuild compilation failed!
    pause
    exit /b %errorlevel%
)

editbin.exe /subsystem:windows output\c\codegen\x64\Release\Kernel.exe

echo ========================================================
echo complete
echo ========================================================