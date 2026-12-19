@echo off
rem Runs setup-dev-machine.ps1. Windows blocks .ps1 files by default; this launcher allows just this one run.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0setup-dev-machine.ps1" %*
