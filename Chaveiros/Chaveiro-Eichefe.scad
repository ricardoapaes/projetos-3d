// --- FONTES PERSONALIZADAS (.ttf na mesma pasta do arquivo .scad) ---
// Baixe no Google Fonts, coloque na mesma pasta e descomente as linhas abaixo:
// use <Pacifico-Regular.ttf>;
// use <Montserrat-ExtraBold.ttf>;

/* [Arquivo SVG da Logo (Frente)] */
// Nome do arquivo SVG (deve estar na mesma pasta deste .scad)
arquivo_svg = "logo-eichefe.svg";
// Opcional: ID da camada/path se quiser importar só as letras
id_camada_svg = "";
// Largura final da logo na frente da tábua (mm)
largura_logo = 48;
// Ajuste fino de posição da logo (mm)
ajuste_x_logo = 0;
ajuste_y_logo = 0;
// Ajuste opcional de espessura dos traços da logo (mm)
engrossar_logo = 0;

/* [Frase e Tipografia do Verso] */
verso_linha_1 = "VOCÊ É O TEMPERO";
verso_linha_2 = "DO NOSSO SUCESSO";
verso_linha_3 = "LIKE • 2026";

// Fontes independentes por linha (ex: "Pacifico", "Lobster", "Righteous", "Montserrat:style=ExtraBold")
fonte_linha_1 = "Chunk Five EX:style=Bold";
fonte_linha_2 = "Chunk Five EX:style=Bold";
fonte_linha_3 = "Chunk Five EX:style=Bold";

// Tamanhos das fontes (mm)
tamanho_linha_1 = 3.5;
tamanho_linha_2 = 3.5;
tamanho_linha_3 = 3.5;

// Espaçamento entre letras (1.05+ evita fundir letras na 1ª camada)
espacamento_letras_1 = 1.04;
espacamento_letras_2 = 1.06;
espacamento_letras_3 = 1.18;

// Posição vertical de cada elemento no verso (mm)
pos_y_linha_1 = 9.0;
pos_y_linha_2 = 1.3;
pos_y_divisor = -4.2;
pos_y_linha_3 = -9.0;

// Divisor decorativo entre a linha 2 e a assinatura
usar_divisor = true;
largura_divisor = 28;

// Profundidade do entalhe no verso (mm)
profundidade_verso = 0.6;
// Engrossar ou afinar traços do verso (mm, ex: 0.08 ou -0.05)
engrossar_verso = 0.08;
// Ajuste fino do conjunto do verso (mm)
ajuste_x_verso = 0;
ajuste_y_verso = 0;

/* [Ícones Laterais do Verso] */
// Escolha o estilo dos ícones laterais
estilo_icones_verso = "nenhum"; // ["garfo_faca", "estrelas", "chapeu_chef", "tacas", "chaves_dev", "nenhum"]
// Altura base dos ícones laterais (mm)
altura_icones = 8;
// Distância do centro dos ícones até a borda lateral da tábua (mm)
margem_icones = 3.0;

/* [Dimensões da Tábua (Paisagem)] */
// Aumentada levemente para 62x30 mm para dar respiro aos ícones e fontes estilizadas
largura_tabua = 62;
altura_tabua = 30;
raio_canto = 4.0;
espessura = 4.0;
chanfro = 0.6;

/* [Cabo e Argola] */
lado_cabo = "esquerda"; // ["esquerda", "direita"]
largura_cabo = 11;
comprimento_cabo = 13;
raio_pescoco = 3.5;
furo_argola = 4.5;

/* [Canaleta e Relevo Frontal] */
estilo_relevo = "baixo"; // ["baixo", "alto"]
profundidade_relevo = 0.8;
usar_canaleta = true;
margem_canaleta = 2.6;
largura_canaleta = 1.2;

/* [Qualidade] */
$fn = 64;

// --- CÁLCULOS AUXILIARES ---
sinal_cabo = (lado_cabo == "esquerda") ? -1 : 1;
x_ponta_cabo = sinal_cabo * (largura_tabua / 2 + comprimento_cabo - largura_cabo / 2);
pos_x_icones = largura_tabua / 2 - margem_icones;
tem_verso = (
    verso_linha_1 != "" ||
    verso_linha_2 != "" ||
    verso_linha_3 != "" ||
    estilo_icones_verso != "nenhum"
);

