# -*- coding: utf-8 -*-
"""
Correções manuais do banco de questões, por edição do ENEM.

- REVISAO_MANUAL: classificações (disciplina, conteúdo) corrigidas após a leitura do enunciado completo.
- CORRECOES_ALTERNATIVAS: alternativas corrigidas pelo texto do caderno oficial do INEP, onde a fonte textual
  tem erro de transcrição (veja a opção --auditar do importador).

As chaves internas são (número da questão, língua estrangeira ou None).
"""
from __future__ import annotations

Chave = tuple[int, "str | None"]

REVISAO_MANUAL: dict[int, dict[Chave, tuple[str, str]]] = {
    2022: {
        # Ciências Humanas
        (52, None): ("Geografia", "Espaço agrário, indústria e economia"),     # espaço rural e cidade
        (53, None): ("História", "Brasil Império"),                             # mulheres e leitura no Segundo Reinado
        (54, None): ("História", "Brasil Império"),                             # trabalhadores na capital do Império
        (56, None): ("Sociologia", "Tecnologia, mídia e sociedade"),            # exclusão digital na pandemia
        (57, None): ("Filosofia", "Filosofia moderna e contemporânea"),         # Foucault, Vigiar e punir
        (58, None): ("História", "Povos indígenas, africanos e diversidade cultural"),
        (60, None): ("Sociologia", "Tecnologia, mídia e sociedade"),            # celulares e relações humanas
        (61, None): ("Sociologia", "Trabalho e sociedade"),                     # tecnologia e dublagem
        (62, None): ("Geografia", "Geopolítica e cartografia"),                 # Mercosul
        (65, None): ("Sociologia", "Cultura, identidade e movimentos sociais"),
        (66, None): ("História", "Brasil Império"),                             # lei educacional de 1827
        (67, None): ("Sociologia", "Cultura, identidade e movimentos sociais"), # movimento por moradia
        (68, None): ("Geografia", "Geopolítica e cartografia"),                 # estratégia dos EUA
        (69, None): ("Geografia", "Geopolítica e cartografia"),                 # anexação da Crimeia
        (72, None): ("Geografia", "Espaço urbano e população"),                 # distância moradia–emprego
        (78, None): ("Geografia", "Geopolítica e cartografia"),                 # escala cartográfica
        (84, None): ("Filosofia", "Filosofia moderna e contemporânea"),         # Deleuze
        (85, None): ("História", "Idade Moderna e Contemporânea"),              # Inquisição, séc. XV–XIX
        (88, None): ("Filosofia", "Filosofia antiga e medieval"),               # Sêneca
        (89, None): ("História", "Povos indígenas, africanos e diversidade cultural"),  # sociedades pré-colombianas
        # Ciências da Natureza
        (91, None): ("Química", "Oxirredução, eletroquímica e termoquímica"),   # persulfato e TCE
        (101, None): ("Química", "Química ambiental e energia"),                # etanol de cana-de-açúcar
        (106, None): ("Química", "Química orgânica"),                           # derivados da penicilamina
        (109, None): ("Química", "Radioatividade"),                             # meia-vida
        (117, None): ("Química", "Transformações e reações químicas"),          # CaCO3 + HCl
        (124, None): ("Química", "Oxirredução, eletroquímica e termoquímica"),  # ozônio como oxidante
        (133, None): ("Biologia", "Fisiologia humana e animal"),                # sistema imune e tumor
        (134, None): ("Física", "Ondas, óptica e radiação"),                    # eco sonoro
        # Matemática
        (142, None): ("Matemática", "Análise combinatória"),
        (146, None): ("Matemática", "Equações e inequações"),
        (150, None): ("Matemática", "Funções"),                                 # trajetória parabólica
        (153, None): ("Matemática", "Geometria espacial"),
        (154, None): ("Matemática", "Porcentagem e matemática financeira"),
        (155, None): ("Matemática", "Análise combinatória"),
        (169, None): ("Matemática", "Geometria espacial"),
        (172, None): ("Matemática", "Geometria espacial"),
        (178, None): ("Matemática", "Geometria espacial"),
    },
}

