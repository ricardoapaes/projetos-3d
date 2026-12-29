// =========================================================
// Chaveiro Minimalista - São José (SVG + Nome Editável)
// =========================================================
// 1. Gere o SVG a partir da imagem de São José (sem o fundo branco)
//    e salve como "chaveiro_sao_jose.svg" na MESMA pasta deste arquivo .scad.
//
// 2. Se quiser usar uma fonte baixada (.ttf) no modo de nome editável,
//    coloque o arquivo .ttf na mesma pasta e descomente a linha abaixo:
// use <Fredoka-Bold.ttf>
// use <Pacifico-Regular.ttf>

/* [Modo do Nome] */
// false = mantém o "Diego" original que já veio no seu SVG
// true  = apaga o "Diego" da faixa automaticamente e escreve o nome abaixo
substituir_nome = false;

nome = "Diego";

// Sugestões: "Fredoka:style=Bold", "Pacifico:style=Regular", "Liberation Sans:style=Bold"
fonte_nome = "Fredoka:style=Regular";

// "curvo" acompanha o arco da faixa (ideal para fontes de forma/arredondadas).
// "reto" mantém a palavra inteira unida (ideal para fontes cursivas como Pacifico/Lobster).
modo_texto = "curvo"; // [curvo, reto]

// Altura das letras (em mm, na escala padrão de 60 mm)
tamanho_nome = 4.5;

// Espaçamento horizontal entre letras (usado apenas no modo "curvo")
espacamento_letras = 3.8;

// Ajuste fino vertical do nome dentro da faixa (mm)
ajuste_y_nome = 0.0;

// Engrossa (+) ou afina (-) os traços das letras (mm)
ajuste_espessura_nome = 0.1;

/* [Correções Automáticas da Imagem] */
// A imagem gerada tem o sorriso flutuando dentro da barba; ative para removê-lo
// (fica igual ao rosto aberto do chaveiro da Virgem Maria e não solta na mesa)
remover_sorriso_solto = true;

// Quando substituir_nome = false, o pingo do "i" de "Diego" fica solto na faixa.
// Ative para criar uma pontezinha discreta ligando o pingo à borda superior da faixa.
conectar_pingo_i = true;

/* [Dimensões do Chaveiro] */
// Largura/diâmetro externo do chaveiro (em mm). 60 mm faz par exato com o da Virgem Maria.
diametro_mm = 60.0;

// Altura total da peça (espessura em Z, em mm)
altura_z = 3.4;

// Engrossa todas as linhas do SVG se for imprimir com bico 0.6 mm (ex: 0.15 a 0.25)
ajuste_espessura_svg = 0.0;

/* [Acabamento da Faixa] */
// false = faixa vazada (100% minimalista)
// true  = cria um fundo fino atrás do nome (segura qualquer pingo/acento e permite troca de cor)
fundo_faixa_solido = false;

// Altura do fundo da faixa quando fundo_faixa_solido = true (mm)
altura_fundo_faixa = 1.4;

// Liga a base das letras por um arco fino extra (útil quando substituir_nome = true)
arco_apoio_extra = false;

/* [Arquivo e Qualidade] */
arquivo_svg = "chaveiro_sao_jose_diego.svg";
$fn = 48;

// =========================================================
// Parâmetros internos calibrados para a imagem (base 60 mm)
// =========================================================
_base_w = 60.0;
_escala = diametro_mm / _base_w;

// Curvas calibradas da faixa na imagem de São José (base 60 mm centralizada)
function _y_faixa_top(x)     = 0.00791 * x * x + 0.00065 * x - 17.56;
function _y_faixa_bot(x)     = 0.00818 * x * x + 0.00085 * x - 24.24;
function _y_faixa_out_bot(x) = 0.00797 * x * x + 0.00098 * x - 25.36;
function _ang_faixa(x)       = atan(2 * 0.00805 * x);

// Pesos proporcionais para distribuição de caracteres no modo curvo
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

module svg_normalizado_2d() {
    // Redimensiona qualquer SVG gerado da imagem para exatamente 60 mm de largura
    resize([_base_w, 0], auto = true)
        import(arquivo_svg, center = true);
}

