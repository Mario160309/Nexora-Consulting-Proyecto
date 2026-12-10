<#
.SYNOPSIS
    Sistema de registro de equipos informáticos de TRIADA SPORT.

.DESCRIPTION
    Solicita al usuario los datos básicos de un equipo, valida la información
    introducida, muestra un mensaje según la memoria RAM y presenta una ficha final.

.NOTES
    Consultora: Nexora Consulting
    Autores:    Miquel y Mario
#>

# Convierte los errores no terminantes en excepciones para poder capturarlos con try/catch
$ErrorActionPreference = "Stop"

try {
    # ------------------------------------------------------------
    # 1. Mensaje de bienvenida
    # ------------------------------------------------------------
    Write-Host "============================================" -ForegroundColor Cyan
    Write-Host "  SISTEMA DE REGISTRO DE EQUIPOS" -ForegroundColor Cyan
    Write-Host "  TRIADA SPORT" -ForegroundColor Cyan
    Write-Host "============================================" -ForegroundColor Cyan
    Write-Host ""

    # ------------------------------------------------------------
    # 2 y 3. Solicitud de datos y almacenamiento en variables
    # ------------------------------------------------------------
    $nombreEquipo = (Read-Host "Nombre del equipo informático").Trim()
    $empleado     = (Read-Host "Nombre del empleado responsable").Trim()
    $departamento = (Read-Host "Departamento (Administración, Comercial o Logística)").Trim()
    $ramTexto     = (Read-Host "Memoria RAM instalada (en GB)").Trim()

    # ------------------------------------------------------------
    # 4. Comprobación de campos obligatorios (no vacíos)
    # ------------------------------------------------------------
    if ([string]::IsNullOrWhiteSpace($nombreEquipo)) {
        throw "El nombre del equipo no puede estar vacío."
    }

    if ([string]::IsNullOrWhiteSpace($empleado)) {
        throw "El nombre del empleado responsable no puede estar vacío."
    }

    # Validación del departamento (admite con o sin tilde y mayúsculas/minúsculas)
    switch -Wildcard ($departamento) {
        "administraci?n" { $departamento = "Administración" }
        "comercial"      { $departamento = "Comercial" }
        "log?stica"      { $departamento = "Logística" }
        default {
            throw "El departamento '$departamento' no es válido. Debe ser Administración, Comercial o Logística."
        }
    }

    # ------------------------------------------------------------
    # 5. Comprobación de la memoria RAM: número válido y mayor que cero
    # ------------------------------------------------------------
    # Se admite coma o punto como separador decimal
    $ramTexto = $ramTexto.Replace(",", ".")
    $ram = 0.0
    $esNumero = [double]::TryParse(
        $ramTexto,
        [System.Globalization.NumberStyles]::Float,
        [System.Globalization.CultureInfo]::InvariantCulture,
        [ref]$ram
    )

    if (-not $esNumero -or [double]::IsNaN($ram) -or [double]::IsInfinity($ram)) {
        throw "La memoria RAM debe ser un número válido. Valor introducido: '$ramTexto'."
    }

    if ($ram -le 0) {
        throw "La memoria RAM debe ser mayor que cero."
    }

    # ------------------------------------------------------------
    # 6. Mensaje según la cantidad de memoria RAM
    # ------------------------------------------------------------
    if ($ram -lt 8) {
        $estadoMemoria = "El equipo tiene poca memoria RAM."
    }
    elseif ($ram -le 16) {
        $estadoMemoria = "Memoria RAM adecuada."
    }
    else {
        $estadoMemoria = "El equipo dispone de una cantidad elevada de memoria RAM."
    }

    # ------------------------------------------------------------
    # 7. Ficha final del equipo
    # ------------------------------------------------------------
    Write-Host ""
    Write-Host "REGISTRO DE EQUIPO - TRIADA SPORT" -ForegroundColor Green
    Write-Host "Nombre del equipo: $nombreEquipo"
    Write-Host "Empleado responsable: $empleado"
    Write-Host "Departamento: $departamento"
    Write-Host "Memoria RAM: $ram GB"
    Write-Host "Estado de memoria: $estadoMemoria"
}
catch {
    # ------------------------------------------------------------
    # 8. Gestión de excepciones
    # ------------------------------------------------------------
    Write-Host ""
    Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "El equipo no se ha registrado. Ejecute el script de nuevo e introduzca los datos correctamente." -ForegroundColor Yellow
}
finally {
    Write-Host ""
    Write-Host "Fin del programa de registro de equipos." -ForegroundColor Cyan
}
