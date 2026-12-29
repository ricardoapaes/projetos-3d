// ============================================================================
// Suporte Coração Caligráfico (Espessura Variável) + Brasão + Cabo Opcional
// ============================================================================

/* [Dimensões do Coração (mm)] */
// Altura total do coração de perfil (da mesa até o topo do arco superior)
altura_coracao = 100;        // [85:1:160]
// Largura lateral do corpo do coração (das costas do arco até a base frontal)
largura_coracao = 100;        // [65:1:140]
// Largura da frente do suporte onde o celular apoia (extrusão)
largura_suporte = 65;        // [60:1:100]

/* [Espessuras Caligráficas (mm)] */
// Parede frontal reta (mais robusta, onde fica o brasão)
espessura_frente = 7.5;      // [4.0:0.2:7.5]
// Topo do arco superior do coração
espessura_arco = 7.0;        // [3.6:0.2:7.0]
// Arco traseiro (parte mais fina e delicada)
espessura_lobo_tras = 4.5;   // [1.8:0.2:4.5]
// Base traseira que encosta na mesa
espessura_base_tras = 4.2;   // [2.0:0.2:5.0]
// Espessura no corte limpo da ponta aberta
espessura_ponta = 3.2;       // [1.6:0.2:5.0]
// Abertura livre entre a ponta traseira e a parede frontal
folga_ponta = 9.0;           // [4.0:0.5:16.0]

/* [Brasão e Nome] */
nome = "Daniela";
// "inicial" = letra inicial grande no topo | "subtitulo" = texto curto | "nenhum" = só o nome
estilo_topo = "inicial"; // [inicial, subtitulo, nenhum]
// Deixe vazio para usar automaticamente a primeira letra do nome
inicial_custom = "";
texto_topo = "Com carinho";

// "alto_relevo" = relevo para fora | "baixo_relevo" = gravado na parede
modo_relevo = "alto_relevo"; // [alto_relevo, baixo_relevo]
diametro_anel = 40;          // [28:1:54]
altura_relevo = 1.0;         // [0.6:0.1:1.6]
espessura_anel = 1.6;        // [1.0:0.1:2.6]
anel_duplo = false;
ajuste_y_brasao = 8.0;       // [-15:0.5:15]

/* [Carregamento por Baixo] */
// true = berço elevado com rasgo a 45° para o cabo | false = apoio baixo na mesa
permitir_carregamento = true;
// Altura livre abaixo do celular para o conector e a curva do cabo (mm)
altura_cabo = 24;            // [20:1:40]
// Largura central do rasgo do cabo junto à parede (mm)
largura_rasgo_cabo = 11;     // [11:1:20]

/* [Apoio do Celular (mm)] */
angulo_inclinacao = 75;      // [66:1:79] Inclinação do encosto em relação à mesa
profundidade_celular = 17; // [10:0.5:17] Folga para celular + capinha
altura_aba = 7.0;            // [5.0:0.5:11.0] Altura da trava frontal
espessura_aba = 2.8;         // [2.2:0.2:4.0] Espessura da trava frontal

/* [Fontes e Tamanhos (verifique em Ajuda > Lista de Fontes)] */
fonte_nome = "Dancing Script:style=Bold";
fonte_topo = "Liberation Serif:style=Bold";
tam_nome = 8.5;
espacamento_nome = 1.0;
ajuste_y_nome = 0.0;
tam_inicial = 15.0;
tam_subtitulo = 4.2;
ajuste_y_topo = 1.0;

/* [Linha Ondulada e Ornamento] */
mostrar_onda = true;
extensao_onda = 1.28;
amplitude_onda = 1.8;
espessura_onda = 1.4;
ajuste_y_onda = 0.0;

ornamento = "flor"; // [coracao, coroa, estrela, brilho, flor, nenhum]
tam_ornamento = 7.5;
recortar_anel_no_ornamento = true;

/* [Impressão e Visualização] */
// "impressao" = deitado na mesa pronto para fatiar | "em_pe" = apenas para visualizar em pé
orientacao = "impressao"; // [impressao, em_pe]
engrossar_texto = 0.15;   // Reforço de traço fino para bico 0.4 mm / 0.6 mm
$fn = 72;

