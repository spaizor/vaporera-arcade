# Vaporera Arcade

*[English version](README.en.md)*

Añade a tu biblioteca de Steam los juegos de otras plataformas (Xbox Game Pass, Epic Games,
GOG, Ubisoft Connect, Microsoft Store…) con un par de clics, y con sus carátulas.

Steam permite añadir «juegos que no son de Steam», pero a mano: hay que buscar el ejecutable,
averiguar cómo se lanza cada juego y conseguir las imágenes con el tamaño correcto. Vaporera
Arcade lo hace por ti. Detecta lo que tienes instalado, descarga el arte oficial y crea el
acceso directo, de modo que el juego aparece en Big Picture como uno más.

![La ventana de Vaporera Arcade, con la lista de juegos detectados a la izquierda y la vista previa de las carátulas a la derecha](docs/captura.png)

## Características

- **Detección automática** de los juegos instalados, según su origen:

  | Origen | Dónde lo busca | Cómo lo lanza |
  |---|---|---|
  | Xbox / Game Pass | `<unidad>\XboxGames\*\Content\` | `gamelaunchhelper.exe`, el lanzador oficial |
  | Ubisoft Connect | Registro de Windows | `UbisoftConnect.exe` con `uplay://launch/<id>/0` |
  | Epic Games | Manifiestos de `ProgramData\Epic` | El ejecutable del juego |
  | GOG | Registro de Windows | El ejecutable del juego (o su DOSBox/ScummVM), con los argumentos del registro |
  | Apps de la Microsoft Store | Menú Inicio | `explorer.exe shell:AppsFolder\<AUMID>` |
  | Programas recientes | Historial de ejecución de Windows | El ejecutable |
  | Cualquier otro | Botón *Examinar .exe…* | El ejecutable |

  Las apps de la Store y los programas recientes están desactivados por defecto, porque llenan
  la lista de cosas que no son juegos. Se activan con sus casillas.

  Los contenidos descargables (DLC) de Xbox / Game Pass, que Windows instala en su propia
  carpeta como si fueran juegos, no salen en la lista: se abren desde el juego principal.

- **Carátulas automáticas.** Genera las imágenes que usa Steam: portada, cápsula, hero,
  logo e icono.
- **Vista previa.** Puedes ver las carátulas antes de modificar nada en Steam y, si alguna no
  te gusta, elegir otra entre las que hay en la Microsoft Store y en SteamGridDB.
- **Varios juegos de una vez.** Marca sus casillas y añádelos o quítalos cerrando Steam una
  sola vez.
- **Marca los juegos que ya están en Steam** y los muestra al final de la lista. Se consideran
  repetidos los que tengan el mismo nombre, o el mismo ejecutable con las mismas opciones.
- **Te dice qué hay que mirar** (ver *Lo que dice la lista*): los juegos **nuevos** desde la
  última vez, los que están en Steam con una ruta que **ya no funciona** (se arreglan
  añadiéndolos otra vez, con sus carátulas) y lo que sigue en Steam aunque **ya no esté
  instalado**, para quitarlo.
- **Recuerda las casillas** y el origen de las carátulas para la próxima vez.
- **Copia de seguridad** de `shortcuts.vdf` antes de cada escritura.
- **Reabre Steam** al terminar, en Big Picture si lo prefieres.
- **Se maneja con el teclado o con un mando** de Xbox (o compatible), sin ratón.
- **Modo sencillo**: solo los juegos, en grande, para marcarlos y añadirlos o quitarlos con el
  mando.
- **Se añade a sí misma a Steam**, con sus carátulas, para abrirla desde Big Picture con el
  mando. El botón **Big Picture** te devuelve a Steam y la cierra.

## Requisitos

- Windows 10 u 11.
- Windows PowerShell 5.1, que ya viene instalado en Windows. No hace falta PowerShell 7.
- Steam instalado, con al menos una sesión iniciada en el equipo.
- Conexión a internet para descargar las carátulas. Sin conexión, las compone con las imágenes
  que traiga el propio juego.
- Opcional: un mando de Xbox o uno compatible con XInput (muchos tienen un modo «X-input»).

## Instalación

1. Descarga el proyecto (botón **Code → Download ZIP**) y descomprímelo en una carpeta
   donde tengas permiso de escritura, por ejemplo `Documentos\Vaporera Arcade`.
