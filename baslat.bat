@echo off
setlocal EnableExtensions
cd /d "%~dp0"
chcp 65001 >nul
title Yanibasi - Baslatici

rem ---------------------------------------------------------------------
rem  TEK TIKLA CALISTIRMA.
rem
rem  NEDEN BU DOSYA VAR: README ve ANA-PLAN 9'daki komutlari (Supabase,
rem  ortam dosyasi, cihaz, flutter run) ezberlemeden, ayni sirayla ve ayni
rem  kontrollerle calistirmak icin. Uc yol var:
rem
rem    [1] Gelistirme : yerel Supabase + .env.local.json, debug (sicak yenileme)
rem    [2] Demo       : bulut demo projesi + .env.demo.json, --release
rem    [3] Galeri     : lib\main_gorunumler.dart, Supabase GEREKMEZ
rem
rem  FLUTTER SURUMU: proje 3.47.7 ister (pubspec: sdk ^3.13.5). Eski surumle
rem  `pub get` zaten duser; bu yuzden surum en basta denetlenir ve uymazsa
rem  durulur. Global Flutter DEGISTIRILMEZ (CLAUDE.md "Ortam"); 3.47.7 ayri
rem  klasore ya da FVM ile kurulur, bu dosya onu asagidaki sirayla bulur.
rem
rem  TELEFON + YEREL SUPABASE: .env.local.json emulator adresini (10.0.2.2)
rem  tutar; gercek telefonda bu adres hicbir yere gitmez. `adb reverse`
rem  telefonun 127.0.0.1:54321'ini BU bilgisayara baglar ve adres
rem  --dart-define ile ezilir (flutter_tools: --dart-define, dosyadaki ayni
rem  anahtardan onceliklidir). Wi-Fi, IP ve guvenlik duvari devreye girmez.
rem  Dosyada baska bir adres (orn. bilgisayarin IP'si) yaziyorsa ona dokunulmaz.
rem
rem  Metinlerde Turkce karakter YOK: cmd penceresi onlari bozuk gosteriyor.
rem  Bu dosya CRLF satir sonuyla kalmali (.gitattributes): LF'li .bat'ta cmd
rem  cok satirli parantez bloklarini bozabiliyor.
rem ---------------------------------------------------------------------

:menu
cls
echo.
echo   YANIBASI - BASLATICI
echo   ====================
echo.
echo     [1]  Gelistirme   ^(yerel Supabase, sicak yenileme^)
echo     [2]  Demo         ^(bulut demo projesi, release^)
echo     [3]  Galeri       ^(gorunumler, Supabase gerekmez^)
echo     [0]  Cikis
echo.
set "SECIM="
set /p SECIM=  Secim (1-3):

if "%SECIM%"=="1" goto gelistirme
if "%SECIM%"=="2" goto demo
if "%SECIM%"=="3" goto galeri
if "%SECIM%"=="0" exit /b 0
rem  BOS GIRDI KORUMASI: `set /p` girdi bulamazsa (dosya borulanmis ve akis
rem  bitmisse) hicbir dal tutmaz ve `goto menu` sonsuz doner. Bos = cikis.
if not defined SECIM exit /b 0
goto menu

rem =====================================================================
:gelistirme
set "BASLIK=GELISTIRME (yerel Supabase)"
set "ORTAM=.env.local.json"
set "MOD="
set "HEDEF="
call :flutter_bul || goto hata

echo   [2/4] Yerel Supabase kontrol ediliyor...
if not exist "supabase\config.toml" goto supabase_klasoru_yok

rem  Dis araclar `call` ile cagrilir: biri .cmd/.bat ise (orn. npm ile kurulan
rem  supabase.cmd) `call` olmadan bu dosya sessizce orada biter.
call docker info >nul 2>&1
if errorlevel 1 goto docker_yok

set "SUPABASE="
where supabase >nul 2>&1 && set "SUPABASE=supabase"
if not defined SUPABASE if exist "%USERPROFILE%\scoop\shims\supabase.exe" set "SUPABASE=%USERPROFILE%\scoop\shims\supabase.exe"
if not defined SUPABASE goto supabase_cli_yok

call "%SUPABASE%" status >nul 2>&1
if not errorlevel 1 goto supabase_hazir
echo         Yerel Supabase kapali, baslatiliyor ^(ilk seferde imajlar iner, birkac dakika^)...
call "%SUPABASE%" start
if errorlevel 1 goto supabase_baslamadi
:supabase_hazir
echo         Yerel Supabase hazir. Studio: http://127.0.0.1:54323

rem  Anahtar `supabase start` ciktisindan gelir; o yuzden bu kontrol
rem  Supabase ayaga kalktiktan SONRA yapilir ki anahtar ekranda gorunsun.
if not exist "%ORTAM%" copy /y ".env.example.json" "%ORTAM%" >nul
findstr /l /c:"supabase-start-ciktisindaki" "%ORTAM%" >nul
if not errorlevel 1 goto yerel_anahtar_eksik
goto cihaz

rem =====================================================================
:demo
set "BASLIK=DEMO (bulut, release)"
set "ORTAM=.env.demo.json"
set "MOD=--release"
set "HEDEF="
call :flutter_bul || goto hata

echo   [2/4] Demo ortam dosyasi kontrol ediliyor...
if not exist "%ORTAM%" goto demo_dosyasi_yok
findstr /l /c:"supabase-start-ciktisindaki" "%ORTAM%" >nul
if not errorlevel 1 goto demo_dosyasi_yok
rem  Demolar HER ZAMAN bulut projesine baglanir (ANA-PLAN 9.1).
findstr /l /c:"10.0.2.2" /c:"127.0.0.1" /c:"localhost" "%ORTAM%" >nul
if not errorlevel 1 goto demo_yerel_adres
echo         %ORTAM% hazir.
goto cihaz

rem =====================================================================
:galeri
set "BASLIK=GALERI (Supabase yok)"
set "ORTAM="
set "MOD="
set "HEDEF=-t lib\main_gorunumler.dart"
call :flutter_bul || goto hata
echo   [2/4] Supabase gerekmiyor, atlandi.
goto cihaz

rem =====================================================================
:cihaz
echo   [3/4] Cihaz araniyor...
set "ADB="
where adb >nul 2>&1 && set "ADB=adb"
if not defined ADB if defined ANDROID_HOME if exist "%ANDROID_HOME%\platform-tools\adb.exe" set "ADB=%ANDROID_HOME%\platform-tools\adb.exe"
if not defined ADB if exist "%USERPROFILE%\android-sdk\platform-tools\adb.exe" set "ADB=%USERPROFILE%\android-sdk\platform-tools\adb.exe"
if not defined ADB if exist "%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe" set "ADB=%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe"
if not defined ADB goto adb_yok

call "%ADB%" start-server >nul 2>&1
rem  Birden fazla cihaz bagliysa ilki secilir ve hem `adb reverse` hem
rem  `flutter run -d` AYNI cihaza gider (yoksa tunel baska cihaza kurulur).
set "CIHAZ="
set "YETKISIZ="
for /f "skip=1 tokens=1,2" %%A in ('call "%ADB%" devices') do (
  if "%%B"=="device" if not defined CIHAZ set "CIHAZ=%%A"
  if "%%B"=="unauthorized" set "YETKISIZ=1"
)
if not defined CIHAZ if defined YETKISIZ goto cihaz_yetkisiz
if not defined CIHAZ goto cihaz_yok

set "EMULATOR="
if "%CIHAZ:~0,9%"=="emulator-" set "EMULATOR=1"
if defined EMULATOR echo         Emulator bulundu: %CIHAZ%
if not defined EMULATOR echo         Telefon bulundu: %CIHAZ%

set "EK="
if not "%ORTAM%"==".env.local.json" goto calistir
if defined EMULATOR goto calistir
findstr /l /c:"10.0.2.2" "%ORTAM%" >nul
if errorlevel 1 goto calistir
echo         Tunel kuruluyor ^(telefonun 127.0.0.1:54321'i bu bilgisayar^)...
call "%ADB%" -s %CIHAZ% reverse tcp:54321 tcp:54321
if errorlevel 1 goto tunel_kurulamadi
set "EK=--dart-define=SUPABASE_URL=http://127.0.0.1:54321"

rem =====================================================================
:calistir
set "ORTAM_BAYRAK="
if defined ORTAM set "ORTAM_BAYRAK=--dart-define-from-file=%ORTAM%"
echo   [4/4] Uygulama derleniyor ve aciliyor ^(ilk derleme birkac dakika^)...
echo.
echo   ------------------------------------------------------------
echo    Yol      : %BASLIK%
echo    Cihaz    : %CIHAZ%
if defined ORTAM echo    Ortam    : %ORTAM%
if defined MOD echo    Not      : release modunda sicak yenileme yok; uygulama
if defined MOD echo               telefonda kurulu kalir, kablo cikarilabilir.
if not defined MOD echo    Tuslar   : r = sicak yenile   R = yeniden baslat   q = cikis
if defined EK echo    Not      : kablo cikip takilirsa bu dosyaya tekrar bas ^(tunel^)
echo   ------------------------------------------------------------
echo.
call "%FLUTTER%" run -d %CIHAZ% %MOD% %ORTAM_BAYRAK% %EK% %HEDEF%
if errorlevel 1 goto hata
echo.
pause
exit /b 0

rem =====================================================================
rem  ALT YORDAM: Flutter'i bul ve surumunu dogrula. Arama sirasi:
rem    1) .fvm\flutter_sdk           (FVM ile projeye sabitlenmis surum)
rem    2) %USERPROFILE%\dev\flutter-3.47.7  (ayri klasore kurulmus surum)
rem    3) PATH'teki flutter
rem    4) %USERPROFILE%\dev\flutter
:flutter_bul
echo.
echo   %BASLIK%
echo.
echo   [1/4] Flutter kontrol ediliyor...
set "FLUTTER="
if exist ".fvm\flutter_sdk\bin\flutter.bat" set "FLUTTER=%CD%\.fvm\flutter_sdk\bin\flutter.bat"
if not defined FLUTTER if exist "%USERPROFILE%\dev\flutter-3.47.7\bin\flutter.bat" set "FLUTTER=%USERPROFILE%\dev\flutter-3.47.7\bin\flutter.bat"
if not defined FLUTTER for /f "delims=" %%F in ('where flutter.bat 2^>nul') do if not defined FLUTTER set "FLUTTER=%%F"
if not defined FLUTTER if exist "%USERPROFILE%\dev\flutter\bin\flutter.bat" set "FLUTTER=%USERPROFILE%\dev\flutter\bin\flutter.bat"
rem  Hata dallari parantezli blok yerine etiketle yazildi: yol "(x86)" gibi
rem  parantez icerirse blok icindeki `echo %FLUTTER%` blogu erken kapatir.
if not defined FLUTTER goto flutter_yok
set "SURUM=bilinmiyor"
for /f "tokens=2" %%V in ('call "%FLUTTER%" --version 2^>nul ^| findstr /b /l /c:"Flutter "') do set "SURUM=%%V"
if not "%SURUM%"=="3.47.7" goto flutter_surum_farkli
echo         Flutter %SURUM%
exit /b 0

