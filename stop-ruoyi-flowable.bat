@echo off
setlocal enabledelayedexpansion
echo Stopping RuoYi-Flowable backend and frontend only.
echo MySQL and Redis will keep running for other projects.

for %%P in (8080 80) do (
  set "PID="
  for /f "tokens=5" %%a in ('netstat -ano ^| findstr ":%%P" ^| findstr LISTENING') do set "PID=%%a"
  if defined PID (
    echo Stopping port %%P PID !PID!
    taskkill /PID !PID! /F >nul 2>&1
  ) else (
    echo Port %%P is not listening.
  )
)
echo Done.
pause
