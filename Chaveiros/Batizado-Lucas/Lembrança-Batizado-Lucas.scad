// =========================================================
// Lembrança de Batizado - Anjinho do Topper na Nuvem
// Lucas - 13/12/2026
// =========================================================

// Se baixar o arquivo da fonte (ex: Pacifico-Regular.ttf) na mesma pasta do .scad,
// descomente a linha abaixo:
// use <Pacifico-Regular.ttf>

// Use 48 para preview rápido (F5) e 64 para exportar o STL final (F6)
$fn = 48;

// --- Personalização ---
nome           = "Lucas";
data_batizado  = "";

// "Pacifico" ou "Lobster" fica praticamente idêntica ao "Lucas" do topper.
// Se não tiver instalada no sistema, troque por "Fredoka:style=Bold" ou "Liberation Sans:style=Bold".
fonte_nome     = "Pacifico:style=Regular";
fonte_data     = "Liberation Sans:style=Bold";

tamanho_nome   = 10.0;
tamanho_data   = 3.5;

// --- Opções do Modelo ---
com_argola     = true;  // true = pingente/enfeite | false = ímã ou aplique sem argola
brilho_olhos   = true;  // Pontinho de brilho dentro dos olhinhos (como no topper)
borda_nuvem    = true;  // Contorno suave em relevo na nuvem

// --- Escala e Acabamento ---
// Tamanho padrão: ~70 mm (largura) x ~97 mm (altura) x ~4.2 mm (espessura)
escala_geral   = 1.0;
camadas_borda  = 5;     // Arredondamento do relevo esculpido (5 a 7)
z_base         = 1.4;   // Base sólida (contorno externo estilo topper)

// =========================================================
// Funções e Módulos Auxiliares
// =========================================================

function bezier2(t, p0, p1, p2) =
    (1 - t) * (1 - t) * p0 + 2 * (1 - t) * t * p1 + t * t * p2;

module curva_suave(p0, p1, p2, esp = 0.8, passos = 14) {
    for (i = [0 : passos - 1]) {
        t1 = i / passos;
        t2 = (i + 1) / passos;
        hull() {
            translate(bezier2(t1, p0, p1, p2)) circle(d = esp);
            translate(bezier2(t2, p0, p1, p2)) circle(d = esp);
        }
    }
}

module arco_suave(r, esp, a1, a2, passos = 16) {
    for (i = [0 : passos - 1]) {
        ang1 = a1 + (a2 - a1) * i / passos;
        ang2 = a1 + (a2 - a1) * (i + 1) / passos;
        hull() {
            translate([r * cos(ang1), r * sin(ang1)]) circle(d = esp);
            translate([r * cos(ang2), r * sin(ang2)]) circle(d = esp);
        }
    }
}

module coracao_2d(tam = 1.6) {
    union() {
        hull() {
            translate([-tam * 0.45, tam * 0.25]) circle(r = tam * 0.52);
            translate([0, -tam * 0.85]) circle(r = tam * 0.12);
        }
        hull() {
            translate([tam * 0.45, tam * 0.25]) circle(r = tam * 0.52);
            translate([0, -tam * 0.85]) circle(r = tam * 0.12);
        }
    }
}

// Relevo esculpido com bordas arredondadas (efeito almofadado)
module relevo_suave(h, r_borda = 0.55, camadas = camadas_borda) {
    r      = min(r_borda, h * 0.95);
    h_reto = h - r;
    eps    = 0.02;

    union() {
        if (h_reto > 0.01) {
            linear_extrude(height = h_reto + eps)
                children();
        }
        if (r > 0.01) {
            for (i = [0 : camadas - 1]) {
                t0    = i / camadas;
                t1    = (i + 1) / camadas;
                z0    = h_reto + r * sin(90 * t0);
                z1    = h_reto + r * sin(90 * t1);
                t_mid = (t0 + t1) / 2;
                dr    = r * (1 - cos(90 * t_mid));

                translate([0, 0, max(0, z0 - eps)])
                    linear_extrude(height = (z1 - z0) + eps)
                        offset(r = -dr)
                            children();
            }
        }
    }
}

