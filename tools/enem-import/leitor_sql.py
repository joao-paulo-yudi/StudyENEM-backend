# -*- coding: utf-8 -*-
"""
Lê as questões e as alternativas dos scripts de carga já gerados (Sql/enem_<ano>.sql).

A reclassificação pela BNCC (classificar_bncc.py) parte desses scripts, e não das fontes
externas: assim ela é reproduzível só com o repositório, sem rede, e herda as correções
manuais de 2022 (REVISAO_MANUAL), que já estão gravadas neles.
"""
from __future__ import annotations

import re
from pathlib import Path

DIR_SQL = Path(__file__).resolve().parents[2] / "src" / "Estudenem.Infrastructure" / "Persistence" / "Migrations" / "Sql"

COLUNAS_QUESTAO = ["ano", "numero", "dia", "lingua", "area", "disciplina", "conteudo", "habilidade",
                   "codigo_item", "enunciado", "gabarito", "tri_a", "tri_b", "tri_c", "motivo", "metodo"]
COLUNAS_ALTERNATIVA = ["ano", "numero", "lingua", "letra", "texto"]


def _valor(texto: str, i: int):
    """Lê um literal SQL a partir de texto[i]; devolve (valor, próxima posição)."""
    if texto[i] == "'":
        partes, i = [], i + 1
        while True:
            j = texto.index("'", i)
            partes.append(texto[i:j])
            if j + 1 < len(texto) and texto[j + 1] == "'":
                partes.append("'")
                i = j + 2
                continue
            return "".join(partes), j + 1
    m = re.compile(r"NULL|-?\d+(?:\.\d+)?(?:[eE]-?\d+)?").match(texto, i)
    if not m:
        raise ValueError(f"Literal inesperado na posição {i}: {texto[i:i + 40]!r}")
    token = m.group(0)
    if token == "NULL":
        return None, m.end()
    return (float(token) if any(c in token for c in ".eE") else int(token)), m.end()


def _linhas(bloco: str) -> list[list]:
    """Tuplas de um bloco VALUES, ignorando comentários de linha."""
    linhas, i, n = [], 0, len(bloco)
    while i < n:
        c = bloco[i]
        if c == "-" and bloco.startswith("--", i):
            i = bloco.index("\n", i) + 1 if "\n" in bloco[i:] else n
        elif c == "(":
            i += 1
            linha = []
            while True:
                while bloco[i] in " \t\r\n":
                    i += 1
                valor, i = _valor(bloco, i)
                linha.append(valor)
                while bloco[i] in " \t\r\n":
                    i += 1
                if bloco[i] == ",":
                    i += 1
                    continue
                if bloco[i] == ")":
                    i += 1
                    break
                raise ValueError(f"Separador inesperado: {bloco[i:i + 40]!r}")
            linhas.append(linha)
        else:
            i += 1
    return linhas


def _bloco_values(sql: str, cabecalho: str) -> str:
    inicio = sql.index(cabecalho)
    inicio = sql.index("FROM (VALUES", inicio) + len("FROM (VALUES")
    fim = sql.index(") AS v(", inicio)
    return sql[inicio:fim]


def ler_edicao(arquivo: Path) -> list[dict]:
    """Questões da edição, cada uma com as alternativas em 'alternativas' (letra → texto)."""
    sql = arquivo.read_text(encoding="utf-8")
    questoes = [dict(zip(COLUNAS_QUESTAO, linha)) for linha in _linhas(_bloco_values(sql, "INSERT INTO questao"))]
    por_chave = {(q["ano"], q["numero"], q["lingua"]): q for q in questoes}
    for q in questoes:
        q["alternativas"] = {}
    for linha in _linhas(_bloco_values(sql, "INSERT INTO alternativa")):
        alt = dict(zip(COLUNAS_ALTERNATIVA, linha))
        por_chave[(alt["ano"], alt["numero"], alt["lingua"])]["alternativas"][alt["letra"]] = alt["texto"]
    return questoes


def ler_todas(anos: list[int] | None = None) -> list[dict]:
    arquivos = sorted(DIR_SQL.glob("enem_*.sql"))
    questoes = []
    for arq in arquivos:
        ano = int(arq.stem.split("_")[1])
        if anos is None or ano in anos:
            questoes.extend(ler_edicao(arq))
    return questoes


if __name__ == "__main__":
    qs = ler_todas()
    print(len(qs), "questões;", sum(len(q["alternativas"]) for q in qs), "alternativas")
