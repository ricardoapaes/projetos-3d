// =========================================================================
// SUPORTE DE FONE PARA MONITOR — MODELO FIEL COM AJUSTE DE ESPESSURA (5-18mm)
// Cotas: 145 mm (comp.) x 70 mm (altura/canto) x ~55 mm (profundidade)
// =========================================================================

/* [Visualização e Exportação] */
modo = "montado";              // ["montado", "imprimir"]
lado_monitor = "direito";     // ["esquerdo", "direito"]
mostrar_monitor_guia = true;   // Mostra um monitor translúcido no modo montado
espessura_monitor_preview = 10.0; // Apenas para simular o aperto (5 a 18 mm)

/* [Ajuste de Impressão 3D] */
folga_rosca = 0.50;            // Folga radial da rosca (0.35 a 0.45 mm)

/* [Qualidade da Malha] */
$fn = 48;

// -------------------------------------------------------------------------
// Dimensões Principais (em mm, baseadas na imagem técnica)
// -------------------------------------------------------------------------
Y_frente = -4.0;       // Face externa da aba frontal
Y_vao_max = 24.0;      // 18 mm (monitor máx.) + 4 mm (sapata de apoio)
Y_tras = 32.0;         // Face traseira plana (parede traseira = 8 mm)

X_furo = 24.0;         // Centro horizontal do parafuso no corpo traseiro
Z_furo = -38.0;        // Centro vertical do parafuso no corpo traseiro

// Parâmetros da rosca imprimível (perfil redondo / knuckle thread)
rosca_d_medio = 15.0;
rosca_passo = 3.5;
rosca_amp = 0.65;      // Profundidade total do filete = 1.3 mm

altura_manopla = 12.5;
comp_rosca = 27.5;     // Curso útil para monitores de 5 mm a 18 mm
altura_porca = 6.5;
esp_sapata = 4.0;

// -------------------------------------------------------------------------
// Módulos Utilitários
// -------------------------------------------------------------------------
module extrudir_y(y_inicio, y_fim) {
    translate([0, y_fim, 0])
        rotate([90, 0, 0])
            linear_extrude(height = y_fim - y_inicio, convexity = 10)
                children();
}

module retangulo_arredondado(x1, z1, x2, z2, r = 2) {
    hull() {
        translate([x1 + r, z1 + r]) circle(r = r);
        translate([x2 - r, z1 + r]) circle(r = r);
        translate([x2 - r, z2 - r]) circle(r = r);
        translate([x1 + r, z2 - r]) circle(r = r);
    }
}

// Rosca helicoidal direita 100% manifold no CGAL (sem polyhedron manual)
module rosca_helicoidal(d_medio = rosca_d_medio, passo = rosca_passo, amp = rosca_amp, altura = 20, folga = 0) {
    voltas = altura / passo;
    r_base = (d_medio / 2) + folga;
    linear_extrude(height = altura, twist = -360 * voltas, slices = ceil(voltas * 28), convexity = 10)
        translate([amp, 0, 0])
            circle(r = r_base, $fn = 36);
}

// -------------------------------------------------------------------------
// PEÇA 1: CORPO DE CANTO + BRAÇO DO FONE
// -------------------------------------------------------------------------
module braco_perfil_2d() {
    // Raiz reforçada conectada à parede lateral (X = -4 até -18)
    hull() {
        translate([-4.5, -36.5]) square([2, 12.0]); // Z = -36.5..-24.5
        translate([-18.0, -29.3]) circle(d = 5.6);  // Z = -32.1..-26.5
    }
    // Haste reta principal (onde a tiara do fone apoia)
    hull() {
        translate([-18.0, -29.3]) circle(d = 5.6);
        translate([-65.0, -29.3]) circle(d = 5.6);
    }
    // Curva de transição na ponta
    hull() {
        translate([-65.0, -29.3]) circle(d = 5.6);
        translate([-72.0, -26.0]) circle(d = 5.4);
    }
    // Ponta elevada de retenção (chega em X = -80 mm -> total 145 mm)
    hull() {
        translate([-72.0, -26.0]) circle(d = 5.4);
        translate([-77.4, -19.5]) circle(d = 5.2);
    }
}

