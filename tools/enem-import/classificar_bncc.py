#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Reclassifica o banco de questões pela BNCC e gera a matriz Q das habilidades fundamentais.

    cd backend
    python tools/enem-import/classificar_bncc.py            # gera Sql/bncc_taxonomia.sql e o relatório
    python tools/enem-import/classificar_bncc.py --amostra 30   # imprime questões sorteadas para conferência
    python tools/enem-import/classificar_bncc.py --saida bncc_taxonomia_2024.sql   # edição nova: outro script

Entrada: os scripts de carga já gerados (Sql/enem_<ano>.sql), lidos por leitor_sql.py. Não usa rede.

Duas classificações saem daqui:

1. **Objeto de conhecimento (BNCC)**. Em Linguagens, a habilidade do INEP define o objeto (como antes). Nas
   demais áreas, parte-se da classificação anterior (que já incorporava a revisão manual de 2022) e, quando um
   conteúdo foi desmembrado em objetos mais específicos, palavras-chave escolhem o sucessor (DESMEMBRAMENTO).

2. **Matriz Q** (Tatsuoka, 1983): para cada questão, as habilidades fundamentais que ela exige além do
   conteúdo. As regras olham a estrutura da questão (tamanho do texto-base, tabelas em Markdown, imagens,
   alternativas numéricas ou algébricas), as palavras do enunciado e a habilidade do INEP. Cada questão recebe
   também o eixo cognitivo do ENEM, deduzido do verbo da sua habilidade na Matriz de Referência.

