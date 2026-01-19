@echo off
chcp 65001 >nul
title Остановка сервера - Dobro Catalog
color 0C

echo ========================================
echo   Остановка сервера разработки
echo ========================================
echo.

REM Находим процесс на порту 5173
for /f "tokens=5" %%a in ('netstat -ano ^| findstr :5173 ^| findstr LISTENING') do (
    echo Найден процесс на порту 5173: PID %%a
    taskkill /PID %%a /F >nul 2>&1
    if %errorlevel% equ 0 (
        echo [✓] Процесс остановлен
    ) else (
        echo [i] Не удалось остановить процесс (возможно, уже остановлен)
    )
)

echo.
echo ========================================
echo   Готово
echo ========================================
timeout /t 2 >nul






