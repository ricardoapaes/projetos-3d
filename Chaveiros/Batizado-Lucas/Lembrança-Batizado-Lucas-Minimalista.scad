// =========================================================
// Medalha de Batizado (SVG + Texto no OpenSCAD)
// =========================================================

// Se baixou uma fonte .ttf na mesma pasta (ex: Pacifico-Regular.ttf), descomente:
// use <Pacifico-Regular.ttf>

$fn = 48;

// --- Arquivo e Dimensões ---
arquivo_svg          = "Lembrança-Batizado-Lucas-Minimalista.svg";
largura_mm           = 75.0; // Diâmetro externo desejado (em mm)
altura_z             = 3.4;  // Espessura da peça (em mm)
ajuste_espessura_svg = 0.0;  // Use ex.: 0.2 para engrossar todas as linhas do SVG se ficarem finas

// --- Nome ("Lucas") ---
nome                 = "Lucas";
fonte_nome           = "Pacifico:style=Regular"; // Sugestões: "Pacifico:style=Regular" ou "Fredoka:style=Bold"
tamanho_nome         = 6.5;
y_nome               = -23.8; // Sobe/desce o nome dentro da faixa
curvar_nome          = false; // Use false para fontes cursivas (Pacifico) e true para fontes separadas
curvatura_nome       = 0.011; // Curva tipo "sorriso" (só afeta se curvar_nome = true)
espacamento_nome     = 4.0;   // Só afeta se curvar_nome = true

// --- Data ("13/12/2026") ---
data_batizado        = "13/12/2026";
fonte_data           = "Liberation Sans:style=Bold";
tamanho_data         = 6.2;
y_data               = -33.8; // Sobe/desce a data entre a faixa e o aro inferior
curvatura_data       = 0.014; // Acompanha o aro de baixo
espacamento_data     = 3.6;

// --- Travamento opcional (caso alguma letra/número fique solto) ---
barra_apoio_nome     = false; // Liga a base das letras de "Lucas" por uma linha fina
barra_apoio_data     = false;  // Liga todos os números da data entre si e ao aro inferior

// =========================================================
// Módulos Auxiliares
// =========================================================

function peso_char(c) =
    (c == "/" || c == "i" || c == "l" || c == "I" || c == "1") ? 0.70 : 1.0;

function pos_x_chars(s, esp, i = 0, acc = 0) =
    i >= len(s) ? [] :
    let(w = peso_char(s[i]) * esp)
    concat([acc + w / 2], pos_x_chars(s, esp, i + 1, acc + w));

module texto_curvo_2d(s, tam, fonte, y_base, curv, esp) {
    pos     = pos_x_chars(s, esp);
    total_w = pos[len(s) - 1] + peso_char(s[len(s) - 1]) * esp / 2;

    for (i = [0 : len(s) - 1]) {
        x = pos[i] - total_w / 2;
        y = y_base + curv * x * x;
        ang = atan(2 * curv * x);

        translate([x, y])
            rotate(ang)
                text(s[i], size = tam, font = fonte, halign = "center", valign = "center");
    }
}

module arco_apoio_2d(meia_largura, y_base, curv, esp = 1.2) {
    pts = [for (x = [-meia_largura : 1.0 : meia_largura]) [x, y_base + curv * x * x]];
    for (i = [0 : len(pts) - 2]) {
        hull() {
            translate(pts[i])     circle(d = esp);
            translate(pts[i + 1]) circle(d = esp);
        }
    }
}

module svg_redimensionado_2d() {
    if (ajuste_espessura_svg != 0) {
        offset(r = ajuste_espessura_svg)
            resize([largura_mm, 0], auto = true)
                import(arquivo_svg, center = true);
    } else {
        resize([largura_mm, 0], auto = true)
            import(arquivo_svg, center = true);
    }
}

// =========================================================
// Montagem 3D
// =========================================================

linear_extrude(height = altura_z) {
    // 1. Seu desenho em SVG
    svg_redimensionado_2d();

    // 2. Nome na faixa
    if (curvar_nome) {
        texto_curvo_2d(nome, tamanho_nome, fonte_nome, y_nome, curvatura_nome, espacamento_nome);
    } else {
        translate([0, y_nome])
            text(nome, size = tamanho_nome, font = fonte_nome, halign = "center", valign = "center");
    }
    if (barra_apoio_nome) {
        arco_apoio_2d(16.0, y_nome - tamanho_nome * 0.42, curvar_nome ? curvatura_nome : 0.004, esp = 1.2);
    }

    // 3. Data na parte inferior
    texto_curvo_2d(data_batizado, tamanho_data, fonte_data, y_data, curvatura_data, espacamento_data);
    if (barra_apoio_data) {
        arco_apoio_2d(22.0, y_data - tamanho_data * 0.35, curvatura_data, esp = 1.1);
    }
}