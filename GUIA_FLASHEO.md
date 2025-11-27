# Guía de Flasheo para Sofle RGB con ZMK

Esta guía te ayudará a compilar y flashear el firmware ZMK en tu teclado Sofle RGB con Nice Nano V2.

## 🚀 Inicio Rápido

**Para usuarios de Windows**: Puedes usar el script `flashear.ps1` que te guiará paso a paso:
```powershell
.\flashear.ps1
```

Este script verificará si tienes archivos `.uf2` compilados y te ayudará a flashearlos en tu teclado.

## Opción 1: Compilación Automática con GitHub Actions (Recomendado)

Esta es la forma más sencilla si tienes el repositorio en GitHub:

### Pasos:

1. **Sube tu configuración a GitHub** (si aún no lo has hecho):
   ```bash
   git init
   git add .
   git commit -m "Configuración inicial"
   git branch -M main
   git remote add origin TU_REPOSITORIO_GITHUB
   git push -u origin main
   ```

2. **Ve a la pestaña "Actions"** en tu repositorio de GitHub

3. **Ejecuta el workflow manualmente** o espera a que se ejecute automáticamente después del push

4. **Descarga los firmwares compilados**:
   - `sofle_left-nice_nano_v2-zmk.uf2` - Para el lado izquierdo
   - `sofle_right-nice_nano_v2-zmk.uf2` - Para el lado derecho

5. **Flashea cada mitad**:
   - Conecta el Nice Nano V2 al USB
   - Mantén presionado el botón de reset dos veces rápidamente
   - El dispositivo aparecerá como un drive USB llamado "NICENANO"
   - Arrastra el archivo `.uf2` correspondiente al drive
   - Repite para la otra mitad

## Opción 2: Compilación Local con Docker

### Requisitos previos:
- Docker instalado
- Git

### Pasos:

1. **Clona el repositorio ZMK** (si no lo tienes):
   ```bash
   git clone https://github.com/zmkfirmware/zmk.git
   cd zmk
   ```

2. **Ejecuta la compilación con Docker**:
   ```bash
   docker run --rm -v %cd%:/workspace -w /workspace \
     -v zmk-user-config:/workdir \
     -v zmk:/zmk \
     zmkfirmware/zmk-build-arm:3.5 sh -c "west init -l config && west update && west zephyr-export && west build -p -b nice_nano_v2 -- -DSHIELD=sofle_left -DZMK_CONFIG=/workspace/config"
   ```

3. **Repite para el lado derecho**:
   ```bash
   docker run --rm -v %cd%:/workspace -w /workspace \
     -v zmk-user-config:/workdir \
     -v zmk:/zmk \
     zmkfirmware/zmk-build-arm:3.5 sh -c "west init -l config && west update && west zephyr-export && west build -p -b nice_nano_v2 -- -DSHIELD=sofle_right -DZMK_CONFIG=/workspace/config"
   ```

4. **Los archivos .uf2 estarán en**:
   - `build/zephyr/zmk.uf2`

## Opción 3: Usar zmk-build (Herramienta Online)

1. Ve a [zmk-build.github.io](https://zmk-build.github.io)

2. Conecta tu repositorio de GitHub o sube los archivos de configuración manualmente

3. Selecciona:
   - Board: `nice_nano_v2`
   - Shield: `sofle_left` (y luego `sofle_right`)

4. Descarga los archivos `.uf2` generados

5. Flashea según las instrucciones del paso 5 de la Opción 1

## Pasos de Flasheo (Comunes para todas las opciones)

### Para flashear el firmware:

1. **Prepara el Nice Nano V2 para el modo bootloader**:
   - Desconecta la batería si está conectada
   - Conecta el cable USB al Nice Nano V2
   - Presiona el botón de reset **DOS VECES** rápidamente
   - El LED debería parpadear y aparecerá un drive llamado "NICENANO"

2. **Copia el archivo .uf2**:
   - Arrastra el archivo `.uf2` correspondiente al drive "NICENANO"
   - El dispositivo se reiniciará automáticamente

3. **Repite para la otra mitad**:
   - Haz lo mismo para la otra mitad del teclado con su archivo `.uf2` correspondiente

4. **Empareja las mitades vía Bluetooth** (si usas BLE):
   - Presiona el botón de reset **UNA VEZ** en cada mitad
   - Escanea desde tu dispositivo y conéctate a ambas mitades
   - La conexión entre mitades se establecerá automáticamente

### Solución de problemas:

- **El drive "NICENANO" no aparece**:
  - Asegúrate de presionar el botón de reset DOS VECES rápidamente
  - Prueba con un cable USB diferente
  - Asegúrate de que el cable soporte datos (no solo carga)

- **El firmware no funciona después de flashear**:
  - Verifica que flasheaste el archivo correcto para cada mitad
  - Intenta flashear nuevamente en modo bootloader

- **Problemas con Bluetooth**:
  - Resetea ambas mitades presionando el botón una vez
  - Asegúrate de que ambos lados tengan el firmware flasheado

- **Errores de compilación en GitHub Actions**:
  - **Error: "FATAL ERROR: command exited with status 1: cmake --build"**:
    - Ve a la pestaña "Actions" en GitHub y abre el workflow que falló
    - Revisa los logs completos para identificar el error específico
    - Errores comunes:
      - **Sintaxis incorrecta en el keymap**: Verifica que todos los corchetes y llaves estén cerrados correctamente
      - **Configuración incorrecta del overlay**: Verifica que `chain-length` coincida con el número de LEDs de tu teclado (36 por cada mitad = 72 total)
      - **Dependencias faltantes**: Asegúrate de que `config/west.yml` esté correctamente configurado
    - Verifica que todos los archivos estén en el repositorio:
      - `.github/workflows/build.yml`
      - `build.yaml`
      - `config/sofle.keymap`
      - `config/sofle.conf`
      - `config/west.yml`
      - `config/boards/nice_nano_v2.overlay`
    - Si el error persiste, intenta compilar localmente con Docker para ver el error completo
  - **Error específico: "undefined reference to as_zmk_keycode_state_changed"**:
    - Este error está relacionado con la funcionalidad WPM (Words Per Minute)
    - La versión actual de ZMK en la rama `main` tiene un problema conocido con WPM
    - **Solución**: Deshabilita WPM comentando estas líneas en `config/sofle.conf`:
      ```
      # CONFIG_ZMK_WPM=y
      # CONFIG_ZMK_WIDGET_WPM_STATUS=y
      ```
    - El firmware compilará correctamente sin WPM, pero no tendrás el contador de palabras por minuto

## Archivos importantes de configuración:

- `config/sofle.keymap` - Define el mapa de teclas
- `config/sofle.conf` - Configuraciones del firmware (RGB, display, etc.)
- `build.yaml` - Configuración de compilación para GitHub Actions

## Notas adicionales:

- El teclado Sofle tiene 72 LEDs RGB (SK6812MINI)
- Usa encoders Alps Alpine EC11N1524402
- Tiene display OLED 128x32
- La configuración incluye soporte para RGB, encoders, display y Bluetooth

