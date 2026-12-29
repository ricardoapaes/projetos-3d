// ============================================================================
// Suporte Programador Sênior — Peça Única Inteiriça (Perfil "{" + "</>")
// ============================================================================

/* [Textos Personalizáveis] */
texto_titulo    = "SENIOR DEVELOPER";
texto_codigo    = "// WHILE (ALIVE) { CODE(); }";
texto_rodape    = "EST. 2010";
texto_binario   = "010110";
simbolo_central = "{/}";

/* [Tamanhos e Fontes (verifique em Ajuda > Lista de Fontes)] */
fonte_titulo    = "Liberation Sans:style=Bold";
fonte_codigo    = "Liberation Mono:style=Bold";
tam_titulo      = 3.6;       // [2.5:0.1:5.5]
tam_codigo      = 2.3;       // [1.8:0.1:4.0]
tam_rodape      = 3.1;       // [2.2:0.1:5.0]
tam_binario     = 3.0;       // [2.0:0.1:4.5]
tam_simbolo     = 10.5;      // [7.0:0.5:14.0]
// Ajuste entre 0.14 e 0.24 se algum traço fino sumir no bico 0.6 mm
engrossar_texto = 0.14;      // [0.0:0.02:0.35]

/* [Ícone Traseiro "</>" Integrado (Peça Única)] */
// "3d_vazado"          = </> em 3D aberto (igual à imagem; usar árvore só na mesa)
// "relevo_sem_suporte" = painel traseiro com </> em relevo (0 suportes)
// "nenhum"             = apenas o suporte em formato "{"
estilo_icone_traseiro    = "3d_vazado"; // [3d_vazado, relevo_sem_suporte, nenhum]
altura_icone_traseiro    = 34;          // [22:1:42]
espessura_icone_traseiro = 7.0;         // [5.0:0.5:10.0]
// Distância livre entre a haste inferior do "{" e o ícone "</>"
folga_icone_chave        = 7.0;         // [3.0:0.5:14.0]

/* [Formato da Chave "{" e Dimensões (mm)] */
altura_suporte       = 128;  // [105:1:160] Altura total da chave "{"
largura_suporte      = 78;   // [66:1:95]   Largura frontal (extrusão)
largura_chave        = 40;   // [28:1:54]   Profundidade/abertura do perfil "{"
espessura_parede     = 5.8;  // [4.5:0.2:7.5] Espessura do encosto frontal
espessura_chave      = 6.2;  // [4.5:0.2:8.0] Espessura das hastes da chave "{"
// false = ponta inferior da "{" aberta para frente | true = liga até a parede frontal
base_fechada         = false;
angulo_inclinacao    = 68;   // [60:1:75]   Inclinação do celular
profundidade_celular = 13.0; // [10.0:0.5:17.5] Espaço para celular + capinha
altura_aba           = 9.0;  // [6.0:0.5:13.0]  Altura da trava frontal
espessura_aba        = 4.6;  // [3.6:0.2:6.0]   Espessura da trava frontal

/* [Estilo da Arte Frontal] */
// baixo_relevo = gravado para dentro | alto_relevo = relevo para fora
modo_relevo         = "baixo_relevo"; // [baixo_relevo, alto_relevo]
profundidade_relevo = 0.8;            // [0.5:0.1:1.4]
diametro_arte       = 54;             // [42:1:62]
espessura_traco_pcb = 1.10;           // [0.80:0.05:1.6] Largura das trilhas e ícones
mostrar_icones_topo = true;           // Binário + Terminal >_ + Café
mostrar_trilhas_pcb = true;           // Trilhas PCB externas e internas com pads
ajuste_y_arte       = 2.0;            // [-15:0.5:15]

/* [Passagem de Cabo (Sem Suportes)] */
permitir_cabo      = true;
largura_rasgo_cabo = 15;     // [12:1:22] Largura do túnel central
altura_arco_cabo   = 22;     // [16:1:32] Altura do arco na parede frontal

/* [Visualização e Exportação] */
// "em_pe"     = para conferir o visual e os textos no F5
// "impressao" = deitado de lado na mesa, pronto para F6 e exportar STL único
orientacao = "em_pe"; // [em_pe, impressao]

$fn = 64;

// ============================================================================
// Cálculos Geométricos do Perfil "{" e do Ícone Traseiro "</>"
// ============================================================================
ang = angulo_inclinacao;
u_up  = [-cos(ang), sin(ang)];
u_out = [ sin(ang), cos(ang)];

