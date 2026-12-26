@echo off
title Instalar Link al TV
powershell -NoProfile -ExecutionPolicy Bypass -Command "[Net.ServicePointManager]::SecurityProtocol=3072; $w=New-Object Net.WebClient; $w.Encoding=[Text.Encoding]::UTF8; iex $w.DownloadString('https://cally786.github.io/link-al-tv/windows.ps1')"
if errorlevel 1 pause
