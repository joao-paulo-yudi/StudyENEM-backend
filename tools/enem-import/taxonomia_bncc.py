# -*- coding: utf-8 -*-
"""
Taxonomia das questões alinhada à Base Nacional Comum Curricular (BNCC, MEC, 2018), etapa do Ensino Médio.

Hierarquia usada no banco:

    área (BNCC)  →  componente curricular (tabela disciplina)  →  objeto de conhecimento (tabela conteudo)

Cada objeto de conhecimento guarda também a unidade temática (Matemática e Ciências da Natureza), o campo de
atuação social (Língua Portuguesa) ou a categoria (Ciências Humanas e Sociais Aplicadas) da BNCC, e as
habilidades da BNCC que ele mobiliza (códigos EM13…).

As áreas do ENEM correspondem uma a uma às áreas da BNCC (LC → Linguagens e suas Tecnologias, MT → Matemática e
suas Tecnologias, CN → Ciências da Natureza e suas Tecnologias, CH → Ciências Humanas e Sociais Aplicadas).
As siglas do INEP continuam como chave porque a nota TRI é calculada por área do ENEM.

Também estão aqui as HABILIDADES FUNDAMENTAIS: os componentes cognitivos que uma questão exige além do
conteúdo (ler um texto extenso, um gráfico, uma tabela, fazer contas, trabalhar com proporção…). Elas são as
colunas da matriz Q (Tatsuoka, 1983) usada no diagnóstico das dificuldades.
"""

# ── Áreas ───────────────────────────────────────────────────────────────────
AREAS_BNCC = {
    "LC": "Linguagens e suas Tecnologias",
    "CH": "Ciências Humanas e Sociais Aplicadas",
    "CN": "Ciências da Natureza e suas Tecnologias",
    "MT": "Matemática e suas Tecnologias",
}

# ── Componentes curriculares (ordem de exibição) ────────────────────────────
COMPONENTES = {
    "LC": ["Língua Portuguesa", "Arte", "Educação Física", "Língua Inglesa", "Língua Espanhola"],
    "CH": ["História", "Geografia", "Filosofia", "Sociologia"],
    "CN": ["Física", "Química", "Biologia"],
    "MT": ["Matemática"],
}

# Disciplinas da taxonomia anterior que mudam de nome ou deixam de existir.
# Literatura e as Tecnologias da Informação e Comunicação fazem parte de Língua Portuguesa na BNCC
# (campo artístico-literário e campo jornalístico-midiático).
COMPONENTE_ANTERIOR = {
    "Artes": "Arte",
    "Inglês": "Língua Inglesa",
    "Espanhol": "Língua Espanhola",
    "Literatura": "Língua Portuguesa",
    "Tecnologias da Informação e Comunicação": "Língua Portuguesa",
}


def T(codigo, area, componente, unidade, nome, bncc, resumo):
    return {"codigo": codigo, "area": area, "componente": componente, "unidade": unidade, "nome": nome,
            "bncc": bncc, "resumo": resumo}


