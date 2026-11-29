# ==============================================================================
# Plotting.jl — Helpers de ploteo comunes
# ==============================================================================
# Reúne la configuración de lienzo repetida en los scripts gráficos: el estilo
# «con / sin ejes» (zerolines, cuadrícula punteada, etiquetas Re/Im) con la
# FUENTE segura del paquete, y el marcado del origen.
#
# Depende de Plots y de Themes (para la fuente única `FUENTE`).
# ==============================================================================

module Plotting

using Plots
using ..Themes: FUENTE

export lienzo_base, marcar_origen!

"""
    lienzo_base(; con_ejes=true, tam=(1200, 1200), dpi=300,
                tam_guia=18, tam_tick=14, kwargs...) -> Plots.Plot

Crea un lienzo cuadrado con el estilo común del proyecto:

  - `con_ejes=true`  → `framestyle=:zerolines`, etiquetas `Re(z)`/`Im(z)`,
    cuadrícula punteada y ticks, todo con la fuente segura `FUENTE`.
  - `con_ejes=false` → `framestyle=:none`, sin ejes, etiquetas ni cuadrícula.

`tam` es el tamaño en píxeles (entero lado cuadrado o tupla `(ancho, alto)`).
Cualquier `kwargs` extra se reenvía a `plot` (p. ej. `legend`, `margin`).
"""
function lienzo_base(; con_ejes::Bool = true,
                       tam = (1200, 1200),
                       dpi::Int = 300,
                       tam_guia::Real = 18,
                       tam_tick::Real = 14,
                       kwargs...)
    size_px = tam isa Integer ? (tam, tam) : tam
    return plot(
        aspect_ratio = :equal,
        framestyle = con_ejes ? :zerolines : :none,
        xlabel = con_ejes ? "Re(z)" : "",
        ylabel = con_ejes ? "Im(z)" : "",
        fontfamily = FUENTE,
        guidefont = font(tam_guia, FUENTE, :black),
        tickfont = font(tam_tick, FUENTE, :black),
        ticklinewidth = con_ejes ? 2.0 : 0.0,
        grid = con_ejes,
        gridalpha = 0.25,
        gridstyle = :dash,
        gridlinewidth = 1.0,
        ticks = con_ejes,
        legend = false,
        size = size_px,
        dpi = dpi,
        background_color = :white;
        kwargs...
    )
end

"""
    marcar_origen!(p; con_ejes=true, markersize=5)

Dibuja un punto negro en el origen (0, 0) cuando `con_ejes` es `true`. Sin ejes
no se marca, para no ensuciar la figura. Devuelve `p`.
"""
function marcar_origen!(p; con_ejes::Bool = true, markersize::Int = 5)
    con_ejes && scatter!(p, [0], [0];
                         color = :black, markersize = markersize,
                         markerstrokewidth = 0, label = "")
    return p
end

end # module Plotting
