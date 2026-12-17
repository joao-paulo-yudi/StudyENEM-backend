#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Importador das provas do ENEM (1ª aplicação, caderno AZUL) para o estudenem, uma edição por vez.

Gera, para cada ano:
  - src/Estudenem.Infrastructure/Persistence/Migrations/Sql/enem_<ano>.sql   (carga do banco de questões, executada pela
    migration CargaEnem<ano>: áreas, habilidades, disciplinas, conteúdos, escala TRI, questões e alternativas)
  - src/Estudenem.Api/wwwroot/midia/enem/<ano>/...      (imagens das questões, servidas pelo backend em /midia)
  - tests/Estudenem.Tests/Dados/tri_validacao_<ano>.json (padrões de resposta reais de participantes com a nota
    oficial, usados no teste da TRI; os parâmetros dos itens o teste lê de enem_<ano>.sql)

Requer Python 3.10+ e o Pillow (pip install pillow), usado para otimizar as imagens;
a opção --auditar requer também o pypdf.
Veja README.md nesta pasta.

    python tools/enem-import/importar_enem.py [ANO ...] [--cache DIR] [--auditar] [--revisao]
"""
from __future__ import annotations

import argparse
import csv
import io
import json
import math
import re
import ssl
import statistics
import sys
import time
import unicodedata
import urllib.error
import urllib.request
import zipfile
from collections import Counter, defaultdict
from dataclasses import dataclass, field
from pathlib import Path

from PIL import Image

import matriz_referencia as mr
from correcoes import CORRECOES_ALTERNATIVAS, HABILIDADE_MANUAL, REVISAO_MANUAL

URL_ENEMDEV = "https://api.enem.dev/v1/exams/{ano}/questions?limit=50&offset={offset}"
URL_MARITACA = "https://huggingface.co/datasets/maritaca-ai/enem/resolve/main/{ano}.jsonl"
URL_INEP_ZIP = "https://download.inep.gov.br/microdados/microdados_enem_{ano}.zip"

LINHAS_MICRODADOS = 150_000   # linhas lidas do início do arquivo de participantes dos microdados
N_CALIBRACAO = 3000           # participantes por área usados na calibração da escala
N_VALIDACAO_TESTE = 12        # participantes por área exportados para o teste automatizado
RMSE_MAXIMO = 0.5             # acima disso, os parâmetros da área não reproduzem as notas oficiais e ficam fora da TRI

RAIZ_BACKEND = Path(__file__).resolve().parents[2]
DIR_API = RAIZ_BACKEND / "src" / "Estudenem.Api"
DIR_SQL = RAIZ_BACKEND / "src" / "Estudenem.Infrastructure" / "Persistence" / "Migrations" / "Sql"
DIR_VALIDACAO = RAIZ_BACKEND / "tests" / "Estudenem.Tests" / "Dados"
QUALIDADE_WEBP = 90             # para as JPEG e as fotografias em PNG; as demais PNG são convertidas sem perdas
LIMITE_PNG_SEM_PERDAS = 300 * 1024

USER_AGENT = "estudenem-importador/1.0 (TCC IFSP Salto)"
LINGUA_INEP = {"ingles": "0", "espanhol": "1"}
NOME_LINGUA = {"ingles": "inglês", "espanhol": "espanhol"}
FONTE_ENEMDEV, FONTE_MARITACA, FONTE_CADERNO = "enem.dev", "maritaca-ai/enem", "caderno oficial do INEP"
DESCRICAO_FONTE = {
    FONTE_ENEMDEV: "API pública enem.dev",
    FONTE_MARITACA: "maritaca-ai/enem (Hugging Face, licença Apache-2.0)",
    FONTE_CADERNO: "INEP, caderno azul (transcrição em tools/enem-import/transcricoes)",
}
DIR_TRANSCRICOES = Path(__file__).parent / "transcricoes"

# O servidor do INEP não envia a cadeia intermediária do certificado TLS; o urllib
# não consegue validá-lo. Os arquivos são públicos, então aceitamos o certificado.
CONTEXTO_INEP = ssl._create_unverified_context()


# ── Edições ─────────────────────────────────────────────────────────────────
def sem_ingles(motivo: str = "a fonte textual não tem as questões de inglês desta edição") -> dict:
    return {(n, "ingles"): motivo for n in range(1, 6)}


@dataclass(frozen=True)
class Edicao:
    """
    Uma edição do ENEM e as fontes do texto das questões. A primeira fonte define a ordem (o caderno de
    referência); as seguintes só completam as questões que faltam nela. `lacunas` lista as questões que
    nenhuma fonte tem, com o motivo: a importação falha se faltar alguma outra.
    """
    ano: int
    fontes: tuple[str, ...]
    lacunas: dict[tuple[int, str | None], str] = field(default_factory=dict)

    @property
    def arq_sql(self) -> Path: return DIR_SQL / f"enem_{self.ano}.sql"
    @property
    def dir_midia(self) -> Path: return DIR_API / "wwwroot" / "midia" / "enem" / str(self.ano)
    @property
    def url_midia(self) -> str: return f"/midia/enem/{self.ano}"  # o backend serve essa pasta como arquivo estático
    @property
    def arq_validacao(self) -> Path: return DIR_VALIDACAO / f"tri_validacao_{self.ano}.json"
    @property
    def url_zip(self) -> str: return URL_INEP_ZIP.format(ano=self.ano)


# Desde 2017 a prova tem o formato atual: Linguagens e Humanas no 1º dia, Natureza e Matemática no 2º, e a
# língua estrangeira nas questões 1 a 5. A enem.dev cobre 2009–2023 (só espanhol); a maritaca-ai, 2022–2024 (inglês).
# 2024 fica de fora: a única fonte textual (maritaca-ai) traz o texto da prova para ledor, com a matemática por extenso
# ("fração, numerador…"), algarismos no lugar dos romanos e figuras ausentes; veja o README.
EDICOES = {e.ano: e for e in [
    Edicao(2017, (FONTE_ENEMDEV,), sem_ingles()),
    Edicao(2018, (FONTE_ENEMDEV, FONTE_CADERNO), sem_ingles()),
    Edicao(2019, (FONTE_ENEMDEV, FONTE_CADERNO), sem_ingles()),
    Edicao(2020, (FONTE_ENEMDEV, FONTE_CADERNO), sem_ingles()),
    Edicao(2021, (FONTE_ENEMDEV,), sem_ingles()),
    Edicao(2022, (FONTE_ENEMDEV, FONTE_MARITACA)),
    Edicao(2023, (FONTE_ENEMDEV, FONTE_MARITACA, FONTE_CADERNO)),
]}

# Resíduo de ferramenta de OCR presente em alguns enunciados da enem.dev.
RE_RESIDUO_OCR = re.compile(r"^[ \t]*#{0,6}[ \t]*Translated[ \t]*\(English\).*$", re.IGNORECASE | re.MULTILINE)


def limpar_texto(texto: str) -> str:
    return re.sub(r"\n{3,}", "\n\n", RE_RESIDUO_OCR.sub("", texto)).strip()

# Palavras-chave com 5+ letras que devem casar apenas como palavra inteira
# (as de até 4 letras já são tratadas assim automaticamente).
PALAVRA_INTEIRA = {"media", "polar", "lente", "amina", "ester", "folha"}

MOTIVO_PARAMETROS_INCONSISTENTES = ("Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas "
                                    "oficiais dos participantes: item fora do cálculo da nota no EstudEnem")

MOTIVOS_EXCLUSAO = {
    "bisblg": "Correlação bisserial negativa: item desconsiderado pelo INEP no cálculo da nota",
    "converg": "Parâmetros não convergiram na calibração: item desconsiderado pelo INEP no cálculo da nota",
    "blg": "Parâmetros não estimados na calibração: item desconsiderado pelo INEP no cálculo da nota",
    "bilog": "Parâmetros não convergiram na calibração: item desconsiderado pelo INEP no cálculo da nota",
    "pedagog": "Item anulado pedagogicamente pelo INEP",
}


# ── Rede ────────────────────────────────────────────────────────────────────
def http_get(url: str, cabecalhos: dict | None = None, contexto=None, tentativas: int = 8):
    ultimo = None
    for t in range(tentativas):
        try:
            req = urllib.request.Request(url, headers={"User-Agent": USER_AGENT, **(cabecalhos or {})})
            with urllib.request.urlopen(req, timeout=180, context=contexto) as r:
                return r.read(), r.headers
        except urllib.error.HTTPError as e:
            ultimo = e
            if e.code != 429 and e.code < 500:
                raise
        except (urllib.error.URLError, ConnectionError, TimeoutError) as e:
            ultimo = e
        time.sleep(3 * (t + 1))
    raise RuntimeError(f"Falha ao baixar {url}: {ultimo}")


class ArquivoRemoto(io.RawIOBase):
    """Arquivo somente leitura sobre HTTP Range: permite abrir um .zip remoto e
    extrair só os membros desejados, sem baixar os gigabytes dos microdados."""

    def __init__(self, url: str):
        self.url, self.pos = url, 0
        _, cab = http_get(url, {"Range": "bytes=0-0"}, CONTEXTO_INEP)
        self.tamanho = int(re.search(r"/(\d+)", cab["Content-Range"]).group(1))

    def readable(self): return True
    def seekable(self): return True
    def tell(self): return self.pos

    def seek(self, deslocamento, origem=0):
        base = {0: 0, 1: self.pos, 2: self.tamanho}[origem]
        self.pos = base + deslocamento
        return self.pos

    def readinto(self, buffer):
        if self.pos >= self.tamanho or len(buffer) == 0:
            return 0
        fim = min(self.pos + len(buffer), self.tamanho) - 1
        dados, _ = http_get(self.url, {"Range": f"bytes={self.pos}-{fim}"}, CONTEXTO_INEP)
        buffer[: len(dados)] = dados
        self.pos += len(dados)
        return len(dados)


def zip_remoto(url: str) -> zipfile.ZipFile:
    return zipfile.ZipFile(io.BufferedReader(ArquivoRemoto(url), buffer_size=4 << 20))


# ── Coleta das fontes ───────────────────────────────────────────────────────
def baixar_enemdev(ed: Edicao, cache: Path) -> list[dict]:
    arq = cache / f"enemdev_{ed.ano}.json"
    if arq.exists():
        return json.loads(arq.read_text(encoding="utf-8"))
    questoes: dict[tuple, dict] = {}
    offset = 0
    while True:
        for _ in range(10):
            dados, _ = http_get(URL_ENEMDEV.format(ano=ed.ano, offset=offset))
            pagina = json.loads(dados)
            if "questions" in pagina:
                break
            time.sleep(6)  # limite de requisições da API
        else:
            raise RuntimeError("enem.dev: limite de requisições persistente")
        for q in pagina["questions"]:
            questoes[(q["index"], q["language"] or "")] = q
        if not pagina["metadata"]["hasMore"]:
            break
        offset += 50
        time.sleep(2)
    lista = sorted(questoes.values(), key=lambda q: (q["index"], q["language"] or ""))
    arq.write_text(json.dumps(lista, ensure_ascii=False), encoding="utf-8")
    return lista


def baixar_maritaca(ed: Edicao, cache: Path) -> list[dict]:
    arq = cache / f"maritaca_{ed.ano}.jsonl"
    if not arq.exists():
        dados, _ = http_get(URL_MARITACA.format(ano=ed.ano))
        arq.write_bytes(dados)
    return [json.loads(l) for l in arq.read_text(encoding="utf-8").splitlines() if l.strip()]


def baixar_inep(ed: Edicao, cache: Path) -> tuple[Path, Path]:
    """Itens da prova e o início do arquivo de participantes (MICRODADOS_ENEM_<ano>.csv; RESULTADOS_<ano>.csv desde 2024)."""
    itens = cache / f"ITENS_PROVA_{ed.ano}.csv"
    amostras = [cache / f"{nome}_{ed.ano}_amostra.csv" for nome in ("MICRODADOS_ENEM", "RESULTADOS")]
    amostra = next((a for a in amostras if a.exists()), None)
    if itens.exists() and amostra:
        return itens, amostra
    print(f"Abrindo o zip de microdados do INEP {ed.ano} via HTTP Range...")
    z = zip_remoto(ed.url_zip)
    for info in z.infolist():
        nome = info.filename.rsplit("/", 1)[-1].upper()
        if nome == f"ITENS_PROVA_{ed.ano}.CSV":
            itens.write_bytes(z.read(info))
        elif nome in (f"MICRODADOS_ENEM_{ed.ano}.CSV", f"RESULTADOS_{ed.ano}.CSV"):
            amostra = cache / f"{nome.removesuffix(f'_{ed.ano}.CSV')}_{ed.ano}_amostra.csv"
            with z.open(info) as origem, open(amostra, "wb") as destino:
                for n, linha in enumerate(origem):
                    if n > LINHAS_MICRODADOS:
                        break
                    destino.write(linha)
    if not itens.exists() or not amostra:
        raise RuntimeError(f"Microdados do ENEM {ed.ano}: arquivo de itens ou de participantes não encontrado")
    return itens, amostra


# ── Cadernos e itens ────────────────────────────────────────────────────────
def area_da_posicao(numero: int) -> str:
    for sigla in ("MT", "CN", "CH", "LC"):
        if numero >= mr.AREAS[sigla]["inicio"]:
            return sigla
    raise ValueError(numero)


def posicao_no_caderno(r: dict) -> int:
    """
    Posição do item na numeração da prova (1 a 180). Os microdados de 2017 numeram cada área a partir de 1, e em
    Linguagens as questões de inglês ocupam 1–5, as de espanhol 6–10 e as demais 11–50.
    """
    pos = int(r["CO_POSICAO"])
    if r["_relativa"]:
        if r["SG_AREA"] == "LC":
            pos = pos - 5 if pos > 5 and (pos > 10 or r["TP_LINGUA"] == LINGUA_INEP["espanhol"]) else pos
        else:
            pos += mr.AREAS[r["SG_AREA"]]["inicio"] - 1
    return pos


def ler_itens(arq: Path) -> dict[str, list[dict]]:
    por_caderno: dict[str, list[dict]] = defaultdict(list)
    with open(arq, encoding="latin-1", newline="") as f:
        for r in csv.DictReader(f, delimiter=";"):
            por_caderno[r["CO_PROVA"]].append(r)
    for itens in por_caderno.values():
        area = itens[0]["SG_AREA"]
        relativa = area != "LC" and max(int(r["CO_POSICAO"]) for r in itens) <= 45 and mr.AREAS[area]["inicio"] > 1 \
            or area == "LC" and max(int(r["CO_POSICAO"]) for r in itens) == 50
        for r in itens:
            r["_relativa"] = relativa
            r["CO_POSICAO"] = str(posicao_no_caderno(r))
            r["TP_LINGUA"] = r.get("TP_LINGUA") or ""
        itens.sort(key=lambda r: (int(r["CO_POSICAO"]), r["TP_LINGUA"]))
    return por_caderno


def identificar_caderno(por_caderno, area: str, gabaritos: dict[int, str], lingua_1a5: str) -> tuple[str, int]:
    """Caderno (CO_PROVA) da área cujo gabarito mais coincide com o da fonte textual, e o número de coincidências."""
    candidatos = []
    for cp, itens in por_caderno.items():
        if itens[0]["SG_AREA"] != area or itens[0].get("IN_ITEM_ADAPTADO") == "1":
            continue
        acertos = sum(
            1 for r in itens
            if (int(r["CO_POSICAO"]) > 5 or r["TP_LINGUA"] == lingua_1a5)
            and gabaritos.get(int(r["CO_POSICAO"])) == r["TX_GABARITO"]
        )
        candidatos.append((-acertos, int(cp), cp))
    candidatos.sort()
    return candidatos[0][2], -candidatos[0][0]


def caderno_azul(por_caderno, cp: str) -> str:
    """O caderno AZUL da área com os mesmos itens de `cp` (a fonte pode seguir outra cor, como o caderno de Libras)."""
    if por_caderno[cp][0]["TX_COR"].upper() == "AZUL":
        return cp
    itens = {r["CO_ITEM"] for r in por_caderno[cp]}
    area = por_caderno[cp][0]["SG_AREA"]
    azuis = [(len(itens & {r["CO_ITEM"] for r in rs}), c) for c, rs in por_caderno.items()
             if rs[0]["SG_AREA"] == area and rs[0]["TX_COR"].upper() == "AZUL" and rs[0].get("IN_ITEM_ADAPTADO") != "1"]
    comuns, azul = max(azuis)
    if comuns < len(itens):
        raise RuntimeError(f"Nenhum caderno azul tem todos os itens do caderno {cp} ({comuns}/{len(itens)})")
    return azul


# ── Texto e imagens ─────────────────────────────────────────────────────────
RE_IMG = re.compile(r"!\[([^\]]*)\]\(((?:https?://|transcricoes/)[^)\s]+)\)")
RE_IMG_QUALQUER = re.compile(r"!\[[^\]]*\]\([^)]*\)")
RE_IMAGEM_QUEBRADA = re.compile(r"\(https?://[^)\s]*broken-image[^)\s]*\)")
MOJIBAKE = {"�\xad": "í", "�\x81": "Á", "�\x8d": "Í", "�\x8f": "Ï", "�\x90": "Ð", "�\x9d": "Ý"}


def corrigir_mojibake(texto: str) -> str:
    for errado, certo in MOJIBAKE.items():
        texto = texto.replace(errado, certo)
    return texto


def otimizar_imagem(origem: Path, pasta_destino: Path) -> Path:
    """
    Converte a imagem para WebP: sem perdas nas PNG (figuras e gráficos, onde texto fino não pode borrar) e
    com qualidade 90 nas JPEG, que já vêm compactadas com perdas. Uma PNG que passa de 300 KB mesmo sem perdas é
    uma fotografia: vai com qualidade 90 se isso reduzir o arquivo à metade. Se o WebP ficar maior, mantém o original.
    """
    pasta_destino.mkdir(parents=True, exist_ok=True)
    convertida, mantida = pasta_destino / (origem.stem + ".webp"), pasta_destino / origem.name
    if convertida.exists():
        return convertida
    if mantida.exists():
        return mantida

    with Image.open(origem) as img:
        tem_alfa = img.mode in ("LA", "RGBA", "PA") or "transparency" in img.info
        imagem = img.convert("RGBA" if tem_alfa else "RGB")

    def webp(**opcoes) -> bytes:
        buffer = io.BytesIO()
        imagem.save(buffer, "WEBP", method=6, **opcoes)
        return buffer.getvalue()

    png = origem.suffix.lower() == ".png"
    dados = webp(lossless=True) if png else webp(quality=QUALIDADE_WEBP)
    if png and len(dados) > LIMITE_PNG_SEM_PERDAS and len(com_perdas := webp(quality=QUALIDADE_WEBP)) < len(dados) / 2:
        dados = com_perdas

    if len(dados) < origem.stat().st_size:
        convertida.write_bytes(dados)
        return convertida
    mantida.write_bytes(origem.read_bytes())
    return mantida


def baixar_imagem(ed: Edicao, url: str, pasta: str, cache: Path) -> str:
    """Baixa a imagem, otimiza e devolve a URL em que a API serve o arquivo final (/midia/...)."""
    nome = url.rsplit("/", 1)[-1]
    origem = cache / "imagens" / str(ed.ano) / pasta / nome
    if url.startswith("transcricoes/"):
        origem = Path(__file__).parent / url  # figura recortada do caderno oficial
    elif not origem.exists():
        dados, _ = http_get(url)
        origem.parent.mkdir(parents=True, exist_ok=True)
        origem.write_bytes(dados)
    return f"{ed.url_midia}/{pasta}/{otimizar_imagem(origem, ed.dir_midia / pasta).name}"


def localizar_imagens(ed: Edicao, texto: str, pasta: str, cache: Path) -> str:
    return RE_IMG.sub(lambda m: f"![{m.group(1)}]({baixar_imagem(ed, m.group(2), pasta, cache)})", texto)


def texto_alternativo(descricao: str) -> str:
    d = re.sub(r"^\s*Descrição da imagem:\s*", "", descricao or "")
    return re.sub(r"\s+", " ", d.replace("[", "(").replace("]", ")")).strip()


def aplicar_correcoes(ano: int, numero: int, lingua: str | None, alternativas: list[dict]) -> list[dict]:
    correcoes = CORRECOES_ALTERNATIVAS.get(ano, {}).get((numero, lingua))
    if not correcoes:
        return alternativas
    por_letra = {a["letra"]: a["texto"] for a in alternativas}
    por_letra.update(correcoes)
    return [{"letra": letra, "texto": por_letra[letra]} for letra in sorted(por_letra)]


def chaves_da_prova() -> list[tuple[int, str | None]]:
    """As 185 questões de uma edição: 180 e as 5 da outra língua estrangeira."""
    return [(n, lingua) for n in range(1, 6) for lingua in ("espanhol", "ingles")] + [(n, None) for n in range(6, 181)]


def validar(ed: Edicao, questoes: list[dict]) -> None:
    problemas = [
        f"Q{q['numero']} ({q['linguaEstrangeira'] or '-'}): {[a['letra'] for a in q['alternativas']]}"
        for q in questoes
        if [a["letra"] for a in q["alternativas"]] != list("ABCDE") or any(not a["texto"].strip() for a in q["alternativas"])
    ]
    if problemas:
        raise RuntimeError("Questões sem as cinco alternativas A–E: " + "; ".join(problemas))
    presentes = {(q["numero"], q["linguaEstrangeira"]) for q in questoes}
    faltando = [c for c in chaves_da_prova() if c not in presentes and c not in ed.lacunas]
    if faltando:
        raise RuntimeError(f"ENEM {ed.ano}: questões sem fonte textual fora das lacunas declaradas: {faltando}")
    preenchidas = [c for c in ed.lacunas if c in presentes]
    if preenchidas:
        raise RuntimeError(f"ENEM {ed.ano}: lacunas declaradas que agora têm fonte (remova de EDICOES): {preenchidas}")


# ── Conferência com os cadernos oficiais (--auditar) ────────────────────────
FIM_ALTERNATIVAS_PDF = (r"(?= Questões de| INSTRUÇÕES PARA A REDAÇÃO| RASCUNHO DA REDAÇÃO| LINGUAGENS, CÓDIGOS"
                        r"| CIÊNCIAS HUMANAS E SUAS| CIÊNCIAS DA NATUREZA E SUAS| MATEMÁTICA E SUAS| \x01|$)")
# Em geral cada letra sai duplicada no texto extraído ("A A texto"); em algumas páginas, uma vez só ("A texto").
RE_ALTERNATIVAS_PDF = [
    re.compile(r"A A (.*?) B B (.*?) C C (.*?) D D (.*?) E E (.*?)" + FIM_ALTERNATIVAS_PDF),
    re.compile(r"A (.*?) B (.*?) C (.*?) D (.*?) E (.*?)" + FIM_ALTERNATIVAS_PDF),
]
# Alguns cadernos (2018, 2023) embutem fontes cujo texto extraído sai com os códigos deslocados de 29 posições
# ("UHGX]\x03VXD" = "reduz sua"); as letras acentuadas seguem a ordem de glifos da fonte.
FONTE_DESLOCADA = {"i": "á", "k": "â", "m": "ã", "o": "ç", "p": "é", "q": "ê", "t": "í", "y": "ó", "{": "ô", "~": "ú",
                   "¿": "fi"}


def cadernos_oficiais(ed: Edicao, cache: Path) -> list[Path]:
    """PDFs dos cadernos azuis da 1ª aplicação, do zip dos microdados."""
    destinos = [cache / f"ENEM_{ed.ano}_CADERNO_AZUL_DIA_{dia}.pdf" for dia in (1, 2)]
    if all(d.exists() for d in destinos):
        return destinos
    z = zip_remoto(ed.url_zip)
    for dia, caderno, destino in ((1, 1, destinos[0]), (2, 7, destinos[1])):
        padrao = re.compile(rf"P1_CAD_0?{caderno}_DIA_{dia}_AZUL\.pdf$", re.IGNORECASE)
        info = next(i for i in z.infolist() if padrao.search(i.filename))
        destino.write_bytes(z.read(info))
    return destinos


def texto_caderno_oficial(pdf: Path) -> str:
    txt = pdf.with_suffix(".txt")
    if txt.exists():
        return txt.read_text(encoding="utf-8")
    try:
        import logging
        from pypdf import PdfReader
        logging.getLogger("pypdf").setLevel(logging.ERROR)
    except ImportError:
        raise SystemExit("A opção --auditar requer o pacote pypdf: python -m pip install pypdf")
    texto = "\n".join((pagina.extract_text() or "") for pagina in PdfReader(str(pdf)).pages)
    txt.write_text(texto, encoding="utf-8")
    return texto


def decodificar_fonte_deslocada(texto: str) -> str:
    def palavra(m: re.Match) -> str:
        s = m.group(0)
        if not any(0x03 <= ord(c) < 0x20 for c in s):
            return s
        return "".join(FONTE_DESLOCADA.get(c) or (chr(ord(c) + 29) if ord(c) < 0x5E else c) for c in s)
    return re.sub(r"[^ \t\n]+", palavra, texto)


def blocos_oficiais(ano: int, texto: str) -> dict[int, list[str]]:
    """Texto de cada questão do caderno, sem marca d'água e rodapés."""
    texto = decodificar_fonte_deslocada(texto)
    texto = re.sub(rf"(?:ENEM\s*{ano}\s*){{2,}}", " ", texto)
    texto = re.sub(r"\*\d{6}AZ\d+\*", " ", texto)
    # Rodapé ("CN - 2° dia | Caderno 7 - AZUL - 1ª Aplicação") e o número da página numa linha vizinha;
    # o número precisa estar sozinho na linha para não consumir uma alternativa como "E E 5".
    texto = re.sub(r"(?:^[ \t]*\d{1,3}[ \t]*\n)?[ \t]*(?:LC|CH|CN|MT)\s*-\s*\d\s*[°º]\s*dia\s*\|\s*Caderno\s*\d+\s*-\s*AZUL"
                   r"(?:\s*-\s*\d\s*ª\s*Aplicação)?[ \t]*(?:\n[ \t]*\d{1,3}[ \t]*$)?", " ", texto, flags=re.M)
    # Rodapé desde 2023: "5 –LC • 1º DIA • CADERNO 1 • AZUL –", com o número da página colado ou não.
    texto = re.sub(r"(?:\b\d{1,3}\s*)?–?\s*(?:(?:LC|CH|CN|MT)\s*•\s*)?\d\s*º\s*DIA\s*•\s*CADERNO\s*\d+\s*•\s*AZUL\s*–?",
                   " ", texto)
    marcas = [(int(m.group(1)), m.start()) for m in re.finditer(r"QUEST[ÃA]O\s+(\d{1,3})\b", texto)]
    blocos: dict[int, list[str]] = defaultdict(list)
    for i, (numero, inicio) in enumerate(marcas):
        fim = marcas[i + 1][1] if i + 1 < len(marcas) else len(texto)
        blocos[numero].append(re.sub(r"\s+", " ", texto[inicio:fim]))
    return blocos