Saídas:
- src/Estudenem.Infrastructure/Persistence/Migrations/Sql/bncc_taxonomia.sql (migration TaxonomiaBncc);
- tools/enem-import/relatorio_bncc.md (distribuição por objeto e por habilidade fundamental).
"""
from __future__ import annotations

import argparse
import random
import re
import sys
import unicodedata
from collections import Counter, defaultdict
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
import matriz_referencia as mr  # noqa: E402
import taxonomia_bncc as tb  # noqa: E402
from leitor_sql import DIR_SQL, ler_todas  # noqa: E402

ARQ_SQL = DIR_SQL / "bncc_taxonomia.sql"
ARQ_RELATORIO = Path(__file__).parent / "relatorio_bncc.md"

# ── Texto ───────────────────────────────────────────────────────────────────
RE_IMG = re.compile(r"!\[([^\]]*)\]\(([^)\s]*)\)")
RE_FONTE = re.compile(r"^\s*(Dispon[íi]vel em|Acesso em|Fonte:|Adaptado de|[A-ZÀ-Ú]{3,}[A-ZÀ-Ú ,.]*\.\s).*$", re.MULTILINE)
RE_URL = re.compile(r"https?://\S+|www\.\S+")
RE_TABELA_MD = re.compile(r"^\s*\|.*\|\s*$", re.MULTILINE)
PALAVRA_INTEIRA = {"media", "polar", "lente", "amina", "ester", "folha", "ima", "imas", "som", "sons", "eco", "campo",
                   "terra", "log ", "pcr", "ogm", "fases", "vetor", "clone", "boia", "fuso", "kj", "moda"}


def sem_acentos(texto: str) -> str:
    t = unicodedata.normalize("NFKD", texto.lower())
    return "".join(c for c in t if not unicodedata.combining(c))


def normalizar(texto: str) -> str:
    t = RE_IMG.sub(" ", texto or "")
    t = re.sub(r"Dispon[íi]vel em:.*", " ", t)
    t = RE_URL.sub(" ", t)
    return re.sub(r"\s+", " ", sem_acentos(t))


def prosa(texto: str) -> str:
    """Texto corrido do enunciado, sem imagens, tabelas, links e referências bibliográficas."""
    t = RE_IMG.sub(" ", texto or "")
    t = RE_TABELA_MD.sub(" ", t)
    t = RE_FONTE.sub(" ", t)
    t = RE_URL.sub(" ", t)
    return t


def palavras(texto: str) -> int:
    return len(re.findall(r"[A-Za-zÀ-ÿ]{2,}", texto))


def ocorrencias(texto: str, termo: str) -> int:
    if termo == "%":
        return texto.count("%")
    if len(termo.strip()) <= 4 or termo in PALAVRA_INTEIRA:
        return len(re.findall(r"(?<![a-z0-9])" + re.escape(termo.strip()) + r"(?:s|es)?(?![a-z0-9])", texto))
    return len(re.findall(r"(?<![a-z0-9])" + re.escape(termo), texto))


def pontuar(texto: str, termos: list[str]) -> float:
    total = 0.0
    for termo in termos:
        n = ocorrencias(texto, termo)
        if n:
            total += (2.0 if " " in termo.strip() else 1.0) * min(n, 3)
    return total


def tem(texto: str, termos: list[str]) -> bool:
    return any(ocorrencias(texto, termo) for termo in termos)


# ── 1. Objeto de conhecimento ───────────────────────────────────────────────
# Objetos que não podem roubar uma questão que fala explicitamente do objeto padrão.
BLOQUEIOS = {
    "MAT-EQU": ["funcao", "f(x)", "grafico"],
    "MAT-EST": ["grafico de", "tabela"],
}


def objeto_de_conhecimento(q: dict) -> tuple[str, str]:
    """(código do objeto, método de classificação)."""
    if q["area"] == "LC":
        codigo = tb.LC_POR_HABILIDADE[q["habilidade"]]
        if codigo == "LEM":
            codigo = "ING" if q["lingua"] == "ingles" else "ESP"
        return codigo, "habilidade"

    padrao, alternativos = tb.DESMEMBRAMENTO[(q["disciplina"], q["conteudo"])]
    if not alternativos:
        return padrao, q["metodo"]
    t = normalizar(q["enunciado"] + " " + " ".join(q["alternativas"].values()))
    placar = {c: pontuar(t, kws) for c, kws in alternativos.items()
              if not (c in BLOQUEIOS and tem(t, BLOQUEIOS[c]))}
    candidatos = {c: s for c, s in placar.items() if s >= tb.LIMIAR.get(c, 2)}
    if candidatos:
        return max(candidatos, key=candidatos.get), "palavras-chave"
    if padrao == "MAT-FAQ":
        return funcoes(t, q["metodo"])
    return padrao, q["metodo"]


# Sinais de que a questão trata de uma função (lei, gráfico de uma lei, máximo/mínimo), e não só de ler um
# gráfico de dados ou de resolver uma equação.
TERMOS_FUNCAO = ["funcao", "f(x)", "expressao", "lei de formacao", "maxim", "minim", "vertice", "parabola",
                 "modelo", "modelada", "variacao", "em funcao"]


def funcoes(t: str, metodo: str) -> tuple[str, str]:
    """Desmembra o antigo "Funções": gráficos de dados vão para MAT-GRT e problemas sem função, para MAT-EQU."""
    if tem(t, TERMOS_FUNCAO):
        return "MAT-FAQ", metodo
    if tem(t, ["grafico"]):
        return "MAT-GRT", "palavras-chave"
    return "MAT-EQU", "palavras-chave"


# ── 2. Matriz Q: habilidades fundamentais ───────────────────────────────────
UNIDADE = (r"(?:km/h|m/s|km|m²|m³|cm²|cm³|cm|mm|kg|mg|g|ml|mL|L|kWh|kW|W|J|kJ|kcal|cal|°C|ºC|K|h|min|s|mol|Pa|atm|"
           r"N|V|A|Ω|Hz|dB|t|ha|ppm|g/L|mol/L|nm|µm|ano-luz)")
RE_MEDIDA = re.compile(r"\d[\d.,]*\s?" + UNIDADE + r"(?![A-Za-zÀ-ÿ])")
RE_NOTACAO_CIENTIFICA = re.compile(r"\d\s?[x×·]\s?10\s?(?:\^|<sup>)?\s?-?\d|10\^|10⁻|10[¹²³⁴⁵⁶⁷⁸⁹]")
RE_NUMERO = re.compile(r"\d")
RE_ALGEBRA_ALT = re.compile(r"(?:[a-zA-Z]\s?[=+\-*/^²³]|[=+\-*/^]\s?[a-zA-Z](?![a-zà-ÿ]{2})|\b[a-z]\(\w\)|√)")

TERMOS_GRAFICO = ["grafico", "graficos", "curva", "curvas"]
TERMOS_TABELA = ["tabela", "tabelas", "no quadro", "o quadro", "do quadro", "quadro a seguir", "quadro apresenta",
                 "quadro mostra", "quadro indica", "planilha"]
TERMOS_MAPA = ["mapa", "mapas", "cartograma", "cartografic", "anamorfose", "latitude", "longitude", "escala cartografica",
               "meridiano", "planisferio", "croqui"]
TERMOS_IMAGEM = ["charge", "tirinha", "cartum", "quadrinho", "pintura", "tela ", "obra", "fotografia", "foto ", "cartaz",
                 "anuncio", "propaganda", "infografico", "figura", "imagem", "ilustracao", "esquema", "escultura",
                 "gravura", "grafite", "historia em quadrinhos", "meme", "capa", "logotipo", "desenho"]
TERMOS_PROPORCAO = ["%", "porcent", "percentual", "por cento", "proporc", "razao entre", "razao de", "regra de tres",
                    "diretamente proporcional", "inversamente proporcional", "taxa de", "concentracao", "escala",
                    "fracao", "metade", "dobro", "triplo", "terco", "quarta parte"]
TERMOS_UNIDADES = ["unidade de medida", "unidades de medida", "conversao", "converter", "notacao cientifica",
                   "escala", "litro", "mililitro", "quilometro", "centimetro", "metro cubico", "quilograma", "tonelada",
                   "polegada", "kwh", "quilowatt"]
TERMOS_ALGEBRA = ["equacao", "funcao", "f(x)", "expressao algebrica", "formula", "modelo matematico", "modelada",
                  "incognita", "sistema linear", "lei de formacao", "variavel", "expressao que"]
TERMOS_ESPACIAL = ["vista superior", "vista frontal", "vista lateral", "planificac", "solido", "cubo", "prisma",
                   "cilindr", "cone", "piramide", "esfera", "paralelepipedo", "angulo", "poligono", "triangulo",
                   "retangul", "circunferencia", "simetria", "rotacao", "reflexao", "malha quadriculada",
                   "tridimensional", "perspectiva", "trajeto", "deslocamento", "giro", "coordenada"]
TERMOS_ARGUMENTACAO = ["argument", "tese", "ponto de vista", "pontos de vista", "posicionamento", "defende",
                       "critica", "opiniao", "contra-argument", "persuas", "convencer", "refuta", "justificativa",
                       "posicao do autor", "posicao defendida"]
TERMOS_EXPERIMENTO = ["experimento", "experimental", "experiencia", "hipotese", "grupo controle", "grupo de controle",
                      "variavel", "ensaio", "procedimento", "laboratorio", "amostra", "pesquisadores", "cientistas",
                      "teste", "testes", "tratamento", "resultados obtidos", "montagem", "aparato"]
TERMOS_CALCULO_COMANDO = ["calcul", "quanto", "quantos", "quantas", "qual e o valor", "qual o valor", "valor de",
                          "valor do", "valor da", "total de", "resultado"]

LIMITE_TEXTO_EXTENSO = 120   # palavras de texto corrido no enunciado (cerca de meia coluna do caderno)


def alternativas_numericas(alts: dict[str, str]) -> int:
    """Quantas alternativas são essencialmente números (com unidade, %, R$...)."""
    rotulos = [RE_IMG.sub("", t).strip().rstrip(".") for t in alts.values()]
    if all(re.fullmatch(r"\d|[IVX]+", r) for r in rotulos):
        return 0  # alternativas que só nomeiam opções (1 a 5, I a V) não pedem conta
    n = 0
    for texto in alts.values():
        t = RE_IMG.sub("", texto).strip()
        if not t or not RE_NUMERO.search(t):
            continue
        letras = len(re.findall(r"[A-Za-zÀ-ÿ]", t))
        digitos = len(re.findall(r"\d", t))
        if digitos >= 1 and letras <= 12:
            n += 1
    return n


def alternativas_algebricas(alts: dict[str, str]) -> int:
    return sum(1 for t in alts.values() if RE_ALGEBRA_ALT.search(RE_IMG.sub("", t)) and len(t) < 120)


def alternativas_imagem(alts: dict[str, str]) -> int:
    return sum(1 for t in alts.values() if RE_IMG.search(t) and not RE_IMG.sub("", t).strip())


def eixo_cognitivo(area: str, habilidade: int) -> str:
    """Eixo cognitivo da Matriz de Referência, pelo verbo e pelo objeto da habilidade."""
    d = sem_acentos(mr.HABILIDADES[area][habilidade])
    if "propost" in d and ("intervenc" in d or d.startswith("avaliar")):
        return "EIXO-EP"
    if "argument" in d:
        return "EIXO-CA"
    if (d.startswith("resolver") or d.startswith("calcular") or d.startswith("dimensionar")
            or "situacao-problema" in d or d.startswith("selecionar testes") or d.startswith("avaliar")):
        return "EIXO-SP"
    if (area == "LC" or "grafic" in d or "tabela" in d or "linguagem" in d or "representac" in d
            or d.startswith("interpretar diferentes representacoes")):
        return "EIXO-DL"
    return "EIXO-CF"


def habilidades_fundamentais(q: dict, objeto: str) -> list[str]:
    area, hab = q["area"], q["habilidade"]
    enunciado = q["enunciado"] or ""
    alts = q["alternativas"]
    t = normalizar(enunciado)
    t_completo = normalizar(enunciado + " " + " ".join(alts.values()))
    n_palavras = palavras(prosa(enunciado))
    imagens = len(RE_IMG.findall(enunciado))
    tabela_md = bool(RE_TABELA_MD.search(enunciado))
    alt_num = alternativas_numericas(alts)
    alt_alg = alternativas_algebricas(alts)
    alt_img = alternativas_imagem(alts)
    medidas = RE_MEDIDA.findall(enunciado + " " + " ".join(alts.values()))
    tags: set[str] = set()

    # Leitura: texto-base extenso ou mais de um texto para relacionar.
    varios_textos = bool(re.search(r"texto\s+(i|ii|1|2)\b", t)) or t.count("texto ii") > 0
    if n_palavras >= LIMITE_TEXTO_EXTENSO or varios_textos:
        tags.add("LEITURA")

    # Representações
    if tem(t, TERMOS_GRAFICO) or (area == "MT" and hab == 20) or (alt_img >= 4 and tem(t_completo, ["grafico"])):
        tags.add("GRAFICO")
    if tabela_md or tem(t, TERMOS_TABELA):
        tags.add("TABELA")
    if tem(t, TERMOS_MAPA):
        tags.add("MAPA")
    if (tem(t, TERMOS_IMAGEM) and (imagens or alt_img)) or (imagens and not tags & {"GRAFICO", "TABELA", "MAPA"}):
        tags.add("IMAGEM")
    if alt_img >= 4 and not tags & {"GRAFICO", "MAPA"}:
        tags.add("IMAGEM")

    # Matemática básica (em Matemática, Natureza e nas questões de Humanas com dados numéricos)
    if area in ("MT", "CN") or alt_num >= 3:
        calcula = alt_num >= 3 or (area == "MT" and tem(t, TERMOS_CALCULO_COMANDO) and RE_NUMERO.search(enunciado))
        if calcula:
            tags.add("CALCULO")
        if calcula and tem(t_completo, TERMOS_PROPORCAO):
            tags.add("PROPORCAO")
        if objeto in ("MAT-PRO", "MAT-POR"):
            tags.add("PROPORCAO")
        distintas = {re.sub(r"[\d.,\s]", "", m) for m in medidas}
        if (len(distintas) >= 2 and calcula) or RE_NOTACAO_CIENTIFICA.search(enunciado + " ".join(alts.values())) \
                or (tem(t, TERMOS_UNIDADES) and calcula) or objeto == "MAT-GRA":
            tags.add("UNIDADES")
        if alt_alg >= 3 or (calcula and tem(t, TERMOS_ALGEBRA)) or objeto in ("MAT-EQU", "MAT-FAQ", "MAT-FEL", "MAT-SEQ"):
            tags.add("ALGEBRA")
        if objeto in ("MAT-GPL", "MAT-GES", "MAT-TRI", "MAT-GAN") or (area == "MT" and tem(t, TERMOS_ESPACIAL)):
            tags.add("ESPACIAL")
    if area == "CH" and objeto == "GEO-CAR" and tem(t, ["escala", "fuso", "coordenada"]):
        tags.add("UNIDADES" if "escala" in t else "ESPACIAL")

    # Raciocínio
    if tem(t, TERMOS_ARGUMENTACAO) or (area == "LC" and hab in (22, 23, 24)) or (area == "CH" and hab in (4, 14, 20)):
        tags.add("ARGUMENTACAO")
    if area == "CN" and (pontuar(t, TERMOS_EXPERIMENTO) >= 2 or hab in (15, 29) and tem(t, TERMOS_EXPERIMENTO)):
        tags.add("EXPERIMENTO")

    tags.add(eixo_cognitivo(area, hab))
    ordem = [c for c, *_ in tb.FUNDAMENTAIS]
    return sorted(tags, key=ordem.index)


# ── SQL ─────────────────────────────────────────────────────────────────────
def sql(valor) -> str:
    if valor is None:
        return "NULL"
    if isinstance(valor, (int, float)):
        return str(valor)
    return "'" + str(valor).replace("'", "''") + "'"


def values(linhas: list[list], comentarios: list[str] | None = None) -> str:
    saida = []
    for i, linha in enumerate(linhas):
        sep = "," if i < len(linhas) - 1 else ""
        if comentarios:
            saida.append(f"  -- {comentarios[i]}")
        saida.append("  (" + ", ".join(sql(v) for v in linha) + ")" + sep)
    return "\n".join(saida)


def gerar_sql(questoes: list[dict]) -> str:
    usados = {q["objeto"] for q in questoes}
    topicos = [t for t in tb.TOPICOS if t["codigo"] in usados]
    componentes = [(area, nome, i + 1) for area, nomes in tb.COMPONENTES.items() for i, nome in enumerate(nomes)
                   if any(t["area"] == area and t["componente"] == nome for t in topicos)]
    n_tags = sum(len(q["fundamentais"]) for q in questoes)
    sucessores = []
    for (disc, cont), codigo in tb.SUCESSOR_LC.items():
        sucessores.append([disc, cont, codigo])
    for (disc, cont), (padrao, _) in tb.DESMEMBRAMENTO.items():
        sucessores.append([disc, cont, padrao])
    anos = sorted({q["ano"] for q in questoes})
    incorporadas = "\n".join(f"""UPDATE recurso r SET disciplina_id = lp.id
