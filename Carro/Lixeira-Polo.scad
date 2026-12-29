// =========================================================
// LIXEIRA AUTOMOTIVA LONGA COM PERFIL DO CONSOLE + TAMPA
// 100% sem suportes | Eixo da dobradiça com filamento 1.75mm
// =========================================================

// Escolha o que renderizar:
// "montado"      -> Visualização completa montada
// "teste_gancho" -> Fatia fina (6mm) do gancho para conferir a borda de 17mm
// "corpo"        -> Corpo principal longo (2 estágios)
// "gancho"       -> Gancho de encaixe (IMPRIMIR 2 UNIDADES)
// "aro"          -> Aro superior trava-sacola com dobradiça
// "tampa"        -> Tampa articulada que abre para cima
modo = "teste_perfil";

$fn = 64;

// --- 1. MEDIDAS DO CONSOLE ---
espessura_topo_borda = 1.3;  // Largura da crista arredondada no topo da borda
profundidade_gancho = 55.0;  // Quanto o gancho desce por dentro do porta-objetos
angulo_traseira     = 25.0;  // Inclinação da rampa superior do console
angulo_degrau_tras  = 8.0;   // Leve inclinação da parte inferior (abaixo do degrau)
espessura_gancho    = 4.2;   // Espessura estrutural do gancho

// --- 2. DIMENSÕES DA LIXEIRA (Estilo da simulação aprovada) ---
largura_lixeira   = 145.0; // Largura externa
profundidade_topo = 135.0; // Profundidade maior no topo (boca espaçosa)
profundidade_base = 55.0;  // Base mais estreita para liberar espaço dos pés
altura_lixeira    = 165.0; // Altura total (fica ~1,5cm acima do carpete)
altura_degrau     = 55.0;  // Altura da seção inferior (onde a frente afunila)
parede            = 2.6;   // Garante ~2.4mm reais nas paredes inclinadas

// --- 3. POSIÇÃO DOS GANCHOS (cabem dentro dos 100mm internos) ---
pos_x_gancho   = 32.0;  // Distância do centro (largura total externa = 80mm)
largura_gancho = 16.0;

// --- 4. FOLGAS DE IMPRESSÃO (PETG) ---
folga_encaixe = 0.35;   // Folga do gancho dentro do bolsão
folga_aro     = 0.45;   // Folga do aro sobre o corpo (já prevendo sacolinha)
folga_dobr    = 0.50;   // Folga lateral da dobradiça
diam_pino     = 2.20;   // Furo para eixo de filamento 1.75mm

// --- PARÂMETROS INTERNOS E GEOMETRIA DOS 3 NÍVEIS ---
altura_aro       = 16.0;
z_colar          = altura_lixeira - altura_aro; // Z=149mm (início do colarinho reto)
z_degrau         = altura_degrau;               // Z=55mm  (quinas do degrau)
offset_bolsao    = 2.2; // Recuo para o gancho reto de 25° livrar o aro removível

// Posição Y da parede traseira em cada nível (Y=0 no topo; +Y vai para trás)
y_tras_2 = 0.0;
y_tras_1 = (z_colar - z_degrau) * tan(angulo_traseira);
y_tras_0 = y_tras_1 + z_degrau * tan(angulo_degrau_tras);

// Profundidade (frente-trás) em cada nível
prof_2 = profundidade_topo;           // Topo largo (135mm)
prof_1 = profundidade_topo - y_tras_1; // Parede frontal desce reta até o degrau (~91mm)
prof_0 = profundidade_base;           // Base afunilada (55mm)

// Parâmetros do bolsão e dobradiça
bolsao_comp      = 40.0;
bolsao_z_ini     = -6.0;
bolsao_folga_esp = espessura_gancho + folga_encaixe * 2;
bolsao_prof      = offset_bolsao + bolsao_folga_esp + 2.4;
larg_orelha_dobr = 8.0;
larg_miolo_dobr  = 24.0;
y_pivo           = 6.5;
espessura_tampa  = 2.6;

