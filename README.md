# 📡 VitalFi ESP32-S3 — Instalador Autónomo de Firmware (1-Clic)

[![Plataforma](https://img.shields.io/badge/Plataforma-ESP32--S3-00FFCC?style=for-the-badge&logo=espressif&logoColor=black)](https://vitalfi.app)
[![Licencia](https://img.shields.io/badge/Licencia-GPL--3.0-blue?style=for-the-badge)](LICENSE)
[![SO](https://img.shields.io/badge/SO-Windows%20%7C%20Linux-brightgreen?style=for-the-badge)](https://vitalfi.app)
[![Web](https://img.shields.io/badge/Web-vitalfi.app-00FFCC?style=for-the-badge)](https://vitalfi.app)
[![TikTok](https://img.shields.io/badge/TikTok-%40themunda24-FF0050?style=for-the-badge&logo=tiktok&logoColor=white)](https://www.tiktok.com/@themunda24)
[![Donaciones](https://img.shields.io/badge/Donar-PayPal.Me-00457C?style=for-the-badge&logo=paypal&logoColor=white)](https://paypal.me/sovitsoftware)

Paquete oficial de instalación autónoma de firmware para módulos de sensado **VitalFi** basados en el microcontrolador **ESP32-S3**.

Permite a rescatistas, brigadas USAR, ingenieros y usuarios grabar el sistema VitalFi en su placa ESP32-S3 en menos de 10 segundos **sin necesidad de instalar Python, PlatformIO, controladores complejos ni compilar código**.

---

## ⚡ Características del Sistema VitalFi en ESP32-S3

- 📴 **100% Autónomo y Offline**: No requiere conexión a internet, routers externos ni configuración previa en el terreno.
- 📡 **Captura de Señales CSI (Channel State Information)**: Monitoreo continuo de perturbaciones de radiofrecuencia para estimación de signos vitales bajo escombros.
- 📶 **Access Point de Rescate Integrado**: Crea su propia red Wi-Fi táctica segura con servidor DHCP.
- 🌐 **Servidor Web y Dashboard HTTP**: Interfaz local de telemetría accesible desde cualquier navegador (`http://192.168.4.1`).
- 🔄 **Streaming UDP en Tiempo Real**: Transmite paquetes de telemetría polar, espectral y Doppler directamente a la app Android VitalFi en el puerto `5500`.

---

## 🚀 Parámetros y Credenciales de Fábrica

Al iniciar la placa flasheada, se levantará automáticamente el siguiente entorno:

| Parámetro | Valor de Fábrica |
| :--- | :--- |
| **SSID (Nombre de Red Wi-Fi)** | `VitalFi-Rescue-AP-2` |
| **Contraseña (Password)** | `vitalfi2026` |
| **Canal Wi-Fi** | `Canal 6 (2.4 GHz)` |
| **Dirección IP del Sensor** | `192.168.4.1` |
| **Dashboard Web Local** | `http://192.168.4.1` |
| **Puerto Streaming UDP** | `5500` (CSI + Telemetría vital) |
| **Microcontrolador Compatible** | ESP32-S3 (N8R8 / N16R8 / Dual Type-C) |

---

## 💻 Instrucciones de Instalación

### En Windows 🪟
1. Conecta tu placa **ESP32-S3** a la PC mediante un cable USB de datos (usa el puerto USB nativo o UART).
2. Haz doble clic en el archivo **`INSTALAR_VITALFI.bat`**.
3. El instalador detectará automáticamente el puerto COM de tu placa y grabará la imagen completa a alta velocidad (921600 baudios).
4. Al finalizar, desconecta y reconecta el cable USB o presiona el botón **RESET** (EN) en la placa.

### En Linux 🐧
1. Conecta el ESP32-S3 al puerto USB de tu computadora.
2. Abre una terminal dentro de esta carpeta.
3. Otorga permisos de ejecución al script:
   ```bash
   chmod +x INSTALAR_VITALFI.sh
   ```
4. Ejecuta el instalador:
   ```bash
   ./INSTALAR_VITALFI.sh
   ```
   *(Si tu usuario no pertenece al grupo `dialout`, ejecuta: `sudo ./INSTALAR_VITALFI.sh`)*
5. Al finalizar, presiona el botón **RESET** en la placa.

> [!TIP]
> **Modo Bootloader Manual**: Si tu placa no es detectada automáticamente por el script:
> 1. Mantén presionado el botón **BOOT** (o IO0).
> 2. Presiona y suelta el botón **RESET** (EN).
> 3. Suelta el botón **BOOT**.
> 4. Vuelve a ejecutar el instalador.

---

## 📱 Vinculación con la App VitalFi (Android)

1. Enciende el sensor **ESP32-S3**.
2. En tu teléfono o tablet Android, ve a Configuración Wi-Fi y conéctate a:
   - **Red**: `VitalFi-Rescue-AP-2`
   - **Clave**: `vitalfi2026`
3. Abre la aplicación oficial **VitalFi**.
4. La app detectará automáticamente el flujo continuo de paquetes UDP en el puerto `5500` y activará el motor de radar táctico 2D/3D.

---

## 📦 Contenido del Repositorio

- **`INSTALAR_VITALFI.bat`**: Script instalador interactivo de 1-clic para Windows.
- **`INSTALAR_VITALFI.sh`**: Script instalador nativo para Linux (Bash).
- **`esptool.exe`**: Binario oficial standalone de flasheo para Windows (no requiere Python).
- **`esptool-linux`**: Binario oficial standalone de flasheo para distribuciones Linux x86_64.
- **`vitalfi_sistema.bin`**: Imagen binaria completa y protegida del sistema VitalFi (bootloader + particiones + firmware).
- **`LEEME.txt`**: Guía rápida en texto plano para operaciones de campo sin visor Markdown.

---

## 👤 Autor y Contacto

- **Creador & Desarrollador**: Carlos Mundaray
- **Organización**: Solvitco
- **Web Oficial**: [vitalfi.app](https://vitalfi.app)
- **TikTok**: [@themunda24](https://www.tiktok.com/@themunda24)
- **WhatsApp**: [+58 424-3513857](https://wa.me/584243513857)
- **Donaciones y Apoyo**: [paypal.me/sovitsoftware](https://paypal.me/sovitsoftware)

---

## 📄 Licencia

Este proyecto está bajo la Licencia Pública General de GNU v3.0 (GPL-3.0) — Consulta el archivo [LICENSE](LICENSE) para más detalles.
