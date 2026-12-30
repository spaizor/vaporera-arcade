# =====================================================================
#  Tests de lib/Caratulas.ps1: comparacion de titulos y deteccion de logos. Nada de red.
#  Se lanzan con tests\Invoke-Tests.ps1 (Pester 5, Windows PowerShell 5.1)
# =====================================================================

BeforeAll {
    . (Join-Path $PSScriptRoot '..\lib\Caratulas.ps1')

    # Bitmap de prueba: opaco, o con las cuatro esquinas transparentes
    function New-BitmapPrueba([int]$ancho, [int]$alto, [switch]$EsquinasTransparentes) {
        $bm = New-Object System.Drawing.Bitmap -ArgumentList $ancho, $alto, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
        $g = [System.Drawing.Graphics]::FromImage($bm)
        if ($EsquinasTransparentes) {
            $g.Clear([System.Drawing.Color]::Transparent)
            $pincel = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::Red)
            $g.FillEllipse($pincel, 0, 0, $ancho, $alto)
            $pincel.Dispose()
        } else {
            $g.Clear([System.Drawing.Color]::Navy)
        }
        $g.Dispose()
        return $bm
    }
}

Describe 'Get-ParecidoTitulo' {
    # Los casos que motivaron la comparacion: buscar por nombre devolvia otro juego
    It '"<Buscado>" y "<Candidato>" son distintos (0): el número de la saga manda' -ForEach @(
        @{ Buscado = 'Forza Horizon 5'; Candidato = 'Forza Horizon 6' }
        @{ Buscado = 'Forza Horizon 5'; Candidato = 'Forza Horizon 4: Standard Edition' }
        @{ Buscado = 'Final Fantasy VII'; Candidato = 'Final Fantasy VIII' }
        @{ Buscado = 'Dark Souls II'; Candidato = 'Dark Souls III' }
        @{ Buscado = 'Civilization V'; Candidato = 'Civilization VI' }
        @{ Buscado = 'Dark Souls II'; Candidato = 'Dark Souls 3' }
    ) {
        Get-ParecidoTitulo $Buscado $Candidato | Should -Be 0
    }

    It '"<Buscado>" y "<Candidato>" son el mismo juego (1)' -ForEach @(
        @{ Buscado = 'Forza Horizon 5'; Candidato = 'Forza Horizon 5 Deluxe Edition' }
        @{ Buscado = 'Forza Horizon 5'; Candidato = 'Forza Horizon 5: Standard Edition' }
        @{ Buscado = 'Forza Horizon 5'; Candidato = 'Forza Horizon 5 Edición Premium' }
        @{ Buscado = 'Sea of Thieves'; Candidato = 'Sea of Thieves Deluxe Edition' }
        @{ Buscado = 'Pokémon'; Candidato = 'pokemon' }
        @{ Buscado = 'Rainbow Six® Siege'; Candidato = 'Rainbow Six Siege' }
        @{ Buscado = 'Tom & Jerry'; Candidato = 'Tom and Jerry: Game of the Year Edition' }
    ) {
        Get-ParecidoTitulo $Buscado $Candidato | Should -Be 1
    }

    It '"<Buscado>" y "<Candidato>" son el mismo, en romanos o en cifras, pero no el título exacto' -ForEach @(
        @{ Buscado = 'Final Fantasy VII'; Candidato = 'Final Fantasy 7' }
        @{ Buscado = 'Halo 3'; Candidato = 'Halo III' }
        @{ Buscado = 'Wolfenstein 2: The New Colossus'; Candidato = 'Wolfenstein II: The New Colossus' }
    ) {
        $p = Get-ParecidoTitulo $Buscado $Candidato
        $p | Should -BeGreaterOrEqual $MinParecidoTitulo
        $p | Should -BeLessThan 1
    }

    # la X es ambigua: el exacto tiene que ganar siempre
    It '"Mega Man X" se parece más a sí mismo que a "Mega Man 10"' {
        Get-ParecidoTitulo 'Mega Man X' 'Mega Man X' | Should -Be 1
        Get-ParecidoTitulo 'Mega Man X' 'Mega Man 10' | Should -BeLessThan 1
    }

    It 'la primera palabra no es un número romano: "X-COM" y "XCOM"' {
        Get-ParecidoTitulo 'X-COM' 'XCOM' | Should -BeGreaterOrEqual $MinParecidoTitulo
    }

    # Por debajo del corte pero no a 0: en "Elegir el juego" tiene que seguir saliendo arriba
    It '"<Buscado>" no da por buena otra entrega, "<Candidato>", y la deja cerca' -ForEach @(
        @{ Buscado = 'The Witcher'; Candidato = 'The Witcher 3' }
        @{ Buscado = 'Portal'; Candidato = 'Portal 2' }
        @{ Buscado = 'Portal 2'; Candidato = 'Portal' }
        @{ Buscado = 'Dark Souls'; Candidato = 'Dark Souls II' }
    ) {
        $p = Get-ParecidoTitulo $Buscado $Candidato
        $p | Should -BeLessThan $MinParecidoTitulo
        $p | Should -BeGreaterThan 0.5
    }

    # Un anio solo en uno de los dos suele ser la edicion: decide la distancia y tiene que
    # pasar el corte
    It '"Sea of Thieves" da por bueno "Sea of Thieves: 2026 Edition"' {
        Get-ParecidoTitulo 'Sea of Thieves' 'Sea of Thieves: 2026 Edition' | Should -BeGreaterOrEqual $MinParecidoTitulo
    }

    It '"<Buscado>" y "<Candidato>" no pasan el corte' -ForEach @(
        @{ Buscado = 'obs64'; Candidato = 'OBS Studio' }
        @{ Buscado = 'obs64'; Candidato = 'Obsidian' }
        @{ Buscado = 'Halo'; Candidato = 'Halo Infinite' }
        # el nombre de carpeta de Ubisoft que motivo leerlo del registro
        @{ Buscado = 'ACValhalla'; Candidato = "Assassin's Creed Valhalla" }
    ) {
        Get-ParecidoTitulo $Buscado $Candidato | Should -BeLessThan $MinParecidoTitulo
    }

    It 'un título vacío no se parece a nada' {
        Get-ParecidoTitulo '' 'Algo' | Should -Be 0
        Get-ParecidoTitulo 'Algo' '' | Should -Be 0
    }

    # Sin letras latinas, la normalizacion lo dejaria vacio y dos vacios se parecerian:
    # cualquier resultado valdria
    It 'los títulos sin letras latinas se comparan por el original' {
        Get-ParecidoTitulo 'ドラゴンクエスト' 'ドラゴンクエスト' | Should -Be 1
        Get-ParecidoTitulo 'ドラゴンクエスト' 'ファイナルファンタジー' | Should -Be 0
    }
}