2. Haz doble clic en **`CrearAccesoDirecto.cmd`**. Desbloquea los ficheros descargados y crea
   el acceso directo **Vaporera Arcade**, que abre la aplicación sin ventana de consola.

   Desde PowerShell puedes crear además el acceso directo en otros sitios:

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\CrearAccesoDirecto.ps1 -Escritorio -MenuInicio
   ```

   Las mismas opciones valen con el `.cmd` (`CrearAccesoDirecto.cmd -Escritorio`), y con
   `-Quitar` se borran los accesos directos creados, estén en la carpeta, en el Escritorio o en
   el menú Inicio. Si alguno es de otra copia de la aplicación, no lo toca y te lo dice.

   > Es el `.cmd` y no el `.ps1` porque **Windows no ejecuta los `.ps1` con doble
   > clic**: los abre en un editor. El `.cmd` solo llama al script de al lado.

**Vaporera Arcade es portable: la carpeta que has descomprimido *es* el programa.** No se
instala nada: el script no copia nada a ningún otro sitio ni toca el registro de Windows;
solo desbloquea los ficheros y crea un acceso directo que apunta a esta misma carpeta.
Descomprime donde quieras tenerlo de forma permanente y **no la borres ni la muevas**
después, o el acceso directo dejará de funcionar (si la mueves, vuelve a ejecutar
`CrearAccesoDirecto.cmd` desde la nueva ubicación). Lo único que sobra al terminar es el ZIP
descargado.

> **SmartScreen y antivirus.** Windows marca como peligroso todo lo que se descarga de
> internet, y un `.ps1` bajado de la red dispara además el aviso de la directiva de ejecución.
> Por eso el script se lanza con `-ExecutionPolicy Bypass` y lo primero que hace es
> `Unblock-File` sobre los ficheros de la carpeta. Si tu antivirus protesta, es por el mismo
> motivo: un script que no está firmado. Puedes leer los scripts antes de ejecutarlos, que para
> eso el código está a la vista.

> **Importante:** los ficheros `.ps1` están guardados en UTF-8 **con BOM**. Si los editas,
> mantén esa codificación; si no, PowerShell 5.1 mostrará mal las tildes y la ñ.

## Uso

Haz doble clic en el acceso directo **Vaporera Arcade** que creó `CrearAccesoDirecto.cmd`. Abre la
aplicación sin mostrar la consola. También puedes ejecutar el script a mano:

```powershell
powershell -ExecutionPolicy Bypass -STA -File .\VaporeraArcade.ps1
```

1. Elige un juego de la lista. Puedes filtrarla con el buscador.
2. Si quieres, cambia el nombre con el que aparecerá en Steam o las opciones de lanzamiento.
3. Pulsa **1. Preparar carátulas** y revisa la vista previa. Mientras prepara, la ventana sigue
   respondiendo y el mismo botón sirve para cancelar.
4. Si quieres otra imagen, **pulsa la que quieras cambiar** (portada, cápsula, hero o logo; el
   icono sale de ellas). Se abre una ventana con la actual y las demás que hay en la Store y en
   SteamGridDB, que van apareciendo según se descargan; pulsa la que prefieras. La nueva se
   descarga entera y sustituye a la de la vista previa (también se puede cancelar). Si cambias
   el logo, el icono se rehace con él. Sin clave de SteamGridDB solo salen las de la Store, que
   suelen ser pocas. En esa misma ventana:
   - **Cargar imagen…** usa una imagen tuya del disco (PNG, JPG, BMP o GIF), recortada a la
     medida del hueco.
   - **Elegir otro juego…** sirve cuando las carátulas son de otro juego, o no se ha
     encontrado ninguno porque el nombre detectado no se parece al real. Busca en la Store y en
     SteamGridDB con el nombre que escribas, y al elegir el bueno se preparan otra vez todas las
     carátulas con él. El nombre con el que aparece en Steam no cambia.

     **La elección se recuerda**, también al cerrar la aplicación: la próxima vez que prepares
     ese juego se usa el elegido, sin buscar por el nombre. Encima del desplegable *Origen de
     las carátulas* sale cuál es (*Elegido a mano: «…»*) y, a su lado, el botón **Olvidar**,
     que lo borra para volver a buscar por el nombre. El juego se reconoce por su ejecutable y
     por las opciones de lanzamiento con las que se detectó: la elección sigue valiendo aunque
     le cambies el nombre, pero no si lo reinstalas en otra carpeta.

   ![La galería de la portada de un juego: la actual y las demás de la Store y de SteamGridDB, con los botones «Elegir otro juego…» y «Cargar imagen…» debajo](docs/captura-galeria.png)

   ![La ventana «Elegir el juego»: un cuadro de búsqueda y la lista de resultados de la Store y de SteamGridDB, con el parecido de cada uno y el juego de ahora marcado](docs/captura-elegir.png)

5. Pulsa **2. Añadir a Steam**. La aplicación cierra Steam, añade el juego, copia las imágenes
   y vuelve a abrir Steam.

Para deshacerlo, **Quitar de Steam** (ver *Quitar un juego*).

**Varios juegos a la vez.** Marca sus casillas en la lista y pulsa **Añadir (N)** o **Quitar
(N)**, debajo de ella. Steam se cierra una sola vez para todos y `shortcuts.vdf` se escribe una
vez, con una sola copia de seguridad. Al añadir, primero se preparan las carátulas de cada uno
en segundo plano (se cancela con el mismo botón que *1. Preparar carátulas*); el juego que
tengas en la vista previa usa las imágenes que hayas elegido en ella, y el seleccionado, el
nombre y las opciones que hayas escrito. Los que tengan un juego elegido a mano se preparan
con él. Los que ya están en Steam se saltan, salvo que marques *Reemplazar si ya existe*; los
**CAMBIADO EN STEAM** se actualizan, con las carátulas que ya tenían (si el ejecutable viejo sigue
en el disco, preguntando antes; los que dejes como están no impiden añadir los demás). Si
uno falla, los demás siguen, y al final el registro muestra un resumen. Marcar un juego no lo
selecciona.

Casillas de la parte inferior:

- **Reabrir Steam en Big Picture:** al terminar abre Steam directamente en modo Big Picture. Si
  todo ha ido bien, la aplicación se cierra, también al quitar, porque Big Picture la taparía.
  Si algo falla, se queda abierta para que veas qué ha pasado.
- **Reemplazar si ya existe:** sobrescribe el acceso directo si ya había uno con el mismo
  nombre o el mismo ejecutable. Se escribe de cero: si en Steam le habías puesto opciones de
  lanzamiento o lo habías ocultado, se pierde. Si es el mismo juego en otra tienda, el nuevo
  sustituye al otro.

La aplicación recuerda para la próxima vez *Reabrir Steam en Big Picture*, *Apps de la Store*,
*Programas recientes* y el *Origen de las carátulas*. *Reemplazar si ya existe* no: se queda
siempre desmarcada al abrir, para que no reemplace juegos sin que te des cuenta.

### Lo que dice la lista

Debajo del nombre de cada juego sale de dónde es y, si hace falta, una marca. Los que piden
algo van arriba:

| Marca | Qué quiere decir | Qué hacer |
|---|---|---|
| **NUEVO** | Un juego de Xbox / Game Pass, Epic, GOG o Ubisoft que no estaba la última vez que abriste la aplicación. La marca dura hasta que la cierras. | Añadirlo, si quieres. |
| **CAMBIADO EN STEAM** | Está en Steam con su nombre, pero con otro ejecutable: el juego se ha movido de carpeta o de disco, o una actualización le ha cambiado el `.exe`. Lo normal es que el acceso directo de Steam ya no lo arranque. | Añadirlo otra vez, sin marcar *Reemplazar si ya existe*: se actualiza en su sitio. Si el ejecutable viejo sigue en el disco (otro lanzador que añadiste a mano, por ejemplo), antes te pregunta; para tener los dos, cámbiale el nombre. Con *Añadir marcados* conserva las carátulas que ya tenía (también las elegidas a mano), sin descargar nada. Lo que le hubieras puesto en Steam (oculto, overlay, última partida) se conserva; las opciones de lanzamiento, también, salvo que el juego necesite las suyas. |
| **YA EN STEAM** | Ya está. | Nada, o quitarlo. |
| **EN STEAM DESDE OTRA TIENDA** | Tienes el mismo juego en dos tiendas y el que está en Steam es el otro. | Nada. Si quieres los dos, cámbiale el nombre antes de añadirlo; si quieres este en lugar del otro, marca *Reemplazar si ya existe*. |
| **NO INSTALADO** | Está en Steam, pero el juego ya no está: su ejecutable no existe, o es de Epic o de Ubisoft y no sale en la búsqueda. | Quitarlo (solo se puede quitar). |
| **SOLO EN STEAM** | Está en Steam, pero no sale en la búsqueda: lo añadiste a mano o con otro programa, o es de una casilla quitada (*Apps de la Store*, *Programas recientes*). | Quitarlo, si ya no lo quieres (solo se puede quitar). |

Para saber qué juegos son nuevos, la aplicación guarda en `config.json` una **huella** de cada
juego (16 letras y números calculados a partir de su ejecutable), no su ruta ni su nombre. La
primera vez que se abre no hay con qué comparar y no sale ninguno como nuevo.

### Con el teclado o con el mando, desde Big Picture

Todo se puede hacer sin ratón. Con el teclado: el tabulador (y Mayús+Tab) pasa de un control a
otro, las flechas se mueven por la lista y por la galería, **Enter** pulsa (y selecciona el
juego de la lista que tiene el foco), **Espacio** marca o desmarca un juego, **Escape** cierra
la ventana abierta y **F4** abre el desplegable del origen de las carátulas.

Con un mando, cada botón hace lo de una tecla:

| Mando | Hace |
|---|---|
| Cruceta o stick izquierdo | Moverse (si lo mantienes, se repite) |
| A | Pulsar lo que tiene el foco: un botón, una casilla, el desplegable, un juego de la lista |
| B | Cerrar la ventana o el desplegable |
| X | Marcar o desmarcar el juego en la lista |
| LB / RB | Ir al control anterior o al siguiente |

El mando solo maneja la aplicación cuando su ventana está delante: si juegas a otra cosa, no
le hace nada. Al conectarlo, el registro de la ventana lo dice. Para escribir (el nombre, el
buscador, la clave de SteamGridDB) hace falta un teclado, de verdad o el de pantalla de Windows.

**Para abrirla desde Big Picture**, pulsa **Añadir Vaporera a Steam**, arriba a la derecha: la
añade a tu biblioteca con sus propias carátulas, como cualquier otro juego (cierra Steam y lo
vuelve a abrir). El botón ya no sale una vez está añadida; si mueves la carpeta de la
aplicación, sale como **Actualizar Vaporera en Steam** para corregir la ruta. Y **Big Picture**,
a su lado, abre Steam en Big Picture (o lo arranca) y cierra la aplicación, como al salir de un
juego.

Si la abres desde Steam, Steam la trata como un juego en marcha: cuando la aplicación cierra
Steam para añadir o quitar algo, Steam le pide que se cierre, ella sigue hasta terminar (lo
dice el registro) y Steam tarda unos segundos más en cerrarse.

### Modo sencillo

El botón **Modo sencillo**, arriba a la derecha, deja solo lo justo para el mando: la lista de
juegos en grande y los botones **Añadir marcados** y **Quitar marcados**. Marca los juegos
con **A** o **X** (con el teclado, Enter o Espacio) y pulsa *Añadir marcados*, aunque sea uno
solo. **Modo avanzado** vuelve a la ventana completa, y la aplicación se abre en el último
modo que usaste.

![El modo sencillo: la lista de juegos en grande, con sus casillas, y debajo los botones «Añadir marcados» y «Quitar marcados»](docs/captura-sencillo.png)

- **Solo salen los juegos** de Xbox / Game Pass, Epic, GOG y Ubisoft, los nuevos arriba, y
  los que están en Steam pero ya no están instalados (**NO INSTALADO**), para quitarlos con el
  mando. Las apps de la Store, los programas recientes, los elegidos con *Examinar .exe…* y lo
  que sale como **SOLO EN STEAM** se quedan en el modo avanzado.
- **Usa lo que tengas puesto en el modo avanzado**: el origen de las carátulas, el juego
  elegido a mano de cada uno, *Reabrir Steam en Big Picture* y *Reemplazar si ya existe*.
- **Al terminar de añadir, la aplicación se cierra sola** (también con *Añadir Vaporera a
  Steam*): Steam se vuelve a abrir y la taparía, y con el mando no podrías volver a ella. Si
  algo falla, o un juego se queda sin todas sus carátulas, se queda abierta y lo dice debajo
  de los botones. El detalle está en el registro del modo avanzado.
- Mientras se preparan las carátulas, *Añadir marcados* pasa a ser **Cancelar**.

## De dónde salen las carátulas

Por orden de preferencia:

1. **Microsoft Store.** Los juegos de Xbox / Game Pass indican su identificador de la Store
   en `MicrosoftGame.config`. Con él, el catálogo público de la Store devuelve el arte oficial
   del juego sin necesidad de claves. En los juegos de otros orígenes se busca por el nombre.
2. **SteamGridDB** (opcional). Se usa cuando la Store no tiene el juego. Necesita una clave de
   API, que es gratuita: consíguela en tu [perfil de SteamGridDB](https://www.steamgriddb.com/profile/preferences/api),
   pulsa **Ajustes…** en la aplicación, pégala y usa **Probar** para comprobar que funciona.
   Se guarda en `%LOCALAPPDATA%\VaporeraArcade\config.json`, fuera de la carpeta de la aplicación.

   ![La ventana de Ajustes, con el cuadro para la clave de API de SteamGridDB y los botones Probar, Guardar y Cancelar](docs/captura-ajustes.png)

3. **Imágenes del propio juego.** Si no hay nada más, compone las carátulas con el fondo y el
   logo que trae el juego instalado (en Ubisoft y GOG, su icono a 256×256; en los clásicos de
   GOG, el del juego y no el de DOSBox o ScummVM). En las apps de la Store usa el icono de la
   propia app, el mismo que enseña Windows en el menú Inicio, con el nombre de la app al lado,
   porque el icono solo no siempre basta para reconocerla.

Cuando se busca por el nombre, se compara el título de cada resultado con el del juego y se
descarta el que no cuadre, en vez de quedarse con el primero: buscar el ejecutable `obs64` no
trae la carátula de otro programa, y buscar `Forza Horizon 5` no devuelve la de `Forza
Horizon 6`, ni buscar `Portal` la de `Portal 2`. Lo descartado queda anotado en el registro. El precio es que un juego cuyo nombre
detectado no se parece al real (un programa reciente sale con el nombre de su ejecutable) se
queda con las imágenes que trae instaladas; para esos casos está **Elegir otro juego…** en la
vista previa, y lo que elijas ahí se recuerda.

El catálogo de la Store se consulta con el país y el idioma de la configuración regional de
Windows, así que los títulos y el arte llegan en tu idioma. Si la Store no conoce ese país, se
usa el de España.

Con el desplegable **Origen de las carátulas** puedes forzar de dónde salen:

| Opción | Qué hace |
|---|---|
| Automático | Store, luego SteamGridDB, luego las imágenes del juego (lo normal) |
| Solo Microsoft Store | No consulta SteamGridDB |
| Solo SteamGridDB | Se salta el catálogo de la Store |
| Solo imágenes del propio juego | No consulta nada por internet |

Esto decide lo que sale al preparar. Después, en la vista previa, cada imagen se puede cambiar
por otra de la Store o de SteamGridDB, sea cual sea el origen elegido.

Si el juego tiene uno elegido a mano (ver *Elegir otro juego…*), se usa con *Automático* y con
el *Solo…* del sitio del que salió. Con los otros orígenes manda el desplegable: la línea de
encima avisa de que *no se usa con este origen*, y con *Solo imágenes del propio juego* sigue
sin consultarse nada por internet.

Imágenes que se generan en `Steam\userdata\<usuario>\config\grid\`:

| Fichero | Tamaño | Dónde se ve |
|---|---|---|
| `<appid>p.png` | 600×900 | Portada vertical de la biblioteca y de Big Picture |
| `<appid>.png` | 460×215 | Cápsula horizontal |
| `<appid>_hero.png` | 1920×620 | Cabecera de la página del juego |
| `<appid>_logo.png` | Variable | Logo sobre la cabecera |
| `<appid>_icon.png` | 256×256 | Icono de la lista |

El logo solo se genera cuando la imagen encontrada es un logo de verdad: transparente o
apaisado. El catálogo de la Store devuelve muchas veces la baldosa cuadrada del menú Inicio,
que con su fondo encima de la cabecera queda mal; esa imagen se aprovecha para el icono.

El icono no lo busca Steam por el nombre del fichero: lo saca del campo `icon` del acceso
directo, y la aplicación lo apunta al `_icon.png` generado. Si el juego no tiene arte en
internet ni imágenes propias, ese campo se queda apuntando al `.exe` y Steam usa su icono.

## Limitaciones conocidas

Son limitaciones de Steam y de cada plataforma, no de esta aplicación:

- **Xbox / Game Pass:** Steam no muestra el overlay ni cuenta las horas de juego.
  `gamelaunchhelper.exe` arranca el juego y termina, así que Steam deja de seguir el proceso.
- **Apps de la Microsoft Store:** ocurre lo mismo. Además, la ventana puede quedar detrás de
  Big Picture.
- **Si cambia el ejecutable de un juego, cambia su identificador en Steam** y el acceso
  directo deja de funcionar. La lista lo marca como **CAMBIADO EN STEAM**: añádelo otra vez y
  se actualiza. Si en Steam le habías cambiado el nombre, no se puede saber que es el mismo: el
  acceso directo viejo sale aparte (**NO INSTALADO** o **SOLO EN STEAM**) y el juego, como uno
  sin añadir.
- **Steam tiene que cerrarse** para modificar `shortcuts.vdf`; si no, lo sobrescribe al salir.
  La aplicación lo cierra sola y espera hasta 40 segundos. Si no se cierra, cancela la operación
  sin tocar nada.
- **Al cerrarse, Steam cierra también los juegos abiertos desde él.** Si hay alguno, la aplicación
  lo dice y pregunta antes de seguir, para que no pierdas la partida. Los de Xbox / Game Pass no
  salen en ese aviso porque Steam no los cierra: siguen abiertos.
- **El mando tiene que ser XInput** (de Xbox o compatible). Los de PlayStation o Switch
  funcionan a través de Steam Input o de programas como DS4Windows.

## Privacidad y conexiones

Vaporera Arcade no tiene servidor propio, no registra ningún uso y no envía nada a su autor.
Todo lo que hace se queda en tu equipo, salvo las consultas necesarias para conseguir las
carátulas.

**A qué se conecta:**

| Servicio | Cuándo | Qué se envía |
|---|---|---|
| `displaycatalog.mp.microsoft.com` | Al preparar carátulas de un juego con identificador de la Store, y al abrir la galería para elegir otra imagen | El identificador del producto, y el país y el idioma de Windows |
| `storeedgefd.dsx.mp.microsoft.com` | Al buscar en el catálogo de la Store por nombre | El nombre del juego (o lo que escribas en *Elegir otro juego…*), y el país y el idioma de Windows |
| `www.steamgriddb.com` | Solo si has configurado una clave de API | El nombre del juego (o lo que escribas en *Elegir otro juego…*) y tu clave |

Después se descargan las imágenes desde las direcciones que devuelvan esos servicios, que
apuntan a sus propias redes de distribución. Ninguna petición lleva tu nombre de usuario, el
del equipo ni ningún identificador que apunte a ti: el único dato fijo que se manda es la
cabecera `MS-CV: VaporeraArcade.1`, un valor de trazas que es igual para todo el mundo. Con
el origen de las carátulas en **Solo imágenes del propio juego** no se conecta a nada, salvo
que después pulses una imagen de la vista previa para elegir otra.

**Qué se guarda en tu equipo:**

- `%LOCALAPPDATA%\VaporeraArcade\config.json`: tu clave de SteamGridDB, **en texto plano**.
  No está cifrada ni ofuscada. Si compartes ese fichero, compartes la clave. Y, por cada juego
  al que le hayas elegido a mano de qué juego son las carátulas, la **ruta de su ejecutable**
  (que puede incluir tu nombre de usuario de Windows), sus opciones de lanzamiento y el juego
  elegido: si es de la Store o de SteamGridDB, su identificador y su título. Cada uno se borra
  con el botón **Olvidar**. Además, si la usaste por última vez en el modo sencillo, cómo
  dejaste las casillas y el origen de las carátulas, y una huella de cada juego de las tiendas
  que ha visto (16 caracteres sacados de su ejecutable, sin la ruta), para marcar los nuevos.
  Si el fichero se daña, al abrir la aplicación se aparta como `config.json.roto-<fecha>` en la
  misma carpeta (con lo que tuviera, también la clave) y se empieza uno nuevo.
- `%LOCALAPPDATA%\VaporeraArcade\vaporera-arcade.log`: el registro de actividad. Contiene
  **rutas completas** (que incluyen tu nombre de usuario de Windows), los nombres de los juegos
  que tienes instalados y el **identificador de tu perfil de Steam**. Míralo antes de pegarlo
  en una incidencia de GitHub o de enviárselo a nadie. Cuando pasa de 1 MB, al abrir la
  aplicación se renombra a `vaporera-arcade.log.1` (sustituyendo al anterior) y se empieza uno
  nuevo. Puedes borrar los dos cuando quieras.
- `%TEMP%\VaporeraArcade\<appid>-<hora>\`: las imágenes a medio preparar de cada juego
  (~1,6 MB por juego) y, si has abierto la galería, sus miniaturas (hasta unos 4 MB por cada
  imagen que hayas querido cambiar). Al abrir la aplicación se borran las que tengan más de un día.
- En la carpeta de Steam: el acceso directo en `shortcuts.vdf`, sus copias de seguridad
  `shortcuts.vdf.bak-<fecha>` y las imágenes de `userdata\<usuario>\config\grid\`.

**Desinstalar del todo:**

1. Borra la carpeta de la aplicación. Si creaste accesos directos en el Escritorio o en el
   menú Inicio, quítalos antes con `CrearAccesoDirecto.cmd -Quitar`.
2. Borra `%LOCALAPPDATA%\VaporeraArcade` (ajustes, clave y registro).
3. Borra `%TEMP%\VaporeraArcade` (imágenes temporales).
4. Si además quieres deshacer lo hecho en Steam, quita los juegos añadidos antes de borrar la
   aplicación (ver *Quitar un juego*) y borra los `shortcuts.vdf.bak-*` de la carpeta `config`
   de tu perfil de Steam.

## Quitar un juego

Elige en la lista un juego marcado como **YA EN STEAM** y pulsa **Quitar de Steam**. Tras
confirmar, la aplicación cierra Steam, hace una copia de seguridad de `shortcuts.vdf`, quita el
acceso directo y borra sus carátulas de `config\grid\`. El juego no se desinstala. Steam se
vuelve a abrir solo si estaba abierto.

Lo mismo vale para lo que sale como **NO INSTALADO** o **SOLO EN STEAM**: así se limpian los
accesos directos de juegos que ya has desinstalado, aunque no los añadiera esta aplicación.

También puedes quitarlo desde Steam (clic derecho sobre el juego → *Administrar* y la opción
para quitarlo de la biblioteca), pero entonces sus carátulas se quedan en `config\grid\`. O,
con Steam cerrado, desde PowerShell en la carpeta de la aplicación:

```powershell
. .\lib\Vdf.ps1
. .\lib\SteamCtl.ps1
$s = Get-SteamInfo
Backup-Shortcuts -Ruta $s.Shortcuts
foreach ($id in Remove-SteamShortcut -RutaVdf $s.Shortcuts -Nombre 'Nombre exacto del juego') {
    Remove-CaratulasHuerfanas -RutaVdf $s.Shortcuts -GridDir $s.GridDir -AppId $id
}
```

Al reemplazar un acceso directo con otro nombre o ejecutable, las carátulas del anterior
también se borran.

## Cómo funciona por dentro

```
Vaporera Arcade
├── VaporeraArcade.ps1           aplicación: ventana WPF
├── CrearAccesoDirecto.cmd       lanzador del script de al lado (doble clic)
├── CrearAccesoDirecto.ps1       desbloquea los ficheros y crea el acceso directo
├── docs
│   ├── VaporeraArcade.ico       icono del acceso directo y de la ventana
│   ├── steam\*.png              las carátulas de la propia aplicación en Steam
│   └── captura*.png             las capturas de este README
└── lib
    ├── Config.ps1               ajustes del usuario (config.json en %LOCALAPPDATA%)
    ├── Vdf.ps1                  lectura y escritura del formato VDF binario y cálculo del appid
    ├── Fuentes.ps1              detección de juegos según su origen
    ├── Caratulas.ps1            descarga y composición de carátulas
    ├── SteamCtl.ps1             localizar, cerrar y abrir Steam, y editar shortcuts.vdf
    ├── Tareas.ps1               trabajo en segundo plano, para que la ventana no se congele
    └── Mando.ps1                lectura del mando (XInput)
