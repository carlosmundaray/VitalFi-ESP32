#!/usr/bin/env bash

# ==============================================================================
#                 VITALFI - INSTALADOR DE SISTEMA (ESP32-S3)
# ==============================================================================

CYAN='\033[1;36m'
GREEN='\033[1;32m'
YELLOW='\033[1;33m'
RED='\033[1;31m'
NC='\033[0m' # Sin color

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN_FILE="${SCRIPT_DIR}/vitalfi_sistema.bin"

echo -e "${CYAN}==============================================================================${NC}"
echo -e "${CYAN}                VITALFI - INSTALADOR DE SISTEMA (ESP32-S3)${NC}"
echo -e "${CYAN}==============================================================================${NC}"
echo ""
echo "Este script grabara el sistema VitalFi en tu placa ESP32-S3."
echo ""
echo "INSTRUCCIONES:"
echo " 1. Conecta el ESP32-S3 a un puerto USB de tu equipo."
echo " 2. Si la placa no entra en modo bootloader automaticamente:"
echo "    - Manten presionado el boton 'BOOT'"
echo "    - Presiona y suelta el boton 'RESET' (o 'EN')"
echo "    - Suelta el boton 'BOOT'"
echo ""
echo -e "${CYAN}==============================================================================${NC}"
read -p "Presiona ENTER para continuar..." dummy
echo ""

# 1. Verificar archivo binario
if [ ! -f "$BIN_FILE" ]; then
    echo -e "${RED}[ERROR CRITICO] No se encontro el archivo: vitalfi_sistema.bin${NC}"
    exit 1
fi

# 2. Determinar ejecutable de esptool (usando array para compatibilidad estricta)
ESPTOOL_CMD=()
if [ -f "${SCRIPT_DIR}/esptool-linux" ]; then
    chmod +x "${SCRIPT_DIR}/esptool-linux" 2>/dev/null
    ESPTOOL_CMD=("${SCRIPT_DIR}/esptool-linux")
elif command -v esptool.py &>/dev/null; then
    ESPTOOL_CMD=(esptool.py)
elif command -v esptool &>/dev/null; then
    ESPTOOL_CMD=(esptool)
elif python3 -m esptool version &>/dev/null; then
    ESPTOOL_CMD=(python3 -m esptool)
else
    echo -e "${RED}[ERROR] No se encontro esptool portable ni en el sistema.${NC}"
    echo "Instalalo ejecutando: pip install esptool"
    exit 1
fi

echo -e "${YELLOW}[1/3] Detectando puertos serie disponibles...${NC}"
shopt -s nullglob
PORTS=(/dev/ttyACM* /dev/ttyUSB*)
shopt -u nullglob

