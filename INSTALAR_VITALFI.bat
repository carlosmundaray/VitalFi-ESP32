@echo off
setlocal enabledelayedexpansion
title VitalFi ESP32-S3 - Instalador de Firmware
color 0B

echo ==============================================================================
echo                 VITALFI - INSTALADOR DE SISTEMA (ESP32-S3)
echo ==============================================================================
echo.
echo  Este instalador grabara el sistema VitalFi en tu placa ESP32-S3.
echo.
echo  INSTRUCCIONES:
echo   1. Conecta el ESP32-S3 a un puerto USB de esta computadora.
echo   2. Si tu placa no es detectada automaticamente:
echo      - Manten presionado el boton "BOOT"
echo      - Presiona y suelta el boton "RESET" (o "EN")
echo      - Suelta el boton "BOOT"
echo.
echo ==============================================================================
pause
echo.

set ESPTOOL="%~dp0esptool.exe"
set BINFILE="%~dp0vitalfi_sistema.bin"

if not exist %ESPTOOL% (
    color 0C
    echo [ERROR CRITICO] No se encontro esptool.exe en esta carpeta.
    pause
    exit /b 1
)

if not exist %BINFILE% (
    color 0C
    echo [ERROR CRITICO] No se encontro el archivo vitalfi_sistema.bin.
    pause
    exit /b 1
)

echo [1/2] Detectando placa ESP32-S3 y verificando comunicacion...
%ESPTOOL% --chip esp32s3 chip-id >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo.
    echo [*] Intento rapido sin respuesta. Listando puertos COM disponibles en tu PC:
    powershell -NoProfile -Command "Get-CimInstance Win32_SerialPort | Select-Object DeviceID, Description | Format-Table -HideTableHeaders"
    echo.
    echo Si conoces el puerto COM (ejemplo: COM3, COM4, COM5), escribelo a continuacion.
    echo O simplemente presiona ENTER para intentar deteccion automatica:
    set /p USER_PORT="Puerto COM (o ENTER para auto): "
    
    if "!USER_PORT!"=="" (
        set PORT_PARAM=
    ) else (
        set PORT_PARAM=--port !USER_PORT!
    )
) else (
    set PORT_PARAM=
    echo [OK] Placa ESP32-S3 detectada con exito.
)

echo.
echo [2/2] Flasheando sistema VitalFi a alta velocidad (921600 baudios)...
echo Por favor espera, esto toma unos 10 segundos...
echo.

%ESPTOOL% --chip esp32s3 !PORT_PARAM! --baud 921600 write-flash --flash-mode dio --flash-freq 80m --flash-size 8MB 0x0 %BINFILE%

if !ERRORLEVEL! EQU 0 (
    echo.
    color 0A
    echo ==============================================================================
    echo              INSTALACION DE VITALFI COMPLETADA CON EXITO
    echo ==============================================================================
    echo.
    echo  Tu ESP32-S3 ya tiene el sistema VitalFi instalado y listo para usar.
    echo  Presiona el boton "RESET" de la placa para iniciar el sistema.
    echo.
) else (
    echo.
    echo [*] Fallo a 921600 baudios. Reintentando a velocidad segura (460800 baudios)...
    %ESPTOOL% --chip esp32s3 !PORT_PARAM! --baud 460800 write-flash --flash-mode dio --flash-freq 80m --flash-size 8MB 0x0 %BINFILE%
    
    if !ERRORLEVEL! EQU 0 (
        echo.
        color 0A
        echo ==============================================================================
        echo              INSTALACION DE VITALFI COMPLETADA CON EXITO
        echo ==============================================================================
        echo.
        echo  Tu ESP32-S3 ya tiene el sistema VitalFi instalado y listo para usar.
        echo  Presiona el boton "RESET" de la placa para iniciar el sistema.
        echo.
    ) else (
        echo.
        color 0C
        echo ==============================================================================
        echo                   ERROR DURANTE LA INSTALACION
        echo ==============================================================================
        echo.
        echo  Posibles causas:
        echo   1. El cable USB es solo de carga y no transmite datos.
        echo   2. El puerto COM esta ocupado por otro programa (ej. Serial Monitor).
        echo   3. La placa no entro en modo bootloader (manten BOOT al conectar).
        echo.
    )
)

pause
