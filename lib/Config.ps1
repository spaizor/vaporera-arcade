# =====================================================================
#  Config.ps1 - Ajustes del usuario
#
#  Se guardan en %LOCALAPPDATA%\VaporeraArcade\config.json, fuera de la
#  carpeta de la aplicacion: asi funciona aunque este instalada en una
#  ruta sin permiso de escritura y la clave nunca acaba en el repositorio.
#  Lo que hay: la clave de SteamGridDB ('SgdbClave'), los juegos elegidos
#  a mano para las caratulas ('JuegosElegidos', mas abajo), los juegos ya
#  vistos para marcar los nuevos ('JuegosVistos', al final) y lo que lee y
#  escribe VaporeraArcade.ps1: si se arranca en el modo sencillo
#  ('ModoSencillo') y las casillas y el origen de las caratulas
#  ('IncluirApps', 'IncluirRecientes', 'BigPicture', 'OrigenArte').
# =====================================================================

function Get-ConfigRuta {
    return (Join-Path (Join-Path $env:LOCALAPPDATA 'VaporeraArcade') 'config.json')
}

# Lee config.json distinguiendo por que no hay ajustes. No lanza. Devuelve Valores (hashtable),
# Motivo (el error) y Estado:
#   'ok'         leido
#   'falta'      no hay fichero, o esta en blanco: no hay nada que perder
#   'roto'       no es el JSON de unos ajustes
#   'bloqueado'  esta ahi y no se deja leer (lo tiene cogido otro programa, sin permiso)
function Read-ConfigFichero {
    $r = [pscustomobject]@{ Estado = 'falta'; Valores = @{}; Motivo = '' }
    $f = Get-ConfigRuta
    $texto = $null
    # un antivirus o una copia de seguridad lo sueltan enseguida: se intenta tres veces
    for ($i = 1; $i -le 3; $i++) {
        if (-not [IO.File]::Exists($f)) { $r.Estado = 'falta'; $r.Motivo = ''; return $r }
        try { $texto = [IO.File]::ReadAllText($f); break }
        catch {
            $r.Estado = 'bloqueado'; $r.Motivo = $_.Exception.GetBaseException().Message
            if ($i -lt 3) { Start-Sleep -Milliseconds 80 }
        }
    }
    if ($null -eq $texto) { return $r }
    $r.Estado = 'falta'; $r.Motivo = ''
    if (-not $texto.Trim()) { return $r }
    try {
        $obj = ConvertFrom-Json -InputObject $texto
        # 'null', un numero o una lista son JSON, pero no unos ajustes
        if ($obj -isnot [System.Management.Automation.PSCustomObject]) { throw 'no contiene unos ajustes' }
        foreach ($p in $obj.PSObject.Properties) { $r.Valores[$p.Name] = $p.Value }
        $r.Estado = 'ok'
    } catch {
        $r.Estado = 'roto'; $r.Valores = @{}; $r.Motivo = $_.Exception.GetBaseException().Message
    }
    return $r
}

# Devuelve los ajustes como hashtable (vacia si no hay fichero o no se puede leer). Solo el
# primer nivel: lo anidado llega como lo deja ConvertFrom-Json, pscustomobject y listas.
# Solo para consultar: lo que se vaya a volver a guardar, con Get-ConfigParaGuardar.
function Get-Config { return (Read-ConfigFichero).Valores }

# Lo mismo, pero lanza si el fichero esta y no se puede leer: tomarlo por vacio y guardar
# encima borraria la clave y los juegos elegidos a mano.
function Get-ConfigParaGuardar {
    $r = Read-ConfigFichero
    if ($r.Estado -eq 'roto' -or $r.Estado -eq 'bloqueado') {
        throw "config.json no se puede leer y no lo toco, para no perder lo que tiene: $($r.Motivo)"
    }
    return $r.Valores
}