def alternativas_do_bloco(bloco: str) -> list[str] | None:
    # Usa a última ocorrência do marcador da alternativa A (antes podem existir rótulos de figuras ou o artigo "A").
    for marcador, padrao in zip(("A A ", "A "), RE_ALTERNATIVAS_PDF):
        for inicio in reversed([m.start() for m in re.finditer(rf"(?<!\S){marcador}", bloco)]):
            m = padrao.match(bloco, inicio)
            if m:
                return [s.strip() for s in m.groups()]
    return None


def normalizar_comparacao(texto: str) -> str:
    t = unicodedata.normalize("NFKD", RE_IMG_QUALQUER.sub("", texto or "").lower())
    t = "".join(c for c in t if not unicodedata.combining(c))
    return re.sub(r"[^a-z0-9]", "", t)


def auditar_alternativas(ed: Edicao, questoes: list[dict], cache: Path):
    """Compara as alternativas montadas com o texto extraído dos cadernos oficiais do INEP."""
    oficial: dict[int, list[str]] = defaultdict(list)
    for pdf in cadernos_oficiais(ed, cache):
        for numero, blocos in blocos_oficiais(ed.ano, texto_caderno_oficial(pdf)).items():
            oficial[numero] += blocos
    nao_verificaveis, divergencias = [], []
    for q in questoes:
        candidatos = [alts for alts in map(alternativas_do_bloco, oficial.get(q["numero"], [])) if alts]
        if not candidatos:
            nao_verificaveis.append(q["numero"])
            continue
        fonte = [normalizar_comparacao(a["texto"]) for a in q["alternativas"]]
        # Questões 1–5 aparecem duas vezes no caderno (inglês e espanhol): usa o bloco mais parecido.
        melhor = max(candidatos, key=lambda alts: sum(f == normalizar_comparacao(o) for f, o in zip(fonte, alts)))
        for alternativa, texto_oficial in zip(q["alternativas"], melhor):
            normalizada = normalizar_comparacao(alternativa["texto"])
            if normalizada and normalizada != normalizar_comparacao(texto_oficial):
                divergencias.append((q["numero"], q["linguaEstrangeira"], alternativa["letra"], alternativa["texto"], texto_oficial))
    return sorted(set(nao_verificaveis)), divergencias


