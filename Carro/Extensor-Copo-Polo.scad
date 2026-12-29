/* [Seleção Principal] */
// suporte = peça completa | teste_encaixe = anel da boca superior (69mm) | anel_redutor = adaptador pro copo pequeno no suporte grande
modo_impressao = "suporte"; // [suporte, teste_encaixe, anel_redutor]
// grande = azul (75->90mm) | pequeno = vermelho Stanley (70->80mm) | custom = medidas manuais
copo_escolhido = "grande"; // [grande, pequeno, custom]

/* [Base Octogonal (Console do Carro)] */
// Largura na boca superior entre paredes retas laterais (mm)
largura_base_carro = 70.0;
// Comprimento na boca superior entre paredes frente/trás (mm)
comprimento_base_carro = 70.0;
// Comprimento de cada dobra diagonal a 45° na boca superior (mm)
tamanho_dobra = 27.0;
// Folga total na boca superior (69mm finais no topo)
folga_base = 1.0;
// Redução total até o fundo da base (62,5mm finais no fundo)
conicidade_base = 6.5;
// Profundidade total do porta-copos do console (mm)
altura_base = 70.0;
// Chanfro na borda inferior para vencer o arredondamento do fundo do console
chanfro_base_fundo = 1.5;
// Raio de arredondamento dos 8 cantos
raio_canto_base = 4.0;
// false = fundo vazado | true = fundo fechado
fundo_fechado = false;

/* [Posição e Estrutura] */
// Espessura das paredes
espessura_parede = 3.0;
// Altura mínima da rampa de transição (aumenta sozinha se deslocar X/Y, mantendo sem suportes)
altura_transicao_min = 12.0;
// Deslocamento do copo superior (útil para afastar do freio de mão ou usar 2 suportes lado a lado)
deslocamento_x = 6.0;
deslocamento_y = 0.0;

/* [Recortes Opcionais] */
// 0 = parede contínua | 3 = estilo com recortes
qtd_recortes = 0;
largura_recorte = 32.0;
profundidade_recorte = 35.0;
raio_fundo_recorte = 10.0;
raio_topo_recorte = 4.0;
rotacao_recortes = 30.0;

/* [Medidas Manuais (usado se copo_escolhido = "custom")] */
custom_d_int_base = 77.5;
custom_d_int_topo = 83.5;
custom_altura_copo = 60.0;

/* [Arte SVG em Relevo] */
usar_arte_svg = true;
arquivo_svg = "Desenho-Suporte-Copo.svg";
// "alto" = relevo pra fora | "baixo" = entalhado na parede (letras saem bem mais nítidas no bico 0.6)
modo_relevo = "baixo"; // [alto, baixo]
// 0.6 a 0.8 mm é o ideal para bico 0.6 sem precisar de suportes
profundidade_relevo = 0.5;
// Altura da faixa da arte no copo (mm)
altura_arte = 48.0;
// Proporção largura/altura da imagem (4.0 para a faixa 4:1)
proporcao_arte = 4.0;
// Giro horizontal em graus para alinhar a frase na frente
rotacao_arte = 0.0;
// Quantidade de fatias para curvar o SVG (80 a 100 fica bem suave)
fatias_arte = 90;

/* [Qualidade] */
$fn = 96;

// --- Definição automática dos perfis ---
d_int_base = (copo_escolhido == "grande")  ? 77.5 :
             (copo_escolhido == "pequeno") ? 72.5 :
                                             custom_d_int_base;

d_int_topo = (copo_escolhido == "grande")  ? 83.5 :
             (copo_escolhido == "pequeno") ? 81.5 :
                                             custom_d_int_topo;

altura_copo = (copo_escolhido == "grande")  ? 60.0 :
              (copo_escolhido == "pequeno") ? 55.0 :
                                              custom_altura_copo;

reducao_topo = folga_base / 2;
reducao_fundo = (folga_base + conicidade_base) / 2;

menor_largura_topo = min(largura_base_carro, comprimento_base_carro) - folga_base;
menor_largura_fundo = menor_largura_topo - conicidade_base;

d_ext_base = d_int_base + 2 * espessura_parede;
d_ext_topo = d_int_topo + 2 * espessura_parede;

// Mantém o ângulo da rampa <= 45° automaticamente mesmo com deslocamento X/Y
deslocamento_total = sqrt(deslocamento_x * deslocamento_x + deslocamento_y * deslocamento_y);
dif_raio_transicao = max(0, (d_ext_base / 2) - (menor_largura_topo / 2)) + deslocamento_total;
altura_transicao = max(altura_transicao_min, ceil(dif_raio_transicao * 1.15));