# Se llama una vez al arrancar, antes de leer nada. Un config.json roto se aparta al lado, con
# la fecha en el nombre, y se empieza uno nuevo; uno bloqueado se deja donde esta (se podra leer
# mas tarde). No lanza. Devuelve lo que hay que contarle al usuario, o ''.
function Repair-Config {
    $r = Read-ConfigFichero
    if ($r.Estado -eq 'bloqueado') {
        return "No he podido leer tus ajustes (config.json): $($r.Motivo) No se han perdido: cierra la Vaporera y vuelve a abrirla."
    }
    if ($r.Estado -ne 'roto') { return '' }
    $f = Get-ConfigRuta
    $apartado = "$f.roto-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
    try { [IO.File]::Move($f, $apartado) }
    catch {
        return "Tus ajustes (config.json) están dañados y no he podido apartarlos: no se guardará nada. $($_.Exception.GetBaseException().Message)"
    }
    return ("Tus ajustes (config.json) estaban dañados: empiezo con unos nuevos. Los de antes, con la clave de " +
            "SteamGridDB y los juegos elegidos a mano, están en $(Split-Path $apartado -Leaf), en la misma carpeta.")
}

# Guarda un ajuste. Un valor vacio ($null, '' o una lista sin nada) lo borra. Lanza si no se
# puede leer lo que ya hay (Get-ConfigParaGuardar) o no se puede escribir.
function Set-ConfigValor {
    param([Parameter(Mandatory)][string]$Nombre, $Valor)
    $cfg = Get-ConfigParaGuardar
    # No vale mirar [string]$Valor: una lista con un solo pscustomobject da '' y se borraria
    $vacio = ($null -eq $Valor) -or ($Valor -is [string] -and $Valor -eq '') -or
             ($Valor -is [System.Collections.ICollection] -and $Valor.Count -eq 0)
    if ($vacio) { $cfg.Remove($Nombre) } else { $cfg[$Nombre] = $Valor }
    $f = Get-ConfigRuta
    $dir = Split-Path $f -Parent
    if (-not (Test-Path -LiteralPath $dir)) { [void](New-Item -ItemType Directory -Path $dir -Force) }
    # -Depth: por defecto ConvertTo-Json corta a dos niveles y lo de mas adentro lo escribe
    # como texto ('System.Collections.Hashtable')
    $json = New-Object PSObject -Property $cfg | ConvertTo-Json -Depth 8
    # Al lado y cambiado de sitio al final, como shortcuts.vdf: escribiendo encima, un corte a
    # medias deja el fichero truncado, que se lee como vacio, y con el se pierden la clave y lo
    # elegido a mano. NullString y no $null: PS lo pasa como '' y Replace lo rechaza.
    $tmp = "$f.tmp"
    [IO.File]::WriteAllText($tmp, $json, (New-Object Text.UTF8Encoding($false)))
    if (Test-Path -LiteralPath $f) {
        try { [IO.File]::Replace($tmp, $f, [NullString]::Value) }
        catch { Move-Item -LiteralPath $tmp -Destination $f -Force }
    } else {
        Move-Item -LiteralPath $tmp -Destination $f
    }
}

# ---------------------------------------------------------------------
#  Juegos elegidos a mano en la galeria ("Elegir otro juego...")
#
#  Se guardan para que la eleccion siga ahi al cerrar el programa: la proxima vez que se
#  preparan las caratulas de ese juego se usa el elegido, sin buscar por el nombre. En
#  config.json van en 'JuegosElegidos', una lista con un elemento por juego:
#    Exe, Opciones       el juego del PC: su exe y las opciones de lanzamiento con las que se
#                        detecto (OpcionesOrigen de New-Juego). No vale el appid, que cambia con
#                        el nombre; ni el exe solo, que los juegos de Epic y de Ubisoft comparten
#                        (el del lanzador) y se distinguen por las opciones; ni las opciones del
#                        cuadro de texto, que se pueden editar.
#    Fuente, Id, Titulo  el elegido: un resultado de Get-CandidatosJuego
#  Una lista y no una tabla con el juego de clave: ConvertFrom-Json no admite dos claves que
#  solo cambien en las mayusculas, y una ruta se puede escribir de las dos formas.
# ---------------------------------------------------------------------

# La lista guardada (usar @(...) al recogerla). Get-Config la devuelve como pscustomobject, y
# si el fichero se ha tocado a mano puede traer cualquier cosa: lo que no este entero, fuera.
# Con -ParaGuardar (la lista se va a cambiar y volver a escribir) lanza si no se puede leer.
function Get-JuegosElegidos {
    param([switch]$ParaGuardar)
    $cfg = $(if ($ParaGuardar) { Get-ConfigParaGuardar } else { Get-Config })
    $lista = @()
    foreach ($e in @($cfg['JuegosElegidos'])) {
        if (-not $e -or -not $e.Exe -or -not $e.Fuente -or -not $e.Id) { continue }
        $lista += [pscustomobject]@{
            Exe = [string]$e.Exe; Opciones = [string]$e.Opciones
            Fuente = [string]$e.Fuente; Id = [string]$e.Id; Titulo = [string]$e.Titulo
        }
    }
    return $lista
}

