# ==============================================================================
# folding_product.jl — Producto de plegado de Dekking: S₁ * S₂ * … * Sₙ
# ==============================================================================
# Separa dos conceptos que antes estaban unidos (la semilla era la potencia):
#   - SEMILLA / FACTOR  : cada curva en {D, U} que el usuario escribe.
#   - POTENCIA DE PLEGADO: cuántas veces se auto-multiplica una curva (S^{*p}).
#
# El usuario escribe n curvas DISTINTAS (separadas por coma) y, opcionalmente,
# una potencia por curva con `^`:
#
#     -c "D^3, UUDD, UDU^2"   →   (D^{*3}) * (UUDD) * (UDU^{*2})
#
# Cada factor se eleva a su potencia de plegado con `folding_power` y luego se
# combina con el producto de plegado `folding_product_sequence` (asociativo,
# definición de Dekking). El resultado es una única palabra en {D, U}.
#
# Con --teselado true se dibujan además las 4 copias rotadas por 1, i, -1, -i
# (como four_dragons) para ver si el producto tesela el plano, con diagnóstico
# opcional de colisiones (--colisiones).
#
# El motor (producto de plegado, potencias, rotaciones, conteo de vértices y
# aristas) vive en el paquete DragonCurve (src/Engine.jl); aquí queda la CLI,
# el ploteo y la presentación.
#
# Uso:     julia --project=. scripts/folding_product.jl [OPCIONES]
# Ayuda:   julia --project=. scripts/folding_product.jl --help
# Salida:  assets/folding-product/
#          producto_plegado_<FACTORES>[_teselado][_p<paleta>][_colisiones][_sinejes].png
# ==============================================================================

using Plots
using DragonCurve

gr()

# ==============================================================================
# CATÁLOGOS DE COLOR
# ==============================================================================
# SOLIDOS  → para la curva producto única (un solo color).
# MOSAICO  → 4 tonos, uno por copia rotada, para el teselado.

const ALIAS = Dict(
    "--curvas" => :curvas,         "-c" => :curvas,
    "--teselado" => :teselado,     "-t" => :teselado,
    "--colisiones" => :colisiones, "-x" => :colisiones,
    "--paleta" => :paleta,         "-p" => :paleta,
    "--ejes" => :ejes,             "-e" => :ejes,
    "--grosor" => :grosor,         "-g" => :grosor,
    "--label" => :label,           "-l" => :label,
    "--out" => :out,               "-o" => :out,
)

lineas_solidas()  = lineas_solidos(linea_catalogo)
lineas_mosaicos() = lineas_mosaico(linea_catalogo)

# ==============================================================================
# PARSEO DE FACTORES:  "D^3, UUDD, UDU^2"  →  [("D",3), ("UUDD",1), ("UDU",2)]
# ==============================================================================

"""
    parsear_factores(texto) -> Vector{Tuple{String,Int}}

Interpreta la lista de factores del producto de plegado. Los factores se
separan por coma; cada uno es una palabra en {D, U} con una potencia opcional
tras `^` (por defecto 1). Valida los símbolos y las potencias, terminando el
script con un mensaje claro ante cualquier entrada inválida.
"""
function parsear_factores(texto::AbstractString)
    piezas = [strip(p) for p in split(texto, ",") if !isempty(strip(p))]
    isempty(piezas) &&
        salir_con_error("Debes indicar al menos una curva (ej: \"D\", \"D^3, UUDD\").")

    factores = Tuple{String,Int}[]
    for pieza in piezas
        partes = split(pieza, "^")
        length(partes) > 2 &&
            salir_con_error("Factor inválido '$pieza': usa a lo sumo un '^' (ej: UDU^2).")

        curva = uppercase(strip(partes[1]))
        (isempty(curva) || !all(c -> c in ('D', 'U'), curva)) &&
            salir_con_error("La curva '$(partes[1])' debe ser no vacía y formada solo por D y U.")

        potencia = 1
        if length(partes) == 2
            potencia = a_entero(strip(partes[2]), "potencia de '$curva'")
            potencia < 1 && salir_con_error("La potencia de '$curva' debe ser ≥ 1 (recibido $potencia).")
        end
        push!(factores, (curva, potencia))
    end
    return factores
end