# ── Objetos de conhecimento ─────────────────────────────────────────────────
TOPICOS = [
    # Linguagens — Língua Portuguesa (campos de atuação social da BNCC)
    T("LP-GEN", "LC", "Língua Portuguesa", "Campo das práticas de estudo e pesquisa",
      "Gêneros textuais, coesão e progressão textual", ["EM13LP01", "EM13LP02", "EM13LGG101"],
      "Reconhecer o gênero de um texto pela sua finalidade e estrutura e seguir o fio das ideias pelos mecanismos de coesão."),
    T("LP-FUN", "LC", "Língua Portuguesa", "Todos os campos de atuação",
      "Funções da linguagem", ["EM13LGG101", "EM13LGG103"],
      "Identificar a função predominante de um texto (referencial, emotiva, apelativa, poética, fática, metalinguística)."),
    T("LP-ARG", "LC", "Língua Portuguesa", "Campo de atuação na vida pública",
      "Argumentação, persuasão e intencionalidade", ["EM13LP05", "EM13LGG302", "EM13LGG303"],
      "Identificar tese, argumentos e estratégias de persuasão e inferir os objetivos do autor e o público-alvo."),
    T("LP-VAR", "LC", "Língua Portuguesa", "Todos os campos de atuação",
      "Variação linguística e patrimônio linguístico", ["EM13LP10", "EM13LGG401", "EM13LGG402"],
      "Reconhecer as variedades regionais, sociais, históricas e de registro e combater o preconceito linguístico."),
    T("LP-NOR", "LC", "Língua Portuguesa", "Todos os campos de atuação",
      "Norma-padrão e análise linguística", ["EM13LP06", "EM13LP08", "EM13LGG402"],
      "Usar a gramática a favor do sentido: classes de palavras, concordância, regência, pontuação e efeitos de sentido."),
    T("LP-LIT", "LC", "Língua Portuguesa", "Campo artístico-literário",
      "Literatura: escolas literárias e contexto de produção", ["EM13LP48", "EM13LP52", "EM13LGG601"],
      "Relacionar o texto literário ao momento histórico em que foi produzido, das origens ao contemporâneo."),
    T("LP-REC", "LC", "Língua Portuguesa", "Campo artístico-literário",
      "Literatura: gêneros literários e recursos expressivos", ["EM13LP49", "EM13LP50", "EM13LGG602"],
      "Reconhecer os gêneros literários e os recursos de construção do texto: figuras de linguagem, versificação, foco narrativo."),
    T("LP-MID", "LC", "Língua Portuguesa", "Campo jornalístico-midiático",
      "Mídias, linguagens e tecnologias digitais", ["EM13LP36", "EM13LP39", "EM13LGG701", "EM13LGG702", "EM13LGG703"],
      "Ler criticamente textos da mídia e da cultura digital: notícia, anúncio, redes sociais, desinformação e uso das tecnologias."),
    # Linguagens — demais componentes
    T("ART", "LC", "Arte", "Linguagens artísticas",
      "Arte: linguagens, movimentos e patrimônio cultural", ["EM13LGG601", "EM13LGG602", "EM13LGG603", "EM13LGG604"],
      "Ler obras de artes visuais, música, teatro e dança, relacionando-as aos movimentos artísticos e à diversidade cultural."),
    T("EDF", "LC", "Educação Física", "Práticas corporais",
      "Práticas corporais: esporte, dança, lutas, ginástica e saúde", ["EM13LGG501", "EM13LGG502", "EM13LGG503"],
      "Compreender as práticas corporais como cultura, sua relação com saúde, lazer, mídia e inclusão."),
    T("ING", "LC", "Língua Inglesa", "Leitura em língua estrangeira",
      "Leitura e interpretação em língua inglesa", ["EM13LGG403"],
      "Compreender textos em inglês usando estratégias de leitura: cognatos, contexto, gênero e palavras-chave."),
    T("ESP", "LC", "Língua Espanhola", "Leitura em língua estrangeira",
      "Leitura e interpretação em língua espanhola", ["EM13LGG401", "EM13LGG402"],
      "Compreender textos em espanhol, atento aos falsos cognatos (heterossemânticos) e ao contexto cultural."),

    # Matemática — unidades temáticas da BNCC
    T("MAT-OPE", "MT", "Matemática", "Números",
      "Operações, frações e conjuntos numéricos", ["EM13MAT313", "EM13MAT103"],
      "Operar com naturais, inteiros, frações, decimais, potências e raízes, e usar notação científica e arredondamentos."),
    T("MAT-PRO", "MT", "Matemática", "Números",
      "Razão, proporção e regra de três", ["EM13MAT314", "EM13MAT103"],
      "Comparar grandezas por razões, reconhecer grandezas direta e inversamente proporcionais e resolver regras de três."),
    T("MAT-POR", "MT", "Matemática", "Números",
      "Porcentagem e matemática financeira", ["EM13MAT104", "EM13MAT203", "EM13MAT303"],
      "Calcular porcentagens, aumentos e descontos sucessivos, juros simples e compostos e interpretar índices."),
    T("MAT-SEQ", "MT", "Matemática", "Álgebra",
      "Sequências: progressões aritméticas e geométricas", ["EM13MAT507", "EM13MAT508"],
      "Reconhecer padrões em sequências, calcular termos e somas de PA e PG e relacioná-las a funções."),
    T("MAT-EQU", "MT", "Matemática", "Álgebra",
      "Equações, inequações e sistemas", ["EM13MAT301"],
      "Traduzir situações em equações e sistemas e resolvê-los; interpretar a solução no contexto."),
    T("MAT-FAQ", "MT", "Matemática", "Álgebra",
      "Funções afim e quadrática", ["EM13MAT302", "EM13MAT401", "EM13MAT402", "EM13MAT404", "EM13MAT501", "EM13MAT502", "EM13MAT503"],
      "Modelar relações entre grandezas por funções do 1º e do 2º grau, ler seus gráficos e achar máximos e mínimos."),
    T("MAT-FEL", "MT", "Matemática", "Álgebra",
      "Funções exponencial e logarítmica", ["EM13MAT304", "EM13MAT305", "EM13MAT403"],
      "Reconhecer crescimento e decaimento exponencial (juros, populações, meia-vida) e usar logaritmos para resolvê-los."),
    T("MAT-GPL", "MT", "Matemática", "Geometria",
      "Geometria plana: figuras, áreas e semelhança", ["EM13MAT307", "EM13MAT308", "EM13MAT505", "EM13MAT506"],
      "Calcular perímetros e áreas, usar semelhança de triângulos, o teorema de Pitágoras e propriedades dos polígonos."),
    T("MAT-GES", "MT", "Matemática", "Geometria",
      "Geometria espacial: sólidos, vistas e volumes", ["EM13MAT309", "EM13MAT504"],
      "Reconhecer sólidos, planificações e vistas e calcular áreas de superfície e volumes de prismas, cilindros, cones e esferas."),
    T("MAT-TRI", "MT", "Matemática", "Geometria",
      "Trigonometria", ["EM13MAT306", "EM13MAT308"],
      "Usar seno, cosseno e tangente no triângulo retângulo, as leis dos senos e cossenos e as funções periódicas."),
    T("MAT-GAN", "MT", "Matemática", "Geometria",
      "Geometria analítica", ["EM13MAT401", "EM13MAT510"],
      "Localizar pontos no plano cartesiano, calcular distâncias e escrever equações de retas e circunferências."),
    T("MAT-GRA", "MT", "Matemática", "Grandezas e Medidas",
      "Grandezas, unidades de medida e escalas", ["EM13MAT103", "EM13MAT201", "EM13MAT313", "EM13MAT314"],
      "Converter unidades de comprimento, área, volume, massa, tempo e capacidade e ler escalas de mapas e plantas."),
    T("MAT-GRT", "MT", "Matemática", "Probabilidade e Estatística",
      "Leitura e interpretação de gráficos e tabelas", ["EM13MAT102", "EM13MAT406", "EM13MAT407"],
      "Extrair, comparar e relacionar informações de tabelas e gráficos de barras, linhas e setores, e identificar distorções."),
    T("MAT-EST", "MT", "Matemática", "Probabilidade e Estatística",
      "Estatística: média, mediana, moda e dispersão", ["EM13MAT202", "EM13MAT316", "EM13MAT406"],
      "Calcular e interpretar média, mediana, moda, amplitude, variância e desvio-padrão de um conjunto de dados."),
    T("MAT-PRB", "MT", "Matemática", "Probabilidade e Estatística",
      "Probabilidade", ["EM13MAT106", "EM13MAT311", "EM13MAT312", "EM13MAT511"],
      "Descrever o espaço amostral e calcular probabilidades de eventos simples, complementares, sucessivos e condicionais."),
    T("MAT-COM", "MT", "Matemática", "Probabilidade e Estatística",
      "Análise combinatória e princípio da contagem", ["EM13MAT310"],
      "Contar possibilidades com o princípio multiplicativo, permutações, arranjos e combinações."),

    # Ciências da Natureza — Física (unidades temáticas: Matéria e Energia; Terra e Universo)
    T("FIS-MOV", "CN", "Física", "Matéria e Energia",
      "Movimento e leis de Newton", ["EM13CNT101", "EM13CNT204"],
      "Descrever movimentos (velocidade, aceleração, queda livre) e explicá-los pelas três leis de Newton e pelo atrito."),
    T("FIS-HID", "CN", "Física", "Matéria e Energia",
      "Hidrostática: pressão, densidade e empuxo", ["EM13CNT101", "EM13CNT307"],
      "Usar densidade, pressão, o teorema de Stevin, o princípio de Pascal e o empuxo de Arquimedes."),
    T("FIS-ENE", "CN", "Física", "Matéria e Energia",
      "Energia, trabalho e potência", ["EM13CNT101", "EM13CNT106"],
      "Identificar transformações de energia, aplicar a conservação da energia mecânica e calcular trabalho, potência e rendimento."),
    T("FIS-GRA", "CN", "Física", "Terra e Universo",
      "Gravitação e astronomia", ["EM13CNT204", "EM13CNT209"],
      "Explicar órbitas, marés, estações do ano e fases da Lua pela gravitação universal e pelas leis de Kepler."),
    T("FIS-ELE", "CN", "Física", "Matéria e Energia",
      "Eletricidade: circuitos, potência e consumo", ["EM13CNT106", "EM13CNT107", "EM13CNT308"],
      "Analisar circuitos com resistores, calcular corrente, tensão, potência e o consumo de energia em kWh."),
    T("FIS-MAG", "CN", "Física", "Matéria e Energia",
      "Magnetismo e indução eletromagnética", ["EM13CNT107", "EM13CNT308"],
      "Compreender ímãs, campo magnético, motores, geradores e transformadores pela indução eletromagnética."),
    T("FIS-OND", "CN", "Física", "Matéria e Energia",
      "Ondas e acústica", ["EM13CNT103", "EM13CNT301"],
      "Relacionar frequência, comprimento de onda e velocidade e explicar fenômenos sonoros como eco, ressonância e efeito Doppler."),
    T("FIS-OPT", "CN", "Física", "Matéria e Energia",
      "Óptica e radiações eletromagnéticas", ["EM13CNT103", "EM13CNT306"],
      "Explicar reflexão, refração, lentes, espelhos e visão e os usos e riscos das radiações do espectro eletromagnético."),
    T("FIS-TER", "CN", "Física", "Matéria e Energia",
      "Calor e termodinâmica", ["EM13CNT102", "EM13CNT101"],
      "Diferenciar calor e temperatura, calcular trocas de calor e mudanças de estado e analisar máquinas térmicas."),
    # Química
    T("QUI-ATO", "CN", "Química", "Matéria e Energia",
      "Modelos atômicos e tabela periódica", ["EM13CNT201", "EM13CNT209"],
      "Acompanhar a evolução dos modelos atômicos, ler a tabela periódica e prever propriedades dos elementos."),
    T("QUI-MIS", "CN", "Química", "Matéria e Energia",
      "Substâncias, misturas e separação", ["EM13CNT307", "EM13CNT104"],
      "Distinguir substâncias e misturas, ler curvas de aquecimento e escolher métodos de separação."),
    T("QUI-LIG", "CN", "Química", "Matéria e Energia",
      "Ligações químicas e forças intermoleculares", ["EM13CNT307"],
      "Relacionar ligações iônicas, covalentes e metálicas, polaridade e forças intermoleculares às propriedades dos materiais."),
    T("QUI-REA", "CN", "Química", "Matéria e Energia",
      "Reações químicas e estequiometria", ["EM13CNT101", "EM13CNT104"],
      "Reconhecer e balancear reações e calcular quantidades com mol, massa molar, rendimento e reagente limitante."),
    T("QUI-SOL", "CN", "Química", "Matéria e Energia",
      "Soluções, ácidos, bases e pH", ["EM13CNT104", "EM13CNT307"],
      "Calcular concentrações e diluições, classificar ácidos, bases e sais e interpretar a escala de pH."),
    T("QUI-ELE", "CN", "Química", "Matéria e Energia",
      "Oxirredução e eletroquímica", ["EM13CNT107", "EM13CNT309"],
      "Identificar oxidação e redução, montar pilhas, prever a eletrólise e explicar a corrosão."),
    T("QUI-TEQ", "CN", "Química", "Matéria e Energia",
      "Termoquímica", ["EM13CNT101", "EM13CNT106"],
      "Classificar processos em exotérmicos e endotérmicos e calcular a variação de entalpia de reações e combustíveis."),
    T("QUI-RAD", "CN", "Química", "Matéria e Energia",
      "Radioatividade e energia nuclear", ["EM13CNT103"],
      "Compreender as emissões alfa, beta e gama, a meia-vida, a fissão e a fusão e os usos e riscos da radiação."),
    T("QUI-CIN", "CN", "Química", "Matéria e Energia",
      "Cinética e equilíbrio químico", ["EM13CNT101", "EM13CNT205"],
      "Explicar os fatores que alteram a velocidade das reações e prever o deslocamento de equilíbrios (Le Chatelier)."),
    T("QUI-ORG", "CN", "Química", "Matéria e Energia",
      "Química orgânica: funções, isomeria e polímeros", ["EM13CNT104", "EM13CNT307", "EM13CNT309"],
      "Reconhecer cadeias carbônicas, funções orgânicas, isomeria, polímeros, combustíveis e reações orgânicas."),
    T("QUI-AMB", "CN", "Química", "Matéria e Energia",
      "Química ambiental e recursos", ["EM13CNT105", "EM13CNT309", "EM13CNT310"],
      "Analisar poluição do ar, da água e do solo, tratamento de água e esgoto, reciclagem e combustíveis."),
    # Biologia (unidade temática: Vida e Evolução)
    T("BIO-CEL", "CN", "Biologia", "Vida e Evolução",
      "Citologia e metabolismo energético", ["EM13CNT202"],
      "Conhecer a célula e suas organelas, a divisão celular e o metabolismo: fotossíntese, respiração e fermentação."),
    T("BIO-GEN", "CN", "Biologia", "Vida e Evolução",
      "Genética e hereditariedade", ["EM13CNT205", "EM13CNT202"],
      "Aplicar as leis de Mendel, heredogramas, grupos sanguíneos e herança ligada ao sexo; entender DNA, genes e mutações."),
    T("BIO-BTC", "CN", "Biologia", "Vida e Evolução",
      "Biotecnologia e engenharia genética", ["EM13CNT304", "EM13CNT202"],
      "Entender transgênicos, clonagem, DNA recombinante, PCR, células-tronco, vacinas e as questões éticas envolvidas."),
    T("BIO-EVO", "CN", "Biologia", "Vida e Evolução",
      "Evolução", ["EM13CNT201", "EM13CNT208"],
      "Comparar Lamarck e Darwin, explicar a seleção natural, a especiação e as evidências da evolução."),
    T("BIO-ECO", "CN", "Biologia", "Vida e Evolução",
      "Ecologia: populações, comunidades e relações", ["EM13CNT202", "EM13CNT203", "EM13CNT206"],
      "Analisar cadeias e teias alimentares, fluxo de energia, relações ecológicas, sucessão e biomas."),
    T("BIO-AMB", "CN", "Biologia", "Vida e Evolução",
      "Ciclos biogeoquímicos e impactos ambientais", ["EM13CNT105", "EM13CNT203", "EM13CNT206"],
      "Compreender os ciclos da água, do carbono e do nitrogênio e os impactos humanos: eutrofização, desmatamento, efeito estufa."),
    T("BIO-FIS", "CN", "Biologia", "Vida e Evolução",
      "Fisiologia humana e animal", ["EM13CNT202", "EM13CNT207"],
      "Entender os sistemas do corpo humano (digestório, circulatório, respiratório, nervoso, endócrino, imune, reprodutor)."),
    T("BIO-DIV", "CN", "Biologia", "Vida e Evolução",
      "Diversidade dos seres vivos e botânica", ["EM13CNT202", "EM13CNT206"],
      "Classificar os seres vivos e conhecer vírus, bactérias, fungos, plantas e animais e suas adaptações."),
    T("BIO-SAU", "CN", "Biologia", "Vida e Evolução",
      "Saúde, doenças e imunização", ["EM13CNT207", "EM13CNT310"],
      "Reconhecer doenças causadas por vírus, bactérias, protozoários e vermes, sua prevenção, vacinas e saneamento."),

    # Ciências Humanas e Sociais Aplicadas — categorias da BNCC
    T("HIS-ANT", "CH", "História", "Tempo e Espaço",
      "Antiguidade clássica e Idade Média", ["EM13CHS101", "EM13CHS603"],
      "Compreender Grécia e Roma (democracia, república, cidadania) e o mundo medieval (feudalismo, Igreja, cidades)."),
    T("HIS-MOD", "CH", "História", "Tempo e Espaço",
      "Idade Moderna: Renascimento, Reformas, Absolutismo e Iluminismo", ["EM13CHS101", "EM13CHS102", "EM13CHS603"],
      "Relacionar as grandes navegações, o Renascimento, as Reformas religiosas, o Absolutismo e o Iluminismo."),
    T("HIS-CON", "CH", "História", "Política e Trabalho",
      "Mundo contemporâneo: revoluções, guerras e Guerra Fria", ["EM13CHS102", "EM13CHS401", "EM13CHS503"],
      "Analisar as revoluções Francesa e Industrial, o imperialismo, as guerras mundiais, os totalitarismos e a Guerra Fria."),
    T("HIS-COL", "CH", "História", "Territórios e Fronteiras",
      "Brasil Colônia", ["EM13CHS204", "EM13CHS601"],
      "Entender a colonização portuguesa, a economia açucareira e mineradora, a escravidão e as resistências."),
    T("HIS-IMP", "CH", "História", "Política e Trabalho",
      "Brasil Império", ["EM13CHS603", "EM13CHS601"],
      "Compreender a independência, o Primeiro Reinado, as Regências, o Segundo Reinado, o café e a abolição."),
    T("HIS-REP", "CH", "História", "Política e Trabalho",
      "Brasil República", ["EM13CHS602", "EM13CHS603", "EM13CHS605"],
      "Analisar a Primeira República, a Era Vargas, o período democrático, a ditadura militar e a redemocratização."),
    T("HIS-POV", "CH", "História", "Indivíduo, Natureza, Sociedade, Cultura e Ética",
      "Povos indígenas, africanos e afro-brasileiros: memória e patrimônio", ["EM13CHS104", "EM13CHS601", "EM13CHS502"],
      "Valorizar a história e as culturas indígenas e afro-brasileiras, a memória, o patrimônio e as lutas por direitos."),
    T("GEO-CAR", "CH", "Geografia", "Territórios e Fronteiras",
      "Cartografia e representação do espaço", ["EM13CHS106", "EM13CHS206", "EM13MAT509"],
      "Ler mapas: escala, projeções, coordenadas, fusos horários, legendas e novas tecnologias como GPS e sensoriamento."),
    T("GEO-GPO", "CH", "Geografia", "Territórios e Fronteiras",
      "Geopolítica e conflitos internacionais", ["EM13CHS203", "EM13CHS204", "EM13CHS604"],
      "Compreender território, fronteiras, Estado-nação, blocos econômicos, organismos internacionais e conflitos atuais."),
    T("GEO-NAT", "CH", "Geografia", "Indivíduo, Natureza, Sociedade, Cultura e Ética",
      "Natureza: clima, relevo, hidrografia e biomas", ["EM13CHS106", "EM13CHS206"],
      "Explicar a dinâmica do clima, do relevo, dos solos, das águas e dos biomas brasileiros."),
    T("GEO-AMB", "CH", "Geografia", "Indivíduo, Natureza, Sociedade, Cultura e Ética",
      "Questões ambientais e sustentabilidade", ["EM13CHS301", "EM13CHS304", "EM13CHS305", "EM13CHS306"],
      "Analisar desmatamento, aquecimento global, desertificação, poluição urbana e as políticas ambientais."),
    T("GEO-AGR", "CH", "Geografia", "Política e Trabalho",
      "Espaço agrário e questão da terra", ["EM13CHS302", "EM13CHS401"],
      "Entender a modernização do campo, o agronegócio, a agricultura familiar, a concentração fundiária e os conflitos."),
    T("GEO-IND", "CH", "Geografia", "Política e Trabalho",
      "Indústria, globalização e redes de produção", ["EM13CHS201", "EM13CHS202", "EM13CHS403"],
      "Relacionar as revoluções industriais, os modelos produtivos (fordismo, toyotismo), a globalização e a matriz energética."),
    T("GEO-URB", "CH", "Geografia", "Territórios e Fronteiras",
      "População, urbanização e migrações", ["EM13CHS201", "EM13CHS205", "EM13CHS606"],
      "Analisar a dinâmica demográfica, as migrações, a urbanização brasileira, a segregação e a mobilidade urbana."),
    T("FIL-ANT", "CH", "Filosofia", "Indivíduo, Natureza, Sociedade, Cultura e Ética",
      "Filosofia antiga e medieval", ["EM13CHS501", "EM13CHS101"],
      "Conhecer os pré-socráticos, Sócrates, Platão, Aristóteles, as escolas helenísticas e a filosofia cristã medieval."),
    T("FIL-MOD", "CH", "Filosofia", "Indivíduo, Natureza, Sociedade, Cultura e Ética",
      "Filosofia moderna e contemporânea", ["EM13CHS501", "EM13CHS504"],
      "Comparar racionalismo e empirismo, Kant, o contratualismo e os filósofos contemporâneos (Nietzsche, Sartre, Arendt, Foucault)."),
    T("FIL-ETI", "CH", "Filosofia", "Indivíduo, Natureza, Sociedade, Cultura e Ética",
      "Ética e filosofia política", ["EM13CHS501", "EM13CHS503", "EM13CHS603"],
      "Distinguir ética e moral, as grandes teorias éticas e os conceitos de poder, Estado, liberdade e justiça."),
    T("SOC-CUL", "CH", "Sociologia", "Indivíduo, Natureza, Sociedade, Cultura e Ética",
      "Cultura, identidade e diversidade", ["EM13CHS102", "EM13CHS502", "EM13CHS601"],
      "Compreender cultura, etnocentrismo, relativismo, identidade, gênero, racismo e indústria cultural."),
    T("SOC-TRA", "CH", "Sociologia", "Política e Trabalho",
      "Trabalho, desigualdade e sociedade", ["EM13CHS401", "EM13CHS402", "EM13CHS403", "EM13CHS404"],
      "Analisar as transformações do trabalho, as classes sociais, a desigualdade, a informalidade e a uberização."),
    T("SOC-CID", "CH", "Sociologia", "Política e Trabalho",
      "Cidadania, Estado, democracia e direitos", ["EM13CHS503", "EM13CHS603", "EM13CHS605", "EM13CHS606"],
      "Compreender cidadania, direitos humanos, democracia, movimentos sociais e políticas públicas."),
    T("SOC-MID", "CH", "Sociologia", "Indivíduo, Natureza, Sociedade, Cultura e Ética",
      "Mídia, tecnologia e sociedade", ["EM13CHS202", "EM13CHS303", "EM13CHS403"],
      "Analisar o papel dos meios de comunicação, das redes sociais e das tecnologias digitais na vida social."),
    T("SOC-PEN", "CH", "Sociologia", "Indivíduo, Natureza, Sociedade, Cultura e Ética",
      "Pensamento sociológico clássico", ["EM13CHS102", "EM13CHS401"],
      "Conhecer Durkheim, Weber e Marx e os intérpretes do Brasil (Gilberto Freyre, Sérgio Buarque, Florestan Fernandes)."),
]