Describe 'Get-TituloNormalizado' {
    It '"<Texto>" queda como "<Esperado>"' -ForEach @(
        @{ Texto = 'Forza Horizon 5 Edición Premium'; Esperado = 'forza horizon 5' }
        @{ Texto = 'Tom & Jerry: Game of the Year Edition'; Esperado = 'tom and jerry' }
        @{ Texto = 'Wolfenstein II: The New Colossus'; Esperado = 'wolfenstein ii the new colossus' }
        @{ Texto = '  Pokémon™  '; Esperado = 'pokemon' }
        @{ Texto = ''; Esperado = '' }
        # como los devuelve la Store en otros mercados (Forza Horizon 5, visto en FR y MX)
        @{ Texto = 'Forza Horizon 5 Édition standard'; Esperado = 'forza horizon 5' }
        @{ Texto = 'Forza Horizon 5: Edición Estándar'; Esperado = 'forza horizon 5' }
        @{ Texto = 'Forza Horizon 5 Standard Edition'; Esperado = 'forza horizon 5' }
        @{ Texto = "Assassin's Creed Valhalla Edizione Deluxe"; Esperado = 'assassin s creed valhalla' }
        @{ Texto = 'Red Dead Redemption 2: Edição Definitiva'; Esperado = 'red dead redemption 2' }
        @{ Texto = "Fallout 4 Édition Jeu de l'année"; Esperado = 'fallout 4' }
        @{ Texto = 'The Witcher 3: Wild Hunt – Spiel des Jahres Edition'; Esperado = 'the witcher 3 wild hunt' }
        @{ Texto = 'Age of Empires Windows Edition'; Esperado = 'age of empires' }
    ) {
        Get-TituloNormalizado $Texto | Should -BeExactly $Esperado
    }
}

Describe 'Get-MercadoStore' {
    It '<Cultura> da el mercado <Mercado> y los idiomas <Idiomas>' -ForEach @(
        @{ Cultura = 'es-ES';      Mercado = 'ES'; Idioma = 'es-ES';      Idiomas = 'es-ES,en-US' }
        @{ Cultura = 'fr-FR';      Mercado = 'FR'; Idioma = 'fr-FR';      Idiomas = 'fr-FR,en-US' }
        @{ Cultura = 'en-US';      Mercado = 'US'; Idioma = 'en-US';      Idiomas = 'en-US' }
        @{ Cultura = 'zh-Hans-CN'; Mercado = 'CN'; Idioma = 'zh-Hans-CN'; Idiomas = 'zh-Hans-CN,en-US' }
        # sin pais: Espana, como hasta la 0.9
        @{ Cultura = 'es';         Mercado = 'ES'; Idioma = 'es-ES';      Idiomas = 'es-ES,en-US' }
        @{ Cultura = 'es-419';     Mercado = 'ES'; Idioma = 'es-ES';      Idiomas = 'es-ES,en-US' }
    ) {
        $m = Get-MercadoStore -Cultura $Cultura
        $m.Mercado | Should -BeExactly $Mercado
        $m.Idioma | Should -BeExactly $Idioma
        $m.Idiomas | Should -BeExactly $Idiomas
    }
    It 'sin cultura, la de Windows' {
        Mock Get-Culture { [pscustomobject]@{ Name = 'it-IT' } }
        (Get-MercadoStore).Mercado | Should -Be 'IT'
    }
}

Describe 'Invoke-StoreConMercado' {
    BeforeAll {
        Mock Get-Culture { [pscustomobject]@{ Name = 'fr-FR' } }
        $plantilla = 'https://store/x?market={0}&locale={1}&languages={2}'
    }
    It 'pide con el mercado de Windows' {
        Mock Invoke-RestMethod { 'ok' }
        Invoke-StoreConMercado -Plantilla $plantilla | Should -Be 'ok'
        Should -Invoke Invoke-RestMethod -Times 1 -Exactly -ParameterFilter { $Uri -eq 'https://store/x?market=FR&locale=fr-FR&languages=fr-FR,en-US' }
    }
    It 'si la Store no conoce el mercado (400), vuelve a probar con España' {
        Mock Invoke-RestMethod { if ($Uri -match 'market=FR') { throw 'mercado desconocido' } else { 'es' } }
        Mock Get-CodigoHttp { 400 }
        Invoke-StoreConMercado -Plantilla $plantilla | Should -Be 'es'
        Should -Invoke Invoke-RestMethod -Times 1 -Exactly -ParameterFilter { $Uri -eq 'https://store/x?market=ES&locale=es-ES&languages=es-ES,en-US' }
    }
    It 'sin red (sin código HTTP) no reintenta: lanza' {
        Mock Invoke-RestMethod { throw 'sin red' }
        Mock Get-CodigoHttp { 0 }
        { Invoke-StoreConMercado -Plantilla $plantilla } | Should -Throw '*sin red*'
        Should -Invoke Invoke-RestMethod -Times 1 -Exactly
    }
    It 'si falla también con España, lanza' {
        Mock Invoke-RestMethod { throw 'no esta' }
        Mock Get-CodigoHttp { 404 }
        { Invoke-StoreConMercado -Plantilla $plantilla } | Should -Throw '*no esta*'
        Should -Invoke Invoke-RestMethod -Times 2 -Exactly
    }
}

Describe 'Get-DistanciaEdicion' {
    It 'la de "<A>" a "<B>" es <Esperada>' -ForEach @(
        @{ A = 'kitten'; B = 'sitting'; Esperada = 3 }
        @{ A = ''; B = 'abc'; Esperada = 3 }
        @{ A = 'abc'; B = 'abc'; Esperada = 0 }
        @{ A = 'Abc'; B = 'abc'; Esperada = 1 }
    ) {
        Get-DistanciaEdicion -A $A -B $B | Should -Be $Esperada
    }
}

Describe 'Test-EsLogo' {
    # Un logo va suelto encima del hero: tiene que ser apaisado o con el fondo transparente.
    # La baldosa cuadrada y opaca de la Store encima del hero queda fatal.
    It 'acepta una imagen apaisada aunque sea opaca' {
        $bm = New-BitmapPrueba 400 200
        try { Test-EsLogo -Bitmap $bm | Should -BeTrue } finally { $bm.Dispose() }
    }
    It 'rechaza una baldosa cuadrada y opaca' {
        $bm = New-BitmapPrueba 256 256
        try { Test-EsLogo -Bitmap $bm | Should -BeFalse } finally { $bm.Dispose() }
    }
    It 'acepta una cuadrada con las esquinas transparentes' {
        $bm = New-BitmapPrueba 256 256 -EsquinasTransparentes
        try { Test-EsLogo -Bitmap $bm | Should -BeTrue } finally { $bm.Dispose() }
    }
    It 'rechaza $null sin lanzar' {
        Test-EsLogo -Bitmap $null | Should -BeFalse
    }
}