```

Los ajustes y el registro de actividad se guardan fuera de la carpeta de la aplicación, en
`%LOCALAPPDATA%\VaporeraArcade\`: `config.json` (la clave de SteamGridDB, los juegos elegidos
a mano para las carátulas y el modo en el que se abre) y
`vaporera-arcade.log`. Así funciona también instalada en una carpeta sin permiso de escritura,
como `Archivos de programa`. Si algo falla, el detalle del error está en ese `.log`. La primera
línea de cada arranque lleva la versión de la aplicación, la de PowerShell y la de Windows: es lo que conviene adjuntar al informar de un fallo. La versión también aparece
junto al nombre en la cabecera de la ventana.

- **`shortcuts.vdf` se lee entero y se vuelve a escribir** a partir de su estructura, no
  insertando bytes sueltos. Leer el fichero y guardarlo sin cambios produce un fichero idéntico
  byte a byte.
- **El appid** de un acceso directo es `CRC32(exe_entre_comillas + nombre) | 0x80000000`, el
  mismo cálculo que hace Steam. Por eso las carátulas se asocian al juego correcto.
- Las entradas nuevas tienen la misma estructura que las que crea Steam.

### Tests

El repositorio tiene una carpeta `tests\` (no va en el ZIP de las releases) con tests de
[Pester 5](https://pester.dev) para lo delicado: la lectura y escritura de `shortcuts.vdf`
byte a byte, el cálculo del appid, los duplicados, el estado de cada juego frente a lo que hay
en Steam, añadir y quitar accesos directos, la
limpieza de carátulas, la comparación de títulos, los ajustes de `config.json`, el trabajo en
segundo plano y cuándo cuenta una pulsación del mando. No tocan Steam ni tus ajustes: trabajan sobre ficheros temporales. Se lanzan
desde Windows PowerShell 5.1, en la carpeta del repositorio:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\tests\Invoke-Tests.ps1 -Detalle
```