CHOSEN_PORT=""
if [ ${#PORTS[@]} -eq 0 ]; then
    echo -e "${YELLOW}[!] No se detecto automaticamente ningun puerto /dev/ttyACM* ni /dev/ttyUSB*.${NC}"
    echo "Asegurate de que el ESP32 este conectado con un cable USB de datos."
    read -p "Escribe el puerto manualmente (ej: /dev/ttyACM0) o presiona ENTER para auto: " MANUAL_PORT
    if [ -n "$MANUAL_PORT" ]; then
        CHOSEN_PORT="$MANUAL_PORT"
    fi
elif [ ${#PORTS[@]} -eq 1 ]; then
    CHOSEN_PORT="${PORTS[0]}"
    echo -e "${GREEN}[OK] Dispositivo detectado en: ${CHOSEN_PORT}${NC}"
else
    echo "Se detectaron varios puertos serie:"
    for i in "${!PORTS[@]}"; do
        echo "  [$i] ${PORTS[$i]}"
    done
    read -p "Selecciona el numero de puerto (o ENTER para auto): " PORT_INDEX
    if [ -n "$PORT_INDEX" ] && [ "$PORT_INDEX" -lt "${#PORTS[@]}" ] 2>/dev/null; then
        CHOSEN_PORT="${PORTS[$PORT_INDEX]}"
    fi
fi

PORT_ARGS=()
if [ -n "$CHOSEN_PORT" ]; then
    if [ ! -r "$CHOSEN_PORT" ] || [ ! -w "$CHOSEN_PORT" ]; then
        echo -e "${YELLOW}[AVISO] Tu usuario puede no tener permisos para acceder a ${CHOSEN_PORT}.${NC}"
        echo "Si falla, ejecuta este script con: sudo ./INSTALAR_VITALFI.sh"
        echo "O agrega tu usuario al grupo dialout: sudo usermod -a -G dialout \$USER"
    fi
    PORT_ARGS=(--port "$CHOSEN_PORT")
fi

echo ""
echo -e "${YELLOW}[2/3] Verificando comunicacion con el ESP32-S3...${NC}"
"${ESPTOOL_CMD[@]}" --chip esp32s3 "${PORT_ARGS[@]}" chip-id >/dev/null 2>&1
if [ $? -eq 0 ]; then
    echo -e "${GREEN}[OK] ESP32-S3 respondiendo correctamente.${NC}"
else
    echo -e "${YELLOW}[!] Esperando comunicacion. Procediendo a flashear...${NC}"
fi

echo ""
echo -e "${YELLOW}[3/3] Flasheando sistema VitalFi a 921600 baudios...${NC}"
echo "Por favor espera unos 10 segundos..."
echo ""

"${ESPTOOL_CMD[@]}" --chip esp32s3 "${PORT_ARGS[@]}" --baud 921600 write-flash --flash-mode dio --flash-freq 80m --flash-size 8MB 0x0 "$BIN_FILE"

if [ $? -eq 0 ]; then
    echo ""
    echo -e "${GREEN}==============================================================================${NC}"
    echo -e "${GREEN}              INSTALACION DE VITALFI COMPLETADA CON EXITO                     ${NC}"
    echo -e "${GREEN}==============================================================================${NC}"
    echo ""
    echo "Tu ESP32-S3 ya tiene el sistema VitalFi instalado y listo para usar."
    echo "Presiona el boton 'RESET' de la placa para iniciar el sistema."
    echo ""
else
    echo ""
    echo -e "${YELLOW}[*] Fallo a 921600 baudios. Reintentando a velocidad segura (460800 baudios)...${NC}"
    "${ESPTOOL_CMD[@]}" --chip esp32s3 "${PORT_ARGS[@]}" --baud 460800 write-flash --flash-mode dio --flash-freq 80m --flash-size 8MB 0x0 "$BIN_FILE"
    
    if [ $? -eq 0 ]; then
        echo ""
        echo -e "${GREEN}==============================================================================${NC}"
        echo -e "${GREEN}              INSTALACION DE VITALFI COMPLETADA CON EXITO                     ${NC}"
        echo -e "${GREEN}==============================================================================${NC}"
        echo ""
        echo "Tu ESP32-S3 ya tiene el sistema VitalFi instalado y listo para usar."
        echo "Presiona el boton 'RESET' de la placa para iniciar el sistema."
        echo ""
    else
        echo ""
        echo -e "${RED}==============================================================================${NC}"
        echo -e "${RED}                   ERROR DURANTE LA INSTALACION                               ${NC}"
        echo -e "${RED}==============================================================================${NC}"
        echo ""
        echo "Posibles causas:"
        echo " 1. Falta de permisos en Linux: ejecuta con 'sudo ./INSTALAR_VITALFI.sh'"
        echo " 2. El cable USB es solo de carga y no de datos."
        echo " 3. El puerto esta bloqueado por otro software (ej. brltty, modemmanager o monitor serie)."
        echo " 4. La placa no entro en modo bootloader (manten BOOT presionado al conectar)."
        echo ""
        exit 1
    fi
fi
