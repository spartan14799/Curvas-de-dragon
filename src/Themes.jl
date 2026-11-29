# ==============================================================================
# Themes.jl — Catálogos de color, fuente y valores por defecto de ploteo
# ==============================================================================
# Centraliza todo lo visual que antes estaba duplicado en los scripts, en tres
# catálogos separados e identificables (los hex son idénticos a los originales,
# así la galería no cambia):
#
#   SOLIDOS    — 8 colores individuales (de seed_dragon_curve.jl).
#   MOSAICO    — 7 paletas de 4 tonos para los 4 dragones (de four_dragons*.jl).
#   GRADIENTES — 8 degradados `cgrad`/símbolos (de dragon_curve.jl).
#
# Además:
#   FUENTE              — fuente única y segura, resuelta por GR sin depender de
#                         fuentes del sistema (sustituye a "Palatino-Roman" y
#                         "DejaVu Serif", que daban el error "fuente no encontrada").
#   COLOR_COLISION(_HEAT) — marcadores de colisión del diagnóstico de teselado.
#
# Este submódulo depende de Plots (por `cgrad`), igual que los scripts gráficos.
# ==============================================================================

module Themes

using Plots

export FUENTE,
       SOLIDOS, MOSAICO, GRADIENTES,
       COLOR_COLISION, COLOR_COLISION_HEAT,
       lineas_solidos, lineas_mosaico, lineas_gradientes

# ------------------------------------------------------------------------------
# Fuente única y segura
# ------------------------------------------------------------------------------
# "Computer Modern" la resuelve GR a su fuente matemática integrada, así que no
# depende de que el sistema tenga instalada ninguna familia concreta.
const FUENTE = "Computer Modern"

# ------------------------------------------------------------------------------
# SOLIDOS — colores individuales (seed_dragon_curve.jl)
# ------------------------------------------------------------------------------
# Cada entrada: id => (nombre, hex).
const SOLIDOS = Dict(
    1 => ("Azul Rey",               "#1d4ed8"),
    2 => ("Azul Noche / Oscuro",    "#0f172a"),
    3 => ("Azul Océano",            "#0284c7"),
    4 => ("Naranja Intenso",        "#ea580c"),
    5 => ("Naranja Ámbar / Dorado", "#d97706"),
    6 => ("Verde Teal / Turquesa",  "#0f766e"),
    7 => ("Índigo / Violeta",       "#4f46e5"),
    8 => ("Gris Pizarra",           "#334155"),
)

# ------------------------------------------------------------------------------
# MOSAICO — 4 tonos por paleta (four_dragons.jl / four_dragons_seed.jl)
# ------------------------------------------------------------------------------
# Cada entrada: id => (nombre, [4 hex]). Las paletas bicromáticas repiten
# [C1, C2, C1, C2] para alternar sobre los 4 dragones.
const MOSAICO = Dict(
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

# Colores de alto contraste para marcar colisiones en el diagnóstico de teselado.
const COLOR_COLISION      = "#dc2626"   # rojo intenso (sobre coloración por dragón)
const COLOR_COLISION_HEAT = "#00ff88"   # verde-lima (alto contraste sobre el heatmap)

# ------------------------------------------------------------------------------
# GRADIENTES — degradados de color (dragon_curve.jl)
# ------------------------------------------------------------------------------
# Cada entrada: id => (nombre, gradiente). El gradiente es un `ColorGradient`
# (vía `cgrad`) o un símbolo de paleta reconocido por Plots (p. ej. :turbo).
const GRADIENTES = Dict(
    1 => ("Gradiente Mágico (Viridis/Plasma)", cgrad([
            "#0d0887", "#46039f", "#7201a8", "#9e1795", "#bd3786",
            "#d8576b", "#ed7953", "#fb9f3a", "#fdca26", "#f0e821",
            "#b9de28", "#6ece58", "#29af7f", "#1fa187", "#1c7c93", "#2a5a8a"
        ], 256)),
    2 => ("Fuego e Incienso", cgrad(["#000000", "#7f0000", "#d7301f", "#ef6548", "#fdbb84", "#fff7ec"], 256)),
    3 => ("Océano Profundo", cgrad(["#020617", "#0f172a", "#1e3a8a", "#0284c7", "#38bdf8", "#a5f3fc"], 256)),
    4 => ("Neón Ciberpunk", cgrad(["#2e1065", "#7e22ce", "#c026d3", "#db2777", "#f43f5e", "#22d3ee"], 256)),
    5 => ("Bosque Esmeralda", cgrad(["#022c22", "#064e3b", "#047857", "#10b981", "#6ee7b7", "#a7f3d0"], 256)),
    6 => ("Arcoíris Turbo", :turbo),
    7 => ("Atardecer Ámbar", cgrad(["#31103f", "#621850", "#b83253", "#e66045", "#f89e47", "#fae368"], 256)),
    8 => ("Piedra Pizarra", cgrad(["#0f172a", "#1e293b", "#334155", "#475569", "#64748b", "#cbd5e1"], 256)),
)

# ------------------------------------------------------------------------------
# Helpers para listar los catálogos (ayuda y modo interactivo)
# ------------------------------------------------------------------------------
# Reciben la función `linea_catalogo` de TerminalUI como argumento para no
# acoplar este submódulo a la UI de terminal.

"Líneas del catálogo SOLIDOS (cada una con su cuadrito de color)."
lineas_solidos(linea_catalogo) =
    [linea_catalogo(k, SOLIDOS[k][1], [SOLIDOS[k][2]]) for k in sort(collect(keys(SOLIDOS)))]

"Líneas del catálogo MOSAICO (cada una con sus 4 cuadritos de color)."
lineas_mosaico(linea_catalogo) =
    [linea_catalogo(k, MOSAICO[k][1], MOSAICO[k][2]) for k in sort(collect(keys(MOSAICO)))]

"Líneas del catálogo GRADIENTES (sin cuadritos: son degradados continuos)."
lineas_gradientes(linea_catalogo) =
    [linea_catalogo(k, GRADIENTES[k][1], String[]) for k in sort(collect(keys(GRADIENTES)))]

end # module Themes