// =========================================================
// SELETOR DE RENDERIZAÇÃO
// =========================================================
if (modo == "montado") {
    color("#2b2b2b") corpo();
    color("#1e1e1e")
        translate([0, 0, z_colar + 2.4])
            aro();
    color("#242424")
        translate([0, 0, altura_lixeira + 2.4])
            tampa();
    color("#1a1a1a")
        for (s = [-1, 1])
            translate([s * pos_x_gancho, 0, 0])
                gancho_montado();
}
else if (modo == "teste_gancho") {
    linear_extrude(6.0)
        perfil_2d_gancho();
}
else if (modo == "corpo") {
    corpo();
}
else if (modo == "gancho") {
    linear_extrude(largura_gancho)
        perfil_2d_gancho();
}
else if (modo == "aro") {
    aro();
}
else if (modo == "tampa") {
    tampa();
}
else if (modo == "teste_perfil") {
    // Gabarito lateral completo (gancho + corpo) com 5mm de espessura
    linear_extrude(5.0)
        offset(r = -0.5) offset(r = 0.5) // Funde a folga de 0.35mm do bolsão para ficar peça única
            projection(cut = true)
                rotate([0, -90, 0])
                    translate([-pos_x_gancho, 0, 0]) {
                        corpo();
                        translate([pos_x_gancho, 0, 0])
                            gancho_montado();
                    }
}

// =========================================================
// PERFIL 2D CURVADO
// =========================================================
module perfil_base(w = largura_lixeira, d = profundidade_topo) {
    r_tras   = 6.0;
    r_frente = min(20.0, d * 0.35);
    curva    = min(10.0, d * 0.14);
    hull() {
        translate([-w/2 + r_tras, r_tras]) circle(r = r_tras);
        translate([ w/2 - r_tras, r_tras]) circle(r = r_tras);
        translate([-w/2 + r_frente, d - r_frente - curva]) circle(r = r_frente);
        translate([ w/2 - r_frente, d - r_frente - curva]) circle(r = r_frente);
        translate([0, d - r_frente]) circle(r = r_frente);
    }
}

module fatia_corpo(z, y_off, d, folga_interna = 0) {
    translate([0, y_off, z])
        linear_extrude(0.2)
            offset(r = -folga_interna)
                perfil_base(largura_lixeira, d);
}

// =========================================================
// PEÇA 1: CORPO PRINCIPAL (2 ESTÁGIOS + COLARINHO)
// =========================================================
module corpo() {
    difference() {
        union() {
            // Estágio 1: Base até o degrau (frente afunila para dar espaço aos pés)
            hull() {
                fatia_corpo(0, y_tras_0, prof_0);
                fatia_corpo(z_degrau, y_tras_1, prof_1);
            }

            // Estágio 2: Degrau até o colarinho (traseira nos 25°, frente reta)
            hull() {
                fatia_corpo(z_degrau, y_tras_1, prof_1);
                fatia_corpo(z_colar - 0.2, y_tras_2, prof_2);
            }

            // Estágio 3: Colarinho superior vertical (onde o aro encaixa)
            translate([0, 0, z_colar - 0.2])
                linear_extrude(altura_aro + 0.2)
                    perfil_base(largura_lixeira, prof_2);

            // Dois bolsões de encaixe alinhados com a rampa de 25°
            for (s = [-1, 1]) {
                translate([s * pos_x_gancho, 0, z_colar])
                    rotate([angulo_traseira, 0, 0])
                        alojamento_bolsao();
            }

            // Dois batentes de apoio próximos ao degrau para manter o alinhamento paralelo
            comp_rampa = (z_colar - z_degrau) / cos(angulo_traseira);
            for (s = [-1, 1]) {
                translate([s * pos_x_gancho, 0, z_colar])
                    rotate([angulo_traseira, 0, 0])
                        translate([-largura_gancho/2, -bolsao_prof, -comp_rampa + 8.0])
                            hull() {
                                cube([largura_gancho, bolsao_prof + 2.0, 12.0]);
                                translate([0, bolsao_prof, -6.0])
                                    cube([largura_gancho, 2.0, 6.0]);
                            }
            }
        }

        // Cavidade interna - Estágio 1 (começa em Z = parede)
        fator_b = parede / z_degrau;
        y_int_0 = y_tras_0 + (y_tras_1 - y_tras_0) * fator_b;
        p_int_0 = prof_0 + (prof_1 - prof_0) * fator_b;
        hull() {
            fatia_corpo(parede, y_int_0, p_int_0, parede);
            fatia_corpo(z_degrau, y_tras_1, prof_1, parede);
        }

        // Cavidade interna - Estágio 2
        hull() {
            fatia_corpo(z_degrau, y_tras_1, prof_1, parede);
            fatia_corpo(z_colar, y_tras_2, prof_2, parede);
        }

        // Cavidade interna - Colarinho superior
        translate([0, 0, z_colar - 0.2])
            linear_extrude(altura_aro + 2.0)
                offset(r = -parede)
                    perfil_base(largura_lixeira, prof_2);

        // Rasgos internos dos bolsões
        for (s = [-1, 1]) {
            translate([s * pos_x_gancho, 0, z_colar])
                rotate([angulo_traseira, 0, 0])
                    rasgo_bolsao();
        }
    }
}

