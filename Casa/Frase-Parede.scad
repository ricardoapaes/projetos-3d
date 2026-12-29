// =========================================================
// GERADOR DE FRASES 3D COM EMPACOTAMENTO AUTOMÁTICO + DIAGONAL
// Apenas letras 3D (sem placa de fundo) divididas por mesa
// =========================================================

/* [1. Frase e Placa] */
// Digite a frase inteira separada por espaços (cada palavra vira uma peça)
frase = "Aquele que te guarda não dorme Salmo 121:3";

// 0 = Mostra TODAS as placas para conferência | 1, 2, 3... = Isola só aquela placa para exportar STL
placa_atual = 0; // [0:1:30]

/* [2. Fonte e Medidas das Letras (mm)] */
// Nome da fonte instalada no PC (no OpenSCAD: Ajuda > Lista de Fontes)
fonte = "Segoe Script:style=Bold";

// Altura das letras (mm)
altura_palavras = 30; // [10:1:200]

// Espessura 3D no eixo Z (mm)
espessura_3d = 4; // [1:0.5:20]

// Espaçamento interno entre letras da mesma palavra
espacamento_letras = 1.0; // [0.75:0.02:1.4]

// Engrossa traços finos (ajuda fontes cursivas a não ficarem frágeis)
engrossar_traco = 0.3; // [-0.5:0.1:2.0]

/* [3. Mesa da Impressora (mm)] */
mesa_x = 210; // [100:5:500]
mesa_y = 210; // [100:5:500]

// Margem de segurança em cada borda da mesa (mm)
margem_mesa = 10; // [0:1:30]

// Se uma palavra não couber na horizontal, coloca em uma placa na diagonal
permitir_diagonal = true;

// Mostra o contorno da mesa (azul) e área útil (cinza) só no preview (NÃO sai no STL)
mostrar_mesa = true;

/* [4. Ajuste de Espaçamento na Mesa] */
// Distância horizontal mínima entre palavras na mesma linha (mm)
folga_x = 12; // [2:1:40]

// Distância vertical entre linhas dentro da mesma placa (mm)
folga_y = 10; // [2:1:40]

// Calibração da largura estimada da fonte (aumente se palavras encostarem; diminua se sobrar muito espaço)
fator_largura = 1.15; // [0.6:0.05:2.0]

// Altura total reservada para cada linha (inclui letras altas, acentos e pernas como g/q)
fator_altura_linha = 1.55; // [1.1:0.05:2.5]

/* [5. Qualidade] */
qualidade_curvas = 32; // [12:4:64]


/* [Hidden] */
// =========================================================
// LÓGICA INTERNA DE EMPACOTAMENTO
// =========================================================

area_x = mesa_x - 2 * margem_mesa;
area_y = mesa_y - 2 * margem_mesa;
altura_linha = altura_palavras * fator_altura_linha;

// Verifica se o caractere c pertence à string s (sem usar search() para evitar warnings)
function _char_em(c, s) =
    len([for (i = [0 : len(s) - 1]) if (s[i] == c) 1]) > 0;

// Largura proporcional aproximada por caractere
function _largura_char(c) =
    _char_em(c, "iIljtf1|.,;:!'\"()[] ") ? 0.36 :
    _char_em(c, "rsvzckx-") ? 0.54 :
    _char_em(c, "mw") ? 0.90 :
    _char_em(c, "IJLTF") ? 0.58 :
    _char_em(c, "MW") ? 1.08 :
    _char_em(c, "ABCDEGHKNOPQRSUVXYZÁÀÂÃÉÊÍÓÔÕÚÇ023456789") ? 0.80 :
    0.62;

function _soma(v, i = 0, acc = 0) =
    i >= len(v) ? acc : _soma(v, i + 1, acc + v[i]);

// Divide a frase por espaços (ignora espaços duplicados ou nas pontas)
function _split_rec(s, i = 0, atual = "", acc = []) =
    i >= len(s) ?
        (len(atual) > 0 ? concat(acc, [atual]) : acc)
    : s[i] == " " ?
        _split_rec(s, i + 1, "", len(atual) > 0 ? concat(acc, [atual]) : acc)
    :
        _split_rec(s, i + 1, str(atual, s[i]), acc);

function dividir_palavras(s) = _split_rec(s);

function largura_palavra(p) =
    len(p) == 0 ? 0 :
    (_soma([for (i = [0 : len(p) - 1]) _largura_char(p[i])])
        * altura_palavras * espacamento_letras * fator_largura)
    + max(0, engrossar_traco * 2);

// Empacota palavras horizontais em linhas que cabem em area_x
function _empacotar_linhas(itens, i = 0, linha_atual = [], larg_atual = 0, acc = []) =
    i >= len(itens) ?
        (len(linha_atual) > 0 ? concat(acc, [linha_atual]) : acc)
    :
        let(
            it = itens[i],
            w = it[1],
            nova_larg = len(linha_atual) == 0 ? w : larg_atual + folga_x + w
        )
        (len(linha_atual) > 0 && nova_larg > area_x) ?
            _empacotar_linhas(itens, i + 1, [it], w, concat(acc, [linha_atual]))
        :
            _empacotar_linhas(itens, i + 1, concat(linha_atual, [it]), nova_larg, acc);