# El elegido de ese juego dentro de $Lista (la de Get-JuegosElegidos), o $null. Sin
# distinguir mayusculas, como las rutas de Windows.
function Find-JuegoElegido {
    param([object[]]$Lista, [string]$Exe, [string]$Opciones = '')
    foreach ($e in @($Lista)) {
        if ($e -and ([string]$e.Exe) -eq $Exe -and ([string]$e.Opciones) -eq $Opciones) { return $e }
    }
    return $null
}

# Guarda el elegido de un juego, en lugar del que tuviera. Devuelve la lista como queda.
function Set-JuegoElegido {
    param(
        [Parameter(Mandatory)][string]$Exe,
        [string]$Opciones = '',
        [Parameter(Mandatory)][string]$Fuente,
        [Parameter(Mandatory)][string]$Id,
        [string]$Titulo = ''
    )
    $lista = @(Get-JuegosElegidos -ParaGuardar | Where-Object { -not ($_.Exe -eq $Exe -and $_.Opciones -eq $Opciones) })
    $lista += [pscustomobject]@{ Exe = $Exe; Opciones = $Opciones; Fuente = $Fuente; Id = $Id; Titulo = $Titulo }
    Set-ConfigValor -Nombre 'JuegosElegidos' -Valor $lista
    return $lista
}

# Olvida el elegido de un juego: se vuelve a buscar por el nombre. Devuelve la lista como
# queda; si no habia ninguno, no escribe nada.
function Remove-JuegoElegido {
    param([Parameter(Mandatory)][string]$Exe, [string]$Opciones = '')
    $antes = @(Get-JuegosElegidos -ParaGuardar)
    $lista = @($antes | Where-Object { -not ($_.Exe -eq $Exe -and $_.Opciones -eq $Opciones) })
    if ($lista.Count -ne $antes.Count) { Set-ConfigValor -Nombre 'JuegosElegidos' -Valor $lista }
    return $lista
}

# ---------------------------------------------------------------------
#  Los juegos ya vistos, para marcar los nuevos ('JuegosVistos')
#
#  Se guarda una huella de cada juego (de su exe y de las opciones con las que se detecto) y
#  no la ruta: asi config.json no lleva la lista de lo instalado con el nombre de usuario de
#  Windows dentro. Sin la clave (la primera vez) no hay con que comparar y no se marca ninguno.
# ---------------------------------------------------------------------

# 16 caracteres hexadecimales del SHA-256, sin distinguir mayusculas (rutas de Windows)
function Get-HuellaJuego {
    param([string]$Exe, [string]$Opciones = '')
    $sha = [Security.Cryptography.SHA256]::Create()
    try { $bytes = $sha.ComputeHash([Text.Encoding]::UTF8.GetBytes(("$Exe|$Opciones").ToLowerInvariant())) }
    finally { $sha.Dispose() }
    return (-join ($bytes[0..7] | ForEach-Object { $_.ToString('x2') }))
}

# Las huellas guardadas como tabla (huella -> $true), o $null si nunca se ha guardado ninguna.
# Una tabla y no una lista: vacia, una lista se quedaria en $null al devolverla.
function Get-JuegosVistos {
    $cfg = Get-Config
    if (-not $cfg.ContainsKey('JuegosVistos')) { return $null }
    $vistos = @{}
    foreach ($h in @($cfg['JuegosVistos'])) { if ($h) { $vistos[[string]$h] = $true } }
    return $vistos
}

# Las suma a las que ya haya en el fichero: si al arrancar no se pudo leer, quien llama no las
# conoce, y sin ellas los juegos de siempre saldrian como nuevos.
function Set-JuegosVistos {
    param([string[]]$Huellas = @())
    $antes = @((Get-ConfigParaGuardar)['JuegosVistos'] | ForEach-Object { [string]$_ })
    Set-ConfigValor -Nombre 'JuegosVistos' -Valor @(@($antes) + @($Huellas) | Where-Object { $_ } | Sort-Object -Unique)
}
