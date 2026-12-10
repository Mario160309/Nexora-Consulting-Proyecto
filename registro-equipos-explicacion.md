# Registro de equipos de TRIADA SPORT: explicación del script

**Consultora:** Nexora Consulting
**Autores:** Miquel y Mario
**Archivo:** `registro-equipos.ps1`

---

## 1. Descripción general

El script `registro-equipos.ps1` es un pequeño programa en PowerShell que permite registrar la información básica de un equipo informático de TRIADA SPORT. Muestra un mensaje de bienvenida, solicita los datos al usuario, los guarda en variables, realiza comprobaciones, indica el estado de la memoria RAM y muestra por pantalla una ficha final del equipo.

**Ejecución:**

```powershell
.\registro-equipos.ps1
```

Si el sistema bloquea la ejecución de scripts, puede permitirse solo para la sesión actual con:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
```

---

## 2. Variables utilizadas

| Variable | Tipo de dato | Contenido |
|---|---|---|
| `$nombreEquipo` | Cadena de texto | Nombre del equipo informático (por ejemplo, `TS-ADM-01`). |
| `$empleado` | Cadena de texto | Nombre del empleado responsable del equipo. |
| `$departamento` | Cadena de texto | Departamento: Administración, Comercial o Logística. Se normaliza al valor correcto tras validarlo. |
| `$ramTexto` | Cadena de texto | Valor de RAM tal como lo escribe el usuario, antes de convertirlo a número. |
| `$ram` | Número (`double`) | Memoria RAM en GB, ya convertida a número tras comprobar que es válida. |
| `$esNumero` | Booleano | Resultado de intentar convertir `$ramTexto` en número (`True` o `False`). |
| `$estadoMemoria` | Cadena de texto | Mensaje que describe si la RAM es escasa, adecuada o elevada. |

Los datos se leen con `Read-Host`. Se aplica `.Trim()` para eliminar espacios sobrantes al principio y al final, de modo que un texto formado solo por espacios se trate como vacío.

---

## 3. Condiciones implementadas

### 3.1. Campos obligatorios

Se usa `[string]::IsNullOrWhiteSpace()` para comprobar que el nombre del equipo y el nombre del empleado no estén vacíos ni contengan solo espacios. Si lo están, se lanza un error con `throw`.

### 3.2. Validación del departamento

Una estructura `switch` con comodines (`-Wildcard`) comprueba que el departamento sea uno de los tres permitidos. Admite mayúsculas o minúsculas y con o sin tilde (por ejemplo, `administracion` o `Administración`). Cualquier otro valor genera un error.

### 3.3. Validación de la memoria RAM

1. Se sustituye la coma por un punto, para aceptar tanto `8,5` como `8.5`.
2. Se intenta convertir el texto a número con `[double]::TryParse()`. Si no es posible (por ejemplo, `abc`), se lanza un error.
3. Se descartan valores especiales como `NaN` o infinito.
4. Se comprueba que el valor sea **mayor que cero**; si es cero o negativo, se lanza un error.

### 3.4. Mensaje según la cantidad de RAM

Se usa una estructura `if / elseif / else`:

| Condición | Mensaje |
|---|---|
| Menos de 8 GB (`-lt 8`) | El equipo tiene poca memoria RAM. |
| De 8 a 16 GB, ambos incluidos (`-le 16`) | Memoria RAM adecuada. |
| Más de 16 GB | El equipo dispone de una cantidad elevada de memoria RAM. |

---

## 4. Gestión de errores

El script completo está dentro de un bloque `try / catch / finally`:

- **`try`:** contiene toda la lógica del programa. Cuando alguna comprobación falla, se lanza una excepción con `throw` y un mensaje claro que explica el problema.
- **`catch`:** captura cualquier excepción, muestra en rojo el mensaje (`$_.Exception.Message`) e informa de que el equipo no se ha registrado. Gracias a esto el programa no termina con un error técnico incomprensible.
- **`finally`:** se ejecuta siempre, haya habido error o no, y muestra un mensaje de fin del programa.

Además, al inicio se define `$ErrorActionPreference = "Stop"`. Con ello, cualquier error inesperado de PowerShell se convierte en una excepción y también es capturado por el bloque `catch`.

**Errores controlados:**

| Situación | Resultado |
|---|---|
| Nombre del equipo vacío | Error: el nombre del equipo no puede estar vacío. |
| Nombre del empleado vacío | Error: el nombre del empleado no puede estar vacío. |
| Departamento no válido | Error: indica los tres departamentos permitidos. |
| RAM no numérica (`abc`) | Error: la RAM debe ser un número válido. |
| RAM igual o menor que cero | Error: la RAM debe ser mayor que cero. |

---

## 5. Ejemplo de ejecución correcta

```text
============================================
  SISTEMA DE REGISTRO DE EQUIPOS
  TRIADA SPORT
============================================

Nombre del equipo informático: TS-ADM-01
Nombre del empleado responsable: Laura García
Departamento (Administración, Comercial o Logística): Administración
Memoria RAM instalada (en GB): 16

REGISTRO DE EQUIPO - TRIADA SPORT
Nombre del equipo: TS-ADM-01
Empleado responsable: Laura García
Departamento: Administración
Memoria RAM: 16 GB
Estado de memoria: Memoria RAM adecuada.

Fin del programa de registro de equipos.
```

## 6. Ejemplo con error

```text
Memoria RAM instalada (en GB): abc

ERROR: La memoria RAM debe ser un número válido. Valor introducido: 'abc'.
El equipo no se ha registrado. Ejecute el script de nuevo e introduzca los datos correctamente.

Fin del programa de registro de equipos.
```