module corpo_sem_rosca() {
    difference() {
        union() {
            // 1. Placa traseira (quadrado arredondado + degrau do clipe superior)
            extrudir_y(Y_vao_max, Y_tras) {
                union() {
                    // Corpo traseiro principal (X = -5..48, Z = -65..-10)
                    retangulo_arredondado(-5, -65, 48, -10, r = 9);
                    // Ponte até o clipe superior (X = 20..65, Z = -18..5)
                    retangulo_arredondado(20, -18, 65, 5, r = 4.5);
                    // Transição suave entre o corpo principal e o clipe superior
                    hull() {
                        translate([18, -28]) square([30, 14]);
                        translate([22, -14]) square([38, 12]);
                    }
                }
            }

            // 2. Parede lateral externa (abraça a borda lateral do monitor)
            extrudir_y(Y_frente, Y_tras)
                retangulo_arredondado(-5, -62, 0, -5, r = 1.5);

            // 3. Aba frontal lateral (mínima invasão de 6 mm na moldura da tela)
            extrudir_y(Y_frente, 0)
                retangulo_arredondado(-5, -62, 6, -5, r = 2.2);

            // 4. Ponte superior (apoia no topo do monitor, afastada do canto arredondado)
            extrudir_y(Y_frente, Y_tras)
                retangulo_arredondado(20, 0, 65, 5, r = 1.5);

            // 5. Aba frontal superior (desce apenas 6.5 mm na moldura superior)
            extrudir_y(Y_frente, 0)
                retangulo_arredondado(20, -6.5, 65, 5, r = 2.0);

            // 6. Braço do fone com estreitamento no pescoço (14 mm -> 26 mm)
            intersection() {
                extrudir_y(4.0, Y_tras)
                    braco_perfil_2d();
                // Máscara X-Y: pescoço 14mm junto à traseira, alargando a 45° para 26mm
                translate([0, 0, -45])
                    linear_extrude(height = 35)
                        polygon(points = [
                            [-82, 4.0],
                            [-20, 4.0],
                            [-8, 16.0],
                            [0, 16.0],
                            [0, Y_tras],
                            [-82, Y_tras]
                        ]);
            }
        }

        // Friso decorativo raso na face traseira (como na foto 3)
        extrudir_y(Y_tras - 0.8, Y_tras + 1.0)
            difference() {
                retangulo_arredondado(-1, -61, 44, -14, r = 6.5);
                retangulo_arredondado(1.2, -58.8, 41.8, -16.2, r = 5.0);
            }
    }
}

module corpo_com_braco() {
    x_f = (lado_monitor == "direito") ? -X_furo : X_furo;

    difference() {
        if (lado_monitor == "direito") {
            mirror([1, 0, 0]) corpo_sem_rosca();
        } else {
            corpo_sem_rosca();
        }

        // Furo roscado (sempre rosca direita, independente do lado do monitor)
        translate([x_f, Y_vao_max - 0.5, Z_furo])
            rotate([-90, 0, 0])
                rosca_helicoidal(altura = (Y_tras - Y_vao_max) + 1.0, folga = folga_rosca);

        // Chanfros de entrada da rosca (frente e trás da placa)
        translate([x_f, Y_vao_max - 0.1, Z_furo])
            rotate([-90, 0, 0])
                cylinder(h = 1.6, d1 = rosca_d_medio + 3.0, d2 = rosca_d_medio);
        translate([x_f, Y_tras - 1.5, Z_furo])
            rotate([-90, 0, 0])
                cylinder(h = 1.6, d1 = rosca_d_medio, d2 = rosca_d_medio + 3.0);
    }
}

// -------------------------------------------------------------------------
// PEÇA 2: PARAFUSO COM MANOPLA RECARTILHADA
// -------------------------------------------------------------------------
module parafuso_ajuste() {
    union() {
        // Manopla redonda com chanfros e ranhuras de pega
        difference() {
            union() {
                cylinder(h = 1.2, d1 = 21.6, d2 = 24.0);
                translate([0, 0, 1.2])
                    cylinder(h = altura_manopla - 2.4, d = 24.0);
                translate([0, 0, altura_manopla - 1.2])
                    cylinder(h = 1.2, d1 = 24.0, d2 = 21.6);
            }
            for (i = [0 : 19]) {
                rotate([0, 0, i * 18])
                    translate([12.3, 0, 1.2])
                        cylinder(h = altura_manopla - 2.4, d = 1.8, $fn = 16);
            }
        }