// --- MÓDULOS DE CONTORNO E FRENTE ---

module retangulo_arredondado(w, h, r) {
    offset(r = r)
        square([w - 2 * r, h - 2 * r], center = true);
}

module contorno_tabua_2d() {
    x_interno = sinal_cabo * (largura_tabua / 2 - 4);
    comp_haste = abs(x_ponta_cabo - x_interno);
    x_centro_haste = (x_ponta_cabo + x_interno) / 2;

    offset(r = -raio_pescoco)
        offset(r = raio_pescoco)
            union() {
                retangulo_arredondado(largura_tabua, altura_tabua, raio_canto);

                translate([x_ponta_cabo, 0])
                    circle(d = largura_cabo);

                translate([x_centro_haste, 0])
                    square([comp_haste, largura_cabo], center = true);
            }
}

module canaleta_2d() {
    w_ext = largura_tabua - 2 * margem_canaleta;
    h_ext = altura_tabua - 2 * margem_canaleta;
    r_ext = max(0.8, raio_canto - margem_canaleta * 0.5);

    w_int = w_ext - 2 * largura_canaleta;
    h_int = h_ext - 2 * largura_canaleta;
    r_int = max(0.4, r_ext - largura_canaleta);

    difference() {
        retangulo_arredondado(w_ext, h_ext, r_ext);
        retangulo_arredondado(w_int, h_int, r_int);
    }
}

module importar_svg_bruto() {
    if (id_camada_svg == "") {
        import(arquivo_svg, center = true, dpi = 96);
    } else {
        import(arquivo_svg, id = id_camada_svg, center = true, dpi = 96);
    }
}

module logo_svg_2d() {
    translate([ajuste_x_logo, ajuste_y_logo])
        if (engrossar_logo != 0) {
            offset(delta = engrossar_logo)
                resize([largura_logo, 0], auto = true)
                    importar_svg_bruto();
        } else {
            resize([largura_logo, 0], auto = true)
                importar_svg_bruto();
        }
}

module arte_frontal_2d() {
    if (usar_canaleta) {
        canaleta_2d();
    }
    logo_svg_2d();
}

// --- MÓDULOS DE ÍCONES E COMPOSIÇÃO DO VERSO ---

// 1. Garfo (3 dentes robustos para impressão limpa)
module icone_garfo_2d(h) {
    w_cabeca = 0.30 * h;
    w_dente = w_cabeca / 5;

    union() {
        // Cabo
        hull() {
            translate([0, -0.44 * h]) circle(d = 0.13 * h);
            translate([0,  0.04 * h]) circle(d = 0.09 * h);
        }
        // Base dos dentes
        hull() {
            translate([0, 0.04 * h]) circle(d = 0.10 * h);
            translate([-2 * w_dente, 0.16 * h]) circle(d = w_dente);
            translate([ 2 * w_dente, 0.16 * h]) circle(d = w_dente);
        }
        // 3 dentes
        for (i = [-2, 0, 2]) {
            hull() {
                translate([i * w_dente, 0.16 * h]) circle(d = w_dente);
                translate([i * w_dente, 0.46 * h]) circle(d = w_dente);
            }
        }
    }
}

// 2. Faca de chef
module icone_faca_2d(h) {
    union() {
        // Cabo
        hull() {
            translate([0.01 * h, -0.44 * h]) circle(d = 0.13 * h);
            translate([0.01 * h, -0.02 * h]) circle(d = 0.10 * h);
        }
        // Lâmina
        offset(r = 0.02 * h)
            offset(r = -0.02 * h)
                polygon(points = [
                    [-0.04 * h, -0.02 * h],
                    [-0.14 * h,  0.04 * h],
                    [-0.14 * h,  0.30 * h],
                    [-0.08 * h,  0.42 * h],
                    [ 0.05 * h,  0.49 * h],
                    [ 0.06 * h, -0.02 * h]
                ]);
    }
}

