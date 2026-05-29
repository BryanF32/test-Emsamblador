@echo off
setlocal

set "MASM_DIR=C:\masm32"
set "SOURCE=HolaMundoSimple.asm"
set "OUTPUT=HolaMundoSimple"

cd /d "%~dp0"

echo Compilando %SOURCE%...
"%MASM_DIR%\bin\ml" /c /coff "%SOURCE%"

if %ERRORLEVEL% NEQ 0 (
    echo ERROR: La compilacion fallo
    pause
    exit /b 1
)

echo Enlazando...
"%MASM_DIR%\bin\link" /subsystem:windows "%OUTPUT%.obj" ^
    "%MASM_DIR%\lib\kernel32.lib" ^
    "%MASM_DIR%\lib\user32.lib"

if %ERRORLEVEL% NEQ 0 (
    echo ERROR: El enlazado fallo
    echo.
    echo Intentando con librerias del sistema...
    echo.
    
    "%MASM_DIR%\bin\link" /subsystem:windows "%OUTPUT%.obj" ^
        "C:\Windows\System32\kernel32.lib" ^
        "C:\Windows\System32\user32.lib"
    
    if %ERRORLEVEL% NEQ 0 (
        echo ERROR: El enlazado fallo incluso con librerias del sistema
        pause
        exit /b 1
    )
)

echo Ejecutando...
"%OUTPUT%.exe"
endlocal