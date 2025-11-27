# Script de ayuda para flashear el teclado Sofle RGB con ZMK
# Este script te guiará a través del proceso de flasheo

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Flasheo de Sofle RGB con ZMK" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Verificar si hay archivos .uf2 en el directorio actual
$uf2Files = Get-ChildItem -Path . -Filter "*.uf2" -Recurse -ErrorAction SilentlyContinue

if ($uf2Files.Count -eq 0) {
    Write-Host "⚠ No se encontraron archivos .uf2 en el directorio actual." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Para compilar el firmware, puedes:" -ForegroundColor Yellow
    Write-Host "1. Usar GitHub Actions (recomendado):" -ForegroundColor Green
    Write-Host "   - Sube tu código a GitHub" -ForegroundColor White
    Write-Host "   - Ve a la pestaña 'Actions' y ejecuta el workflow" -ForegroundColor White
    Write-Host "   - Descarga los archivos .uf2 compilados" -ForegroundColor White
    Write-Host ""
    Write-Host "2. Usar zmk-build online:" -ForegroundColor Green
    Write-Host "   - Ve a https://zmk-build.github.io" -ForegroundColor White
    Write-Host "   - Conecta tu repositorio o sube los archivos de configuración" -ForegroundColor White
    Write-Host ""
    Write-Host "3. Compilar localmente con Docker (ver GUIA_FLASHEO.md)" -ForegroundColor Green
    Write-Host ""
} else {
    Write-Host "✓ Se encontraron $($uf2Files.Count) archivo(s) .uf2:" -ForegroundColor Green
    $uf2Files | ForEach-Object {
        Write-Host "  - $($_.Name)" -ForegroundColor White
    }
    Write-Host ""
}

Write-Host "Pasos para flashear el firmware:" -ForegroundColor Cyan
Write-Host ""
Write-Host "1. PREPARACIÓN:" -ForegroundColor Yellow
Write-Host "   - Desconecta la batería del Nice Nano V2 (si está conectada)" -ForegroundColor White
Write-Host "   - Conecta el cable USB al Nice Nano V2" -ForegroundColor White
Write-Host ""
Write-Host "2. MODO BOOTLOADER:" -ForegroundColor Yellow
Write-Host "   - Presiona el botón RESET del Nice Nano V2 DOS VECES rápidamente" -ForegroundColor White
Write-Host "   - Deberías ver un LED parpadeando" -ForegroundColor White
Write-Host "   - Debería aparecer un drive llamado 'NICENANO' en tu computadora" -ForegroundColor White
Write-Host ""
Write-Host "3. FLASHEAR:" -ForegroundColor Yellow
Write-Host "   - Arrastra el archivo .uf2 correspondiente al drive 'NICENANO'" -ForegroundColor White
Write-Host "   - Espera a que el dispositivo se reinicie automáticamente" -ForegroundColor White
Write-Host "   - Repite el proceso para la otra mitad del teclado" -ForegroundColor White
Write-Host ""
Write-Host "4. BLUETOOTH (opcional):" -ForegroundColor Yellow
Write-Host "   - Presiona RESET UNA VEZ en cada mitad para activar el modo BLE" -ForegroundColor White
Write-Host "   - Escanea desde tu dispositivo y conéctate a ambas mitades" -ForegroundColor White
Write-Host ""

# Verificar si hay un drive NICENANO montado
$niceNanoDrives = Get-PSDrive -PSProvider FileSystem | Where-Object { $_.DisplayRoot -like "*NICENANO*" }

if ($niceNanoDrives) {
    Write-Host "✓ ¡Se detectó un drive NICENANO!" -ForegroundColor Green
    Write-Host "  Drive(s) detectado(s):" -ForegroundColor White
    $niceNanoDrives | ForEach-Object {
        Write-Host "  - $($_.Name):\" -ForegroundColor White
    }
    Write-Host ""
    Write-Host "Ahora puedes copiar tu archivo .uf2 a este drive." -ForegroundColor Green
    Write-Host ""
    
    if ($uf2Files.Count -gt 0) {
        Write-Host "¿Quieres que te ayude a copiar un archivo .uf2?" -ForegroundColor Cyan
        Write-Host "Selecciona el archivo que quieres flashear:" -ForegroundColor White
        Write-Host ""
        for ($i = 0; $i -lt $uf2Files.Count; $i++) {
            Write-Host "$($i + 1). $($uf2Files[$i].Name)" -ForegroundColor White
        }
        Write-Host "0. No, lo haré manualmente" -ForegroundColor White
        Write-Host ""
        $choice = Read-Host "Opción"
        
        if ($choice -ge 1 -and $choice -le $uf2Files.Count) {
            $selectedFile = $uf2Files[$choice - 1]
            $targetDrive = $niceNanoDrives[0].Name + ":\"
            
            Write-Host ""
            Write-Host "Copiando $($selectedFile.Name) a $targetDrive..." -ForegroundColor Yellow
            Copy-Item -Path $selectedFile.FullName -Destination $targetDrive -Force
            Write-Host "✓ Archivo copiado exitosamente. El dispositivo se reiniciará automáticamente." -ForegroundColor Green
        }
    }
} else {
    Write-Host "⚠ No se detectó ningún drive NICENANO." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Asegúrate de:" -ForegroundColor White
    Write-Host "  1. Tener el Nice Nano V2 conectado por USB" -ForegroundColor White
    Write-Host "  2. Haber presionado el botón RESET DOS VECES rápidamente" -ForegroundColor White
    Write-Host "  3. Que el cable USB soporte transferencia de datos" -ForegroundColor White
    Write-Host ""
    Write-Host "Presiona cualquier tecla para salir..." -ForegroundColor Gray
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
}

Write-Host ""
Write-Host "Para más información, consulta GUIA_FLASHEO.md" -ForegroundColor Cyan