// 3. Estrelas / Brilhos de celebração
module estrela_4_pontas_2d(r) {
    ri = r * 0.34;
    rr = r * 0.08;
    offset(r = rr)
        offset(r = -rr)
            polygon(points = [
                [0, r], [ri, ri], [r, 0], [ri, -ri],
                [0, -r], [-ri, -ri], [-r, 0], [-ri, ri]
            ]);
}

module icone_estrelas_2d(h, lado) {
    r_maior = h * 0.17;
    r_menor = h * 0.10;
    union() {
        estrela_4_pontas_2d(r_maior);
        translate([lado * -0.08 * h, 0.28 * h])
            estrela_4_pontas_2d(r_menor);
        translate([lado * 0.06 * h, -0.27 * h])
            circle(d = h * 0.09);
    }
}

// 4. Mini chapéu de chef
module icone_chapeu_chef_2d(h) {
    s = h * 0.44;
    union() {
        // Faixa inferior
        translate([0, -0.30 * s])
            offset(r = 0.04 * s)
                square([0.52 * s, 0.18 * s], center = true);

        // Copa fofa (com vão nítido acima da faixa)
        hull() {
            translate([-0.22 * s, 0.03 * s]) circle(d = 0.16 * s);
            translate([ 0.22 * s, 0.03 * s]) circle(d = 0.16 * s);
            translate([-0.25 * s, 0.20 * s]) circle(d = 0.34 * s);
            translate([ 0.25 * s, 0.20 * s]) circle(d = 0.34 * s);
        }
        translate([-0.26 * s, 0.22 * s]) circle(d = 0.38 * s);
        translate([ 0.00 * s, 0.32 * s]) circle(d = 0.44 * s);
        translate([ 0.26 * s, 0.22 * s]) circle(d = 0.38 * s);
    }
}

// 5. Taça de brinde com bolha
module icone_taca_2d(h) {
    ht = h * 0.88;
    union() {
        // Base
        hull() {
            translate([-0.14 * ht, -0.45 * ht]) circle(d = 0.08 * ht);
            translate([ 0.14 * ht, -0.45 * ht]) circle(d = 0.08 * ht);
        }
        // Haste
        hull() {
            translate([0, -0.44 * ht]) circle(d = 0.08 * ht);
            translate([0,  0.02 * ht]) circle(d = 0.08 * ht);
        }
        // Bojo
        hull() {
            translate([0, 0.08 * ht]) circle(d = 0.28 * ht);
            translate([-0.11 * ht, 0.43 * ht]) circle(d = 0.08 * ht);
            translate([ 0.11 * ht, 0.43 * ht]) circle(d = 0.08 * ht);
        }
        // Bolha de celebração
        translate([0.05 * ht, 0.56 * ht])
            circle(d = 0.09 * ht);
    }
}

module icones_laterais_2d() {
    if (estilo_icones_verso == "garfo_faca") {
        translate([-pos_x_icones, 0])
            icone_garfo_2d(altura_icones);
        translate([pos_x_icones, 0])
            icone_faca_2d(altura_icones);
    } else if (estilo_icones_verso == "estrelas") {
        translate([-pos_x_icones, 0])
            icone_estrelas_2d(altura_icones, -1);
        translate([pos_x_icones, 0])
            icone_estrelas_2d(altura_icones, 1);
    } else if (estilo_icones_verso == "chapeu_chef") {
        translate([-pos_x_icones, 0])
            icone_chapeu_chef_2d(altura_icones);
        translate([pos_x_icones, 0])
            icone_chapeu_chef_2d(altura_icones);
    } else if (estilo_icones_verso == "tacas") {
        translate([-pos_x_icones, 0])
            rotate(-10)
                icone_taca_2d(altura_icones);
        translate([pos_x_icones, 0])
            rotate(10)
                mirror([1, 0, 0])
                    icone_taca_2d(altura_icones);
    } else if (estilo_icones_verso == "chaves_dev") {
        translate([-pos_x_icones, 0])
            text("{", size = altura_icones * 0.82, font = "DejaVu Sans:style=Bold", halign = "center", valign = "center");
        translate([pos_x_icones, 0])
            text("}", size = altura_icones * 0.82, font = "DejaVu Sans:style=Bold", halign = "center", valign = "center");
    }
}