// =========================================================
// Geometria 2D do Anjinho (estilo Topper)
// =========================================================

// --- Argola e Auréola ---
module argola_2d() {
    if (com_argola) {
        translate([0, 44.6]) circle(r = 4.0);
    }
}

module furo_argola_2d() {
    if (com_argola) {
        translate([0, 44.6]) circle(r = 2.0); // Furo de 4.0 mm para fita ou cordão
    }
}

module aureola_ext_2d() {
    translate([0, 37.2]) scale([11.4, 4.6]) circle(r = 1);
}

module aureola_furo_2d() {
    translate([0, 37.2]) scale([7.2, 1.9]) circle(r = 1);
}

module aureola_2d() {
    difference() {
        aureola_ext_2d();
        aureola_furo_2d();
    }
}

// --- Cabeça (bochechuda/chibi), Orelhas e Rosto ---
module cabeca_2d() {
    hull() {
        translate([ 0.0, 22.0]) circle(r = 10.6); // Testa
        translate([-5.0, 16.8]) circle(r =  7.6); // Bochecha esquerda
        translate([ 5.0, 16.8]) circle(r =  7.6); // Bochecha direita
        translate([ 0.0, 15.2]) circle(r =  6.6); // Queixo suave
    }
}

module orelhas_2d() {
    for (s = [-1, 1]) {
        translate([s * 12.6, 17.5])
            scale([0.9, 1.2])
                circle(r = 2.5);
    }
}

module entalhe_orelhas_2d() {
    for (s = [-1, 1]) {
        translate([s * 12.9, 17.4])
            scale([0.75, 1.1])
                circle(r = 1.15);
    }
}

module olhos_entalhe_2d() {
    difference() {
        union() {
            for (s = [-1, 1]) {
                translate([s * 5.2, 17.4])
                    scale([1.45, 1.95])
                        circle(r = 1);
            }
        }
        // Pontinho de brilho interno dos olhos (como no desenho)
        if (brilho_olhos) {
            for (s = [-1, 1]) {
                translate([s * 5.2 - 0.45, 18.0])
                    circle(d = 0.85);
            }
        }
    }
}

module sobrancelhas_e_sorriso_2d() {
    // Sobrancelhas arqueadas
    for (s = [-1, 1]) {
        scale([s, 1])
            translate([5.0, 19.2])
                arco_suave(r = 2.2, esp = 0.85, a1 = 48, a2 = 132);
    }
    // Sorriso delicado
    translate([0, 14.8])
        arco_suave(r = 2.3, esp = 0.85, a1 = 212, a2 = 328);
}

// --- Cabelinho de Menino (Repicado com Mechas e Franja Lateral) ---
module cabelo_menino_2d() {
    union() {
        // Volume principal do topo
        difference() {
            translate([0, 22.8]) scale([1.14, 0.88]) circle(r = 12.0);
            translate([0, 15.6]) scale([1.06, 0.96]) circle(r = 11.4);
            translate([0,  8.5]) square([36, 20.5], center = true);
        }

        // Costeletas curtas na frente das orelhas
        for (s = [-1, 1]) {
            scale([s, 1])
                hull() {
                    translate([11.2, 22.6]) circle(r = 1.9);
                    translate([11.4, 19.0]) circle(r = 1.2);
                }
        }

        // Mechinhas soltas na lateral esquerda (como no topper)
        hull() { translate([-12.2, 20.8]) circle(r = 1.9); translate([-14.8, 20.6]) circle(r = 0.95); }
        hull() { translate([-12.5, 24.0]) circle(r = 2.1); translate([-15.6, 24.8]) circle(r = 1.05); }
        hull() { translate([-11.2, 27.4]) circle(r = 2.1); translate([-14.0, 28.8]) circle(r = 1.05); }

        // Mechinhas soltas na lateral direita
        hull() { translate([ 12.2, 21.0]) circle(r = 1.9); translate([ 14.7, 21.4]) circle(r = 0.95); }
        hull() { translate([ 12.2, 25.0]) circle(r = 2.1); translate([ 15.0, 26.2]) circle(r = 1.05); }