# ── Classificação semiautomática ────────────────────────────────────────────
def normalizar(texto: str) -> str:
    t = RE_IMG.sub(" ", texto or "")
    t = re.sub(r"Dispon[íi]vel em:.*", " ", t)
    t = re.sub(r"https?://\S+|www\.\S+", " ", t)
    t = unicodedata.normalize("NFKD", t.lower())
    t = "".join(c for c in t if not unicodedata.combining(c))
    return re.sub(r"\s+", " ", t)


def pontuar(texto: str, palavras: list[str]) -> float:
    total = 0.0
    for p in palavras:
        if p == "%":
            n = texto.count("%")
        elif len(p.strip()) <= 4 or p in PALAVRA_INTEIRA:
            n = len(re.findall(r"(?<![a-z0-9])" + re.escape(p.strip()) + r"(?:s|es)?(?![a-z0-9])", texto))
        else:
            n = len(re.findall(r"(?<![a-z0-9])" + re.escape(p), texto))
        if n:
            total += (2.0 if " " in p.strip() else 1.0) * min(n, 3)
    return total


def classificar(area: str, habilidade: int, lingua: str | None, texto: str) -> tuple[str, str, str]:
    comp = mr.competencia(area, habilidade)
    tax = mr.TAXONOMIA[area]
    t = normalizar(texto)

    if area == "LC":
        disciplina, conteudo = mr.LC_POR_COMPETENCIA[comp]
        if disciplina == "LEM":
            disciplina = "Inglês" if lingua == "ingles" else "Espanhol"
            conteudo = next(iter(tax[disciplina]))
        return disciplina, conteudo, "habilidade"

    if area == "MT":
        permitidos, padrao = mr.MT_POR_COMPETENCIA[comp]
        placar = {c: pontuar(t, tax["Matemática"][c]) for c in permitidos}
        melhor = max(permitidos, key=lambda c: placar[c])
        if placar[melhor] >= 2 and placar[melhor] > placar[padrao]:
            return "Matemática", melhor, "palavras-chave"
        return "Matemática", padrao, "habilidade"

    if area == "CN":
        permitidas, padrao = mr.CN_POR_HABILIDADE[habilidade]
        disciplinas = permitidas or list(tax)
        bonus = 0.5
    else:
        disciplinas, padrao, bonus = list(tax), mr.CH_POR_COMPETENCIA[comp], 1.0

    placar = {(d, c): pontuar(t, kws) for d in disciplinas for c, kws in tax[d].items()}
    por_disciplina = defaultdict(float)
    for (d, _), s in placar.items():
        por_disciplina[d] += s
    if padrao and padrao[0] in por_disciplina:
        por_disciplina[padrao[0]] += bonus
    disciplina = max(disciplinas, key=lambda d: por_disciplina[d])
    if por_disciplina[disciplina] < 2 and padrao:
        return padrao[0], padrao[1], "habilidade"
    conteudos = tax[disciplina]
    conteudo = max(conteudos, key=lambda c: placar[(disciplina, c)])
    if placar[(disciplina, conteudo)] == 0 and padrao and padrao[0] == disciplina:
        conteudo = padrao[1]
    return disciplina, conteudo, "palavras-chave"


