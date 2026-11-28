@echo off
setlocal
rem ---------------------------------------------------------------------------
rem  make_tsf_IZI.bat - MoodSpotIII update file (.tsf) from the Release build of
rem  MoodSpotIII_IZI_Xmega32A4U (MoodspotIII.asm); make_tsf.bat is for the old project
rem
rem  1. Build the project in Atmel Studio (Release), with in the .asm:
rem       ;#define Bootloader     (application only, as an update must be)
rem       ;#define CRC_Off        (CRC included)
rem  2. Run this file (double-click, or from a command prompt).
rem
rem  Result in Release\:
rem    MoodSpotIII_IZI_Xmega32A4U_app.hex / .tsf
rem    MoodSpotIII_V<version>_app.tsf           (copy with the version in the name)
rem
rem  The .tsf is the .hex encrypted (AES-128) with the key "#" + the file name up to
rem  the first "_", so "#MoodSpotIII". The updater derives the key from the .tsf name:
rem  keep "MoodSpotIII_" at the start of every .tsf name.
rem ---------------------------------------------------------------------------

cd /d "%~dp0Release" || goto :fail

if not exist "MoodSpotIII_IZI_Xmega32A4U.hex" (
	echo No Release\MoodSpotIII_IZI_Xmega32A4U.hex: build the Release configuration first.
	goto :fail
)
if not exist "hex2tsf.exe" (
	echo No Release\hex2tsf.exe found.
	goto :fail
)

rem Version, bootloader setting and build age from the .asm the project builds (EntryFile)
set VER=
set KIND=
set AGE=
for /f "usebackq tokens=1,2,3" %%a in (`powershell -NoProfile -ExecutionPolicy Bypass -Command "$p=Get-Content '..\MoodSpotIII_IZI_Xmega32A4U.asmproj' -Raw; $e=[regex]::Match($p,'<EntryFile>.*\\([^\\<]+)</EntryFile>').Groups[1].Value; $f='..\'+$e; $a=Get-Content $f -Raw; $v=[regex]::Match($a,'FW_Major=(\d+)').Groups[1].Value+'.'+[regex]::Match($a,'FW_Minor=(\d+)').Groups[1].Value; $b='APP'; if($a -match '(?m)^#define\s+Bootloader'){$b='BOOT'}; $s='OK'; if((Get-Item $f).LastWriteTime -gt (Get-Item 'MoodSpotIII_IZI_Xmega32A4U.hex').LastWriteTime){$s='STALE'}; Write-Output ($v+' '+$b+' '+$s)"`) do (
	set VER=%%a
	set KIND=%%b
	set AGE=%%c
)

if "%VER%"=="" (
	echo Could not read the version from the .asm in MoodSpotIII_IZI_Xmega32A4U.asmproj.
	goto :fail
)
echo Firmware V%VER%

if "%KIND%"=="BOOT" (
	echo The .asm has "#define Bootloader": an update file must be the application only.
	echo Comment it out ^(;#define Bootloader^), build Release again and run this file again.
	goto :fail
)
if "%AGE%"=="STALE" (
	echo The .asm is newer than Release\MoodSpotIII_IZI_Xmega32A4U.hex: build Release again first.
	goto :fail
)

copy /y "MoodSpotIII_IZI_Xmega32A4U.hex" "MoodSpotIII_IZI_Xmega32A4U_app.hex" >nul || goto :fail
"%CD%\hex2tsf.exe" MoodSpotIII_IZI_Xmega32A4U_app.hex MoodSpotIII_IZI_Xmega32A4U_app.tsf || goto :fail
if not exist "MoodSpotIII_IZI_Xmega32A4U_app.tsf" goto :fail
copy /y "MoodSpotIII_IZI_Xmega32A4U_app.tsf" "MoodSpotIII_V%VER%_app.tsf" >nul || goto :fail

rem Check: the .tsf must decrypt, with the key the updater uses, back to exactly the .hex
powershell -NoProfile -ExecutionPolicy Bypass -Command "$salt=[byte[]](0,0,1,2,3,4,5,6,0xF1,0xF0,0xEE,0x21,0x22,0x45); $d=New-Object Security.Cryptography.Rfc2898DeriveBytes('#MoodSpotIII',$salt,1000); $k=$d.GetBytes(16); $iv=$d.GetBytes(16); $t=(New-Object Security.Cryptography.AesCryptoServiceProvider).CreateDecryptor($k,$iv); $in=[IO.File]::ReadAllBytes('MoodSpotIII_V%VER%_app.tsf'); $o=[Text.Encoding]::ASCII.GetString($t.TransformFinalBlock($in,0,$in.Length)); if($o -eq [IO.File]::ReadAllText('MoodSpotIII_IZI_Xmega32A4U_app.hex')){exit 0}else{exit 1}"
if errorlevel 1 (
	echo CHECK FAILED: the .tsf does not decrypt back to the .hex.
	goto :fail
)

echo.
echo Done, checked:
echo   %CD%\MoodSpotIII_IZI_Xmega32A4U_app.tsf
echo   %CD%\MoodSpotIII_V%VER%_app.tsf
echo.
pause
exit /b 0

:fail
echo.
echo FAILED - no update file made.
pause
exit /b 1