        // Franja em camadas com pontinhas suaves sobre a testa
        hull() {
            translate([-9.8, 26.2]) circle(r = 2.4);
            translate([-6.8, 24.5]) circle(r = 1.9);
            translate([-4.4, 23.4]) circle(r = 0.95);
        }
        hull() {
            translate([-5.4, 27.8]) circle(r = 2.7);
            translate([-0.8, 25.2]) circle(r = 2.1);
            translate([ 2.2, 23.4]) circle(r = 0.95);
        }
        hull() {
            translate([ 1.2, 27.5]) circle(r = 2.5);
            translate([ 5.5, 25.0]) circle(r = 1.9);
            translate([ 8.2, 23.6]) circle(r = 0.95);
        }
        hull() {
            translate([ 7.2, 26.8]) circle(r = 2.1);
            translate([10.4, 24.0]) circle(r = 1.7);
            translate([11.4, 20.8]) circle(r = 1.1);
        }
    }
}

module fios_cabelo_2d() {
    // Sulcos esculpidos acompanhando o caimento dos fios
    curva_suave([-9.8, 26.5], [-4.5, 29.8], [ 1.8, 24.6], esp = 0.65);
    curva_suave([-7.5, 29.5], [-1.0, 32.0], [ 6.8, 26.8], esp = 0.65);
    curva_suave([-11.5, 24.2], [-8.0, 26.8], [-4.8, 24.4], esp = 0.60);
    curva_suave([ 1.8, 28.2], [ 6.2, 27.2], [ 9.5, 24.0], esp = 0.60);
    curva_suave([ 6.5, 29.8], [10.8, 28.0], [12.4, 23.2], esp = 0.60);
    curva_suave([-12.8, 21.8], [-11.5, 24.8], [-9.2, 27.8], esp = 0.55);
}

// --- Asas (5 penas principais + camada interna) ---
module asa_ext_lado_2d() {
    union() {
        // Pena 1 (superior curvada para cima até a altura das orelhas)
        hull() {
            translate([ 8.8,  8.8]) circle(r = 3.4);
            translate([21.2, 13.4]) circle(r = 4.1);
            translate([31.0, 17.2]) circle(r = 2.9);
        }
        // Pena 2
        hull() {
            translate([ 8.8,  6.2]) circle(r = 3.4);
            translate([21.6,  8.8]) circle(r = 3.9);
            translate([30.2, 10.2]) circle(r = 2.9);
        }
        // Pena 3
        hull() {
            translate([ 8.8,  3.6]) circle(r = 3.3);
            translate([20.2,  4.5]) circle(r = 3.7);
            translate([27.5,  4.2]) circle(r = 2.8);
        }
        // Pena 4
        hull() {
            translate([ 8.8,  1.2]) circle(r = 3.1);
            translate([18.2,  0.4]) circle(r = 3.4);
            translate([23.8, -1.0]) circle(r = 2.6);
        }
        // Pena 5 (inferior)
        hull() {
            translate([ 8.8, -0.8]) circle(r = 2.9);
            translate([15.5, -3.2]) circle(r = 3.0);
            translate([19.4, -5.0]) circle(r = 2.4);
        }
    }
}

module sulcos_asa_ext_lado_2d() {
    curva_suave([17.5, 10.0], [24.2, 11.8], [30.2, 13.6], esp = 0.80);
    curva_suave([17.0,  6.0], [23.2,  6.8], [28.6,  7.0], esp = 0.80);
    curva_suave([16.2,  2.2], [21.2,  1.8], [25.6,  1.2], esp = 0.80);
    curva_suave([14.8, -1.4], [18.4, -2.4], [21.6, -3.4], esp = 0.80);
}