TOPICO_POR_CODIGO = {t["codigo"]: t for t in TOPICOS}

# ── Linguagens: a habilidade do INEP define o objeto de conhecimento ─────────
LC_POR_HABILIDADE = {
    **{h: "LP-MID" for h in (1, 2, 3, 4, 28, 29, 30)},
    **{h: "LEM" for h in (5, 6, 7, 8)},          # resolvido pela língua da questão
    **{h: "EDF" for h in (9, 10, 11)},
    **{h: "ART" for h in (12, 13, 14)},
    15: "LP-LIT", 16: "LP-REC", 17: "LP-LIT",
    18: "LP-GEN", 19: "LP-FUN", 20: "LP-VAR",
    **{h: "LP-ARG" for h in (21, 22, 23, 24)},
    25: "LP-VAR", 26: "LP-VAR", 27: "LP-NOR",
}

# ── Demais áreas: de onde parte cada conteúdo da taxonomia anterior ──────────
# A classificação anterior (por habilidade, por palavras-chave ou pela revisão manual de 2022) é mantida
# e refinada: o conteúdo anterior define o objeto de conhecimento padrão e, quando ele foi desmembrado,
# as palavras-chave escolhem entre os objetos que o sucederam.
#   (disciplina anterior, conteúdo anterior): (padrão, {objeto alternativo: palavras-chave})
DESMEMBRAMENTO = {
    # Matemática
    ("Matemática", "Aritmética e conjuntos numéricos"): ("MAT-OPE", {}),
    ("Matemática", "Razão, proporção e regra de três"): ("MAT-PRO", {}),
    ("Matemática", "Porcentagem e matemática financeira"): ("MAT-POR", {}),
    ("Matemática", "Análise combinatória"): ("MAT-COM", {}),
    ("Matemática", "Sequências e progressões"): ("MAT-SEQ", {}),
    ("Matemática", "Equações e inequações"): ("MAT-EQU", {}),
    # "Funções" era o padrão da competência 5 e recebia também leitura de gráficos, sistemas e funções
    # periódicas; classificar_bncc.funcoes() aplica as regras abaixo e as de MAT-GRT e MAT-EQU.
    ("Matemática", "Funções"): ("MAT-FAQ", {
        "MAT-TRI": ["seno", "cosseno", "periodic", "trigonometr", "radiano", "sen(", "cos("],
        "MAT-FEL": ["exponencial", "logaritm", "log ", "meia-vida", "meia vida", "juros compostos", "multiplica-se por",
                    "multiplique-se por", "dobra a cada", "duplica a cada", "triplica", "decibel"],
    }),
    ("Matemática", "Geometria plana"): ("MAT-GPL", {
        "MAT-TRI": ["seno", "cosseno", "tangente", "trigonometr", "radiano"],
    }),
    ("Matemática", "Geometria espacial"): ("MAT-GES", {}),
    ("Matemática", "Trigonometria"): ("MAT-TRI", {}),
    ("Matemática", "Geometria analítica"): ("MAT-GAN", {}),
    ("Matemática", "Grandezas, medidas e escalas"): ("MAT-GRA", {}),
    ("Matemática", "Estatística"): ("MAT-EST", {}),
    ("Matemática", "Probabilidade"): ("MAT-PRB", {}),
    ("Matemática", "Leitura de gráficos e tabelas"): ("MAT-GRT", {
        "MAT-EST": ["media", "mediana", "moda", "desvio padrao", "desvio-padrao", "variancia"],
    }),
    # Física
    ("Física", "Mecânica: movimento e forças"): ("FIS-MOV", {
        "FIS-HID": ["pressao", "empuxo", "densidade", "fluido", "hidrost", "stevin", "pascal", "arquimedes", "flutua",
                    "submers", "vasos comunicantes", "prensa hidraulica", "afunda", "boia", "liquido"],
    }),
    ("Física", "Energia, trabalho e potência"): ("FIS-ENE", {}),
    ("Física", "Gravitação e astronomia"): ("FIS-GRA", {}),
    ("Física", "Eletricidade e magnetismo"): ("FIS-ELE", {
        "FIS-MAG": ["magnet", "ima", "imas", "inducao", "bobina", "gerador", "motor eletrico", "transformador",
                    "faraday", "lenz", "bussola", "eletroima", "dinamo", "espira"],
    }),
    ("Física", "Ondas, óptica e radiação"): ("FIS-OPT", {
        "FIS-OND": ["onda sonora", "ondas sonoras", "som", "sons", "sonor", "acustic", "ressonancia", "decibel", "eco",
                    "doppler", "harmonic", "corda", "instrumento musical", "audic", "ultrassom", "timbre", "altura do som",
                    "intensidade sonora", "ruido", "frequencia"],
    }),
    ("Física", "Calor e termodinâmica"): ("FIS-TER", {}),
    # Química
    ("Química", "Modelos atômicos e tabela periódica"): ("QUI-ATO", {}),
    ("Química", "Materiais, ligações e propriedades"): ("QUI-LIG", {
        "QUI-MIS": ["mistura", "separacao", "destilac", "filtrac", "decantac", "centrifug", "peneira", "evaporac",
                    "estado fisico", "ponto de fusao", "ponto de ebulicao", "curva de aquecimento", "heterogene",
                    "homogene", "substancia pura", "liga metalica", "fases"],
    }),
    ("Química", "Transformações e reações químicas"): ("QUI-REA", {}),
    ("Química", "Estequiometria e grandezas químicas"): ("QUI-REA", {}),
    ("Química", "Soluções, ácidos, bases e sais"): ("QUI-SOL", {}),
    ("Química", "Oxirredução, eletroquímica e termoquímica"): ("QUI-ELE", {
        "QUI-TEQ": ["entalpia", "exotermic", "endotermic", "kj", "calor de combustao", "poder calorifico",
                    "energia liberada", "energia absorvida", "calor liberado", "hess"],
    }),
    ("Química", "Radioatividade"): ("QUI-RAD", {}),
    ("Química", "Cinética e equilíbrio químico"): ("QUI-CIN", {}),
    ("Química", "Química orgânica"): ("QUI-ORG", {}),
    ("Química", "Química ambiental e energia"): ("QUI-AMB", {}),
    # Biologia
    ("Biologia", "Citologia e bioquímica"): ("BIO-CEL", {}),
    ("Biologia", "Genética e biotecnologia"): ("BIO-GEN", {
        "BIO-BTC": ["transgen", "clonagem", "clone", "biotecnolog", "crispr", "pcr", "recombinante", "celula-tronco",
                    "celulas-tronco", "celulas tronco", "terapia genica", "edicao genica", "edicao genetica",
                    "sequenciamento", "organismo geneticamente", "ogm", "vetor", "plasmideo", "enzima de restricao",
                    "teste de dna", "exame de dna"],
    }),
    ("Biologia", "Evolução"): ("BIO-EVO", {}),
    ("Biologia", "Ecologia e meio ambiente"): ("BIO-ECO", {
        "BIO-AMB": ["ciclo do", "ciclo da", "ciclos biogeoquimicos", "poluic", "poluent", "desmatamento", "efeito estufa",
                    "eutrofizac", "aquecimento global", "queimada", "assoreamento", "lixo", "residuo", "agrotoxico",
                    "chuva acida", "camada de ozonio", "esgoto", "contaminac", "impacto ambiental", "impactos ambientais",
                    "carbono", "nitrogenio", "fosforo", "bioacumul", "magnificacao"],
    }),
    ("Biologia", "Fisiologia humana e animal"): ("BIO-FIS", {}),
    ("Biologia", "Botânica e diversidade dos seres vivos"): ("BIO-DIV", {}),
    ("Biologia", "Saúde e doenças"): ("BIO-SAU", {}),
    # História
    ("História", "Antiguidade e Idade Média"): ("HIS-ANT", {}),
    ("História", "Idade Moderna e Contemporânea"): ("HIS-CON", {
        "HIS-ANT": ["mesopotam", "sumeri", "babilon", "hamurabi", "egito antigo", "grecia antiga", "roma antiga",
                    "imperio romano", "medieval", "feudal", "idade media", "antiguidade"],
        "HIS-MOD": ["revolucao inglesa", "inquisicao", "monarquia absoluta", "reforma religiosa", "seculo xv",
                    "renascimento", "renascentista", "reforma protestante", "contrarreforma", "lutero", "calvino",
                    "absolutismo", "absolutista", "mercantilismo", "grandes navegacoes", "iluminismo", "iluminista",
                    "seculo xvi", "seculo xvii", "seculo xviii", "antigo regime", "humanismo"],
    }),
    ("História", "Brasil Colônia"): ("HIS-COL", {}),
    ("História", "Brasil Império"): ("HIS-IMP", {}),
    ("História", "Brasil República"): ("HIS-REP", {}),
    ("História", "Povos indígenas, africanos e diversidade cultural"): ("HIS-POV", {}),
    # Geografia
    ("Geografia", "Geopolítica e cartografia"): ("GEO-GPO", {
        "GEO-CAR": ["mapa", "cartograf", "projecao", "latitude", "longitude", "fuso", "escala", "coordenada", "gps",
                    "sensoriamento", "anamorfose", "legenda", "meridiano", "paralelo", "sombra", "pontos cardeais",
                    "rosa dos ventos", "orientacao", "solsticio", "equinocio"],
        # A competência 2 (H6) era o padrão de "Geopolítica e cartografia" e trouxe também questões de clima e relevo.
        "GEO-NAT": ["brisa", "clima", "climatic", "chuva", "pluviometr", "relevo", "temperatura", "pressao atmosferica",
                    "massa de ar", "massas de ar", "vento", "umidade", "vegetacao", "bioma", "solo", "erosao", "bacia",
                    "rio", "rios", "geomorfolog", "intemperismo", "placas tectonicas"],
    }),
    ("Geografia", "Geografia física e questões ambientais"): ("GEO-NAT", {
        "GEO-AMB": ["desmatamento", "aquecimento global", "efeito estufa", "poluic", "sustentab", "queimada",
                    "desertificac", "ilha de calor", "impacto ambiental", "impactos ambientais", "degradac", "lixo",
                    "residuo", "assoreamento", "inversao termica", "preservac", "conservac", "unidade de conservacao",
                    "mudancas climaticas", "mudanca climatica"],
    }),
    ("Geografia", "Espaço agrário, indústria e economia"): ("GEO-IND", {
        "GEO-AGR": ["agricultura", "agricola", "agronegocio", "agropecuar", "latifundio", "reforma agraria", "rural",
                    "campo", "campones", "soja", "pecuaria", "fundiari", "terra", "sem-terra", "lavoura", "safra",
                    "revolucao verde", "agrotoxico"],
    }),
    ("Geografia", "Espaço urbano e população"): ("GEO-URB", {}),
    # Filosofia
    ("Filosofia", "Filosofia antiga e medieval"): ("FIL-ANT", {}),
    ("Filosofia", "Filosofia moderna e contemporânea"): ("FIL-MOD", {}),
    ("Filosofia", "Ética e política"): ("FIL-ETI", {}),
    # Sociologia
    ("Sociologia", "Cultura, identidade e movimentos sociais"): ("SOC-CUL", {}),
    ("Sociologia", "Trabalho e sociedade"): ("SOC-TRA", {}),
    ("Sociologia", "Cidadania, Estado e direitos"): ("SOC-CID", {}),
    ("Sociologia", "Tecnologia, mídia e sociedade"): ("SOC-MID", {}),
    ("Sociologia", "Pensamento sociológico"): ("SOC-PEN", {}),
}