Describe 'New-IconoCuadrado' {
    It 'encaja una imagen apaisada en 256x256 sin deformarla' {
        $bm = New-BitmapPrueba 400 200
        $ic = New-IconoCuadrado -Origen $bm -Lado 256
        try {
            $ic.Width | Should -Be 256
            $ic.Height | Should -Be 256
            # 400x200 escalado a 256 de ancho da 128 de alto, centrado: arriba queda hueco
            $ic.GetPixel(128, 10).A | Should -Be 0
            $ic.GetPixel(128, 128).A | Should -Be 255
        } finally { $bm.Dispose(); $ic.Dispose() }
    }
}

Describe 'New-CaratulaCompuesta' {
    BeforeAll {
        # Cuenta los pixeles que cumplen la condicion en una franja de filas, saltando de 8 en 8
        # (GetPixel es lento). Sin fondo, la caratula es gris oscuro (22,24,28).
        function Get-Pixeles([System.Drawing.Bitmap]$bm, [int]$desde, [int]$hasta, [scriptblock]$cumple) {
            $n = 0
            for ($y = $desde; $y -lt $hasta; $y += 8) {
                for ($x = 0; $x -lt $bm.Width; $x += 8) { if (& $cumple $bm.GetPixel($x, $y)) { $n++ } }
            }
            return $n
        }
        $script:Blanco = { param($c) $c.R -gt 200 -and $c.G -gt 200 -and $c.B -gt 200 }
        $script:Rojo   = { param($c) $c.R -gt 200 -and $c.G -lt 60 -and $c.B -lt 60 }
    }

    It 'con -LogoYNombre la portada lleva el icono arriba y el nombre debajo' {
        $logo = New-BitmapPrueba 256 256 -EsquinasTransparentes
        $p = New-CaratulaCompuesta -Logo $logo -Ancho 600 -Alto 900 -Texto 'Nombre de prueba' -LogoYNombre
        try {
            Get-Pixeles $p 0 450 $script:Rojo | Should -BeGreaterThan 0
            Get-Pixeles $p 450 900 $script:Rojo | Should -Be 0
            Get-Pixeles $p 486 810 $script:Blanco | Should -BeGreaterThan 0
        } finally { $logo.Dispose(); $p.Dispose() }
    }
    It 'sin -LogoYNombre pinta solo el logo, centrado' {
        $logo = New-BitmapPrueba 256 256 -EsquinasTransparentes
        $p = New-CaratulaCompuesta -Logo $logo -Ancho 600 -Alto 900 -Texto 'Nombre de prueba'
        try {
            Get-Pixeles $p 0 900 $script:Blanco | Should -Be 0
            Get-Pixeles $p 640 900 $script:Rojo | Should -Be 0
        } finally { $logo.Dispose(); $p.Dispose() }
    }
    It 'con -LogoYNombre la cápsula lleva el icono a la izquierda y el nombre a la derecha' {
        $logo = New-BitmapPrueba 256 256 -EsquinasTransparentes
        $c = New-CaratulaCompuesta -Logo $logo -Ancho 460 -Alto 215 -Texto 'Nombre de prueba' -LogoYNombre
        try {
            $izq = $c.Clone((New-Object System.Drawing.Rectangle(0, 0, 160, 215)), $c.PixelFormat)
            $der = $c.Clone((New-Object System.Drawing.Rectangle(170, 0, 290, 215)), $c.PixelFormat)
            Get-Pixeles $izq 0 215 $script:Rojo | Should -BeGreaterThan 0
            Get-Pixeles $der 0 215 $script:Rojo | Should -Be 0
            Get-Pixeles $der 0 215 $script:Blanco | Should -BeGreaterThan 0
        } finally { $logo.Dispose(); $c.Dispose(); $izq.Dispose(); $der.Dispose() }
    }
    It 'un nombre larguísimo sin logo no se sale por abajo' {
        $texto = (1..12 | ForEach-Object { 'Palabra' }) -join ' '
        $p = New-CaratulaCompuesta -Ancho 600 -Alto 900 -Texto $texto
        try {
            Get-Pixeles $p 0 900 $script:Blanco | Should -BeGreaterThan 0
            Get-Pixeles $p 0 8 $script:Blanco | Should -Be 0
            Get-Pixeles $p 892 900 $script:Blanco | Should -Be 0
        } finally { $p.Dispose() }
    }
}

Describe 'Get-BitmapDesdeIco' {
    BeforeAll {
        # .ico con varios fotogramas PNG en el orden que se pida: cabecera, una entrada de 16
        # bytes por imagen (0 de lado = 256) y detras los PNG seguidos
        function New-IcoVarios([string]$ruta, [int[]]$lados) {
            $pngs = @(foreach ($lado in $lados) {
                $bm = New-BitmapPrueba $lado $lado -EsquinasTransparentes
                $ms = New-Object System.IO.MemoryStream
                try { $bm.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png) } finally { $bm.Dispose() }
                ,$ms.ToArray()
            })
            $bytes = New-Object System.Collections.Generic.List[byte]
            $bytes.AddRange([byte[]](0, 0, 1, 0)); $bytes.AddRange([BitConverter]::GetBytes([uint16]$lados.Count))
            $pos = 6 + 16 * $lados.Count
            for ($i = 0; $i -lt $lados.Count; $i++) {
                $l = [byte]($lados[$i] % 256)
                $bytes.AddRange([byte[]]($l, $l, 0, 0, 1, 0, 32, 0))
                $bytes.AddRange([BitConverter]::GetBytes([uint32]$pngs[$i].Length))
                $bytes.AddRange([BitConverter]::GetBytes([uint32]$pos))
                $pos += $pngs[$i].Length
            }
            foreach ($p in $pngs) { $bytes.AddRange([byte[]]$p) }
            [IO.File]::WriteAllBytes($ruta, $bytes.ToArray())
        }
    }

    It 'se queda con el fotograma más grande aunque no sea el primero (<Lados>)' -ForEach @(
        @{ Lados = @(16, 256, 32) }
        @{ Lados = @(256, 48, 32, 16) }     # el orden de los de GOG
        @{ Lados = @(16, 32, 48) }
    ) {
        $ico = Join-Path $TestDrive 'varios.ico'
        New-IcoVarios $ico $Lados
        $bm = Get-BitmapDesdeArchivo -Ruta $ico
        try { $bm.Width | Should -Be ($Lados | Measure-Object -Maximum).Maximum }
        finally { if ($bm) { $bm.Dispose() } }
    }

    It 'lee un fotograma BMP (el que escribe Icon.Save)' {
        $bm = New-BitmapPrueba 48 48
        $hicon = $bm.GetHicon()
        $icono = [System.Drawing.Icon]::FromHandle($hicon)
        $ms = New-Object System.IO.MemoryStream
        $icono.Save($ms)
        $icono.Dispose(); $bm.Dispose()
        $bytes = $ms.ToArray()
        $bytes[$bytes[18] + 256 * $bytes[19]] | Should -Not -Be 0x89     # de verdad no es PNG
        $r = Get-BitmapDesdeIco -Bytes $bytes
        try { $r.Width | Should -Be 48 } finally { if ($r) { $r.Dispose() } }
    }

    It 'devuelve $null con lo que no es un .ico, o con el índice roto' {
        Get-BitmapDesdeIco -Bytes ([byte[]](1..40)) | Should -BeNullOrEmpty
        # dice que la imagen esta mas alla del final del fichero
        $roto = [byte[]](0, 0, 1, 0, 1, 0, 32, 32, 0, 0, 1, 0, 32, 0, 100, 0, 0, 0, 22, 0, 0, 0) + [byte[]](1..10)
        Get-BitmapDesdeIco -Bytes $roto | Should -BeNullOrEmpty
    }
}