module mascara_sorriso_2d() {
    // Remove o traço solto do sorriso no centro da barba
    translate([0.04, 3.63])
        square([4.6, 1.8], center = true);
}

module mascara_limpar_diego_2d() {
    // 1. Interior da faixa (mantém intactas as bordas superior e inferior da faixa)
    xs_top = [for (x = [-14.0 : 0.8 : 14.0]) [x, _y_faixa_top(x) - 0.15]];
    xs_bot = [for (x = [ 14.0 : -0.8 : -14.0]) [x, _y_faixa_bot(x) + 0.10]];
    polygon(concat(xs_top, xs_bot));

    // 2. Perninha do "g" que passa para baixo da borda inferior da faixa
    xs_g_top = [for (x = [1.4 : 0.4 : 5.4]) [x, _y_faixa_out_bot(x) - 0.12]];
    xs_g_bot = [[5.4, -27.8], [1.4, -27.8]];
    polygon(concat(xs_g_top, xs_g_bot));
}

module ponte_pingo_i_2d() {
    // Liga o pingo do "i" de "Diego" (-2.25, -19.18) à borda superior da faixa (-17.52)
    hull() {
        translate([-2.25, -19.15]) circle(d = 0.85);
        translate([-2.25, -17.30]) circle(d = 0.85);
    }
}

module interior_faixa_2d() {
    // Polígono do interior da faixa com leve sobreposição nas bordas para fundir o texto/fundo
    xs_top = [for (x = [-14.6 : 0.8 : 14.6]) [x, _y_faixa_top(x) + 0.45]];
    xs_bot = [for (x = [ 14.6 : -0.8 : -14.6]) [x, _y_faixa_bot(x) - 0.45]];
    polygon(concat(xs_top, xs_bot));
}

module svg_tratado_2d() {
    if (ajuste_espessura_svg != 0) {
        offset(r = ajuste_espessura_svg / _escala)
            difference() {
                svg_normalizado_2d();
                if (remover_sorriso_solto) mascara_sorriso_2d();
                if (substituir_nome)       mascara_limpar_diego_2d();
            }
    } else {
        difference() {
            svg_normalizado_2d();
            if (remover_sorriso_solto) mascara_sorriso_2d();
            if (substituir_nome)       mascara_limpar_diego_2d();
        }
    }
}

module texto_nome_2d() {
    offset(r = ajuste_espessura_nome) {
        if (modo_texto == "curvo") {
            pos     = _pos_x_chars(nome, espacamento_letras);
            total_w = len(nome) == 0 ? 0 :
                      pos[len(nome) - 1] + _peso_char(nome[len(nome) - 1]) * espacamento_letras / 2;

            for (i = [0 : len(nome) - 1]) {
                x = pos[i] - total_w / 2;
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
    pts = [for (x = [-14.0 : 0.8 : 14.0]) [x, _y_faixa_bot(x) + 0.15 + ajuste_y_nome]];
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

module chaveiro_sao_jose_3d() {
    scale([_escala, _escala, 1]) {
        // 1. Contorno principal vindo do SVG (com limpeza opcional do sorriso e do texto)
        linear_extrude(height = altura_z) {
            svg_tratado_2d();

            if (!substituir_nome && conectar_pingo_i && !fundo_faixa_solido) {
                ponte_pingo_i_2d();
            }
        }

        // 2. Nome personalizado dentro da faixa (quando substituir_nome = true)
        if (substituir_nome) {
            linear_extrude(height = altura_z)
                intersection() {
                    interior_faixa_2d();
                    union() {
                        texto_nome_2d();
                        if (arco_apoio_extra) arco_apoio_2d();
                    }
                }
        }

        // 3. Fundo fino opcional atrás da faixa (segura pingos/acentos ou permite troca de cor)
        if (fundo_faixa_solido) {
            linear_extrude(height = min(altura_fundo_faixa, altura_z))
                interior_faixa_2d();
        }
    }
}

chaveiro_sao_jose_3d();