module divisor_decorativo_2d() {
    // Losango central
    rotate(45)
        square([1.5, 1.5], center = true);

    // Traços laterais arredondados
    comp_traco = (largura_divisor / 2) - 2.4;
    if (comp_traco > 1) {
        for (sx = [-1, 1]) {
            hull() {
                translate([sx * 2.4, 0]) circle(d = 0.75);
                translate([sx * (2.4 + comp_traco), 0]) circle(d = 0.75);
            }
        }
    }
}

module composicao_verso_2d() {
    translate([ajuste_x_verso, ajuste_y_verso]) {
        if (verso_linha_1 != "") {
            translate([0, pos_y_linha_1])
                text(
                    verso_linha_1,
                    size = tamanho_linha_1,
                    font = fonte_linha_1,
                    spacing = espacamento_letras_1,
                    halign = "center",
                    valign = "center"
                );
        }

        if (verso_linha_2 != "") {
            translate([0, pos_y_linha_2])
                text(
                    verso_linha_2,
                    size = tamanho_linha_2,
                    font = fonte_linha_2,
                    spacing = espacamento_letras_2,
                    halign = "center",
                    valign = "center"
                );
        }

        if (usar_divisor) {
            translate([0, pos_y_divisor])
                divisor_decorativo_2d();
        }

        if (verso_linha_3 != "") {
            translate([0, pos_y_linha_3])
                text(
                    verso_linha_3,
                    size = tamanho_linha_3,
                    font = fonte_linha_3,
                    spacing = espacamento_letras_3,
                    halign = "center",
                    valign = "center"
                );
        }

        icones_laterais_2d();
    }
}

module arte_verso_2d() {
    if (engrossar_verso != 0) {
        offset(delta = engrossar_verso)
            composicao_verso_2d();
    } else {
        composicao_verso_2d();
    }
}

// --- CONSTRUÇÃO 3D ---

module base_tabua_3d() {
    if (chanfro > 0) {
        passos = 4;
        dz = chanfro / passos;

        // Chanfro inferior
        for (i = [0 : passos - 1]) {
            d = chanfro * (1 - (i + 0.5) / passos);
            translate([0, 0, i * dz])
                linear_extrude(height = dz + 0.02)
                    offset(r = -d)
                        contorno_tabua_2d();
        }

        // Miolo reto
        translate([0, 0, chanfro - 0.01])
            linear_extrude(height = espessura - 2 * chanfro + 0.02)
                contorno_tabua_2d();

        // Chanfro superior
        for (i = [0 : passos - 1]) {
            d = chanfro * ((i + 0.5) / passos);
            translate([0, 0, espessura - chanfro + i * dz - 0.01])
                linear_extrude(height = dz + 0.01)
                    offset(r = -d)
                        contorno_tabua_2d();
        }
    } else {
        linear_extrude(height = espessura)
            contorno_tabua_2d();
    }
}

module chaveiro_tabua_paisagem() {
    difference() {
        union() {
            base_tabua_3d();

            if (estilo_relevo == "alto") {
                translate([0, 0, espessura - 0.05])
                    linear_extrude(height = profundidade_relevo + 0.05)
                        arte_frontal_2d();
            }
        }

        if (estilo_relevo == "baixo") {
            translate([0, 0, espessura - profundidade_relevo])
                linear_extrude(height = profundidade_relevo + 0.1)
                    arte_frontal_2d();
        }

        // Furo da argola no cabo
        translate([x_ponta_cabo, 0, -0.1])
            cylinder(d = furo_argola, h = espessura + profundidade_relevo + 0.2);

        // Arte do verso espelhada para leitura correta ao virar a peça
        if (tem_verso) {
            translate([0, 0, -0.05])
                linear_extrude(height = profundidade_verso + 0.05)
                    mirror([1, 0, 0])
                        arte_verso_2d();
        }
    }
}

chaveiro_tabua_paisagem();