module asa_int_lado_2d() {
    union() {
        hull() {
            translate([ 9.5,  8.6]) circle(r = 2.5);
            translate([19.2, 12.2]) circle(r = 2.7);
            translate([24.8, 14.5]) circle(r = 1.8);
        }
        hull() {
            translate([ 9.5,  6.0]) circle(r = 2.5);
            translate([18.8,  7.8]) circle(r = 2.6);
            translate([23.5,  8.4]) circle(r = 1.8);
        }
        hull() {
            translate([ 9.5,  3.4]) circle(r = 2.4);
            translate([17.2,  3.6]) circle(r = 2.4);
            translate([21.2,  3.0]) circle(r = 1.7);
        }
        hull() {
            translate([ 9.5,  0.8]) circle(r = 2.2);
            translate([15.2, -0.8]) circle(r = 2.1);
            translate([18.0, -2.0]) circle(r = 1.6);
        }
    }
}

module sulcos_asa_int_lado_2d() {
    curva_suave([13.2,  7.8], [18.5,  9.6], [23.5, 11.2], esp = 0.70);
    curva_suave([13.2,  4.8], [17.8,  5.4], [22.0,  5.6], esp = 0.70);
    curva_suave([12.8,  1.8], [16.2,  1.2], [19.4,  0.4], esp = 0.70);
}

module asas_ext_2d()        { for (s = [-1, 1]) scale([s, 1]) asa_ext_lado_2d(); }
module sulcos_asas_ext_2d() { for (s = [-1, 1]) scale([s, 1]) sulcos_asa_ext_lado_2d(); }
module asas_int_2d()        { for (s = [-1, 1]) scale([s, 1]) asa_int_lado_2d(); }
module sulcos_asas_int_2d() { for (s = [-1, 1]) scale([s, 1]) sulcos_asa_int_lado_2d(); }

// --- Túnica com Barra Ondulada, Gola, Pregas, Mangas, Mãos e Terço ---
module tunica_2d() {
    union() {
        hull() {
            translate([ -8.0,   8.0]) circle(r = 3.2);
            translate([  8.0,   8.0]) circle(r = 3.2);
            translate([-15.2, -14.2]) circle(r = 2.6);
            translate([ 15.2, -14.2]) circle(r = 2.6);
            translate([  0.0, -15.4]) circle(r = 3.0);
        }
        // Barra inferior com 3 ondas suaves (exatamente como no topper)
        translate([-12.2, -14.8]) circle(r = 4.2);
        translate([  0.0, -16.0]) circle(r = 4.8);
        translate([ 12.2, -14.8]) circle(r = 4.2);
    }
}

module faixa_barra_tunica_2d() {
    // Faixa ondulada acompanhando exatamente a curva da barra
    intersection() {
        offset(r = -0.3) tunica_2d();
        difference() {
            translate([0, 1.5]) tunica_2d();
            translate([0, 2.8]) tunica_2d();
        }
        translate([0, -20.5]) square([40, 13.5], center = true);
    }
}

module pregas_tunica_2d() {
    // Pregas suaves da túnica nas laterais do terço
    for (s = [-1, 1]) {
        scale([s, 1]) {
            curva_suave([ 5.8, -3.5], [ 7.0, -8.5], [ 8.2, -14.0], esp = 0.75);
            curva_suave([ 9.2, -3.5], [11.2, -8.2], [13.0, -13.0], esp = 0.75);
        }
    }
}

module gola_2d() {
    translate([0, 10.6])
        arco_suave(r = 4.6, esp = 1.35, a1 = 212, a2 = 328);
}

module mangas_2d() {
    for (s = [-1, 1]) {
        scale([s, 1])
            hull() {
                translate([ 7.8, 7.6]) circle(r = 2.7); // Ombro
                translate([10.5, 2.6]) circle(r = 3.2); // Cotovelo bufante
                translate([ 4.8, 1.8]) circle(r = 2.7); // Antebraço/punho
            }
    }
}

module punhos_2d() {
    for (s = [-1, 1]) {
        scale([s, 1])
            curva_suave([4.2, 4.6], [4.9, 1.8], [4.3, -1.0], esp = 1.35);
    }
}

