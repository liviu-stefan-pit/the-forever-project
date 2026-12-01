@echo off
rem Copies the website sync file to Documents\TheForeverProject\GuideWebExport.lua and keeps it up to date.
rem Leave this window open while you play; close it to stop.
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0copy-to-documents.ps1" %*
if errorlevel 1 pause