Describe 'Get-AssetsLocales con un .ico' {
    BeforeAll {
        # Un .ico de una sola imagen en PNG, montado a mano: cabecera (6 bytes), una entrada
        # del directorio (16) y el PNG detras. En la entrada, 0 de ancho/alto significa 256.
        function New-IcoPrueba([string]$ruta, [int]$lado) {
            $bm = New-BitmapPrueba $lado $lado -EsquinasTransparentes
            $ms = New-Object System.IO.MemoryStream
            try { $bm.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png) } finally { $bm.Dispose() }
            $png = $ms.ToArray()
            $l = [byte]($lado % 256)
            $cab = [byte[]](0, 0, 1, 0, 1, 0, $l, $l, 0, 0, 1, 0, 32, 0) +
                   [BitConverter]::GetBytes([uint32]$png.Length) + [BitConverter]::GetBytes([uint32]22)
            [IO.File]::WriteAllBytes($ruta, [byte[]]($cab + $png))
        }
    }

    It 'un .ico de 256 vale de logo y de icono' {
        $ico = Join-Path $TestDrive 'grande.ico'
        New-IcoPrueba $ico 256
        $r = Get-AssetsLocales -Carpeta '' -Icono $ico
        try {
            $r.Logo.Width | Should -Be 256
            $r.LogoDelExe | Should -BeFalse
        } finally { if ($r.Logo) { $r.Logo.Dispose() } }
    }
    It 'un .ico de 32 se trata como el icono de un exe' {
        $ico = Join-Path $TestDrive 'pequeno.ico'
        New-IcoPrueba $ico 32
        $r = Get-AssetsLocales -Carpeta '' -Icono $ico
        try {
            $r.Logo.Width | Should -Be 32
            $r.LogoDelExe | Should -BeTrue
        } finally { if ($r.Logo) { $r.Logo.Dispose() } }
    }
}

Describe 'Get-SgdbAlternativas' {
    BeforeAll {
        Mock Invoke-RestMethod {
            [pscustomobject]@{ data = @(
                [pscustomobject]@{ url = 'https://cdn/a.png'; thumb = 'https://cdn/thumb/a.jpg'; width = 600; height = 900; author = [pscustomobject]@{ name = 'Jinx' } }
                [pscustomobject]@{ url = ''; thumb = 'https://cdn/thumb/x.jpg' }                  # sin imagen: fuera
                [pscustomobject]@{ url = 'https://cdn/b.png'; thumb = $null; width = 600; height = 900; author = $null }
            ) }
        }
    }

    It 'pide a <Ranura> lo que toca: <Esperada>' -ForEach @(
        @{ Ranura = 'p';    Esperada = 'grids/game/1915?dimensions=600x900&mimes=image/png,image/jpeg&types=static' }
        @{ Ranura = 'cap';  Esperada = 'grids/game/1915?dimensions=460x215,920x430&mimes=image/png,image/jpeg&types=static' }
        @{ Ranura = 'hero'; Esperada = 'heroes/game/1915?mimes=image/png,image/jpeg&types=static' }
        @{ Ranura = 'logo'; Esperada = 'logos/game/1915?mimes=image/png&types=static' }
    ) {
        [void](Get-SgdbAlternativas -Id '1915' -Ranura $Ranura -Cabeceras @{})
        Should -Invoke Invoke-RestMethod -Times 1 -Exactly -ParameterFilter { $Uri -eq "https://www.steamgriddb.com/api/v2/$Esperada" }
    }

    It 'devuelve las que tienen imagen, con su autor y su miniatura (o la imagen si no la hay)' {
        $r = @(Get-SgdbAlternativas -Id '1' -Ranura 'p' -Cabeceras @{})
        $r.Count | Should -Be 2
        $r[0].Origen | Should -Be 'SteamGridDB'
        $r[0].Detalle | Should -Be 'Jinx'
        $r[0].Miniatura | Should -Be 'https://cdn/thumb/a.jpg'
        $r[0].Ancho | Should -Be 600
        $r[1].Detalle | Should -Be ''
        $r[1].Miniatura | Should -Be 'https://cdn/b.png'
    }
}

Describe 'Get-StoreAlternativas' {
    BeforeAll {
        # dos idiomas con el mismo poster: tiene que salir una vez
        function New-Img($p, $u, $w, $h) { [pscustomobject]@{ ImagePurpose = $p; Uri = $u; Width = $w; Height = $h } }
        $producto = [pscustomobject]@{ LocalizedProperties = @(
            [pscustomobject]@{ Images = @(
                (New-Img 'BoxArt' '//img/box' 1080 1080)
                (New-Img 'Poster' '//img/poster' 720 1080)
                (New-Img 'SuperHeroArt' '//img/hero' 1920 1080)
                (New-Img 'Logo' '//img/logo' 300 300)
            ) }
            [pscustomobject]@{ Images = @( (New-Img 'Poster' '//img/poster' 720 1080) ) }
        ) }
    }

    It 'portada: primero el Poster y luego el BoxArt, sin repetir, con https y miniatura reducida' {
        $r = @(Get-StoreAlternativas -Ranura 'p' -Producto $producto)
        $r.Detalle | Should -Be @('Poster', 'BoxArt')
        $r[0].Url | Should -Be 'https://img/poster'
        $r[0].Miniatura | Should -Be 'https://img/poster?w=240'
        $r[0].Origen | Should -Be 'Microsoft Store'
    }
    It 'cabecera: el SuperHeroArt, con la miniatura más ancha' {
        $r = @(Get-StoreAlternativas -Ranura 'hero' -Producto $producto)
        $r.Detalle | Should -Be @('SuperHeroArt')
        $r[0].Miniatura | Should -Be 'https://img/hero?w=480'
    }
    It 'logo: nada (la baldosa de la Store no vale de logo)' {
        @(Get-StoreAlternativas -Ranura 'logo' -Producto $producto).Count | Should -Be 0
    }
    It 'sin StoreId ni ficha: nada, sin preguntar a la red' {
        Mock Invoke-RestMethod { throw 'no deberia llamarse' }
        @(Get-StoreAlternativas -Ranura 'p' -StoreId '').Count | Should -Be 0
    }
}

