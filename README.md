# Curvas del Dragón

> Repositorio creado para la de la presentacion del poster **«Curvas del Dragón»**, presentada en ALTENCOA 11 (2026).

## Índice

1. [Idea del proyecto](#idea-del-proyecto)
2. [Estructura del repositorio](#estructura-del-repositorio)
3. [Requisitos e instalación](#requisitos-e-instalación)
4. [Ejecución de los scripts](#ejecución-de-los-scripts)
5. [Dónde se guardan los datos](#dónde-se-guardan-los-datos)
6. [Galería de ejemplos](#galería-de-ejemplos)
7. [Estándar de terminal](#estándar-de-terminal)
8. [Licencia y autores](#licencia-y-autores)

---

## Idea del proyecto

Exploramos la **palabra del dragón**, la **curva de Heighway** y su tratamiento
categórico como coálgebra de un endofuntor, apoyándonos en herramientas
computacionales.

- **Palabra del dragón.** Palabras sobre el alfabeto `{D, U}`. Cada letra es un
  giro de la curva: `D` = giro de +90° y `U` = giro de −90°. La palabra clásica se
  construye recursivamente como `Sₙ₊₁ = Sₙ · D · S̄ₙᴿ`, donde `S̄ₙᴿ` es la inversa
  (leída al revés) con las letras intercambiadas.
- **Semillas.** Cambiar la semilla `S₀` (por ejemplo `UUDD` o `UDU`) genera
  distintas curvas por la **recurrencia directa** `Sₙ₊₁ = Sₙ · S₀ · S̄ₙᴿ`, donde
  `S̄ₙᴿ` (la «opuesta inversa») se lee al revés e intercambia `D ↔ U`.
- **Producto de plegado (Dekking).** Operación `S * T` que intercala `S` y `S̄`
  con las letras de `T`; es asociativa, así que permite potencias `S^{*n}` y
  productos de curvas distintas `S₁ * S₂ * … * Sₙ`. Vive en su propio script
  (`folding_product.jl`), separado de la semilla generadora.
- **De la palabra a la curva.** Cada giro se acumula como ángulo y cada paso
  avanza una unidad en el plano complejo.
- **Propiedades.** Longitud de la palabra, no autointersección, palabra infinita
  de plegado, semillas generadoras y **teselación del plano** con 4 dragones
  rotados por `1, i, −1, −i`.
- **Perspectiva categórica.** La curva cumple la ecuación de autosemejanza
  `D = f₁(D) ∪ f₂(D)`. Se interpreta como una coálgebra del endofuntor de
  doblamiento `G(X) = X ∪_* X`, con `[0,1]` como coálgebra terminal (teorema de
  Freyd) y mapa de estructura isomorfo (lema de Lambek).

## Estructura del repositorio

```
Curvas-de-dragon-ALTENCOA11-2026/
├── assets/                      # Imágenes generadas por los scripts
│   ├── basic-dragon/            #   ← dragon_curve.jl
│   ├── self-similar-dragon/     #   ← folding_dragon_curve.jl
│   ├── four-dragons/            #   ← four_dragons.jl
│   ├── four-dragons-seed/       #   ← four_dragons_seed.jl
│   └── seed-curves/             #   ← seed_dragon_curve.jl (recurrencia directa S_{n+1} = S_n · S₀ · S̄_n^R)
│   └── folding-product/         #   ← folding_product.jl (producto de plegado de Dekking)
├── src/                         # Paquete DragonCurve (lógica reutilizable)
│   ├── DragonCurve.jl           #   módulo raíz: incluye y reexporta submódulos
│   ├── Engine.jl                #   motor: palabras, puntos, rotaciones, teselado
│   ├── TerminalUI.jl            #   estándar de terminal (banner, ayuda, catálogos)
│   ├── Themes.jl                #   catálogos de color (SOLIDOS, MOSAICO, GRADIENTES) y fuente
│   └── Plotting.jl              #   helpers de ploteo (lienzo_base, marcar_origen!)
├── scripts/                     # Solo CLI: parseo de args y llamada al paquete
│   ├── dragon_curve.jl          # Curva con gradiente de color
│   ├── folding_dragon_curve.jl  # Autosemejanza D = f₁(D) ∪ f₂(D)
│   ├── seed_dragon_curve.jl     # Curva a partir de una semilla (recurrencia directa)
│   ├── folding_product.jl       # Producto de plegado S₁*…*Sₙ de curvas distintas (+ teselado)
│   ├── four_dragons.jl          # Teselado con 4 dragones
│   └── four_dragons_seed.jl     # Teselado con 4 dragones por semilla (+ diagnóstico)
├── test/
│   └── runtests.jl              # Pruebas del motor (make test)
├── Makefile
├── Project.toml
├── Manifest.toml
└── README.md
```

Las subcarpetas de `assets/` se crean automáticamente al ejecutar cada script.

## Requisitos e instalación

- [Julia](https://julialang.org/downloads/) ≥ 1.10 (el `Manifest.toml` se generó
  con Julia 1.12.6, que es la versión recomendada).
- Paquete usado por los scripts: [`Plots`](https://docs.juliaplots.org/) (backend GR).
  Se instala con el entorno del proyecto.

```bash
git clone https://github.com/spartan14799/Curvas-de-dragon-ALTENCOA11-2026.git
cd Curvas-de-dragon-ALTENCOA11-2026
make install          # equivale a: julia --project=. -e 'using Pkg; Pkg.instantiate()'
```

La lógica común vive en el paquete `DragonCurve` (carpeta `src/`): el motor de la
curva (`Engine`), el estándar de terminal (`TerminalUI`), los catálogos de color
y la fuente (`Themes`) y los helpers de ploteo (`Plotting`). Los scripts solo
hacen `using DragonCurve` y se encargan de la línea de comandos.

## Ejecución de los scripts

La forma recomendada es con **`make`** (ver `make help` para la lista de targets).
Cada script tiene su target y las banderas se pasan con `ARGS="..."`:

```bash
make help                                   # lista de targets
make flags                                  # TODAS las banderas de los 5 scripts
make dragon ARGS="-i 12 -p 4"               # dragon_curve.jl
make seed ARGS="-s UDU -i 7 -p 4"           # seed_dragon_curve.jl
make four-dragons ARGS="-i 8 -e false -p 7" # four_dragons.jl
make four-dragons-seed ARGS="-s DD -i 4 -k true -x true"
make folding ARGS="-i 12 -g 3.0"            # folding_dragon_curve.jl
make test                                   # suite de pruebas del motor
make galeria                                # regenera las imágenes de ejemplo
```

### Ver las banderas de cada comando

Las banderas (semilla, color, ejes, grosor…) viven en la ayuda de cada script,
que es la fuente de verdad. Hay dos formas de consultarlas con `make`:

```bash
make flags                       # vuelca el --help de los 5 scripts, de corrido
make seed ARGS="--help"          # solo las banderas de ese script
```

### Pasar varias banderas a la vez (ARGS)

Todas las banderas de un script se pasan dentro de `ARGS="..."`, separadas por
espacios. Por ejemplo, para la semilla `DDDDDDUDUD` **sin ejes** y con **grosor de
línea 4.5**:

```bash
make seed ARGS="-s DDDDDDUDUD -e false -g 4.5"
```

O con los nombres largos de las banderas (equivalente):

```bash
make seed ARGS="--seed DDDDDDUDUD --ejes false --grosor 4.5"
```

Puedes combinar todas las que quieras; las que omitas usan su valor por defecto:

```bash
make seed ARGS="-s DDDDDDUDUD -i 7 -p 4 -e false -g 4.5"
```

También puedes invocar los scripts directamente con Julia. Todos aceptan
`-h` / `--help` para mostrar su ayuda con el mismo formato.

```bash
julia --project=. scripts/<script>.jl --help
julia --project=. scripts/seed_dragon_curve.jl -s DDDDDDUDUD -e false -g 4.5
```

### `dragon_curve.jl` — curva con gradiente

Curva de Heighway con `2ⁿ` segmentos, coloreada con un gradiente a lo largo del trazo.

| Opción | Descripción | Defecto |
|---|---|---|
| `-i`, `--iter <int>` | Iteraciones `n` (`2ⁿ` segmentos) | `7` |
| `-t`, `--tam <int>` | Lado de la imagen en píxeles | `400` |
| `-o`, `--out <ruta>` | Archivo de salida | `assets/basic-dragon/curva_dragon_i<n>.png` |

```bash
julia --project=. scripts/dragon_curve.jl -i 12 -t 1200
```

### `folding_dragon_curve.jl` — autosemejanza

Divide el dragón por su punto medio en dos copias (`f₁(D)` y `f₂(D)`) de distinto
color y marca el punto de pegado.

| Opción | Descripción | Defecto |
|---|---|---|
| `-i`, `--iter <int>` | Iteraciones (≥ 2) | `10` |
| `-g`, `--grosor <float>` | Grosor de la línea | `2.5` |
| `-c1`, `--color1 <color>` | Color de la Copia 1 (HEX o nombre) | `#1d4ed8` |
| `-c2`, `--color2 <color>` | Color de la Copia 2 (HEX o nombre) | `#ea580c` |
| `-o`, `--out <ruta>` | Archivo de salida | `assets/self-similar-dragon/dragon_autosemejante_i<iter>.png` |

```bash
julia --project=. scripts/folding_dragon_curve.jl -i 12 -g 3.0
```

### `seed_dragon_curve.jl` — curva a partir de una semilla

Genera la palabra con la semilla elegida por la **recurrencia directa**
`S_{n+1} = S_n · S₀ · S̄_n^R` (donde `S̄_n^R` es la «opuesta inversa» de `S_n`:
se lee al revés e intercambia `D ↔ U`) y dibuja la curva con una etiqueta de la
semilla. Sin argumentos entra en **modo interactivo**. El producto de plegado de
Dekking tiene su propio script: `folding_product.jl`.

| Opción | Descripción | Defecto |
|---|---|---|
| `-s`, `--seed <palabra>` | Semilla `S₀` en `{D, U}` (ej. `UUDD`, `UDU`, `D`) | `UUDD` |
| `-i`, `--iter <int>` | Iteraciones | `6` |
| `-p`, `--paleta <1-8>` | Color de la curva | `1` |
| `-e`, `--ejes <bool>` | Mostrar ejes y cuadrícula | `true` |
| `-g`, `--grosor <float>` | Grosor de la línea | `3.0` |
| `-l`, `--label <bool>` | Mostrar la etiqueta de la semilla sobre la figura | `true` |
| `-o`, `--out <ruta>` | Archivo de salida | ver [datos](#dónde-se-guardan-los-datos) |

```bash
julia --project=. scripts/seed_dragon_curve.jl -s UDU -i 7 -p 4 -e false
julia --project=. scripts/seed_dragon_curve.jl UDU 7 4 false   # modo posicional
```

Colores: `1` Azul Rey · `2` Azul Noche · `3` Azul Océano · `4` Naranja Intenso ·
`5` Naranja Ámbar · `6` Verde Teal · `7` Índigo · `8` Gris Pizarra.

### `folding_product.jl` — producto de plegado de Dekking

Construye la palabra combinando **varias curvas** con el producto de plegado de
Dekking `S₁ * S₂ * … * Sₙ` (asociativo), separando dos conceptos:

- **Semilla / factor:** cada curva en `{D, U}` que escribes (`DUUD`, `DUDDU`, …).
- **Potencia de plegado:** cuántas veces se auto-multiplica un factor, `Sᵏ*`,
  que indicas con `^` (p. ej. `DUUD^3` = `DUUD * DUUD * DUUD`).

Se escriben los factores separados por coma; con `--teselado true` además dibuja
las 4 copias rotadas por `1, i, −1, −i` para ver cómo cubren el plano. Sin
argumentos entra en **modo interactivo**.

| Opción | Descripción | Defecto |
|---|---|---|
| `-c`, `--curvas <lista>` | Curvas separadas por coma, potencia opcional con `^` (ej. `"DUUD^3, DUDDU"`) | `D, UUDD` |
| `-t`, `--teselado <bool>` | Dibujar las 4 copias rotadas (`1, i, −1, −i`) | `false` |
| `-x`, `--colisiones <bool>` | Marcar colisiones (solo con `--teselado`) | `false` |
| `-p`, `--paleta <int>` | Color `1-8` (curva única) o paleta `1-7` (teselado) | `1` |
| `-e`, `--ejes <bool>` | Mostrar ejes y cuadrícula | `true` |
| `-g`, `--grosor <float>` | Grosor de la línea | `4.0` |
| `-l`, `--label <bool>` | Mostrar la etiqueta del producto sobre la figura (solo curva única) | `true` |
| `-o`, `--out <ruta>` | Archivo de salida | `assets/folding-product/...` |

```bash
# Potencia de plegado: DUUD^3 = DUUD * DUUD * DUUD
julia --project=. scripts/folding_product.jl -c "DUUD^3" -p 7

# Producto de dos curvas distintas, con las 4 copias que teselan
julia --project=. scripts/folding_product.jl -c "DUUD^3, DUDDU" -t true -p 7

# posicional: <curvas> [teselado] [paleta] [ejes] [grosor] [colisiones]
julia --project=. scripts/folding_product.jl "D,UDU" true 7 true 4.0 true
```

### `four_dragons.jl` — teselado del plano

Dibuja el dragón clásico rotado por `1, i, −1, −i` (4 dragones). Sin argumentos
entra en **modo interactivo**.

| Opción | Descripción | Defecto |
|---|---|---|
| `-i`, `--iter <int>` | Iteraciones | `6` |
| `-e`, `--ejes <bool>` | Mostrar ejes y cuadrícula | `true` |
| `-p`, `--paleta <1-7>` | Paleta de colores | `1` |
| `-g`, `--grosor <float>` | Grosor de la línea | `5.0` |
| `-o`, `--out <ruta>` | Archivo de salida | `assets/four-dragons/mosaico_4dragones_i<iter>_p<paleta>[_sinejes].png` |

```bash
julia --project=. scripts/four_dragons.jl -i 8 -e false -p 7
julia --project=. scripts/four_dragons.jl 8 false 7   # modo posicional
```

Paletas: `1`–`4` monocromáticas (azul profundo, teal, índigo, pizarra) · `5` y `6`
bicromáticas (azul/naranja, marino/ámbar) · `7` cuadricromática azul y naranja.

### `four_dragons_seed.jl` — teselado por semilla con diagnóstico

Genera 4 copias de un dragón rotadas por `1, i, −1, −i`, pero la curva base se
construye a partir de una **semilla** arbitraria en `{D, U}` por la **recurrencia
directa** `S_{n+1} = S_n · S₀ · S̄_n^R`. Sirve para estudiar si una semilla
**tesela el plano** o no: incluye el marcado de colisiones (autointersecciones) y
un mapa de calor por número de pasadas. Con la semilla por defecto `D` reproduce
el dragón clásico de `four_dragons.jl`. Sin argumentos entra en **modo
interactivo**.

| Opción | Descripción | Defecto |
|---|---|---|
| `-s`, `--seed <palabra>` | Semilla `S₀` en `{D, U}` (ej: `D`, `UUDD`, `UDU`) | `D` |
| `-i`, `--iter <int>` | Iteraciones | `6` |
| `-x`, `--colisiones <bool>` | Marcar puntos de colisión / autointersección | `false` |
| `-k`, `--heatmap <bool>` | Colorear por nº de pasadas (**anula** `--paleta`) | `false` |
| `-p`, `--paleta <1-7>` | Paleta de colores (ignorada con `--heatmap`) | `1` |
| `-e`, `--ejes <bool>` | Mostrar ejes y cuadrícula | `true` |
| `-g`, `--grosor <float>` | Grosor de la línea | `5.0` |
| `-o`, `--out <ruta>` | Archivo de salida | `assets/four-dragons-seed/...` |

```bash
# Dragón clásico de referencia (semilla D)
julia --project=. scripts/four_dragons_seed.jl -s D -i 6

# Otra semilla
julia --project=. scripts/four_dragons_seed.jl -s UUDD -i 6

# Marcar colisiones (vértices repetidos y aristas superpuestas)
julia --project=. scripts/four_dragons_seed.jl -s DD -i 4 -x true

# Mapa de calor por nº de pasadas (anula la paleta)
julia --project=. scripts/four_dragons_seed.jl -s DD -i 4 -k true

# Heatmap + colisiones (marcadores de alto contraste sobre el heatmap)
julia --project=. scripts/four_dragons_seed.jl -s DD -i 4 -k true -x true

# Modo posicional: <semilla> [iter] [paleta] [ejes] [grosor] [colisiones] [heatmap]
julia --project=. scripts/four_dragons_seed.jl DD 4 7 true 5.0 true false
```

**Diagnóstico de teselado.** Las curvas son poligonales sobre la retícula entera
(cada paso avanza una unidad), así que las colisiones se detectan a nivel de
aristas y vértices, no por intersección geométrica:

- `--colisiones true` marca con **círculos** los vértices visitados ≥2 veces por
  el conjunto de los 4 dragones y con **diamantes** el punto medio de cada arista
  unitaria recorrida ≥2 veces. Una semilla que tesela limpio comparte vértices
  pero no solapa aristas; las aristas superpuestas señalan que no tesela bien.
- `--heatmap true` cuenta cuántas veces se recorre cada arista y la colorea con un
  gradiente (a mayor conteo, color más intenso), con una barra «Nº de pasadas».
  Anula `--paleta`; si se combina con `--colisiones`, los marcadores usan un color
  de alto contraste para que se vean sobre el mapa de calor.

## Dónde se guardan los datos

El proyecto no usa bases de datos ni archivos de entrada: **todo lo que se genera
son imágenes PNG**, que se guardan en `assets/`.

| Script | Carpeta de salida | Nombre del archivo |
|---|---|---|
| `dragon_curve.jl` | `assets/basic-dragon/` | `curva_dragon_i<n>.png` |
| `folding_dragon_curve.jl` | `assets/self-similar-dragon/` | `dragon_autosemejante_i<iter>.png` |
| `four_dragons.jl` | `assets/four-dragons/` | `mosaico_4dragones_i<iter>_p<paleta>[_sinejes].png` |
| `seed_dragon_curve.jl` | `assets/seed-curves/` | `curva_dragon_<SEMILLA>_i<iter>_p<color>[_sinejes].png` |
| `folding_product.jl` | `assets/folding-product/` | `producto_plegado_<FACTORES>[_teselado]_p<paleta>[_colisiones][_sinejes].png` |
| `four_dragons_seed.jl` | `assets/four-dragons-seed/` | `mosaico_4dragones_seed_<SEMILLA>_i<iter>[_heatmap\|_p<paleta>][_colisiones][_sinejes].png` |

- El sufijo `_sinejes` aparece cuando se usa `--ejes false`.
- En `four_dragons_seed.jl`, el segmento de color es `_heatmap` con `--heatmap true`
  y `_p<paleta>` en caso contrario; el sufijo `_colisiones` se añade con `--colisiones true`.
- Con `--out <ruta>` puedes guardar la imagen en otro lugar.

## Galería de ejemplos

### Curva del dragón sencilla

<p align="center">
  <img src="assets/basic-dragon/curva_dragon_i12_p1_sinejes.png" width="520" alt="Curva del dragón sencilla">
  <br>
  <sub><code>julia --project=. scripts/dragon_curve.jl -i 12 -p 1</code></sub>
</p>

### Teselado del plano

<p align="center">
  <img src="assets/four-dragons/mosaico_4dragones_i8_p7_sinejes.png" width="520" alt="Teselado del plano con 4 dragones">
  <br>
  <sub><code>julia --project=. scripts/four_dragons.jl -i 8 -e false -p 7</code></sub>
</p>

### Dragones generados por distintas semillas

<table>
  <tr>
    <td align="center">
      <img src="assets/seed-curves/curva_dragon_UDDDU_i8_p8.png" width="320" alt="Dragón con semilla UDDDU"><br>
      <b>Semilla UDDDU</b><br>
      <sub><code>scripts/seed_dragon_curve.jl -s UDDDU -i 8 -p 8</code></sub>
    </td>
    <td align="center">
      <img src="assets/seed-curves/curva_dragon_UDU_i7_p4.png" width="320" alt="Dragón con semilla UDU"><br>
      <b>Semilla UDU</b><br>
      <sub><code>scripts/seed_dragon_curve.jl -s UDU -i 7 -p 4</code></sub>
    </td>
  </tr>
  <tr>
    <td align="center">
      <img src="assets/seed-curves/curva_dragon_D_i10_p6.png" width="320" alt="Dragón con semilla D"><br>
      <b>Semilla D</b><br>
      <sub><code>scripts/seed_dragon_curve.jl -s D -i 10 -p 6</code></sub>
    </td>
    <td align="center">
      <img src="assets/seed-curves/curva_dragon_DUDDU_i7_p7.png" width="320" alt="Dragón con semilla DUDDU"><br>
      <b>Semilla DUDDU</b><br>
      <sub><code>scripts/seed_dragon_curve.jl -s DUDDU -i 7 -p 7</code></sub>
    </td>
  </tr>
</table>

### Teselado por semilla y diagnóstico de teselado

<table>
  <tr>
    <td align="center">
      <img src="assets/four-dragons-seed/mosaico_4dragones_seed_D_i6_p1.png" width="320" alt="4 dragones con semilla D"><br>
      <b>Semilla D (dragón clásico)</b><br>
      <sub><code>scripts/four_dragons_seed.jl -s D -i 6</code></sub>
    </td>
    <td align="center">
      <img src="assets/four-dragons-seed/mosaico_4dragones_seed_DD_i4_p1_colisiones.png" width="320" alt="Colisiones marcadas en la semilla DD"><br>
      <b>Colisiones (semilla DD)</b><br>
      <sub><code>scripts/four_dragons_seed.jl -s DD -i 4 -x true</code></sub>
    </td>
  </tr>
  <tr>
    <td align="center">
      <img src="assets/four-dragons-seed/mosaico_4dragones_seed_DD_i4_heatmap.png" width="320" alt="Mapa de calor por nº de pasadas"><br>
      <b>Heatmap (semilla DD)</b><br>
      <sub><code>scripts/four_dragons_seed.jl -s DD -i 4 -k true</code></sub>
    </td>
    <td align="center">
      <img src="assets/four-dragons-seed/mosaico_4dragones_seed_DD_i4_heatmap_colisiones.png" width="320" alt="Heatmap con colisiones marcadas"><br>
      <b>Heatmap + colisiones</b><br>
      <sub><code>scripts/four_dragons_seed.jl -s DD -i 4 -k true -x true</code></sub>
    </td>
  </tr>
</table>

### Producto de plegado de Dekking

Una **potencia de plegado** toma una sola curva y la multiplica por sí misma. Por
ejemplo `DUUD³ = DUUD * DUUD * DUUD` produce una curva autosemejante en forma de
cruz; al rotarla por `1, i, −1, −i` las 4 copias encajan alrededor del origen y
cubren el plano:

<div align="center">
  <table>
    <tr>
      <td align="center">
        <img src="assets/folding-product/potencia_DUUD3.png" width="320" alt="Curva DUUD al cubo"><br>
        <b>Potencia <code>DUUD³</code></b><br>
        <sub><code>folding_product.jl -c "DUUD^3" -p 7</code></sub>
      </td>
      <td align="center">
        <img src="assets/folding-product/potencia_DUUD3_teselado.png" width="320" alt="Teselado de DUUD al cubo"><br>
        <b>4 copias de <code>DUUD³</code></b><br>
        <sub><code>folding_product.jl -c "DUUD^3" -t true -p 7</code></sub>
      </td>
    </tr>
  </table>
</div>

El **producto entre curvas distintas** combina dos semillas diferentes. Por
ejemplo `DUUD³ * DUDDU` intercala la potencia anterior con la curva `DUDDU`,
dando una figura mucho más ramificada; sus 4 copias rotadas despliegan el patrón
sobre los cuatro cuadrantes:

<div align="center">
  <table>
    <tr>
      <td align="center">
        <img src="assets/folding-product/producto_DUUD3_x_DUDDU.png" width="320" alt="Curva del producto DUUD cubo por DUDDU"><br>
        <b>Producto <code>DUUD³ * DUDDU</code></b><br>
        <sub><code>folding_product.jl -c "DUUD^3, DUDDU" -p 4</code></sub>
      </td>
      <td align="center">
        <img src="assets/folding-product/producto_DUUD3_x_DUDDU_teselado.png" width="320" alt="Teselado del producto DUUD cubo por DUDDU"><br>
        <b>4 copias de <code>DUUD³ * DUDDU</code></b><br>
        <sub><code>folding_product.jl -c "DUUD^3, DUDDU" -t true -p 7</code></sub>
      </td>
    </tr>
  </table>
</div>

Una **semilla que tesela** lo sigue haciendo al elevarla a una potencia de
plegado. Con `S = DDUDDUDU`, las 4 copias de `S` encajan en un bloque compacto
alrededor del origen, y las de `S³ = S * S * S` llenan densamente un rombo
completo sin dejar huecos:

<div align="center">
  <table>
    <tr>
      <td align="center">
        <img src="assets/folding-product/teselado_DDUDDUDU.png" width="320" alt="Teselado de la semilla DDUDDUDU"><br>
        <b>4 copias de <code>S = DDUDDUDU</code></b><br>
        <sub><code>folding_product.jl -c "DDUDDUDU" -t true -p 7</code></sub>
      </td>
      <td align="center">
        <img src="assets/folding-product/teselado_DDUDDUDU3.png" width="320" alt="Teselado de la potencia DDUDDUDU al cubo"><br>
        <b>4 copias de <code>S³</code></b><br>
        <sub><code>folding_product.jl -c "DDUDDUDU^3" -t true -p 7</code></sub>
      </td>
    </tr>
  </table>
</div>

## Estándar de terminal

Todos los scripts de `scripts/` comparten el submódulo `TerminalUI` del paquete
[`DragonCurve`](src/TerminalUI.jl), así que se ven y se usan igual:

- **Banner** de apertura con el nombre del script.
- **Secciones** (`> Parámetros`, `> Generación`) con línea separadora.
- **Parámetros** alineados en columna y **pasos** numerados `[1/3]`.
- **Mensajes etiquetados:** `[INFO]`, `[ OK ]`, `[WARN]`, `[FAIL]`.
- **Cierre** con la ruta del archivo guardado (relativa a la raíz) y el tiempo.
- **Ayuda** `-h` / `--help` con el mismo formato (uso, opciones, catálogos, ejemplos).
- **Errores claros** si una opción es desconocida o un valor no es válido.
- **Sin color** automáticamente si la salida no es una terminal o si existe la
  variable de entorno `NO_COLOR`.

Toda la tipografía usa una **fuente única y segura** (`Themes.FUENTE = "Computer
Modern"`), que GR resuelve con su fuente integrada sin depender de familias del
sistema. Sustituye a las antiguas `"Palatino-Roman"` y `"DejaVu Serif"`, que en
algunos equipos provocaban el error «fuente no encontrada» al guardar la imagen.

Para crear un script nuevo con el mismo estilo:

```julia
using DragonCurve   # trae TerminalUI, Engine, Themes y Plotting

banner("Mi nuevo script")
seccion("Parámetros")
parametros("Iteraciones" => 8, "Salida" => "assets/mi-carpeta")
paso(1, 2, "Calculando")
# ...
msg_resultado(ruta_assets("mi-carpeta", "salida.png"))
```

## Licencia y autores

Este proyecto se distribuye bajo la licencia MIT.

### Autores

```
Juan Esteban Huertas Serrano – Universidad Nacional de Colombia
Alejandro Manrique Roca – Pontificia Universidad Javeriana
```

ALTENCOA 11 – 2026
