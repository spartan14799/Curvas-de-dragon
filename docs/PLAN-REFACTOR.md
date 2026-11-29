# Plan de refactorización — motor en `src/`, catálogos centralizados y Makefile

Documento de trabajo para continuar la refactorización desde cualquier máquina.
Resume las decisiones acordadas, la arquitectura objetivo, el desglose de tareas
y el estado actual. Rama de trabajo: `27-rework,-con-make`.

## Objetivo

Sacar la lógica del motor del dragón (hoy copiada en varios scripts) a un paquete
Julia reutilizable en `src/`, centralizar paletas/fuente/ploteo, añadir pruebas y
un `Makefile` para ejecutar todo de forma uniforme. Arreglar el error recurrente
de fuente al generar imágenes.

## Decisiones acordadas

1. **Paquete Julia estándar** en `src/` (`DragonCurve.jl` + submódulos); los scripts
   hacen `using DragonCurve` (no `include` por ruta).
2. **Motor completo** en `src/`: palabras/semillas (ambas definiciones),
   `word_to_points`, dragón clásico unificado, rotaciones de 4 dragones y
   diagnóstico de teselado (conteo de vértices/aristas, heatmap, colisiones).
3. **Pruebas**: `test/runtests.jl` + target `make test`.
4. **Paletas en tres catálogos separados pero identificables** en `Themes.jl`:
   `SOLIDOS` (colores individuales), `MOSAICO` (4 tonos para los 4 dragones) y
   `GRADIENTES` (degradados). Sin alterar los colores resultantes (las imágenes de
   la galería no deben cambiar).
5. **Helpers de ploteo comunes** en `Plotting.jl` (`lienzo_base`, `marcar_origen!`).
6. **`terminal_ui.jl` se mueve a `src/TerminalUI.jl`** como submódulo del paquete.
7. **Fuente única y segura**: `const FUENTE = "Computer Modern"` (resuelta por GR
   sin depender de fuentes del sistema), sustituye a `"Palatino-Roman"` y
   `"DejaVu Serif"` que causaban el error "fuente no encontrada".
8. **`Makefile`** con targets para cada script + `install`, `test`, galería y `help`.

## Arquitectura objetivo

```
Curvas-de-dragon-ALTENCOA11-2026/
├── src/
│   ├── DragonCurve.jl      # módulo raíz: incluye y reexporta submódulos
│   ├── TerminalUI.jl       # (movido desde scripts/) UI de terminal
│   ├── Engine.jl           # motor: palabras, semillas, puntos, rotaciones, teselado
│   ├── Themes.jl           # SOLIDOS, MOSAICO, GRADIENTES, FUENTE, colisión, defaults
│   └── Plotting.jl         # lienzo_base(), marcar_origen!(), helpers comunes
├── scripts/                # solo CLI: parseo de args, modos, llamada al motor
│   ├── dragon_curve.jl
│   ├── folding_dragon_curve.jl
│   ├── seed_dragon_curve.jl
│   ├── four_dragons.jl
│   └── four_dragons_seed.jl
├── test/
│   └── runtests.jl
├── Makefile
├── Project.toml            # + [extras]/[targets] para Test
└── ...
```

## Desglose de tareas

- [x] **Task 1 — Andamiaje del paquete y motor (`Engine`) con pruebas.**
  `src/DragonCurve.jl`, `src/Engine.jl` (lógica de palabras), `Project.toml` con
  `uuid`/`version`/`[extras]`/`[targets]`, `test/runtests.jl`.
- [x] **Task 2 — Diagnóstico de teselado y rotaciones en `Engine`.**
  `ROTACIONES`, `generar_dragones`, canonicalización, `contar_vertices`,
  `contar_aristas`, `punto_medio_arista` + tests.
- [x] **Task 3 — Mover `terminal_ui.jl` a `src/TerminalUI.jl`.**
  Reexportar desde `DragonCurve`; actualizar los 5 scripts a `using DragonCurve`.
  Cuidar que `RAIZ` apunte a la raíz del repo desde la nueva ubicación.
- [x] **Task 4 — `Themes.jl` con fuente segura.**
  `SOLIDOS` (8, de `seed_dragon_curve.jl`), `MOSAICO` (7, hoy duplicadas en
  `four_dragons.jl` y `four_dragons_seed.jl`), `GRADIENTES` (8, de
  `dragon_curve.jl`), `FUENTE = "Computer Modern"`, `COLOR_COLISION(_HEAT)`,
  defaults de plot. Copiar los hex exactos.