H        = altura_suporte;
t_frente = espessura_parede;
t_stem   = espessura_chave;
t_hook   = max(3.8, espessura_chave * 0.84);
t_beak_x = espessura_chave * 1.18;
t_cradle = espessura_parede;

// Trecho plano da parede frontal (face externa passa em [0, 0])
y_top_reta = H - 20;
s_top = y_top_reta / sin(ang);
A_top = s_top * u_up;
B_top = A_top - t_frente * u_out;

// Posição horizontal da chave "{"
x_out_H     = -H / tan(ang);
x_in_cross  = B_top[0] - (H - t_hook - B_top[1]) / tan(ang);
x_brace_top = min(x_out_H, x_in_cross) - 4.0;

// Proporções tipográficas da chave "{"
w_hook = largura_chave * 0.44;
w_beak = largura_chave * 0.56;
x_stem = x_brace_top - w_hook;
x_beak = x_stem - w_beak;
y_mid  = H * 0.50;
h_hook = min(H * 0.19, w_hook * 1.45);
h_beak = H * 0.155;

// Posição do conjunto traseiro "</>" sob o bico do "{" (sem colidir com a curva)
esp_base_traseira = min(4.2, t_hook - 0.3);
x_icone_frente    = x_stem - folga_icone_chave;
x_icone_costas    = x_icone_frente - espessura_icone_traseiro;
x_base_fim        = x_icone_costas - 4.0;

y_limite_bico = y_mid - h_beak - esp_base_traseira - 3.5;
h_ic_real     = min(altura_icone_traseiro, max(18, y_limite_bico));
escala_ic     = min(h_ic_real / 34.0, (largura_suporte - 12.0) / 58.0);

// Centralização vertical automática da arte na face frontal
s_min_arte = permitir_cabo ? (altura_arco_cabo + 5.0) : (t_cradle + 6.0);
s_med_arte = (s_min_arte + s_top) / 2 + ajuste_y_arte;
pos_frente = s_med_arte * u_up;

escala_arte = diametro_arte / 56.0;

// ============================================================================
// Funções Auxiliares de Curvas 2D
// ============================================================================
function bezier3(p0, p1, p2, p3, t) =
    let(u = 1 - t)
    u*u*u*p0 + 3*u*u*t*p1 + 3*u*t*t*p2 + t*t*t*p3;

function bezier_pts(p0, p1, p2, p3, passos = 20, incluir_ini = true) = [
    for (i = [incluir_ini ? 0 : 1 : passos])
        bezier3(p0, p1, p2, p3, i / passos)
];

function arco_pts(c, r, a_ini, a_fim, passos = 14, incluir_ini = true) = [
    for (i = [incluir_ini ? 0 : 1 : passos])
        let(a = a_ini + (a_fim - a_ini) * i / passos)
        [c[0] + r * cos(a), c[1] + r * sin(a)]
];

function reverter(lista) =
    len(lista) > 0 ? [for (i = [len(lista) - 1 : -1 : 0]) lista[i]] : [];

module trilha_2d(pts, esp) {
    for (i = [0 : len(pts) - 2]) {
        hull() {
            translate(pts[i])     circle(d = esp, $fn = 20);
            translate(pts[i + 1]) circle(d = esp, $fn = 20);
        }
    }
}

// ============================================================================
// Perfil 2D Inteiriço em Formato de Chave "{"
// ============================================================================
module perfil_suporte_2d() {
    D     = profundidade_celular;
    H_aba = altura_aba;
    t_aba = espessura_aba;
    r_lip = t_aba / 2;

    A_seat          = t_cradle * u_up;
    P_lip_in_bot    = A_seat + D * u_out;
    P_lip_in_top    = P_lip_in_bot + H_aba * u_up;
    C_lip_top       = P_lip_in_top + r_lip * u_out;
    P_cradle_corner = (D + t_aba) * u_out;

    r_ext = min(5.5, (D + t_aba) * 0.35);
    C_ext = P_cradle_corner - r_ext * u_out + r_ext * u_up;
    r_in1 = min(2.6, H_aba * 0.35);
    r_in2 = min(2.6, D * 0.25);

    canto_cradle_ext = arco_pts(C_ext, r_ext, -ang, 90 - ang, 14, true);
    topo_lip         = arco_pts(C_lip_top, r_lip, 90 - ang, 270 - ang, 14, true);
    fillet_lip_in    = bezier_pts(P_lip_in_bot + r_in1 * u_up, P_lip_in_bot, P_lip_in_bot, P_lip_in_bot - r_in1 * u_out, 10, true);
    fillet_seat_in   = bezier_pts(A_seat + r_in2 * u_out, A_seat, A_seat, A_seat + r_in2 * u_up, 10, true);

