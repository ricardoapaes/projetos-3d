/* [Seleção de Peça para Exportar] */
// Imprima "teste_encaixe" primeiro para validar a pressão das molas!
peca = "berco"; // ["berco", "teste_encaixe"]

/* [Medidas do Tablet com a Capa (mm)] */
// Altura do tablet na horizontal (18 cm = 180 mm)
altura_aparelho = 180;
// Folga extra na altura (mm)
folga_altura = 1.0;
// Espessura máxima interna do vão (com a mola totalmente comprimida)
espessura_maxima = 21.5;

/* [Molas de Ajuste Automático (PETG)] */
// Quanto a mola projeta para dentro (ex: vão 21.5 - 6.5 = 15mm em repouso)
curso_mola = 6.5;
// Espessura da lâmina da mola (1.8 mm = firme e flexível em PETG)
espessura_mola = 1.8;
// Comprimento de cada aba flexível (mm)
comprimento_mola = 55;

/* [Dimensões do Berço] */
// Largura do berço (150 mm deixa ~5 cm livres de cada lado do tablet de 255 mm)
largura_berco = 150;
// Espessura estrutural das paredes (mm)
parede = 5.0;
// Aba frontal que segura a borda do tablet (mm)
aba_frontal = 18;

/* [Qualidade] */
$fn = 64;

// ==========================================
// CÁLCULOS INTERNOS
// ==========================================
alt_interna = altura_aparelho + folga_altura;
esp_interna = espessura_maxima;
alt_total   = alt_interna + parede * 2;
prof_total  = esp_interna + parede * 2;

// ==========================================
// MÓDULOS
// ==========================================

module janela_arredondada_xz(larg, alt, r) {
    hull() {
        for (x = [-larg/2 + r, larg/2 - r]) {
            for (z = [-alt/2 + r, alt/2 - r]) {
                translate([x, 0, z])
                    rotate([90, 0, 0])
                    cylinder(h = parede + 4, r = r, center = true);
            }
        }
    }
}

module corpo_berco() {
    difference() {
        // Bloco principal (aberto nas duas laterais para liberar botões e USB-C)
        translate([-largura_berco/2, 0, 0])
            cube([largura_berco, prof_total, alt_total]);

        // Cavidade interna
        translate([-largura_berco/2 - 1, parede, parede])
            cube([largura_berco + 2, esp_interna, alt_interna]);

        // Abertura frontal para a tela
        translate([-largura_berco/2 - 1, parede + esp_interna - 1, parede + aba_frontal])
            cube([largura_berco + 2, parede + 2, alt_interna - aba_frontal * 2]);

        // 4 janelas de alívio nas costas (mantém coluna central e faixa das molas maciças)
        larg_janela = (largura_berco/2) - 24 - 14;
        alt_janela  = (alt_interna/2) - 26 - 18;
        if (larg_janela > 12 && alt_janela > 14) {
            for (sx = [-1, 1]) {
                for (sz = [-1, 1]) {
                    translate([
                        sx * (24 + larg_janela/2),
                        parede/2,
                        alt_total/2 + sz * (26 + alt_janela/2)
                    ])
                        janela_arredondada_xz(larg_janela, alt_janela, 5);
                }
            }
        }
    }
}

module molas_ajuste() {
    // Interseção com rampa de 45° nas duas entradas para o tablet deslizar sem enroscar
    intersection() {
        union() {
            for (sz = [-1, 1]) {
                hull() {
                    // Raiz da mola fundida na parede traseira
                    translate([0, parede - 1, alt_total/2 + sz * 14])
                        rotate([0, 90, 0])
                        cylinder(h = largura_berco, d = espessura_mola, center = true);
                    // Ponta livre projetada para dentro
                    translate([0, parede + curso_mola, alt_total/2 + sz * (14 + comprimento_mola)])
                        rotate([0, 90, 0])
                        cylinder(h = largura_berco, d = espessura_mola, center = true);
                }
            }
        }
        // Prisma chanfrado nas entradas (imprime a ~40° sem suporte)
        linear_extrude(height = alt_total)
            polygon([
                [-largura_berco/2, parede - 2],
                [ largura_berco/2, parede - 2],
                [ largura_berco/2 - curso_mola - 1, parede + curso_mola + 2],
                [-largura_berco/2 + curso_mola + 1, parede + curso_mola + 2]
            ]);
    }
}

module soquete_gopro_3abas() {
    esp_aba  = 3.0;
    alt_aba  = 18;
    diam_aba = 15;
    posicoes_x = [-6.4, 0, 6.4];

    translate([0, 0, alt_total/2])
        rotate([90, 0, 0]) {
            translate([0, 0, 2])
                cube([26, 26, 6], center = true);

            for (px = posicoes_x) {
                translate([px, 0, 0])
                    difference() {
                        hull() {
                            translate([0, 0, 4])
                                cube([esp_aba, diam_aba, 2], center = true);
                            translate([0, 0, alt_aba])
                                rotate([0, 90, 0])
                                cylinder(h = esp_aba, d = diam_aba, center = true);
                        }
                        translate([0, 0, alt_aba])
                            rotate([0, 90, 0])
                            cylinder(h = esp_aba + 2, d = 5.3, center = true);
                    }
            }
        }
}

// ==========================================
// MONTAGEM / EXPORTAÇÃO
// ==========================================

if (peca == "teste_encaixe") {
    intersection() {
        union() {
            corpo_berco();
            molas_ajuste();
        }
        translate([-7, -2, -2])
            cube([14, prof_total + 4, alt_total + 4]);
    }
} else {
    corpo_berco();
    molas_ajuste();
    soquete_gopro_3abas();
}