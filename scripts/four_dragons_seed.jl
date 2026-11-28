# ==============================================================================
# four_dragons_seed.jl — Teselado del plano con 4 dragones a partir de una semilla
# ==============================================================================
# Genera 4 copias de un dragón rotadas por 1, i, -1, -i alrededor del origen
# (como four_dragons.jl), pero la curva base se construye desde una SEMILLA
# arbitraria en {D, U}, reutilizando la lógica de seed_dragon_curve.jl:
#   Método 1 (Recurrencia directa):  S_{n+1} = S_n · S₁ · S̄_n^R
#   Método 2 (Producto de plegado):  intercala S_n y S̄_n^R con cada letra de S₁
#
# Herramientas de diagnóstico de teselado:
#   -x / --colisiones : marca vértices repetidos y aristas superpuestas.
#   -k / --heatmap    : colorea cada arista por nº de pasadas (anula --paleta).
#
# Uso:     julia --project=. scripts/four_dragons_seed.jl [OPCIONES]
# Ayuda:   julia --project=. scripts/four_dragons_seed.jl --help
# Salida:  assets/four-dragons-seed/
#          mosaico_4dragones_seed_<SEMILLA>_i<iter>_m<metodo>[_heatmap|_p<paleta>][_colisiones][_sinejes].png
# ==============================================================================

using Plots

include(joinpath(@__DIR__, "terminal_ui.jl"))
using .TerminalUI

gr()

# ==============================================================================
# CATÁLOGO DE PALETAS
# ==============================================================================
# Paletas de 4 tonos (una por cada dragón rotado). Para las paletas de 2 colores
# se alternan los tonos [C1, C2, C1, C2] sobre los 4 dragones.

const PALETAS = Dict(
    1 => ("Monocromática Azul Profundo (4 tonos)",
          ["#0a1128", "#1c2541", "#2a3d66", "#475b87"]),
    2 => ("Ocean Teal / Azul-Verdoso (4 tonos)",
          ["#0f172a", "#133e4b", "#1e555c", "#2a7272"]),
    3 => ("Azul e Índigo Profundo (4 tonos)",
          ["#0f172a", "#1e1b4b", "#2e1065", "#3730a3"]),
    4 => ("Azul Pizarra y Neutros (4 tonos)",
          ["#0f172a", "#1e293b", "#334155", "#475569"]),
    5 => ("Bicromática Azul y Naranja Intenso (2 colores)",
          ["#1d4ed8", "#ea580c", "#1d4ed8", "#ea580c"]),
    6 => ("Bicromática Azul Marino y Ámbar Suave (2 colores)",
          ["#1e3a8a", "#d97706", "#1e3a8a", "#d97706"]),
    7 => ("Cuadricromática Azul y Naranja (4 colores)",
          ["#1d4ed8", "#ea580c", "#0284c7", "#f59e0b"]),
)

# Color de alto contraste para marcar colisiones cuando el heatmap está activo.
const COLOR_COLISION        = "#dc2626"   # rojo intenso (sobre coloración por dragón)
const COLOR_COLISION_HEAT   = "#00ff88"   # verde-lima (alto contraste sobre el heatmap)

const ALIAS = Dict(
    "--seed" => :seed,         "-s" => :seed,
    "--iter" => :iter,         "-i" => :iter,
    "--metodo" => :metodo,     "-m" => :metodo,
    "--colisiones" => :colisiones, "-x" => :colisiones,
    "--heatmap" => :heatmap,   "-k" => :heatmap,
    "--paleta" => :paleta,     "-p" => :paleta,
    "--ejes" => :ejes,         "-e" => :ejes,
    "--grosor" => :grosor,     "-g" => :grosor,
    "--out" => :out,           "-o" => :out,
)

lineas_paletas() = [linea_catalogo(k, PALETAS[k][1], PALETAS[k][2])
                    for k in sort(collect(keys(PALETAS)))]

# ==============================================================================
# AYUDA
# ==============================================================================

function ayuda()
    mostrar_ayuda(
        titulo = "Teselado del plano: 4 dragones por semilla",
        descripcion = "4 dragones (1, i, -1, -i) desde una semilla en {D, U}, con diagnóstico de teselado",
        uso = "julia --project=. scripts/four_dragons_seed.jl [OPCIONES]",
        opciones = [
            ("-s, --seed <palabra>",   "Semilla inicial en {D, U} (ej: D, UUDD, UDU) [defecto: D]"),
            ("-i, --iter <int>",       "Número de iteraciones [defecto: 6]"),
            ("-m, --metodo <int>",     "Definición: 1 (directa) o 2 (plegado) [defecto: 1]"),
            ("-x, --colisiones <bool>", "Marcar colisiones/autointersecciones: true/false [defecto: false]"),
            ("-k, --heatmap <bool>",   "Colorear por nº de pasadas; anula --paleta: true/false [defecto: false]"),
            ("-p, --paleta <int>",     "ID de paleta, 1 a 7 (ignorada con --heatmap) [defecto: 1]"),
            ("-e, --ejes <bool>",      "Mostrar ejes y cuadrícula: true/false [defecto: true]"),
            ("-g, --grosor <float>",   "Grosor de la línea [defecto: 5.0]"),
            ("-o, --out <ruta>",       "Archivo de salida [defecto: assets/four-dragons-seed/...]"),
            ("-h, --help",             "Muestra esta ayuda"),
        ],
        catalogos = ["Paletas de color" => lineas_paletas()],
        ejemplos = [
            "julia --project=. scripts/four_dragons_seed.jl",
            "julia --project=. scripts/four_dragons_seed.jl -s D -i 6 -m 1 -p 7",
            "julia --project=. scripts/four_dragons_seed.jl -s UUDD -i 6 -m 2 -x true",
            "julia --project=. scripts/four_dragons_seed.jl -s UDU -i 7 -k true",
            "julia --project=. scripts/four_dragons_seed.jl D 6 1 7 true 5.0   # modo posicional",
        ],
    )
end

# ==============================================================================
# PUNTO DE ENTRADA
# ==============================================================================

function main()
    if pide_ayuda(ARGS)
        ayuda()
        return
    end

    banner("Teselado del plano: 4 dragones por semilla")
    msg_info("Esqueleto inicial (Task 1): generación y graficado pendientes.")
end

main()