z_inicio_copo = altura_base + altura_transicao;
altura_total = z_inicio_copo + altura_copo;
chanfro_borda = min(1.0, espessura_parede / 3);

d_furo_base_fundo = menor_largura_fundo - 2 * espessura_parede;
d_furo_base_topo = min(menor_largura_topo - 2 * espessura_parede, d_int_base - 12);

// Octógono com 4 lados retos, 4 dobras a 45° e cantos suavizados
module octogono_arredondado(w, h, dobra, reducao = 0, r_canto = 4.0) {
    c = min(dobra / sqrt(2), min(w, h) / 2 - 1);
    hx = w / 2;
    hy = h / 2;
    menor_lado = min(dobra, min(w, h) - 2 * c);
    r_ef = max(0, min(r_canto, menor_lado - reducao - 1));

    offset(r = r_ef)
        offset(delta = -(reducao + r_ef))
            polygon(points = [
                [ hx - c, -hy    ],
                [ hx,     -hy + c],
                [ hx,      hy - c],
                [ hx - c,  hy    ],
                [-hx + c,  hy    ],
                [-hx,      hy - c],
                [-hx,     -hy + c],
                [-hx + c, -hy    ]
            ]);
}

// Perfil 2D do recorte em U (caso queira ativar qtd_recortes > 0)
module perfil_recorte_u(largura, z_topo, prof, r_fundo, r_topo) {
    rf = min(r_fundo, largura / 2 - 0.1);
    rt = max(0, min(r_topo, (prof - rf) / 2));
    z_fundo = z_topo - prof;

    union() {
        hull() {
            translate([-(largura / 2 - rf), z_fundo + rf])
                circle(r = rf);
            translate([(largura / 2 - rf), z_fundo + rf])
                circle(r = rf);
            translate([-largura / 2, z_topo])
                square([largura, 2]);
        }
        if (rt > 0) {
            for (lado = [-1, 1]) {
                scale([lado, 1])
                    difference() {
                        translate([largura / 2 - 0.05, z_topo - rt])
                            square([rt + 0.05, rt + 2]);
                        translate([largura / 2 + rt, z_topo - rt])
                            circle(r = rt);
                    }
            }
        }
    }
}

module suporte_completo() {
    difference() {
        // === VOLUME EXTERNO ===
        union() {
            // 1. Base octogonal cônica com chanfro inferior
            if (chanfro_base_fundo > 0) {
                hull() {
                    linear_extrude(height = 0.01)
                        octogono_arredondado(
                            largura_base_carro, comprimento_base_carro, tamanho_dobra,
                            reducao_fundo + chanfro_base_fundo, raio_canto_base
                        );
                    translate([0, 0, chanfro_base_fundo])
                        linear_extrude(height = 0.01)
                            octogono_arredondado(
                                largura_base_carro, comprimento_base_carro, tamanho_dobra,
                                reducao_fundo, raio_canto_base
                            );
                }
            }
            hull() {
                translate([0, 0, chanfro_base_fundo])
                    linear_extrude(height = 0.01)
                        octogono_arredondado(
                            largura_base_carro, comprimento_base_carro, tamanho_dobra,
                            reducao_fundo, raio_canto_base
                        );
                translate([0, 0, altura_base])
                    linear_extrude(height = 0.01)
                        octogono_arredondado(
                            largura_base_carro, comprimento_base_carro, tamanho_dobra,
                            reducao_topo, raio_canto_base
                        );
            }

            // 2. Transição suave (sem suportes) do octógono para o copo circular
            hull() {
                translate([0, 0, altura_base])
                    linear_extrude(height = 0.01)
                        octogono_arredondado(
                            largura_base_carro, comprimento_base_carro, tamanho_dobra,
                            reducao_topo, raio_canto_base
                        );
                translate([deslocamento_x, deslocamento_y, z_inicio_copo])
                    linear_extrude(height = 0.01)
                        circle(d = d_ext_base);
            }

            // 3. Copo superior cônico com chanfro externo na borda
            translate([deslocamento_x, deslocamento_y, z_inicio_copo])
                cylinder(h = altura_copo - chanfro_borda, d1 = d_ext_base, d2 = d_ext_topo);
            translate([deslocamento_x, deslocamento_y, altura_total - chanfro_borda])
                cylinder(h = chanfro_borda, d1 = d_ext_topo, d2 = d_ext_topo - 2 * chanfro_borda);
        }

        // === CAVIDADES INTERNAS ===
        // 1. Túnel interno da base
        z_inicio_furo = fundo_fechado ? espessura_parede : -1;
        translate([0, 0, z_inicio_furo])
            cylinder(
                h = altura_base - z_inicio_furo + 0.01,
                d1 = d_furo_base_fundo,
                d2 = d_furo_base_topo
            );
        hull() {
            translate([0, 0, altura_base])
                linear_extrude(height = 0.01)
                    circle(d = d_furo_base_topo);
            translate([deslocamento_x, deslocamento_y, z_inicio_copo + 0.05])
                linear_extrude(height = 0.01)
                    circle(d = d_furo_base_topo);
        }

        // 2. Cavidade cônica do copo + chanfro interno na entrada
        translate([deslocamento_x, deslocamento_y, z_inicio_copo])
            cylinder(h = altura_copo - chanfro_borda + 0.01, d1 = d_int_base, d2 = d_int_topo);
        translate([deslocamento_x, deslocamento_y, altura_total - chanfro_borda])
            cylinder(
                h = chanfro_borda + 1,
                d1 = d_int_topo,
                d2 = d_int_topo + 2 * (chanfro_borda + 1)
            );

        // === RECORTES OPCIONAIS ===
        if (qtd_recortes > 0) {
            translate([deslocamento_x, deslocamento_y, 0])
                for (i = [0 : qtd_recortes - 1]) {
                    angulo = i * (360 / qtd_recortes) + rotacao_recortes;
                    rotate([90, 0, angulo])
                        linear_extrude(height = max(d_ext_base, d_ext_topo) / 2 + 10)
                            perfil_recorte_u(
                                largura_recorte,
                                altura_total,
                                profundidade_recorte,
                                raio_fundo_recorte,
                                raio_topo_recorte
                            );
                }
        }
    }
}

