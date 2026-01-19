@echo off
chcp 65001 >nul 2>&1
echo ========================================
echo   Deploy to reg.ru
echo ========================================
echo.

REM Check for .env.local
if not exist ".env.local" (
    echo [ERROR] .env.local file not found!
    echo.
    echo Create .env.local file in project root and add:
    echo   VITE_SUPABASE_URL=https://your-project-id.supabase.co
    echo   VITE_SUPABASE_PUBLISHABLE_KEY=your_anon_key_here
    echo.
    pause
    exit /b 1
)

echo [1/5] Checking dependencies...
call npm list terser >nul 2>&1
if errorlevel 1 (
    echo [INSTALL] Installing terser...
    call npm install --save-dev terser
    if errorlevel 1 (
        echo [ERROR] Failed to install terser
        pause
        exit /b 1
    )
)
echo [OK] Dependencies checked
echo.

echo [2/5] Checking environment variables...
findstr /C:"VITE_SUPABASE_URL" .env.local >nul
if errorlevel 1 (
    echo [ERROR] VITE_SUPABASE_URL not found in .env.local
    pause
    exit /b 1
)

findstr /C:"VITE_SUPABASE_PUBLISHABLE_KEY" .env.local >nul
if errorlevel 1 (
    echo [ERROR] VITE_SUPABASE_PUBLISHABLE_KEY not found in .env.local
    pause
    exit /b 1
)
echo [OK] Environment variables configured
echo.

echo [3/5] Cleaning previous build...
if exist "dist" (
    rmdir /s /q dist
    echo [OK] Old build removed
) else (
    echo [OK] dist folder does not exist
)
echo.

echo [4/5] Building project for production...
call npm run build
if errorlevel 1 (
    echo [ERROR] Build failed
    pause
    exit /b 1
)
echo [OK] Build completed successfully
echo.

echo [5/5] Checking build result...
if not exist "dist\index.html" (
    echo [ERROR] index.html not found in dist
    pause
    exit /b 1
)

if not exist "dist\.htaccess" (
    echo [WARNING] .htaccess not found in dist
    echo Copying .htaccess from public...
    if exist "public\.htaccess" (
        copy "public\.htaccess" "dist\.htaccess" >nul
        echo [OK] .htaccess copied
    ) else (
        echo [WARNING] .htaccess not found in public
    )
) else (
    echo [OK] .htaccess found
)

echo.
echo ========================================
echo   Ready to deploy!
echo ========================================
echo.
echo Next steps:
echo 1. Open reg.ru control panel
echo 2. Go to file manager
echo 3. Upload ALL contents of dist folder to site root
echo 4. Make sure .htaccess file is uploaded
echo.
echo Detailed instructions: see DEPLOY_REGRU.md
echo.
echo dist folder ready: %CD%\dist
echo.
pause