module alojamento_bolsao() {
    larg_ext = largura_gancho + folga_encaixe * 2 + 4.8;
    z_fundo  = bolsao_z_ini - bolsao_comp;
    hull() {
        translate([-larg_ext/2, -bolsao_prof, z_fundo])
            cube([larg_ext, bolsao_prof + 2.5, bolsao_comp]);
        translate([-larg_ext/2, 0, z_fundo - bolsao_prof])
            cube([larg_ext, 2.5, bolsao_prof]);
    }
}

module rasgo_bolsao() {
    larg_int = largura_gancho + folga_encaixe * 2;
    z_fundo  = bolsao_z_ini - bolsao_comp + 3.0;
    translate([-larg_int/2, -offset_bolsao - bolsao_folga_esp, z_fundo])
        cube([larg_int, bolsao_folga_esp, bolsao_comp + 2.0]);
}

// =========================================================
// PEÇA 2: GANCHO DE ENCAIXE
// =========================================================
module gancho_montado() {
    translate([-largura_gancho/2, 0, 0])
        rotate([90, 0, 90])
            linear_extrude(largura_gancho)
                perfil_2d_gancho();
}

module perfil_2d_gancho() {
    e = espessura_gancho;
    r = e / 2;
    a = angulo_traseira;

    y_l_centro = -offset_bolsao - bolsao_folga_esp / 2;
    z_l_fundo  = bolsao_z_ini - bolsao_comp + 3.5;

    // Topo do gancho alinhado com o topo da lixeira
    z_topo   = altura_lixeira + 4.0 + r;
    z_l_topo = (z_topo - z_colar - y_l_centro * sin(a)) / cos(a);

    p_fundo = [
        y_l_centro * cos(a) - z_l_fundo * sin(a),
        z_colar + y_l_centro * sin(a) + z_l_fundo * cos(a)
    ];
    p_topo_ext = [
        y_l_centro * cos(a) - z_l_topo * sin(a),
        z_topo
    ];

    // Quina interna no topo (acompanha a crista fina do console)
    z_l_canto   = (z_topo - r - z_colar - (y_l_centro - r) * sin(a)) / cos(a);
    y_canto_ext = (y_l_centro - r) * cos(a) - z_l_canto * sin(a);
    y_interno   = y_canto_ext - espessura_topo_borda - r;
    z_ponta     = (z_topo - r) - profundidade_gancho;

