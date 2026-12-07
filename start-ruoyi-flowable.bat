@echo off
setlocal
set "ROOT=D:\ruoyi-flowable"
set "MYSQL=D:\dev\jeecg-env\mysql-8.0.29-winx64\bin\mysqld.exe"
set "MYINI=D:\dev\jeecg-env\my.ini"
set "REDIS=D:\dev\jeecg-env\redis\redis-server.exe"
set "REDISCONF=D:\dev\jeecg-env\redis\redis.conf"

echo [1/4] Checking MySQL on 3306 ...
netstat -ano | findstr ":3306" | findstr LISTENING >nul
if errorlevel 1 (
  echo Starting MySQL ...
  start "MySQL-8.0.29" /min "%MYSQL%" --defaults-file="%MYINI%" --console
) else (
  echo MySQL already running.
)

echo [2/4] Checking Redis on 6379 ...
netstat -ano | findstr ":6379" | findstr LISTENING >nul
if errorlevel 1 (
  echo Starting Redis ...
  start "Redis-5.0.14" /min "%REDIS%" "%REDISCONF%"
) else (
  echo Redis already running.
)

timeout /t 6 >nul

echo [3/4] Checking backend on 8080 ...
netstat -ano | findstr ":8080" | findstr LISTENING >nul
if errorlevel 1 (
  echo Starting backend ...
  start "RuoYi-Backend" cmd /k java -jar "%ROOT%\ruoyi-admin\target\ruoyi-admin.jar"
) else (
  echo Backend already running.
)

echo [4/4] Checking frontend on 80 ...
netstat -ano | findstr ":80 " | findstr LISTENING >nul
if errorlevel 1 (
  echo Starting frontend ...
  start "RuoYi-Frontend" cmd /k "cd /d %ROOT%\ruoyi-ui && set NODE_OPTIONS=--openssl-legacy-provider && npm run dev"
) else (
  echo Frontend already running.
)

timeout /t 15 >nul
start "" http://localhost:80/
echo.
echo Started. Login: admin / admin123
echo Backend API: http://localhost:8080
echo.
pause
