# ==============================================================================
# runtests.jl — Pruebas del paquete DragonCurve
# ==============================================================================
# Se ejecutan con:  julia --project=. -e 'using Pkg; Pkg.test()'
# o con el target:   make test
# ==============================================================================

using Test
using DragonCurve

@testset "DragonCurve" begin

    # --------------------------------------------------------------------------
    @testset "inverse_sequence" begin
        # Invierte y cambia D ↔ U.
        @test inverse_sequence("D") == "U"
        @test inverse_sequence("U") == "D"
        @test inverse_sequence("DDU") == "DUU"   # reverse("DDU")="UDD" → "DUU"
        @test inverse_sequence("DU") == "DU"      # reverse("DU")="UD" → "DU"
        # Normaliza a mayúsculas.
        @test inverse_sequence("du") == "DU"
        # Involución: aplicarla dos veces devuelve la palabra original.
        for w in ("D", "UUDD", "UDU", "DDUUD")
            @test inverse_sequence(inverse_sequence(w)) == uppercase(w)
        end
    end

    # --------------------------------------------------------------------------
    @testset "generate_word_direct" begin
        # iteraciones = 1 devuelve la semilla (en mayúsculas).
        @test generate_word_direct("UUDD", 1) == "UUDD"
        @test generate_word_direct("d", 1) == "D"

        # Semilla "D": dragón clásico. S2 = S1·D·S̄1ᴿ = "D"·"D"·"U" = "DDU".
        @test generate_word_direct("D", 2) == "DDU"
        # S3 = S2·D·S̄2ᴿ, con S̄2ᴿ = inverse("DDU") = "DUU"  → "DDU"·"D"·"DUU".
        @test generate_word_direct("D", 3) == "DDUDDUU"

        # Longitud del dragón clásico: 2^n − 1 giros tras n iteraciones.
        for n in 1:12
            @test length(generate_word_direct("D", n)) == 2^n - 1
        end
    end

    # --------------------------------------------------------------------------
    @testset "classic_dragon_word" begin
        # classic_dragon_word ≡ generate_word_direct("D", n).
        for n in 1:10
            @test classic_dragon_word(n) == generate_word_direct("D", n)
        end
    end

    # --------------------------------------------------------------------------
    @testset "folding_product y generate_word_folding" begin
        # Para la semilla "D", ambas definiciones coinciden (dragón clásico).
        for n in 1:8
            @test generate_word_folding("D", n) == generate_word_direct("D", n)
        end
        # iteraciones = 1 devuelve la semilla.
        @test generate_word_folding("UUDD", 1) == "UUDD"
    end

    # --------------------------------------------------------------------------
    @testset "folding_power (potencia de plegado)" begin
        # n = 1 devuelve la semilla (en mayúsculas).
        @test folding_power("UUDD", 1) == "UUDD"
        @test folding_power("d", 1) == "D"
        # Potencia ≥ 1 obligatoria.
        @test_throws ArgumentError folding_power("D", 0)
        # Coincide con generate_word_folding (misma semilla usada como factor).
        for n in 1:6, s in ("D", "UUDD", "UDU", "DDUUD")
            @test folding_power(s, n) == generate_word_folding(s, n)
        end
        # Longitud: potencia p de una semilla de L símbolos da (L+1)^p − 1.
        for p in 1:5, L_seed in ("D", "UUDD", "UDU")
            L = length(L_seed)
            @test length(folding_power(L_seed, p)) == (L + 1)^p - 1
        end
    end

    # --------------------------------------------------------------------------
    @testset "folding_product_sequence (producto de curvas distintas)" begin
        # Una sola secuencia devuelve esa palabra (en mayúsculas).
        @test folding_product_sequence(["UDU"]) == "UDU"
        @test folding_product_sequence(["d"]) == "D"
        # Vacío es un error.
        @test_throws ArgumentError folding_product_sequence(String[])
        # Dos factores ≡ folding_product directo.
        @test folding_product_sequence(["D", "UUDD"]) == folding_product("D", "UUDD")
        # Asociatividad del producto de Dekking: el agrupamiento no importa.
        A, B, C = "D", "UUDD", "UDU"
        @test folding_product_sequence([A, B, C]) ==
              folding_product(folding_product(A, B), C) ==
              folding_product(A, folding_product(B, C))
        # Longitud del producto S₁*…*Sₙ: ∏(|Sᵢ|+1) − 1.
        for facs in (["D", "UUDD"], ["D", "UUDD", "UDU"], ["DU", "DDU", "U"])
            esperado = prod(length(s) + 1 for s in facs) - 1
            @test length(folding_product_sequence(facs)) == esperado
        end
    end

    # --------------------------------------------------------------------------
    @testset "generar_palabra (selector de método)" begin
        @test generar_palabra("UUDD", 4; metodo = 1) == generate_word_direct("UUDD", 4)
        @test generar_palabra("UUDD", 4; metodo = 2) == generate_word_folding("UUDD", 4)
    end

    # --------------------------------------------------------------------------
    @testset "word_to_points" begin
        # La curva arranca en el origen. El primer segmento es el "paso inicial"
        # (sin giro) y luego cada letra añade un giro, de modo que una palabra de
        # N letras produce N + 2 puntos (N + 1 segmentos). Esta es la convención
        # con la que se generaron las imágenes de la galería.
        for w in ("D", "DDU", "UUDD")
            pts = word_to_points(w)
            @test length(pts) == length(w) + 2
            @test pts[1] == 0.0 + 0.0im
        end
        # Cada paso avanza exactamente una unidad (|Δ| = 1).
        pts = word_to_points(generate_word_direct("D", 6))
        for i in 1:(length(pts) - 1)
            @test isapprox(abs(pts[i + 1] - pts[i]), 1.0; atol = 1e-9)
        end
    end

    # --------------------------------------------------------------------------
    @testset "resumen_palabra" begin
        @test resumen_palabra("DDU") == "DDU"
        corto = resumen_palabra("D"^100; max = 10)
        @test startswith(corto, "D"^10)
        @test occursin("+90", corto)   # 100 − 10 = 90 restantes
    end

    # --------------------------------------------------------------------------
    @testset "generar_dragones (mosaico)" begin
        word, pts_base, dragones = generar_dragones("D", 5; metodo = 1)
        @test length(dragones) == 4
        @test word == classic_dragon_word(5)
        @test pts_base == word_to_points(word)
        # Cada dragón es la base rotada por 1, i, -1, -i.
        for (k, rot) in enumerate(DragonCurve.Engine.ROTACIONES)
            @test dragones[k] == pts_base .* rot
        end
    end

    # --------------------------------------------------------------------------
    @testset "generar_dragones_producto (mosaico del producto)" begin
        secuencias = ["D", "UUDD"]
        word, pts_base, dragones = generar_dragones_producto(secuencias)
        @test length(dragones) == 4
        @test word == folding_product_sequence(secuencias)
        @test pts_base == word_to_points(word)
        for (k, rot) in enumerate(DragonCurve.Engine.ROTACIONES)
            @test dragones[k] == pts_base .* rot
        end
    end

    # --------------------------------------------------------------------------
    @testset "canonicalización" begin
        @test canonizar_vertice(0.0 + 0.0im) == (0, 0)
        @test canonizar_vertice(1.0000001 - 0.9999999im) == (1, -1)
        # La arista es simétrica: ida y vuelta dan la misma clave canónica.
        a = 0.0 + 0.0im
        b = 1.0 + 0.0im
        @test canonizar_arista(a, b) == canonizar_arista(b, a)
        @test punto_medio_arista(((0, 0), (2, 0))) == (1.0, 0.0)
    end

    # --------------------------------------------------------------------------
    @testset "conteo de vértices y aristas" begin
        _, _, dragones = generar_dragones("D", 4)

        cv = contar_vertices(dragones)
        ce = contar_aristas(dragones)

        # Hay conteos registrados y ninguno es menor que 1.
        @test !isempty(cv)
        @test !isempty(ce)
        @test minimum(values(cv)) >= 1
        @test minimum(values(ce)) >= 1

        # El origen es compartido por los 4 dragones (todos empiezan en 0).
        @test cv[(0, 0)] == 4

        # Nº total de aristas recorridas (con multiplicidad). Cada dragón tiene
        # length(word) + 1 aristas (= length(pts) − 1, con length(pts) = len+2);
        # para la semilla "D" con 4 iteraciones: 4 · ((2^4 − 1) + 1) = 64.
        @test sum(values(ce)) == 4 * ((2^4 - 1) + 1)
    end

end
