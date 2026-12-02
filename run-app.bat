@echo off
title Galli Cricket Score App - Flutter & Java Spring Boot Launcher
echo ========================================================
echo   🏏 GALLI CRICKET SCORING APP (FLUTTER + JAVA) 🏏
echo   Backend: Java 17 + Spring Boot 3.3.4 (Port 8085)
echo   Frontend: Flutter Android Mobile Application
echo ========================================================
echo.

echo [1/2] Starting Spring Boot Java Backend (Port 8085)...
start "Galli Cricket - Spring Boot Java Backend" cmd /k "cd /d %~dp0backend && mvn spring-boot:run"

echo [2/2] Launching Flutter Application...
start "Galli Cricket - Flutter Android App" cmd /k "cd /d %~dp0 && flutter run"

echo.
echo ========================================================
echo  App launched!
echo  - Backend API: http://localhost:8085/api/matches
echo  - H2 Console:  http://localhost:8085/h2-console
echo  - Offline mode: 100%% functional without backend!
echo ========================================================
pause
