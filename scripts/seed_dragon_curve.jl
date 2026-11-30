# ==============================================================================
# seed_dragon_curve.jl — Curva del dragón generada por una semilla
# ==============================================================================
# Genera la palabra del dragón a partir de una semilla S₀ (palabra en {D, U})
# con la definición por RECURRENCIA DIRECTA y dibuja la curva en el plano
# complejo:
#
#   S_{n+1} = S_n · S₀ · S̄_n^R
#
# donde S̄_n^R es la «opuesta inversa» de S_n (se lee al revés e intercambia
# D ↔ U; ver inverse_sequence en src/Engine.jl).
#
# El producto de plegado de Dekking (la otra definición) tiene ahora su propio
# script: scripts/folding_product.jl. Este script se limita a la recurrencia
# directa por semilla.
#
# La lógica (palabras, puntos) vive en el paquete DragonCurve (src/Engine.jl);
# aquí solo queda la CLI y el ploteo.
#
# Uso:     julia --project=. scripts/seed_dragon_curve.jl [OPCIONES]
# Ayuda:   julia --project=. scripts/seed_dragon_curve.jl --help
# Salida:  assets/seed-curves/
#          curva_dragon_<SEMILLA>_i<iter>_p<paleta>[_sinejes].png
# ==============================================================================

using Plots
using DragonCurve

gr()

# ==============================================================================
# CATÁLOGO DE COLORES (centralizado en Themes.SOLIDOS)
# ==============================================================================

const ALIAS = Dict(
    "--seed" => :seed,     "-s" => :seed,
    "--iter" => :iter,     "-i" => :iter,
    "--paleta" => :paleta, "-p" => :paleta,
    "--ejes" => :ejes,     "-e" => :ejes,
    "--grosor" => :grosor, "-g" => :grosor,
    "--label" => :label,   "-l" => :label,
    "--out" => :out,       "-o" => :out,
)

lineas_paletas() = lineas_solidos(linea_catalogo)

# ==============================================================================
# GENERACIÓN DE IMAGEN Y EXPORTACIÓN
# ==============================================================================

"""
    graficar_curva_unica_semilla(seed, iteraciones; id_paleta=1,
                                 con_ejes=true, grosor=3.0, archivo_salida="")

Genera la curva para la semilla dada por la recurrencia directa
`S_{n+1} = S_n · S₀ · S̄_n^R` y la guarda como PNG.
Devuelve la ruta del archivo.
"""
function graficar_curva_unica_semilla(
        seed::AbstractString,
        iteraciones::Int;
        id_paleta::Int = 1,
        con_ejes::Bool = true,
        grosor::Real = 3.0,
        con_label::Bool = true,
        archivo_salida::String = ""
    )
    t0 = time()

    id_valido = haskey(SOLIDOS, id_paleta) ? id_paleta : 1
    id_valido != id_paleta &&
        msg_aviso("El color $id_paleta no existe; se usa el color $id_valido.")
    nombre_color, color_elegido = SOLIDOS[id_valido]

    if isempty(archivo_salida)
        sufijo = con_ejes ? "" : "_sinejes"
        archivo_salida = ruta_assets("seed-curves",
            "curva_dragon_$(uppercase(seed))_i$(iteraciones)_p$(id_valido)$(sufijo).png")
    else
        mkpath(dirname(abspath(archivo_salida)))
    end

    seccion("Parámetros")
    parametros(
        "Definición"   => "Recurrencia directa: S_{n+1} = S_n · S₀ · S̄_n^R",
        "Semilla (S₀)" => uppercase(seed),
        "Iteraciones"  => iteraciones,
        "Color"        => "[$id_valido] $nombre_color ($color_elegido)",
        "Grosor"       => grosor,
        "Ejes"         => con_ejes ? "Sí" : "No",
        "Etiqueta"     => con_label ? "Sí" : "No",
        "Fuente"       => FUENTE,
    )

    seccion("Generación")
    paso(1, 3, "Generando la palabra del dragón")
    word = generate_word_direct(seed, iteraciones)
    msg_info("Longitud: $(length(word)) giros")
    msg_info("Palabra:  $(resumen_palabra(word))")

    paso(2, 3, "Convirtiendo la palabra en puntos del plano complejo")
    pts = word_to_points(word)
    xs = real.(pts)
    ys = imag.(pts)

    paso(3, 3, "Dibujando y guardando la imagen")
    p = lienzo_base(; con_ejes = con_ejes)
    plot!(p, xs, ys, color = color_elegido, linewidth = grosor)

    marcar_origen!(p; con_ejes = con_ejes, markersize = 4)

    # --- Etiqueta de la semilla (opcional; se oculta con --label false) ---
    # Se usa "S0" en texto plano en vez del subíndice Unicode "S₀" porque la
    # fuente integrada de GR no resuelve bien los subíndices y mostraba un
    # símbolo extraño tras la "S".
    if con_label
        min_x, max_x = minimum(xs), maximum(xs)
        min_y, max_y = minimum(ys), maximum(ys)

        mid_x = (min_x + max_x) / 2.0
        dy = max_y - min_y
        dy = dy == 0 ? 1.0 : dy

        # Margen vertical extra para el texto inferior
        ylims!(p, min_y - 0.12 * dy, max_y + 0.05 * dy)
        annotate!(p, mid_x, min_y - 0.06 * dy,
                  text("Semilla S0: $(uppercase(seed))", font(18, FUENTE, :black)))
    end

    savefig(p, archivo_salida)

    msg_resultado(archivo_salida; segundos = time() - t0)
    return archivo_salida
