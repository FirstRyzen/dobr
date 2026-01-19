@echo off
chcp 65001 >nul
title Запуск сервера разработки - Dobro Catalog
color 0A

echo ========================================
echo   Запуск сервера разработки
echo   Dobro Catalog
echo ========================================
echo.

REM Переходим в директорию скрипта
cd /d "%~dp0"

REM Проверяем наличие Node.js
where node >nul 2>&1
if %errorlevel% neq 0 (
    echo [ОШИБКА] Node.js не установлен!
    echo Пожалуйста, установите Node.js с https://nodejs.org/
    pause
    exit /b 1
)

echo [✓] Node.js найден
node --version
echo.

REM Проверяем наличие npm
where npm >nul 2>&1
if %errorlevel% neq 0 (
    echo [ОШИБКА] npm не найден!
    pause
    exit /b 1
)

echo [✓] npm найден
npm --version
echo.

REM Проверяем наличие node_modules
if not exist "node_modules\" (
    echo [i] Установка зависимостей...
    echo.
    call npm install
    if %errorlevel% neq 0 (
        echo [ОШИБКА] Не удалось установить зависимости!
        pause
        exit /b 1
    )
    echo.
    echo [✓] Зависимости установлены
    echo.
) else (
    echo [✓] Зависимости уже установлены
    echo.
)

echo ========================================
echo   Запуск сервера разработки...
echo ========================================
echo.
echo Сервер будет доступен по адресу:
echo   http://localhost:8081
echo   (или другой порт, если 8081 занят)
echo.
echo Для остановки нажмите Ctrl+C
echo.
echo ========================================
echo.

REM Запускаем dev сервер
call npm run dev

REM Если сервер завершился
echo.
echo ========================================
echo   Сервер остановлен
echo ========================================
pause
