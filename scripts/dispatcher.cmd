@echo off
rem Runs dispatcher.ps1. Use -DryRun to see what it would start, changing nothing.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0dispatcher.ps1" %*
