# ==============================================================================
# four_dragons_seed.jl — Teselado del plano con 4 dragones a partir de una semilla
# ==============================================================================
# Genera 4 copias de un dragón rotadas por 1, i, -1, -i alrededor del origen
# (como four_dragons.jl), pero la curva base se construye desde una SEMILLA
# arbitraria en {D, U}:
#   Método 1 (Recurrencia directa):  S_{n+1} = S_n · S₁ · S̄_n^R
#   Método 2 (Producto de plegado):  intercala S_n y S̄_n^R con cada letra de S₁
#
# El motor (palabras, rotaciones, conteo de vértices/aristas) vive en el paquete
# DragonCurve (src/Engine.jl); aquí queda la CLI, el ploteo y la presentación
# del diagnóstico (marcado de colisiones y heatmap).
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
using DragonCurve

gr()

# ==============================================================================
# CATÁLOGO DE PALETAS (centralizado en Themes.MOSAICO)
# ==============================================================================
# Paletas de 4 tonos (una por cada dragón rotado). Para las paletas de 2 colores
# se alternan los tonos [C1, C2, C1, C2] sobre los 4 dragones.
# Los colores de colisión (COLOR_COLISION / COLOR_COLISION_HEAT) también vienen
# de Themes.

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

lineas_paletas() = lineas_mosaico(linea_catalogo)

# ==============================================================================
# MARCADO DE COLISIONES (--colisiones)
# ==============================================================================

"""
    marcar_colisiones!(p, dragones; color=COLOR_COLISION) -> (n_vertices, n_aristas)

Marca sobre el gráfico `p` los puntos de colisión del conjunto de los 4 dragones:
  - Vértices visitados ≥2 veces (autointersecciones y puntos compartidos).
  - Punto medio de cada arista unitaria recorrida ≥2 veces (tramos superpuestos).

El conteo lo hace el motor (`contar_vertices`, `contar_aristas`,
`punto_medio_arista`). Devuelve cuántos vértices y cuántas aristas se marcaron.
"""
function marcar_colisiones!(p, dragones; color = COLOR_COLISION)
    cv = contar_vertices(dragones)
    ce = contar_aristas(dragones)

    # Vértices repetidos (conteo ≥ 2).
    vert = [v for (v, c) in cv if c >= 2]
    # Aristas superpuestas (conteo ≥ 2): se marcan en su punto medio.
    aristas = [punto_medio_arista(e) for (e, c) in ce if c >= 2]

    if !isempty(vert)
        scatter!(p, [v[1] for v in vert], [v[2] for v in vert];
                 color = color, markersize = 6, markerstrokewidth = 0,
                 markershape = :circle, label = "")
    end
    if !isempty(aristas)
        scatter!(p, [a[1] for a in aristas], [a[2] for a in aristas];
                 color = color, markersize = 5, markerstrokewidth = 0,
                 markershape = :diamond, label = "")
    end

    return (length(vert), length(aristas))
end

# ==============================================================================
# MAPA DE CALOR POR Nº DE PASADAS (--heatmap)
# ==============================================================================

# Color del gradiente tipo "mapa de calor" para un nivel de conteo `c`
# dentro del rango 1..`cmax`. A mayor conteo, color más intenso/cálido.
function color_heatmap(c::Int, cmax::Int)
    cmax <= 1 && return cgrad(:thermal)[1.0]
    t = (c - 1) / (cmax - 1)          # 0 (una pasada) .. 1 (máximo de pasadas)
    return cgrad(:thermal)[t]
end

"""
    graficar_heatmap!(p, dragones; grosor=5.0) -> cmax

Dibuja las aristas de los 4 dragones coloreadas por nº de pasadas (mapa de
calor). Agrupa las aristas por su conteo y traza una sola serie por nivel
(eficiente), con `NaN` separando segmentos. Devuelve el conteo máximo `cmax`.
"""
function graficar_heatmap!(p, dragones; grosor = 5.0)
    ce = contar_aristas(dragones)
    isempty(ce) && return 0
    cmax = maximum(values(ce))

    # Agrupa las aristas por nivel de conteo.
    niveles = Dict{Int,Vector{Tuple{Tuple{Int,Int},Tuple{Int,Int}}}}()
    for (e, c) in ce
        push!(get!(niveles, c, eltype(values(niveles))()), e)
    end

    # Dibuja los niveles de menor a mayor para que los tramos más transitados
    # (color más intenso) queden por encima.
    for c in sort(collect(keys(niveles)))
        aristas = niveles[c]
        xs = Float64[]
        ys = Float64[]
        for (va, vb) in aristas
            push!(xs, va[1], vb[1], NaN)
            push!(ys, va[2], vb[2], NaN)
        end
        plot!(p, xs, ys;
              color = color_heatmap(c, cmax), linewidth = grosor,
              label = "", colorbar = false)
    end

    # Barra de color de referencia (nº de pasadas) mediante una serie-guía
    # invisible con marker_z sobre el rango real de conteos. Solo tiene sentido
    # cuando hay más de un nivel (cmax ≥ 2); con cmax = 1 la curva tesela limpio
    # (todas las aristas se recorren una sola vez) y la barra sería degenerada.
    if cmax >= 2
        scatter!(p, [NaN], [NaN];
                 marker_z = [1], clims = (1, cmax),
                 markersize = 0, markerstrokewidth = 0,
                 color = cgrad(:thermal), colorbar = true,
                 colorbar_title = "Nº de pasadas", label = "")
    end

    return cmax