FROM disciplina antiga, disciplina lp, area a
WHERE r.disciplina_id = antiga.id AND antiga.nome = {sql(nome)}
  AND lp.nome = 'Língua Portuguesa' AND lp.area_id = a.id AND a.sigla = 'LC'
  AND NOT EXISTS (SELECT 1 FROM recurso x WHERE x.disciplina_id = lp.id AND x.conteudo_id IS NOT DISTINCT FROM r.conteudo_id
                                             AND x.url_modelo = r.url_modelo);"""
                             for nome, novo in tb.COMPONENTE_ANTERIOR.items() if novo == "Língua Portuguesa")

    return f"""-- =============================================================================
-- estudenem · Taxonomia BNCC e matriz Q das habilidades fundamentais
--
-- Gerado automaticamente por backend/tools/enem-import/classificar_bncc.py.
-- NÃO EDITE MANUALMENTE: altere o classificador e gere o arquivo novamente.
-- Executado pela migration TaxonomiaBncc, depois das cargas das edições {anos[0]}–{anos[-1]}.
--
-- 1. Renomeia as áreas e as disciplinas para os nomes da BNCC (componentes curriculares).
-- 2. Cria os {len(topicos)} objetos de conhecimento, com unidade temática e habilidades da BNCC.
-- 3. Reclassifica as {len(questoes)} questões (chaves naturais: ano, número e língua).
-- 4. Leva simulados e fontes de estudo da taxonomia anterior para a nova e apaga o que sobrou dela.
-- 5. Grava a matriz Q: {n_tags} associações entre questões e habilidades fundamentais.
-- =============================================================================

