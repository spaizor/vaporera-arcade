---

# REVISOR OPUS 5.6

Revision del 22-12-2026 sobre la v1.2. Solo lectura: no se ha cambiado nada, ni se ha abierto o
cerrado Steam. Lo **comprobado** se ha visto fallar en una copia, con ficheros inventados y las
respuestas de las webs simuladas; lo **leido** sale de seguir el codigo. Los 301 tests pasan.

**Resumen:** es un proyecto muy cuidado, sobre todo en la escritura de `shortcuts.vdf`. Lo primero que
hay que arreglar es O1, que son dos lineas: cuando la busqueda devuelve **un solo** juego, se tira. Lo
segundo, O2: un juego que esta en dos tiendas se toma por uno que ha cambiado de sitio, y al anadirlo
sustituye al otro.

## Errores

### O1. Si la busqueda encuentra un solo juego, lo descarta (alta, comprobado)

`lib/Caratulas.ps1:267` (`Find-StoreId`) y `:387` (`Find-SgdbId`). Las dos hacen
`$cand = Get-...Candidatos` y luego `if (-not $cand.Count)`. Con un resultado, PowerShell desenvuelve la
lista y `$cand` es el objeto suelto; en la 5.1 un `pscustomobject` no tiene `.Count`, asi que sale vacio
y se da por no encontrado.

Es el peor caso posible: cuanto mas concreto es el nombre, mas facil es que haya un unico resultado, y
el bueno. Probado con el titulo exacto:

| Resultados | Store | SteamGridDB | Caratulas |
|---|---|---|---|
| 1 | nada | "no conoce" el juego | compuestas con lo local |
| 2 (el mismo y otro) | lo encuentra | lo encuentra | oficiales |

En la Store ademas no sale ninguna linea en el registro. Se puede salvar a mano con "Elegir otro
juego...", porque `Get-CandidatosJuego` si usa `@(...)`. Los tests no lo ven porque simulan las dos
funciones enteras.

**Arreglo:** `$cand = @(Get-StoreCandidatos ...)` y `$cand = @(Get-SgdbCandidatos ...)`, y un test de cada
una con un solo resultado.

### O2. El mismo juego en dos tiendas: anadir uno quita el otro (media, comprobado)

`lib/SteamCtl.ps1`, `Get-EstadoEnSteam`. "CAMBIADO EN STEAM" es *mismo nombre y otro exe*, sin mirar si el
exe de la entrada sigue existiendo. Con un juego instalado en Epic y en Xbox, y el de Epic ya en Steam, el
de Xbox sale como cambiado, con el texto "ya no arranca", aunque arranca. Al anadirlo se reemplaza sin
haber marcado "Reemplazar si ya existe" y la entrada de Epic desaparece. Entonces pasa a ser el de Epic
el que sale como cambiado, y asi cada vez.

**Arreglo:** antes de llamarlo cambiado, comprobar que la entrada vieja ya no vale: que su exe no existe
(con el mismo cuidado de `Test-EntradaNoInstalada` con las unidades de red) o que no es la de otro juego
detectado. Si sigue viva, tratarlo como un duplicado normal, que exige la casilla.

### O3. Un `config.json` que no se puede leer se sustituye por uno casi vacio (media, comprobado)

`lib/Config.ps1`, `Get-Config` y `Set-ConfigValor`. Si el fichero esta roto o lo tiene cogido otro programa
en ese momento, `Get-Config` devuelve una tabla vacia sin decir nada, y el siguiente guardado escribe solo
lo suyo. Y ese guardado llega solo: al arrancar, `Save-JuegosVistos` apunta los juegos. En la prueba, con
una coma de mas en el fichero, se perdieron la clave de SteamGridDB y los juegos elegidos a mano, sin aviso
ni copia. El cuidado que ya hay al escribir (al lado y cambiar de sitio) no cubre este caso.

**Arreglo:** que `Set-ConfigValor` distinga "no hay fichero" de "no lo puedo leer"; en el segundo caso,
apartarlo como `config.json.bak` y decirlo en el registro, o no guardar.