"Representación legible de un factor: `UDU` o `UDU^2` (potencia 1 se omite)."
mostrar_factor((curva, potencia)::Tuple{String,Int}) =
    potencia == 1 ? curva : "$curva^$potencia"

"Etiqueta compacta de todos los factores unidos por `*` (para parámetros/figura)."
etiqueta_factores(factores) = join(mostrar_factor.(factores), " * ")

"Segmento del nombre de archivo: factores unidos por `x`, potencias con `p`."
function slug_factores(factores)
    partes = String[]
    for (curva, potencia) in factores
        push!(partes, potencia == 1 ? curva : "$(curva)p$(potencia)")
    end
    return join(partes, "x")
end

# ==============================================================================
# MARCADO DE COLISIONES (--colisiones) — mismo criterio que four_dragons_seed
# ==============================================================================

"""
    marcar_colisiones!(p, dragones; color=COLOR_COLISION) -> (n_vertices, n_aristas)

Marca sobre `p` los vértices visitados ≥2 veces y los puntos medios de las
aristas recorridas ≥2 veces por el conjunto de los 4 dragones. El conteo lo
hace el motor. Devuelve cuántos vértices y aristas se marcaron.
"""
function marcar_colisiones!(p, dragones; color = COLOR_COLISION)
    cv = contar_vertices(dragones)
    ce = contar_aristas(dragones)

    vert = [v for (v, c) in cv if c >= 2]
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
# CONSTRUCCIÓN DE LA PALABRA DEL PRODUCTO
# ==============================================================================

"""
    palabra_producto(factores) -> (word, secuencias)

Eleva cada factor `(curva, potencia)` a su potencia de plegado con
`folding_power` y devuelve tanto la palabra resultante del producto
`S₁ * S₂ * … * Sₙ` (`folding_product_sequence`) como la lista `secuencias` de
palabras ya elevadas (útil para informar su longitud).
"""
function palabra_producto(factores)
    secuencias = [folding_power(curva, potencia) for (curva, potencia) in factores]
    word = folding_product_sequence(secuencias)
    return word, secuencias
end

# ==============================================================================
# GRAFICACIÓN
# ==============================================================================