        // Pescoço de reforço na base da rosca
        translate([0, 0, altura_manopla - 0.2])
            cylinder(h = 1.4, d = rosca_d_medio - 1.2);

        // Haste roscada com chanfro na ponta para facilitar o encaixe
        translate([0, 0, altura_manopla])
            intersection() {
                rosca_helicoidal(altura = comp_rosca, folga = 0);
                union() {
                    cylinder(h = comp_rosca - 1.6, d = rosca_d_medio + 4.0);
                    translate([0, 0, comp_rosca - 1.6])
                        cylinder(h = 1.6, d1 = rosca_d_medio + 2.0, d2 = rosca_d_medio - 2.0);
                }
            }

        // Pino guia na ponta onde encaixa a sapata de apoio
        translate([0, 0, altura_manopla + comp_rosca - 0.2]) {
            cylinder(h = 2.4, d = 8.0);
            translate([0, 0, 2.4])
                cylinder(h = 0.6, d1 = 8.0, d2 = 6.8);
        }
    }
}

// -------------------------------------------------------------------------
// PEÇA 3: PORCA OITAVADA DE TRAVA
// -------------------------------------------------------------------------
module porca_trava() {
    difference() {
        intersection() {
            cylinder(h = altura_porca, d = 27.5, $fn = 8);
            union() {
                cylinder(h = 1.2, d1 = 24.5, d2 = 27.5);
                translate([0, 0, 1.2])
                    cylinder(h = altura_porca - 2.4, d = 27.5);
                translate([0, 0, altura_porca - 1.2])
                    cylinder(h = 1.2, d1 = 27.5, d2 = 24.5);
            }
        }
        translate([0, 0, -0.5])
            rosca_helicoidal(altura = altura_porca + 1.0, folga = folga_rosca);
        translate([0, 0, -0.1])
            cylinder(h = 1.5, d1 = rosca_d_medio + 3.0, d2 = rosca_d_medio);
        translate([0, 0, altura_porca - 1.4])
            cylinder(h = 1.5, d1 = rosca_d_medio, d2 = rosca_d_medio + 3.0);
    }
}

// -------------------------------------------------------------------------
// PEÇA 4: SAPATA DE APOIO (EVITA RISCAR A TRASEIRA DO MONITOR)
// -------------------------------------------------------------------------
module sapata_apoio() {
    difference() {
        union() {
            cylinder(h = 0.8, d1 = 24.4, d2 = 26.0);
            translate([0, 0, 0.8])
                cylinder(h = esp_sapata - 0.8, d = 26.0);
        }
        // Encaixe com folga para o pino do parafuso girar livremente
        translate([0, 0, esp_sapata - 2.8])
            cylinder(h = 3.0, d = 8.45);
    }
}

// -------------------------------------------------------------------------
// MONTAGEM / LAYOUT DE IMPRESSÃO
// -------------------------------------------------------------------------
if (modo == "montado") {
    x_f = (lado_monitor == "direito") ? -X_furo : X_furo;
    y_tras_manopla = espessura_monitor_preview + esp_sapata + comp_rosca + altura_manopla;

    color("#2b2d30")
        corpo_com_braco();

    color("#3c3f44")
        translate([x_f, Y_tras, Z_furo])
            rotate([-90, 0, 0])
                porca_trava();

    color("#222426")
        translate([x_f, y_tras_manopla, Z_furo])
            rotate([90, 0, 0])
                parafuso_ajuste();

    color("#4a4e54")
        translate([x_f, espessura_monitor_preview, Z_furo])
            rotate([-90, 0, 0])
                sapata_apoio();

    // Monitor translúcido apenas para referência visual
    if (mostrar_monitor_guia) {
        %color([0.2, 0.5, 0.9, 0.25])
            if (lado_monitor == "direito") {
                translate([-110, 0, -100])
                    cube([110, espessura_monitor_preview, 100]);
            } else {
                translate([0, 0, -100])
                    cube([110, espessura_monitor_preview, 100]);
            }
    }
} else {
    // MODO IMPRIMIR: todas as peças apoiadas em Z = 0
    // Corpo apoiado pela face traseira plana (rosca vertical e braço sem suportes)
    translate([0, 0, Y_tras])
        rotate([-90, 0, 0])
            corpo_com_braco();

    translate([-45, 32, 0]) parafuso_ajuste();
    translate([-10, 32, 0]) porca_trava();
    translate([25, 32, 0])  sapata_apoio();
}