// ============================================================================
// Cálculos Geométricos
// ============================================================================
ang = angulo_inclinacao;
u_up  = [-cos(ang), sin(ang)];
u_out = [ sin(ang), cos(ang)];

esp_chao_berco = 3.4;
s_seat = esp_chao_berco / sin(ang);

// Trecho plano frontal (face externa vai de [0, 0] até A_top)
y_reta = 0.66 * altura_coracao;
s_top = y_reta / sin(ang);
A_top = s_top * u_up;

// Posição do berço elevado e do brasão na face plana
s_cabo = altura_cabo / sin(ang);
s_min_brasao = permitir_carregamento ? (s_cabo + altura_aba + 2.5) : (s_seat + 4.5);
s_med = (s_min_brasao + s_top) / 2 + ajuste_y_brasao;
pos_frente = s_med * u_up;

espaco_brasao = s_top - s_min_brasao;
if (diametro_anel > espaco_brasao) {
    echo(str("AVISO: O brasão (", diametro_anel, " mm) passou do trecho plano frontal (", round(espaco_brasao), " mm). Aumente altura_coracao ou reduza diametro_anel."));
}

// Parâmetros internos do brasão
r_anel = diametro_anel / 2;
escala_ref = diametro_anel / 44;
inicial_final = (inicial_custom != "") ? inicial_custom : (len(nome) > 0 ? nome[0] : "");

y_topo = (estilo_topo == "inicial" ? r_anel * 0.38 : r_anel * 0.44) + ajuste_y_topo;
y_onda = (estilo_topo == "inicial" ? -r_anel * 0.02 : -r_anel * 0.36) + ajuste_y_onda;
y_nome = (estilo_topo == "inicial" ? -r_anel * 0.36 :
         (estilo_topo == "subtitulo" ? -r_anel * 0.02 : r_anel * 0.08)) + ajuste_y_nome;

// ============================================================================
// Funções Auxiliares de Curvas 2D
// ============================================================================
function bezier3(p0, p1, p2, p3, t) =
    let(u = 1 - t)
    u*u*u*p0 + 3*u*u*t*p1 + 3*u*t*t*p2 + t*t*t*p3;

function bezier_pts(p0, p1, p2, p3, passos = 24, incluir_ini = true) = [
    for (i = [incluir_ini ? 0 : 1 : passos])
        bezier3(p0, p1, p2, p3, i / passos)
];

function arco_pts(c, r, a_ini, a_fim, passos = 14, incluir_ini = false) = [
    for (i = [incluir_ini ? 0 : 1 : passos])
        let(a = a_ini + (a_fim - a_ini) * i / passos)
        [c[0] + r * cos(a), c[1] + r * sin(a)]
];

function reverter(lista) =
    len(lista) > 0 ? [for (i = [len(lista) - 1 : -1 : 0]) lista[i]] : [];

// ============================================================================
// Perfil 2D em Contorno Duplo (Polígono Único com Espessura Caligráfica)
// ============================================================================
module perfil_coracao_2d() {
    H = altura_coracao;
    x_left = -largura_coracao;
    span_x = max(36, A_top[0] - x_left);

    // Pontos-chave do contorno EXTERNO
    A_peak  = [A_top[0] - 0.32 * span_x, H];
    A_belly = [A_top[0] - 0.61 * span_x, 0.72 * H];
    A_cleft = [A_top[0] - 0.43 * span_x, 0.38 * H];
    A_left  = [x_left,                   0.21 * H];
    A_base  = [A_top[0] - 0.58 * span_x, 0.00];

    y_tail = 0.095 * H;
    x_wall_in_tail = -(y_tail / sin(ang)) * cos(ang) - espessura_frente / sin(ang);
    x_tail_out = max(A_base[0] + 10, x_wall_in_tail - folga_ponta);
    A_tail = [x_tail_out, y_tail];

    // Pontos-chave do contorno INTERNO (controlam a variação de espessura)
    B_bot_wall = [-espessura_frente / sin(ang), 0.00];
    B_top      = A_top - espessura_frente * u_out;
    B_peak     = [A_peak[0] + 0.6, H - espessura_arco];

