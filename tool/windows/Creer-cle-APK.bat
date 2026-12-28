@echo off
rem UsiFlow : cree la cle de signature Android et guide l'ajout des secrets GitHub.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0cle-apk.ps1"