module maos_rezando_2d() {
    for (s = [-1, 1]) {
        scale([s, 1])
            hull() {
                translate([0.9, 7.2]) circle(r = 1.0); // Pontinha dos dedos
                translate([2.3, 3.0]) circle(r = 1.8); // Lado da mão
                translate([2.0, 0.2]) circle(r = 1.5); // Base da palma
                translate([0.7, 0.4]) circle(r = 1.2); // Centro
            }
    }
}

module sulco_maos_2d() {
    curva_suave([0, -1.5], [0, 3.0], [0, 8.4], esp = 0.65);
}

module terco_e_cruz_2d() {
    union() {
        // Contas do terço descendo das mãozinhas
        translate([0, -2.0]) circle(r = 0.85);
        translate([0, -3.5]) circle(r = 0.85);
        translate([0, -5.0]) circle(r = 0.85);

        // Cruz delicada com pontas arredondadas
        offset(r = 0.25)
            offset(r = -0.25)
                union() {
                    translate([0, -9.5]) square([1.65, 7.0], center = true);
                    translate([0, -8.1]) square([5.2,  1.65], center = true);
                }
    }
}

// --- Pezinhos Descalços ---
module pezinhos_2d() {
    for (s = [-1, 1]) {
        scale([s, 1])
            hull() {
                translate([3.8, -18.5]) circle(r = 2.0);
                translate([4.9, -23.0]) circle(r = 2.45);
            }
    }
}

// --- Nuvem Fofinha com Nome, Data e Corações ---
module nuvem_2d() {
    union() {
        translate([-22.5, -35.5]) circle(r = 7.5);
        translate([-14.5, -31.0]) circle(r = 7.8);
        translate([  0.0, -30.5]) circle(r = 8.2);
        translate([ 14.5, -31.0]) circle(r = 7.8);
        translate([ 22.5, -35.5]) circle(r = 7.5);
        translate([-12.0, -37.2]) circle(r = 7.2);
        translate([  0.0, -37.5]) circle(r = 7.5);
        translate([ 12.0, -37.2]) circle(r = 7.2);
    }
}

module borda_nuvem_2d() {
    if (borda_nuvem) {
        difference() {
            offset(r = -0.3) nuvem_2d();
            offset(r = -1.4) nuvem_2d();
        }
    }
}

module texto_nome_2d() {
    translate([0, -33.8])
        text(nome, size = tamanho_nome, font = fonte_nome, halign = "center", valign = "center");
}

module texto_data_e_coracoes_2d() {
    translate([0, -38.5])
        text(data_batizado, size = tamanho_data, font = fonte_data, halign = "center", valign = "center");

    for (s = [-1, 1]) {
        translate([s * 18.8, -40.2])
            coracao_2d(tam = 1.6);
    }
}

// =========================================================
// Montagem 3D Esculpida
// =========================================================

module silhueta_completa_2d() {
    union() {
        argola_2d();
        aureola_ext_2d();
        cabeca_2d();
        orelhas_2d();
        cabelo_menino_2d();
        asas_ext_2d();
        tunica_2d();
        pezinhos_2d();
        nuvem_2d();
    }
}