    // Contorno EXTERNO da chave "{"
    A_peak      = [x_brace_top, H];
    A_ustem_top = [x_stem, H - h_hook];
    A_ustem_bot = [x_stem, y_mid + h_beak];
    A_beak_top  = [x_beak, y_mid + 0.8];
    A_beak_tip  = [x_beak - 0.6, y_mid];
    A_beak_bot  = [x_beak, y_mid - 0.8];
    A_lstem_top = [x_stem, y_mid - h_beak];
    A_lstem_bot = [x_stem, h_hook];
    A_bot_brace = [x_brace_top, 0];

    P1_out_top = A_top + (0.60 * (H - y_top_reta) / sin(ang)) * u_up;
    P2_out_top = [min(P1_out_top[0] - 1.5, (P1_out_top[0] + x_brace_top) / 2), H];
    out_top_arch = bezier_pts(A_top, P1_out_top, P2_out_top, A_peak, 18, false);

    out_uhook = bezier_pts(
        A_peak,
        [x_brace_top - 0.62 * w_hook, H],
        [x_stem, H - 0.35 * h_hook],
        A_ustem_top, 18, false
    );
    out_ubeak = bezier_pts(
        A_ustem_bot,
        [x_stem, y_mid + 0.35 * h_beak],
        [x_stem - 0.55 * w_beak, y_mid + 0.12 * h_beak],
        A_beak_top, 18, false
    );
    out_lbeak = bezier_pts(
        A_beak_bot,
        [x_stem - 0.55 * w_beak, y_mid - 0.12 * h_beak],
        [x_stem, y_mid - 0.35 * h_beak],
        A_lstem_top, 18, false
    );
    out_lhook = bezier_pts(
        A_lstem_bot,
        [x_stem, 0.35 * h_hook],
        [x_brace_top - 0.62 * w_hook, 0],
        A_bot_brace, 18, false
    );

    // Contorno INTERNO da chave "{"
    x_stem_in   = x_stem + t_stem;
    x_beak_in   = x_beak + t_beak_x;
    w_hook_in   = max(6.0, x_brace_top - x_stem_in);
    w_beak_in   = max(8.0, x_stem_in - x_beak_in);

    B_peak      = [x_brace_top, H - t_hook];
    B_ustem_top = [x_stem_in, H - h_hook];
    B_ustem_bot = [x_stem_in, y_mid + h_beak + t_stem * 0.30];
    B_beak      = [x_beak_in, y_mid];
    B_lstem_top = [x_stem_in, y_mid - h_beak - t_stem * 0.30];
    B_lstem_bot = [x_stem_in, h_hook];
    B_bot_brace = [x_brace_top, t_hook];

    P1_in_top = B_top + (0.60 * (H - t_hook - B_top[1]) / sin(ang)) * u_up;
    P2_in_top = [min(P1_in_top[0] - 1.2, (P1_in_top[0] + x_brace_top) / 2), H - t_hook];
    in_top_arch = bezier_pts(B_top, P1_in_top, P2_in_top, B_peak, 18, false);

    in_uhook = bezier_pts(
        B_peak,
        [x_brace_top - 0.60 * w_hook_in, H - t_hook],
        [x_stem_in, H - t_hook - 0.35 * (h_hook - t_hook)],
        B_ustem_top, 18, false
    );
    in_ubeak = bezier_pts(
        B_ustem_bot,
        [x_stem_in, y_mid + 0.45 * h_beak],
        [x_stem_in - 0.50 * w_beak_in, y_mid + 0.25 * h_beak],
        B_beak, 18, false
    );
    in_lbeak = bezier_pts(
        B_beak,
        [x_stem_in - 0.50 * w_beak_in, y_mid - 0.25 * h_beak],
        [x_stem_in, y_mid - 0.45 * h_beak],
        B_lstem_top, 18, false
    );
    in_lhook = bezier_pts(
        B_lstem_bot,
        [x_stem_in, t_hook + 0.35 * (h_hook - t_hook)],
        [x_brace_top - 0.60 * w_hook_in, t_hook],
        B_bot_brace, 18, false
    );

