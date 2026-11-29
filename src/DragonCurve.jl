# ==============================================================================
# DragonCurve.jl — Módulo raíz del paquete
# ==============================================================================
# Reúne la lógica común del proyecto «Curvas del Dragón» para que los scripts de
# `scripts/` no repitan código. Los scripts hacen `using DragonCurve` y acceden
# al motor, los catálogos de color/fuente, los helpers de ploteo y la UI de
# terminal desde un único lugar.
#
# Submódulos:
#   Engine      — lógica pura: palabras, semillas, puntos, rotaciones, teselado.
#   TerminalUI  — estándar de terminal (banner, secciones, ayuda, catálogos).
#   Themes      — catálogos de color (SOLIDOS, MOSAICO, GRADIENTES), FUENTE.
#   Plotting    — helpers de ploteo (lienzo_base, marcar_origen!).
# ==============================================================================

module DragonCurve

# --- Motor y UI de terminal: sin dependencias externas ---
include("Engine.jl")
include("TerminalUI.jl")

# --- Catálogos y ploteo: dependen de Plots (Themes antes que Plotting) ---
include("Themes.jl")
include("Plotting.jl")

using .Engine
using .TerminalUI
using .Themes
using .Plotting

# Reexporta la API pública de cada submódulo (mismos nombres que usan los scripts).
for M in (Engine, TerminalUI, Themes, Plotting)
    for n in names(M)
        n === nameof(M) && continue
        @eval export $n
    end
end

# Los submódulos quedan accesibles como DragonCurve.Engine, DragonCurve.Themes, …
export Engine, TerminalUI, Themes, Plotting

end # module DragonCurve