-- 1) Áreas: nomes da BNCC (a sigla do INEP continua como chave; a TRI é por área do ENEM)
UPDATE area a SET nome = v.nome
FROM (VALUES
{values([[s, n] for s, n in tb.AREAS_BNCC.items()])}
) AS v(sigla, nome)
WHERE a.sigla = v.sigla;

-- Componentes curriculares: as disciplinas renomeadas mantêm o id (e as fontes de estudo ligadas a elas)
UPDATE disciplina d SET nome = v.novo
FROM (VALUES
{values([[a, n] for a, n in tb.COMPONENTE_ANTERIOR.items() if n not in ("Língua Portuguesa",)])}
) AS v(anterior, novo)
WHERE d.nome = v.anterior
  AND NOT EXISTS (SELECT 1 FROM disciplina x WHERE x.area_id = d.area_id AND x.nome = v.novo);

INSERT INTO disciplina (area_id, nome)
SELECT a.id, v.nome
FROM (VALUES
{values([[a, n] for a, n, _ in componentes])}
) AS v(area, nome)
JOIN area a ON a.sigla = v.area
ON CONFLICT DO NOTHING;

-- 2) Objetos de conhecimento ({len(topicos)})
INSERT INTO conteudo (disciplina_id, nome, codigo, unidade_tematica, habilidades_bncc, resumo)
SELECT d.id, v.nome, v.codigo, v.unidade, v.bncc, v.resumo
FROM (VALUES
{values([[t["area"], t["componente"], t["codigo"], t["nome"], t["unidade"], ", ".join(t["bncc"]), t["resumo"]] for t in topicos])}
) AS v(area, componente, codigo, nome, unidade, bncc, resumo)
JOIN area a ON a.sigla = v.area
JOIN disciplina d ON d.area_id = a.id AND d.nome = v.componente
ON CONFLICT (disciplina_id, nome) DO UPDATE
  SET codigo = EXCLUDED.codigo, unidade_tematica = EXCLUDED.unidade_tematica,
      habilidades_bncc = EXCLUDED.habilidades_bncc, resumo = EXCLUDED.resumo;

