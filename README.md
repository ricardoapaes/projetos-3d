# Projetos 3D (OpenSCAD)

Coleção de modelos 3D paramétricos desenvolvidos em [OpenSCAD](https://openscad.org/) para impressão 3D, organizados por categoria de uso.

## Estrutura do repositório

```text
.
├── Carro/
│   ├── Extetenso-Copo-Polo.scad
│   ├── Lixeira-Polo.scad
│   └── Suporte-Tablet/
│       ├── socket-suporte-tablet.scad
│       └── suporte-tablet-banco.scad
├── Casa/
│   └── Frase-Parede.scad
├── Chaveiros/
│   ├── Chaveiro-Eichefe.scad
│   └── Batizado-Lucas/
│       ├── Lembranca-Batizado.scad
│       ├── Lembrança-Batizado-Lucas-Minimalista.scad
│       └── Lembrança-Batizado-Lucas.scad
└── Suportes/
    └── Suporte+Fone.scad
```

## Catálogo de modelos

### Carro (`Carro/`)

- **[Extetenso-Copo-Polo.scad](Carro/Extetenso-Copo-Polo.scad)**: Extensor/adaptador de porta-copos com base octogonal para console automotivo (VW Polo). Possui perfis pré-definidos (`grande`, `pequeno`, `custom`) e os modos `suporte`, `teste_encaixe` e `anel_redutor`.
- **[Lixeira-Polo.scad](Carro/Lixeira-Polo.scad)**: Lixeira automotiva com gancho de encaixe para o console, aro trava-sacola e tampa articulada por eixo de filamento 1,75 mm, projetada para impressão sem suportes. Permite alternar `modo` entre visualização (`montado`) e peças individuais (`teste_perfil`, `teste_gancho`, `corpo`, `gancho`, `aro`, `tampa`).
- **[Suporte-Tablet/socket-suporte-tablet.scad](Carro/Suporte-Tablet/socket-suporte-tablet.scad)**: Berço para tablet com capa equipado com molas flexíveis integradas (recomendado em PETG). Inclui os modos `berco` e `teste_encaixe`.
- **[Suporte-Tablet/suporte-tablet-banco.scad](Carro/Suporte-Tablet/suporte-tablet-banco.scad)**: Base curvada com rasgos para cinta de fixação no banco do carro e encaixe traseiro selecionável (`gopro` ou `esfera_17mm`).

### Casa (`Casa/`)

- **[Frase-Parede.scad](Casa/Frase-Parede.scad)**: Gerador paramétrico de frases 3D para parede (letras avulsas, sem placa de fundo), com empacotamento automático conforme as dimensões da mesa de impressão e suporte a posicionamento diagonal para palavras maiores. Use `placa_atual = 0` para pré-visualizar todas as mesas e `1, 2, 3...` para exportar cada placa.

### Chaveiros e Lembranças (`Chaveiros/`)

- **[Chaveiro-Eichefe.scad](Chaveiros/Chaveiro-Eichefe.scad)**: Chaveiro em formato de tábua com logotipo em SVG na frente (relevo alto ou baixo), canaleta opcional e verso personalizável com texto e ícones.
  > **Dependência externa**: espera o arquivo `logo-eichefe.svg` na mesma pasta (e fontes `.ttf` opcionais, caso configuradas).
- **[Batizado-Lucas/Lembrança-Batizado-Lucas.scad](Chaveiros/Batizado-Lucas/Lembrança-Batizado-Lucas.scad)**: Lembrança/pingente de batizado com anjinho na nuvem modelado parametricamente em OpenSCAD, com nome, data e opção de argola configuráveis.
- **[Batizado-Lucas/Lembrança-Batizado-Lucas-Minimalista.scad](Chaveiros/Batizado-Lucas/Lembrança-Batizado-Lucas-Minimalista.scad)**: Medalha de batizado combinando SVG externo e texto paramétrico.
  > **Dependência externa**: espera o arquivo `Lembrança-Batizado-Lucas-Minimalista.svg` na mesma pasta.
- **[Batizado-Lucas/Lembranca-Batizado.scad](Chaveiros/Batizado-Lucas/Lembranca-Batizado.scad)**: Versão autossuficiente da lembrança minimalista de batizado (sem dependências de SVG externo e compatível com fontes padrão / *MakerWorld Parametric Model Maker*).

### Suportes (`Suportes/`)

- **[Suporte+Fone.scad](Suportes/Suporte+Fone.scad)**: Suporte de fone de ouvido para canto de monitor com ajuste por parafuso e porca imprimíveis (espessura de 5 mm a 18 mm). Permite alternar `modo` (`montado` ou `imprimir`) e `lado_monitor` (`esquerdo` ou `direito`).

## Como usar e exportar para STL

1. Abra o arquivo `.scad` desejado no **OpenSCAD** (ou utilize o painel **Customizer** do próprio OpenSCAD para ajustar os parâmetros).
2. Quando o modelo possuir modos de visualização/exportação (ex.: `modo`, `peca` ou `placa_atual`), selecione a peça ou placa específica antes de renderizar.
3. Pressione `F5` para pré-visualização rápida, `F6` para renderização completa da malha e exporte o arquivo `.stl` para o fatiador de sua preferência.