end

# ==============================================================================
# CONSTRUCCIÓN DEL NOMBRE DE SALIDA
# ==============================================================================
# Patrón corto + sufijos:
#   mosaico_4dragones_seed_<SEMILLA>_i<iter>_m<metodo>[_heatmap|_p<paleta>][_colisiones][_sinejes].png
# Con heatmap activo el segmento de paleta se sustituye por "_heatmap".

function nombre_salida(seed, iteraciones, metodo, id_paleta, con_ejes, colisiones, heatmap)
    color_seg = heatmap ? "heatmap" : "p$(id_paleta)"
    sufijo_col = colisiones ? "_colisiones" : ""
    sufijo_ejes = con_ejes ? "" : "_sinejes"
    return "mosaico_4dragones_seed_$(uppercase(seed))_i$(iteraciones)_m$(metodo)_$(color_seg)$(sufijo_col)$(sufijo_ejes).png"
end

# ==============================================================================
# GRAFICACIÓN DEL MOSAICO
# ==============================================================================

"""
    graficar_4_dragones_seed(seed, iteraciones; metodo=1, id_paleta=1,
        con_ejes=true, grosor=5.0, colisiones=false, heatmap=false,
        archivo_salida="")

Genera el mosaico de 4 dragones (1, i, -1, -i) a partir de la semilla dada y lo
guarda como PNG. Devuelve la ruta del archivo.

- `heatmap=true` colorea por nº de pasadas y anula la paleta.
- `colisiones=true` marca vértices/aristas repetidos.
"""
function graficar_4_dragones_seed(
        seed::AbstractString,
        iteraciones::Int;
        metodo::Int = 1,
        id_paleta::Int = 1,
        con_ejes::Bool = true,
        grosor::Real = 5.0,
        colisiones::Bool = false,
        heatmap::Bool = false,
        archivo_salida::String = ""
    )
    t0 = time()

    id_valido = haskey(MOSAICO, id_paleta) ? id_paleta : 1
    (!heatmap && id_valido != id_paleta) &&
        msg_aviso("La paleta $id_paleta no existe; se usa la paleta $id_valido.")
    nombre_paleta, colores_elegidos = MOSAICO[id_valido]

    nombre_metodo = metodo == 1 ? "Recurrencia directa" : "Producto de plegado"

    if isempty(archivo_salida)
        archivo_salida = ruta_assets("four-dragons-seed",
            nombre_salida(seed, iteraciones, metodo, id_valido, con_ejes, colisiones, heatmap))
    else
        mkpath(dirname(abspath(archivo_salida)))
    end

    seccion("Parámetros")
    parametros(
        "Semilla (S₁)" => uppercase(seed),
        "Iteraciones"  => iteraciones,
        "Método"       => "[$metodo] $nombre_metodo",
        "Paleta"       => heatmap ? "(anulada por heatmap)" : "[$id_valido] $nombre_paleta",
        "Colisiones"   => colisiones ? "Sí" : "No",
        "Heatmap"      => heatmap ? "Sí" : "No",
        "Ejes"         => con_ejes ? "Sí" : "No",
        "Grosor"       => grosor,
    )

    seccion("Generación")
    paso(1, 3, "Generando la palabra del dragón (semilla $(uppercase(seed)))")
    word, pts_base, dragones = generar_dragones(seed, iteraciones; metodo = metodo)
    msg_info("Longitud de la palabra: $(length(word)) giros")
    msg_info("Palabra: $(resumen_palabra(word))")

    paso(2, 3, "Trazando las 4 rotaciones (1, i, -1, -i)")
    p = lienzo_base(; con_ejes = con_ejes)

    if heatmap
        # Ruta de coloración por nº de pasadas (anula la paleta).
        cmax = graficar_heatmap!(p, dragones; grosor = grosor)
        msg_info("Heatmap: nº máximo de pasadas por una misma arista = $cmax")
    else
        # Ruta de coloración por dragón (paleta).
        for (k, pts_rot) in enumerate(dragones)
            plot!(p, real.(pts_rot), imag.(pts_rot),
                  color = colores_elegidos[k], linewidth = grosor)
        end
    end

    # Marcado de colisiones. Color de alto contraste si hay heatmap.
    if colisiones
        color_marca = heatmap ? COLOR_COLISION_HEAT : COLOR_COLISION
        n_vert, n_aristas = marcar_colisiones!(p, dragones; color = color_marca)
        msg_info("Colisiones marcadas: $n_vert vértices repetidos, $n_aristas aristas superpuestas.")
    end

    marcar_origen!(p; con_ejes = con_ejes)

    paso(3, 3, "Guardando la imagen")
    savefig(p, archivo_salida)

    msg_resultado(archivo_salida; segundos = time() - t0)
    return archivo_salida