:flutter_yok
echo.
echo   HATA: Flutter bulunamadi. Flutter 3.47.7'yi kur ve PATH'e ekle
echo   ya da su klasore kur: %USERPROFILE%\dev\flutter-3.47.7
exit /b 1

:flutter_surum_farkli
echo.
echo   HATA: Flutter %SURUM% bulundu, proje 3.47.7 istiyor.
echo     Yol: %FLUTTER%
echo.
echo   Global Flutter'i DEGISTIRME ^(baska projeler ona bagli^). Bunun yerine:
echo     - 3.47.7'yi su klasore kur: %USERPROFILE%\dev\flutter-3.47.7
echo       ya da FVM ile:          fvm use 3.47.7
echo   Bu dosya ikisini de kendiliginden bulur.
exit /b 1

rem =====================================================================
rem  HATA MESAJLARI. Her biri ne yapilacagini soyler, sonra :hata'ya duser.

:supabase_klasoru_yok
echo.
echo   HATA: supabase\ klasoru bu dalda yok ^(BT1.1 birlesince gelir^).
echo   Su an icin [3] Galeri yolunu kullanabilirsin.
goto hata

:docker_yok
echo.
echo   HATA: Docker calismiyor.
echo   Docker Desktop'i ac, balina simgesi yesillenince bu dosyaya tekrar bas.
goto hata