# ── TRI: EAP do modelo logístico de 3 parâmetros ────────────────────────────
# Mesma configuração descrita pelo INEP ("Enem: procedimentos de análise"): EAP com
# 40 pontos de quadratura e priori normal padrão. A constante D = 1 foi confirmada
# empiricamente (D = 1,7 não reproduz as notas oficiais).
GRADE = [-4.0 + 8.0 * k / 39 for k in range(40)]
LOG_PRIORI = [-t * t / 2 for t in GRADE]


def tabela_log(a: float, b: float, c: float):
    lp, lq = [], []
    for t in GRADE:
        p = min(max(c + (1 - c) / (1 + math.exp(-a * (t - b))), 1e-12), 1 - 1e-12)
        lp.append(math.log(p))
        lq.append(math.log(1 - p))
    return lp, lq


def eap(tabelas_e_acertos) -> float:
    soma = LOG_PRIORI[:]
    for (lp, lq), acertou in tabelas_e_acertos:
        v = lp if acertou else lq
        for j in range(40):
            soma[j] += v[j]
    m = max(soma)
    w = [math.exp(s - m) for s in soma]
    return sum(GRADE[j] * w[j] for j in range(40)) / sum(w)


def respostas_da_area(area: str, lingua: str, respostas: str) -> str:
    """As 45 respostas da área. Em algumas edições TX_RESPOSTAS_LC traz 50 posições: as 5 de inglês e as 5 de espanhol."""
    if area == "LC" and len(respostas) == 50:
        return (respostas[:5] if lingua == LINGUA_INEP["ingles"] else respostas[5:10]) + respostas[10:]
    return respostas