    esp_esq = max(espessura_lobo_tras + 0.8, espessura_arco * 0.68);
    B_belly = [A_belly[0] + esp_esq, A_belly[1] - 0.5];
    B_cleft = [A_cleft[0] + espessura_lobo_tras * 1.85, A_cleft[1] - espessura_lobo_tras * 1.35];
    B_left  = [A_left[0]  + espessura_lobo_tras, A_left[1]];
    B_base  = [A_base[0], espessura_base_tras];
    B_tail  = A_tail + (espessura_ponta / 0.92) * u_up;

    // 1. Parte frontal inferior (com ou sem berço na mesa)
    pts_frente_base = permitir_carregamento
        ? [ [0, 0], A_top ]
        : let(
            A_seat = s_seat * u_up,
            x_lip_in = A_seat[0] + profundidade_celular / sin(ang),
            P_lip_seat = [x_lip_in, esp_chao_berco],
            P_lip_in_top = P_lip_seat + altura_aba * u_up,
            r_lip = espessura_aba / 2,
            C_lip_top = P_lip_in_top + r_lip * u_out,
            P_lip_out_top = P_lip_in_top + espessura_aba * u_out,

            // Canto inferior direito arredondado encostando na mesa (Y = 0)
            x_out_bot = P_lip_out_top[0] + P_lip_out_top[1] * cos(ang) / sin(ang),
            r_canto = 2.0,
            d_tan = r_canto / tan(ang / 2),
            C_canto = [x_out_bot - d_tan, r_canto],

            canto_mesa = arco_pts(C_canto, r_canto, -90, 90 - ang, 10, true),
            topo_lip   = arco_pts(C_lip_top, r_lip, 90 - ang, 270 - ang, 12, true),

            f_r = min(1.8, altura_aba * 0.35),
            fillet_lip_seat = bezier_pts(
                P_lip_seat + f_r * u_up,
                P_lip_seat,
                P_lip_seat,
                P_lip_seat - [f_r, 0],
                8, true
            ),
            fillet_wall_seat = bezier_pts(
                A_seat + [f_r, 0],
                A_seat,
                A_seat,
                A_seat + f_r * u_up,
                8, true
            )
          )
          concat(canto_mesa, topo_lip, fillet_lip_seat, fillet_wall_seat, [A_top]);

    // 2. Curvas do contorno EXTERNO
    dy_r = A_peak[1] - A_top[1];
    out_up_r = bezier_pts(
        A_top,
        A_top + (0.56 * dy_r / sin(ang)) * u_up,
        [A_peak[0] + 0.56 * (A_top[0] - A_peak[0]), A_peak[1]],
        A_peak, 22, false
    );

    out_up_l1 = bezier_pts(
        A_peak,
        [A_peak[0] - 0.56 * (A_peak[0] - A_belly[0]), A_peak[1]],
        [A_belly[0], A_belly[1] + 0.58 * (A_peak[1] - A_belly[1])],
        A_belly, 20, false
    );

    out_up_l2 = bezier_pts(
        A_belly,
        [A_belly[0], A_belly[1] - 0.45 * (A_belly[1] - A_cleft[1])],
        [A_cleft[0] - 0.48 * (A_cleft[0] - A_belly[0]), A_cleft[1] + 0.32 * (A_belly[1] - A_cleft[1])],
        A_cleft, 20, false
    );

    dx_cl = A_cleft[0] - A_left[0];
    dy_cl = A_cleft[1] - A_left[1];
    out_lo_1 = bezier_pts(
        A_cleft,
        [A_cleft[0] - 0.50 * dx_cl, A_cleft[1] + 0.06 * H],
        [A_left[0], A_left[1] + 0.72 * dy_cl],
        A_left, 22, false
    );

    out_lo_2 = bezier_pts(
        A_left,
        [A_left[0], A_left[1] * 0.38],
        [A_base[0] - 0.56 * (A_base[0] - A_left[0]), 0.0],
        A_base, 20, false
    );

