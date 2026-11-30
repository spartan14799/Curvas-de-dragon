# ==============================================================================
# Engine.jl — Motor de la curva del dragón
# ==============================================================================
# Lógica pura (sin ploteo ni UI) para construir la palabra del dragón a partir
# de una semilla, convertirla en puntos del plano complejo, generar el mosaico
# de 4 dragones rotados y diagnosticar el teselado (conteo de vértices/aristas).
#
# Dos definiciones equivalentes de la palabra:
#   Método 1 (Recurrencia directa):  Sₙ₊₁ = Sₙ · S₁ · S̄ₙᴿ
#   Método 2 (Producto de plegado):  intercala Sₙ y S̄ₙᴿ con cada letra de S₁
#
# Este submódulo no depende de Plots ni de TerminalUI: es el núcleo reutilizable
# del paquete y el objetivo principal de las pruebas de `test/runtests.jl`.
# ==============================================================================

module Engine

export inverse_sequence,
       generate_word_direct, folding_product, generate_word_folding,
       folding_power, folding_product_sequence,
       classic_dragon_word, generar_palabra,
       word_to_points, resumen_palabra,
       ROTACIONES, generar_dragones, generar_dragones_producto,
       canonizar_vertice, canonizar_arista, punto_medio_arista,
       contar_vertices, contar_aristas

# ------------------------------------------------------------------------------
# Transformación de secuencias {D, U}
# ------------------------------------------------------------------------------

"""
    inverse_sequence(s)

Invierte la palabra (la lee al revés) e intercambia `D` ↔ `U`. Corresponde a
`S̄ᴿ` en la recurrencia del dragón. La entrada se normaliza a mayúsculas.
"""
function inverse_sequence(s::AbstractString)
    trans = Dict('D' => 'U', 'U' => 'D')
    return String([trans[c] for c in reverse(uppercase(s))])
end

# ------------------------------------------------------------------------------
# Definición 1: recurrencia directa  Sₙ₊₁ = Sₙ · S₁ · S̄ₙᴿ
# ------------------------------------------------------------------------------

"""
    generate_word_direct(seed, iterations)

Construye la palabra del dragón con la recurrencia directa a partir de la
semilla `S₁`. `iterations` es el número de iteraciones (≥ 1); con `iterations = 1`
devuelve la semilla tal cual (en mayúsculas).
"""
function generate_word_direct(seed::AbstractString, iterations::Int)
    s1 = uppercase(seed)
    sn = s1
    for _ in 2:iterations
        sn_bar = inverse_sequence(sn)
        sn = sn * s1 * sn_bar
    end
    return sn
end

# ------------------------------------------------------------------------------
# Definición 2: producto de plegado (intercalado por caracteres)
# ------------------------------------------------------------------------------

"""
    folding_product(s, t)

Producto de plegado entre `s` y `t`: intercala bloques `s` y `s̄` (la inversa de
`s`) separados por cada letra de `t`, empezando y terminando por un bloque.
"""
function folding_product(s::AbstractString, t::AbstractString)
    s_upper = uppercase(s)
    t_upper = uppercase(t)
    s_bar = inverse_sequence(s_upper)
    len_t = length(t_upper)
    chars_t = collect(t_upper)

    buf = IOBuffer()
    for i in 1:len_t
        block = isodd(i) ? s_upper : s_bar
        print(buf, block)
        print(buf, chars_t[i])
    end
    print(buf, isodd(len_t + 1) ? s_upper : s_bar)

    return String(take!(buf))
end

"""
    generate_word_folding(seed, iterations)

Construye la palabra del dragón aplicando repetidamente el producto de plegado
de la palabra actual con la semilla.
"""
function generate_word_folding(seed::AbstractString, iterations::Int)
    word = uppercase(seed)
    for _ in 2:iterations
        word = folding_product(word, uppercase(seed))
    end
    return word
end