def calibrar_escalas(ed: Edicao, por_caderno, arq_amostra: Path, cadernos_azul: dict[str, str], presentes: set):
    """Estima, por área, a transformação linear nota = intercepto + inclinação·θ que
    leva a proficiência EAP (métrica dos parâmetros publicados) à nota oficial."""
    cache_tab: dict = {}

    def sequencia(cp: str, area: str, lingua: str) -> list[dict]:
        return [r for r in por_caderno[cp] if area != "LC" or int(r["CO_POSICAO"]) > 5 or r["TP_LINGUA"] == lingua]

    def itens_do_participante(cp: str, area: str, lingua: str):
        chave = (cp, lingua if area == "LC" else "")
        if chave not in cache_tab:
            cache_tab[chave] = [
                (r["TX_GABARITO"], tabela_log(float(r["NU_PARAM_A"]), float(r["NU_PARAM_B"]), float(r["NU_PARAM_C"])))
                if r["IN_ITEM_ABAN"] != "1" and r["NU_PARAM_A"] else None
                for r in sequencia(cp, area, lingua)
            ]
        return cache_tab[chave]

    def caderno_completo(cp: str, area: str, lingua: str) -> bool:
        """O teste só pode reproduzir a nota se todas as questões do participante estiverem no banco."""
        nome = {v: k for k, v in LINGUA_INEP.items()}.get(lingua)
        return all((int(r["CO_POSICAO"]), nome if int(r["CO_POSICAO"]) <= 5 and area == "LC" else None) in presentes
                   for r in sequencia(cp, area, lingua))

    amostras = defaultdict(list)
    validacao = defaultdict(list)
    with open(arq_amostra, encoding="latin-1", newline="") as f:
        for r in csv.DictReader(f, delimiter=";"):
            for area in ("LC", "CH", "CN", "MT"):
                nota, cp = r[f"NU_NOTA_{area}"], r[f"CO_PROVA_{area}"]
                if not nota or float(nota) <= 0 or cp not in por_caderno or r["TP_LINGUA"] not in ("0", "1"):
                    continue
                respostas = respostas_da_area(area, r["TP_LINGUA"], r[f"TX_RESPOSTAS_{area}"])
                registro = (cp, r["TP_LINGUA"], respostas, float(nota))
                if len(amostras[area]) < N_CALIBRACAO:
                    amostras[area].append(registro)
                if cp == cadernos_azul[area] and caderno_completo(cp, area, r["TP_LINGUA"]):
                    validacao[area].append(registro)

    escalas, casos_teste = [], []
    for area in ("LC", "CH", "CN", "MT"):
        thetas, notas = [], []
        for cp, lingua, respostas, nota in amostras[area]:
            itens = itens_do_participante(cp, area, lingua)
            pares = [(tab, (respostas[i] if i < len(respostas) else ".") == gab)
                     for i, item in enumerate(itens) if item for gab, tab in [item]]
            thetas.append(eap(pares))
            notas.append(nota)
        mx, my = statistics.fmean(thetas), statistics.fmean(notas)
        inclinacao = sum((x - mx) * (y - my) for x, y in zip(thetas, notas)) / sum((x - mx) ** 2 for x in thetas)
        intercepto = my - inclinacao * mx
        residuos = [y - (intercepto + inclinacao * x) for x, y in zip(thetas, notas)]
        escalas.append({
            "area": area, "ano": ed.ano,
            "intercepto": round(intercepto, 4), "inclinacao": round(inclinacao, 4),
            "participantes": len(thetas),
            "rmse": round(math.sqrt(statistics.fmean(e * e for e in residuos)), 4),
            "erroMaximo": round(max(abs(e) for e in residuos), 4),
        })
        # Casos de teste: participantes do caderno AZUL espalhados pela distribuição de notas.
        disponiveis = sorted(validacao[area], key=lambda v: v[3])
        passo = max(1, len(disponiveis) // N_VALIDACAO_TESTE)
        for cp, lingua, respostas, nota in disponiveis[::passo][:N_VALIDACAO_TESTE]:
            casos_teste.append({
                "area": area,
                "lingua": ("ingles" if lingua == "0" else "espanhol") if area == "LC" else None,
                "respostas": respostas,
                "notaOficial": nota,
            })
    return escalas, casos_teste


# ── Montagem ────────────────────────────────────────────────────────────────
def motivo_exclusao(texto: str) -> str:
    t = normalizar(texto)
    for chave, descricao in MOTIVOS_EXCLUSAO.items():
        if chave in t:
            return descricao
    return f"Item desconsiderado pelo INEP no cálculo da nota ({texto})"


def montar_questao(ed: Edicao, numero, lingua, item, enunciado, alternativas, fonte):
    area = area_da_posicao(numero)
    habilidade = int(item["CO_HABILIDADE"] or HABILIDADE_MANUAL[ed.ano][(numero, lingua)][0])
    texto_classificacao = enunciado + "\n" + "\n".join(a["texto"] for a in alternativas)
    disciplina, conteudo, metodo = classificar(area, habilidade, lingua, texto_classificacao)
    revisao = REVISAO_MANUAL.get(ed.ano, {})
    if (numero, lingua) in revisao:
        disciplina, conteudo = revisao[(numero, lingua)]
        metodo = "revisão manual"
    excluida = item["IN_ITEM_ABAN"] == "1" or not item["NU_PARAM_A"]
    return {
        "numero": numero,
        "dia": mr.AREAS[area]["dia"],
        "area": area,
        "linguaEstrangeira": lingua,
        "disciplina": disciplina,
        "conteudo": conteudo,
        "classificacao": metodo,
        "habilidade": habilidade,
        "coItem": int(item["CO_ITEM"]),
        "enunciado": enunciado,
        "alternativas": alternativas,
        "gabarito": item["TX_GABARITO"] if item["TX_GABARITO"] in "ABCDE" else None,
        "tri": None if excluida else {
            "a": float(item["NU_PARAM_A"]), "b": float(item["NU_PARAM_B"]), "c": float(item["NU_PARAM_C"]),
        },
        "motivoExclusaoTri": motivo_exclusao(item["TX_MOTIVO_ABAN"]) if excluida else None,
        "fonteTexto": fonte,
    }


def questoes_enemdev(dados: list[dict]) -> list[dict]:
    """Questões da enem.dev num formato comum às fontes; as imagens ainda apontam para a fonte."""
    questoes = []
    for q in dados:
        enunciado = limpar_texto("\n\n".join(p.strip() for p in (q["context"], q["alternativesIntroduction"]) if p and p.strip()))
        alternativas = []
        for a in q["alternatives"]:
            partes = [a["text"].strip()] if a["text"] and a["text"].strip() else []
            if a["file"]:
                partes.append(f"![Alternativa {a['letter']}]({a['file']})")
            alternativas.append({"letra": a["letter"], "texto": "\n\n".join(partes)})
        if RE_IMAGEM_QUEBRADA.search(enunciado + "".join(a["texto"] for a in alternativas)):
            continue  # imagem indisponível na fonte: a questão vem da fonte seguinte, se houver
        # Em 2020 a questão 5 de espanhol vem sem a língua; o gabarito do INEP confere a atribuição.
        lingua = q["language"] or ("espanhol" if q["index"] <= 5 else None)
        questoes.append({"posicao": q["index"], "lingua": lingua, "gabarito": q["correctAlternative"],
                         "enunciado": enunciado, "alternativas": alternativas})
    return questoes


def questoes_maritaca(dados: list[dict]) -> list[dict]:
    """Questões do maritaca-ai/enem: as figuras entram no lugar dos marcadores [[placeholder]], com a descrição como texto alternativo."""
    questoes = []
    for m in dados:
        posicao = int(m["id"].split("_")[1])
        figuras, descricoes = iter(m["figures"]), iter(m["description"])
        enunciado = corrigir_mojibake(m["question"])
        while "[[placeholder]]" in enunciado:
            figura = f"![{texto_alternativo(next(descricoes, ''))}]({next(figuras)})\n\n"
            enunciado = enunciado.replace("[[placeholder]]", figura, 1)
        questoes.append({
            "posicao": posicao, "lingua": "ingles" if posicao <= 5 else None, "gabarito": m["label"],
            "enunciado": enunciado.strip(),
            "alternativas": [{"letra": "ABCDE"[i], "texto": corrigir_mojibake(t).strip()} for i, t in enumerate(m["alternatives"])],
        })
    return questoes


def questoes_transcritas(ed: Edicao) -> list[dict]:
    """
    Questões que faltam nas fontes textuais, transcritas do caderno azul oficial (transcricoes/<ano>.json). A
    numeração já é a do caderno de referência; o gabarito vem dos microdados.
    """
    dados = json.loads((DIR_TRANSCRICOES / f"{ed.ano}.json").read_text(encoding="utf-8"))
    return [{"posicao": q["numero"], "lingua": q.get("lingua"), "gabarito": None, "enunciado": q["enunciado"].strip(),
             "alternativas": [{"letra": "ABCDE"[i], "texto": t} for i, t in enumerate(q["alternativas"])]}
            for q in dados["questoes"]]


def carregar_fonte(ed: Edicao, fonte: str, cache: Path) -> list[dict]:
    if fonte == FONTE_ENEMDEV:
        return questoes_enemdev(baixar_enemdev(ed, cache))
    if fonte == FONTE_CADERNO:
        return questoes_transcritas(ed)
    return questoes_maritaca(baixar_maritaca(ed, cache))


def montar_prova(ed: Edicao, por_caderno, cache: Path):
    """
    Monta as questões da edição a partir das fontes textuais. Cada fonte segue a ordem de um caderno, identificado
    comparando a sequência de gabaritos com a dos cadernos dos microdados. A primeira fonte define o caderno de
    referência; uma questão de outra fonte é levada a ele pelo código do item (CO_ITEM).
    """
    fontes = {f: carregar_fonte(ed, f, cache) for f in ed.fontes}
    cadernos: dict[str, dict[str, str]] = {}
    for fonte, qs in fontes.items():
        if fonte == FONTE_CADERNO:
            continue  # já na numeração do caderno de referência
        lingua = next(q["lingua"] for q in qs if q["lingua"])
        gabaritos = {q["posicao"]: q["gabarito"] for q in qs if q["lingua"] in (None, lingua)}
        cadernos[fonte] = {}
        for area in mr.AREAS:
            cp, coincidencias = identificar_caderno(por_caderno, area, gabaritos, LINGUA_INEP[lingua])
            cadernos[fonte][area] = cp
            print(f"  {fonte} {area}: caderno {cp} ({por_caderno[cp][0]['TX_COR']}), "
                  f"{coincidencias}/45 gabaritos coincidentes")
    referencia = {area: caderno_azul(por_caderno, cp) for area, cp in cadernos[ed.fontes[0]].items()}
    if referencia != cadernos[ed.fontes[0]]:
        print(f"  Caderno de referência (AZUL): {referencia}")
    cadernos[FONTE_CADERNO] = referencia

    questoes: dict[tuple[int, str | None], dict] = {}
    divergencias = []
    for fonte, qs in fontes.items():
        for q in qs:
            area = area_da_posicao(q["posicao"])
            tp = LINGUA_INEP[q["lingua"]] if q["lingua"] else ""
            origem = next(r for r in por_caderno[cadernos[fonte][area]]
                          if int(r["CO_POSICAO"]) == q["posicao"] and r["TP_LINGUA"] == tp)
            item = next((r for r in por_caderno[referencia[area]] if r["CO_ITEM"] == origem["CO_ITEM"] and r["TP_LINGUA"] == tp), None)
            if item is None:
                continue  # item adaptado (caderno ampliado, ledor...), sem correspondente no caderno azul
            numero, lingua = int(item["CO_POSICAO"]), q["lingua"]
            if (numero, lingua) in questoes:
                continue
            if q["gabarito"] and item["TX_GABARITO"] in "ABCDE" and item["TX_GABARITO"] != q["gabarito"]:
                if fonte != ed.fontes[0]:
                    raise RuntimeError(f"Gabarito divergente na questão {numero} ({fonte}): o mapeamento pelo CO_ITEM falhou?")
                divergencias.append((numero, q["gabarito"], item["TX_GABARITO"]))
            pasta = f"q{numero:03d}" + (f"-{lingua}" if lingua else "")
            enunciado = localizar_imagens(ed, q["enunciado"], pasta, cache)
            alternativas = [{"letra": a["letra"], "texto": localizar_imagens(ed, a["texto"], pasta, cache)}
                            for a in aplicar_correcoes(ed.ano, numero, lingua, q["alternativas"])]
            questoes[(numero, lingua)] = montar_questao(ed, numero, lingua, item, enunciado, alternativas, fonte)

    lista = sorted(questoes.values(), key=lambda q: (q["numero"], q["linguaEstrangeira"] or ""))
    return lista, referencia, divergencias


# ── Script SQL da carga (executado pela migration CargaEnem<ano>) ───────────
def sql(valor) -> str:
    """Literal SQL do PostgreSQL para textos, números e nulos."""
    if valor is None:
        return "NULL"
    if isinstance(valor, (int, float)):
        return repr(valor)
    return "'" + str(valor).replace("'", "''") + "'"


def linhas_values(linhas: list[list], comentarios: list[str] | None = None) -> str:
    saida = []
    for i, linha in enumerate(linhas):
        if comentarios:
            saida.append(f"  -- {comentarios[i]}")
        saida.append("  (" + ", ".join(sql(v) for v in linha) + ")" + ("," if i < len(linhas) - 1 else ""))
    return "\n".join(saida)


def listar_numeros(numeros: list[int]) -> str:
    """[1, 2, 3, 4, 5, 34, 174] → "1 a 5, 34 e 174"."""
    faixas: list[list[int]] = []
    for n in sorted(numeros):
        if faixas and n == faixas[-1][1] + 1:
            faixas[-1][1] = n
        else:
            faixas.append([n, n])
    partes = [f"{a} a {b}" if b - a >= 2 else (f"{a}, {b}" if b > a else str(a)) for a, b in faixas]
    return partes[0] if len(partes) == 1 else ", ".join(partes[:-1]) + " e " + partes[-1]


def cobertura(questoes: list[dict]) -> str:
    """Quais questões vieram de uma fonte: "questões 6 a 180; 1 a 5 de espanhol"."""
    def rotulo(ns: list[int]) -> str:
        return "questão " if len(ns) == 1 else "questões "
    comuns = [q["numero"] for q in questoes if not q["linguaEstrangeira"]]
    partes = [rotulo(comuns) + listar_numeros(comuns)] if comuns else []
    for lingua in ("ingles", "espanhol"):
        ns = [q["numero"] for q in questoes if q["linguaEstrangeira"] == lingua]
        if ns:
            partes.append(f"{'' if partes else rotulo(ns)}{listar_numeros(ns)} de {NOME_LINGUA[lingua]}")
    return "; ".join(partes)


def gerar_sql(ed: Edicao, areas, habilidades, escalas, questoes) -> str:
    ano = ed.ano
    n_questoes = len(questoes)
    n_alternativas = sum(len(q["alternativas"]) for q in questoes)
    disciplinas = [[a["sigla"], d["nome"]] for a in areas for d in a["disciplinas"]]
    conteudos = [[a["sigla"], d["nome"], c] for a in areas for d in a["disciplinas"] for c in d["conteudos"]]
    fontes_texto = "\n".join(
        f"--   {DESCRICAO_FONTE[f]}: {'enunciados, alternativas e imagens das ' if i == 0 else ''}"
        f"{cobertura([q for q in questoes if q['fonteTexto'] == f])}."
        for i, f in enumerate(ed.fontes))
    por_motivo = defaultdict(list)
    for (numero, lingua), motivo in ed.lacunas.items():
        por_motivo[(lingua, motivo)].append(numero)
    # Só as edições com alternativas corrigidas pelo caderno oficial citam os cadernos como fonte.
    cadernos = ("\n--   INEP, cadernos de prova do caderno azul: conferência e correção das alternativas."
                if CORRECOES_ALTERNATIVAS.get(ano) else "")
    lacunas = "".join(f"\n-- Fora da carga: questões {listar_numeros(ns)}{' de ' + NOME_LINGUA[l] if l else ''} ({m})."
                      for (l, m), ns in por_motivo.items())

    partes = [f"""-- =============================================================================
-- estudenem · Banco de questões do ENEM {ano} (1ª aplicação, caderno AZUL)
--
-- Gerado automaticamente por backend/tools/enem-import/importar_enem.py.
-- NÃO EDITE MANUALMENTE: altere o importador e gere o arquivo novamente.
-- Executado pela migration CargaEnem{ano} (Estudenem.Infrastructure/Persistence/Migrations).
--
-- Fontes:
--   INEP, Microdados do ENEM {ano} (ITENS_PROVA_{ano}.csv): gabarito oficial, habilidade,
--     parâmetros da TRI e itens desconsiderados.
{fontes_texto}{cadernos}
--   INEP, Matriz de Referência do ENEM: habilidades e objetos de conhecimento.
--{lacunas}{chr(10) + "--" if lacunas else ""}
-- As chaves estrangeiras são resolvidas por chaves naturais (sigla da área, nomes da
-- disciplina e do conteúdo, código da habilidade), sem depender de ids gerados.
-- ON CONFLICT DO NOTHING torna o script idempotente.
-- =============================================================================
""",
        f"""-- Áreas do conhecimento
INSERT INTO area (sigla, nome, ordem) VALUES
{linhas_values([[a["sigla"], a["nome"], a["ordem"]] for a in areas])}
ON CONFLICT DO NOTHING;
""",
        f"""-- Habilidades da Matriz de Referência do ENEM ({len(habilidades)})
INSERT INTO habilidade (area_id, codigo, competencia, descricao)
SELECT a.id, v.codigo, v.competencia, v.descricao
FROM (VALUES
{linhas_values([[h["area"], h["codigo"], h["competencia"], h["descricao"]] for h in habilidades])}
) AS v(area, codigo, competencia, descricao)
JOIN area a ON a.sigla = v.area
ON CONFLICT DO NOTHING;
""",
        f"""-- Disciplinas ({len(disciplinas)})
INSERT INTO disciplina (area_id, nome)
SELECT a.id, v.nome
FROM (VALUES
{linhas_values(disciplinas)}
) AS v(area, nome)
JOIN area a ON a.sigla = v.area
ON CONFLICT DO NOTHING;
""",
        f"""-- Conteúdos (objetos de conhecimento) ({len(conteudos)})
INSERT INTO conteudo (disciplina_id, nome)
SELECT d.id, v.nome
FROM (VALUES
{linhas_values(conteudos)}
) AS v(area, disciplina, nome)
JOIN area a ON a.sigla = v.area
JOIN disciplina d ON d.area_id = a.id AND d.nome = v.disciplina
ON CONFLICT DO NOTHING;
""",
        f"""-- Escala da TRI por área: nota = intercepto + inclinação × θ
-- (calibrada contra as notas oficiais de participantes dos microdados)
INSERT INTO escala_tri (area_id, ano, intercepto, inclinacao, calibracao_participantes, calibracao_rmse, calibracao_erro_maximo)
SELECT a.id, v.ano, v.intercepto, v.inclinacao, v.participantes, v.rmse, v.erro_maximo
FROM (VALUES
{linhas_values([[e["area"], e["ano"], e["intercepto"], e["inclinacao"], e["participantes"], e["rmse"], e["erroMaximo"]] for e in escalas])}
) AS v(area, ano, intercepto, inclinacao, participantes, rmse, erro_maximo)
JOIN area a ON a.sigla = v.area
ON CONFLICT DO NOTHING;
""",
        f"""-- Questões ({n_questoes})
INSERT INTO questao (area_id, disciplina_id, conteudo_id, habilidade_id, ano, numero, dia, lingua_estrangeira,
                     codigo_item_inep, enunciado, gabarito, tri_a, tri_b, tri_c, motivo_exclusao_tri, metodo_classificacao)
SELECT a.id, d.id, c.id, h.id, v.ano, v.numero, v.dia, v.lingua,
       v.codigo_item, v.enunciado, v.gabarito, v.tri_a, v.tri_b, v.tri_c, v.motivo, v.metodo
FROM (VALUES
{linhas_values(
    [[ano, q["numero"], q["dia"], q["linguaEstrangeira"], q["area"], q["disciplina"], q["conteudo"], q["habilidade"],
      q["coItem"], q["enunciado"], q["gabarito"],
      q["tri"]["a"] if q["tri"] else None, q["tri"]["b"] if q["tri"] else None, q["tri"]["c"] if q["tri"] else None,
      q["motivoExclusaoTri"], q["classificacao"]] for q in questoes],
    [f"Questão {q['numero']}{' (' + q['linguaEstrangeira'] + ')' if q['linguaEstrangeira'] else ''} · "
     f"{q['area']} · {q['disciplina']} · {q['conteudo']} · H{q['habilidade']}" for q in questoes])}
) AS v(ano, numero, dia, lingua, area, disciplina, conteudo, habilidade,
       codigo_item, enunciado, gabarito, tri_a, tri_b, tri_c, motivo, metodo)
JOIN area a ON a.sigla = v.area
JOIN disciplina d ON d.area_id = a.id AND d.nome = v.disciplina
JOIN conteudo c ON c.disciplina_id = d.id AND c.nome = v.conteudo
JOIN habilidade h ON h.area_id = a.id AND h.codigo = v.habilidade
ON CONFLICT DO NOTHING;
""",
        f"""-- Alternativas ({n_alternativas})
INSERT INTO alternativa (questao_id, letra, texto)
SELECT q.id, v.letra, v.texto
FROM (VALUES
{linhas_values([[ano, q["numero"], q["linguaEstrangeira"], alt["letra"], alt["texto"]]
                for q in questoes for alt in q["alternativas"]])}
) AS v(ano, numero, lingua, letra, texto)
JOIN questao q ON q.ano = v.ano AND q.numero = v.numero AND q.lingua_estrangeira IS NOT DISTINCT FROM v.lingua
ON CONFLICT DO NOTHING;
""",
        f"""-- Conferência: a migration falha (e é desfeita) se alguma linha não encontrou suas chaves.
DO $$
DECLARE
  total_questoes integer := (SELECT COUNT(*) FROM questao WHERE ano = {ano});
  total_alternativas integer := (SELECT COUNT(*) FROM alternativa al JOIN questao q ON q.id = al.questao_id WHERE q.ano = {ano});
BEGIN
  IF total_questoes <> {n_questoes} OR total_alternativas <> {n_alternativas} THEN
    RAISE EXCEPTION 'Carga do ENEM {ano} incompleta: % questões e % alternativas (esperado: {n_questoes} e {n_alternativas})',
      total_questoes, total_alternativas;
  END IF;
END $$;
""",
    ]
    return "\n".join(partes)


def importar(ed: Edicao, cache: Path, auditar: bool, revisao: bool) -> None:
    print(f"\n══ ENEM {ed.ano} ══")
    arq_itens, arq_amostra = baixar_inep(ed, cache)
    por_caderno = ler_itens(arq_itens)
    questoes, azul, divergencias = montar_prova(ed, por_caderno, cache)
    validar(ed, questoes)
    correcoes = CORRECOES_ALTERNATIVAS.get(ed.ano, {})
    print(f"Questões montadas: {len(questoes)} | por fonte: {dict(Counter(q['fonteTexto'] for q in questoes))} | "
          f"gabaritos corrigidos pelo INEP: {divergencias} | alternativas corrigidas pelo caderno oficial: "
          f"{sum(len(c) for c in correcoes.values())} em {len(correcoes)} questões")
    if ed.lacunas:
        print(f"Lacunas declaradas (sem fonte textual): {sorted(ed.lacunas, key=lambda c: (c[0], c[1] or ''))}")

    if auditar:
        nao_verificaveis, diferencas = auditar_alternativas(ed, questoes, cache)
        print("\n── Conferência das alternativas com os cadernos oficiais do INEP ──")
        print(f"Sem alternativas em texto no PDF (imagens ou fórmulas): {nao_verificaveis}")
        print(f"Divergências: {len(diferencas)}")
        for numero, lingua, letra, fonte, oficial in diferencas:
            print(f"  Q{numero}{' (' + lingua + ')' if lingua else ''} {letra}: montada={fonte!r} | oficial={oficial[:200]!r}")

    presentes = {(q["numero"], q["linguaEstrangeira"]) for q in questoes}
    escalas, casos_teste = calibrar_escalas(ed, por_caderno, arq_amostra, azul, presentes)
    for e in escalas:
        print(f"Escala TRI {e['area']}: nota = {e['intercepto']} + {e['inclinacao']}·θ "
              f"(n={e['participantes']}, RMSE={e['rmse']}, erro máx.={e['erroMaximo']})")
    # Controle de qualidade: os parâmetros de uma área só entram na TRI se reproduzirem as notas oficiais.
    inconsistentes = {e["area"] for e in escalas if e["rmse"] > RMSE_MAXIMO}
    if inconsistentes:
        print(f"ATENÇÃO: parâmetros de {sorted(inconsistentes)} não reproduzem as notas oficiais "
              f"(RMSE > {RMSE_MAXIMO}); essas áreas ficam fora da TRI nesta edição")
        escalas = [e for e in escalas if e["area"] not in inconsistentes]
        casos_teste = [c for c in casos_teste if c["area"] not in inconsistentes]
        for q in questoes:
            if q["area"] in inconsistentes and q["tri"]:
                q["tri"], q["motivoExclusaoTri"] = None, MOTIVO_PARAMETROS_INCONSISTENTES

    usados = defaultdict(lambda: defaultdict(list))
    for q in questoes:
        if q["conteudo"] not in usados[q["area"]][q["disciplina"]]:
            usados[q["area"]][q["disciplina"]].append(q["conteudo"])
    areas = [{
        "sigla": sigla, "nome": info["nome"], "ordem": i + 1,
        "disciplinas": [
            {"nome": d, "conteudos": [c for c in mr.TAXONOMIA[sigla][d] if c in usados[sigla][d]]}
            for d in mr.TAXONOMIA[sigla] if d in usados[sigla]
        ],
    } for i, (sigla, info) in enumerate(mr.AREAS.items())]
    habilidades = [{"area": a, "codigo": h, "competencia": mr.competencia(a, h), "descricao": d}
                   for a in mr.AREAS for h, d in mr.HABILIDADES[a].items()]

    ed.arq_sql.parent.mkdir(parents=True, exist_ok=True)
    ed.arq_sql.write_text(gerar_sql(ed, areas, habilidades, escalas, questoes), encoding="utf-8", newline="\n")

    # Só os participantes: o teste lê os parâmetros dos itens e as escalas do próprio script de carga.
    validacao = {
        "descricao": f"Validação da TRI: padrões de resposta reais de participantes do caderno AZUL do ENEM {ed.ano} "
                     f"com a nota oficial (microdados do INEP). Os parâmetros dos itens e as escalas estão em {ed.arq_sql.name}.",
        "casos": casos_teste,
    }
    ed.arq_validacao.parent.mkdir(parents=True, exist_ok=True)
    ed.arq_validacao.write_text(json.dumps(validacao, ensure_ascii=False, indent=1), encoding="utf-8")

    print(f"Gerado {ed.arq_sql.relative_to(RAIZ_BACKEND)} ({ed.arq_sql.stat().st_size // 1024} KB, "
          f"{len(questoes)} questões, {sum(len(q['alternativas']) for q in questoes)} alternativas)")
    arquivos = [p for p in ed.dir_midia.rglob("*") if p.is_file()]
    print(f"Gravadas {len(arquivos)} imagens em {ed.dir_midia.relative_to(RAIZ_BACKEND)} "
          f"({sum(p.stat().st_size for p in arquivos) // 1024} KB)")
    print(f"Gerado {ed.arq_validacao.relative_to(RAIZ_BACKEND)} ({len(casos_teste)} casos: "
          f"{dict(Counter(c['area'] for c in casos_teste))})")
    print("Por área/disciplina:", {a: dict(Counter(q["disciplina"] for q in questoes if q["area"] == a)) for a in mr.AREAS})
    print("Método de classificação:", dict(Counter(q["classificacao"] for q in questoes)))
    print("Sem gabarito (anuladas):", [q["numero"] for q in questoes if not q["gabarito"]],
          "| excluídas da TRI:", [q["numero"] for q in questoes if not q["tri"]])

    if revisao:
        print("\n── Revisão da classificação ──")
        for q in questoes:
            if q["area"] == "LC":
                continue
            trecho = normalizar(q["enunciado"])[-150:]
            print(f"{q['numero']:>3} {q['area']} H{q['habilidade']:<2} {q['disciplina'][:10]:<10} | "
                  f"{q['conteudo'][:34]:<34} | {q['classificacao'][:5]} | …{trecho}")


def main():
    sys.stdout.reconfigure(encoding="utf-8")
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("anos", nargs="*", type=int, help=f"edições a importar (padrão: todas, {min(EDICOES)}–{max(EDICOES)})")
    parser.add_argument("--cache", type=Path, default=Path(__file__).parent / ".cache")
    parser.add_argument("--auditar", action="store_true",
                        help="confere as alternativas com os cadernos oficiais do INEP (requer pypdf)")
    parser.add_argument("--revisao", action="store_true", help="imprime a classificação de CH, CN e MT para revisão manual")
    args = parser.parse_args()
    args.cache.mkdir(parents=True, exist_ok=True)
    for ano in args.anos or sorted(EDICOES):
        if ano not in EDICOES:
            parser.error(f"edição não suportada: {ano} (disponíveis: {', '.join(map(str, sorted(EDICOES)))})")
        importar(EDICOES[ano], args.cache, args.auditar, args.revisao)


if __name__ == "__main__":
    main()
