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
#   (Themes, Plotting y TerminalUI se añaden en tareas posteriores.)
# ==============================================================================

module DragonCurve

include("Engine.jl")
using .Engine
# Reexporta la API pública del motor (mismos nombres que se usaban en los scripts).
for n in names(Engine)
    n === :Engine && continue
    @eval export $n
end

end # module DragonCurve