Describe 'Get-Alternativas' {
    BeforeAll {
        Mock Get-StoreAlternativas { @((New-Alternativa -Origen 'Microsoft Store' -Detalle 'Poster' -Url 'https://s/1')) }
        Mock Get-SgdbAlternativas { @((New-Alternativa -Origen 'SteamGridDB' -Url "https://g/$Id")) }
        Mock Find-SgdbId { '77' }
    }

    It 'primero la Store y luego SteamGridDB, y devuelve el id que ha encontrado' {
        Mock Get-SgdbClave { 'clave' }
        $r = Get-Alternativas -Ranura 'p' -Nombre 'Juego' -StoreId '9ABC'
        @($r.Lista).Origen | Should -Be @('Microsoft Store', 'SteamGridDB')
        $r.Lista[1].Url | Should -Be 'https://g/77'
        $r.SgdbId | Should -Be '77'
    }
    It 'con el id ya sabido no vuelve a buscar el juego' {
        Mock Get-SgdbClave { 'clave' }
        $r = Get-Alternativas -Ranura 'hero' -Nombre 'Juego' -SgdbId '5'
        Should -Invoke Find-SgdbId -Times 0 -Exactly
        $r.Lista[0].Url | Should -Be 'https://g/5'
    }
    It 'sin clave de SteamGridDB, solo la Store, y lo dice' {
        Mock Get-SgdbClave { $null }
        $lineas = New-Object System.Collections.ArrayList
        $r = Get-Alternativas -Ranura 'p' -Nombre 'Juego' -StoreId '9ABC' -Log { param($m) [void]$lineas.Add($m) }
        @($r.Lista).Count | Should -Be 1
        ($lineas -join ' ') | Should -Match 'sin clave'
    }
    It 'si SteamGridDB falla, se queda con lo de la Store y no lanza' {
        Mock Get-SgdbClave { 'clave' }
        Mock Get-SgdbAlternativas { throw 'sin red' }
        $r = Get-Alternativas -Ranura 'p' -Nombre 'Juego' -StoreId '9ABC'
        @($r.Lista).Origen | Should -Be @('Microsoft Store')
    }
}

Describe 'Set-CaratulaRanura' {
    BeforeAll {
        $grid = Join-Path $TestDrive 'grid'
        $null = New-Item -ItemType Directory -Path $grid -Force
        # imagen de origen apaisada, para ver que se recorta a la medida del hueco
        $origen = Join-Path $TestDrive 'origen.png'
        $bm = New-BitmapPrueba 1000 500
        $bm.Save($origen, [System.Drawing.Imaging.ImageFormat]::Png); $bm.Dispose()
        function Get-Medidas([string]$ruta) {
            $b = Get-BitmapDesdeArchivo -Ruta $ruta
            try { "$($b.Width)x$($b.Height)" } finally { $b.Dispose() }
        }
    }
    BeforeEach { Get-ChildItem -LiteralPath $grid | Remove-Item -Force }

    It '<Ranura>: <Fichero> a <Medidas>' -ForEach @(
        @{ Ranura = 'p';    Fichero = '42p.png';      Medidas = '600x900' }
        @{ Ranura = 'cap';  Fichero = '42.png';       Medidas = '460x215' }
        @{ Ranura = 'hero'; Fichero = '42_hero.png';  Medidas = '1920x620' }
        @{ Ranura = 'logo'; Fichero = '42_logo.png';  Medidas = '1000x500' }   # el logo, tal cual
    ) {
        $r = Set-CaratulaRanura -Ranura $Ranura -Origen $origen -GridDir $grid -AppId 42
        $r.Ruta | Should -Be (Join-Path $grid $Fichero)
        Get-Medidas $r.Ruta | Should -Be $Medidas
    }

    It 'con el icono de <IconoDe>, elegir <Ranura> rehace el icono: <Rehace>' -ForEach @(
        @{ IconoDe = '';     Ranura = 'cap';  Rehace = $true;  Queda = 'cap' }
        @{ IconoDe = '';     Ranura = 'hero'; Rehace = $false; Queda = '' }
        @{ IconoDe = 'cap';  Ranura = 'p';    Rehace = $true;  Queda = 'p' }
        @{ IconoDe = 'p';    Ranura = 'p';    Rehace = $true;  Queda = 'p' }
        @{ IconoDe = 'p';    Ranura = 'cap';  Rehace = $false; Queda = 'p' }
        @{ IconoDe = 'p';    Ranura = 'logo'; Rehace = $true;  Queda = 'logo' }
        @{ IconoDe = 'logo'; Ranura = 'p';    Rehace = $false; Queda = 'logo' }
    ) {
        $r = Set-CaratulaRanura -Ranura $Ranura -Origen $origen -GridDir $grid -AppId 42 -IconoDe $IconoDe
        $r.IconoDe | Should -Be $Queda
        $icono = Join-Path $grid '42_icon.png'
        if ($Rehace) {
            $r.Icono | Should -Be $icono
            Get-Medidas $icono | Should -Be '256x256'
        } else {
            $r.Icono | Should -Be ''
            Test-Path -LiteralPath $icono | Should -BeFalse
        }
    }

    It 'una URL que devuelve la imagen vacía (como la portada rota de SteamGridDB) lanza diciéndolo' {
        $vacio = Join-Path $TestDrive 'vacio.png'
        [IO.File]::WriteAllBytes($vacio, [byte[]]@())
        { Get-BytesDesdeUrl ([Uri]$vacio).AbsoluteUri } | Should -Throw '*vacía*'
        { Get-BytesDesdeUrl ([Uri](Join-Path $TestDrive 'no-existe.png')).AbsoluteUri } | Should -Throw '*No he podido descargar*'
        (Get-BytesDesdeUrl ([Uri]$origen).AbsoluteUri).Length | Should -Be (Get-Item -LiteralPath $origen).Length
    }

    It 'lanza si la imagen no se puede leer, sin dejar nada a medias' {
        $malo = Join-Path $TestDrive 'malo.png'
        [IO.File]::WriteAllBytes($malo, [byte[]](1, 2, 3))
        { Set-CaratulaRanura -Ranura 'p' -Origen $malo -GridDir $grid -AppId 42 } | Should -Throw '*El fichero no es una imagen*'
        @(Get-ChildItem -LiteralPath $grid).Count | Should -Be 0
    }

    It 'un logo propio con fondo se usa igual, pero avisa' {
        $cuadrada = Join-Path $TestDrive 'cuadrada.png'
        $bm = New-BitmapPrueba 300 300
        $bm.Save($cuadrada, [System.Drawing.Imaging.ImageFormat]::Png); $bm.Dispose()
        $lineas = New-Object System.Collections.ArrayList
        $r = Set-CaratulaRanura -Ranura 'logo' -Origen $cuadrada -GridDir $grid -AppId 42 -Log { param($m) [void]$lineas.Add($m) }
        Test-Path -LiteralPath $r.Ruta | Should -BeTrue
        ($lineas -join ' ') | Should -Match 'transparente'
    }
    It 'un logo apaisado no avisa' {
        $lineas = New-Object System.Collections.ArrayList
        [void](Set-CaratulaRanura -Ranura 'logo' -Origen $origen -GridDir $grid -AppId 42 -Log { param($m) [void]$lineas.Add($m) })
        ($lineas -join ' ') | Should -Not -Match 'transparente'
    }
}