    dx_t = A_tail[0] - A_base[0];
    out_tail = bezier_pts(
        A_base,
        [A_base[0] + 0.42 * dx_t, 0.0],
        [A_tail[0] - 0.30 * dx_t, A_tail[1] * 0.45],
        A_tail, 18, false
    );

    // 3. Curvas do contorno INTERNO
    dy_ri = B_peak[1] - B_top[1];
    in_up_r = bezier_pts(
        B_top,
        B_top + (0.56 * dy_ri / sin(ang)) * u_up,
        [B_peak[0] + 0.56 * (B_top[0] - B_peak[0]), B_peak[1]],
        B_peak, 22, false
    );

    in_up_l1 = bezier_pts(
        B_peak,
        [B_peak[0] - 0.56 * (B_peak[0] - B_belly[0]), B_peak[1]],
        [B_belly[0], B_belly[1] + 0.58 * (B_peak[1] - B_belly[1])],
        B_belly, 20, false
    );

    in_up_l2 = bezier_pts(
        B_belly,
        [B_belly[0], B_belly[1] - 0.45 * (B_belly[1] - B_cleft[1])],
        [B_cleft[0] - 0.48 * (B_cleft[0] - B_belly[0]), B_cleft[1] + 0.32 * (B_belly[1] - B_cleft[1])],
        B_cleft, 20, false
    );

    dx_cli = B_cleft[0] - B_left[0];
    dy_cli = B_cleft[1] - B_left[1];
    in_lo_1 = bezier_pts(
        B_cleft,
        [B_cleft[0] - 0.54 * dx_cli, B_cleft[1] + 0.068 * H],
        [B_left[0], B_left[1] + 0.78 * dy_cli],
        B_left, 22, false
    );

    in_lo_2 = bezier_pts(
        B_left,
        [B_left[0], B_base[1] + 0.38 * (B_left[1] - B_base[1])],
        [B_base[0] - 0.56 * (B_base[0] - B_left[0]), B_base[1]],
        B_base, 20, false
    );

    dx_ti = B_tail[0] - B_base[0];
    in_tail = bezier_pts(
        B_base,
        [B_base[0] + 0.42 * dx_ti, B_base[1]],
        [B_tail[0] - 0.30 * dx_ti, B_base[1] + (B_tail[1] - B_base[1]) * 0.45],
        B_tail, 18, false
    );

    pts_externos = concat(pts_frente_base, out_up_r, out_up_l1, out_up_l2, out_lo_1, out_lo_2, out_tail);
    pts_internos = reverter(concat([B_bot_wall, B_top], in_up_r, in_up_l1, in_up_l2, in_lo_1, in_lo_2, in_tail));

    polygon(concat(pts_externos, pts_internos));
}

// ============================================================================
// Berço Elevado Delicado com Rasgo de Cabo a 45° (Sem Suportes)
// ============================================================================
module perfil_berco_elevado_2d() {
    D = profundidade_celular;
    H = altura_aba;
    e_lip = espessura_aba;
    r_lip = e_lip / 2;
    r_f = min(2.0, H * 0.38);

    p_ini = [[-1.8, 0], [D - r_f, 0]];
    curva_int = bezier_pts([D - r_f, 0], [D, 0], [D, 0], [D, r_f], 10, false);
    topo_aba  = arco_pts([D + r_lip, H], r_lip, 180, 0, 12, true);
    curva_ext_1 = bezier_pts(
        [D + e_lip, H],
        [D + e_lip, -esp_chao_berco * 0.2],
        [D + e_lip, -esp_chao_berco],
        [D * 0.52, -esp_chao_berco],
        16, false
    );
    curva_ext_2 = bezier_pts(
        [D * 0.52, -esp_chao_berco],
        [D * 0.14, -esp_chao_berco],
        [0, -esp_chao_berco - 2.6],
        [-1.8, -11.5],
        14, false
    );

    polygon(concat(p_ini, curva_int, topo_aba, curva_ext_1, curva_ext_2));
}

module recorte_cabo_3d() {
    meia = largura_rasgo_cabo / 2;
    v0 = -0.05;
    v_max = profundidade_celular + espessura_aba + 1.0;
    u_min = -12.5;
    u_max = altura_aba + espessura_aba / 2 + 1.0;