"""
    graficar_producto(factores; teselado=false, id_paleta=1, con_ejes=true,
                      grosor=4.0, colisiones=false, archivo_salida="")

Calcula la palabra del producto de plegado de los factores dados y la dibuja.
  - `teselado=false`: dibuja solo la curva producto (color de `SOLIDOS`).
  - `teselado=true` : dibuja las 4 copias rotadas (1, i, -1, -i) con `MOSAICO`
    y, si `colisiones=true`, marca vértices/aristas repetidos.
Guarda el PNG y devuelve la ruta del archivo.
"""
function graficar_producto(
        factores::Vector{Tuple{String,Int}};
        teselado::Bool = false,
        id_paleta::Int = 1,
        con_ejes::Bool = true,
        grosor::Real = 4.0,
        colisiones::Bool = false,
        con_label::Bool = true,
        archivo_salida::String = ""
    )
    t0 = time()

    catalogo = teselado ? MOSAICO : SOLIDOS
    id_valido = haskey(catalogo, id_paleta) ? id_paleta : 1
    id_valido != id_paleta &&
        msg_aviso("La paleta/color $id_paleta no existe; se usa $id_valido.")
    nombre_paleta, color_elegido = catalogo[id_valido]

    if isempty(archivo_salida)
        seg_tes = teselado ? "_teselado" : ""
        seg_col = (teselado && colisiones) ? "_colisiones" : ""
        seg_ejes = con_ejes ? "" : "_sinejes"
        nombre = "producto_plegado_$(slug_factores(factores))$(seg_tes)_p$(id_valido)$(seg_col)$(seg_ejes).png"
        archivo_salida = ruta_assets("folding-product", nombre)
    else
        mkpath(dirname(abspath(archivo_salida)))
    end

    seccion("Parámetros")
    parametros(
        "Producto"    => etiqueta_factores(factores),
        "Nº factores" => length(factores),
        "Modo"        => teselado ? "Teselado (4 copias)" : "Curva producto",
        (teselado ? "Paleta" : "Color") => "[$id_valido] $nombre_paleta",
        "Colisiones"  => teselado ? (colisiones ? "Sí" : "No") : "(solo en teselado)",
        "Ejes"        => con_ejes ? "Sí" : "No",
        "Etiqueta"    => teselado ? "(solo en curva única)" : (con_label ? "Sí" : "No"),
        "Grosor"      => grosor,
    )

    seccion("Generación")
    paso(1, 3, "Calculando el producto de plegado S₁ * … * Sₙ")
    word, secuencias = palabra_producto(factores)
    for (fac, sec) in zip(factores, secuencias)
        msg_info("Factor $(mostrar_factor(fac)): $(length(sec)) giros tras la potencia")
    end
    msg_info("Palabra del producto: $(length(word)) giros")
    msg_info("Palabra: $(resumen_palabra(word))")

    if teselado
        paso(2, 3, "Trazando las 4 rotaciones (1, i, -1, -i)")
        pts_base = word_to_points(word)
        dragones = [pts_base .* rot for rot in ROTACIONES]

        p = lienzo_base(; con_ejes = con_ejes)
        for (k, pts_rot) in enumerate(dragones)
            plot!(p, real.(pts_rot), imag.(pts_rot),
                  color = color_elegido[k], linewidth = grosor)
        end

        if colisiones
            n_vert, n_aristas = marcar_colisiones!(p, dragones)
            msg_info("Colisiones: $n_vert vértices repetidos, $n_aristas aristas superpuestas.")
            if n_vert == 0 && n_aristas == 0
                msg_ok("Sin colisiones: las 4 copias teselan limpio este tramo.")
            end
        end

        marcar_origen!(p; con_ejes = con_ejes)
    else
        paso(2, 3, "Convirtiendo la palabra en puntos del plano complejo")
        pts = word_to_points(word)
        xs, ys = real.(pts), imag.(pts)

        p = lienzo_base(; con_ejes = con_ejes)
        plot!(p, xs, ys; color = color_elegido, linewidth = grosor)
        marcar_origen!(p; con_ejes = con_ejes, markersize = 4)

        # Etiqueta del producto bajo la figura (opcional; se oculta con --label false).
        if con_label
            min_x, max_x = minimum(xs), maximum(xs)
            min_y, max_y = minimum(ys), maximum(ys)
            mid_x = (min_x + max_x) / 2.0
            dy = max_y - min_y
            dy = dy == 0 ? 1.0 : dy
            ylims!(p, min_y - 0.12 * dy, max_y + 0.05 * dy)
            annotate!(p, mid_x, min_y - 0.06 * dy,
                      text(etiqueta_factores(factores), font(16, FUENTE, :black)))
        end
    end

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
        titulo = "Producto de plegado de Dekking: S₁ * S₂ * … * Sₙ",
        descripcion = "Combina n curvas distintas en {D, U} (con potencia de plegado opcional) y las tesela",
        uso = "julia --project=. scripts/folding_product.jl [OPCIONES]",
        opciones = [
            ("-c, --curvas <lista>",  "Curvas separadas por coma, potencia opcional con ^ (ej: \"D^3, UUDD, UDU^2\") [defecto: D, UUDD]"),
            ("-t, --teselado <bool>", "Dibujar las 4 copias rotadas (1, i, -1, -i): true/false [defecto: false]"),
            ("-x, --colisiones <bool>", "Marcar colisiones (solo con --teselado): true/false [defecto: false]"),
            ("-p, --paleta <int>",    "Color (curva) 1-8 o paleta (teselado) 1-7 [defecto: 1]"),
            ("-e, --ejes <bool>",     "Mostrar ejes y cuadrícula: true/false [defecto: true]"),
            ("-g, --grosor <float>",  "Grosor de la línea [defecto: 4.0]"),
            ("-l, --label <bool>",    "Mostrar la etiqueta del producto (solo curva única): true/false [defecto: true]"),
            ("-o, --out <ruta>",      "Archivo de salida [defecto: assets/folding-product/...]"),
            ("-h, --help",            "Muestra esta ayuda"),
        ],
        catalogos = [
            "Colores (curva única)" => lineas_solidas(),
            "Paletas (teselado)"    => lineas_mosaicos(),
        ],
        ejemplos = [
            "julia --project=. scripts/folding_product.jl",
            "julia --project=. scripts/folding_product.jl -c \"D, UUDD, UDU\"",
            "julia --project=. scripts/folding_product.jl -c \"D^3, UUDD\" -p 4",
            "julia --project=. scripts/folding_product.jl -c \"D^3, UUDD\" -p 4 -l false",
            "julia --project=. scripts/folding_product.jl -c \"D, UUDD\" -t true -x true -p 7",
            "# posicional: <curvas> [teselado] [paleta] [ejes] [grosor] [colisiones]",
            "julia --project=. scripts/folding_product.jl \"D,UDU\" true 7 true 4.0 true",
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

    curvas_texto = "D, UUDD"
    teselado, colisiones, id_paleta, con_ejes, grosor, salida =
        false, false, 1, true, 4.0, ""
    con_label = true

    banner("Producto de plegado de Dekking")

    if isempty(ARGS)
        # MODO INTERACTIVO
        msg_info("Modo interactivo (usa --help para ver las opciones por terminal)")
        println()
        msg_info("Escribe n curvas en {D, U} separadas por coma.")
        msg_info("Potencia de plegado opcional con ^  (ej: D^3, UUDD, UDU^2).")
        println()
        curvas_texto = leer_texto("Curvas (S₁, S₂, …, Sₙ)", curvas_texto)

        teselado = leer_si_no("¿Mostrar las 4 copias que teselan el plano?"; defecto = false)

        if teselado
            colisiones = leer_si_no("¿Marcar colisiones / autointersecciones?"; defecto = false)
            seccion("Paletas de color (teselado)")
            foreach(l -> println("  ", l), lineas_mosaicos())
            println()
            id_paleta = a_entero(leer_texto("Paleta (1-7)", string(id_paleta)), "paleta")
        else
            seccion("Colores (curva única)")
            foreach(l -> println("  ", l), lineas_solidas())
            println()
            id_paleta = a_entero(leer_texto("Color (1-8)", string(id_paleta)), "color")
            con_label = leer_si_no("¿Mostrar la etiqueta del producto en la figura?")
        end

        con_ejes = leer_si_no("¿Mostrar ejes y cuadrícula?")
        grosor = a_real(leer_texto("Grosor de la línea", string(grosor)), "grosor")

    elseif any(a -> startswith(a, "-"), ARGS)
        # MODO BANDERAS
        v = parsear_banderas(ARGS, ALIAS)
        haskey(v, :curvas)     && (curvas_texto = v[:curvas])
        haskey(v, :teselado)   && (teselado = parsear_bool(v[:teselado]))
        haskey(v, :colisiones) && (colisiones = parsear_bool(v[:colisiones]))
        haskey(v, :paleta)     && (id_paleta = a_entero(v[:paleta], "--paleta"))
        haskey(v, :ejes)       && (con_ejes = parsear_bool(v[:ejes]))
        haskey(v, :grosor)     && (grosor = a_real(v[:grosor], "--grosor"))
        haskey(v, :label)      && (con_label = parsear_bool(v[:label]))
        haskey(v, :out)        && (salida = v[:out])

    else
        # MODO POSICIONAL: <curvas> [teselado] [paleta] [ejes] [grosor] [colisiones] [label]
        length(ARGS) >= 1 && (curvas_texto = ARGS[1])
        length(ARGS) >= 2 && (teselado = parsear_bool(ARGS[2]))
        length(ARGS) >= 3 && (id_paleta = a_entero(ARGS[3], "paleta"))
        length(ARGS) >= 4 && (con_ejes = parsear_bool(ARGS[4]))
        length(ARGS) >= 5 && (grosor = a_real(ARGS[5], "grosor"))
        length(ARGS) >= 6 && (colisiones = parsear_bool(ARGS[6]))
        length(ARGS) >= 7 && (con_label = parsear_bool(ARGS[7]))
    end

    # --- Validación de factores (devuelve [(curva, potencia), …]) ---
    factores = parsear_factores(curvas_texto)

    if colisiones && !teselado
        msg_aviso("--colisiones solo aplica con --teselado; se ignora.")
        colisiones = false
    end

    graficar_producto(
        factores;
        teselado = teselado,
        id_paleta = id_paleta,
        con_ejes = con_ejes,
        grosor = grosor,
        colisiones = colisiones,
        con_label = con_label,
        archivo_salida = salida
    )
end

# Ejecuta main() solo cuando el archivo se invoca como script principal.
if abspath(PROGRAM_FILE) == @__FILE__
    main()
end