# Pontuação mínima para um objeto alternativo ganhar a questão (padrão: 2, ou seja, dois termos simples ou um
# termo composto). Os termos destes objetos são específicos o bastante para decidir sozinhos.
LIMIAR = {"MAT-TRI": 1, "MAT-FEL": 1, "HIS-ANT": 1, "HIS-MOD": 1, "BIO-BTC": 1, "QUI-TEQ": 1, "GEO-CAR": 1}

# Simulados focados num conteúdo antigo passam a apontar para o objeto que o sucedeu (o padrão).
# Os de Linguagens não têm um sucessor único pela habilidade; usamos o mais próximo.
SUCESSOR_LC = {
    ("Língua Portuguesa", "Gêneros textuais e funções da linguagem"): "LP-GEN",
    ("Língua Portuguesa", "Texto argumentativo e intencionalidade"): "LP-ARG",
    ("Língua Portuguesa", "Variação linguística e norma-padrão"): "LP-VAR",
    ("Literatura", "Texto literário e contexto de produção"): "LP-LIT",
    ("Inglês", "Interpretação de texto em língua inglesa"): "ING",
    ("Espanhol", "Interpretação de texto em língua espanhola"): "ESP",
    ("Artes", "Produção e recepção de textos artísticos"): "ART",
    ("Educação Física", "Práticas corporais e cultura corporal"): "EDF",
    ("Tecnologias da Informação e Comunicação", "Gêneros digitais e tecnologias da comunicação"): "LP-MID",
}