module anjinho_topper_3d() {
    difference() {
        union() {
            // 1. Base traseira lisa com contorno estilo topper (+1.8 mm ao redor de tudo)
            linear_extrude(height = z_base + 0.05)
                offset(r = 1.8)
                    silhueta_completa_2d();

            // 2. Nuvem fofinha na base com moldura opcional
            translate([0, 0, z_base]) {
                relevo_suave(h = 1.10, r_borda = 0.50)
                    nuvem_2d();
                translate([0, 0, 1.00])
                    relevo_suave(h = 0.45, r_borda = 0.18, camadas = 3)
                        borda_nuvem_2d();
            }

            // 3. Asas - camada externa com sulcos das penas
            translate([0, 0, z_base])
                difference() {
                    relevo_suave(h = 1.10, r_borda = 0.48)
                        asas_ext_2d();
                    translate([0, 0, 0.55])
                        linear_extrude(height = 1.0)
                            sulcos_asas_ext_2d();
                }

            // 4. Asas - camada interna sobreposta
            translate([0, 0, z_base])
                difference() {
                    relevo_suave(h = 1.55, r_borda = 0.55)
                        asas_int_2d();
                    translate([0, 0, 1.00])
                        linear_extrude(height = 1.0)
                            sulcos_asas_int_2d();
                }

            // 5. Pezinhos descalços apoiados na frente da nuvem
            translate([0, 0, z_base])
                relevo_suave(h = 1.55, r_borda = 0.55)
                    pezinhos_2d();

            // 6. Túnica com pregas, gola e faixa ondulada da barra
            translate([0, 0, z_base]) {
                difference() {
                    relevo_suave(h = 1.25, r_borda = 0.50)
                        tunica_2d();
                    translate([0, 0, 0.80])
                        linear_extrude(height = 0.8)
                            pregas_tunica_2d();
                }
                translate([0, 0, 1.15])
                    relevo_suave(h = 0.50, r_borda = 0.20, camadas = 3)
                        union() {
                            faixa_barra_tunica_2d();
                            gola_2d();
                        }
            }

            // 7. Orelhinhas com entalhe interno
            translate([0, 0, z_base])
                difference() {
                    relevo_suave(h = 1.40, r_borda = 0.50)
                        orelhas_2d();
                    translate([0, 0, 0.90])
                        linear_extrude(height = 0.8)
                            entalhe_orelhas_2d();
                }

            // 8. Rostinho bochechudo com olhos (e brilho), sobrancelhas e sorriso
            translate([0, 0, z_base])
                difference() {
                    relevo_suave(h = 1.85, r_borda = 0.68)
                        cabeca_2d();
                    translate([0, 0, 1.15])
                        linear_extrude(height = 1.0)
                            olhos_entalhe_2d();
                    translate([0, 0, 1.25])
                        linear_extrude(height = 1.0)
                            sobrancelhas_e_sorriso_2d();
                }

            // 9. Auréola e argola
            translate([0, 0, z_base]) {
                relevo_suave(h = 1.95, r_borda = 0.60)
                    aureola_2d();
                relevo_suave(h = 1.80, r_borda = 0.55)
                    argola_2d();
            }

            // 10. Cabelinho repicado com sulcos dos fios
            translate([0, 0, z_base])
                difference() {
                    relevo_suave(h = 2.35, r_borda = 0.72)
                        cabelo_menino_2d();
                    translate([0, 0, 1.72])
                        linear_extrude(height = 1.0)
                            fios_cabelo_2d();
                }

            // 11. Mangas e punhos em relevo
            translate([0, 0, z_base]) {
                relevo_suave(h = 1.95, r_borda = 0.60)
                    mangas_2d();
                translate([0, 0, 1.80])
                    relevo_suave(h = 0.45, r_borda = 0.18, camadas = 3)
                        punhos_2d();
            }

            // 12. Mãozinhas rezando (destaque central)
            translate([0, 0, z_base])
                difference() {
                    relevo_suave(h = 2.65, r_borda = 0.75)
                        maos_rezando_2d();
                    translate([0, 0, 1.85])
                        linear_extrude(height = 1.1)
                            sulco_maos_2d();
                }

            // 13. Terço e cruz pendurados nas mãozinhas
            translate([0, 0, z_base + 1.15])
                relevo_suave(h = 0.85, r_borda = 0.20, camadas = 3)
                    terco_e_cruz_2d();

            // 14. Nome "Lucas", data "13/12/2026" e corações na nuvem
            // Sem chanfro no nome cursivo (r_borda = 0) para manter os traços grossos e perfeitos
            translate([0, 0, z_base + 1.05]) {
                linear_extrude(height = 1.00)
                    texto_nome_2d();
                relevo_suave(h = 0.90, r_borda = 0.10, camadas = 2)
                    texto_data_e_coracoes_2d();
            }
        }

        // Furo vazado da auréola (atravessa toda a peça)
        translate([0, 0, -1])
            linear_extrude(height = 12)
                aureola_furo_2d();

        // Furo vazado da argola superior
        translate([0, 0, -1])
            linear_extrude(height = 12)
                furo_argola_2d();
    }
}

scale([escala_geral, escala_geral, 1])
    anjinho_topper_3d();