- [x] **Task 5 — `Plotting.jl`.**
  `lienzo_base(; con_ejes, tam, ...)` y `marcar_origen!(p; con_ejes)`.
- [x] **Task 6 — Migrar `seed_dragon_curve.jl`** (solo CLI + llamada al paquete;
  usa `Themes.SOLIDOS`). Estandarizar guard `if abspath(PROGRAM_FILE) == @__FILE__`.
- [x] **Task 7 — Migrar `four_dragons_seed.jl` y `four_dragons.jl`**
  (usar `generar_dragones`, diagnóstico del motor, `Themes.MOSAICO`, `Plotting`).
  Verificar que semilla `D` en `four_dragons_seed.jl` reproduce `four_dragons.jl`.
- [x] **Task 8 — Migrar `dragon_curve.jl` y `folding_dragon_curve.jl`**
  (`Themes.GRADIENTES`, `Plotting`, motor; aplicar `FUENTE` y el guard estándar).
- [x] **Task 9 — `Makefile`** con targets por script + `install`/`test`/galería/`help`.
- [x] **Task 10 — Actualizar `README.md` y limpieza final.**
  Estructura del repo, uso con `make`, estándar de terminal (`using DragonCurve`),
  nota de la fuente. Verificar cero `include(.../terminal_ui.jl)` y cero
  `const PALETAS` en `scripts/`.

## Estado actual

**Refactorización completa.** Todas las tareas (1–10) están implementadas y
verificadas:

- Paquete `DragonCurve` en `src/` con 4 submódulos: `Engine` (motor puro),
  `TerminalUI` (UI de terminal), `Themes` (catálogos de color + fuente segura),
  `Plotting` (helpers de lienzo). `DragonCurve.jl` los incluye y reexporta.
- Los 5 scripts hacen `using DragonCurve`, sin lógica duplicada ni paletas
  locales; todos con el guard `if abspath(PROGRAM_FILE) == @__FILE__`.
- `scripts/terminal_ui.jl` eliminado (movido a `src/TerminalUI.jl`).
- `Makefile` con un target por script (`ARGS="..."`), más `install`, `test`,
  `galeria` y `help` (autogenerado). `make help` y `make test` verificados.
- `README.md` actualizado: estructura con `src/`, uso con `make`, estándar de
  terminal con `using DragonCurve` y nota de la fuente. Se quitó el enlace roto
  a `docs/Temas.md` (preexistente).

### Pruebas (136/136 en verde)

`make test` → `Test Summary: DragonCurve | 136 136`. Al correr la suite por
primera vez tras la refactorización, 4 pruebas fallaban por un **desajuste de
convención en `word_to_points`** (no un bug): el motor conserva la lógica original
de los scripts, que añade un paso inicial sin giro (`vcat(0.0, turns)`), de modo
que una palabra de N letras produce **N + 2 puntos** (N + 1 segmentos). Esa es la
convención con la que se generó la galería. Las pruebas de Task 1/2 esperaban por
error `N + 1` puntos; se corrigieron para reflejar la implementación real (y así
**no cambia ninguna imagen de la galería**). El test de conteo de aristas se
ajustó en consecuencia a `4 · ((2^4 − 1) + 1) = 64`.

### Verificación gráfica

Los 5 scripts generan imágenes sin el error de fuente (se probó cada uno,
incluido `four_dragons_seed.jl` con `-k`/`-x` y `folding_dragon_curve.jl`). Se
confirmó que la semilla `D` en `four_dragons_seed.jl` reproduce exactamente el
dragón clásico de `four_dragons.jl` (misma llamada a `generar_dragones("D", n)`).

### Checks de limpieza (Task 10)

- `grep terminal_ui scripts/` → 0 · `grep "const PALETAS" scripts/` → 0
- `using DragonCurve` en scripts → 5/5 · guard estándar → 5/5
- `Palatino`/`DejaVu` en código → solo en un comentario de `Themes.jl`.

- Julia 1.12.6; backend gráfico GR.
- Rama de trabajo: `27-rework,-con-make`.
- Archivos temporales de captura de salida (p. ej. `test_output.txt`) **no deben
  commitearse**; limpiarlos antes de cerrar la tarea.