    union() {
        // 1) Perna traseira 100% reta a 25° (do bolsão direto até o topo)
        hull() {
            translate(p_fundo) circle(r = r);
            translate(p_topo_ext) circle(r = r);
        }
        // 2) Ponte curta sobre a crista do console
        hull() {
            translate(p_topo_ext) circle(r = r);
            translate([y_interno, z_topo]) circle(r = r);
        }
        // 3) Perna interna reta dentro do porta-objetos
        hull() {
            translate([y_interno, z_topo]) circle(r = r);
            translate([y_interno, z_ponta]) circle(r = r);
        }
    }
}

// =========================================================
// PEÇA 3: ARO SUPERIOR (TRAVA-SACOLA + DOBRADIÇA)
// =========================================================
module aro() {
    esp_aro = 2.4;
    z_chanfro_ini = altura_aro - 6.4;
    z_chanfro_fim = altura_aro - 2.4;

    union() {
        difference() {
            linear_extrude(altura_aro)
                offset(r = folga_aro + esp_aro)
                    perfil_base(largura_lixeira, profundidade_topo);

            translate([0, 0, -0.1])
                linear_extrude(z_chanfro_ini + 0.1)
                    offset(r = folga_aro)
                        perfil_base(largura_lixeira, profundidade_topo);

            hull() {
                translate([0, 0, z_chanfro_ini])
                    linear_extrude(0.1)
                        offset(r = folga_aro)
                            perfil_base(largura_lixeira, profundidade_topo);
                translate([0, 0, z_chanfro_fim])
                    linear_extrude(0.1)
                        offset(r = -parede - 1.2)
                            perfil_base(largura_lixeira, profundidade_topo);
            }

            translate([0, 0, z_chanfro_fim - 0.1])
                linear_extrude(altura_aro)
                    intersection() {
                        offset(r = -parede - 1.2)
                            perfil_base(largura_lixeira, profundidade_topo);
                        translate([-largura_lixeira, y_pivo + 4.0])
                            square([largura_lixeira * 2, profundidade_topo * 2]);
                    }
        }

        desloc_x = larg_miolo_dobr/2 + folga_dobr;
        for (s = [-1, 1]) {
            x_ini = (s < 0) ? (-desloc_x - larg_orelha_dobr) : desloc_x;
            translate([x_ini, y_pivo, altura_aro])
                orelha_dobradica(larg_orelha_dobr);
        }
    }
}

module orelha_dobradica(larg) {
    r_orelha = 4.5;
    h_pivo   = 5.0;
    difference() {
        hull() {
            translate([0, -r_orelha, 0])
                cube([larg, r_orelha * 2, 1.0]);
            translate([0, 0, h_pivo])
                rotate([0, 90, 0])
                    cylinder(h = larg, r = r_orelha);
        }
        translate([-0.5, 0, h_pivo])
            rotate([0, 90, 0])
                cylinder(h = larg + 1.0, d = diam_pino);
    }
}

// =========================================================
// PEÇA 4: TAMPA ARTICULADA (ABRE PARA CIMA)
// =========================================================
module tampa() {
    esp_aro = 2.4;
    union() {
        linear_extrude(espessura_tampa)
            intersection() {
                offset(r = folga_aro + esp_aro - 0.4)
                    perfil_base(largura_lixeira, profundidade_topo);
                translate([-largura_lixeira, y_pivo])
                    square([largura_lixeira * 2, profundidade_topo * 2]);
            }

        translate([0, profundidade_topo + folga_aro + esp_aro - 1.0, 0])
            hull() {
                translate([-14, 0, 0]) cylinder(h = espessura_tampa, r = 4.0);
                translate([ 14, 0, 0]) cylinder(h = espessura_tampa, r = 4.0);
                translate([-12, 8, 0]) cylinder(h = espessura_tampa, r = 3.5);
                translate([ 12, 8, 0]) cylinder(h = espessura_tampa, r = 3.5);
            }

        translate([-larg_miolo_dobr/2, y_pivo, 0])
            orelha_dobradica(larg_miolo_dobr);
    }
}