@echo off
setlocal
cd /d "%~dp0"

where flutter >nul 2>nul
if errorlevel 1 (echo Flutter SDK is not installed or not in PATH.& goto :fail)
if not exist lib\main.dart (echo Run this script from the Flutter project root.& goto :fail)
if not exist android\app\src\main\AndroidManifest.xml (echo Missing android\app\src\main\AndroidManifest.xml.& goto :fail)
if not exist android\app\src\main\kotlin\com\example\esp32voucher\MainActivity.kt (echo Missing Android Bluetooth MainActivity.kt.& goto :fail)

set "TEMP_NATIVE=%TEMP%\esp32_voucher_native"
if exist "%TEMP_NATIVE%" rmdir /s /q "%TEMP_NATIVE%"
mkdir "%TEMP_NATIVE%"
if errorlevel 1 goto :fail
copy /y android\app\src\main\AndroidManifest.xml "%TEMP_NATIVE%\AndroidManifest.xml" >nul
if errorlevel 1 goto :fail
copy /y android\app\src\main\kotlin\com\example\esp32voucher\MainActivity.kt "%TEMP_NATIVE%\MainActivity.kt" >nul
if errorlevel 1 goto :fail
copy /y pubspec.yaml "%TEMP_NATIVE%\pubspec.yaml" >nul
if errorlevel 1 goto :fail
if exist analysis_options.yaml copy /y analysis_options.yaml "%TEMP_NATIVE%\analysis_options.yaml" >nul
if exist test xcopy test "%TEMP_NATIVE%\test\" /E /I /Y >nul

if exist android rmdir /s /q android
flutter create --platforms=android --org com.example --project-name esp32voucher .
if errorlevel 1 goto :fail
copy /y "%TEMP_NATIVE%\pubspec.yaml" pubspec.yaml >nul
if errorlevel 1 goto :fail
copy /y "%TEMP_NATIVE%\AndroidManifest.xml" android\app\src\main\AndroidManifest.xml >nul
if errorlevel 1 goto :fail
if not exist android\app\src\main\kotlin\com\example\esp32voucher mkdir android\app\src\main\kotlin\com\example\esp32voucher
copy /y "%TEMP_NATIVE%\MainActivity.kt" android\app\src\main\kotlin\com\example\esp32voucher\MainActivity.kt >nul
if errorlevel 1 goto :fail
if exist analysis_options.yaml del /q analysis_options.yaml
if exist "%TEMP_NATIVE%\analysis_options.yaml" copy /y "%TEMP_NATIVE%\analysis_options.yaml" analysis_options.yaml >nul
if exist test rmdir /s /q test
if exist "%TEMP_NATIVE%\test" xcopy "%TEMP_NATIVE%\test" test\ /E /I /Y >nul

echo Resolving Flutter packages...
flutter pub get
if errorlevel 1 goto :fail
dart format lib
if errorlevel 1 goto :fail
flutter analyze
if errorlevel 1 goto :fail
flutter build apk --release
if errorlevel 1 goto :fail

echo.
echo APK created: build\app\outputs\flutter-apk\app-release.apk
echo You can install this APK on an Android device.
pause
exit /b 0

:fail
echo.
echo Flutter scaffold/build failed. No successful APK is confirmed; review the error above.
pause
exit /b 1