    // Rasgo na prateleira e na curva inferior (chanfro a 45° em Z)
    hull() {
        translate([v0, u_min, -meia])
            cube([0.05, -u_min + 0.02, 2 * meia]);
        translate([v_max, u_min, -(meia + v_max)])
            cube([0.05, -u_min + 0.02, 2 * (meia + v_max)]);
    }

    // Rasgo na trava frontal (chanfro a 45° em Z para subir sem suportes)
    hull() {
        translate([v0, 0, -meia])
            cube([0.05, 0.05, 2 * meia]);
        translate([v_max, 0, -(meia + v_max)])
            cube([0.05, 0.05, 2 * (meia + v_max)]);
        translate([v0, u_max, -(meia + u_max)])
            cube([0.05, 0.05, 2 * (meia + u_max)]);
        translate([v_max, u_max, -(meia + v_max + u_max)])
            cube([0.05, 0.05, 2 * (meia + v_max + u_max)]);
    }
}

module berco_elevado_3d() {
    P_berco = s_cabo * u_up;
    translate([P_berco[0], P_berco[1], largura_suporte / 2])
        rotate([0, 0, 90 - ang])
            difference() {
                linear_extrude(height = largura_suporte, center = true)
                    perfil_berco_elevado_2d();
                recorte_cabo_3d();
            }
}

// ============================================================================
// Módulos do Brasão 2D
// ============================================================================
module texto_reforcado(txt, tam, fonte, espacamento = 1.0, reforco = 0.15) {
    if (len(txt) > 0) {
        if (reforco > 0) {
            offset(r = reforco)
                text(txt, size = tam, font = fonte, halign = "center", valign = "center", spacing = espacamento);
        } else {
            text(txt, size = tam, font = fonte, halign = "center", valign = "center", spacing = espacamento);
        }
    }
}

module onda_decorativa(largura, amplitude, espessura, passos = 64) {
    for (i = [0 : passos - 1]) {
        u1 = -1 + 2 * (i / passos);
        u2 = -1 + 2 * ((i + 1) / passos);
        x1 = u1 * (largura / 2);
        x2 = u2 * (largura / 2);
        y1 = -amplitude * sin(u1 * 280);
        y2 = -amplitude * sin(u2 * 280);
        d1 = espessura * (0.65 + 0.35 * cos(u1 * 90));
        d2 = espessura * (0.65 + 0.35 * cos(u2 * 90));
        hull() {
            translate([x1, y1]) circle(d = d1, $fn = 18);
            translate([x2, y2]) circle(d = d2, $fn = 18);
        }
    }
}

module ornamento_coracao(s = 7) {
    r = s * 0.28;
    hull() {
        translate([-r * 0.9, r * 0.55]) circle(r = r, $fn = 28);
        translate([0, -s * 0.52]) circle(r = 0.25, $fn = 16);
    }
    hull() {
        translate([r * 0.9, r * 0.55]) circle(r = r, $fn = 28);
        translate([0, -s * 0.52]) circle(r = 0.25, $fn = 16);
    }
}

module ornamento_coroa(s = 8) {
    polygon(points = [
        [-s*0.44, -s*0.35], [ s*0.44, -s*0.35], [ s*0.58,  s*0.24],
        [ s*0.24, -s*0.02], [ 0,       s*0.38], [-s*0.24, -s*0.02],
        [-s*0.58,  s*0.24]
    ]);
    translate([-s*0.58, s*0.32]) circle(r = s*0.09, $fn = 18);
    translate([ 0,      s*0.47]) circle(r = s*0.11, $fn = 18);
    translate([ s*0.58, s*0.32]) circle(r = s*0.09, $fn = 18);
}

module ornamento_estrela(s = 7, pontas = 5) {
    r_ext = s * 0.54;
    r_int = s * 0.23;
    polygon([
        for (i = [0 : pontas * 2 - 1])
            let(r = (i % 2 == 0) ? r_ext : r_int,
                a = i * (180 / pontas) + 90)
            [r * cos(a), r * sin(a)]
    ]);
}