# ------------------------------------------------------------------------------
# Separación de conceptos: POTENCIA de plegado  vs  PRODUCTO de curvas distintas
# ------------------------------------------------------------------------------
# Hasta aquí, `generate_word_folding(seed, n)` confunde dos ideas: usa la MISMA
# semilla como factor en cada paso, de modo que la «potencia de plegado» y la
# «semilla generadora» son lo mismo. Las dos funciones siguientes las separan,
# siguiendo la definición de Dekking (producto de plegado S * T, asociativo):
#
#   - folding_power(S, n)              → Sⁿ* = S * S * … * S   (n factores iguales)
#   - folding_product_sequence([S₁…])  → S₁ * S₂ * … * Sₙ      (factores distintos)
#
# Con ambas, la potencia de plegado (cuántos factores) deja de estar atada a la
# semilla (qué factores), y el usuario puede combinar curvas arbitrarias.

"""
    folding_power(seed, n)

`n`-ésima **potencia de plegado** de la semilla: `S^{*n} = S * S * … * S`
(`n` factores iguales), con el producto de plegado de Dekking asociado por la
izquierda. `n = 1` devuelve la semilla (en mayúsculas); `n ≥ 1`.

A diferencia de `generate_word_folding`, el nombre y el parámetro `n` dejan
explícito que aquí `n` es la *potencia* (número de factores), separada del
contenido de la semilla. Para la semilla `S` ambas coinciden numéricamente,
pero `folding_power` es la pieza que se combina con `folding_product_sequence`.
"""
function folding_power(seed::AbstractString, n::Int)
    n < 1 && throw(ArgumentError("La potencia de plegado n debe ser ≥ 1 (recibido $n)."))
    s = uppercase(seed)
    word = s
    for _ in 2:n
        word = folding_product(word, s)
    end
    return word
end

"""
    folding_product_sequence(secuencias)

**Producto de plegado** de varias curvas posiblemente **distintas**:
`S₁ * S₂ * … * Sₙ`, asociado por la izquierda
(`(((S₁ * S₂) * S₃) * …) * Sₙ`). Por la asociatividad del producto de Dekking,
el agrupamiento no cambia el resultado.

`secuencias` es un iterable de palabras en `{D, U}` (se normalizan a mayúsculas).
Debe contener al menos una; con una sola, devuelve esa palabra tal cual.
"""
function folding_product_sequence(secuencias)
    palabras = [uppercase(s) for s in secuencias]
    isempty(palabras) &&
        throw(ArgumentError("Se requiere al menos una secuencia para el producto de plegado."))
    word = palabras[1]
    for k in 2:length(palabras)
        word = folding_product(word, palabras[k])
    end
    return word
end

# ------------------------------------------------------------------------------
# Dragón clásico y selector de método
# ------------------------------------------------------------------------------

"""
    classic_dragon_word(iterations)

Palabra del dragón clásico de Heighway: equivale a usar la semilla `"D"` con la
recurrencia directa.
"""
classic_dragon_word(iterations::Int) = generate_word_direct("D", iterations)

"""
    generar_palabra(seed, iterations; metodo=1)

Selector: `metodo = 1` usa la recurrencia directa, `metodo = 2` el producto de
plegado. Devuelve la palabra en mayúsculas.
"""
function generar_palabra(seed::AbstractString, iterations::Int; metodo::Int = 1)
    return metodo == 1 ? generate_word_direct(seed, iterations) :
                         generate_word_folding(seed, iterations)
end

# ------------------------------------------------------------------------------
# De la palabra a puntos del plano complejo
# ------------------------------------------------------------------------------

"""
    word_to_points(word)

Convierte la palabra en una poligonal del plano complejo: cada `D` gira +90°,
cada `U` gira −90°, y cada paso avanza una unidad. Empieza en `0 + 0im` y
devuelve `length(word) + 1` puntos.
"""
function word_to_points(word::AbstractString)
    turns = [c == 'D' ? π/2 : -π/2 for c in uppercase(word)]
    all_turns = vcat(0.0, turns)

    points = ComplexF64[0.0 + 0.0im]
    current_angle = 0.0

    for α in all_turns
        current_angle += α
        push!(points, last(points) + cis(current_angle))
    end
    return points
end

"""
    resumen_palabra(w; max=64)

Versión corta de una palabra larga para no inundar la terminal: muestra solo
los primeros `max` caracteres y cuántos quedan.
"""
resumen_palabra(w::AbstractString; max::Int = 64) =
    length(w) <= max ? w : string(first(w, max), "… (+", length(w) - max, " más)")

