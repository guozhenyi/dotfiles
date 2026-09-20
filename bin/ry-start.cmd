@echo off
setlocal enabledelayedexpansion

set "MODULE=ruoyi-admin"
if not "%~1"=="" set "MODULE=%~1"

echo [INFO] Starting module: %MODULE%

rem 第一步：仅编译打包依赖，不触发 repackage，避免污染 spring-boot:run 的类路径
echo [INFO] Compiling and packaging dependencies...
call mvn install -DskipTests -pl %MODULE% -am
if errorlevel 1 (
    echo [ERROR] Build failed!
    pause
    exit /b 1
)

echo.
echo ========================================
echo [INFO] Build OK. Starting %MODULE%...
echo ========================================
echo.

rem 第二步：独立启动
mvn spring-boot:run -pl %MODULE%

endlocal