Describe 'Get-StoreCandidatos' {
    BeforeAll {
        Mock Invoke-RestMethod {
            [pscustomobject]@{ Payload = [pscustomobject]@{ SearchResults = @(
                [pscustomobject]@{ ProductId = '9APP'; Title = 'Rayman Origins'; ProductFamilyName = 'Apps'; ReleaseDate = '2012-03-29T00:00:00Z'; PublisherName = 'Otro' }
                [pscustomobject]@{ ProductId = '9LEG'; Title = 'Rayman Legends'; ProductFamilyName = 'Games'; ReleaseDate = $null; PublisherName = $null }
                [pscustomobject]@{ ProductId = '9ORI'; Title = 'Rayman Origins'; ProductFamilyName = 'Games'; ReleaseDate = '2012-03-29T18:00:00Z'; PublisherName = 'Ubisoft' }
                [pscustomobject]@{ ProductId = $null; Title = 'Sin id' }
            ) } }
        }
    }
    It 'de más a menos parecido y, a igual parecido, antes el juego; con el editor' {
        $r = @(Get-StoreCandidatos -Nombre 'Rayman Origins')
        $r.Id | Should -Be @('9ORI', '9APP', '9LEG')
        $r[0].Editor | Should -Be 'Ubisoft'
        $r[0].EsJuego | Should -BeTrue
        $r[1].EsJuego | Should -BeFalse
        $r[2].Editor | Should -Be ''
    }
    It 'si la Store falla no lanza: lo dice y lo apunta' {
        Mock Invoke-RestMethod { throw 'sin red' }
        $lineas = New-Object System.Collections.ArrayList
        $f = @{}
        @(Get-StoreCandidatos -Nombre 'Rayman' -Fallos $f -Log { param($m) [void]$lineas.Add($m) }).Count | Should -Be 0
        ($lineas -join ' ') | Should -Match 'la Store ha fallado: sin red'
        $f['Microsoft Store'] | Should -Be 'sin red'
    }
}

# Con un solo resultado, PowerShell devuelve el objeto suelto y se tomaba por ninguno
Describe 'Find-StoreId y Find-SgdbId con <Cuantos> resultado(s)' -ForEach @(@{ Cuantos = 1 }, @{ Cuantos = 2 }) {
    It 'la Store encuentra el bueno' {
        Mock Invoke-RestMethod {
            $todos = @([pscustomobject]@{ ProductId = '9ORI'; Title = 'Rayman Origins'; ProductFamilyName = 'Games' }
                       [pscustomobject]@{ ProductId = '9XXX'; Title = 'Otra cosa'; ProductFamilyName = 'Games' })
            [pscustomobject]@{ Payload = [pscustomobject]@{ SearchResults = @($todos | Select-Object -First $Cuantos) } }
        }
        Find-StoreId -Nombre 'Rayman Origins' | Should -Be '9ORI'
    }
    It 'SteamGridDB encuentra el bueno' {
        Mock Invoke-RestMethod {
            $todos = @([pscustomobject]@{ id = 11; name = 'Rayman Origins' }, [pscustomobject]@{ id = 22; name = 'Otra cosa' })
            [pscustomobject]@{ data = @($todos | Select-Object -First $Cuantos) }
        }
        Find-SgdbId -Nombre 'Rayman Origins' -Cabeceras @{} | Should -Be '11'
    }
}

Describe 'Find-StoreId y Find-SgdbId sin resultados' {
    It 'no encuentran nada y no lanzan' {
        Mock Invoke-RestMethod { [pscustomobject]@{ Payload = [pscustomobject]@{ SearchResults = @() }; data = @() } }
        Find-StoreId -Nombre 'Nada' | Should -BeNullOrEmpty
        Find-SgdbId -Nombre 'Nada' -Cabeceras @{} | Should -BeNullOrEmpty
    }
}

Describe 'Get-StoreProducto' {
    It 'con el código <Codigo> devuelve $null y apunta el fallo: <Apunta>' -ForEach @(
        @{ Codigo = 0;   Apunta = $true }
        @{ Codigo = 503; Apunta = $true }
        @{ Codigo = 404; Apunta = $false }
    ) {
        Mock Invoke-RestMethod { throw 'fallo' }
        Mock Get-CodigoHttp { $Codigo }
        $f = @{}
        Get-StoreProducto -StoreId '9ABC' -Fallos $f | Should -BeNullOrEmpty
        $f.ContainsKey('Microsoft Store') | Should -Be $Apunta
    }
}

Describe 'New-CaratulasSteam cuando falla la conexión' {
    BeforeAll {
        $grid = Join-Path $TestDrive 'grid-sin-red'
        $juego = [pscustomobject]@{ Nombre = 'Juego'; Carpeta = (Join-Path $TestDrive 'no-existe'); Icono = ''; LaunchOptions = ''; StoreId = '' }
        Mock Get-SgdbClave { 'clave' }
    }
    It 'sin red compone con lo local y dice qué webs han fallado' {
        Mock Invoke-RestMethod { throw 'sin red' }
        $r = New-CaratulasSteam -Juego $juego -AppId 42 -GridDir $grid
        $r.SinRespuesta | Should -Be 'Microsoft Store y SteamGridDB'
        Test-Path -LiteralPath $r.Rutas['p'] | Should -BeTrue
    }
    It 'si contestan que no lo conocen, no es un fallo' {
        Mock Invoke-RestMethod { [pscustomobject]@{ Payload = [pscustomobject]@{ SearchResults = @() }; data = @() } }
        (New-CaratulasSteam -Juego $juego -AppId 42 -GridDir $grid).SinRespuesta | Should -Be ''
    }
    It 'si falla la Store pero SteamGridDB lo tiene, no se avisa' {
        Mock Invoke-RestMethod { throw 'sin red' }
        Mock Get-SgdbImagenes { @{ Id = '77'; Poster = 'https://x/p.png' } }
        Mock Get-BitmapDesdeUrl { New-BitmapPrueba 60 90 }
        $r = New-CaratulasSteam -Juego $juego -AppId 42 -GridDir $grid
        $r.Origen | Should -Be 'SteamGridDB'
        $r.SinRespuesta | Should -Be ''
    }
}

