@echo off
rem Runs release.ps1. Only the Owner releases. See docs\RELEASING.md.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0release.ps1" %*
