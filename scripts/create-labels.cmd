@echo off
rem Runs create-labels.ps1. Windows blocks .ps1 files by default; this launcher allows just this one run.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0create-labels.ps1" %*