-- 3) Questões ({len(questoes)})
UPDATE questao q SET disciplina_id = c.disciplina_id, conteudo_id = c.id, metodo_classificacao = v.metodo
FROM (VALUES
{values([[q["ano"], q["numero"], q["lingua"], q["objeto"], q["metodoBncc"]] for q in questoes])}
) AS v(ano, numero, lingua, codigo, metodo)
JOIN conteudo c ON c.codigo = v.codigo
WHERE q.ano = v.ano AND q.numero = v.numero AND q.lingua_estrangeira IS NOT DISTINCT FROM v.lingua;

-- 4) Simulados focados num conteúdo da taxonomia anterior passam ao objeto que o sucedeu
UPDATE simulado s SET conteudo_id = novo.id
FROM (VALUES
{values(sucessores)}
) AS v(disciplina, conteudo, codigo)
JOIN disciplina d ON d.nome = v.disciplina
JOIN conteudo antigo ON antigo.disciplina_id = d.id AND antigo.nome = v.conteudo AND antigo.codigo IS NULL
JOIN conteudo novo ON novo.codigo = v.codigo
WHERE s.conteudo_id = antigo.id;

-- Fontes de estudo das disciplinas incorporadas a Língua Portuguesa (uma de cada vez: as duas podem ter a mesma fonte)
{incorporadas}