# El catalogo contesta, pero las imagenes no llegan. Con file:// para no usar la red: un fichero
# que no existe falla igual que una descarga (WebException)
Describe 'New-CaratulasSteam cuando el catálogo contesta y las imágenes no se descargan' {
    BeforeAll {
        $grid = Join-Path $TestDrive 'grid-sin-imagenes'
        $juego = [pscustomobject]@{ Nombre = 'Juego'; Carpeta = (Join-Path $TestDrive 'no-existe'); Icono = ''; LaunchOptions = ''; StoreId = '9ABC' }
        $noLlega = ([Uri](Join-Path $TestDrive 'no-existe.png')).AbsoluteUri
        $f = Join-Path $TestDrive 'vacia.png'; [IO.File]::WriteAllBytes($f, [byte[]]@()); $vacia = ([Uri]$f).AbsoluteUri
        $f = Join-Path $TestDrive 'texto.png'; [IO.File]::WriteAllText($f, 'esto no es una imagen'); $texto = ([Uri]$f).AbsoluteUri
        $f = Join-Path $TestDrive 'buena.png'; $bm = New-BitmapPrueba 60 90; $bm.Save($f); $bm.Dispose(); $buena = ([Uri]$f).AbsoluteUri
        Mock Get-SgdbClave { $null }
    }
    It 'las de la Store: lo dice en el registro y en SinRespuesta' {
        Mock Get-StoreImagenes { [pscustomobject]@{ Titulo = 'Juego'; Imagenes = @{ Poster = @{ Uri = $noLlega }; SuperHeroArt = @{ Uri = $noLlega } } } }
        $lineas = New-Object System.Collections.ArrayList
        $r = New-CaratulasSteam -Juego $juego -AppId 42 -GridDir $grid -Log { param($m) [void]$lineas.Add($m) }
        $r.Origen | Should -Be 'assets locales'
        $r.SinRespuesta | Should -Be 'Microsoft Store'
        ($lineas -join ' ') | Should -Match 'una imagen de Microsoft Store no se ha podido usar: No he podido descargar'
    }
    It 'las de SteamGridDB' {
        Mock Get-SgdbImagenes { @{ Id = '77'; Poster = $noLlega } }
        (New-CaratulasSteam -Juego $juego -AppId 42 -GridDir $grid -OrigenArte 'SteamGridDB').SinRespuesta | Should -Be 'SteamGridDB'
    }
    It 'solo falla la portada: el origen es la Store, pero la portada es compuesta y se avisa' {
        Mock Get-StoreImagenes { [pscustomobject]@{ Titulo = 'Juego'; Imagenes = @{ Poster = @{ Uri = $noLlega }; SuperHeroArt = @{ Uri = $buena } } } }
        $r = New-CaratulasSteam -Juego $juego -AppId 42 -GridDir $grid
        $r.Origen | Should -Be 'Microsoft Store (oficial)'
        $r.SinRespuesta | Should -Be 'Microsoft Store'
    }
    It 'si la portada llega, no se avisa aunque falle otra' {
        Mock Get-StoreImagenes { [pscustomobject]@{ Titulo = 'Juego'; Imagenes = @{ Poster = @{ Uri = $buena }; SuperHeroArt = @{ Uri = $noLlega } } } }
        (New-CaratulasSteam -Juego $juego -AppId 42 -GridDir $grid).SinRespuesta | Should -Be ''
    }
    It 'una imagen rota en su servidor (<Caso>) no es un fallo de la conexión: repetir no la arregla' -ForEach @(
        @{ Caso = 'vacía' }, @{ Caso = 'no es una imagen' }
    ) {
        $mala = $(if ($Caso -eq 'vacía') { $vacia } else { $texto })
        Mock Get-StoreImagenes { [pscustomobject]@{ Titulo = 'Juego'; Imagenes = @{ Poster = @{ Uri = $mala } } } }
        $lineas = New-Object System.Collections.ArrayList
        $r = New-CaratulasSteam -Juego $juego -AppId 42 -GridDir $grid -Log { param($m) [void]$lineas.Add($m) }
        $r.SinRespuesta | Should -Be ''
        ($lineas -join ' ') | Should -Match 'una imagen de Microsoft Store no se ha podido usar'
    }
    It 'un 404 tampoco' {
        Mock Get-CodigoHttp { 404 }
        Mock Get-StoreImagenes { [pscustomobject]@{ Titulo = 'Juego'; Imagenes = @{ Poster = @{ Uri = $noLlega } } } }
        (New-CaratulasSteam -Juego $juego -AppId 42 -GridDir $grid).SinRespuesta | Should -Be ''
    }
}

Describe 'Get-Alternativas cuando falla la Store' {
    It 'lo dice en el registro, como con SteamGridDB' {
        Mock Get-SgdbClave { $null }
        Mock Invoke-RestMethod { throw 'sin red' }
        $lineas = New-Object System.Collections.ArrayList
        $r = Get-Alternativas -Ranura 'p' -Nombre 'Juego' -StoreId '9ABC' -Log { param($m) [void]$lineas.Add($m) }
        @($r.Lista).Count | Should -Be 0
        ($lineas -join ' ') | Should -Match 'la Store ha fallado: sin red'
    }
}

Describe 'Get-SgdbCandidatos' {
    It 'saca el año de release_date (segundos desde 1970) y lo deja vacío si no viene' {
        Mock Invoke-RestMethod {
            [pscustomobject]@{ data = @(
                [pscustomobject]@{ id = 1; name = 'Rayman'; release_date = 809913600 }
                [pscustomobject]@{ id = 2; name = 'Rayman 2: The Great Escape'; release_date = $null }
            ) }
        }
        $r = @(Get-SgdbCandidatos -Nombre 'Rayman' -Cabeceras @{})
        $r[0].Id | Should -Be 1
        $r[0].Anio | Should -Be '1995'
        $r[1].Anio | Should -Be ''
    }
}