// Anel removível: encaixa no fundo do suporte "grande" para travar o copo "pequeno" sem folga
module anel_redutor() {
    h_anel = 22.0;
    inclinacao_grande = (83.5 - 77.5) / 60.0;
    folga_anel = 0.6;

    d_ext_anel_base = 77.5 - folga_anel;
    d_ext_anel_topo = 77.5 + h_anel * inclinacao_grande - folga_anel;

    d_int_anel_base = 72.2;
    d_int_anel_topo = 74.2;
    c = 0.8;

    difference() {
        cylinder(h = h_anel, d1 = d_ext_anel_base, d2 = d_ext_anel_topo);
        translate([0, 0, -0.5])
            cylinder(h = h_anel - c + 0.51, d1 = d_int_anel_base, d2 = d_int_anel_topo);
        translate([0, 0, h_anel - c])
            cylinder(h = c + 0.5, d1 = d_int_anel_topo, d2 = d_int_anel_topo + 2 * (c + 0.5));
    }
}

module relevo_svg_conico() {
    r1 = d_ext_base / 2;
    r2 = d_ext_topo / 2;
    angulo_cone = atan2(r2 - r1, altura_copo);
    z_meio = z_inicio_copo + altura_copo / 2;
    r_meio = (r1 + r2) / 2;

    largura_arte = altura_arte * proporcao_arte;
    dx = largura_arte / fatias_arte;

    z_ext_inicio = (modo_relevo == "alto") ? -1.0 : -profundidade_relevo;
    h_ext = profundidade_relevo + 1.0;

    translate([deslocamento_x, deslocamento_y, 0])
        rotate([0, 0, rotacao_arte])
            for (i = [0 : fatias_arte - 1]) {
                x_pos = -largura_arte / 2 + (i + 0.5) * dx;
                ang = (x_pos / r_meio) * (180 / PI);

                rotate([0, 0, ang])
                    translate([0, -r_meio, z_meio])
                        rotate([90 + angulo_cone, 0, 0])
                            translate([0, 0, z_ext_inicio])
                                linear_extrude(height = h_ext)
                                    translate([-x_pos, 0])
                                        intersection() {
                                            resize([largura_arte, altura_arte])
                                                import(arquivo_svg, center = true);
                                            translate([x_pos, 0])
                                                square([dx * 1.08, altura_arte + 2], center = true);
                                        }
            }
}

if (modo_impressao == "teste_encaixe") {
    linear_extrude(height = 10)
        difference() {
            octogono_arredondado(
                largura_base_carro, comprimento_base_carro, tamanho_dobra,
                reducao_topo, raio_canto_base
            );
            octogono_arredondado(
                largura_base_carro, comprimento_base_carro, tamanho_dobra,
                reducao_topo + espessura_parede, max(1, raio_canto_base - espessura_parede)
            );
        }
} else if (modo_impressao == "anel_redutor") {
    anel_redutor();
} else {
    if (usar_arte_svg && modo_relevo == "alto") {
        union() {
            suporte_completo();
            relevo_svg_conico();
        }
    } else if (usar_arte_svg && modo_relevo == "baixo") {
        difference() {
            suporte_completo();
            relevo_svg_conico();
        }
    } else {
        suporte_completo();
    }
}