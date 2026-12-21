@echo off
setlocal
cd /d "%~dp0"
echo ==============================================
echo NUQTA - Prepare, Test and Build Android
echo ==============================================

rem Use the Android Studio JBR found on this machine, if available.
if exist "C:\Program Files\Android\Android Studio1\jbr\bin\java.exe" (
  set "JAVA_HOME=C:\Program Files\Android\Android Studio1\jbr"
  set "PATH=%JAVA_HOME%\bin;%PATH%"
)
if defined JAVA_HOME (
  call flutter config --jdk-dir="%JAVA_HOME%"
)

where flutter >nul 2>nul
if errorlevel 1 (
  echo ERROR: Flutter was not found in PATH.
  echo Open a new terminal after configuring Flutter, then run this file again.
  pause
  exit /b 1
)

echo [0/5] Accept Android SDK licenses...
call flutter doctor --android-licenses
if errorlevel 1 goto failed

echo [1/5] Flutter dependencies...
call flutter pub get
if errorlevel 1 goto failed

echo [2/5] Static analysis...
call flutter analyze --no-fatal-infos
if errorlevel 1 goto failed

echo [3/5] Curriculum and scoring tests...
call flutter test
if errorlevel 1 goto failed

echo [4/5] Building release APK...
call flutter build apk --release
if errorlevel 1 goto failed

echo.
echo SUCCESS! APK created at:
echo %CD%\build\app\outputs\flutter-apk\app-release.apk
explorer "%CD%\build\app\outputs\flutter-apk"
pause
exit /b 0

:failed
echo.
echo BUILD STOPPED. Read the error above and fix it before continuing.
pause
exit /b 1