# ------------------------------------------------------------------------------
# Mosaico de 4 dragones (rotaciones 1, i, -1, -i)
# ------------------------------------------------------------------------------

"Las 4 rotaciones del mosaico: 1, i, -1, -i."
const ROTACIONES = ComplexF64[1.0 + 0.0im, 0.0 + 1.0im, -1.0 + 0.0im, 0.0 - 1.0im]

"""
    generar_dragones(seed, iteraciones; metodo=1) -> (word, pts_base, dragones)

Genera la palabra (según `metodo`), la convierte en la curva base `pts_base`
(vector de `ComplexF64`) y devuelve `dragones`: las 4 curvas rotadas por
`ROTACIONES`.
"""
function generar_dragones(seed::AbstractString, iteraciones::Int; metodo::Int = 1)
    word = generar_palabra(seed, iteraciones; metodo = metodo)
    pts_base = word_to_points(word)
    dragones = [pts_base .* rot for rot in ROTACIONES]
    return word, pts_base, dragones
end

"""
    generar_dragones_producto(secuencias) -> (word, pts_base, dragones)

Variante de `generar_dragones` para el **producto de plegado de curvas
distintas**: construye la palabra `S₁ * S₂ * … * Sₙ` con
`folding_product_sequence`, la convierte en la curva base `pts_base` y devuelve
las 4 copias rotadas por `ROTACIONES` (1, i, -1, -i), listas para diagnosticar
si teselan el plano con `contar_vertices` / `contar_aristas`.
"""
function generar_dragones_producto(secuencias)
    word = folding_product_sequence(secuencias)
    pts_base = word_to_points(word)
    dragones = [pts_base .* rot for rot in ROTACIONES]
    return word, pts_base, dragones
end

# ------------------------------------------------------------------------------
# Diagnóstico de teselado: canonicalización a la retícula entera
# ------------------------------------------------------------------------------
# Las curvas son poligonales sobre la retícula entera (cada paso avanza una
# unidad). Para detectar colisiones y contar pasadas se canonicalizan vértices
# y aristas a coordenadas enteras, evitando el ruido numérico de cis().

"Vértice del plano complejo → par de enteros (redondeo a la retícula)."
canonizar_vertice(z::Complex)::Tuple{Int,Int} =
    (round(Int, real(z)), round(Int, imag(z)))

"""
    canonizar_arista(a, b)

Arista (par de vértices) → par ORDENADO de vértices enteros, de modo que ida y
vuelta sobre el mismo tramo se cuenten como la misma arista.
"""
function canonizar_arista(a::Complex, b::Complex)
    va = canonizar_vertice(a)
    vb = canonizar_vertice(b)
    return va <= vb ? (va, vb) : (vb, va)
end

"Punto medio (en coordenadas de ploteo) de una arista canónica."
function punto_medio_arista(e)
    (va, vb) = e
    return ((va[1] + vb[1]) / 2, (va[2] + vb[2]) / 2)
end

"""
    contar_vertices(dragones) -> Dict{Tuple{Int,Int},Int}

Cuenta cuántas veces el conjunto de los 4 dragones visita cada vértice entero.
Los extremos compartidos entre segmentos de una misma curva se cuentan una sola
vez por curva.
"""
function contar_vertices(dragones)
    conteo = Dict{Tuple{Int,Int},Int}()
    for pts in dragones
        vistos = Set{Tuple{Int,Int}}()
        for z in pts
            v = canonizar_vertice(z)
            if !(v in vistos)
                push!(vistos, v)
                conteo[v] = get(conteo, v, 0) + 1
            end
        end
    end
    return conteo
end

"""
    contar_aristas(dragones) -> Dict{Tuple,Int}

Cuenta cuántas veces el conjunto de los 4 dragones recorre cada arista unitaria
de la retícula (clave: par ordenado de vértices enteros).
"""
function contar_aristas(dragones)
    conteo = Dict{Tuple{Tuple{Int,Int},Tuple{Int,Int}},Int}()
    for pts in dragones
        for i in 1:(length(pts) - 1)
            e = canonizar_arista(pts[i], pts[i + 1])
            conteo[e] = get(conteo, e, 0) + 1
        end
    end
    return conteo
end

end # module Engine