Windows solo trae Pester 3.4, que no sirve: la cabecera de `Invoke-Tests.ps1` explica cómo
instalar la versión 5.

## Historial de versiones

- **1.3** (30-12-2026): el mismo juego en dos tiendas ya no se confunde con uno que ha cambiado
  de sitio (marca nueva: EN STEAM DESDE OTRA TIENDA). Avisa antes de cerrar Steam si hay un
  juego abierto desde él, y antes de sustituir un acceso directo que aún puede arrancar. Al
  actualizar un juego se conserva lo que le hubieras puesto en Steam. Las carátulas aciertan
  más, y si falla la conexión lo dice. Unos ajustes dañados se apartan en vez de perderse.
- **1.2** (08-10-2026): la lista marca los juegos nuevos desde la última vez, los que han
  cambiado de ruta y ya no arrancan desde Steam (se arreglan añadiéndolos otra vez, con sus
  carátulas) y los accesos directos de juegos que ya no están instalados, para quitarlos. Se
  recuerdan las casillas y el origen de las carátulas.
- **1.1** (04-10-2026): se maneja con el teclado o con un mando de Xbox (o compatible), y
  tiene un modo sencillo con solo los juegos para usarla desde Big Picture. Se puede añadir a
  sí misma a Steam, y el botón «Big Picture» vuelve a Steam y la cierra. Cuando Steam se
  reabre en Big Picture, también se cierra sola. El juego elegido a mano en la galería se
  recuerda para las próximas veces.