:supabase_cli_yok
echo.
echo   HATA: Supabase CLI bulunamadi. Kurmak icin:
echo     scoop install supabase
goto hata

:supabase_baslamadi
echo.
echo   HATA: yerel Supabase baslatilamadi. Yukaridaki mesaja bak.
echo   Baska bir projenin yerel Supabase'i aciksa ^(ayni portlar^) once onu
echo   durdur: o projenin klasorunde  supabase stop
goto hata

:yerel_anahtar_eksik
echo.
echo   EKSIK: %ORTAM% icinde publishable key yok.
echo.
call "%SUPABASE%" status
echo.
echo   Yukaridaki "Publishable key" degerini %ORTAM% icindeki
echo   SUPABASE_PUBLISHABLE_KEY satirina yapistir, kaydet, bu dosyaya tekrar bas.
echo   ^(Bu dosya commit'lenmez. Secret / service_role anahtarini ASLA koyma.^)
start "" notepad "%ORTAM%"
goto hata

:demo_dosyasi_yok
echo.
echo   EKSIK: %ORTAM% yok ya da icinde ornek deger duruyor.
echo   Ekibin ozel kanalinda paylasilan bulut URL'si ve publishable key ile
echo   kokte %ORTAM% olustur ^(bicim .env.example.json ile ayni, commit'lenmez^).
echo   Ayrinti: docs\planlar\ANA-PLAN.md 9.2
goto hata

:demo_yerel_adres
echo.
echo   HATA: %ORTAM% yerel bir adrese bakiyor. Demolar her zaman bulut
echo   demo projesine baglanir ^(ANA-PLAN 9.1^). Dosyadaki SUPABASE_URL'yi duzelt.
goto hata

:adb_yok
echo.
echo   HATA: adb bulunamadi. Android Studio ile Android SDK ^(platform-tools^)
echo   kurulu olmali.
goto hata

:cihaz_yetkisiz
echo.
echo   Telefon bagli ama bu bilgisayara izin vermemis.
echo   Telefonda cikan "USB hata ayiklamaya izin verilsin mi?" kutusunda IZIN VER,
echo   sonra bu dosyaya tekrar bas.
goto hata

:cihaz_yok
echo.
echo   Cihaz gorunmuyor. Sunlardan birini yap:
echo     Telefon:
echo       1^) Kablo takili ve "dosya aktarimi" modunda
echo       2^) Ayarlar ^> Gelistirici secenekleri ^> USB hata ayiklama ACIK
echo       3^) Telefonda cikan "izin ver" kutusu onayli
echo       Kablosuz baglanti: docs\planlar\ANA-PLAN.md 9.4
echo     Emulator:
echo       Android Studio ^> Device Manager'dan bir emulator baslat
echo.
echo   Duzeltince bu dosyaya tekrar bas.
goto hata

:tunel_kurulamadi
echo.
echo   HATA: tunel kurulamadi ^(adb reverse^). Kabloyu cikarip tak, tekrar dene.
goto hata

:hata
echo.
pause
exit /b 1