### O4. Las secuelas con numero romano, o si solo una lleva numero, pasan por el mismo juego (media, comprobado)

`lib/Caratulas.ps1`, `Get-ParecidoTitulo`. La regla del numero de la saga solo mira cifras. Con el minimo en
0,72, estos se dan por buenos:

| Se busca | Se acepta | Parecido |
|---|---|---|
| Final Fantasy VII | Final Fantasy VIII | 0,94 |
| Dark Souls II | Dark Souls III | 0,93 |
| The Witcher | The Witcher 3 | 0,85 |
| Portal | Portal 2 | 0,75 |

Solo ocurre si el bueno no sale en la Store, porque el exacto va delante. Pero la Store va primero: con
un acierto falso alli ya no se pregunta a SteamGridDB, que quiza si tiene el bueno.

**Arreglo:** pasar los romanos sueltos (II a XX) a cifras al normalizar. Y si solo un titulo lleva numero al
final, aceptarlo solo cuando parezca un anio (la excepcion que se queria era "2026 Edition").

### O5. Reemplazar con dos entradas del mismo juego deja dos iguales (baja, comprobado)

`lib/SteamCtl.ps1`, `Find-ShortcutDuplicado`, que usan `Add-SteamShortcut` e `Invoke-CambiosShortcuts`. Con una
entrada vieja que ya no arranca y, detras, la buena, "Reemplazar si ya existe" escribe encima de la primera
que casa, la vieja. Quedan dos entradas identicas y con el mismo appid. Es el caso que en Quitar ya se
resolvio con `Find-ShortcutParaQuitar`. **Arreglo:** usar ese mismo criterio (la mas exacta) para elegir cual
se reemplaza.

### O6. Actualizar un juego cambiado borra lo que se le hubiera puesto en Steam (baja, comprobado)

`lib/SteamCtl.ps1`, `New-EntradaShortcut`. La entrada se rehace de cero: se pierden las opciones de lanzamiento
escritas en Steam (un `-dx11`, por ejemplo), que estuviera oculta, el overlay desactivado y la fecha de la
ultima partida. Con "Reemplazar" se puede entender, pero en los CAMBIADO se hace solo y el mensaje habla
unicamente de las caratulas. **Arreglo:** en ese caso partir de la entrada vieja y cambiar solo `appid`, `Exe`,
`StartDir` e `icon`. Las opciones, solo si las detectadas estan vacias: en Epic y Ubisoft son la direccion del
juego.

### O7. Sin conexion no se dice que ha fallado la Store (baja, comprobado)

`lib/Caratulas.ps1`, `Get-StoreCandidatos`. El `catch` esta vacio: si no hay red, el registro pasa de
"Buscando en el catalogo" a componer con lo local, igual que si el juego no existiera. Con varios marcados se
anaden todos con caratulas pobres, se da por bueno y en el modo sencillo la ventana se cierra. SteamGridDB si
lo dice. **Arreglo:** una linea en el registro, y contarlo en el resumen del lote.

## Mejoras

- **O8. Avisar si hay un juego en marcha antes de cerrar Steam (leido).** `Stop-SteamYEsperar` no lo mira.
  Segun el propio README, Steam pide cerrarse a lo que ha lanzado, asi que un juego abierto desde Steam
  tambien recibiria esa orden, con la partida sin guardar. "2. Anadir a Steam" ni siquiera pregunta. Steam
  apunta el juego en marcha en `HKCU\Software\Valve\Steam`, valor `RunningAppID`; habria que descontar la
  propia Vaporera cuando se abre desde alli.
- **O9. `CrearAccesoDirecto -Quitar` a secas solo mira la carpeta de la aplicacion (leido).** Si el acceso esta en
  el Escritorio dice "No habia ningun acceso directo que quitar". El README lo cuenta bien en la parte de
  desinstalar, pero no en la de instalar. Al quitar podria mirar siempre los tres sitios.