end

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
            "# posicional: <semilla> [iter] [metodo] [paleta] [ejes] [grosor] [colisiones] [heatmap]",
            "julia --project=. scripts/four_dragons_seed.jl DD 4 1 7 true 5.0 true false",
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

    seed, iter, metodo, id_paleta = "D", 6, 1, 1
    colisiones, heatmap, con_ejes, grosor, salida = false, false, true, 5.0, ""

    banner("Teselado del plano: 4 dragones por semilla")

    if isempty(ARGS)
        # MODO INTERACTIVO
        msg_info("Modo interactivo (usa --help para ver las opciones por terminal)")
        println()
        seed = leer_texto("Semilla en {D, U} (ej: D, UUDD, UDU)", seed)
        iter = a_entero(leer_texto("Número de iteraciones", string(iter)), "iteraciones")

        seccion("Definición formal de la curva")
        println("  ", linea_catalogo(1, "Recurrencia directa:  S_{n+1} = S_n · S₁ · S̄_n^R", String[]))
        println("  ", linea_catalogo(2, "Producto de plegado:  intercala S_n y S̄_n^R con cada letra de S₁", String[]))
        println()
        metodo = a_entero(leer_texto("Método (1/2)", string(metodo)), "método")

        colisiones = leer_si_no("¿Marcar colisiones / autointersecciones?"; defecto = false)
        heatmap = leer_si_no("¿Colorear por nº de pasadas (heatmap)? Anula la paleta"; defecto = false)

        # La paleta solo se pregunta cuando el heatmap no la anula.
        if heatmap
            msg_info("Heatmap activo: la paleta se omite (coloración por nº de pasadas).")
        else
            seccion("Paletas de color")
            foreach(l -> println("  ", l), lineas_paletas())
            println()
            id_paleta = a_entero(leer_texto("Paleta (1-7)", string(id_paleta)), "paleta")
        end

        con_ejes = leer_si_no("¿Mostrar ejes y cuadrícula?")
        grosor = a_real(leer_texto("Grosor de la línea", string(grosor)), "grosor")

    elseif any(a -> startswith(a, "-"), ARGS)
        # MODO BANDERAS
        v = parsear_banderas(ARGS, ALIAS)
        haskey(v, :seed)       && (seed = v[:seed])
        haskey(v, :iter)       && (iter = a_entero(v[:iter], "--iter"))
        haskey(v, :metodo)     && (metodo = a_entero(v[:metodo], "--metodo"))
        haskey(v, :colisiones) && (colisiones = parsear_bool(v[:colisiones]))
        haskey(v, :heatmap)    && (heatmap = parsear_bool(v[:heatmap]))
        haskey(v, :paleta)     && (id_paleta = a_entero(v[:paleta], "--paleta"))
        haskey(v, :ejes)       && (con_ejes = parsear_bool(v[:ejes]))
        haskey(v, :grosor)     && (grosor = a_real(v[:grosor], "--grosor"))
        haskey(v, :out)        && (salida = v[:out])

    else
        # MODO POSICIONAL: <semilla> [iter] [metodo] [paleta] [ejes] [grosor] [colisiones] [heatmap]
        length(ARGS) >= 1 && (seed = ARGS[1])
        length(ARGS) >= 2 && (iter = a_entero(ARGS[2], "iteraciones"))
        length(ARGS) >= 3 && (metodo = a_entero(ARGS[3], "método"))
        length(ARGS) >= 4 && (id_paleta = a_entero(ARGS[4], "paleta"))
        length(ARGS) >= 5 && (con_ejes = parsear_bool(ARGS[5]))
        length(ARGS) >= 6 && (grosor = a_real(ARGS[6], "grosor"))
        length(ARGS) >= 7 && (colisiones = parsear_bool(ARGS[7]))
        length(ARGS) >= 8 && (heatmap = parsear_bool(ARGS[8]))
    end

    # --- Validaciones ---
    (isempty(seed) || !all(c -> c in ('D', 'U'), uppercase(seed))) &&
        salir_con_error("La semilla debe ser una palabra no vacía formada solo por D y U (recibido: '$seed').")
    iter < 1 && salir_con_error("Las iteraciones deben ser ≥ 1.")
    metodo in (1, 2) || salir_con_error("El método debe ser 1 (directa) o 2 (plegado).")

    # Heatmap anula la paleta (aviso si se pasó -p explícitamente junto con -k).
    if heatmap && any(a -> a in ("-p", "--paleta"), ARGS)
        msg_aviso("--heatmap activo: se ignora la paleta (--paleta).")
    end

    graficar_4_dragones_seed(
        seed, iter;
        metodo = metodo,
        id_paleta = id_paleta,
        con_ejes = con_ejes,
        grosor = grosor,
        colisiones = colisiones,
        heatmap = heatmap,
        archivo_salida = salida
    )
end

# Ejecuta main() solo cuando el archivo se invoca como script principal
# (no cuando se hace `include` desde otro archivo, p. ej. pruebas).
if abspath(PROGRAM_FILE) == @__FILE__
    main()
end