end

# ==============================================================================
# AYUDA
# ==============================================================================

function ayuda()
    mostrar_ayuda(
        titulo = "Curva del dragón por semilla",
        descripcion = "Palabra del dragón sobre {D, U} por recurrencia directa S_{n+1} = S_n · S₀ · S̄_n^R",
        uso = "julia --project=. scripts/seed_dragon_curve.jl [OPCIONES]",
        opciones = [
            ("-s, --seed <palabra>", "Semilla inicial S₀ en {D, U} (ej: UUDD, UDU, D) [defecto: UUDD]"),
            ("-i, --iter <int>",     "Número de iteraciones [defecto: 6]"),
            ("-p, --paleta <int>",   "ID de color, 1 a 8 [defecto: 1]"),
            ("-e, --ejes <bool>",    "Mostrar ejes y cuadrícula: true/false [defecto: true]"),
            ("-g, --grosor <float>", "Grosor de la línea [defecto: 3.0]"),
            ("-l, --label <bool>",   "Mostrar la etiqueta de la semilla en la figura: true/false [defecto: true]"),
            ("-o, --out <ruta>",     "Archivo de salida [defecto: assets/seed-curves/...]"),
            ("-h, --help",           "Muestra esta ayuda"),
        ],
        catalogos = ["Colores" => lineas_paletas()],
        ejemplos = [
            "julia --project=. scripts/seed_dragon_curve.jl",
            "julia --project=. scripts/seed_dragon_curve.jl -s UUDD -i 6 -p 4 -e true -g 3.5",
            "julia --project=. scripts/seed_dragon_curve.jl --seed UDU --iter 7 --paleta 2 --ejes false --label false",
            "julia --project=. scripts/seed_dragon_curve.jl UDU 7 2 false   # posicional",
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

    seed, iter, id_paleta, con_ejes, grosor, salida =
        "UUDD", 6, 1, true, 3.0, ""
    con_label = true

    banner("Curva del dragón por semilla")

    if isempty(ARGS)
        # MODO INTERACTIVO
        msg_info("Modo interactivo (usa --help para ver las opciones por terminal)")
        println()
        seed = leer_texto("Semilla S₀ en {D, U} (ej: UUDD, UDU, D)", seed)
        iter = a_entero(leer_texto("Número de iteraciones", string(iter)), "iteraciones")

        seccion("Definición formal de la curva")
        println("  ", linea_catalogo(1, "Recurrencia directa:  S_{n+1} = S_n · S₀ · S̄_n^R", String[]))
        println()

        seccion("Colores")
        foreach(l -> println("  ", l), lineas_paletas())
        println()
        id_paleta = a_entero(leer_texto("Color (1-8)", string(id_paleta)), "color")

        con_ejes = leer_si_no("¿Mostrar ejes y cuadrícula?")
        grosor = a_real(leer_texto("Grosor de la línea", string(grosor)), "grosor")
        con_label = leer_si_no("¿Mostrar la etiqueta de la semilla en la figura?")

    elseif any(a -> startswith(a, "-"), ARGS)
        # MODO BANDERAS
        v = parsear_banderas(ARGS, ALIAS)
        haskey(v, :seed)   && (seed = v[:seed])
        haskey(v, :iter)   && (iter = a_entero(v[:iter], "--iter"))
        haskey(v, :paleta) && (id_paleta = a_entero(v[:paleta], "--paleta"))
        haskey(v, :ejes)   && (con_ejes = parsear_bool(v[:ejes]))
        haskey(v, :grosor) && (grosor = a_real(v[:grosor], "--grosor"))
        haskey(v, :label)  && (con_label = parsear_bool(v[:label]))
        haskey(v, :out)    && (salida = v[:out])

    else
        # MODO POSICIONAL: <semilla> <iteraciones> [paleta] [ejes] [grosor] [label]
        length(ARGS) >= 1 && (seed = ARGS[1])
        length(ARGS) >= 2 && (iter = a_entero(ARGS[2], "iteraciones"))
        length(ARGS) >= 3 && (id_paleta = a_entero(ARGS[3], "paleta"))
        length(ARGS) >= 4 && (con_ejes = parsear_bool(ARGS[4]))
        length(ARGS) >= 5 && (grosor = a_real(ARGS[5], "grosor"))
        length(ARGS) >= 6 && (con_label = parsear_bool(ARGS[6]))
    end

    # --- Validaciones ---
    (isempty(seed) || !all(c -> c in ('D', 'U'), uppercase(seed))) &&
        salir_con_error("La semilla debe ser una palabra no vacía formada solo por D y U (recibido: '$seed').")
    iter < 1 && salir_con_error("Las iteraciones deben ser ≥ 1.")

    graficar_curva_unica_semilla(
        seed, iter;
        id_paleta = id_paleta,
        con_ejes = con_ejes,
        grosor = grosor,
        con_label = con_label,
        archivo_salida = salida
    )
end

# Ejecuta main() solo cuando el archivo se invoca como script principal.
if abspath(PROGRAM_FILE) == @__FILE__
    main()
end
