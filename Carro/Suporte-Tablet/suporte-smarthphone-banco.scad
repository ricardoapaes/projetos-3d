/* [Seleção de Peça para Exportar] */
// Imprima "teste_encaixe" (pode reduzir Z para 5mm no Orca) antes do berço final
peca = "teste_encaixe"; // ["berco", "teste_encaixe"]

/* [Medidas do Galaxy A15 com Capinha (mm)] */
// Aparelho tem 76.8 mm sem capa; 80.5 mm já considera uma capinha comum de silicone/TPU
altura_aparelho = 80.5;
// Folga extra na altura (mm)
folga_altura = 1.5;
// Vão máximo interno (8.4 mm do celular + capinha + relevo das câmeras)
espessura_maxima = 14.5;

/* [Molas de Ajuste Automático (PETG)] */
// Quanto a mola projeta para dentro (vão de 14.5 - 4.0 = 10.5 mm em repouso)
curso_mola = 4.0;
// Lâmina mais fina (1.5 mm) para compensar o comprimento menor da mola
espessura_mola = 1.5;
// Comprimento de cada aba flexível (mm)
comprimento_mola = 26;

/* [Dimensões do Berço] */
// Largura do berço (85 mm libera as pontas do aparelho de 160.1 mm)
largura_berco = 85;
// Espessura estrutural das paredes (mm)
parede = 4.5;
// Aba frontal curta para não cobrir a tela
aba_frontal = 6.0;
// Rebaixo na parede superior para não apertar os botões de volume/power
canal_botoes = true;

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

module corpo_berco() {
    difference() {
        // Bloco principal
        translate([-largura_berco/2, 0, 0])
            cube([largura_berco, prof_total, alt_total]);

        // Cavidade interna para o celular + capinha
        translate([-largura_berco/2 - 1, parede, parede])
            cube([largura_berco + 2, esp_interna, alt_interna]);

        // Abertura frontal para a tela
        translate([-largura_berco/2 - 1, parede + esp_interna - 1, parede + aba_frontal])
            cube([largura_berco + 2, parede + 2, alt_interna - aba_frontal * 2]);

        // Canal contínuo na parede superior para liberar botões laterais (sem suporte)
        if (canal_botoes) {
            translate([-largura_berco/2 - 1, parede + 4.5, parede + alt_interna - 0.1])
                cube([largura_berco + 2, esp_interna - 5.5, 2.2]);
        }
    }
}

module molas_ajuste() {
    intersection() {
        union() {
            for (sz = [-1, 1]) {
                hull() {
                    // Raiz da mola fundida na parede traseira
                    translate([0, parede - 1, alt_total/2 + sz * 7])
                        rotate([0, 90, 0])
                        cylinder(h = largura_berco, d = espessura_mola, center = true);
                    // Ponta livre projetada para dentro
                    translate([0, parede + curso_mola, alt_total/2 + sz * (7 + comprimento_mola)])
                        rotate([0, 90, 0])
                        cylinder(h = largura_berco, d = espessura_mola, center = true);
                }
            }
        }
        // Rampa de entrada nas duas laterais (imprime sem suporte)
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
    // Mesmo padrão exato do berço do tablet (casa direto na base do banco)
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
        translate([-5, -2, -2])
            cube([10, prof_total + 4, alt_total + 4]);
    }
} else {
    corpo_berco();
    molas_ajuste();
    soquete_gopro_3abas();
}