    if (base_fechada) {
        r_m = min(5.5, (D + t_aba - r_ext) * 0.7);
        fillet_mesa = bezier_pts([-r_m, 0], [0, 0], [0, 0], r_m * u_out, 10, true);

        pts_ext = concat(
            fillet_mesa, canto_cradle_ext, topo_lip, fillet_lip_in, fillet_seat_in,
            [A_top], out_top_arch, out_uhook, [A_ustem_bot], out_ubeak,
            [A_beak_tip, A_beak_bot], out_lbeak, [A_lstem_bot], out_lhook
        );

        x_front_in_base = -t_hook / tan(ang) - t_frente / sin(ang);
        B_corner = [x_front_in_base, t_hook];
        r_in_b = 4.5;
        fillet_in_base = bezier_pts(
            B_corner - [r_in_b, 0], B_corner, B_corner, B_corner + r_in_b * u_up, 10, true
        );

        pts_int = concat(
            fillet_in_base, [B_top], in_top_arch, in_uhook, [B_ustem_bot],
            in_ubeak, in_lbeak, [B_lstem_bot], in_lhook
        );

        difference() {
            polygon(pts_ext);
            polygon(pts_int);
        }
    } else {
        x_front_in_0 = -t_frente / sin(ang);
        B_front_bot_open = [x_front_in_0, 0];

        r_m = min(3.0, abs(x_front_in_0) * 0.5);
        fillet_mesa = bezier_pts([-r_m, 0], [0, 0], [0, 0], r_m * u_out, 8, true);

        ext_tip = min(16.0, max(2.0, (x_front_in_0 - x_brace_top) - 18.0));
        A_open_tip = [x_brace_top + ext_tip, 0];
        B_open_tip = [x_brace_top + ext_tip - 1.2, t_hook * 0.85];

        pts_ext = concat(
            [B_front_bot_open], fillet_mesa, canto_cradle_ext, topo_lip,
            fillet_lip_in, fillet_seat_in, [A_top], out_top_arch, out_uhook,
            [A_ustem_bot], out_ubeak, [A_beak_tip, A_beak_bot], out_lbeak,
            [A_lstem_bot], out_lhook, [A_open_tip]
        );

        pts_int = concat(
            [B_top], in_top_arch, in_uhook, [B_ustem_bot],
            in_ubeak, in_lbeak, [B_lstem_bot], in_lhook, [B_open_tip]
        );

        polygon(concat(pts_ext, reverter(pts_int)));
    }
}

// ============================================================================
// Conjunto Traseiro Integrado "</>" (Base Contínua + Símbolo)
// ============================================================================
module base_traseira_2d() {
    r_b = min(1.8, esp_base_traseira * 0.45);
    hull() {
        translate([x_base_fim, 0])
            square([r_b, r_b]);
        translate([x_base_fim + r_b, esp_base_traseira - r_b])
            circle(r = r_b, $fn = 20);
        translate([x_brace_top + 1.5, 0])
            square([0.2, esp_base_traseira]);
    }
}

module simbolo_code_2d(solda_base = true) {
    y_bot = solda_base ? -1.5 : 0.0;

    // "<" (braços a 45° exatos)
    polygon([
        [-15.0, y_bot], [-15.0,  0.0], [-29.0, 14.0], [-15.0, 28.0],
        [-12.0, 25.0],  [-23.0, 14.0], [ -9.0,  0.0], [ -9.0, y_bot]
    ]);

    // "/"
    polygon([
        [-5.4, y_bot], [-1.0, y_bot], [6.2, 34.0], [1.8, 34.0]
    ]);

    // ">"
    mirror([1, 0, 0])
        polygon([
            [-15.0, y_bot], [-15.0,  0.0], [-29.0, 14.0], [-15.0, 28.0],
            [-12.0, 25.0],  [-23.0, 14.0], [ -9.0,  0.0], [ -9.0, y_bot]
        ]);
}

