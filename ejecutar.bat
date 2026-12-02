@echo off
setlocal EnableExtensions DisableDelayedExpansion

rem Project configuration. Use a unique PROJECT_ID for each project.
set "PROJECT_ID=python-windows-launcher-demo"
set "SCRIPT=main.py"
set "REQ=requirements.txt"
set "EXIT_CODE=1"

rem Run from the launcher folder, including paths containing spaces.
pushd "%~dp0" || goto :folder_error
if not defined USERPROFILE goto :profile_error
set "VENV=%USERPROFILE%\.venvs\%PROJECT_ID%"
set "VENV_PY=%VENV%\Scripts\python.exe"
set "PIP_DISABLE_PIP_VERSION_CHECK=1"

echo === %PROJECT_ID% ===
if not exist "%SCRIPT%" (
    echo ERROR: No se encuentra %SCRIPT% junto al BAT.
    goto :fail
)
if not exist "%REQ%" (
    echo ERROR: No se encuentra %REQ% junto al BAT.
    goto :fail
)
if exist "%VENV_PY%" goto :reuse_venv

echo Creando entorno virtual local...
where py.exe >nul 2>&1
if errorlevel 1 goto :create_with_python
py -3 -m venv "%VENV%"
if errorlevel 1 goto :fail
goto :check_venv

:create_with_python
where python.exe >nul 2>&1
if errorlevel 1 (
    echo ERROR: Python 3 no esta disponible en Windows.
    goto :fail
)
python -m venv "%VENV%"
if errorlevel 1 goto :fail
goto :check_venv

:reuse_venv
echo Reutilizando entorno virtual local...

:check_venv
"%VENV_PY%" -c "import sys; sys.exit(0 if sys.prefix != sys.base_prefix else 1)" >nul 2>&1
if errorlevel 1 (
    echo ERROR: El entorno virtual local no funciona.
    echo Si necesitas reconstruirlo, cierra otros procesos que lo usen
    echo y elimina solo esta carpeta:
    echo "%VENV%"
    echo Despues vuelve a ejecutar este BAT.
    goto :fail
)

echo Comprobando dependencias...
"%VENV_PY%" -m pip install -r "%REQ%"
if errorlevel 1 goto :fail

echo.
echo Ejecutando %SCRIPT%...
"%VENV_PY%" "%SCRIPT%"
set "EXIT_CODE=%ERRORLEVEL%"
if not "%EXIT_CODE%"=="0" goto :fail

echo.
echo Script finalizado con codigo de salida 0.
goto :finish

:profile_error
echo ERROR: USERPROFILE no esta definido.
goto :fail

:fail
echo.
echo ERROR: Ejecucion no completada. Codigo de salida %EXIT_CODE%.

:finish
popd
pause
exit /b %EXIT_CODE%

:folder_error
echo ERROR: No se ha podido acceder a la carpeta del BAT.
pause
exit /b 1
