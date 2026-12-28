@echo off
rem ===========================================================================
rem Compilation TASM 5 de pong.asm (Win32 GUI)
rem Double-cliquez ce fichier dans la VM Windows XP.
rem Ajustez TASM_DIR si TASM 5 est installe ailleurs que C:\TASM.
rem ===========================================================================

setlocal
cd /d "%~dp0"

set TASM_DIR=C:\TASM
if exist "%TASM_DIR%\BIN\tasm32.exe" set PATH=%TASM_DIR%\BIN;%PATH%

set IMPORT32=import32.lib
if exist "%TASM_DIR%\LIB\import32.lib" set IMPORT32=%TASM_DIR%\LIB\import32.lib

if not exist pong.asm (
    echo pong.asm est introuvable dans %CD%
    goto err
)
if not exist pong.rc (
    echo pong.rc est introuvable dans %CD%
    goto err
)
if not exist pong.ico (
    echo pong.ico est introuvable dans %CD%
    goto err
)

echo Dossier : %CD%
echo.
echo [1/3] Compilation des ressources...
brcc32 pong.rc
if errorlevel 1 goto err

echo [2/3] Assemblage de pong.asm...
tasm32 /ml /m3 /z pong.asm
if errorlevel 1 goto err

echo [3/3] Edition de liens...
tlink32 /Tpe /aa /c /x pong.obj,pong.exe,,"%IMPORT32%",,pong.res
if errorlevel 1 goto err

rem Extension en minuscules (partage reseau sensible a la casse)
if exist PONG.EXE (
    ren PONG.EXE _pong_.exe
    ren _pong_.exe pong.exe
) else if exist pong.EXE (
    ren pong.EXE _pong_.exe
    ren _pong_.exe pong.exe
)

if exist pong.obj del pong.obj
if exist pong.map del pong.map
if exist pong.res del pong.res

echo.
echo Succes : pong.exe a ete cree.
goto end

:err
echo.
echo Echec de la compilation.
echo Verifiez que brcc32, tasm32, tlink32 et import32.lib sont accessibles.
echo TASM_DIR actuel : %TASM_DIR%
pause
exit /b 1

:end
echo.
pause
endlocal