module icone_traseiro_3d() {
    if (estilo_icone_traseiro == "3d_vazado") {
        // Base traseira fundida ao "{"
        linear_extrude(height = largura_suporte)
            base_traseira_2d();

        // "</>" em pé, lendo corretamente de trás para frente
        translate([x_icone_frente, esp_base_traseira, largura_suporte / 2])
            rotate([0, -90, 0])
                linear_extrude(height = espessura_icone_traseiro)
                    scale([escala_ic, escala_ic])
                        simbolo_code_2d(true);

    } else if (estilo_icone_traseiro == "relevo_sem_suporte") {
        // Painel traseiro contínuo em Z (100% sem suportes) + "</>" em alto-relevo
        y_painel_topo = min(esp_base_traseira + h_ic_real + 5.0, y_mid - h_beak - 2.0);
        r_topo = espessura_icone_traseiro / 2;

        linear_extrude(height = largura_suporte) {
            base_traseira_2d();
            hull() {
                translate([x_icone_costas, 0])
                    square([espessura_icone_traseiro, esp_base_traseira]);
                translate([x_icone_costas + r_topo, y_painel_topo - r_topo])
                    circle(r = r_topo, $fn = 24);
            }
        }

        // Alto-relevo de 1.2 mm na face traseira (imprime sem suportes)
        y_ic_relevo = esp_base_traseira + max(1.0, (y_painel_topo - esp_base_traseira - 34 * escala_ic) / 2);
        translate([x_icone_costas + 0.4, y_ic_relevo, largura_suporte / 2])
            rotate([0, -90, 0])
                linear_extrude(height = 1.6)
                    scale([escala_ic * 0.92, escala_ic * 0.92])
                        simbolo_code_2d(false);
    }
}

// ============================================================================
// Recorte do Cabo (45° na trava frontal + arco na parede — sem suportes)
// ============================================================================
module recorte_cabo_3d() {
    meia      = largura_rasgo_cabo / 2;
    u_floor   = t_cradle;
    u_arch    = max(u_floor + meia + 2.0, altura_arco_cabo);
    u_lip_top = u_floor + altura_aba + espessura_aba + 2.0;
    v_in      = -t_frente - 2.0;
    v_lip_out = profundidade_celular + espessura_aba + 2.0;

    translate([0, 0, largura_suporte / 2])
        rotate([0, 0, 90 - ang]) {
            h_reto = max(0.2, (u_arch - meia) - u_floor);
            translate([v_in, u_floor, -meia])
                cube([-v_in + 0.6, h_reto, 2 * meia]);
            translate([v_in, u_arch - meia, 0])
                rotate([0, 90, 0])
                    cylinder(r = meia, h = -v_in + 0.6, $fn = 36);

            du = u_lip_top - u_floor;
            hull() {
                translate([-0.1, u_floor, -meia])
                    cube([v_lip_out + 0.1, 0.05, 2 * meia]);
                translate([-0.1, u_lip_top, -(meia + du)])
                    cube([v_lip_out + 0.1, 0.05, 2 * (meia + du)]);
            }
        }
}

// ============================================================================
// Arte Frontal 2D (Brasão Programador Sênior + Circuito PCB)
// ============================================================================
module texto_dev(txt, tam, fonte, reforco = 0.14) {
    if (len(txt) > 0) {
        if (reforco > 0) {
            offset(r = reforco)
                text(txt, size = tam, font = fonte, halign = "center", valign = "center");
        } else {
            text(txt, size = tam, font = fonte, halign = "center", valign = "center");
        }
    }
}

module trilha_pcb(pts, esp, pad = true) {
    trilha_2d(pts, esp);
    if (pad) {
        translate(pts[len(pts) - 1])
            circle(d = esp * 2.15, $fn = 20);
    }
}

module icone_terminal(esp) {
    w = 10.6;
    h = 8.4;
    difference() {
        offset(r = 1.0) square([w - 2, h - 2], center = true);
        offset(r = 0.4) square([w - 2 - esp * 1.6, h - 2 - esp * 1.6], center = true);
    }
    translate([0, h / 2 - 2.3])
        square([w - 0.6, esp * 0.85], center = true);
    trilha_2d([[-3.0, 0.2], [-1.0, -1.1], [-3.0, -2.4]], esp * 0.9);
    trilha_2d([[ 0.2, -2.4], [ 2.8, -2.4]], esp * 0.9);
}

module icone_cafe(esp) {
    difference() {
        union() {
            translate([0, -1.2])
                offset(r = 1.4) square([4.4, 4.0], center = true);
            translate([0, 0.7])
                square([7.2, 2.2], center = true);
        }
        translate([0, -0.6])
            offset(r = 0.7) square([4.4 - esp * 1.5, 4.4 - esp * 1.2], center = true);
        translate([0, 1.5])
            square([7.2 - esp * 1.8, 2.2], center = true);
    }
    translate([3.6, -0.6])
        difference() {
            circle(r = 2.0, $fn = 24);
            circle(r = 2.0 - esp * 0.95, $fn = 24);
            translate([-2.5, 0]) square([5, 5], center = true);
        }
    trilha_2d([[-4.2, -4.6], [4.2, -4.6]], esp * 0.95);
    trilha_2d([[-1.3, 3.0], [-1.8, 4.3], [-1.0, 5.5]], esp * 0.75);
    trilha_2d([[ 1.3, 3.0], [ 0.8, 4.3], [ 1.6, 5.5]], esp * 0.75);
}