module ornamento_brilho(s = 7) {
    ornamento_estrela(s, pontas = 4);
    translate([-s*0.65, 0]) ornamento_estrela(s*0.45, pontas = 4);
    translate([ s*0.65, 0]) ornamento_estrela(s*0.45, pontas = 4);
}

module ornamento_flor(s = 7) {
    for (a = [0 : 60 : 300]) {
        rotate([0, 0, a])
        translate([s*0.26, 0])
        scale([1.15, 0.72])
        circle(r = s*0.22, $fn = 24);
    }
    circle(r = s*0.20, $fn = 24);
}

module desenhar_ornamento() {
    if (ornamento == "coracao")      ornamento_coracao(tam_ornamento);
    else if (ornamento == "coroa")   ornamento_coroa(tam_ornamento);
    else if (ornamento == "estrela") ornamento_estrela(tam_ornamento);
    else if (ornamento == "brilho")  ornamento_brilho(tam_ornamento);
    else if (ornamento == "flor")    ornamento_flor(tam_ornamento);
}

module bloco_textos() {
    if (estilo_topo == "inicial") {
        translate([0, y_topo])
            texto_reforcado(inicial_final, tam_inicial * escala_ref, fonte_topo, 1.0, engrossar_texto);
    } else if (estilo_topo == "subtitulo") {
        translate([0, y_topo])
            texto_reforcado(texto_topo, tam_subtitulo * escala_ref, fonte_topo, 1.05, engrossar_texto * 0.7);
    }

    tam_n = (estilo_topo == "nenhum") ? tam_nome * 1.18 : tam_nome;
    translate([0, y_nome])
        texto_reforcado(nome, tam_n * escala_ref, fonte_nome, espacamento_nome, engrossar_texto);
}

module anel_principal() {
    difference() {
        union() {
            difference() {
                circle(r = r_anel + espessura_anel / 2);
                circle(r = r_anel - espessura_anel / 2);
            }
            if (anel_duplo) {
                r_int = r_anel - espessura_anel - 1.1;
                difference() {
                    circle(r = r_int + 0.45);
                    circle(r = r_int - 0.45);
                }
            }
        }
        if (ornamento != "nenhum" && recortar_anel_no_ornamento) {
            translate([0, -r_anel])
                offset(r = 0.85)
                    desenhar_ornamento();
        }
    }
}

module arte_2d() {
    union() {
        anel_principal();
        bloco_textos();

        if (mostrar_onda) {
            difference() {
                translate([0, y_onda])
                    onda_decorativa(diametro_anel * extensao_onda, amplitude_onda, espessura_onda);
                offset(r = 0.75)
                    bloco_textos();
            }
        }

        if (ornamento != "nenhum") {
            translate([0, -r_anel])
                desenhar_ornamento();
        }
    }
}

module brasao_posicionado_3d() {
    M_frente = [
        [ 0, -cos(ang),  sin(ang), pos_frente[0] ],
        [ 0,  sin(ang),  cos(ang), pos_frente[1] ],
        [-1,  0,         0,        largura_suporte / 2 ],
        [ 0,  0,         0,        1 ]
    ];

    multmatrix(M_frente) {
        if (modo_relevo == "alto_relevo") {
            translate([0, 0, -0.8])
                linear_extrude(height = altura_relevo + 0.8)
                    arte_2d();
        } else {
            translate([0, 0, -altura_relevo])
                linear_extrude(height = altura_relevo + 0.8)
                    arte_2d();
        }
    }
}

// ============================================================================
// Montagem Final
// ============================================================================
module suporte_completo() {
    if (modo_relevo == "alto_relevo") {
        union() {
            linear_extrude(height = largura_suporte)
                perfil_coracao_2d();
            if (permitir_carregamento)
                berco_elevado_3d();
            brasao_posicionado_3d();
        }
    } else {
        difference() {
            union() {
                linear_extrude(height = largura_suporte)
                    perfil_coracao_2d();
                if (permitir_carregamento)
                    berco_elevado_3d();
            }
            brasao_posicionado_3d();
        }
    }
}

if (orientacao == "em_pe") {
    rotate([0, 0, -90])
        rotate([90, 0, 0])
            suporte_completo();
} else {
    suporte_completo();
}