CORRECOES_ALTERNATIVAS: dict[int, dict[Chave, dict[str, str]]] = {
    2022: {
        (1, "espanhol"): {"A": "Difundir a arte iconográfica indígena mexicana."},
        (4, "espanhol"): {"A": "Descaso diante da problemática de crianças em situação de rua."},
        (5, "espanhol"): {
            "A": "Evidenciar a importância de uma rede de apoio para as mães na criação de seus filhos.",
            "B": "Denunciar a disparidade entre o trabalho das mães de diferentes classes sociais.",
            "D": "Ratificar a romantização da dedicação das mães na educação das crianças.",
        },
        (13, None): {"A": "Apontam o desenvolvimento econômico como solução para ampliar o uso da rede."},
        (20, None): {"A": "Promovam a melhoria da aptidão física da população, dedicando-se mais tempo aos esportes."},
        (36, None): {"E": "Responsabilizar os agentes públicos pela demora na tomada de decisões."},
        (40, None): {"E": "Preocupação do vaqueiro em demonstrar sua virilidade."},
        (49, None): {"D": "Tectônica de placas."},
        (50, None): {"D": "Competição entre farmacologia internacional e produtos da fitoterapia."},
        (60, None): {"E": "Cognitiva, favorecendo a aprendizagem pelas ferramentas virtuais."},
        (63, None): {"A": "Da nobreza, proveniente da obrigação de proteção ao campesinato livre."},
        (69, None): {"E": "A expulsão das forças navais ocidentais garantiria a soberania nacional."},
        (89, None): {"C": "Heranças culturais constituídas em saberes próprios."},
        (132, None): {"D": "Competição do vírus e da bactéria no hospedeiro."},
        # A fonte omitiu a alternativa A ("0") e deslocou as letras das demais.
        (144, None): {"A": "0", "B": "6", "C": "7", "D": "8", "E": "9"},
        (166, None): {"A": "0", "B": "1", "C": "2", "D": "3", "E": "4"},
    },
    2021: {
        # A fonte omitiu a figura da alternativa A e deslocou as letras das demais; a figura A foi recortada do caderno.
        (105, None): {
            "A": "![Alternativa A](transcricoes/2021/q105-a.png)",
            "B": "![Alternativa B](https://enem.dev/2021/questions/105/687ce5ec-dd77-42de-b36f-2783bcb67736.jpg)",
            "C": "![Alternativa C](https://enem.dev/2021/questions/105/91a18cde-42ad-42f5-862d-b78c16ee7f0a.jpg)",
            "D": "![Alternativa D](https://enem.dev/2021/questions/105/67c0a2c9-deab-456f-8508-1099c98277f8.jpg)",
            "E": "![Alternativa E](https://enem.dev/2021/questions/105/b68b115c-a5ed-4665-99a7-01cdc4305c38.jpg)",
        },
        # A fonte cortou a alternativa D e omitiu a E.
        (175, None): {"D": "8 trapézios isósceles e 12 quadrados.", "E": "12 trapézios escalenos e 12 retângulos."},
    },
    2023: {
        # Erros de digitação, palavras omitidas e letras da alternativa coladas ao texto, conferidos com o caderno azul.
        (5, "espanhol"): {"D": "Descuido da população com os sonhos dos imigrantes."},
        (27, None): {"B": "Utilização do travessão na marcação do aposto."},
        (38, None): {"E": "Estímulo ao estudo da poesia indígena."},
        (40, None): {"E": "Impossibilidade de uso controlado de substâncias exógenas."},
        (43, None): {"C": "Frases curtas e diretas no relato da vida e da morte do homenageado."},
        (45, None): {"A": "Sensibilizar o idoso a respeito dos cuidados com a saúde."},
        (54, None): {"C": "Demonstrar uma premissa realista."},
        (55, None): {"A": "Consumo de produtos culturais elaborados no mesmo sistema produtivo do capitalismo."},
        (57, None): {"E": "Relações interpessoais mediadas pela autonomia dos indivíduos."},
        (75, None): {"A": "Rejeição de costumes elitistas."},
        (97, None): {"C": "Aumento da concentração de CO2."},
        (98, None): {"A": "Ácidos nucleicos."},
        # Velocidade é v (minúsculo), como no quadro do enunciado.
        (100, None): {
            "A": "v = 0 e a ≠ 0 para cima.",
            "B": "v ≠ 0 para cima e a = 0.",
            "C": "v = 0 e a ≠ 0 para baixo.",
            "D": "v ≠ 0 para cima e a ≠ 0 para cima.",
            "E": "v ≠ 0 para baixo e a ≠ 0 para baixo.",
        },
        (111, None): {"E": "Comprimento de onda."},
        # A fonte repetiu a alternativa A na C.
        (114, None): {"C": "Aceleração: T1 = 0 e T2 = 600; frenagem: T1 = 600 e T2 = 0."},
        # As alternativas são gráficos P × T; a fonte só trouxe a figura da E. As cinco foram recortadas do caderno.
        (132, None): {letra: f"![Alternativa {letra}](transcricoes/2023/q132-{letra.lower()}.png)" for letra in "ABCDE"},
        (143, None): {"C": "13"},
        # O ângulo é α (alfa), como na figura; a fonte trocou por "a"/"A".
        (172, None): {
            "A": "0° < α < 90°",
            "B": "α = 90°",
            "C": "90° < α < 180°",
            "D": "α = 180°",
            "E": "180° < α < 360°",
        },
    },
}

# Itens sem habilidade nos microdados do INEP. A habilidade foi atribuída pela leitura do enunciado, com a
# Matriz de Referência: (número, língua) → (habilidade, motivo).
HABILIDADE_MANUAL: dict[int, dict[Chave, tuple[int, str]]] = {
    2021: {
        # Item anulado (sem gabarito nem parâmetros): só entra na prova completa, para manter a numeração.
        (138, None): (2, "contagem de painéis com restrições: H2, princípios de contagem"),
    },
}