-- O que sobrou da taxonomia anterior
DELETE FROM recurso r USING conteudo c WHERE r.conteudo_id = c.id AND c.codigo IS NULL;
DELETE FROM conteudo c
 WHERE c.codigo IS NULL
   AND NOT EXISTS (SELECT 1 FROM questao q WHERE q.conteudo_id = c.id)
   AND NOT EXISTS (SELECT 1 FROM simulado s WHERE s.conteudo_id = c.id);
DELETE FROM recurso r USING disciplina d
 WHERE r.disciplina_id = d.id AND NOT EXISTS (SELECT 1 FROM conteudo c WHERE c.disciplina_id = d.id);
DELETE FROM disciplina d
 WHERE NOT EXISTS (SELECT 1 FROM conteudo c WHERE c.disciplina_id = d.id)
   AND NOT EXISTS (SELECT 1 FROM questao q WHERE q.disciplina_id = d.id);

-- 5) Habilidades fundamentais e eixos cognitivos ({len(tb.FUNDAMENTAIS)})
INSERT INTO componente (codigo, nome, grupo, descricao, ordem)
VALUES
{values([[c, n, g, d, i + 1] for i, (c, n, g, d) in enumerate(tb.FUNDAMENTAIS)])}
ON CONFLICT (codigo) DO UPDATE SET nome = EXCLUDED.nome, grupo = EXCLUDED.grupo,
                                   descricao = EXCLUDED.descricao, ordem = EXCLUDED.ordem;