# ── Habilidades fundamentais (colunas da matriz Q) ──────────────────────────
GRUPOS_FUNDAMENTAIS = {
    "leitura": "Leitura e representações",
    "matematica": "Matemática básica",
    "raciocinio": "Raciocínio e argumentação",
    "eixo": "Eixos cognitivos do ENEM",
}

FUNDAMENTAIS = [
    # código, nome, grupo, descrição
    ("LEITURA", "Leitura e interpretação de texto", "leitura",
     "Compreender textos-base extensos ou mais de um texto: localizar informações, inferir sentidos e identificar a ideia central."),
    ("GRAFICO", "Leitura de gráficos", "leitura",
     "Extrair e relacionar informações de gráficos de barras, linhas e setores e de curvas que representam grandezas."),
    ("TABELA", "Leitura de tabelas e quadros", "leitura",
     "Localizar, comparar e combinar dados organizados em linhas e colunas."),
    ("MAPA", "Leitura de mapas", "leitura",
     "Interpretar mapas, legendas, escalas, coordenadas e representações cartográficas."),
    ("IMAGEM", "Leitura de imagens e linguagem não verbal", "leitura",
     "Interpretar charges, tirinhas, fotografias, obras de arte, cartazes, esquemas e figuras."),
    ("CALCULO", "Cálculos e operações básicas", "matematica",
     "Fazer contas com precisão: as quatro operações, frações, decimais, potências e raízes."),
    ("PROPORCAO", "Proporção e porcentagem", "matematica",
     "Trabalhar com razões, regra de três, porcentagens, taxas e concentrações."),
    ("UNIDADES", "Grandezas, unidades e conversões", "matematica",
     "Reconhecer grandezas, converter unidades de medida, usar escalas e notação científica."),
    ("ALGEBRA", "Modelagem algébrica e fórmulas", "matematica",
     "Traduzir uma situação em expressão, equação, fórmula ou função e manipulá-la."),
    ("ESPACIAL", "Visualização espacial e geometria", "matematica",
     "Imaginar figuras e sólidos, suas vistas, planificações, ângulos e posições no espaço."),
    ("ARGUMENTACAO", "Análise de argumentos e pontos de vista", "raciocinio",
     "Identificar teses, argumentos, posicionamentos e comparar pontos de vista sobre um tema."),
    ("EXPERIMENTO", "Interpretação de experimentos e método científico", "raciocinio",
     "Analisar procedimentos experimentais, hipóteses, variáveis, grupos de controle e conclusões."),
    # Eixos cognitivos comuns a todas as áreas (Matriz de Referência do ENEM, INEP)
    ("EIXO-DL", "Dominar linguagens", "eixo",
     "Dominar a norma culta e fazer uso das linguagens matemática, artística, científica e das línguas estrangeiras."),
    ("EIXO-CF", "Compreender fenômenos", "eixo",
     "Construir e aplicar conceitos das várias áreas para compreender fenômenos naturais, processos histórico-geográficos e manifestações artísticas."),
    ("EIXO-SP", "Enfrentar situações-problema", "eixo",
     "Selecionar, organizar, relacionar e interpretar dados e informações para tomar decisões e resolver problemas."),
    ("EIXO-CA", "Construir argumentação", "eixo",
     "Relacionar informações e conhecimentos disponíveis para construir argumentação consistente."),
    ("EIXO-EP", "Elaborar propostas", "eixo",
     "Recorrer aos conhecimentos para elaborar propostas de intervenção solidária na realidade, respeitando os valores humanos."),
]