- **1.0** (28-09-2026): añadir o quitar varios juegos a la vez cerrando Steam una sola vez.
  En la vista previa, cargar una imagen propia o elegir el juego correcto cuando la búsqueda
  acierta con otro. La Store se consulta con el país y el idioma de Windows, los DLC de Xbox
  ya no salen como juegos, la ventana es más grande y hay un README en inglés.
- **0.9** (26-09-2026): galería en la vista previa para cambiar la portada, la cápsula, el
  hero o el logo por otro de la Store o de SteamGridDB. La ventana ya no se congela al
  preparar las carátulas y se puede cancelar. GOG probado con juegos reales, incluidos los
  clásicos de DOSBox y ScummVM, que ahora llevan su propio icono. Icono de los juegos de
  Ubisoft, icono y nombre en las carátulas de las apps de la Store, y el registro ya no crece
  sin límite. Se quita el modo texto (`-Consola` y `-Juego`).
- **0.8** (24-09-2026): icono propio en el acceso directo, la ventana y la barra de tareas.
  Los juegos de Ubisoft toman su nombre del registro de Windows en lugar del nombre de la
  carpeta, y las apps de la Store usan su propio icono en las carátulas cuando el catálogo no
  las encuentra. Además, pruebas automáticas (Pester) de las partes más delicadas.
