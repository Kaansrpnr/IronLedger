@echo off
chcp 65001 >nul
cd /d "%~dp0"
title IronLedger - Stok Otomasyon

echo IronLedger baslatiliyor...
echo.

if not exist "node_modules" (
  echo Bagimliliklar yukleniyor, lutfen bekleyin...
  call npm.cmd install
  if errorlevel 1 (
    echo.
    echo [HATA] npm install basarisiz oldu.
    pause
    exit /b 1
  )
)

echo Sunucu aciliyor ve tarayici baslatiliyor...
echo Kapatmak icin bu pencerede Ctrl+C tuslarina basin veya pencereyi kapatin.
echo.

call npm.cmd run dev -- --open
if errorlevel 1 (
  echo.
  echo [HATA] Uygulama baslatilirken bir hata olustu.
  pause
)
