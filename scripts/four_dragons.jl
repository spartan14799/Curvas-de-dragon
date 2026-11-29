# ==============================================================================
# four_dragons.jl — Teselado del plano con 4 dragones
# ==============================================================================
# Dibuja el dragón clásico (Heighway) rotado por 1, i, -1, -i alrededor del
# origen para obtener el mosaico de 4 dragones.
#
# La lógica (palabra clásica, puntos, rotaciones) vive en el paquete DragonCurve
# (src/Engine.jl); aquí solo queda la CLI y el ploteo.
#
# Uso:     julia --project=. scripts/four_dragons.jl [OPCIONES]
# Ayuda:   julia --project=. scripts/four_dragons.jl --help
# Salida:  assets/four-dragons/mosaico_4dragones_i<iter>_p<paleta>[_sinejes].png
# ==============================================================================

using Plots
using DragonCurve

gr()

# ==============================================================================
# CATÁLOGO DE PALETAS (centralizado en Themes.MOSAICO)
# ==============================================================================

const ALIAS = Dict(
    "--iter" => :iter,     "-i" => :iter,
    "--ejes" => :ejes,     "-e" => :ejes,
    "--paleta" => :paleta, "-p" => :paleta,
    "--grosor" => :grosor, "-g" => :grosor,
    "--out" => :out,       "-o" => :out,
)

lineas_paletas() = lineas_mosaico(linea_catalogo)

# ==============================================================================
# GRAFICACIÓN DEL MOSAICO
# ==============================================================================

"""
    graficar_4_dragones(iteraciones; con_ejes=true, id_paleta=1, archivo_salida="", grosor=5.0)

Genera el mosaico con la paleta elegida y lo guarda como PNG.
Devuelve la ruta del archivo.
"""
function graficar_4_dragones(
        iteraciones::Int;
        con_ejes::Bool = true,
        id_paleta::Int = 1,
        archivo_salida::String = "",
        grosor::Real = 5.0
    )
    t0 = time()

    id_valido = haskey(MOSAICO, id_paleta) ? id_paleta : 1
    id_valido != id_paleta &&
        msg_aviso("La paleta $id_paleta no existe; se usa la paleta $id_valido.")
    nombre_paleta, colores_elegidos = MOSAICO[id_valido]

    if isempty(archivo_salida)
        sufijo = con_ejes ? "" : "_sinejes"
        archivo_salida = ruta_assets("four-dragons",
            "mosaico_4dragones_i$(iteraciones)_p$(id_valido)$(sufijo).png")
    else
        mkpath(dirname(abspath(archivo_salida)))
    end

    seccion("Parámetros")
    parametros(
        "Iteraciones" => iteraciones,
        "Paleta"      => "[$id_valido] $nombre_paleta",
        "Ejes"        => con_ejes ? "Sí" : "No",
        "Grosor"      => grosor,
    )

    seccion("Generación")
    paso(1, 3, "Generando la palabra del dragón")
    word, pts_base, dragones = generar_dragones("D", iteraciones; metodo = 1)
    msg_info("Longitud de la palabra: $(length(word)) giros")

    paso(2, 3, "Trazando las 4 rotaciones (1, i, -1, -i)")
    p = lienzo_base(; con_ejes = con_ejes)
    for (k, pts_rot) in enumerate(dragones)
        plot!(p, real.(pts_rot), imag.(pts_rot),
              color = colores_elegidos[k], linewidth = grosor)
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
        titulo = "Teselado del plano: mosaico de 4 dragones",
        descripcion = "Dragón de Heighway rotado por 1, i, -1, -i",
        uso = "julia --project=. scripts/four_dragons.jl [OPCIONES]",
        opciones = [
            ("-i, --iter <int>",    "Número de iteraciones [defecto: 6]"),
            ("-e, --ejes <bool>",   "Mostrar ejes y cuadrícula: true/false [defecto: true]"),
            ("-p, --paleta <int>",  "ID de paleta, 1 a 7 [defecto: 1]"),
            ("-g, --grosor <float>", "Grosor de la línea [defecto: 5.0]"),
            ("-o, --out <ruta>",    "Archivo de salida [defecto: assets/four-dragons/...]"),
            ("-h, --help",          "Muestra esta ayuda"),
        ],
        catalogos = ["Paletas de color" => lineas_paletas()],
        ejemplos = [
            "julia --project=. scripts/four_dragons.jl",
            "julia --project=. scripts/four_dragons.jl -i 8 -e false -p 7",
            "julia --project=. scripts/four_dragons.jl 8 false 7   # modo posicional",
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

    iter, con_ejes, id_paleta, grosor, salida = 6, true, 1, 5.0, ""

    banner("Teselado del plano: mosaico de 4 dragones")

    if isempty(ARGS)
        # MODO INTERACTIVO
        msg_info("Modo interactivo (usa --help para ver las opciones por terminal)")
        println()
        iter = a_entero(leer_texto("Número de iteraciones (ej: 8)", string(iter)), "iteraciones")
        con_ejes = leer_si_no("¿Mostrar ejes y cuadrícula?")
        seccion("Paletas de color")
        foreach(l -> println("  ", l), lineas_paletas())
        println()
        id_paleta = a_entero(leer_texto("Paleta (1-7)", string(id_paleta)), "paleta")

    elseif any(a -> startswith(a, "-"), ARGS)
        # MODO BANDERAS
        v = parsear_banderas(ARGS, ALIAS)
        haskey(v, :iter)   && (iter = a_entero(v[:iter], "--iter"))
        haskey(v, :ejes)   && (con_ejes = parsear_bool(v[:ejes]))
        haskey(v, :paleta) && (id_paleta = a_entero(v[:paleta], "--paleta"))
        haskey(v, :grosor) && (grosor = a_real(v[:grosor], "--grosor"))
        haskey(v, :out)    && (salida = v[:out])

    else
        # MODO POSICIONAL: <iteraciones> [ejes] [paleta]
        iter = a_entero(ARGS[1], "iteraciones")
        length(ARGS) >= 2 && (con_ejes = parsear_bool(ARGS[2]))
        length(ARGS) >= 3 && (id_paleta = a_entero(ARGS[3], "paleta"))
    end

    iter < 1 && salir_con_error("Las iteraciones deben ser ≥ 1.")

    graficar_4_dragones(iter; con_ejes = con_ejes, id_paleta = id_paleta,
                        grosor = grosor, archivo_salida = salida)
end

# Ejecuta main() solo cuando el archivo se invoca como script principal.
if abspath(PROGRAM_FILE) == @__FILE__
    main()
end