Describe 'Get-CandidatosJuego' {
    BeforeAll {
        Mock Get-StoreCandidatos {
            @([pscustomobject]@{ Id = '9ABC'; Titulo = 'Juego'; EsJuego = $true; Editor = 'Estudio'; Parecido = 1 }
              [pscustomobject]@{ Id = '9APP'; Titulo = 'Juego Companion'; EsJuego = $false; Editor = ''; Parecido = 0.5 })
        }
        Mock Get-SgdbCandidatos {
            @([pscustomobject]@{ Id = 77; Titulo = 'Juego'; Anio = '2019'; Parecido = 1 }
              [pscustomobject]@{ Id = 78; Titulo = 'Juego 2'; Anio = ''; Parecido = 0.8 })
        }
    }
    It 'las dos fuentes mezcladas por parecido (a igual, antes la Store), con el detalle para distinguirlos' {
        Mock Get-SgdbClave { 'clave' }
        $r = @(Get-CandidatosJuego -Nombre 'Juego')
        $r.Id | Should -Be @('9ABC', '77', '78', '9APP')
        $r.Fuente | Should -Be @('Microsoft Store', 'SteamGridDB', 'SteamGridDB', 'Microsoft Store')
        $r[0].Detalle | Should -Be 'Estudio'
        $r[1].Detalle | Should -Be '2019'
        $r[2].Detalle | Should -Be ''
        $r[3].Detalle | Should -Be 'no es un juego'
    }
    It 'sin clave de SteamGridDB, solo la Store, y lo dice' {
        Mock Get-SgdbClave { $null }
        $lineas = New-Object System.Collections.ArrayList
        $r = @(Get-CandidatosJuego -Nombre 'Juego' -Log { param($m) [void]$lineas.Add($m) })
        $r.Count | Should -Be 2
        Should -Invoke Get-SgdbCandidatos -Times 0 -Exactly
        ($lineas -join ' ') | Should -Match 'sin clave'
    }
    It 'si SteamGridDB falla, se queda con lo de la Store y no lanza' {
        Mock Get-SgdbClave { 'clave' }
        Mock Get-SgdbCandidatos { throw 'sin red' }
        @(Get-CandidatosJuego -Nombre 'Juego').Count | Should -Be 2
    }
}

Describe 'New-CaratulasSteam con el juego elegido a mano' {
    # Sin red: la Store y SteamGridDB no devuelven imagenes y todo se compone con lo local.
    # Lo que se mira es a quien se pregunta y con que.
    BeforeAll {
        $grid = Join-Path $TestDrive 'grid-elegido'
        Mock Find-StoreId { $null }
        Mock Get-StoreImagenes { [pscustomobject]@{ Titulo = "Assassin's Creed Valhalla"; Imagenes = @{} } }
        Mock Get-SgdbImagenes { if ($SgdbId) { @{ Id = $SgdbId } } else { $null } }
        function New-JuegoPrueba([string]$storeId = '') {
            [pscustomobject]@{ Nombre = 'ACValhalla'; Carpeta = (Join-Path $TestDrive 'no-existe'); Icono = ''
                               LaunchOptions = ''; StoreId = $storeId }
        }
    }
    It 'sin elegir nada busca por el nombre, como siempre' {
        $r = New-CaratulasSteam -Juego (New-JuegoPrueba) -AppId 42 -GridDir $grid
        Should -Invoke Find-StoreId -Times 1 -Exactly -ParameterFilter { $Nombre -eq 'ACValhalla' }
        Should -Invoke Get-SgdbImagenes -Times 1 -Exactly -ParameterFilter { $Nombre -eq 'ACValhalla' -and -not $SgdbId }
        $r.Busqueda | Should -Be 'ACValhalla'
    }
    It 'con el de la Store no lo busca, y en SteamGridDB busca por su título' {
        $r = New-CaratulasSteam -Juego (New-JuegoPrueba) -AppId 42 -GridDir $grid -StoreIdElegido '9VAL'
        Should -Invoke Find-StoreId -Times 0 -Exactly
        Should -Invoke Get-StoreImagenes -Times 1 -Exactly -ParameterFilter { $StoreId -eq '9VAL' }
        Should -Invoke Get-SgdbImagenes -Times 1 -Exactly -ParameterFilter { $Nombre -eq "Assassin's Creed Valhalla" -and -not $SgdbId }
        $r.StoreId | Should -Be '9VAL'
        $r.Busqueda | Should -Be "Assassin's Creed Valhalla"
    }
    It 'con el de SteamGridDB se salta la Store, aunque el juego traiga StoreId' {
        $r = New-CaratulasSteam -Juego (New-JuegoPrueba '9MAL') -AppId 42 -GridDir $grid -SgdbIdElegido '77'
        Should -Invoke Find-StoreId -Times 0 -Exactly
        Should -Invoke Get-StoreImagenes -Times 0 -Exactly
        Should -Invoke Get-SgdbImagenes -Times 1 -Exactly -ParameterFilter { $SgdbId -eq '77' }
        $r.StoreId | Should -BeNullOrEmpty
        $r.SgdbId | Should -Be '77'
    }
    It 'el elegido manda aunque el origen esté forzado a otro' {
        [void](New-CaratulasSteam -Juego (New-JuegoPrueba) -AppId 42 -GridDir $grid -OrigenArte 'Local' -SgdbIdElegido '77')
        Should -Invoke Get-SgdbImagenes -Times 1 -Exactly -ParameterFilter { $SgdbId -eq '77' }
    }
    It 'el de la Store, con el origen en solo la Store, no pregunta a SteamGridDB' {
        [void](New-CaratulasSteam -Juego (New-JuegoPrueba) -AppId 42 -GridDir $grid -OrigenArte 'Store' -StoreIdElegido '9VAL')
        Should -Invoke Get-StoreImagenes -Times 1 -Exactly -ParameterFilter { $StoreId -eq '9VAL' }
        Should -Invoke Get-SgdbImagenes -Times 0 -Exactly
    }
}

Describe 'Test-ElegidoConOrigen' {
    # El juego elegido a mano que hay guardado, frente al origen del desplegable
    It 'el de <Fuente> con el origen en <Origen>: <Esperado>' -ForEach @(
        @{ Fuente = 'Microsoft Store'; Origen = 'Automatico';  Esperado = $true }
        @{ Fuente = 'SteamGridDB';     Origen = 'Automatico';  Esperado = $true }
        @{ Fuente = 'Microsoft Store'; Origen = 'Store';       Esperado = $true }
        @{ Fuente = 'SteamGridDB';     Origen = 'Store';       Esperado = $false }
        @{ Fuente = 'Microsoft Store'; Origen = 'SteamGridDB'; Esperado = $false }
        @{ Fuente = 'SteamGridDB';     Origen = 'SteamGridDB'; Esperado = $true }
        # con solo las imagenes del juego no se consulta nada por internet
        @{ Fuente = 'Microsoft Store'; Origen = 'Local';       Esperado = $false }
        @{ Fuente = 'SteamGridDB';     Origen = 'Local';       Esperado = $false }
    ) {
        Test-ElegidoConOrigen -Fuente $Fuente -OrigenArte $Origen | Should -Be $Esperado
    }
    It 'sin decir el origen vale, que es el automático' {
        Test-ElegidoConOrigen -Fuente 'SteamGridDB' | Should -BeTrue
    }
}