// Preparação dos dados
palavras = dividir_palavras(frase);
itens = [for (p = palavras) [p, largura_palavra(p)]];

itens_normais   = [for (it = itens) if (it[1] <= area_x || !permitir_diagonal) it];
itens_diagonais = [for (it = itens) if (it[1] > area_x && permitir_diagonal) it];

linhas = _empacotar_linhas(itens_normais);
linhas_por_placa = max(1, floor((area_y + folga_y) / (altura_linha + folga_y)));

placas_normais = len(linhas) == 0 ? [] : [
    for (p = [0 : ceil(len(linhas) / linhas_por_placa) - 1])
        ["normal", [
            for (r = [p * linhas_por_placa : min(len(linhas) - 1, (p + 1) * linhas_por_placa - 1)])
                linhas[r]
        ]]
];

placas_diagonais = [
    for (it = itens_diagonais)
        ["diagonal", it]
];

todas_placas = concat(placas_normais, placas_diagonais);
total_placas = len(todas_placas);

echo(str(">>> Total de palavras: ", len(palavras), " | Total de placas geradas: ", total_placas));


// =========================================================
// MÓDULOS DE GEOMETRIA
// =========================================================

module texto_2d(txt) {
    if (engrossar_traco != 0) {
        offset(r = engrossar_traco, $fn = 12)
            text(
                txt,
                size = altura_palavras,
                font = fonte,
                halign = "center",
                valign = "center",
                spacing = espacamento_letras,
                $fn = qualidade_curvas
            );
    } else {
        text(
            txt,
            size = altura_palavras,
            font = fonte,
            halign = "center",
            valign = "center",
            spacing = espacamento_letras,
            $fn = qualidade_curvas
        );
    }
}

module texto_3d(txt) {
    linear_extrude(height = espessura_3d)
        texto_2d(txt);
}

// Contorno visual da mesa (ignorado no STL por causa do "%")
module guia_mesa(num = 0, eh_diagonal = false) {
    if (mostrar_mesa) {
        // Borda externa da mesa
        %color("DodgerBlue", 0.30)
        translate([0, 0, -0.3])
        linear_extrude(height = 0.3)
        difference() {
            square([mesa_x, mesa_y], center = true);
            square([mesa_x - 3, mesa_y - 3], center = true);
        }

        // Limite interno (área útil com margem)
        if (margem_mesa > 0) {
            %color("Gray", 0.25)
            translate([0, 0, -0.2])
            linear_extrude(height = 0.2)
            difference() {
                square([area_x, area_y], center = true);
                square([area_x - 1.5, area_y - 1.5], center = true);
            }
        }

        if (num > 0) {
            rotulo = eh_diagonal ? str("Placa ", num, " (Diagonal)") : str("Placa ", num);
            %color("Red", 0.7)
            translate([-mesa_x / 2 + 10, mesa_y / 2 - 18, 0])
            linear_extrude(height = 0.5)
                text(rotulo, size = 10, font = "Liberation Sans:style=Bold");
        }
    }
}

module desenhar_placa(placa, num) {
    tipo = placa[0];

    if (tipo == "normal") {
        rows = placa[1];
        n_rows = len(rows);
        passo_y = altura_linha + folga_y;

        for (r = [0 : n_rows - 1]) {
            row = rows[r];
            y_pos = ((n_rows - 1) / 2 - r) * passo_y;
            larg_row = _soma([for (it = row) it[1]]) + (len(row) - 1) * folga_x;
            x_inicio = -larg_row / 2;

            for (j = [0 : len(row) - 1]) {
                x_offset = j == 0 ? 0 : _soma([for (k = [0 : j - 1]) row[k][1] + folga_x]);
                x_pos = x_inicio + x_offset + row[j][1] / 2;
                translate([x_pos, y_pos, 0])
                    texto_3d(row[j][0]);
            }
        }
        guia_mesa(num, false);

    } else if (tipo == "diagonal") {
        it = placa[1];
        palavra = it[0];
        w = it[1];
        ang = atan2(area_y, area_x);

        w_rot = w * cos(ang) + altura_linha * sin(ang);
        h_rot = w * sin(ang) + altura_linha * cos(ang);

        if (w_rot > area_x || h_rot > area_y) {
            echo(str("AVISO Placa ", num, ": '", palavra, "' pode ultrapassar até a diagonal da mesa!"));
        }

        rotate([0, 0, ang])
            texto_3d(palavra);

        guia_mesa(num, true);
    }
}


// =========================================================
// EXECUÇÃO
// =========================================================

if (total_placas == 0) {
    echo("ATENÇÃO: A frase está vazia.");
} else if (placa_atual == 0) {
    colunas_preview = 3;
    for (i = [0 : total_placas - 1]) {
        c = i % colunas_preview;
        r = floor(i / colunas_preview);
        translate([c * (mesa_x + 25), -r * (mesa_y + 25), 0])
            desenhar_placa(todas_placas[i], i + 1);
    }
} else if (placa_atual <= total_placas) {
    desenhar_placa(todas_placas[placa_atual - 1], placa_atual);
} else {
    echo(str("ATENÇÃO: placa_atual (", placa_atual, ") é maior que o total de placas (", total_placas, ")."));
}