-- Matriz Q ({n_tags} associações)
INSERT INTO questao_componente (questao_id, componente_id)
SELECT q.id, c.id
FROM (VALUES
{values([[q["ano"], q["numero"], q["lingua"], " ".join(q["fundamentais"])] for q in questoes])}
) AS v(ano, numero, lingua, codigos)
JOIN questao q ON q.ano = v.ano AND q.numero = v.numero AND q.lingua_estrangeira IS NOT DISTINCT FROM v.lingua
JOIN componente c ON c.codigo = ANY (string_to_array(v.codigos, ' '))
ON CONFLICT DO NOTHING;

-- Conferência: a migration falha (e é desfeita) se alguma questão ficou fora da nova taxonomia.
DO $$
DECLARE
  sem_bncc integer := (SELECT COUNT(*) FROM questao q JOIN conteudo c ON c.id = q.conteudo_id
                        WHERE q.ano BETWEEN {anos[0]} AND {anos[-1]} AND c.codigo IS NULL);
  associacoes integer := (SELECT COUNT(*) FROM questao_componente qc JOIN questao q ON q.id = qc.questao_id
                           WHERE q.ano BETWEEN {anos[0]} AND {anos[-1]});
BEGIN
  IF sem_bncc <> 0 OR associacoes <> {n_tags} THEN
    RAISE EXCEPTION 'Taxonomia BNCC incompleta: % questões sem objeto da BNCC e % associações da matriz Q (esperado: 0 e {n_tags})',
      sem_bncc, associacoes;
  END IF;