- **0.7** (23-09-2026): botón «Quitar de Steam», que borra el acceso directo y sus
  carátulas; las carátulas ya no se quedan huérfanas al reemplazar un juego ni cuando el
  acceso directo no llega a escribirse. `Instalar.cmd` pasa a llamarse
  `CrearAccesoDirecto.cmd`, porque la aplicación es portable y no se instala nada.
  Además, la carpeta temporal se limpia sola, se corrigen pequeñas fugas de recursos
  gráficos y el ZIP ya no incluye ficheros de git.
- **0.6** (22-09-2026): detección más robusta en equipos distintos al de desarrollo. Los
  juegos de Xbox se buscan en la carpeta real (`.GamingRoot`) y solo en unidades fijas; Epic
  se lanza por la URI del lanzador; GOG respeta los argumentos y la carpeta de inicio del
  registro; el perfil de Steam se elige por la sesión activa y se avisa cuando falta Steam o
  no hay ningún perfil. Además, un origen que falle ya no deja la lista vacía, `shortcuts.vdf`
  se escribe de forma atómica y la ventana no acepta acciones a medio escribir.
- **0.5** (18-09-2026): primera versión numerada. Detección de Xbox Game Pass, Epic Games, GOG,
  Ubisoft Connect, apps de la Microsoft Store y programas recientes; carátulas desde el catálogo
  de la Store, SteamGridDB o las imágenes del propio juego, con vista previa antes de tocar
  Steam; copia de seguridad de `shortcuts.vdf` en cada escritura y modo consola.

## Aviso

Vaporera Arcade es un proyecto personal y no tiene relación con Valve, Microsoft, Epic Games,
GOG ni Ubisoft. Usa servicios no documentados del catálogo de la Microsoft Store, que podrían
cambiar o dejar de funcionar en cualquier momento.

La aplicación modifica `shortcuts.vdf` de Steam. Siempre hace una copia de seguridad antes
(`shortcuts.vdf.bak-<fecha>`, en la misma carpeta; se conservan las 10 últimas), pero úsala
bajo tu responsabilidad.

## Licencia

Distribuido bajo la licencia [MIT](LICENSE). Puedes usarlo, modificarlo y compartirlo
libremente, siempre que mantengas el aviso de copyright.
