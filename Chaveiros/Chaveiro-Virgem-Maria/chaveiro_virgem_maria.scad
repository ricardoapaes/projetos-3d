// =========================================================
// Chaveiro Minimalista - Virgem Maria (SVG + Nome Editável)
// =========================================================
// Coloque "chaveiro_virgem_maria.svg" na MESMA pasta deste arquivo .scad.
//
// Se quiser usar uma fonte baixada (ex.: Pacifico-Regular.ttf ou Fredoka-Bold.ttf),
// coloque o arquivo .ttf na mesma pasta e descomente a linha abaixo:
// use <Fredoka-Bold.ttf>
// use <Pacifico-Regular.ttf>

/* [Personalização do Nome] */
nome = "Daniela";

// Sugestões que ficam ótimas: "Fredoka:style=Bold", "Pacifico:style=Regular", "Liberation Sans:style=Bold"
fonte_nome = "Pacifico:style=Bold";

// "curvo" acompanha o arco da faixa (ideal para fontes de forma/arredondadas).
// "reto" mantém a palavra inteira unida (ideal para fontes cursivas como Pacifico/Lobster).
modo_texto = "curvo"; // [curvo, reto]

// Altura das letras (em mm, na escala padrão de 60 mm)
tamanho_nome = 6.5;

// Espaçamento horizontal entre letras (usado apenas no modo "curvo")
espacamento_letras = 3.8;

// Ajuste fino vertical do nome dentro da faixa (mm)
ajuste_y_nome = 0.0;

// Engrossa (+) ou afina (-) os traços das letras (mm)
ajuste_espessura_nome = 0.1;

/* [Dimensões do Chaveiro] */
// Largura/diâmetro externo do chaveiro (em mm). 55 a 65 mm é ideal para chaveiro.
diametro_mm = 60.0;

// Altura total da peça (espessura em Z, em mm)
altura_z = 3.4;

// Engrossa todas as linhas do SVG se quiser imprimir com bico 0.6 mm (ex: 0.15 a 0.25)
ajuste_espessura_svg = 0.0;

/* [Acabamento da Faixa] */
// false = faixa vazada (100% minimalista, como o resto do chaveiro)
// true  = cria um fundo fino atrás do nome (evita que pingos de "i" ou acentos fiquem soltos e permite troca de cor)
fundo_faixa_solido = false;

// Altura do fundo da faixa quando fundo_faixa_solido = true (mm)
altura_fundo_faixa = 1.4;

// Liga a base das letras por um arco fino extra caso alguma letra não encoste na borda da faixa
arco_apoio_extra = false;

/* [Qualidade] */
$fn = 48;

// =========================================================
// Parâmetros internos calibrados para o SVG (base 60 mm)
// =========================================================
_arquivo_svg = "chaveiro_virgem_maria.svg";
_base_w      = 60.0;
_escala      = diametro_mm / _base_w;

// Curvas exatas do interior da faixa no sistema centralizado do SVG (base 60 mm)
function _y_faixa_top(x) =  0.00750 * x * x - 17.53;
function _y_faixa_bot(x) =  0.00718 * x * x - 24.11;
function _y_faixa_mid(x) =  0.00734 * x * x - 20.82;
function _ang_faixa(x)   =  atan(2 * 0.00725 * x);

// Pesos proporcionais simples para distribuição de caracteres no modo curvo
function _peso_char(c) =
    (c == "i" || c == "l" || c == "I" || c == "j" || c == "1" || c == "!" || c == ".") ? 0.52 :
    (c == "f" || c == "r" || c == "t") ? 0.72 :
    (c == "m" || c == "w" || c == "M" || c == "W") ? 1.32 :
    (c == " ") ? 0.60 : 1.0;

function _pos_x_chars(s, esp, i = 0, acc = 0) =
    i >= len(s) ? [] :
    let(w = _peso_char(s[i]) * esp)
    concat([acc + w / 2], _pos_x_chars(s, esp, i + 1, acc + w));

// =========================================================
// Módulos 2D
// =========================================================

module svg_chaveiro_2d() {
    if (ajuste_espessura_svg != 0) {
        offset(r = ajuste_espessura_svg / _escala)
            import(_arquivo_svg, center = true);
    } else {
        import(_arquivo_svg, center = true);
    }
}

module interior_faixa_2d() {
    // Polígono acompanhando exatamente o contorno interno da faixa (com leve sobreposição para fundir)
    xs_top = [for (x = [-14.8 : 0.8 : 14.8]) [x, _y_faixa_top(x) + 0.45]];
    xs_bot = [for (x = [ 14.8 : -0.8 : -14.8]) [x, _y_faixa_bot(x) - 0.45]];
    polygon(concat(xs_top, xs_bot));
}

module texto_nome_2d() {
    offset(r = ajuste_espessura_nome) {
        if (modo_texto == "curvo") {
            pos     = _pos_x_chars(nome, espacamento_letras);
            total_w = len(nome) == 0 ? 0 :
                      pos[len(nome) - 1] + _peso_char(nome[len(nome) - 1]) * espacamento_letras / 2;

            for (i = [0 : len(nome) - 1]) {
                x = pos[i] - total_w / 2;
                // Base da letra fundida em 0.35 mm na linha inferior da faixa
                y = _y_faixa_bot(x) - 0.35 + ajuste_y_nome;
                translate([x, y])
                    rotate(_ang_faixa(x))
                        text(
                            nome[i],
                            size   = tamanho_nome,
                            font   = fonte_nome,
                            halign = "center",
                            valign = "bottom"
                        );
            }
        } else {
            // Modo reto: preserva conexões de fontes cursivas (Pacifico, Lobster, etc.)
            translate([0, _y_faixa_bot(0) - 0.20 + ajuste_y_nome])
                text(
                    nome,
                    size   = tamanho_nome,
                    font   = fonte_nome,
                    halign = "center",
                    valign = "bottom"
                );
        }
    }
}

module arco_apoio_2d() {
    pts = [for (x = [-14.2 : 0.8 : 14.2]) [x, _y_faixa_bot(x) + 0.15 + ajuste_y_nome]];
    for (i = [0 : len(pts) - 2]) {
        hull() {
            translate(pts[i])     circle(d = 0.9);
            translate(pts[i + 1]) circle(d = 0.9);
        }
    }
}

// =========================================================
// Montagem 3D
// =========================================================

module chaveiro_virgem_maria_3d() {
    scale([_escala, _escala, 1]) {
        // 1. Contorno principal vindo do SVG
        linear_extrude(height = altura_z)
            svg_chaveiro_2d();

        // 2. Nome dentro da faixa (recortado na largura útil para nunca vazar fora)
        linear_extrude(height = altura_z)
            intersection() {
                interior_faixa_2d();
                union() {
                    texto_nome_2d();
                    if (arco_apoio_extra) arco_apoio_2d();
                }
            }

        // 3. Fundo fino opcional apenas na faixa (ótimo para nomes com "i", "j" ou acentos)
        if (fundo_faixa_solido) {
            linear_extrude(height = min(altura_fundo_faixa, altura_z))
                interior_faixa_2d();
        }
    }
}

chaveiro_virgem_maria_3d();