END $$;
"""


def relatorio(questoes: list[dict]) -> str:
    total = len(questoes)
    linhas = ["# Relatório da classificação BNCC", "",
              "Gerado por `classificar_bncc.py`. Não edite à mão.", "",
              f"Questões: **{total}** (ENEM {min(q['ano'] for q in questoes)}–{max(q['ano'] for q in questoes)}).", "",
              "## Objetos de conhecimento", "",
              "| Área | Componente | Unidade temática / categoria | Código | Objeto | Questões |",
              "|---|---|---|---|---|---|"]
    por_objeto = Counter(q["objeto"] for q in questoes)
    for t in tb.TOPICOS:
        linhas.append(f"| {t['area']} | {t['componente']} | {t['unidade']} | {t['codigo']} | {t['nome']} | {por_objeto.get(t['codigo'], 0)} |")
    linhas += ["", "## Método de classificação", "", "| Método | Questões |", "|---|---|"]
    for m, n in Counter(q["metodoBncc"] for q in questoes).most_common():
        linhas.append(f"| {m} | {n} |")
    linhas += ["", "## Matriz Q: questões por habilidade fundamental", "",
               "| Código | Habilidade | LC | CH | CN | MT | Total | % do banco |", "|---|---|---|---|---|---|---|---|"]
    por_area = defaultdict(Counter)
    for q in questoes:
        for c in q["fundamentais"]:
            por_area[c][q["area"]] += 1
    for c, nome, _, _ in tb.FUNDAMENTAIS:
        n = sum(por_area[c].values())
        linhas.append(f"| {c} | {nome} | " + " | ".join(str(por_area[c][a]) for a in ("LC", "CH", "CN", "MT"))
                      + f" | {n} | {100 * n / total:.1f}% |")
    media = sum(len([c for c in q['fundamentais'] if not c.startswith('EIXO')]) for q in questoes) / total
    linhas += ["", f"Média de habilidades fundamentais por questão (sem o eixo): **{media:.2f}**.", ""]
    return "\n".join(linhas)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--amostra", type=int, default=0, help="imprime N questões sorteadas com a classificação")
    ap.add_argument("--semente", type=int, default=2026)
    ap.add_argument("--saida", default=ARQ_SQL.name,
                    help="nome do script gerado em Sql/ (padrão: %(default)s, o da migration TaxonomiaBncc; "
                         "para uma edição nova, use outro nome e uma migration nova)")
    args = ap.parse_args()

    questoes = ler_todas()
    for q in questoes:
        q["objeto"], q["metodoBncc"] = objeto_de_conhecimento(q)
        q["fundamentais"] = habilidades_fundamentais(q, q["objeto"])

    if args.amostra:
        rng = random.Random(args.semente)
        for q in rng.sample(questoes, args.amostra):
            texto = re.sub(r"\s+", " ", RE_IMG.sub("[IMG]", q["enunciado"]))[:700]
            alts = " | ".join(f"{k}) {re.sub(r'\s+', ' ', RE_IMG.sub('[IMG]', v))[:60]}" for k, v in sorted(q["alternativas"].items()))
            print(f"\n## {q['ano']} Q{q['numero']} {q['lingua'] or ''} · {q['area']} H{q['habilidade']} · "
                  f"{q['conteudo']} → {q['objeto']} · {' '.join(q['fundamentais'])}")
            print(texto)
            print("   ", alts[:400])
        return

    saida = DIR_SQL / args.saida
    saida.write_text(gerar_sql(questoes), encoding="utf-8", newline="\n")
    ARQ_RELATORIO.write_text(relatorio(questoes), encoding="utf-8", newline="\n")
    print(f"{saida.relative_to(DIR_SQL.parents[4])} e {ARQ_RELATORIO.name} gerados para {len(questoes)} questões.")


if __name__ == "__main__":
    main()