module trilhas_externas_quadrante(esp) {
    trilha_pcb([[14.0, 24.0], [18.5, 29.5], [18.5, 36.5]], esp);
    trilha_pcb([[18.5, 20.5], [24.0, 26.5], [24.0, 35.0]], esp);
    trilha_pcb([[22.5, 16.0], [28.5, 22.0], [32.5, 22.0]], esp);
    trilha_pcb([[25.2, 11.0], [31.5, 16.0], [31.5, 19.0]], esp);
}

module trilhas_internas_lado(esp) {
    trilha_pcb([[10.8,  3.8], [16.5,  3.8], [19.0,  5.6], [21.5,  5.6]], esp * 0.9);
    trilha_pcb([[11.2,  1.2], [22.2,  1.2]], esp * 0.9);
    trilha_pcb([[10.8, -1.4], [16.5, -1.4], [19.0, -3.2], [21.5, -3.2]], esp * 0.9);
}

module arte_programador_2d() {
    esp = espessura_traco_pcb / escala_arte;

    scale([escala_arte, escala_arte])
    union() {
        difference() {
            circle(r = 28.0);
            circle(r = 28.0 - esp * 1.15);
        }
        difference() {
            circle(r = 25.3);
            circle(r = 25.3 - esp * 0.9);
        }

        if (mostrar_trilhas_pcb) {
            trilhas_externas_quadrante(esp);
            mirror([1, 0, 0]) trilhas_externas_quadrante(esp);
            mirror([0, 1, 0]) trilhas_externas_quadrante(esp);
            mirror([1, 0, 0]) mirror([0, 1, 0]) trilhas_externas_quadrante(esp);

            trilhas_internas_lado(esp);
            mirror([1, 0, 0]) trilhas_internas_lado(esp);
        }

        if (mostrar_icones_topo) {
            translate([-13.2, 12.2])
                texto_dev(texto_binario, tam_binario / escala_arte, fonte_codigo, engrossar_texto / escala_arte);
            translate([0, 15.2])
                icone_terminal(esp);
            translate([12.4, 12.2])
                icone_cafe(esp);
        }

        translate([0, 1.5])
            texto_dev(simbolo_central, tam_simbolo / escala_arte, fonte_codigo, (engrossar_texto + 0.08) / escala_arte);

        translate([0, -7.8])
            texto_dev(texto_titulo, tam_titulo / escala_arte, fonte_titulo, engrossar_texto / escala_arte);

        translate([0, -13.0])
            texto_dev(texto_codigo, tam_codigo / escala_arte, fonte_codigo, engrossar_texto / escala_arte);

        translate([0, -18.8])
            texto_dev(texto_rodape, tam_rodape / escala_arte, fonte_titulo, engrossar_texto / escala_arte);
    }
}

module arte_posicionada_3d() {
    M_frente = [
        [ 0, -cos(ang),  sin(ang), pos_frente[0] ],
        [ 0,  sin(ang),  cos(ang), pos_frente[1] ],
        [-1,  0,         0,        largura_suporte / 2 ],
        [ 0,  0,         0,        1 ]
    ];

    multmatrix(M_frente) {
        if (modo_relevo == "baixo_relevo") {
            translate([0, 0, -profundidade_relevo])
                linear_extrude(height = profundidade_relevo + 1.0)
                    arte_programador_2d();
        } else {
            translate([0, 0, -0.8])
                linear_extrude(height = profundidade_relevo + 0.8)
                    arte_programador_2d();
        }
    }
}

// ============================================================================
// Montagem Final (Peça Única Inteiriça)
// ============================================================================
module suporte_completo() {
    difference() {
        union() {
            linear_extrude(height = largura_suporte)
                perfil_suporte_2d();
            icone_traseiro_3d();
            if (modo_relevo == "alto_relevo")
                arte_posicionada_3d();
        }
        if (modo_relevo == "baixo_relevo")
            arte_posicionada_3d();
        if (permitir_cabo)
            recorte_cabo_3d();
    }
}

if (orientacao == "em_pe") {
    rotate([0, 0, -90])
        rotate([90, 0, 0])
            suporte_completo();
} else {
    suporte_completo();
}