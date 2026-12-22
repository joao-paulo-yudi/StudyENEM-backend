# Importador do banco de questões — ENEM 2017 a 2023

Gera o banco de questões do estudenem a partir de fontes públicas, **uma edição do ENEM por vez**. Para cada ano:

| Saída | Conteúdo |
|---|---|
| `src/Estudenem.Infrastructure/Persistence/Migrations/Sql/enem_<ano>.sql` | Script SQL da carga: áreas, habilidades, disciplinas, conteúdos, escalas da TRI, questões e alternativas. É executado pela migration `CargaEnem<ano>` |
| `src/Estudenem.Api/wwwroot/midia/enem/<ano>/` | As imagens das questões, servidas pelo backend em `/midia` |
| `tests/Estudenem.Tests/Dados/tri_validacao_<ano>.json` | Padrões de resposta reais com a nota oficial, usados no teste da TRI. Os parâmetros dos itens o teste lê de `enem_<ano>.sql` |

As questões ficam no banco, carregadas por migration; as imagens são arquivos do backend, servidos em `/midia`.

```bash
cd backend
python tools/enem-import/importar_enem.py              # todas as edições; Python 3.10+ e Pillow (pip install pillow)
python tools/enem-import/importar_enem.py 2023         # uma edição
python tools/enem-import/importar_enem.py 2023 --auditar   # confere as alternativas com os cadernos oficiais (requer: pip install pypdf)
```

Os downloads intermediários, inclusive as imagens e os cadernos em PDF, ficam em `tools/enem-import/.cache/` (ignorado
pelo Git; outro diretório com `--cache`). A opção `--revisao` imprime a classificação de CH, CN e MT para conferência manual.

Arquivos do importador:

| Arquivo | Conteúdo |
|---|---|
| `importar_enem.py` | O importador; a tabela `EDICOES` diz as fontes e as lacunas de cada ano |
| `correcoes.py` | Correções manuais, por edição: alternativas conferidas com o caderno oficial (`CORRECOES_ALTERNATIVAS`), classificação revista (`REVISAO_MANUAL`) e habilidade de itens sem habilidade nos microdados (`HABILIDADE_MANUAL`) |
| `transcricoes/<ano>.json` | Questões que nenhuma fonte textual tem, transcritas do caderno azul oficial, e as figuras recortadas dele |
| `matriz_referencia.py` | Matriz de Referência do ENEM: habilidades H1–H30 e objetos de conhecimento |
| `taxonomia_bncc.py` | Taxonomia da BNCC usada pela plataforma: os 79 objetos de conhecimento (código, área, componente, unidade temática, habilidades EM13, resumo) e as 12 habilidades fundamentais |
| `classificar_bncc.py` | Reclassifica as questões pela BNCC e gera a matriz Q (veja [BNCC e matriz Q](#bncc-e-matriz-q)) |
| `leitor_sql.py` | Lê as questões dos scripts `enem_<ano>.sql` já gerados (usado pelo classificador, sem rede) |
| `relatorio_bncc.md` | Relatório gerado: questões por objeto de conhecimento e por habilidade fundamental |

## O banco de questões

| Edição | Questões | Fontes do texto | Escala da TRI | Validação (participantes reais) |
|---|---|---|---|---|
| 2017 | 180 (sem inglês) | enem.dev | só LC | 12 |
| 2018 | 180 (sem inglês) | enem.dev + 1 transcrita | LC, CH, MT | 36 |
| 2019 | 180 (sem inglês) | enem.dev + 3 transcritas | LC, CH, CN | 36 |
| 2020 | 180 (sem inglês) | enem.dev + 3 transcritas | CH, CN, MT | 36 |
| 2021 | 180 (sem inglês) | enem.dev | LC, CH, CN, MT | 48 |
| 2022 | 185 | enem.dev + maritaca-ai (inglês) | LC, CH, CN, MT | 48 |
| 2023 | 185 | enem.dev + maritaca-ai (inglês e 6 questões) + 1 transcrita | LC, CH, CN, MT | 48 |

**Total: 1.270 questões e 6.350 alternativas.** Cada prova tem as 180 questões do caderno azul; em 2022 e 2023 também
as 5 da segunda língua estrangeira (185).

### Por que essas edições

- **Desde 2017** a prova tem o formato atual: Linguagens e Humanas no 1º dia, Natureza e Matemática no 2º, e a língua
  estrangeira nas questões 1 a 5. Antes disso a ordem dos dias e das áreas era outra, e os microdados de 2009, 2010 e
  2015 não trazem a habilidade dos itens. Importar 2009–2016 exige adaptar a numeração das áreas; fica como trabalho futuro.
- **Inglês de 2017 a 2021:** a enem.dev só tem o espanhol, e não há outra fonte pública com o texto das questões de
  inglês dessas edições. Elas ficam fora (lacunas declaradas em `EDICOES`). Nessas edições, o simulado de uma prova
  específica só é oferecido com espanhol: a tela de configuração desabilita o inglês e a API recusa a combinação.
- **2024 fica de fora.** A única fonte textual (maritaca-ai) traz o texto da prova para **ledor**: a matemática está por
  extenso ("fração, numerador 7 fatorial, denominador 4 fatorial"), os algarismos romanos viraram arábicos ("1, pois o
  valor é 7 reais" em vez de "I, pois o valor é R$ 7,00"), há alternativas que são só marcadores (`[[placeholder]]`)
  e não há as de espanhol. A conferência com o caderno oficial apontou cerca de 45 questões assim. Incluir 2024 exige
  transcrever essas questões do caderno (`2024_PV_impresso_D1_CD1.pdf` e `2024_PV_impresso_D2_CD7.pdf`, no site do
  INEP); os microdados de 2024 trazem os participantes em `RESULTADOS_2024.csv`, formato que o importador já lê.
- **2025:** sem fonte textual pública até o momento.

## Como a carga chega ao banco

As questões **não são inseridas pelo código C#**. O banco é criado e populado por **migrations do EF Core**, em
`src/Estudenem.Infrastructure/Persistence/Migrations/`:

| Migration | O que faz |
|---|---|
| `CriacaoInicial` | Cria as tabelas do DER (`usuario`, `simulado`, `resposta`, `questao`, `alternativa`, `resultado`, `area`, `disciplina`, `conteudo`), além de `habilidade` e `escala_tri`, com chaves estrangeiras e índices únicos |
| `CargaEnem2022` | Executa `Sql/enem_2022.sql`, embutido no assembly da API |
| `CargaEnem2017` … `CargaEnem2023` | Uma migration por edição, cada uma com o seu `Sql/enem_<ano>.sql` |

O `Down` de cada carga (`SqlScript.RemoveEnemEdition`) apaga as questões, alternativas e escalas do ano e, depois, os
conteúdos, disciplinas, habilidades e áreas que ficaram sem uso.

O Markdown das questões referencia cada imagem como `/midia/<caminho>`, que o backend serve da pasta `wwwroot/midia`
(`UseStaticFiles`); em produção o nginx encaminha esse caminho para ele.

O script gerado:

- resolve as chaves estrangeiras por **chaves naturais**: sigla da área, nome da disciplina e do conteúdo, código da
  habilidade e ano/número/língua da questão. Assim, não depende dos ids gerados pelo banco, e as edições compartilham
  áreas, habilidades, disciplinas e conteúdos;
- usa `ON CONFLICT DO NOTHING` sobre os índices únicos e pode ser executado de novo sem duplicar dados;
- termina com uma conferência (`RAISE EXCEPTION`): se alguma questão ou alternativa não entrou, a migration falha e a
  transação é desfeita.

As migrations são aplicadas automaticamente quando a API sobe (`Database.Migrate()`). Para aplicá-las sem subir a API:

```bash
cd backend
dotnet tool restore                                  # dotnet-ef, na versão fixada em dotnet-tools.json
dotnet ef database update --project src/Estudenem.Infrastructure --startup-project src/Estudenem.Api    # usa ConnectionStrings__Default ou localhost:5432
```

**Depois de regenerar os scripts**, lembre que uma migration já aplicada não roda de novo. Em desenvolvimento, recrie o
banco (`docker compose down -v`). O `Down` da carga não serve para isso quando já existem simulados respondidos:
`resposta` referencia `questao` com `RESTRICT`, então a remoção falha e nada é apagado. Em um banco com dados de
estudantes, publique as correções numa nova migration.

**Outra edição do ENEM** entra como novas migrations, sem alterar as anteriores:

1. Acrescente a edição em `EDICOES` (`importar_enem.py`), com as fontes e as lacunas, e gere `Sql/enem_<ano>.sql`.
2. Crie a migration com `dotnet ef migrations add CargaEnem<ano> --project src/Estudenem.Infrastructure --startup-project src/Estudenem.Api --output-dir Persistence/Migrations`.
3. No `Up`, chame `migrationBuilder.Sql(SqlScript.Load("enem_<ano>.sql"))`; no `Down`, `migrationBuilder.Sql(SqlScript.RemoveEnemEdition(<ano>))`.

O `Estudenem.Infrastructure.csproj` já embute todo `Persistence/Migrations/Sql/*.sql`, e o teste da TRI descobre as
edições pelos scripts embutidos.

## Fontes dos dados

| Fonte | O que foi usado | Como é obtido |
|---|---|---|
| **INEP – Microdados do ENEM** (`https://download.inep.gov.br/microdados/microdados_enem_<ano>.zip`) | `ITENS_PROVA_<ano>.csv`: gabarito oficial, código do item (`CO_ITEM`), habilidade, parâmetros TRI `a`, `b`, `c` e itens desconsiderados. `MICRODADOS_ENEM_<ano>.csv`: respostas e notas oficiais de participantes, para calibração e validação da TRI | Cada zip tem centenas de MB. O script o abre por **HTTP Range** e baixa só os trechos desses arquivos (no caso dos participantes, as primeiras 150 mil linhas) |
| **INEP – Cadernos de prova** (caderno 1 e caderno 7, azuis, dentro do mesmo zip) | Texto oficial das alternativas, para conferir e corrigir a transcrição; questões e figuras ausentes das outras fontes | Extraídos do zip por HTTP Range com `--auditar` |
| **API pública [enem.dev](https://enem.dev)** | Enunciados, alternativas e imagens (língua estrangeira: espanhol) | `GET https://api.enem.dev/v1/exams/<ano>/questions` (paginado) |
| **[maritaca-ai/enem](https://huggingface.co/datasets/maritaca-ai/enem)** (Hugging Face, licença Apache-2.0) | Questões de inglês de 2022 e 2023 e as questões de 2023 que faltam ou têm imagem quebrada na enem.dev | `<ano>.jsonl` |
| **INEP – Matriz de Referência do ENEM** (incluída nos microdados) | Habilidades H1–H30 de cada área e objetos de conhecimento | Transcrita em `matriz_referencia.py` |

O cabeçalho de cada `enem_<ano>.sql` lista quais questões vieram de cada fonte.

## Etapas

1. **Caderno de referência.** A primeira fonte de cada edição segue a ordem do **caderno AZUL** da 1ª aplicação. O
   script identifica o caderno de cada fonte comparando a sequência de gabaritos com a de cada caderno (`CO_PROVA`) dos
   microdados e leva as questões das outras fontes (que seguem outras cores) ao caderno azul pelo código do item
   (`CO_ITEM`), conferindo o gabarito. Os microdados de 2017 numeram cada área a partir de 1; o script converte para a
   numeração da prova (1 a 180).
2. **Gabarito oficial.** Prevalece o gabarito do INEP. A enem.dev diverge em 2018 (questão 15), 2021 (15, 25, 38, 53,
   139, 145 e 152) e 2022 (143). Na questão 15 de 2021, por exemplo, o texto confere com o caderno e a resposta da
   enem.dev (E) está errada. Questões **anuladas** ficam sem gabarito: só entram na prova completa da edição, para manter
   a numeração, e não contam na correção.
3. **Itens desconsiderados na TRI.** O INEP desconsidera alguns itens no cálculo da nota (correlação bisserial negativa,
   não convergência da calibração ou anulação). Eles ficam no banco, mas sem parâmetros.
4. **Questões ausentes.** O importador falha se faltar alguma questão fora das lacunas declaradas. As que nenhuma fonte
   tem foram **transcritas do caderno azul** (`transcricoes/<ano>.json`): 2018 Q62; 2019 Q98, Q100 e Q128; 2020 Q144,
   Q168 e Q179; 2023 Q1 de espanhol (a enem.dev traz o cartaz do filme como imagem quebrada). O gabarito delas vem dos
   microdados.
5. **Imagens.** São baixadas para `src/Estudenem.Api/wwwroot/midia/enem/<ano>/`, uma pasta por questão, para a aplicação
   não depender de terceiros. Os links do Markdown são reescritos para `/midia/<caminho>`. Resíduos de ferramenta de OCR
   presentes em enunciados da enem.dev são removidos.

   Cada imagem é convertida para **WebP**: sem perdas nas PNG, que trazem figuras e gráficos com texto fino, e com
   qualidade 90 nas JPEG, que já vêm compactadas com perdas. Uma PNG que passe de 300 KB mesmo sem perdas é uma
   fotografia: ela também vai com qualidade 90, se isso reduzir o arquivo à metade. Se o WebP ficar maior que o
   original, o original é mantido.
6. **Conferência das alternativas com o caderno oficial** (`--auditar`). O script extrai o texto dos PDFs oficiais e
   compara as alternativas, ignorando caixa, acentos e pontuação. Ele também decodifica as fontes que saem com os
   códigos deslocados no texto extraído, como em parte do caderno de 2023. Os erros encontrados foram corrigidos pelo texto do caderno
   (`CORRECOES_ALTERNATIVAS`):
   - **2022:** letras trocadas ou palavras faltando em 14 questões; nas questões 144 e 166 faltava a alternativa A.
   - **2021:** na questão 105 faltava a figura da alternativa A (recortada do caderno); na 175, as alternativas D e E.
   - **2023:** palavras trocadas que mudam o sentido (Q27 "oposto" → "aposto", Q54 "relativa" → "realista", Q57
     "medidas" → "mediadas"), alternativa repetida (Q114 C era cópia da A), valor errado (Q143 C, 12 → 13), símbolos
     (Q100 "V" → "v", Q172 "a" → "α"), letra da alternativa colada ao texto e palavras faltando, em 17 questões; na 132
     as alternativas são gráficos e só a E existia (as cinco foram recortadas do caderno).

   A importação falha se alguma questão não tiver as cinco alternativas A–E. Os cadernos de 2017 a 2021 têm o texto
   convertido em curvas (2019–2021) ou numa codificação que o extrator não lê: nessas edições a conferência automática
   não é possível, e só as questões que a validação estrutural apontou foram conferidas visualmente.
7. **Classificação em disciplina e conteúdo** (semiautomática):
   - *Linguagens*: a habilidade do INEP define disciplina e conteúdo (ex.: competência 2 → língua estrangeira; competência 5 → Literatura).
   - *Matemática*: a competência limita os conteúdos possíveis, e palavras-chave escolhem entre eles.
   - *Ciências da Natureza e Humanas*: palavras-chave derivadas dos objetos de conhecimento da matriz, com restrições ou bônus
     conforme a habilidade (ex.: H20–H23 → Física; H24–H27 → Química; H28–H30 → Biologia).
   - **Revisão manual**: em 2022, os resultados de CH, CN e MT foram conferidos com a leitura dos enunciados e 37
     classificações foram corrigidas (`REVISAO_MANUAL`, com o motivo de cada uma). As outras edições ainda não passaram
     por essa revisão.
   - O item 138 de 2021 (anulado) não tem habilidade nos microdados; ela foi atribuída pela leitura do enunciado (`HABILIDADE_MANUAL`).
8. **Calibração da escala da TRI**, com o controle de qualidade descrito a seguir.
9. **Reclassificação pela BNCC e matriz Q**, por `classificar_bncc.py`, descrita a seguir. Os scripts
   `enem_<ano>.sql` continuam com a classificação da Matriz de Referência; a migration `TaxonomiaBncc`, executada
   depois das cargas, leva tudo para a BNCC.

## BNCC e matriz Q

```bash
cd backend
python tools/enem-import/classificar_bncc.py               # gera Sql/bncc_taxonomia.sql e relatorio_bncc.md
python tools/enem-import/classificar_bncc.py --amostra 30  # imprime 30 questões sorteadas, para conferência manual
```

O classificador lê os scripts das edições, sem rede, e é determinístico: rodar de novo gera o mesmo arquivo.

**Objeto de conhecimento.** Em Linguagens, a habilidade do INEP define o objeto. Nas outras áreas, o ponto de
partida é a classificação anterior (que já inclui a revisão manual de 2022); quando um conteúdo antigo foi
dividido em objetos mais específicos da BNCC, palavras-chave escolhem entre eles. O método de cada questão fica em
`questao.metodo_classificacao`.

**Matriz Q** (Tatsuoka, 1983). Cada questão recebe as habilidades fundamentais que exige, além do conteúdo:

| Grupo | Habilidades | Principais sinais usados |
|---|---|---|
| Leitura | LEITURA, GRAFICO, TABELA, MAPA, IMAGEM | tamanho do texto-base, mais de um texto (Texto I/II), tabelas em Markdown, imagens no enunciado ou nas alternativas, palavras como "gráfico", "mapa", "charge"; em MT, a habilidade H20 (gráficos) |
| Matemática | CALCULO, PROPORCAO, UNIDADES, ALGEBRA, ESPACIAL | alternativas numéricas ou algébricas, porcentagens, duas ou mais unidades de medida, notação científica, termos de geometria e o objeto de conhecimento (ex.: MAT-PRO → proporção; MAT-GES → visualização espacial) |
| Raciocínio | ARGUMENTACAO, EXPERIMENTO | termos como "tese", "argumento", "ponto de vista" e habilidades de LC/CH ligadas a argumentação; em CN, termos de experimento ("hipótese", "controle", "variável") |

Cada questão também recebe o **eixo cognitivo** do ENEM, deduzido do verbo da sua habilidade na Matriz de
Referência. Resultado atual: 2.970 associações, 1,34 habilidade fundamental por questão em média (contagens por
habilidade em `relatorio_bncc.md`). A associação é **automática e não foi revisada à mão**; antes de usar os
resultados como evidência, confira uma amostra com `--amostra`.

**Edição nova.** A migration `TaxonomiaBncc` já aplicada não roda de novo, e o script dela confere o total de
questões. Por isso:

1. importe a edição (`importar_enem.py <ano>`) e crie a migration `CargaEnem<ano>`, como nas outras;
2. inclua em `taxonomia_bncc.py`/`classificar_bncc.py` as regras que faltarem e gere um script **com outro nome**:
   `classificar_bncc.py --saida bncc_taxonomia_<ano>.sql` (o `bncc_taxonomia.sql` original precisa continuar igual,
   para que um banco novo reproduza a sequência de migrations);
3. crie uma migration que execute esse script (`SqlScript.Load("bncc_taxonomia_<ano>.sql")`), depois da carga. O
   script é idempotente: renomeações, objetos e componentes usam `ON CONFLICT`, e a reclassificação usa as chaves
   naturais (ano, número e língua);
4. se surgir um objeto de conhecimento novo, escreva a aula dele em
   `src/Estudenem.Infrastructure/Materials/Conteudo/<CÓDIGO>.md` e inclua o script novo no teste
   `MaterialCatalogTests`, que confere se todo objeto da taxonomia tem a sua aula.

## TRI: como a nota é calculada

O INEP descreve o procedimento em *Enem: procedimentos de análise* (documento dos microdados):

- **Modelo logístico de 3 parâmetros**: P(acerto | θ) = c + (1 − c) / (1 + e^(−a(θ − b)))
- **Estimador EAP** (*Expected a Posteriori*), com priori normal e 40 pontos de quadratura
- **Escala**: média 500 e desvio-padrão 100, com os concluintes da rede pública de 2009 como grupo de referência

Dois detalhes não constam do documento e foram **determinados empiricamente**, comparando a implementação com as notas oficiais:

1. **Constante D = 1.** Com D = 1,7 (outra convenção comum), o erro fica entre 7 e 18 pontos. Com D = 1, a correlação com a nota
   oficial é de 0,9999999.
2. **Transformação por área e edição.** Os parâmetros publicados estão numa métrica ligeiramente diferente da escala
   final. A nota oficial é uma função linear exata de θ, com constantes próprias de cada área, estimadas por regressão
   com 3.000 participantes por área. Em 2022:

| Área | Nota = intercepto + inclinação · θ | RMSE | Erro máximo |
|---|---|---|---|
| Linguagens (LC) | 499,9775 + 108,0844 · θ | 0,029 | 0,052 |
| Ciências Humanas (CH) | 501,4891 + 112,3103 · θ | 0,029 | 0,050 |
| Ciências da Natureza (CN) | 501,1432 + 113,1020 · θ | 0,029 | 0,051 |
| Matemática (MT) | 500,0212 + 129,6453 · θ | 0,029 | 0,052 |

Um RMSE de 0,029 corresponde ao erro de arredondamento das notas oficiais, publicadas com uma casa decimal
(0,1/√12 ≈ 0,029). Ou seja, **a implementação reproduz a nota oficial do INEP**. As constantes das outras edições são
praticamente as mesmas (as escalas são equalizadas entre os anos) e estão no `enem_<ano>.sql`.

### Controle de qualidade da escala

Em algumas áreas, os parâmetros publicados nos microdados **não reproduzem a nota oficial**, embora o gabarito confira
item a item com o dos participantes (`TX_GABARITO`):

| Edição | Área | RMSE | Erro máximo |
|---|---|---|---|
| 2017 | CH, CN, MT | 22 a 60 | 107 a 208 |
| 2018 | CN | 14 | 63 |
| 2019 | MT | 34 | 149 |
| 2020 | LC | 48 | 230 |

Nas demais áreas o RMSE fica em 0,03 (0,13 em Linguagens 2017, onde poucos participantes se afastam da reta), então o
método não é a causa. A análise de 2019 MT descartou um
item isolado (retirar cada item, um por vez, não reduz o erro), um deslocamento das linhas de parâmetros e diferenças
entre cadernos (todas as cores têm o mesmo erro). Os parâmetros dessas áreas provavelmente não são os usados na nota
final.

Por isso, o importador só aceita uma área se o RMSE ficar até **0,5 ponto**. Acima disso, a área fica **sem escala**
naquela edição, os itens dela ficam sem parâmetros (motivo registrado no banco) e ela não gera casos de teste. As
questões continuam no banco e contam no percentual de acertos e no índice de dificuldade; só não entram na nota TRI.
O resultado do simulado avisa quando uma área não tem nota TRI.

O teste automatizado (`tests/Estudenem.Tests/TriScorerTests.cs`) confere **264 participantes reais** do caderno azul
(12 por área com escala em cada edição), com tolerância de 0,2 ponto, e verifica que nenhuma área sem escala tem itens
com parâmetros.

### Uso no estudenem

- **Resultado do simulado**: nota por área, estimada com as questões respondidas dessa área, e média das áreas.
  Cada questão usa a escala da sua edição.
- **Dashboard**: proficiência acumulada por área, que considera a resposta mais recente de cada questão para não repetir
  itens; com questões de várias edições, as estimativas de cada escala são combinadas pelo inverso da variância.
- **Erro-padrão**: exibido junto da nota. Com poucas questões, a estimativa fica próxima de 500 (efeito da priori) e o erro-padrão cresce.
- **Banco de questões**: a dificuldade de cada item (parâmetro `b`) é mostrada na escala do ENEM.

## Limitações

- As constantes de escala foram estimadas a partir dos microdados, não publicadas pelo INEP.
- Seis áreas (2017 CH, CN e MT; 2018 CN; 2019 MT; 2020 LC) ficam sem nota TRI, pelo controle de qualidade.
- Em simulados parciais, a nota TRI é uma **estimativa** da proficiência, não a nota que o estudante teria no ENEM completo.
- A classificação por conteúdo é semiautomática; só a de 2022 passou por revisão manual, e a reclassificação pela BNCC
  ainda não foi revista.
- A matriz Q das habilidades fundamentais é automática e não foi validada por especialistas.
- As alternativas de 2017 a 2021 não puderam ser conferidas automaticamente com os cadernos (texto não extraível).
- Faltam as questões de inglês de 2017 a 2021 e a edição de 2024.
