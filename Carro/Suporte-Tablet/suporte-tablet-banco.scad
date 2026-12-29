/* [Dimensões da Base] */
// Largura total da base (mm)
largura_base = 115;
// Altura total da base (mm)
altura_base = 75;
// Espessura da parede da base (mm)
espessura_base = 7;
// Raio da curvatura para abraçar o banco (quanto maior, mais reto; ex: 180 a 250)
raio_curvatura = 180;
// Arredondamento dos cantos externos (mm)
raio_canto = 12;

/* [Rasgos para a Cinta] */
// Altura do rasgo (para cinta de 25mm use 27; para 30mm use 32)
altura_cinta = 32;
// Largura/folga do rasgo para passar a cinta dobrada ou com velcro (mm)
espessura_cinta = 5;
// Distância de reforço entre o rasgo e a borda lateral (mm)
margem_borda = 10;

/* [Tipo de Encaixe Traseiro] */
// Escolha o padrão de fixação do suporte
tipo_encaixe = "gopro"; // ["esfera_17mm", "gopro"]

// Diâmetro da esfera (ajuste entre 16.8 e 17.2 conforme sua garra)
diametro_esfera = 17.0;
// Comprimento da haste da esfera (mm)
comprimento_haste = 20;
// Diâmetro da haste da esfera (mm)
diametro_haste = 10.5;

/* [Qualidade] */
$fn = 64;

// ==========================================
// MÓDULOS
// ==========================================

module perfil_arredondado_xz(larg, alt, r) {
    hull() {
        for (x = [-larg/2 + r, larg/2 - r]) {
            for (z = [r, alt - r]) {
                translate([x, 0, z])
                    rotate([90, 0, 0])
                    cylinder(h = 100, r = r, center = true);
            }
        }
    }
}

module casca_curvada(r_interno, espessura, alt) {
    translate([0, -r_interno, 0])
        difference() {
            cylinder(h = alt, r = r_interno + espessura);
            translate([0, 0, -1])
                cylinder(h = alt + 2, r = r_interno);
            // Remove a metade traseira do cilindro
            translate([-r_interno - espessura - 5, -r_interno - espessura - 5, -1])
                cube([(r_interno + espessura + 5) * 2, r_interno + espessura + 5, alt + 2]);
        }
}

module rasgo_cinta(larg, alt) {
    r = larg / 2;
    hull() {
        translate([0, 0, alt/2 - r])
            rotate([90, 0, 0])
            cylinder(h = 100, r = r, center = true);
        translate([0, 0, -alt/2 + r])
            rotate([90, 0, 0])
            cylinder(h = 100, r = r, center = true);
    }
}

module encaixe_esfera() {
    // Base reforçada (cone) fundida na placa
    translate([0, espessura_base - 2, altura_base / 2])
        rotate([-90, 0, 0]) {
            // Reforço cônico na raiz
            cylinder(h = 8, d1 = 28, d2 = diametro_haste);
            // Haste
            cylinder(h = comprimento_haste, d = diametro_haste);
            // Esfera 17mm
            translate([0, 0, comprimento_haste + diametro_esfera * 0.35])
                sphere(d = diametro_esfera);
        }
}

module encaixe_gopro() {
    // Padrão 2 abas (para encaixar em suporte de 3 abas com parafuso M5)
    esp_aba = 3.0;
    folga_centro = 3.3;
    alt_aba = 18;
    diam_aba = 15;

    translate([0, espessura_base - 2, altura_base / 2])
        rotate([-90, 0, 0]) {
            // Base reforçada
            translate([0, 0, 2])
                cube([24, 24, 6], center = true);
            
            for (sinal = [-1, 1]) {
                translate([sinal * (folga_centro/2 + esp_aba/2), 0, 0])
                    difference() {
                        hull() {
                            translate([0, 0, 4])
                                cube([esp_aba, diam_aba, 2], center = true);
                            translate([0, 0, alt_aba])
                                rotate([0, 90, 0])
                                cylinder(h = esp_aba, d = diam_aba, center = true);
                        }
                        // Furo M5
                        translate([0, 0, alt_aba])
                            rotate([0, 90, 0])
                            cylinder(h = esp_aba + 2, d = 5.3, center = true);
                    }
            }
        }
}

// ==========================================
// MONTAGEM FINAL
// ==========================================

module suporte_banco() {
    difference() {
        // Corpo principal curvado com cantos arredondados
        intersection() {
            casca_curvada(raio_curvatura, espessura_base, altura_base);
            perfil_arredondado_xz(largura_base, altura_base, raio_canto);
        }

        // Rasgos laterais para a cinta
        pos_x_rasgo = largura_base/2 - margem_borda - espessura_cinta/2;
        for (sinal = [-1, 1]) {
            translate([sinal * pos_x_rasgo, 0, altura_base / 2])
                rasgo_cinta(espessura_cinta, altura_cinta);
        }
    }

    // Adiciona o encaixe escolhido
    if (tipo_encaixe == "esfera_17mm") {
        encaixe_esfera();
    } else if (tipo_encaixe == "gopro") {
        encaixe_gopro();
    }
}

suporte_banco();