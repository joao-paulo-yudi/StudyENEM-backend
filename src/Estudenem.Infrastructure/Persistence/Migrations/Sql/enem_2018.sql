-- =============================================================================
-- estudenem · Banco de questões do ENEM 2018 (1ª aplicação, caderno AZUL)
--
-- Gerado automaticamente por backend/tools/enem-import/importar_enem.py.
-- NÃO EDITE MANUALMENTE: altere o importador e gere o arquivo novamente.
-- Executado pela migration CargaEnem2018 (Estudenem.Infrastructure/Persistence/Migrations).
--
-- Fontes:
--   INEP, Microdados do ENEM 2018 (ITENS_PROVA_2018.csv): gabarito oficial, habilidade,
--     parâmetros da TRI e itens desconsiderados.
--   API pública enem.dev: enunciados, alternativas e imagens das questões 6 a 61 e 63 a 180; 1 a 5 de espanhol.
--   INEP, caderno azul (transcrição em tools/enem-import/transcricoes): questão 62.
--   INEP, Matriz de Referência do ENEM: habilidades e objetos de conhecimento.
--
-- Fora da carga: questões 1 a 5 de inglês (a fonte textual não tem as questões de inglês desta edição).
--
-- As chaves estrangeiras são resolvidas por chaves naturais (sigla da área, nomes da
-- disciplina e do conteúdo, código da habilidade), sem depender de ids gerados.
-- ON CONFLICT DO NOTHING torna o script idempotente.
-- =============================================================================

-- Áreas do conhecimento
INSERT INTO area (sigla, nome, ordem) VALUES
  ('LC', 'Linguagens, Códigos e suas Tecnologias', 1),
  ('CH', 'Ciências Humanas e suas Tecnologias', 2),
  ('CN', 'Ciências da Natureza e suas Tecnologias', 3),
  ('MT', 'Matemática e suas Tecnologias', 4)
ON CONFLICT DO NOTHING;

-- Habilidades da Matriz de Referência do ENEM (120)
INSERT INTO habilidade (area_id, codigo, competencia, descricao)
SELECT a.id, v.codigo, v.competencia, v.descricao
FROM (VALUES
  ('LC', 1, 1, 'Identificar as diferentes linguagens e seus recursos expressivos como elementos de caracterização dos sistemas de comunicação.'),
  ('LC', 2, 1, 'Recorrer aos conhecimentos sobre as linguagens dos sistemas de comunicação e informação para resolver problemas sociais.'),
  ('LC', 3, 1, 'Relacionar informações geradas nos sistemas de comunicação e informação, considerando a função social desses sistemas.'),
  ('LC', 4, 1, 'Reconhecer posições críticas aos usos sociais que são feitos das linguagens e dos sistemas de comunicação e informação.'),
  ('LC', 5, 2, 'Associar vocábulos e expressões de um texto em LEM ao seu tema.'),
  ('LC', 6, 2, 'Utilizar os conhecimentos da LEM e de seus mecanismos como meio de ampliar as possibilidades de acesso a informações, tecnologias e culturas.'),
  ('LC', 7, 2, 'Relacionar um texto em LEM, as estruturas linguísticas, sua função e seu uso social.'),
  ('LC', 8, 2, 'Reconhecer a importância da produção cultural em LEM como representação da diversidade cultural e linguística.'),
  ('LC', 9, 3, 'Reconhecer as manifestações corporais de movimento como originárias de necessidades cotidianas de um grupo social.'),
  ('LC', 10, 3, 'Reconhecer a necessidade de transformação de hábitos corporais em função das necessidades cinestésicas.'),
  ('LC', 11, 3, 'Reconhecer a linguagem corporal como meio de interação social, considerando os limites de desempenho e as alternativas de adaptação para diferentes indivíduos.'),
  ('LC', 12, 4, 'Reconhecer diferentes funções da arte, do trabalho da produção dos artistas em seus meios culturais.'),
  ('LC', 13, 4, 'Analisar as diversas produções artísticas como meio de explicar diferentes culturas, padrões de beleza e preconceitos.'),
  ('LC', 14, 4, 'Reconhecer o valor da diversidade artística e das inter-relações de elementos que se apresentam nas manifestações de vários grupos sociais e étnicos.'),
  ('LC', 15, 5, 'Estabelecer relações entre o texto literário e o momento de sua produção, situando aspectos do contexto histórico, social e político.'),
  ('LC', 16, 5, 'Relacionar informações sobre concepções artísticas e procedimentos de construção do texto literário.'),
  ('LC', 17, 5, 'Reconhecer a presença de valores sociais e humanos atualizáveis e permanentes no patrimônio literário nacional.'),
  ('LC', 18, 6, 'Identificar os elementos que concorrem para a progressão temática e para a organização e estruturação de textos de diferentes gêneros e tipos.'),
  ('LC', 19, 6, 'Analisar a função da linguagem predominante nos textos em situações específicas de interlocução.'),
  ('LC', 20, 6, 'Reconhecer a importância do patrimônio linguístico para a preservação da memória e da identidade nacional.'),
  ('LC', 21, 7, 'Reconhecer em textos de diferentes gêneros, recursos verbais e não verbais utilizados com a finalidade de criar e mudar comportamentos e hábitos.'),
  ('LC', 22, 7, 'Relacionar, em diferentes textos, opiniões, temas, assuntos e recursos linguísticos.'),
  ('LC', 23, 7, 'Inferir em um texto quais são os objetivos de seu produtor e quem é seu público-alvo, pela análise dos procedimentos argumentativos utilizados.'),
  ('LC', 24, 7, 'Reconhecer no texto estratégias argumentativas empregadas para o convencimento do público, tais como a intimidação, sedução, comoção, chantagem, entre outras.'),
  ('LC', 25, 8, 'Identificar, em textos de diferentes gêneros, as marcas linguísticas que singularizam as variedades linguísticas sociais, regionais e de registro.'),
  ('LC', 26, 8, 'Relacionar as variedades linguísticas a situações específicas de uso social.'),
  ('LC', 27, 8, 'Reconhecer os usos da norma padrão da língua portuguesa nas diferentes situações de comunicação.'),
  ('LC', 28, 9, 'Reconhecer a função e o impacto social das diferentes tecnologias da comunicação e informação.'),
  ('LC', 29, 9, 'Identificar pela análise de suas linguagens, as tecnologias da comunicação e informação.'),
  ('LC', 30, 9, 'Relacionar as tecnologias de comunicação e informação ao desenvolvimento das sociedades e ao conhecimento que elas produzem.'),
  ('CH', 1, 1, 'Interpretar historicamente e/ou geograficamente fontes documentais acerca de aspectos da cultura.'),
  ('CH', 2, 1, 'Analisar a produção da memória pelas sociedades humanas.'),
  ('CH', 3, 1, 'Associar as manifestações culturais do presente aos seus processos históricos.'),
  ('CH', 4, 1, 'Comparar pontos de vista expressos em diferentes fontes sobre determinado aspecto da cultura.'),
  ('CH', 5, 1, 'Identificar as manifestações ou representações da diversidade do patrimônio cultural e artístico em diferentes sociedades.'),
  ('CH', 6, 2, 'Interpretar diferentes representações gráficas e cartográficas dos espaços geográficos.'),
  ('CH', 7, 2, 'Identificar os significados histórico-geográficos das relações de poder entre as nações.'),
  ('CH', 8, 2, 'Analisar a ação dos estados nacionais no que se refere à dinâmica dos fluxos populacionais e no enfrentamento de problemas de ordem econômico-social.'),
  ('CH', 9, 2, 'Comparar o significado histórico-geográfico das organizações políticas e socioeconômicas em escala local, regional ou mundial.'),
  ('CH', 10, 2, 'Reconhecer a dinâmica da organização dos movimentos sociais e a importância da participação da coletividade na transformação da realidade histórico-geográfica.'),
  ('CH', 11, 3, 'Identificar registros de práticas de grupos sociais no tempo e no espaço.'),
  ('CH', 12, 3, 'Analisar o papel da justiça como instituição na organização das sociedades.'),
  ('CH', 13, 3, 'Analisar a atuação dos movimentos sociais que contribuíram para mudanças ou rupturas em processos de disputa pelo poder.'),
  ('CH', 14, 3, 'Comparar diferentes pontos de vista, presentes em textos analíticos e interpretativos, sobre situação ou fatos de natureza histórico-geográfica acerca das instituições sociais, políticas e econômicas.'),
  ('CH', 15, 3, 'Avaliar criticamente conflitos culturais, sociais, políticos, econômicos ou ambientais ao longo da história.'),
  ('CH', 16, 4, 'Identificar registros sobre o papel das técnicas e tecnologias na organização do trabalho e/ou da vida social.'),
  ('CH', 17, 4, 'Analisar fatores que explicam o impacto das novas tecnologias no processo de territorialização da produção.'),
  ('CH', 18, 4, 'Analisar diferentes processos de produção ou circulação de riquezas e suas implicações socioespaciais.'),
  ('CH', 19, 4, 'Reconhecer as transformações técnicas e tecnológicas que determinam as várias formas de uso e apropriação dos espaços rural e urbano.'),
  ('CH', 20, 4, 'Selecionar argumentos favoráveis ou contrários às modificações impostas pelas novas tecnologias à vida social e ao mundo do trabalho.'),
  ('CH', 21, 5, 'Identificar o papel dos meios de comunicação na construção da vida social.'),
  ('CH', 22, 5, 'Analisar as lutas sociais e conquistas obtidas no que se refere às mudanças nas legislações ou nas políticas públicas.'),
  ('CH', 23, 5, 'Analisar a importância dos valores éticos na estruturação política das sociedades.'),
  ('CH', 24, 5, 'Relacionar cidadania e democracia na organização das sociedades.'),
  ('CH', 25, 5, 'Identificar estratégias que promovam formas de inclusão social.'),
  ('CH', 26, 6, 'Identificar em fontes diversas o processo de ocupação dos meios físicos e as relações da vida humana com a paisagem.'),
  ('CH', 27, 6, 'Analisar de maneira crítica as interações da sociedade com o meio físico, levando em consideração aspectos históricos e(ou) geográficos.'),
  ('CH', 28, 6, 'Relacionar o uso das tecnologias com os impactos socioambientais em diferentes contextos histórico-geográficos.'),
  ('CH', 29, 6, 'Reconhecer a função dos recursos naturais na produção do espaço geográfico, relacionando-os com as mudanças provocadas pelas ações humanas.'),
  ('CH', 30, 6, 'Avaliar as relações entre preservação e degradação da vida no planeta nas diferentes escalas.'),
  ('CN', 1, 1, 'Reconhecer características ou propriedades de fenômenos ondulatórios ou oscilatórios, relacionando-os a seus usos em diferentes contextos.'),
  ('CN', 2, 1, 'Associar a solução de problemas de comunicação, transporte, saúde ou outro, com o correspondente desenvolvimento científico e tecnológico.'),
  ('CN', 3, 1, 'Confrontar interpretações científicas com interpretações baseadas no senso comum, ao longo do tempo ou em diferentes culturas.'),
  ('CN', 4, 1, 'Avaliar propostas de intervenção no ambiente, considerando a qualidade da vida humana ou medidas de conservação, recuperação ou utilização sustentável da biodiversidade.'),
  ('CN', 5, 2, 'Dimensionar circuitos ou dispositivos elétricos de uso cotidiano.'),
  ('CN', 6, 2, 'Relacionar informações para compreender manuais de instalação ou utilização de aparelhos, ou sistemas tecnológicos de uso comum.'),
  ('CN', 7, 2, 'Selecionar testes de controle, parâmetros ou critérios para a comparação de materiais e produtos, tendo em vista a defesa do consumidor, a saúde do trabalhador ou a qualidade de vida.'),
  ('CN', 8, 3, 'Identificar etapas em processos de obtenção, transformação, utilização ou reciclagem de recursos naturais, energéticos ou matérias-primas, considerando processos biológicos, químicos ou físicos neles envolvidos.'),
  ('CN', 9, 3, 'Compreender a importância dos ciclos biogeoquímicos ou do fluxo de energia para a vida, ou da ação de agentes ou fenômenos que podem causar alterações nesses processos.'),
  ('CN', 10, 3, 'Analisar perturbações ambientais, identificando fontes, transporte e(ou) destino dos poluentes ou prevendo efeitos em sistemas naturais, produtivos ou sociais.'),
  ('CN', 11, 3, 'Reconhecer benefícios, limitações e aspectos éticos da biotecnologia, considerando estruturas e processos biológicos envolvidos em produtos biotecnológicos.'),
  ('CN', 12, 3, 'Avaliar impactos em ambientes naturais decorrentes de atividades sociais ou econômicas, considerando interesses contraditórios.'),
  ('CN', 13, 4, 'Reconhecer mecanismos de transmissão da vida, prevendo ou explicando a manifestação de características dos seres vivos.'),
  ('CN', 14, 4, 'Identificar padrões em fenômenos e processos vitais dos organismos, como manutenção do equilíbrio interno, defesa, relações com o ambiente, sexualidade, entre outros.'),
  ('CN', 15, 4, 'Interpretar modelos e experimentos para explicar fenômenos ou processos biológicos em qualquer nível de organização dos sistemas biológicos.'),
  ('CN', 16, 4, 'Compreender o papel da evolução na produção de padrões, processos biológicos ou na organização taxonômica dos seres vivos.'),
  ('CN', 17, 5, 'Relacionar informações apresentadas em diferentes formas de linguagem e representação usadas nas ciências físicas, químicas ou biológicas, como texto discursivo, gráficos, tabelas, relações matemáticas ou linguagem simbólica.'),
  ('CN', 18, 5, 'Relacionar propriedades físicas, químicas ou biológicas de produtos, sistemas ou procedimentos tecnológicos às finalidades a que se destinam.'),
  ('CN', 19, 5, 'Avaliar métodos, processos ou procedimentos das ciências naturais que contribuam para diagnosticar ou solucionar problemas de ordem social, econômica ou ambiental.'),
  ('CN', 20, 6, 'Caracterizar causas ou efeitos dos movimentos de partículas, substâncias, objetos ou corpos celestes.'),
  ('CN', 21, 6, 'Utilizar leis físicas e(ou) químicas para interpretar processos naturais ou tecnológicos inseridos no contexto da termodinâmica e(ou) do eletromagnetismo.'),
  ('CN', 22, 6, 'Compreender fenômenos decorrentes da interação entre a radiação e a matéria em suas manifestações em processos naturais ou tecnológicos, ou em suas implicações biológicas, sociais, econômicas ou ambientais.'),
  ('CN', 23, 6, 'Avaliar possibilidades de geração, uso ou transformação de energia em ambientes específicos, considerando implicações éticas, ambientais, sociais e/ou econômicas.'),
  ('CN', 24, 7, 'Utilizar códigos e nomenclatura da química para caracterizar materiais, substâncias ou transformações químicas.'),
  ('CN', 25, 7, 'Caracterizar materiais ou substâncias, identificando etapas, rendimentos ou implicações biológicas, sociais, econômicas ou ambientais de sua obtenção ou produção.'),
  ('CN', 26, 7, 'Avaliar implicações sociais, ambientais e/ou econômicas na produção ou no consumo de recursos energéticos ou minerais, identificando transformações químicas ou de energia envolvidas nesses processos.'),
  ('CN', 27, 7, 'Avaliar propostas de intervenção no meio ambiente aplicando conhecimentos químicos, observando riscos ou benefícios.'),
  ('CN', 28, 8, 'Associar características adaptativas dos organismos com seu modo de vida ou com seus limites de distribuição em diferentes ambientes, em especial em ambientes brasileiros.'),
  ('CN', 29, 8, 'Interpretar experimentos ou técnicas que utilizam seres vivos, analisando implicações para o ambiente, a saúde, a produção de alimentos, matérias primas ou produtos industriais.'),
  ('CN', 30, 8, 'Avaliar propostas de alcance individual ou coletivo, identificando aquelas que visam à preservação e a implementação da saúde individual, coletiva ou do ambiente.'),
  ('MT', 1, 1, 'Reconhecer, no contexto social, diferentes significados e representações dos números e operações - naturais, inteiros, racionais ou reais.'),
  ('MT', 2, 1, 'Identificar padrões numéricos ou princípios de contagem.'),
  ('MT', 3, 1, 'Resolver situação-problema envolvendo conhecimentos numéricos.'),
  ('MT', 4, 1, 'Avaliar a razoabilidade de um resultado numérico na construção de argumentos sobre afirmações quantitativas.'),
  ('MT', 5, 1, 'Avaliar propostas de intervenção na realidade utilizando conhecimentos numéricos.'),
  ('MT', 6, 2, 'Interpretar a localização e a movimentação de pessoas/objetos no espaço tridimensional e sua representação no espaço bidimensional.'),
  ('MT', 7, 2, 'Identificar características de figuras planas ou espaciais.'),
  ('MT', 8, 2, 'Resolver situação-problema que envolva conhecimentos geométricos de espaço e forma.'),
  ('MT', 9, 2, 'Utilizar conhecimentos geométricos de espaço e forma na seleção de argumentos propostos como solução de problemas do cotidiano.'),
  ('MT', 10, 3, 'Identificar relações entre grandezas e unidades de medida.'),
  ('MT', 11, 3, 'Utilizar a noção de escalas na leitura de representação de situação do cotidiano.'),
  ('MT', 12, 3, 'Resolver situação-problema que envolva medidas de grandezas.'),
  ('MT', 13, 3, 'Avaliar o resultado de uma medição na construção de um argumento consistente.'),
  ('MT', 14, 3, 'Avaliar proposta de intervenção na realidade utilizando conhecimentos geométricos relacionados a grandezas e medidas.'),
  ('MT', 15, 4, 'Identificar a relação de dependência entre grandezas.'),
  ('MT', 16, 4, 'Resolver situação-problema envolvendo a variação de grandezas, direta ou inversamente proporcionais.'),
  ('MT', 17, 4, 'Analisar informações envolvendo a variação de grandezas como recurso para a construção de argumentação.'),
  ('MT', 18, 4, 'Avaliar propostas de intervenção na realidade envolvendo variação de grandezas.'),
  ('MT', 19, 5, 'Identificar representações algébricas que expressem a relação entre grandezas.'),
  ('MT', 20, 5, 'Interpretar gráfico cartesiano que represente relações entre grandezas.'),
  ('MT', 21, 5, 'Resolver situação-problema cuja modelagem envolva conhecimentos algébricos.'),
  ('MT', 22, 5, 'Utilizar conhecimentos algébricos/geométricos como recurso para a construção de argumentação.'),
  ('MT', 23, 5, 'Avaliar propostas de intervenção na realidade utilizando conhecimentos algébricos.'),
  ('MT', 24, 6, 'Utilizar informações expressas em gráficos ou tabelas para fazer inferências.'),
  ('MT', 25, 6, 'Resolver problema com dados apresentados em tabelas ou gráficos.'),
  ('MT', 26, 6, 'Analisar informações expressas em gráficos ou tabelas como recurso para a construção de argumentos.'),
  ('MT', 27, 7, 'Calcular medidas de tendência central ou de dispersão de um conjunto de dados expressos em uma tabela de frequências de dados agrupados (não em classes) ou em gráficos.'),
  ('MT', 28, 7, 'Resolver situação-problema que envolva conhecimentos de estatística e probabilidade.'),
  ('MT', 29, 7, 'Utilizar conhecimentos de estatística e probabilidade como recurso para a construção de argumentação.'),
  ('MT', 30, 7, 'Avaliar propostas de intervenção na realidade utilizando conhecimentos de estatística e probabilidade.')
) AS v(area, codigo, competencia, descricao)
JOIN area a ON a.sigla = v.area
ON CONFLICT DO NOTHING;

-- Disciplinas (14)
INSERT INTO disciplina (area_id, nome)
SELECT a.id, v.nome
FROM (VALUES
  ('LC', 'Língua Portuguesa'),
  ('LC', 'Literatura'),
  ('LC', 'Espanhol'),
  ('LC', 'Artes'),
  ('LC', 'Educação Física'),
  ('LC', 'Tecnologias da Informação e Comunicação'),
  ('CH', 'História'),
  ('CH', 'Geografia'),
  ('CH', 'Filosofia'),
  ('CH', 'Sociologia'),
  ('CN', 'Física'),
  ('CN', 'Química'),
  ('CN', 'Biologia'),
  ('MT', 'Matemática')
) AS v(area, nome)
JOIN area a ON a.sigla = v.area
ON CONFLICT DO NOTHING;

-- Conteúdos (objetos de conhecimento) (52)
INSERT INTO conteudo (disciplina_id, nome)
SELECT d.id, v.nome
FROM (VALUES
  ('LC', 'Língua Portuguesa', 'Gêneros textuais e funções da linguagem'),
  ('LC', 'Língua Portuguesa', 'Texto argumentativo e intencionalidade'),
  ('LC', 'Língua Portuguesa', 'Variação linguística e norma-padrão'),
  ('LC', 'Literatura', 'Texto literário e contexto de produção'),
  ('LC', 'Espanhol', 'Interpretação de texto em língua espanhola'),
  ('LC', 'Artes', 'Produção e recepção de textos artísticos'),
  ('LC', 'Educação Física', 'Práticas corporais e cultura corporal'),
  ('LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação'),
  ('CH', 'História', 'Brasil Colônia'),
  ('CH', 'História', 'Brasil República'),
  ('CH', 'História', 'Antiguidade e Idade Média'),
  ('CH', 'História', 'Idade Moderna e Contemporânea'),
  ('CH', 'História', 'Povos indígenas, africanos e diversidade cultural'),
  ('CH', 'Geografia', 'Geografia física e questões ambientais'),
  ('CH', 'Geografia', 'Espaço agrário, indústria e economia'),
  ('CH', 'Geografia', 'Espaço urbano e população'),
  ('CH', 'Geografia', 'Geopolítica e cartografia'),
  ('CH', 'Filosofia', 'Filosofia antiga e medieval'),
  ('CH', 'Filosofia', 'Filosofia moderna e contemporânea'),
  ('CH', 'Sociologia', 'Cultura, identidade e movimentos sociais'),
  ('CH', 'Sociologia', 'Cidadania, Estado e direitos'),
  ('CH', 'Sociologia', 'Tecnologia, mídia e sociedade'),
  ('CN', 'Física', 'Mecânica: movimento e forças'),
  ('CN', 'Física', 'Energia, trabalho e potência'),
  ('CN', 'Física', 'Eletricidade e magnetismo'),
  ('CN', 'Física', 'Ondas, óptica e radiação'),
  ('CN', 'Química', 'Modelos atômicos e tabela periódica'),
  ('CN', 'Química', 'Transformações e reações químicas'),
  ('CN', 'Química', 'Materiais, ligações e propriedades'),
  ('CN', 'Química', 'Soluções, ácidos, bases e sais'),
  ('CN', 'Química', 'Oxirredução, eletroquímica e termoquímica'),
  ('CN', 'Química', 'Cinética e equilíbrio químico'),
  ('CN', 'Química', 'Química orgânica'),
  ('CN', 'Biologia', 'Citologia e bioquímica'),
  ('CN', 'Biologia', 'Genética e biotecnologia'),
  ('CN', 'Biologia', 'Ecologia e meio ambiente'),
  ('CN', 'Biologia', 'Fisiologia humana e animal'),
  ('CN', 'Biologia', 'Botânica e diversidade dos seres vivos'),
  ('CN', 'Biologia', 'Saúde e doenças'),
  ('MT', 'Matemática', 'Aritmética e conjuntos numéricos'),
  ('MT', 'Matemática', 'Razão, proporção e regra de três'),
  ('MT', 'Matemática', 'Porcentagem e matemática financeira'),
  ('MT', 'Matemática', 'Sequências e progressões'),
  ('MT', 'Matemática', 'Grandezas, medidas e escalas'),
  ('MT', 'Matemática', 'Geometria plana'),
  ('MT', 'Matemática', 'Geometria espacial'),
  ('MT', 'Matemática', 'Geometria analítica'),
  ('MT', 'Matemática', 'Funções'),
  ('MT', 'Matemática', 'Equações e inequações'),
  ('MT', 'Matemática', 'Estatística'),
  ('MT', 'Matemática', 'Probabilidade'),
  ('MT', 'Matemática', 'Leitura de gráficos e tabelas')
) AS v(area, disciplina, nome)
JOIN area a ON a.sigla = v.area
JOIN disciplina d ON d.area_id = a.id AND d.nome = v.disciplina
ON CONFLICT DO NOTHING;

-- Escala da TRI por área: nota = intercepto + inclinação × θ
-- (calibrada contra as notas oficiais de participantes dos microdados)
INSERT INTO escala_tri (area_id, ano, intercepto, inclinacao, calibracao_participantes, calibracao_rmse, calibracao_erro_maximo)
SELECT a.id, v.ano, v.intercepto, v.inclinacao, v.participantes, v.rmse, v.erro_maximo
FROM (VALUES
  ('LC', 2018, 499.9777, 108.0857, 3000, 0.0292, 0.0503),
  ('CH', 2018, 501.4889, 112.3105, 3000, 0.029, 0.0509),
  ('MT', 2018, 500.0207, 129.6461, 3000, 0.0289, 0.0507)
) AS v(area, ano, intercepto, inclinacao, participantes, rmse, erro_maximo)
JOIN area a ON a.sigla = v.area
ON CONFLICT DO NOTHING;

-- Questões (180)
INSERT INTO questao (area_id, disciplina_id, conteudo_id, habilidade_id, ano, numero, dia, lingua_estrangeira,
                     codigo_item_inep, enunciado, gabarito, tri_a, tri_b, tri_c, motivo_exclusao_tri, metodo_classificacao)
SELECT a.id, d.id, c.id, h.id, v.ano, v.numero, v.dia, v.lingua,
       v.codigo_item, v.enunciado, v.gabarito, v.tri_a, v.tri_b, v.tri_c, v.motivo, v.metodo
FROM (VALUES
  -- Questão 1 (espanhol) · LC · Espanhol · Interpretação de texto em língua espanhola · H5
  (2018, 1, 1, 'espanhol', 'LC', 'Espanhol', 'Interpretação de texto em língua espanhola', 5, 84836, 'El día en que lo iban a matar, Santiago Nasar se levantó a las 5:30 de la mañana para esperar el buque en que llegaba el obispo. Había soñado que atravesaba un bosque de higuerones donde caía una llovizna tierna, y por un instante fue feliz en el sueño, pero al despertar se sintió por completo salpicado de cagada de pájaros. “Siempre soñaba con árboles”, me dijo Plácida Linero, su madre, evocando 27 años después los pormenores de aquel lunes ingrato. “La semana anterior había soñado que iba solo en un avión de papel de estaño que volaba sin tropezar por entre los almendros”, me dijo. Tenía una reputación muy bien ganada de intérprete certera de los sueños ajenos, siempre que se los contaran en ayunas, pero no había advertido ningún augurio aciago en esos dos sueños de su hijo, ni en los otros sueños con árboles que él le había contado en las mañanas que precedieron a su muerte.

MARQUEZ, G. G. **Crónica de una muerte anunciada.** Disponível em: http://biblio3.url.edu.gt. Acesso em: 2 jan. 2015.

Na introdução do romance, o narrador resgata lembranças de Plácida Linero relacionadas a seu filho Santiago Nasar. Nessa introdução, o uso da expressão augurio aciago remete ao(à)', 'B', 1.76657, 1.0366, 0.213, NULL, 'habilidade'),
  -- Questão 2 (espanhol) · LC · Espanhol · Interpretação de texto em língua espanhola · H5
  (2018, 2, 1, 'espanhol', 'LC', 'Espanhol', 'Interpretação de texto em língua espanhola', 5, 88480, 'Revolución en la arquitectura china  
_Levantar rascacielos en 19 días_

Un rascacielos de 57 pisos no llama la atención en la China del siglo XXI. Salvo que se haya construido en 19 días, claro. Y eso es precisamente lo que ha  conseguido Broad Sustainable Building (BSB), una empresa dedicada a la fabricación de purificadores de aire y de equipos de aire acondicionado para grandes infraestructuras que ahora se ha empeñado en liderar una revolución con su propio modelo de arquitectura modular prefabricada. Como subraya su presidente, Zhang Yue, es una fórmula económica, ecológica segura, y limpia. Ese último término, además, lo utiliza tanto para referirse al polvo que se produce en la construcción como a los gruesos sobres que suelen circular por debajo de las mesas en adjudicaciones y permisos varios. “Quiero que nuestros edificios alumbren una nueva era en la arquitectura, y que se conviertan en  
símbolo de la lucha contra la contaminación y el cambio climático, que es la mayor amenaza a la que se enfrenta la humanidad”, sentencia.  
“Es como montar un Lego. Apenas hay subcontratación, lo cual ayuda a mantener un costo bajo y un control de calidad estricto, y nos permite eliminar  
también la corrupción inherente al sector”, explica la vicepresidenta de BSB y responsable del mercado internacional, Jiang Yan.

Disponível em: http://tecnologia.elpais.com. Acesso em: 23 jun. 2015 (adaptado).

No texto, alguns dos benefícios de se utilizar estruturas pré-moldadas na construção de altos edifícios estão expressos por meio da palavra limpia. Essa expressão indica que, além de produzir menos resíduos, o uso desse tipo de estrutura', 'B', 1.16779, 1.53947, 0.11223, NULL, 'habilidade'),
  -- Questão 3 (espanhol) · LC · Espanhol · Interpretação de texto em língua espanhola · H5
  (2018, 3, 1, 'espanhol', 'LC', 'Espanhol', 'Interpretação de texto em língua espanhola', 5, 32893, '**¿Qué es la X Solidaria?**

La X _Solidaria_ es una equis que ayuda a las personas más vulnerables. Podrás marcarla cuando hagas la declaración de la renta. Es la casilla que se denomina  
“Fines Sociales”. Nosotros preferimos llamarla X _Solidaria_:

*   porque al marcada haces que se destine un 0,7 de tus impuestos a programas sociales que realizan las ONG.
*   porque se benefician los colectivos más desfavorecidos, sin ningún coste económico para ti.
*   porque NO marcarla es tomar una actitud pasiva, y dejar que sea el Estado quien decida el destino de esa parte de tus impuestos.
*   porque marcándola te conviertes en contribuyente activo solidario.

Disponível em: http://xsolidaria.org. Acesso em: 20 fev. 2012 (adaptado).

As ações solidárias contribuem para o enfrentamento de problemas sociais. No texto, a ação solidária ocorre quando o contribuinte', 'C', 2.59894, 0.65173, 0.18129, NULL, 'habilidade'),
  -- Questão 4 (espanhol) · LC · Espanhol · Interpretação de texto em língua espanhola · H6
  (2018, 4, 1, 'espanhol', 'LC', 'Espanhol', 'Interpretação de texto em língua espanhola', 6, 55925, '**¿Cómo gestionar la diversidad lingüística en el aula?**

El aprendizaje de idiomas es una de las demandas de la sociedad en la escuela: los alumnos tienen que finalizar la escolarización con un buen conocimiento, por lo menos, de las tres lenguas curriculares: catalán, castellano e inglés (o francés, portugués…).  
La metodología que promueve el aprendizaje integrado de idiomas en la escuela tiene en cuenta las relaciones entre las diferentes lenguas: la mejor enseñanza de una lengua incide en la mejora de todas las demás. Se trata de educar en y para la diversidad lingüística y cultural.  
Por eso, la V Jornada de Buenas Prácticas de Gestión del Multilingüismo, que se celebrará en Barcelona, debatirá sobre la gestión del multilingüismo en el aula. El objetivo es difundir propuestas para el aprendizaje integrado de idiomas y presentar experiencias prácticas de gestión de la diversidad lingüística presente en las aulas.

Disponível em: www10.gencat.cat. Acesso em: 15 set. 2010 (adaptado).

Na região da Catalunha, Espanha, convivem duas línguas oficiais: o catalão e o espanhol. Além dessas, ensinam-se outras línguas nas escolas. De acordo com o texto, para administrar a variedade linguística nas aulas, é necessário', 'D', 1.80017, 0.8021, 0.20292, NULL, 'habilidade'),
  -- Questão 5 (espanhol) · LC · Espanhol · Interpretação de texto em língua espanhola · H7
  (2018, 5, 1, 'espanhol', 'LC', 'Espanhol', 'Interpretação de texto em língua espanhola', 7, 59531, '**Mayo**  
**15**  
_Que mañana no sea otro nombre de hoy_

_En el año 2011, miles de jóvenes, despojados de sus casas y de sus empleos, ocuparon las plazas y las calles de varias ciudades de España._  
_Y la indignación se difundió. La buena salud resultó más contagiosa que las pestes, y las voces de los indignados atravesaron las fronteras dibujadas en los_ _mapas. Así resonaron en el mundo:_  
_Nos dijeron “¡a la puta calle!”, y aquí estamos._  
_Apaga la tele y enciende la calle._  
_La llaman crisis, pero es estafa._  
_No falta dinero: sobran ladrones._  
_Los mercados gobiernan. Yo no los voté._  
_Ellos toman decisiones por nosotros, sin nosotros._  
_Se alquila esclavo económico._  
_Estoy buscando mis derechos. ¿Alguien los ha visto?_  
_Si no nos dejan soñar, no los dejaremos dormir_

GALEANO, E. **Los hijos de los dias.** Buenos Aires: Siglo Veintiuno, 2012.

Ao elencar algumas frases proferidas durante protestos na Espanha, o enunciador transcreve, de forma direta, as
reivindicações dos manifestantes para', 'B', 1.17987, 0.18899, 0.05644, NULL, 'habilidade'),
  -- Questão 6 · LC · Língua Portuguesa · Texto argumentativo e intencionalidade · H24
  (2018, 6, 1, NULL, 'LC', 'Língua Portuguesa', 'Texto argumentativo e intencionalidade', 24, 111829, '“A Declaração Universal dos Direitos Humanos está completando 70 anos em tempos de desafios crescentes, quando o ódio, a discriminação e a violência permanecem vivos”, disse a diretora-geral da Organização das Nações Unidas para a Educação, a Ciência e a Cultura (Unesco), Audrey Azoulay.  
“Ao final da Segunda Guerra Mundial, a humanidade inteira resolveu promover a dignidade humana em todos os lugares e para sempre. Nesse espírito, as Nações Unidas adotaram a Declaração Universal dos Direitos Humanos como um padrão comum de conquistas para todos os povos e todas as nações”, disse Audrey.  
“Centenas de milhões de mulheres e homens são destituídos e privados de condições básicas de subsistência e de oportunidades. Movimentos populacionais forçados geram violações aos direitos em uma escala sem precedentes. A Agenda 2030 para o Desenvolvimento Sustentável promete não deixar ninguém para trás – e os direitos humanos devem ser o alicerce para todo o progresso.”  
Segundo ela, esse processo precisa começar o quanto antes nas carteiras das escolas. Diante disso, a Unesco lidera a educação em direitos humanos para  
assegurar que todas as meninas e meninos saibam seus direitos e os direitos dos outros.

Disponível em: https://nacoesunidas.org. Acesso em: 3 abr. 2018 (adaptado).

Defendendo a ideia de que “os direitos humanos devem ser o alicerce para todo o progresso”, a diretora-geral da Unesco aponta, como estratégia para atingir esse fim, a', 'C', 2.81419, 0.69753, 0.11358, NULL, 'habilidade'),
  -- Questão 7 · LC · Língua Portuguesa · Variação linguística e norma-padrão · H25
  (2018, 7, 1, NULL, 'LC', 'Língua Portuguesa', 'Variação linguística e norma-padrão', 25, 111931, '![](/midia/enem/2018/q007/7bcf9917-4bb9-4438-ba33-4ae59c970478.webp)

Disponível em: www.facebook.com/minsaude. Acesso em: 14 fev. 2018 (adaptado).

A utilização de determinadas variedades linguísticas em campanhas educativas tem a função de atingir o público-alvo de forma mais direta e eficaz. No caso desse texto, identifica-se essa estratégia pelo(a)', 'E', 1.63036, 0.93887, 0.07536, NULL, 'habilidade'),
  -- Questão 8 · LC · Língua Portuguesa · Variação linguística e norma-padrão · H26
  (2018, 8, 1, NULL, 'LC', 'Língua Portuguesa', 'Variação linguística e norma-padrão', 26, 97995, '— Famigerado? \[…\]  
— Famigerado é “inóxio”, é “célebre”, “notório”, “notável”…  
— Vosmecê mal não veja em minha grossaria no não entender. Mais me diga: é desaforado? É caçoável? É de arrenegar? Farsância? Nome de ofensa?  
— Vilta nenhuma, nenhum doesto. São expressões neutras, de outros usos…  
— Pois… e o que é que é, em fala de pobre, linguagem de em dia de semana?  
— Famigerado? Bem. É: “importante”, que merece louvor, respeito…

ROSA, G. Famigerado. In: Primeiras estórias. Rio de Janeiro: Nova Fronteira, 2001.

Nesse texto, a associação de vocábulos da língua portuguesa a determinados dias da semana remete ao', 'C', 2.35786, 1.11397, 0.23434, NULL, 'habilidade'),
  -- Questão 9 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H28
  (2018, 9, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 28, 112051, 'Na sociologia e na literatura, o brasileiro foi por vezes tratado como cordial e hospitaleiro, mas não é isso o que acontece nas redes sociais: a democracia  
racial apregoada por Gilberto Freyre passa ao largo do que acontece diariamente nas comunidades virtuais do país. Levantamento inédito realizado pelo projeto _Comunica que Muda_ \[…\] mostra em números a intolerância do internauta tupiniquim. Entre abril e junho, um algoritmo vasculhou plataformas \[…\] atrás de mensagens e textos sobre temas sensíveis, como racismo, posicionamento político e homofobia. Foram identificadas 393 284 menções, sendo 84% delas com abordagem negativa, de exposição do preconceito e da discriminação.

Disponível em: https://oglobo.globo.com. Acesso em: 6 dez. 2017 (adaptado).

Ao abordar a postura do internauta brasileiro mapeada por meio de uma pesquisa em plataformas virtuais, o texto', 'B', 3.71981, 0.70995, 0.19426, NULL, 'habilidade'),
  -- Questão 10 · LC · Literatura · Texto literário e contexto de produção · H17
  (2018, 10, 1, NULL, 'LC', 'Literatura', 'Texto literário e contexto de produção', 17, 97968, '**Quebranto**

às vezes sou o policial que me suspeito  
me peço documentos  
e mesmo de posse deles  
me prendo e me dou porrada  
às vezes sou o porteiro  
não me deixando entrar em mim mesmo  
a não ser  
pela porta de serviço  
\[…\]  
às vezes faço questão de não me ver  
e entupido com a visão deles  
sinto-me a miséria concebida como um eterno  
começo  
fecho-me o cerco  
sendo o gesto que me nego  
a pinga que me bebo e me embebedo  
o dedo que me aponto  
e denuncio  
o ponto em que me entrego.  
às vezes!…

CUTI. Negroesia. Belo Horizonte: Mazza, 2007 (fragmento).

Na literatura de temática negra produzida no Brasil, é recorrente a presença de elementos que traduzem experiências históricas de preconceito e violência. No poema, essa vivência revela que o eu lírico', 'A', 0.83826, 1.29183, 0.02232, NULL, 'habilidade'),
  -- Questão 11 · LC · Artes · Produção e recepção de textos artísticos · H12
  (2018, 11, 1, NULL, 'LC', 'Artes', 'Produção e recepção de textos artísticos', 12, 112018, '**TEXTO I**

![](/midia/enem/2018/q011/4f312a5c-9d4c-40f2-9639-40992b6139fd.webp)

ALMEIDA, H. Dentro de mim, 2000. Fotografia p/b. 132 cm x 88 cm. Faculdade de Belas-Artes da Universidade de Lisboa.

**TEXTO II**

A _body art_ põe o corpo tão em evidência e o submete a experimentações tão variadas, que sua influência estende-se aos dias de hoje. Se na arte atual as possibilidades de investigação do corpo parecem ilimitadas – pode-se escolher entre representar, apresentar, ou ainda apenas evocar o corpo – isso ocorre graças ao legado dos artistas pioneiros.

SILVA, P R. Corpo na arte, body art, body modification: fronteiras. II Encontro de História da Arte: IFCH-Unicamp, 2006 (adaptado).

Nos textos, a concepção de body art está relacionada à intenção de', 'B', 1.44002, 0.28212, 0.01065, NULL, 'habilidade'),
  -- Questão 12 · LC · Língua Portuguesa · Gêneros textuais e funções da linguagem · H19
  (2018, 12, 1, NULL, 'LC', 'Língua Portuguesa', 'Gêneros textuais e funções da linguagem', 19, 78076, 'Deficientes visuais já podem ir a algumas salas de cinema e teatros para curtir, em maior intensidade, as atrações em cartaz. Quem ajuda na tarefa é o aplicativo Whatscine, recém-chegado ao Brasil e disponível para os sistemas operacionais iOS (Apple) ou Android (Google). Ao ser conectado à rede wi-fí de cinemas e teatros, o app sincroniza um áudio que descreve o que ocorre na tela  
ou no palco com o espetáculo em andamento: o usuário, então, pode ouvir a narração em seu celular.  
O programa foi desenvolvido por pesquisadores da Universidade Carlos III, em Madri. “Na Espanha, 200 salas de cinema já oferecem o recurso e flimes de grandes estúdios já são exibidos com o recurso do Whatscine!”, diz o brasileiro Luis Mauch, que trouxe a tecnologia para o país. “No Brasil, já fechamos parceria com a São Paulo Companhia de Dança para adaptar os espetáculos deles! Isso já é um avanço. Concorda?”

Disponível em: http://veja.abril.com.br. Acesso em: 25jun. 2014 (adaptado).

Por ser múltipla e apresentar peculiaridades de acordo com a intenção do emissor, a linguagem apresenta funções diferentes. Nesse fragmento, predomina a função referencial da linguagem, porque há a presença de elementos que', 'D', 2.83439, 1.00477, 0.20723, NULL, 'habilidade'),
  -- Questão 13 · LC · Educação Física · Práticas corporais e cultura corporal · H10
  (2018, 13, 1, NULL, 'LC', 'Educação Física', 'Práticas corporais e cultura corporal', 10, 9065, '**TEXTO I** 

![](/midia/enem/2018/q013/daed3973-7c5a-480b-b87a-a8891cad80aa.webp)

Disponível em: http://revistaiiqb.usac.edu.gt. Acesso em: 25 abr. 2018 (adaptado).

**TEXTO II**  
Imaginemos um cidadão, residente na periferia de um grande centro urbano, que diariamente acorda às 5h para trabalhar, enfrenta em média 2 horas de transporte público, em geral lotado, para chegar às 8h ao trabalho.  
Termina o expediente às 17h e chega em casa às 19h para, aí sim, cuidar dos afazeres domésticos, dos filhos etc. Como dizer a essa pessoa que ela deve praticar exercícios, pois é importante para sua saúde? Como ela irá entender a mensagem da importância do exercício físico? A probabilidade de essa pessoa praticar exercícios regularmente é significativamente menor que a de pessoas da classe média/alta que vivem outra realidade. Nesse caso, a abordagem individual do problema tende a fazer com que a pessoa se sinta impotente em não conseguir praticar exercícios e, consequentemente, culpada pelo fato de ser ou estar sedentária.

FERREIRA, M. S. Aptidão física e saúde na educação física escolar: ampliando o enfoque. RBCE, n. 2,jan. 2001 (adaptado).

O segundo texto, que propõe uma reflexão sobre o primeiro acerca do impacto de mudanças no estilo de vida na saúde, apresenta uma visão', 'B', 3.04421, 0.45016, 0.10913, NULL, 'habilidade'),
  -- Questão 14 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H3
  (2018, 14, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 3, 111896, 'No tradicional concurso de miss, as candidatas apresentaram dados de feminicídio, abuso sexual e estupro no país.  
No lugar das medidas de altura, peso, busto, cintura e quadril, dados da violência contra as mulheres no Peru. Foi assim que as 23 candidatas ao Miss Peru 2017 protestaram contra os altos índices de feminicídio e abuso sexual no país no tradicional desflie em trajes de banho.  
O tom político, porém, marcou a atração desde o começo: logo no início, quando as peruanas se apresentaram, uma a uma, denunciaram os abusos morais e físicos, a exploração sexual, o assédio, entre outros crimes contra as mulheres.

Disponível em: www.cartacapital.com.br. Acesso em: 29 nov. 2017.

Quanto à materialização da linguagem, a apresentação de dados relativos à violência contra a mulher', 'E', 1.84593, 2.0971, 0.06234, NULL, 'habilidade'),
  -- Questão 15 · LC · Literatura · Texto literário e contexto de produção · H16
  (2018, 15, 1, NULL, 'LC', 'Literatura', 'Texto literário e contexto de produção', 16, 24528, '**Dia 20/10**

É preciso não beber mais. Não é preciso sentir vontade de beber e não beber: é preciso não sentir vontade de beber. É preciso não dar de comer aos urubus. É preciso fechar para balanço e reabrir. É preciso não dar de comer aos urubus. Nem esperanças aos urubus. É preciso sacudir a poeira. É preciso poder beber sem se oferecer em holocausto. É preciso. É preciso não morrer por enquanto. É preciso sobreviver para verificar. Não pensar mais na solidão de Rogério, e deixá-lo. É preciso não dar de comer aos urubus. É preciso enquanto é tempo não morrer na via pública.

TORQUATO NETO. In: MENDONÇA, J. (Org.) **Poesia (im)popular brasileira.**  
São Bernardo do Campo: Lamparina Luminosa, 2012.

O processo de construção do texto formata uma mensagem por ele dimensionada, uma vez que', 'D', 0.49981, 3.32746, 0.04951, NULL, 'habilidade'),
  -- Questão 16 · LC · Literatura · Texto literário e contexto de produção · H17
  (2018, 16, 1, NULL, 'LC', 'Literatura', 'Texto literário e contexto de produção', 17, 96758, 'Somente uns tufos secos de capim empedrados crescem na silenciosa baixada que se perde de vista. Somente uma árvore, grande e esgalhada mas com pouquíssimas folhas, abre-se em farrapos de sombra. Único ser nas cercanias, a mulher é magra, ossuda, seu rosto está lanhado de vento. Não se vê o cabelo, coberto por um pano desidratado. Mas seus olhos, a boca, a pele – tudo é de uma aridez sufocante. Ela está de pé. A seu lado está uma pedra. O sol explode.  
Ela estava de pé no fim do mundo. Como se andasse para aquela baixada largando para trás suas noções de si mesma. Não tem retratos na memória. Desapossada e despojada, não se abate em autoacusações e remorsos. Vive. Sua sombra somente é que lhe faz companhia. Sua sombra, que se derrama em traços grossos na areia, é que adoça como um gesto a claridade esquelética. A mulher esvaziada emudece, se dessangra, se cristaliza, se mineraliza. Já é quase de pedra como a pedra a seu lado. Mas os traços de sua sombra caminham e, tornando-se mais longos e finos, esticam-se para os farrapos de sombra da ossatura da árvore, com os quais se enlaçam.

FRÓES, L. Vertigens: obra reunida. Rio de Janeiro: Rocco, 1998

Na apresentação da paisagem e da personagem, o narrador estabelece uma correlação de sentidos em que esses elementos se entrelaçam. Nesse processo, a condição humana configura-se', 'A', 1.29262, 1.31726, 0.14007, NULL, 'habilidade'),
  -- Questão 17 · LC · Língua Portuguesa · Gêneros textuais e funções da linguagem · H18
  (2018, 17, 1, NULL, 'LC', 'Língua Portuguesa', 'Gêneros textuais e funções da linguagem', 18, 83517, 'Aconteceu mais de uma vez: ele me abandonou. Como todos os outros. O quinto. A gente já estava junto há mais de um ano. Parecia que dessa vez seria para sempre. Mas não: ele desapareceu de repente, sem deixar rastro. Quando me dei conta, fiquei horas ligando sem parar – mas só chamava, chamava, e ninguém atendia. E então fiz o que precisava ser feito: bloqueei a linha.  
A verdade é que nenhum telefone celular me suporta. Já tentei de todas as marcas e operadoras, apenas para descobrir que eles são todos iguais: na primeira oportunidade, dão no pé. Esse último aproveitou que eu estava distraído e não desceu do táxi junto comigo. Ou será que ele já tinha pulado do meu bolso no momento em que eu embarcava no táxi? Tomara que sim. Depois  
de fazer o que me fez, quero mais é que ele tenha ido parar na sarjeta. \[…\] Se ainda fossem embora do jeito que chegaram, tudo bem. \[…\] Mas já sei o que vou fazer. No caminho da loja de celulares, vou passar numa papelaria. Pensando bem, nenhuma das minhas agendinhas de papel jamais me abandonou.

FREIRE, R. Começar de novo. **O Estado de S. Paulo**, 24 nov. 2006

Nesse fragmento, a fim de atrair a atenção do leitor e de estabelecer um fio condutor de sentido, o autor utiliza-se de', 'C', 1.37901, 1.32756, 0.07485, NULL, 'habilidade'),
  -- Questão 18 · LC · Língua Portuguesa · Texto argumentativo e intencionalidade · H24
  (2018, 18, 1, NULL, 'LC', 'Língua Portuguesa', 'Texto argumentativo e intencionalidade', 24, 89331, '**Enquanto isso, nos bastidores do universo**

Você planeja passar um longo tempo em outro país, trabalhando e estudando, mas o universo está preparando a chegada de um amor daqueles de tirar o chão, um amor que fará você jogar fora seu atlas e criar raízes no quintal como se fosse uma figueira.  
Você treina para a maratona mais desafiadora de todas, mas não chegará com as duas pernas intactas na hora da largada, e a primeira perplexidade será esta: a experiência da frustração.  
O universo nunca entrega o que promete. Aliás, ele nunca prometeu nada, você é que escuta vozes.  
No dia em que você pensa que não tem nada a dizer para o analista, faz a revelação mais bombástica dos seus dois anos de terapia. O resultado de um  
exame de rotina coloca sua rotina de cabeça para baixo. Você não imaginava que iriam tantos amigos à sua festa, e tampouco imaginou que justo sua grande paixão não iria. Quando achou que estava bela, não arrasou corações. Quando saiu sem maquiagem e com uma camiseta puída, chamou a atenção. E assim seguem os dias à prova de planejamento e contrariando nossas vontades, pois, por mais que tenhamos ensaiado nossa fala e estejamos preparados para a melhor cena, nos bastidores do universo alguém troca nosso papel de última hora, tornando surpreendente a nossa vida.

MEDEIROS, M. **O Globo**, 21 jun. 2015.

Entre as estratégias argumentativas utilizadas para sustentar a tese apresentada nesse fragmento, destaca-se a recorrência de', 'D', 0.97846, 0.67628, 0.01231, NULL, 'habilidade'),
  -- Questão 19 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H4
  (2018, 19, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 4, 89487, '![](/midia/enem/2018/q019/e9e97833-6ef2-45a7-b0c7-d33310784f2c.webp)

BRANCO, A. Disponível em: www.oesquema.com.br. Acesso em: 30jun. 2015 (adaptado).

A internet proporcionou o surgimento de novos paradigmas sociais e impulsionou a modificação de outros já estabelecidos nas esferas da comunicação e da informação. A principal consequência criticada na tirinha sobre esse processo é a', 'D', 1.55831, 0.45003, 0.11333, NULL, 'habilidade'),
  -- Questão 20 · LC · Literatura · Texto literário e contexto de produção · H17
  (2018, 20, 1, NULL, 'LC', 'Literatura', 'Texto literário e contexto de produção', 17, 112076, 'Vó Clarissa deixou cair os talheres no prato, fazendo a porcelana estalar. Joaquim, meu primo, continuava com o queixo suspenso, batendo com o garfo nos lábios, esperando a resposta. Beatriz ecoou a palavra como pergunta, “o que é lésbica?”. Eu fiquei muda. Joaquim sabia sobre mim e me entregaria para a vó e, mais tarde, para toda a família. Senti um calor letal subir pelo meu pescoço e me doer atrás das orelhas. Previ a cena: vó, a senhora é lésbica? Porque a Joana é. A vergonha estava na minha cara e me denunciava antes mesmo da delação. Apertei os olhos e contraí o peito, esperando o tiro. \[…\]  
\[…\] Pensei na naturalidade com que Taís e eu levávamos a nossa história. Pensei na minha insegurança de contar isso à minha família, pensei em todos os colegas e professores que já sabiam, fechei os olhos e vi a boca da minha vó e a boca da tia Carolina se tocando, apesar de todos os impedimentos. Eu quis saber mais, eu quis saber tudo, mas não consegui perguntar.

POLESSO, N. B. Vó, a senhora é lésbica? **Amora**. Porto Alegre: Não Editora, 2015 (fragmento)

A situação narrada revela uma tensão fundamentada na perspectiva do', 'B', 0.95139, 4.35476, 0.25846, NULL, 'habilidade'),
  -- Questão 21 · LC · Língua Portuguesa · Variação linguística e norma-padrão · H27
  (2018, 21, 1, NULL, 'LC', 'Língua Portuguesa', 'Variação linguística e norma-padrão', 27, 112092, 'Ó Pátria amada,  
Idolatrada,  
Salve! Salve!  
Brasil, de amor eterno seja símbolo  
O lábaro que ostentas estrelado,  
E diga o verde-louro dessa flâmula  
— “Paz no futuro e glória no passado.”  
Mas, se ergues da justiça a clava forte,  
Verás que um filho teu não foge à luta,  
Nem teme, quem te adora, a própria morte.  
Terra adorada,  
Entre outras mil,  
És tu, Brasil,  
Ó Pátria amada!  
Dos filhos deste solo és mãe gentil,  
Pátria amada, Brasil!

**Hino Nacional do Brasil**. Letra: Joaquim Osório Duque Estrada.  
Música: Francisco Manuel da Silva (fragmento).

O uso da norma-padrão na letra do Hino Nacional do Brasil é justificado por tratar-se de um(a)', 'B', 2.40823, 1.41052, 0.06055, NULL, 'habilidade'),
  -- Questão 22 · LC · Língua Portuguesa · Gêneros textuais e funções da linguagem · H20
  (2018, 22, 1, NULL, 'LC', 'Língua Portuguesa', 'Gêneros textuais e funções da linguagem', 20, 111948, '![](/midia/enem/2018/q022/9fda69dd-562b-4b15-a5b2-1fa227a84fe7.webp)

SILVA, I.; SANTOS, M. E. P.; JUNG, N. M. **Domínios de Lingu@gem**, n.4, out.-dez. 2016 (adaptado).

A fotografia exibe a fachada de um supermercado em Foz do Iguaçu, cuja localização transfronteiriça é marcada tanto pelo limite com Argentina e Paraguai quanto pela presença de outros povos. Essa fachada revela o(a)', 'B', 1.43134, 0.04637, 0.08559, NULL, 'habilidade'),
  -- Questão 23 · LC · Literatura · Texto literário e contexto de produção · H15
  (2018, 23, 1, NULL, 'LC', 'Literatura', 'Texto literário e contexto de produção', 15, 24007, 'O trabalho não era penoso: colar rótulos, meter vidros em caixas, etiquetá-las, selá-las, envolvê-las em papel celofane, branco, verde, azul, conforme o produto, separá-las em dúzias… Era fastidioso. Para passar mais rapidamente as oito horas havia o remédio: conversar. Era proibido, mas quem ia atrás de proibições? O patrão vinha? Vinha o encarregado do serviço? Calavam o bico, aplicavam-se ao trabalho. Mal viravam as costas, voltavam a taramelar. As mãos não paravam, as línguas não paravam. Nessas conversas intermináveis, de linguagem solta e assuntos crus, Leniza se completou. Isabela, Afonsina, Idália, Jurete, Deolinda – foram mestras. O mundo acabou de se desvendar. Leniza perdeu o tom ingênuo que ainda podia ter. Ganhou um jogar de corpo que convida, um quebrar de olhos que promete tudo, à toa, gratuitamente. Modificou-se o timbre de sua voz. Ficou mais quente. A própria inteligência se transformou.  
Tornou-se mais aguda, mais trepidante

REBELO, M. **A estrela sobe**. Rio de Janeiro: José Olympio, 2009.

O romance, de 1939, traz à cena tipos e situações que espelham o Rio de Janeiro daquela década. No fragmento, o narrador delineia esse contexto centrado no', 'E', 0.94955, 0.78242, 0.01255, NULL, 'habilidade'),
  -- Questão 24 · LC · Língua Portuguesa · Gêneros textuais e funções da linguagem · H19
  (2018, 24, 1, NULL, 'LC', 'Língua Portuguesa', 'Gêneros textuais e funções da linguagem', 19, 111970, '**A imagem da negra e do negro em produtos de**  
**beleza e a estética do racismo**

**Resumo:** Este artigo tem por finalidade discutir a representação da população negra, especialmente da mulher negra, em imagens de produtos de beleza presentes em comércios do nordeste goiano. Evidencia-se que a presença de estereótipos negativos nessas imagens dissemina um imaginário racista apresentado sob a forma de uma estética racista que camufla a exclusão e normaliza a inferiorização sofrida pelos(as) negros(as) na sociedade brasileira. A análise do material imagético aponta a desvalorização estética do negro,  
especialmente da mulher negra, e a idealização da beleza e do branqueamento a serem alcançados por meio do uso dos produtos apresentados. O discurso midiático-publicitário dos produtos de beleza rememora e legitima a prática de uma ética racista construída e atuante no cotidiano. Frente a essa discussão, sugere-se que o trabalho antirracismo, feito nos diversos espaços sociais, considere o uso de estratégias para uma “descolonização estética” que empodere os sujeitos negros por meio de sua valorização estética e protagonismo na construção de uma ética da diversidade.

Palavras-chave: Estética, racismo, mídia, educação, diversidade.

SANT’ANA, J. A imagem da negra e do negro em produtos de beleza e a estética do racismo. Dossiê: trabalho e educação básica. **Margens Interdisciplinar**.  
Versão digital. Abaetetuba, n.16,jun. 2017 (adaptado).

O cumprimento da função referencial da linguagem é uma marca característica do gênero resumo de artigo acadêmico. Na estrutura desse texto, essa função é estabelecida pela', 'A', 3.00407, 0.86553, 0.12715, NULL, 'habilidade'),
  -- Questão 25 · LC · Artes · Produção e recepção de textos artísticos · H14
  (2018, 25, 1, NULL, 'LC', 'Artes', 'Produção e recepção de textos artísticos', 14, 23230, '![](/midia/enem/2018/q025/19eb3de3-07ba-4000-89ca-e2e07755b526.webp)

ROSA, R. **Grande sertão: veredas**: adaptação da obra de João Guimarães Rosa.  
São Paulo: Globo, 2014 (adaptado).

A imagem integra uma adaptação em quadrinhos da obra Grande sertão: veredas, de Guimarães Rosa. Na representação gráfica, a inter-relação de diferentes linguagens caracteriza-se por', 'D', 1.87571, 0.49827, 0.20467, NULL, 'habilidade'),
  -- Questão 26 · LC · Educação Física · Práticas corporais e cultura corporal · H11
  (2018, 26, 1, NULL, 'LC', 'Educação Física', 'Práticas corporais e cultura corporal', 11, 25943, 'Tanto os Jogos Olímpicos quanto os Paralímpicos são mais que uma corrida por recordes, medalhas e busca da excelência. Por trás deles está a filosofia do barão  
Pierre de Coubertin, fundador do Movimento Olímpico. Como educador, ele viu nos Jogos a oportunidade para que os povos desenvolvessem valores, que poderiam ser aplicados não somente ao esporte, mas à educação e à sociedade. Existem atualmente sete valores associados aos Jogos. Os valores olímpicos são: a amizade, a excelência e o respeito, enquanto os valores paralímpicos são: a determinação, a coragem, a igualdade e a inspiração.

MIRAGAYA, A. Valores para toda a vida. Disponível em: ww.esporteessencial.com.br. Acesso em: 9 ago. 2017 (adaptado).

No contexto das aulas de Educação Física escolar, os valores olímpicos e paralímpicos podem ser identificados
quando o colega', 'E', 1.27597, 1.82145, 0.16274, NULL, 'habilidade'),
  -- Questão 27 · LC · Língua Portuguesa · Texto argumentativo e intencionalidade · H23
  (2018, 27, 1, NULL, 'LC', 'Língua Portuguesa', 'Texto argumentativo e intencionalidade', 23, 68242, '**Mais _big_ do que bang**

A comunidade científica mundial recebeu, na semana passada, a confirmação oficial de uma descoberta sobre a qual se falava com enorme expectativa há alguns meses. Pesquisadores do Centro de Astrofísica Harvard-Smithsonian  
revelaram ter obtido a mais forte evidência até agora de que o universo em que vivemos começou mesmo pelo Big Bang, mas este não foi explosão, e sim uma súbita expansão de matéria e energia infinitas concentradas em um ponto microscópico que, sem muitas opções semânticas, os cientistas chamam de “singularidade”. Essa semente cósmica permanecia em estado latente e, sem que exista ainda uma explicação definitiva, começou a inchar rapidamente \[…\]. No intervalo de um piscar de olhos, por exemplo, seria possível, portanto, que ocorressem mais de 10 trilhões de Big Bangs.

ALLEGRETTI, F. **Veja**, 26 mar. 2014 (adaptado).

No título proposto para esse texto de divulgação científica, ao dissociar os elementos da expressão Big Bang, a autora revela a intenção de', 'C', 1.65664, 0.36753, 0.01477, NULL, 'habilidade'),
  -- Questão 28 · LC · Língua Portuguesa · Texto argumentativo e intencionalidade · H21
  (2018, 28, 1, NULL, 'LC', 'Língua Portuguesa', 'Texto argumentativo e intencionalidade', 21, 112143, '![](/midia/enem/2018/q028/63a801c5-ebb7-4094-8bac-6c625e98f18d.webp)

Disponível em: www.separeolixo.gov.br. Acesso em: 4 dez. 2017 (adaptado).

Nessa campanha, a principal estratégia para convencer o leitor a fazer a reciclagem do lixo é a utilização da linguagem não verbal como argumento para', 'A', 1.81453, 0.5888, 0.31442, NULL, 'habilidade'),
  -- Questão 29 · LC · Artes · Produção e recepção de textos artísticos · H12
  (2018, 29, 1, NULL, 'LC', 'Artes', 'Produção e recepção de textos artísticos', 12, 23744, '**TEXTO I**

Também chamados impressões ou imagens fotogramáticas \[…\], os fotogramas são, numa definição genérica, imagens realizadas sem a utilização da câmera fotográfica, por contato direto de um objeto ou material com uma superfície fotossensível exposta a uma fonte de luz. Essa técnica, que nasceu junto com a fotografia e serviu de modelo a muitas discussões sobre a ontologia da imagem fotográfica, foi profundamente transformada pelos artistas da vanguarda, nas primeiras décadas do século XX. Representou mesmo, ao lado das colagens, fotomontagens e outros procedimentos técnicos, a incorporação definitiva da fotografa à arte moderna e seu distanciamento da representação figurativa.

COLUCCI, M. B. Impressões fotogramáticas e vanguardas: as experiências de Man Ray. **Studium**, n. 2, 2000.

**TEXTO II**

![](/midia/enem/2018/q029/1490a98f-8f1e-4e70-a23d-71f3773930b8.webp)

Disponível em: www.moma.org. Acesso em: 18 abr. 2018 (adaptado)

No fotograma de Man Ray, o “distanciamento da representação figurativa” a que se refere o Texto I manifesta-se na', 'C', 2.84638, 1.69334, 0.09954, NULL, 'habilidade'),
  -- Questão 30 · LC · Literatura · Texto literário e contexto de produção · H16
  (2018, 30, 1, NULL, 'LC', 'Literatura', 'Texto literário e contexto de produção', 16, 6818, 'Eu sobrevivi do nada, do nada  
Eu não existia  
Não tinha uma existência  
Não tinha uma matéria  
Comecei existir com quinhentos milhões  
e quinhentos mil anos  
Logo de uma vez, já velha  
Eu não nasci criança, nasci já velha  
Depois é que eu virei criança  
E agora continuei velha  
Me transformei novamente numa velha  
Voltei ao que eu era, uma velha

PATROCÍNIO, S. In: MOSÉ, V. (Org ). **Reino dos bichos e dos animais é meu nome**. Rio de Janeiro: Azougue, 2009

Nesse poema de Stela do Patrocínio, a singularidade da expressão lírica manifesta-se na', 'E', 2.21619, 1.06685, 0.08843, NULL, 'habilidade'),
  -- Questão 31 · LC · Educação Física · Práticas corporais e cultura corporal · H9
  (2018, 31, 1, NULL, 'LC', 'Educação Física', 'Práticas corporais e cultura corporal', 9, 112066, 'A história do futebol é uma triste viagem do prazer ao dever. \[…\] O jogo se transformou em espetáculo, com poucos protagonistas e muitos espectadores, futebol para olhar, e o espetáculo se transformou num dos negócios mais lucrativos do mundo, que não é organizado para ser jogado, mas para impedir que se jogue. A tecnocracia do esporte profissional foi impondo um futebol de pura velocidade e muita força, que renuncia ã alegria, atrofia a fantasia e proíbe a ousadia. Por sorte ainda aparece nos campos, \[…\] algum atrevido que sai do roteiro e comete o disparate de driblar o time adversário inteirinho, além do juiz e do público das arquibancadas, pelo puro prazer do corpo que se lança na proibida aventura da liberdade.

GALEANO, E. **Futebol ao sol e à sombra**. Porto Alegre: L&PM Pockets, 1995 (adaptado).

O texto indica que as mudanças nas práticas corporais, especificamente no futebol,', 'D', 3.9313, 0.57499, 0.12299, NULL, 'habilidade'),
  -- Questão 32 · LC · Artes · Produção e recepção de textos artísticos · H14
  (2018, 32, 1, NULL, 'LC', 'Artes', 'Produção e recepção de textos artísticos', 14, 23615, '![](/midia/enem/2018/q032/b0d35f71-1f3d-48f2-a2d1-cafb796ce307.webp)

Fotografia: LUCAS HALLEL. Disponível em: www.fiickr.com. Acesso em: 16 abr. 2018 (adaptado)

O grupo O Teatro Mágico apresenta composições autorais que têm referências estéticas do rock, do pop e da música folclórica brasileira. A originalidade dos seus shows tem relação com a ópera europeia do século XIX a partir da', 'B', 0.93968, 0.71348, 0.01825, NULL, 'habilidade'),
  -- Questão 33 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H1
  (2018, 33, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 1, 76800, 'A trajetória de Liesel Meminger é contada por uma narradora mórbida, surpreendentemente simpática. Ao perceber que a pequena ladra de livros lhe escapa, a Morte afeiçoa-se à menina e rastreia suas pegadas de 1939 a 1943. Traços de uma sobrevivente: a mãe comunista, perseguida pelo nazismo, envia Liesel e o irmão para o subúrbio pobre de uma cidade alemã, onde um casal se dispõe a adotá-los por dinheiro. O garoto morre no trajeto e é enterrado por um coveiro que deixa cair um livro na neve. É o primeiro de uma série que a menina vai surrupiar ao longo dos anos. O único vínculo  
com a família é esta obra, que ela ainda não sabe ler. A vida ao redor é a pseudorrealidade criada em torno do culto a Hitler na Segunda Guerra. Ela assiste à eufórica celebração do aniversário do Führer pela vizinhança. A Morte, perplexa diante da violência humana, dá um tom leve e divertido à narrativa deste duro confronto entre a infância perdida e a crueldade do mundo adulto, um sucesso absoluto – e raro – de crítica e público.

Disponível em: www.odevoradordelivros.com. Acesso em: 24jun. 2014

Os gêneros textuais podem ser caracterizados, dentre outros fatores, por seus objetivos. Esse fragmento é um(a)', 'E', 2.41183, 1.42846, 0.15898, NULL, 'habilidade'),
  -- Questão 34 · LC · Artes · Produção e recepção de textos artísticos · H14
  (2018, 34, 1, NULL, 'LC', 'Artes', 'Produção e recepção de textos artísticos', 14, 112150, '**TEXTO I** 

![](/midia/enem/2018/q034/130be5aa-d690-4cab-8638-157201849604.webp)

Disponível em: www.normagrimberg.com.br. Acesso em: 13 dez. 2017.

**TEXTO II**

![](/midia/enem/2018/q034/4d43079a-6004-4294-8b08-8cf432e941f1.webp)

Disponível em: www.museunacional.ufrj.br. Acesso em: 11 dez. 2017

As duas imagens são produções que têm a cerâmica como matéria-prima. A obra Estrutura vertical dupla se distingue da urna funerária marajoara ao', 'B', 1.95328, 1.6945, 0.18002, NULL, 'habilidade'),
  -- Questão 35 · LC · Literatura · Texto literário e contexto de produção · H17
  (2018, 35, 1, NULL, 'LC', 'Literatura', 'Texto literário e contexto de produção', 17, 112101, 'o que será que ela quer  
essa mulher de vermelho  
alguma coisa ela quer  
pra ter posto esse vestido  
não pode ser apenas  
uma escolha casual  
podia ser um amarelo  
verde ou talvez azul  
mas ela escolheu vermelho  
ela sabe o que ela quer  
e ela escolheu vestido  
e ela é uma mulher  
então com base nesses fatos  
eu já posso afirmar  
que conheço o seu desejo  
caro watson, elementar:  
o que ela quer sou euzinho  
sou euzinho o que ela quer  
só pode ser euzinho  
o que mais podia ser

FREITAS, A. **Um útero é do tamanho de um punho**. São Paulo: Cosac Naify, 2013.

No processo de elaboração do poema, a autora confere ao eu lírico uma identidade que aqui representa a', 'A', 1.21324, 2.30266, 0.14615, NULL, 'habilidade'),
  -- Questão 36 · LC · Língua Portuguesa · Texto argumentativo e intencionalidade · H22
  (2018, 36, 1, NULL, 'LC', 'Língua Portuguesa', 'Texto argumentativo e intencionalidade', 22, 82889, 'O rio que fazia uma volta atrás de nossa casa era a imagem de um vidro mole que fazia uma volta atrás de casa.  
Passou um homem e disse: Essa volta que o rio faz por trás de sua casa se chama enseada. Não era mais a imagem de uma cobra de vidro que fazia uma volta atrás de casa.  
Era uma enseada.  
Acho que o nome empobreceu a imagem.

BARROS, M. **O** **livro das ignorãças**. Rio de Janeiro: Best Seller, 2008.

O sujeito poético questiona o uso do vocábulo “enseada” porque a', 'B', 3.9794, 0.59122, 0.20812, NULL, 'habilidade'),
  -- Questão 37 · LC · Língua Portuguesa · Texto argumentativo e intencionalidade · H21
  (2018, 37, 1, NULL, 'LC', 'Língua Portuguesa', 'Texto argumentativo e intencionalidade', 21, 112113, '**“Acuenda o Pajubá”: conheça o “dialeto secreto”**  
**utilizado por gays e travestis**

_Com origem no iorubá, linguagem foi adotada por_  
_travestis e ganhou a comunidade_

“Nhaí, amapô! Não faça a loka e pague meu acué, deixe de equê se não eu puxo teu picumã!” Entendeu as palavras dessa frase? Se sim, é porque você manja alguma coisa de pajubá, o “dialeto secreto” dos gays e travestis.  
Adepto do uso das expressões, mesmo nos ambientes mais formais, um advogado afirma: “É claro que eu não vou falar durante uma audiência ou numa reunião, mas na firma, com meus colegas de trabalho, eu falo de ‘acué’ o tempo inteiro”, brinca. “A gente tem que ter cuidado de falar outras palavras porque hoje o pessoal já entende, né? Tá na internet, tem até dicionário…”,  comenta.  
O dicionário a que ele se refere é o _Aurélia_, a dicionária da Ungua afíada, lançado no ano de 2006 e escrito pelo jornalista Angelo Vip e por Fred Libi. Na obra, há mais de 1 300 verbetes revelando o significado das palavras do pajubá.  
Não se sabe ao certo quando essa linguagem surgiu, mas sabe-se que há  claramente uma relação entre o pajubá e a cultura africana, numa costura iniciada ainda na época do Brasil colonial.

Disponível em: www.midiamax.com.br. Acesso em: 4 abr. 2017 (adaptado)

Da perspectiva do usuário, o pajubá ganha status de dialeto, caracterizando-se como elemento de patrimônio linguístico, especialmente por', 'C', 1.69328, 1.27469, 0.05119, NULL, 'habilidade'),
  -- Questão 38 · LC · Língua Portuguesa · Gêneros textuais e funções da linguagem · H18
  (2018, 38, 1, NULL, 'LC', 'Língua Portuguesa', 'Gêneros textuais e funções da linguagem', 18, 64063, 'Certa vez minha mãe surrou-me com uma corda nodosa que me pintou as costas de manchas sangrentas. Moído, virando a cabeça com dificuldade, eu distinguia nas costelas grandes lanhos vermelhos. Deitaram-me, enrolaram-me em panos molhados com água de sal – e houve uma discussão na família. Minha avó, que nos visitava, condenou o procedimento da filha e esta afligiu-se. Irritada,  ferira-me ã toa, sem querer. Não guardei ódio a minha mãe: o culpado era o nó.

RAMOS, G. **Infância**. Rio de Janeiro: Record, 1998.

Num texto narrativo, a sequência dos fatos contribui para a progressão temática. No fragmento, esse processo é indicado pela', 'B', 1.52555, 3.06995, 0.19863, NULL, 'habilidade'),
  -- Questão 39 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H2
  (2018, 39, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 2, 112054, '![](/midia/enem/2018/q039/eabfb56c-3b85-4116-8d13-645cbf5f0a13.webp)

Disponível em: www.facebook.com/omeusegredinho.Acesso em: 9 dez. 2017 (adaptado)

Essa imagem ilustra a reação dos celíacos (pessoas sensíveis ao glúten) ao ler rótulos de alimentos sem glúten. Essas reações indicam que, em geral, os rótulos desses produtos', 'E', 1.02723, 0.48041, 0.00765, NULL, 'habilidade'),
  -- Questão 40 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H28
  (2018, 40, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 28, 97416, '**ABL lança novo concurso cultural:**  
**“Conte o conto sem aumentar um ponto”**

Em razão da grande repercussão do concurso de Microcontos do Twitter da ABL, o Abletras, a Academia Brasileira de Letras lançou no dia do seu aniversário de 113 anos um novo concurso cultural intitulado “Conte o conto sem aumentar um ponto”, baseado na obra A cartomante, de Machado de Assis.  
“Conte o conto sem aumentar um ponto” tem como objetivo dar um final distinto do original ao conto A cartomante, de Machado de Assis, utilizando-se o mesmo número de caracteres – ou inferior – que Machado concluiu seu trabalho, ou seja, 1 778 caracteres.  
Vale ressaltar que, para participar do concurso, o concorrente deverá ser seguidor do Twitter da ABL, o Abletras.

Disponível em: www.academia.org.br. Acesso em: 18 out. 2015 (adaptado)

O Twitter é reconhecido por promover o compartilhamento de textos. Nessa notícia, essa rede social foi utilizada como veículo/suporte para um concurso literário por causa do(a)', 'A', 1.29567, 1.39476, 0.11929, NULL, 'habilidade'),
  -- Questão 41 · LC · Língua Portuguesa · Texto argumentativo e intencionalidade · H21
  (2018, 41, 1, NULL, 'LC', 'Língua Portuguesa', 'Texto argumentativo e intencionalidade', 21, 112041, '![](/midia/enem/2018/q041/a991a226-d7fd-4f72-8e96-b32ce8bb0036.webp)

Disponível em: www.sul21.com.br. Acesso em: 1 dez. 2017 (adaptado).

Nesse texto, busca-se convencer o leitor a mudar seu comportamento por meio da associação de verbos no modo imperativo à', 'E', 0.8512, 1.63346, 0.00591, NULL, 'habilidade'),
  -- Questão 42 · LC · Literatura · Texto literário e contexto de produção · H15
  (2018, 42, 1, NULL, 'LC', 'Literatura', 'Texto literário e contexto de produção', 15, 89028, '**A Casa de Vidro**

Houve protestos.  
Deram uma bola a cada criança e tempo para brincar. Elas aprenderam malabarismos incríveis e algumas viajavam pelo mundo exibindo sua alegre habilidade. (O problema é que muitos, a maioria, não tinham jeito e eram feios de noite, assustadores. Seria melhor prender essa gente – havia quem dissesse.)  
Houve protestos.  
Aumentaram o preço da carne, liberaram os preços dos cereais e abriram crédito a juros baixos para o agricultor. O dinheiro que sobrasse, bem, digamos, ora o dinheiro que sobrasse!  
Houve protestos.  
Diminuíram os salários (infelizmente aumentou o número de assaltos) porque precisamos combater a inflação e, como se sabe, quando os salários estão acima do índice de produtividade eles se tornam altamente inflacionários, de modo que.  
Houve protestos.  
Proibiram os protestos.  
E no lugar dos protestos nasceu o ódio. Então surgiu a Casa de Vidro, para acabar com aquele ódio.

ÂNGELO, I. **A casa de vidr**o. São Paulo: Círculo do Livro, 1985.

Publicado em 1979, o texto compartilha com outras obras da literatura brasileira escritas no período as marcas  o
contexto em que foi produzido, como a', 'C', 2.64074, 2.10792, 0.25229, NULL, 'habilidade'),
  -- Questão 43 · LC · Educação Física · Práticas corporais e cultura corporal · H9
  (2018, 43, 1, NULL, 'LC', 'Educação Física', 'Práticas corporais e cultura corporal', 9, 8562, 'Encontrando base em argumentos supostamente científicos, o mito do sexo frágil contribuiu historicamente para controlar as práticas corporais desempenhadas pelas mulheres. Na história do Brasil, exatamente na transição entre os séculos XIX e XX, destacam-se os esforços para impedir a participação  da mulher no campo das práticas esportivas. As desconfianças em relação à presença da mulher no esporte estiveram culturalmente associadas ao medo de masculinizar o corpo feminino pelo esforço físico intenso. Em relação ao futebol feminino, o mito do sexo frágil atuou como obstáculo ao consolidar a crença de que o esforço físico seria  inapropriado para proteger a feminilidade da mulher “normal”. Tal mito sustentou um forte movimento contrário à aceitação do futebol como prática esportiva feminina. Leis e propagandas buscaram desacreditar o futebol, considerando-o inadequado á delicadeza. Na verdade, as mulheres eram consideradas incapazes de se adequar ás múltiplas dificuldades do “esporte-rei”.

TEIXEIRA, F L. S.; CAMINHA, I. O. Preconceito no futebol feminino: uma revisão sistemática. **Movimento**, Porto Alegre, n. 1,2013 (adaptado).

No contexto apresentado, a relação entre a prática do futebol e as mulheres é caracterizada por um', 'A', 1.19713, 1.58367, 0.12869, NULL, 'habilidade'),
  -- Questão 44 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H29
  (2018, 44, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 29, 111884, 'Farejador de Plágio: uma ferramenta contra a cópia ilegal No mundo acadêmico ou nos veículos de comunicação, as cópias ilegais podem surgir de diversas maneiras, sendo integrais, parciais ou paráfrases. Para ajudar a combater esse crime, o professor Maximiliano Zambonatto Pezzin, engenheiro de computação, desenvolveu junto com os seus alunos o programa Farejador de Plágio. O programa é capaz de detectar: trechos contínuos e fragmentados, frases soltas, partes de textos reorganizadas, frases reescritas, mudanças na ordem dos períodos e erros fonéticos e sintáticos. Mas como o programa realmente funciona? Considerando o texto como uma sequência de palavras, a ferramenta analisa e busca trecho por trecho nos sites de busca, assim como um professor desconfiado de um aluno faria. A diferença é que o programa permite que se pesquise em vários buscadores, gerando assim muito mais resultados.

Disponível em: http://reporterunesp.jor.br. Acesso em: 19 mar. 2018

Segundo o texto, a ferramenta Farejador de Plágio alcança seu objetivo por meio da', 'D', 1.22307, 1.2123, 0.01696, NULL, 'habilidade'),
  -- Questão 45 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H30
  (2018, 45, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 30, 112053, '**TEXTO I**

![](/midia/enem/2018/q045/40054947-ada4-41a2-b1fe-0bb9db118b2f.webp)

BRACCO, A; LOSCHI, M. Quando rotas se tornam arte. **Retratos: a revista do IBGE**. Rio de Janeiro, n. 3, set. 2017 (adaptado).

**TEXTO II**

Stephen Lund, artista canadense, morador em Victoria, capital da Colúmbia Britânica (Canadá), transformou-se em fenômeno mundial produzindo obras de arte virtuais pedalando sua _bike_. Seguindo rotas traçadas com o auxílio de um dispositivo de GPS, ele calcula ter percorrido mais de 10 mil quilômetros.

Disponível em: www.booooooom.com. Acesso em: 9 dez. 2017 (adaptado)

Os textos destacam a inovação artística proposta por Stephen Lund a partir do(a)', 'A', 1.68734, 0.99457, 0.20253, NULL, 'habilidade'),
  -- Questão 46 · CH · História · Brasil Colônia · H26
  (2018, 46, 1, NULL, 'CH', 'História', 'Brasil Colônia', 26, 84321, 'No Segundo Congresso internacional de Ciências Geográficas, em 1875, a que compareceram o presidente da República, o governador de Paris e o presidente da Assembleia, o discurso inaugural do almirante La Roucière-Le Noury expôs a atitude predominante no encontro: “Cavalheiros, a Providência nos ditou a obrigação de conhecer e conquistar a terra. Essa ordem suprema é um dos deveres imperiosos inscritos em nossas inteligências e nossas atividades. A geografia, essa ciência que inspira tão bela devoção e em cujo nome foram sacrificadas tantas vítimas, tornou-se a filosofia da terra”.

SAID, E. **Cultura e política**. São Paulo: Cia. das Letras, 1995.

No contexto histórico apresentado, a exaltação da ciência geográfica decorre do seu uso para o(a)', 'C', 5.10044, 1.511, 0.13957, NULL, 'palavras-chave'),
  -- Questão 47 · CH · História · Antiguidade e Idade Média · H11
  (2018, 47, 1, NULL, 'CH', 'História', 'Antiguidade e Idade Média', 11, 111920, 'A existência em Jerusalém de um hospital voltado para o alojamento e o cuidado dos peregrinos, assim como daqueles entre eles que estavam cansados ou doentes, fortaleceu o elo entre a obra de assistência e de caridade e a Terra Santa. Ao fazer, em 1113, do Hospital de Jerusalém um estabelecimento central da  
ordem, Pascoal II estimulava a filiação dos hospitalários do Ocidente a ele, sobretudo daqueles que estavam ligados à peregrinação na Terra Santa ou em outro lugar. A militarização do Hospital de Jerusalém não diminuiu a vocação caritativa primitiva, mas a fortaleceu.

DEMURGER, A. **Os Cavaleiros de Cristo**. Rio de Janeiro: Jorge Zahar, 2002 (adaptado).

O acontecimento descrito vincula-se ao fenômeno ocidental do(a)', 'A', 3.21792, 1.6599, 0.14834, NULL, 'palavras-chave'),
  -- Questão 48 · CH · História · Idade Moderna e Contemporânea · H11
  (2018, 48, 1, NULL, 'CH', 'História', 'Idade Moderna e Contemporânea', 11, 112045, 'A tribo não possui um rei, mas um chefe que não é chefe de Estado. O que significa isso? Simplesmente que o chefe não dispõe de nenhuma autoridade, de nenhum poder de coerção, de nenhum meio de dar uma ordem. O chefe não é um comandante, as pessoas da tribo não têm nenhum dever de obediência. O espaço da chefia não é o lugar do poder. Essencialmente encarregado de eliminar conflitos que podem surgir entre indivíduos, famílias e linhagens, o chefe só dispõe, para restabelecer a ordem e a concórdia, do prestígio que lhe reconhece a sociedade. Mas evidentemente prestígio não significa poder, e os meios que o chefe detém para realizar sua tarefa de pacificador limitam-se ao uso exclusivo da palavra.

CLASTRES, P. **A sociedade contra o Estado**. Rio de Janeiro: Francisco Alves, 1982 (adaptado).

O modelo político das sociedades discutidas no texto contrasta com o do Estado liberal burguês porque se baseia em:', 'C', 3.46765, 1.30736, 0.15603, NULL, 'habilidade'),
  -- Questão 49 · CH · Filosofia · Filosofia moderna e contemporânea · H1
  (2018, 49, 1, NULL, 'CH', 'Filosofia', 'Filosofia moderna e contemporânea', 1, 97982, 'O filósofo reconhece-se pela posse inseparável do gosto da evidência e do sentido da ambiguidade. Quando se limita a suportar a ambiguidade, esta se chama equívoco. Sempre aconteceu que, mesmo aqueles que pretenderam construir uma filosofia absolutamente positiva, sô conseguiram ser filósofos na medida em que,  
simultaneamente, se recusaram o direito de se instalar no saber absoluto. O que caracteriza o filósofo é o movimento que leva incessantemente do saber à ignorância, da ignorância ao saber, e um certo repouso neste movimento.

MERLEAU-PONTY, M. **Elogio da filosofia**. Lisboa: Guimarães, 1998 (adaptado).

O texto apresenta um entendimento acerca dos elementos constitutivos da atividade do fllósofo, que se caracteriza por', 'D', 2.67992, 1.47683, 0.11389, NULL, 'palavras-chave'),
  -- Questão 50 · CH · Sociologia · Cultura, identidade e movimentos sociais · H5
  (2018, 50, 1, NULL, 'CH', 'Sociologia', 'Cultura, identidade e movimentos sociais', 5, 111805, '![](/midia/enem/2018/q050/e604caee-cbe4-44cb-b1f9-5ca8feab0c65.webp)

![](/midia/enem/2018/q050/79bbdab3-2886-4f00-ba9a-de587b6816dc.webp)

Esse ônibus relaciona-se ao ato praticado, em 1955, por Rosa Parks, apresentada em fotografia ao lado de Martin Luther King. O veículo alcançou o estatuto de obra museológica por simbolizar o(a)', 'D', 4.00369, 1.3994, 0.16074, NULL, 'palavras-chave'),
  -- Questão 51 · CH · Filosofia · Filosofia antiga e medieval · H2
  (2018, 51, 1, NULL, 'CH', 'Filosofia', 'Filosofia antiga e medieval', 2, 96595, 'Desde que tenhamos compreendido o significado da palavra “Deus”, sabemos, de imediato, que Deus existe. Com efeito, essa palavra designa uma coisa de tal ordem que não podemos conceber nada que lhe seja maior. Ora, o que existe na realidade e no pensamento é maior do que o que existe apenas no pensamento. Donde se segue que o objeto designado pela palavra “Deus”, que existe no pensamento, desde que se entenda essa palavra, também existe na realidade. Por conseguinte, a  
existência de Deus é evidente.

TOMÁS DE AQUINO. **Suma teológica.** Rio de Janeiro: Loyola, 2002.

O texto apresenta uma elaboração teórica de Tomás de Aquino caracterizada por', 'B', 2.85915, 1.35288, 0.32615, NULL, 'palavras-chave'),
  -- Questão 52 · CH · Filosofia · Filosofia moderna e contemporânea · H4
  (2018, 52, 1, NULL, 'CH', 'Filosofia', 'Filosofia moderna e contemporânea', 4, 86760, 'Tudo aquilo que é válido para um tempo de guerra, em que todo homem é inimigo de todo homem, é válido também para o tempo durante o qual os homens vivem sem outra segurança senão a que lhes pode ser oferecida por sua própria força e invenção.

HOBBES, T. **Leviatã.** São Paulo: Abril Cultural, 1983

Não vamos concluir, com Hobbes que, por não ter nenhuma ideia de bondade, o homem seja naturalmente mau. Esse autor deveria dizer que, sendo o estado de natureza aquele em que o cuidado de nossa conservação é menos prejudicial à dos outros, esse estado era, por conseguinte, o mais próprio à paz e o mais conveniente  
ao gênero humano.

ROUSSEAU, J.-J. **Discurso sobre a origem e o fundamento da desigualdade entre os** **homens**. São Paulo: Martins Fontes, 1993 (adaptado).

Os trechos apresentam divergências conceituais entre autores que sustentam um entendimento segundo o qual a igualdade entre os homens se dá em razão de uma', 'D', 4.41776, 1.34319, 0.14594, NULL, 'palavras-chave'),
  -- Questão 53 · CH · Geografia · Espaço urbano e população · H19
  (2018, 53, 1, NULL, 'CH', 'Geografia', 'Espaço urbano e população', 19, 111972, 'Foi-se o tempo em que era possível mostrar um mundo econômico organizado em camadas bem definidas, onde grandes centros urbanos se ligavam, por si próprios, a economias adjacentes “lentas”, com o ritmo muito mais rápido do comércio e das finanças de longo alcance. Hoje tudo ocorre como se essas camadas sobrepostas estivessem mescladas e interpermeadas.  
Interdependências de curto e longo alcance não podem mais ser separadas umas das outras.

BRENNER, N. **A globalização como reterritorialização**. Cadernos Metrópole, n. 24, jul.-dez. 2010 (adaptado).

A maior complexidade dos espaços urbanos contemporâneos ressaltada no texto explica-se pela', 'D', 3.66124, 1.90182, 0.09097, NULL, 'palavras-chave'),
  -- Questão 54 · CH · História · Brasil Colônia · H4
  (2018, 54, 1, NULL, 'CH', 'História', 'Brasil Colônia', 4, 44378, 'E pois que em outra cousa nesta parte me não posso vingar do demônio, admoesto da parte da cruz de Cristo Jesus a todos que este lugar lerem, que deem a esta terra o nome que com tanta solenidade lhe foi posto, sob pena de a mesma cruz que nos há de ser mostrada no dia final, os acusar de mais devotos do pau-brasil que dela.

BARROS, J. In: SOUZA, L. M. **Inferno atlântico: demonologia e colonização: séculos XVI-XVIII**. São Paulo: Cia. das Letras, 1993.

E deste modo se hão os povoadores, os quais, por mais arraigados que na terra estejam e mais ricos que sejam, tudo pretendem levar a Portugal, e, se as fazendas e bens que possuem souberam falar, também lhes houveram de ensinar a dizer como os papagaios, aos  
quais a primeira coisa que ensinam é: papagaio real para Portugal, porque tudo querem para lá.

SALVADOR, F. V. In: SOUZA, L. M. (Org.). **História da vida privada no Brasil: cotidiano e vida privada na América portuguesa.** São Paulo: Cia. das Letras, 1997.

As críticas desses cronistas ao processo de colonização portuguesa na América estavam relacionadas à', 'E', 4.22228, 1.01525, 0.18939, NULL, 'palavras-chave'),
  -- Questão 55 · CH · Geografia · Espaço agrário, indústria e economia · H7
  (2018, 55, 1, NULL, 'CH', 'Geografia', 'Espaço agrário, indústria e economia', 7, 83733, 'Os soviéticos tinham chegado a Cuba muito cedo na década de 1960, esgueirando-se pela fresta aberta pela imediata hostilidade norte-americana em relação ao processo social revolucionário. Durante três décadas os soviéticos mantiveram sua presença em Cuba com bases e ajuda militar, mas, sobretudo, com todo o apoio econômico que, como saberíamos anos mais tarde, mantinha o país à tona, embora nos deixasse em dívida com os irmãos soviéticos – e depois com seus herdeiros russos – por cifras que chegavam a US$ 32 bilhões. Ou seja, o que era oferecido em nome da solidariedade socialista tinha um preço definido.

PADURA, L. Cuba e os russos. **Folha de São Paulo**, 19 jul. 2014 (adaptado).

O texto indica que durante a Guerra Fria as relações internas em um mesmo bloco foram marcadas pelo(a)', 'C', 4.79502, 1.23908, 0.18538, NULL, 'palavras-chave'),
  -- Questão 56 · CH · Geografia · Geopolítica e cartografia · H6
  (2018, 56, 1, NULL, 'CH', 'Geografia', 'Geopolítica e cartografia', 6, 96813, 'Anamorfose é a transformação cartográfica espacial em que a forma dos objetos é distorcida, de forma a realçar o tema. A área das unidades espaciais às quais o tema se refere é alterada de forma proporcional ao respectivo valor.

GASPAR, A. J. **Dicionário de ciências cartográficas.** Lisboa: Lidei, 2004

A técnica descrita foi aplicada na seguinte forma de representação do espaço:', 'C', 5.31599, 1.31276, 0.17992, NULL, 'palavras-chave'),
  -- Questão 57 · CH · Sociologia · Cultura, identidade e movimentos sociais · H25
  (2018, 57, 1, NULL, 'CH', 'Sociologia', 'Cultura, identidade e movimentos sociais', 25, 97862, 'A poetisa Emília Freitas subiu a um palanque, nervosa, pedindo desculpas por não possuir títulos nem conhecimentos, mas orgulhosa ofereceu a sua pena que “sem ser hábil, é, em compensação, guiada pelo poder da vontade”. Maria Tomásia pronunciava orações que levantavam os ouvintes. A escritora Francisca Clotilde arrebatava, declamando seus poemas. Aquelas  
“angélicas senhoras”, “heroínas da caridade”, levantavam dinheiro para comprar liberdades e usavam de seu entusiasmo a fim de convencer os donos de escravos a fazerem alforrias gratuitamente.

MIRANDA, A. Disponível em: www.opovoonline.com.br. Acesso em: 10 jun. 2015

As práticas culturais narradas remetem, historicamente, ao movimento', 'E', 3.15291, 0.99606, 0.06127, NULL, 'palavras-chave'),
  -- Questão 58 · CH · Sociologia · Cidadania, Estado e direitos · H13
  (2018, 58, 1, NULL, 'CH', 'Sociologia', 'Cidadania, Estado e direitos', 13, 97652, 'A democracia que eles pretendem é a democracia dos privilégios, a democracia da intolerância e do ódio. A democracia que eles querem é para liquidar com a Petrobras, é a democracia dos monopólios, nacionais e internacionais, a democracia que pudesse lutar contra  
o povo. Ainda ontem eu afirmava que a democracia jamais poderia ser ameaçada pelo povo, quando o povo livremente vem para as praças – as praças que são do povo. Para as ruas – que são do povo.

Disponível em: www.revistadehistoria.com.br/secao/artigos/discurso-de-joao-goulart-nocomicio-da-central. Acesso em: 29 out. 2015

Em um momento de radicalização política, a retórica no discurso do presidente João Goulart, proferido no comício da Central do Brasil, buscava justificar a necessidade de', 'D', 2.53136, 2.02654, 0.23962, NULL, 'palavras-chave'),
  -- Questão 59 · CH · História · Brasil Colônia · H8
  (2018, 59, 1, NULL, 'CH', 'História', 'Brasil Colônia', 8, 111823, 'A rebelião luso-brasileira em Pernambuco começou a ser urdida em 1644 e explodiu em 13 de junho de 1645, dia de Santo Antônio. Uma das primeiras medidas de João Fernandes foi decretar nulas as dívidas que os rebeldes tinham com os holandeses. Houve grande adesão da “nobreza da terra”, entusiasmada com esta proclamação heroica.

VAINFAS, R. Guerra declarada e paz fingida na restauração portuguesa. **Tempo**, n. 27, 2009.

O desencadeamento dessa revolta na América portuguesa seiscentista foi o resultado do(a)', 'E', 1.42279, 1.11463, 0.05277, NULL, 'palavras-chave'),
  -- Questão 60 · CH · Geografia · Espaço urbano e população · H8
  (2018, 60, 1, NULL, 'CH', 'Geografia', 'Espaço urbano e população', 8, 97747, 'Em Beirute, no Líbano, quando perguntado sobre onde se encontram os refugiados sírios, a resposta do homem é imediata: “em todos os lugares e em lugar nenhum”. Andando ao acaso, não é raro ver, sob um prédio ou num canto de calçada, ao abrigo do vento, uma família refugiada em volta de uma refeição frugal posta sobre jornais como se fossem guardanapos. Também se vê de vez em quando uma tenda com a sigla ACNUR (Alto Comissariado das Nações Unidas para Refugiados), erguida em um dos raros terrenos vagos da capital.

JABER, H. Quem realmente acolhe os refugiados? **Le Monde Diplomatique Brasil**, out. 2015 (adaptado)

O cenário descrito aponta para uma crise humanitária que é explicada pelo processo de', 'E', 4.81178, 0.85966, 0.15211, NULL, 'palavras-chave'),
  -- Questão 61 · CH · Geografia · Geografia física e questões ambientais · H9
  (2018, 61, 1, NULL, 'CH', 'Geografia', 'Geografia física e questões ambientais', 9, 95752, '**Programa do Partido Social Democrático (PSD)**  
   _Capitais estrangeiros_  
É indispensável manter clima propício à entrada de capitais estrangeiros. A manutenção desse clima recomenda a adoção de normas disciplinadoras dos investimentos e suas rendas, visando reter no país a maior parcela possível dos lucros auferidos.

**Programa da União Democrática Nacional (UDN)**  
 _O capital_  
Apelar para o capital estrangeiro, necessário para os  
empreendimentos da reconstrução nacional e, sobretudo,  
para o aproveitamento das nossas reservas inexploradas,  
dando-lhe um tratamento equitativo e liberdade para a  
saída dos juros.

CHACON, V. **História dos partidos brasileiros**: discurso e práxis dos seus programas. Brasília: UnB, 1981 (adaptado)

Considerando as décadas de 1950 e 1960 no Brasil, os trechos dos programas do PSD e UDN convergiam na defesa da', 'E', 1.59757, 1.3002, 0.05839, NULL, 'palavras-chave'),
  -- Questão 62 · CH · Geografia · Espaço urbano e população · H7
  (2018, 62, 1, NULL, 'CH', 'Geografia', 'Espaço urbano e população', 7, 111988, 'A situação demográfica de Israel é muito particular. Desde 1967, a esquerda sionista afirma que Israel deveria se desfazer rapidamente da Cisjordânia e da Faixa de Gaza, argumentando a partir de uma lógica demográfica aparentemente inexorável. Devido à taxa de nascimento árabe ser muito mais elevada, a anexação dos territórios palestinos, formal ou informal, acarretaria dentro de uma ou duas gerações uma maioria árabe “entre o rio e o mar”.

DEMANT, P. Israel: a crise próxima. **História**, n. 2, jul.-dez. 2014.

A preocupação apresentada no texto revela um aspecto da condução política desse Estado identificado ao(à)', 'B', 3.84706, 1.22482, 0.17175, NULL, 'palavras-chave'),
  -- Questão 63 · CH · Geografia · Geopolítica e cartografia · H6
  (2018, 63, 1, NULL, 'CH', 'Geografia', 'Geopolítica e cartografia', 6, 89461, '![](/midia/enem/2018/q063/888e599a-8ed5-4860-8751-5dd9a2be81ab.webp)

Qual característica do meio físico é condição necessária para a distribuição espacial do fenômeno representado?', 'C', 2.26131, 1.79644, 0.22052, NULL, 'habilidade'),
  -- Questão 64 · CH · História · Brasil Colônia · H3
  (2018, 64, 1, NULL, 'CH', 'História', 'Brasil Colônia', 3, 88500, 'Outra importante manifestação das crenças e tradições africanas na Colônia eram os objetos conhecidos como “bolsas de mandinga”. A insegurança tanto física como espiritual gerava uma necessidade generalizada de proteção: das catástrofes da natureza, das doenças, da má sorte, da violência dos núcleos  
urbanos, dos roubos, das brigas, dos malefícios de feiticeiros etc. Também para trazer sorte, dinheiro e até atrair mulheres, o costume era corrente nas primeiras décadas do século XVIII, envolvendo não apenas escravos, mas também homens brancos.

CALAINHO, D. B. Feitiços e feiticeiros. In: FIGUEIREDO, L. **História do Brasil para ocupados**. Rio de Janeiro: Casa da Palavra, 2013 (adaptado).

A prática histórico-cultural de matriz africana descrita no texto representava um(a)', 'E', 4.28812, 1.05968, 0.13154, NULL, 'palavras-chave'),
  -- Questão 65 · CH · Geografia · Espaço agrário, indústria e economia · H17
  (2018, 65, 1, NULL, 'CH', 'Geografia', 'Espaço agrário, indústria e economia', 17, 112081, 'Os portos sempre foram respostas ao comércio praticado em grande volume, que se dá via marítima, lacustre e fluvial, e sofreram adaptações, ou modernizações, de acordo com um conjunto de fatores que vão desde a sua localização privilegiada frente a extensas hinterlândias, passando por sua conectividade  
com modernas redes de transportes que garantam acessibilidade, associados, no atual momento, à tecnologia, que os transformam em pontas de lança de uma economia globalizada que comprime o tempo em nome da produtividade e da competitividade.

ROCHA NETO, J. M.; CRAVIDÃO, F. D. Portos no contexto do meio técnico. **Mercator**, n. 2, maio-ago. 2014 (adaptado)

Uma mudança que permitiu aos portos adequarem-se às novas necessidades comerciais apontadas no texto foi a', 'A', 1.62334, 1.80121, 0.14924, NULL, 'palavras-chave'),
  -- Questão 66 · CH · História · Brasil Colônia · H13
  (2018, 66, 1, NULL, 'CH', 'História', 'Brasil Colônia', 13, 97786, 'O século XVIII é, por diversas razões, um século diferenciado. Razão e experimentação se aliavam no que se acreditava ser o verdadeiro caminho para o estabelecimento do conhecimento científico, por tanto tempo almejado. O fato, a análise e a indução passavam a ser parceiros fundamentais da razão. É ainda no século XVIII que o homem começa a tomar consciência de sua situação na história.

ODALIA, N. In: PINSKY, J.; PINSKY, C. B. **História da cidadania**. São Paulo: Contexto, 2003.

No ambiente cultural do Antigo Regime, a discussão filosófica mencionada no texto tinha como uma de suas características a', 'E', 2.04803, 2.46656, 0.19722, NULL, 'palavras-chave'),
  -- Questão 67 · CH · Geografia · Geografia física e questões ambientais · H26
  (2018, 67, 1, NULL, 'CH', 'Geografia', 'Geografia física e questões ambientais', 26, 88057, '![](/midia/enem/2018/q067/cac2696c-8f19-4f55-8af9-6e4b75e686a6.webp)

A dinâmica hidrológica expressa no gráfico demonstra que o processo de urbanização promove a', 'E', 3.40619, 1.45138, 0.13922, NULL, 'palavras-chave'),
  -- Questão 68 · CH · História · Povos indígenas, africanos e diversidade cultural · H15
  (2018, 68, 1, NULL, 'CH', 'História', 'Povos indígenas, africanos e diversidade cultural', 15, 87101, 'O encontro entre o Velho e o Novo Mundo, que a descoberta de Colombo tornou possível, é de um tipo muito particular: é uma guerra – ou a Conquista -, como se dizia então. E um mistério continua: o resultado do combate. Por que a vitória fulgurante, se os habitantes da América eram tão superiores em número aos adversários e lutaram no próprio solo? Se nos limitarmos à conquista do México – a mais espetacular, já que a civilização mexicana é a mais brilhante do mundo pré-colombiano – como explicar que Cortez, liderando centenas de homens, tenha conseguido tomar o reino de Montezuma, que dispunha de centenas de milhares de guerreiros?

TODOROV, T. **A conquista da América**. São Paulo: Martins Fontes, 1991 (adaptado)

No contexto da conquista, conforme análise apresentada no texto, uma estratégia para superar as disparidades
levantadas foi', 'C', 1.04948, 1.41026, 0.12765, NULL, 'palavras-chave'),
  -- Questão 69 · CH · História · Antiguidade e Idade Média · H15
  (2018, 69, 1, NULL, 'CH', 'História', 'Antiguidade e Idade Média', 15, 98027, 'São Paulo, 10 de janeiro de 1979.  
Exmo. Sr. Presidente Ernesto Geisel.  
Considerando as instruções dadas por V. S. de que sejam negados os passaportes aos senhores Francisco Julião, Miguel Arraes, Leonel Brizola, Luis Prestes, Paulo Schilling, Gregório Bezerra, Márcio Moreira Alves  
e Paulo Freire. Considerando que, desde que nasci, me identifico plenamente com a pele, a cor dos cabelos, a cultura, o sorriso, as aspirações, a história e o sangue destes oito senhores. Considerando tudo isto, por imperativo de minha  
consciência, venho por meio desta devolver o passaporte que, negado a eles, me foi concedido pelos órgãos competentes de seu governo.

Carta do cartunista Henrique de Souza Fiiho, conhecido como Henfíi. In: HENFIL. **Cartas da mãe**. Rio de Janeiro: Codecri, 1981 (adaptado).

No referido contexto histórico, a manifestação do cartunista Henfil expressava uma crítica ao(à)', 'B', 3.26045, 2.04583, 0.1747, NULL, 'palavras-chave'),
  -- Questão 70 · CH · Geografia · Espaço agrário, indústria e economia · H16
  (2018, 70, 1, NULL, 'CH', 'Geografia', 'Espaço agrário, indústria e economia', 16, 85205, 'A primeira fase da dominação da economia sobre a vida social acarretou, no modo de definir toda realização humana, uma evidente degradação do _ser_ para o _ter_. A fase atual, em que a vida social está totalmente tomada pelos resultados da economia, leva a um deslizamento generalizado do _ter_ para o _parecer_, do qual todo _ter_ efetivo deve extrair seu prestígio imediato e sua função última. Ao mesmo tempo, toda realidade individual tornou-se social, diretamente dependente da força social, moldada por ela.

DEBORD, G. **A sociedade do espetáculo**. Rio de Janeiro: Contraponto, 2015.

Uma manifestação contemporânea do fenômeno descrito no texto é o(a)', 'B', 6.64097, 1.44488, 0.19728, NULL, 'palavras-chave'),
  -- Questão 71 · CH · Geografia · Geopolítica e cartografia · H10
  (2018, 71, 1, NULL, 'CH', 'Geografia', 'Geopolítica e cartografia', 10, 111841, 'Os seus líderes terminaram presos e assassinados. A “marujada” rebelde foi inteiramente expulsa da esquadra. Num sentido histórico, porém, eles foram  
vitoriosos. A “chibata” e outros castigos físicos infamantes nunca mais foram oficialmente utilizados; a partir de então, os marinheiros – agora respeitados – teriam suas condições de vida melhoradas significativamente. Sem dúvida fizeram avançar a História.

MAESTRI, M. **1910: a revolta dos marinheiros-um a saga negra**. São Paulo: Global, 1982.

A eclosão desse conflito foi resultado da tensão acumulada na Marinha do Brasil pelo(a)', 'E', 3.42899, 1.44729, 0.1808, NULL, 'habilidade'),
  -- Questão 72 · CH · Geografia · Geografia física e questões ambientais · H27
  (2018, 72, 1, NULL, 'CH', 'Geografia', 'Geografia física e questões ambientais', 27, 111943, 'Uma pesquisa realizada por Carolina Levis, especialista em ecologia do Instituto Nacional de Pesquisas da Amazônia, e publicada na revista Science, demonstra que as espécies vegetais domesticadas pelas civilizações pré-colombianas são as mais dominantes. “A domesticação de plantas na floresta começou há mais de     8 000 anos. Primeiro eram selecionadas as plantas com características que poderiam ser úteis ao homem e em um segundo momento era feita a propagação dessas espécies. Começaram a cultivá-las em pátios e jardins, por meio de um processo quase intuitivo de seleção”.

OLIVEIRA, J. **Indígenas foram os primeiros a alterar o ecossistema da Amazônia.** Disponível em: https://brasil.elpais.com. Acesso em: 11 dez. 2017 (adaptado).

O texto apresenta um novo olhar sobre a configuração da Floresta Amazônica por romper com a ideia de', 'B', 6.69428, 1.39536, 0.11947, NULL, 'palavras-chave'),
  -- Questão 73 · CH · Geografia · Geografia física e questões ambientais · H14
  (2018, 73, 1, NULL, 'CH', 'Geografia', 'Geografia física e questões ambientais', 14, 96354, '**TEXTO I**  
Quando um exército atravessa montanhas, florestas, zonas de precipícios, ou marcha ao longo de desfiladeiros, alagadiços ou pântanos, ou qualquer outro terreno onde a deslocação é árdua, está em terreno difícil. O terreno onde é apertado e a sua saída é tortuosa e onde uma pequena força inimiga pode atacar a minha, embora maior, é cercado.

TZU, S. **A arte da guerra**. São Paulo: Martin Claret, 2001

TEXTO II  
O objetivo principal era encontrar e matar Osama Bin Laden. Onde ele se esconde? Não podemos esquecer a dificuldade de ocupação do país, que possui um relevo montanhoso, cheio de cavernas, onde fica fácil, para quem está acostumado com esse relevo, esconder-se.

OLIVEIRA, M. G.; SANTOS, M. S. **Ásia**: uma visão histórica, política e econômica do continente. Rio de Janeiro: E-Papers, 2009 (adaptado).

As situações apresentadas atestam a importância da relação entre a topografia e o(a)', 'E', 3.92803, 1.08796, 0.09238, NULL, 'palavras-chave'),
  -- Questão 74 · CH · História · Brasil República · H21
  (2018, 74, 1, NULL, 'CH', 'História', 'Brasil República', 21, 112110, '![](/midia/enem/2018/q074/78468bb0-fdfb-4b4f-abf8-fe5a5f7fef15.webp)

Essa imagem foi impressa em cartilha escolar durante a vigência do Estado Novo com o intuito de', 'D', 2.83948, 0.77569, 0.10909, NULL, 'palavras-chave'),
  -- Questão 75 · CH · Geografia · Espaço agrário, indústria e economia · H20
  (2018, 75, 1, NULL, 'CH', 'Geografia', 'Espaço agrário, indústria e economia', 20, 112014, 'Os países industriais adotaram uma concepção diferente das relações familiares e do lugar da fecundidade na vida familiar e social. A preocupação de garantir uma  
transmissão integral das vantagens econômicas e sociais adquiridas tem como resultado uma ação voluntária de limitação do número de nascimentos.

GEORGE, P **Panorama do mundo atual**. São Paulo: Difusão Européia do Livro, 1968 (adaptado).

Em meados do século XX, o fenômeno social descrito contribuiu para o processo europeu de', 'B', 4.47836, 2.02417, 0.12905, NULL, 'palavras-chave'),
  -- Questão 76 · CH · História · Brasil República · H12
  (2018, 76, 1, NULL, 'CH', 'História', 'Brasil República', 12, 86195, '**Código Penal dos Estados Unidos do Brasil, 1890**  
                                 _Dos crimes contra a saúde pública_  
Art. 156. Exercer a medicina em qualquer dos seus ramos, a arte dentária ou a farmácia; praticar a homeopatia, a dosimetria, o hipnotismo ou magnetismo animal, sem estar habilitado segundo as leis e regulamentos.  
Art. 158. Ministrar, ou simplesmente prescrever, como meio curativo para uso interno ou externo, e sob qualquer forma preparada, substância de qualquer dos  
reinos da natureza, fazendo, ou exercendo assim, o ofício denominado curandeiro

Disponível em: http://legis.senado.gov.br. Acesso em: 21 dez. 2014 (adaptado).

No início da Primeira República, a legislação penal vigente evidenciava o(a)', 'E', 2.1655, 0.79673, 0.03448, NULL, 'palavras-chave'),
  -- Questão 77 · CH · Geografia · Geografia física e questões ambientais · H30
  (2018, 77, 1, NULL, 'CH', 'Geografia', 'Geografia física e questões ambientais', 30, 88107, 'A presunção de que a superfície das chapadas e chapadões representa uma velha peneplanície é corroborada pelo fato de que ela é coberta por acumulações  
superficiais, tais como massas de areia, camadas de cascalhos e seixos e pela ocorrência generalizada de concreções ferruginosas que formam uma crosta laterítica, denominada “canga”.

WEIBEL, L. Disponível em: http://biblioteca.ibge.gov.br. Acesso em: 8jul. 2015 (adaptado).

Qual tipo climático favorece o processo de alteração do solo descrito no texto?', 'D', 1.97, 2.55364, 0.17706, NULL, 'palavras-chave'),
  -- Questão 78 · CH · Sociologia · Cidadania, Estado e direitos · H22
  (2018, 78, 1, NULL, 'CH', 'Sociologia', 'Cidadania, Estado e direitos', 22, 97888, 'O marco inicial das discussões parlamentares em torno do direito do voto feminino são os debates que antecederam a Constituição de 1824, que não  
trazia qualquer impedimento ao exercício dos direitos políticos por mulheres, mas, por outro lado, também não era explícita quanto à possibilidade desse exercício. Foi somente em 1932, dois anos antes de estabelecido o voto aos 18 anos, que as mulheres obtiveram o direito de votar, o que veio a se concretizar  
no ano seguinte. Isso ocorreu a partir da aprovação do Código Eleitoral de 1932.

Disponível em: http://tse.jusbrasil.com.br. Acesso em: 14 maio 2018.

Um dos fatores que contribuíram para a efetivação da medida mencionada no texto foi a', 'E', 2.34409, 1.51378, 0.17552, NULL, 'palavras-chave'),
  -- Questão 79 · CH · Filosofia · Filosofia antiga e medieval · H23
  (2018, 79, 1, NULL, 'CH', 'Filosofia', 'Filosofia antiga e medieval', 23, 84853, 'A quem não basta pouco, nada basta.

EPICURO. **Os pensadores.** São Paulo: Abril Cultural, 1985.

Remanescente do período helenístico, a máxima apresentada valoriza a seguinte virtude:', 'C', 2.46746, 1.6304, 0.11594, NULL, 'palavras-chave'),
  -- Questão 80 · CH · História · Povos indígenas, africanos e diversidade cultural · H2
  (2018, 80, 1, NULL, 'CH', 'História', 'Povos indígenas, africanos e diversidade cultural', 2, 95528, 'Em algumas línguas de Moçambique não existe a palavra “pobre”. O indivíduo é pobre quando não tem parentes. A pobreza é a solidão, a ruptura das relações familiares que, na sociedade rural, servem de apoio à sobrevivência. Os consultores internacionais, especialistas em elaborar relatórios sobre a miséria, talvez não tenham em conta o impacto dramático da destruição dos laços familiares e das relações de entreajuda. Nações inteiras estão tornando-se “órfãs”, e a mendicidade parece ser a única via de uma agonizante sobrevivência.

COUTO, M. **E se Obama fosse africano?** & outras intervenções. Portugal: Caminho, 2009 (adaptado).

Em uma leitura que extrapola a esfera econômica, o autor associa o acirramento da pobreza à', 'B', 3.51503, 1.15937, 0.19457, NULL, 'palavras-chave'),
  -- Questão 81 · CH · Geografia · Espaço agrário, indústria e economia · H18
  (2018, 81, 1, NULL, 'CH', 'Geografia', 'Espaço agrário, indústria e economia', 18, 111802, '**TEXTO I**  
As fronteiras, ao mesmo tempo que se separam, unem e articulam, por elas passando discursos de legitimação da ordem social tanto quanto do conflito.

CUNHA, L. Terras lusitanas e gentes dos brasis: a nação e o seu retrato literário.  
**Revista Ciências Sociais**, n. 2, 2009.

**TEXTO II**  
As últimas barreiras ao livre movimento do dinheiro e das mercadorias e informação que rendem dinheiro andam de mãos dadas com a pressão para cavar novos fossos e erigir novas muralhas que barrem o movimento daqueles que em consequência perdem, física ou espiritualmente, suas raízes.

BAUMAN, Z. **Globalização**: as consequências humanas. Rio de Janeiro: Jorge Zahar, 1999.

A ressignificação contemporânea da ideia de fronteira compreende a', 'E', 2.82762, 1.76871, 0.08145, NULL, 'palavras-chave'),
  -- Questão 82 · CH · Geografia · Geografia física e questões ambientais · H29
  (2018, 82, 1, NULL, 'CH', 'Geografia', 'Geografia física e questões ambientais', 29, 111978, '**TEXTO I**  
Há mais de duas décadas, os cientistas e ambientalistas têm alertado para o fato de a água doce ser um recurso escasso em nosso planeta. Desde o começo de 2014, o Sudeste do Brasil adquiriu uma clara percepção dessa realidade em função da seca.

**TEXTO II**  
                                 **Dinâmicas atmosféricas no Brasil**

Elementos relevantes ao transporte de umidade na América do Sul a leste dos Andes pelos Jatos de Baixos Níveis (JBN), Frentes Frias (FF) e transporte de umidade do Atlântico Sul, assim como a presença da Zona de Convergência do Atlântico Sul (ZCAS), para um verão normal e para o verão seco de 2014. “A ” representa o centro da anomalia de alta pressão atmosférica.

![](/midia/enem/2018/q082/8f0a6084-2a84-4eaf-8026-cb0ac48d1a65.webp)

De acordo com as informações apresentadas, a seca de 2014, no Sudeste, teve como causa natural o(a)', 'B', 2.42169, 1.66005, 0.18248, NULL, 'palavras-chave'),
  -- Questão 83 · CH · Filosofia · Filosofia antiga e medieval · H1
  (2018, 83, 1, NULL, 'CH', 'Filosofia', 'Filosofia antiga e medieval', 1, 87110, 'Não é verdade que estão ainda cheios de velhice espiritual aqueles que nos dizem: “Que fazia Deus antes de criar o céu e a terra? Se estava ocioso e nada realizava”, dizem eles, “por que não ficou sempre assim no decurso dos séculos, abstendo-se, como antes, de toda ação? Se existiu em Deus um novo movimento, uma vontade nova para dar o ser a criaturas que nunca antes criara, como pode haver verdadeira eternidade, se n’Ele aparece uma vontade que antes não existia?”

AGOSTINHO. **Confissões**. São Paulo: Abril Cuitural, 1984.

A questão da eternidade, tal como abordada pelo autor, é um exemplo da reflexão filosófica sobre a(s)', 'D', 0.60114, 3.21465, 0.04218, NULL, 'palavras-chave'),
  -- Questão 84 · CH · Sociologia · Cidadania, Estado e direitos · H24
  (2018, 84, 1, NULL, 'CH', 'Sociologia', 'Cidadania, Estado e direitos', 24, 89639, 'Rodrigo havia sido indicado pela oposição para fiscal duma das mesas eleitorais. Pôs o revólver na cintura, uma caixa de balas no bolso e encaminhou-se para seu posto. A chamada dos eleitores começou às sete da manhã. Plantados junto da porta, os capangas do Trindade ofereciam cédulas com o nome dos candidatos  
oficiais a todos os eleitores que entravam. Estes, em sua  quase totalidade, tomavam docilmente dos papeluchos e depositavam-nos na urna, depois de assinar a autêntica. Os que se recusavam a isso tinham seus nomes  
acintosamente anotados.

VERISSIMO, E. **O tempo e o vento**. São Paulo: Globo, 2003 (adaptado)

Erico Veríssimo tematiza em obra flccional o seguinte aspecto característico da vida política durante a Primeira República:', 'C', 2.64093, 0.97084, 0.10439, NULL, 'habilidade'),
  -- Questão 85 · CH · Geografia · Espaço urbano e população · H29
  (2018, 85, 1, NULL, 'CH', 'Geografia', 'Espaço urbano e população', 29, 26427, 'Então disse: “Este é o local onde construirei. Tudo pode chegar aqui pelo Eufrates, o Tigre e uma rede de canais. Só um lugar como este sustentará o exército e a população geral”. Assim ele traçou e destinou as verbas para a sua construção, e deitou o primeiro tijolo com sua própria mão, dizendo: “Em nome de Deus, e em louvor a Ele. Construí, e que Deus vos abençoe”.

AL-TABARI, M. **Uma história dos povos árabes.** São Paulo: Cia. das Letras, 1995 (adaptado).

A decisão do califa Al-Mansur (754-775) de construir Bagdá nesse local orientou-se pela', 'A', 4.54182, 0.94711, 0.22956, NULL, 'palavras-chave'),
  -- Questão 86 · CH · Geografia · Espaço agrário, indústria e economia · H19
  (2018, 86, 1, NULL, 'CH', 'Geografia', 'Espaço agrário, indústria e economia', 19, 112013, 'A agricultura ecológica e a produção orgânica de alimentos estão ganhando relevância em diferentes partes do mundo. No campo brasileiro, também acontece o mesmo. Impulsionado especialmente pela expansão da demanda de alimentos saudáveis, o setor cresce a cada ano, embora permaneça relativamente  
marginalizado na agenda de prioridades da política agrícola praticada no país.

AQUINO, J. R.; GAZOLLA, M.; SCHNEIDER, S. In: SAMBUICHI, R. H. R. et al. (Org.). **A política nacional de agroecologia e produção orgânica no Brasil**: uma trajetória de luta pelo desenvolvimento rural sustentável. Brasília: Ipea, 2017 (adaptado).

Que tipo de intervenção do poder público no espaço rural é capaz de reduzir a marginalização produtiva apresentada no texto?', 'A', 3.4662, 1.3981, 0.16469, NULL, 'palavras-chave'),
  -- Questão 87 · CH · Sociologia · Tecnologia, mídia e sociedade · H21
  (2018, 87, 1, NULL, 'CH', 'Sociologia', 'Tecnologia, mídia e sociedade', 21, 111873, '![](/midia/enem/2018/q087/fbfb9aae-0a4f-4e62-9f06-80e6c51664bb.webp)

O anúncio publicitário da década de 1940 reforça os seguintes estereótipos atribuídos historicamente a uma suposta natureza feminina:', 'B', 1.9957, 0.71975, 0.11139, NULL, 'palavras-chave'),
  -- Questão 88 · CH · Geografia · Espaço agrário, indústria e economia · H28
  (2018, 88, 1, NULL, 'CH', 'Geografia', 'Espaço agrário, indústria e economia', 28, 88520, '![](/midia/enem/2018/q088/7f3cead2-0224-45e5-89bf-cb7b399307cb.webp)

Considerando as diferenças entre extrativismo vegetal e silvicultura, a variação das curvas do gráfico foi influenciada pela tendência de', 'C', 1.44874, 2.04777, 0.21786, NULL, 'palavras-chave'),
  -- Questão 89 · CH · Geografia · Geografia física e questões ambientais · H30
  (2018, 89, 1, NULL, 'CH', 'Geografia', 'Geografia física e questões ambientais', 30, 112122, 'No início da década de 1990, dois biólogos importantes, Redford e Robinson, produziram um modelo largamente aceito de “produção sustentável” que previa quantos indivíduos de cada espécie poderiam ser caçados de forma  
sustentável baseado nas suas taxas de reprodução. Os seringueiros do Alto Juruá tinham um modelo diferente: a quem lhes afirmava que estavam caçando acima do sustentável (dentro do modelo), eles diziam que não, que o nível da caça dependia da existência de áreas de refúgio em que ninguém caçava. Ora, esse acabou sendo o modelo batizado de “fonte-ralo” proposto dez anos após o primeiro por Novaro, Bodmer e o próprio Redford e que suplantou o modelo anterior.

CUNHA, M. C. **Revista USP**, n. 75, set.-nov. 2007.

No contexto da produção científlca, a necessidade de reconstrução desse modelo, conforme exposto no texto, foi
determinada pelo confronto com um(a)', 'D', 2.14361, 2.00995, 0.17873, NULL, 'habilidade'),
  -- Questão 90 · CH · Sociologia · Cidadania, Estado e direitos · H24
  (2018, 90, 1, NULL, 'CH', 'Sociologia', 'Cidadania, Estado e direitos', 24, 89113, 'Um dos teóricos da democracia moderna, Hans Kelsen, considera elemento essencial da democracia real (não da democracia ideal, que não existe em lugar algum) o método da seleção dos líderes, ou seja, a eleição. Exemplar, neste sentido, é a afirmação de um juiz da Corte Suprema dos Estados Unidos, por ocasião de uma eleição de 1902: “A cabine eleitoral é o templo das instituições americanas, onde cada um de nós é um sacerdote, ao qual é confiada a guarda da arca da aliança e cada um oficia do seu próprio altar^’.

BOBBIO, N. **Teoria geral da política**. Rio de Janeiro: EIsevier, 2000 (adaptado)

As metáforas utilizadas no texto referem-se a uma concepção de democracia fundamentada no(a)', 'E', 2.42215, 1.58606, 0.13283, NULL, 'palavras-chave'),
  -- Questão 91 · CN · Física · Ondas, óptica e radiação · H2
  (2018, 91, 2, NULL, 'CN', 'Física', 'Ondas, óptica e radiação', 2, 111456, 'Pesquisas demonstram que nanodispositivos baseados em movimentos de dimensões atômicas, induzidos por luz, poderão ter aplicações em tecnologias futuras, substituindo micromotores, sem a necessidade de componentes mecânicos. Exemplo de movimento molecular induzido pela luz pode ser observado pela flexão de uma lâmina delgada de silício, ligado a um polímero de azobenzeno e a um material suporte, em dois comprimentos de onda, conforme ilustrado na figura. Com a aplicação de luz ocorrem reações reversíveis da cadeia do polímero, que promovem o movimento observado:

TOMA, H. E. A nanotecnologia das moléculas. **Química Nova na Escola**, n.21, maio 2005 (adaptado).

![](/midia/enem/2018/q091/5fcb47b9-374a-479e-9eee-75f09cad44e0.webp)

O fenômeno de movimento molecular, promovido pela incidência de luz, decorre do(a)', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 92 · CN · Química · Química orgânica · H23
  (2018, 92, 2, NULL, 'CN', 'Química', 'Química orgânica', 23, 87205, 'O carro flex é uma realidade no Brasil. Estes veículos estão equipados com motor que tem a capacidade de funcionar com mais de um tipo de combustível. No entanto, as pessoas que têm esse tipo de veículo, na hora  
do abastecimento, têm sempre a dúvida: álcool ou gasolina? Para avaliar o consumo desses combustíveis, realizou-se um percurso com um veículo flex, consumindo 40 itros de gasolina e no percurso de volta utilizou-se etanol.  
Foi considerado o mesmo consumo de energia tanto no percurso de ida quanto no de volta.  
O quadro resume alguns dados aproximados sobre esses combustíveis.

![](/midia/enem/2018/q092/dbca9c70-1b1f-40c6-bd47-f112330a2434.webp)

O volume de etanol combustível, em litro, consumido no percurso de volta é mais próximo de', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 93 · CN · Química · Oxirredução, eletroquímica e termoquímica · H21
  (2018, 93, 2, NULL, 'CN', 'Química', 'Oxirredução, eletroquímica e termoquímica', 21, 39342, 'Em 1938 o arqueólogo alemão WIlhelm Kõnlg, diretor do Museu Nacional do Iraque, encontrou um objeto estranho na coleção da Instituição, que poderia ter sido usado como uma pilha, similar às utilizadas em nossos dias. A suposta pilha, datada de cerca de 200 a.C., é constituída de um pequeno vaso de barro (argila) no qual foram instalados um tubo de cobre, uma barra de ferro (aparentemente corroída por ácido) e uma tampa de betume (asfalto), conforme ilustrado. Considere os potenciais-padrão de redução: ![](/midia/enem/2018/q093/b9cacad0-bd0f-4c9c-a539-097198f78992.webp) (Fe^+|Fe) = -0,4: 4 V; ![](/midia/enem/2018/q093/a2d465d2-1101-4bc0-96fa-4f94351e7231.webp) (H+|H.) = 0,00 V; e  ![](/midia/enem/2018/q093/14c1be60-1df5-48fa-955e-327fdafaa9d9.webp) (Cu^+|Cu) = +0,34 V.

![](/midia/enem/2018/q093/2d6cb023-415e-4783-9191-d152fd1ea94b.webp)

Nessa suposta pilha, qual dos componentes atuaria como cátodo?', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 94 · CN · Biologia · Fisiologia humana e animal · H14
  (2018, 94, 2, NULL, 'CN', 'Biologia', 'Fisiologia humana e animal', 14, 111635, 'Anabolismo e catabolismo são processos celulares antagônicos, que são controlados principalmente pela ação hormonal. Por exemplo, no fígado a insulina atua como um hormônio com ação anabólica, enquanto o glucagon tem ação catabólica e ambos são secretados em resposta ao nível de glicose sanguínea.

Em caso de um indivíduo com hipoglicemia, o hormônio citado que atua no catabolismo induzirá o organismo a', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 95 · CN · Química · Materiais, ligações e propriedades · H19
  (2018, 95, 2, NULL, 'CN', 'Química', 'Materiais, ligações e propriedades', 19, 111630, 'Usando um densímetro cuja menor divisão da escala, isto é, a diferença entre duas marcações consecutivas, é de![](/midia/enem/2018/q095/221ac205-3bf4-44f3-94b2-cfbb48f32dd2.webp), um estudante realizou um teste de densidade: colocou este instrumento na água pura e observou que ele atingiu o repouso na posição mostrada.

![](/midia/enem/2018/q095/5dd87fcf-3266-487c-99d9-b8a06b4c39ad.webp)

Em dois outros recipientes A e B contendo 2 litros de água pura, em cada um, ele adicionou 100 g e 200 g de NaCl, respectivamente.
Quando o cloreto de sódio é adicionado à água pura ocorre sua dissociação formando os íons e . Considere que esses íons ocupam os espaços
intermoleculares na solução.
Nestes recipientes, a posição de equilíbrio do densímetro
está representada em:', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 96 · CN · Biologia · Citologia e bioquímica · H14
  (2018, 96, 2, NULL, 'CN', 'Biologia', 'Citologia e bioquímica', 14, 61264, 'Para serem absorvidos pelas células do intestino humano, os lipídios ingeridos precisam ser primeiramente emulsificados. Nessa etapa da digestão, torna-se necessária a ação dos ácidos biliares, visto que os lipídios apresentam uma natureza apoiar e são insolúveis em água.

Esses ácidos atuam no processo de modo a', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 97 · CN · Física · Eletricidade e magnetismo · H21
  (2018, 97, 2, NULL, 'CN', 'Física', 'Eletricidade e magnetismo', 21, 11526, 'A tecnologia de comunicação da etiqueta RFID (chamada de etiqueta inteligente) é usada há anos para rastrear gado, vagões de trem, bagagem aérea e carros nos pedágios. Um modelo mais barato dessas etiquetas pode funcionar sem baterias e é constituído por três componentes: um microprocessador de silício; uma bobina de metal, feita de cobre ou de alumínio, que é enrolada em um padrão circular; e um encapsulador, que é um material de vidro ou polímero envolvendo o microprocessador e a bobina. Na presença de um campo de radiofrequência gerado pelo leitor, a etiqueta transmite sinais. A distância de leitura é determinada pelo tamanho da bobina e pela potência da onda de rádio emitida pelo leitor.

Disponível em: http://eletronicos.hsw.uol.com.br. Acesso em: 27 fev. 2012 (adaptado)

A etiqueta funciona sem pilhas porque o campo', 'C', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 98 · CN · Biologia · Ecologia e meio ambiente · H4
  (2018, 98, 2, NULL, 'CN', 'Biologia', 'Ecologia e meio ambiente', 4, 111506, 'Corredores ecológicos visam mitigar os efeitos da fragmentação dos ecossistemas promovendo a ligação entre diferentes áreas, com o objetivo de proporcionar o deslocamento de animais, a dispersão de sementes e o aumento da cobertura vegetal. São instituídos com base em informações como estudos sobre o deslocamento de espécies, sua área de vida (área necessária para o suprimento de suas necessidades vitais e reprodutivas) e a distribuição de suas populações.

Disponível em: www.mma.gov.br. Acesso em: 30 nov. 2017 (adaptado).

Nessa estratégia, a recuperação da biodiversidade é efetiva porque', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 99 · CN · Química · Transformações e reações químicas · H6
  (2018, 99, 2, NULL, 'CN', 'Química', 'Transformações e reações químicas', 6, 111408, 'A identificação de riscos de produtos perigosos para o transporte rodoviário é obrigatória e realizada por meio da sinalização composta por um painel de segurança, de cor alaranjada, e um rótulo de risco. As informações inseridas no painel de segurança e no rótulo de risco, conforme determina a legislação, permitem que se identifique o produto transportado e os perigos a ele associados.

A sinalização mostrada identifica uma substância que está sendo transportada em um caminhão.

![](/midia/enem/2018/q099/8e53b4cc-eb8c-4b19-bc30-da15e9d6dc2f.webp)

Os três algarismos da parte superior do painel indicam o “Número de risco”. O número 268 indica tratar-se de um gás (2), tóxico (6) e corrosivo (8). Os quatro dígitos da parte inferior correspondem ao “Número ONU”, que identifica o produto transportado.

BRASIL. **Resolução n. 420**, de 12/02/2004, da Agência Nacional de Transportes Terrestres (ANTT)/Ministério dos Transportes (adaptado).

ABNT. **NBR 7500**: identificação para o transporte terrestre, manuseio, movimentação e  
armazenamento de produtos. Rio de Janeiro, 2004 (adaptado).

Considerando a identificação apresentada no caminhão, o código 1005 corresponde à substância', 'C', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 100 · CN · Biologia · Citologia e bioquímica · H15
  (2018, 100, 2, NULL, 'CN', 'Biologia', 'Citologia e bioquímica', 15, 66646, 'No ciclo celular atuam moléculas reguladoras. Dentre elas, a proteína p53 é ativada em resposta a mutações no DNA, evitando a progressão do ciclo até que os danos sejam reparados, ou induzindo a célula ã autodestruição.

ALBERTS, B. et ai. **Fundamentos da biologia celular.** Porto Alegre: Artmed, 2011 (adaptado).

A ausência dessa proteína poderá favorecer a', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 101 · CN · Biologia · Ecologia e meio ambiente · H28
  (2018, 101, 2, NULL, 'CN', 'Biologia', 'Ecologia e meio ambiente', 28, 12591, 'O deserto é um bioma que se localiza em regiões de pouca umidade. A fauna é, predominantemente, composta por animais roedores, aves, répteis e artrópodes.

Uma adaptação, associada a esse bioma, presente nos seres vivos dos grupos citados é o(a)', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 102 · CN · Química · Cinética e equilíbrio químico · H19
  (2018, 102, 2, NULL, 'CN', 'Química', 'Cinética e equilíbrio químico', 19, 67958, 'O sulfeto de mercúrio(ll) foi usado como pigmento vermelho para pinturas de quadros e murais. Esse pigmento, conhecido como _vermilion_, escurece com o passar dos anos, fenômeno cuja origem é alvo de pesquisas. Aventou-se a hipótese de que o _vermilion_ seja decomposto sob a ação da luz, produzindo uma fina camada de mercúrio metálico na superfície. Essa reação seria catalisada por íon cloreto presente na umidade do ar

WOGAN, T. **Mercury’s Dark Influence on Art.** Disponível em: www.chemistryworld.com. Acesso em: 26 abr. 2018 (adaptado).

Segundo a hipótese proposta, o íon cloreto atua na decomposição fotoquímica do vermilion', 'C', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 103 · CN · Física · Ondas, óptica e radiação · H1
  (2018, 103, 2, NULL, 'CN', 'Física', 'Ondas, óptica e radiação', 1, 82306, 'O sonorizador é um dispositivo físico implantado sobre a superfície de uma rodovia de modo que provoque uma trepidação e ruído quando da passagem de um veículo sobre ele, alertando para uma situação atípica à frente, como obras, pedágios ou travessia de pedestres.

Ao passar sobre os sonorizadores, a suspensão do veículo sofre vibrações que produzem ondas sonoras, resultando em um barulho peculiar. Considere um veículo que passe com velocidade constante igual a 108 km/h  sobre um sonorizador cujas faixas são separadas por uma distância de 8 cm.

Disponível em: www.denatran.gov.br. Acesso em: 2 set. 2015 (adaptado).

A frequência da vibração do automóvel percebida pelo condutor durante a passagem nesse sonorizador é mais próxima de', 'C', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 104 · CN · Física · Mecânica: movimento e forças · H18
  (2018, 104, 2, NULL, 'CN', 'Física', 'Mecânica: movimento e forças', 18, 60359, 'As pessoas que utilizam objetos cujo princípio de funcionamento é o mesmo do das alavancas aplicam uma força, chamada de força potente, em um dado ponto da barra, para superar ou equilibrar uma segunda força, chamada de resistente, em outro ponto da barra. Por causa das diferentes distâncias entre os pontos de aplicação das forças, potente e resistente, os seus efeitos também são diferentes. Afigura mostra alguns exemplos desses objetos.

![](/midia/enem/2018/q104/8ce5728c-b0b2-4dc8-b70a-e1342e906abc.webp)

Em qual dos objetos a força potente é maior que a força resistente?', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 105 · CN · Química · Modelos atômicos e tabela periódica · H26
  (2018, 105, 2, NULL, 'CN', 'Química', 'Modelos atômicos e tabela periódica', 26, 111394, 'Na mitologia grega, Nióbia era a filha de Tãntalo, dois personagens conhecidos pelo sofrimento. O elemento químico de número atômico (Z) igual a 41 tem propriedades químicas e físicas tão parecidas com as do elemento de número atômico 73 que chegaram a ser confundidos.  
Por isso, em homenagem a esses dois personagens da mitologia grega, foi conferido a esses elementos os nomes de nióbio (Z = 41) e tãntalo (Z = 73). Esses dois elementos químicos adquiriram grande importância econômica na metalurgia, na produção de supercondutores e em outras aplicações na indústria de ponta, exatamente pelas propriedades químicas e físicas comuns aos dois.

KEAN, S. **A colher que desaparece:** e outras histórias reais de loucura, amor e morte a partir dos elementos químicos. Rio de Janeiro: Zahar, 2011 (adaptado).

A importância econômica e tecnológica desses elementos, pela similaridade de suas propriedades químicas e físicas, deve-se a', 'C', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 106 · CN · Biologia · Botânica e diversidade dos seres vivos · H17
  (2018, 106, 2, NULL, 'CN', 'Biologia', 'Botânica e diversidade dos seres vivos', 17, 62499, 'O processo de formação de novas espécies é lento e repleto de nuances e estágios intermediários, havendo uma diminuição da viabilidade entre cruzamentos. Assim, plantas originalmente de uma mesma espécie que não cruzam mais entre si podem ser consideradas como uma espécie se diferenciando. Um pesquisador realizou cruzamentos entre nove populações — denominadas de acordo com a localização onde são encontradas — de uma espécie de orquídea (_Epidendrum denticulatum_). No diagrama estão os resultados dos cruzamentos entre as populações.  
Considere que o doador fornece o pólen para o receptor

FIORAVANTI, C. Os primeiros passos de novas espécies: plantas e animais se diferenciam por meio de mecanismos surpreendentes. **Pesquisa Fapesp**, out. 2013 (adaptado).

![](/midia/enem/2018/q106/063ee41c-e579-4b75-b0df-878aa83a732e.webp)

Em populações de quais localidades se observa um processo de especiação evidente?', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 107 · CN · Biologia · Botânica e diversidade dos seres vivos · H11
  (2018, 107, 2, NULL, 'CN', 'Biologia', 'Botânica e diversidade dos seres vivos', 11, 88496, 'O cruzamento de duas espécies da família das Anonáceas, a cherimoia (_Annona cherimola_) com a fruta-pinha (_Annona squamosa_), resultou em uma planta híbrida denominada de atemoia. Recomenda-se que o seu plantio seja por meio de enxertia.

Um dos benefícios dessa forma de plantio é a', 'C', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 108 · CN · Física · Eletricidade e magnetismo · H5
  (2018, 108, 2, NULL, 'CN', 'Física', 'Eletricidade e magnetismo', 5, 43554, 'Ao pesquisar um resistor feito de um novo tipo de material, um cientista observou o comportamento mostrado no gráico tensão _versus_ corrente.

![](/midia/enem/2018/q108/24817521-13ac-4999-a992-3c2380ec7141.webp)

Após a análise do gráfico, ele concluiu que a tensão em função da corrente é dada pela equação 
O gráfico da resistência elétrica (R) do resistor em função
da corrente (i) é', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 109 · CN · Química · Química orgânica · H8
  (2018, 109, 2, NULL, 'CN', 'Química', 'Química orgânica', 8, 76029, 'A hidroxilamina ![](/midia/enem/2018/q109/66c4ffd0-6613-4eeb-814b-bbc1af14dc03.webp) é extremamente reativa em reações de substituição nucleofílica, justificando sua utilização em diversos processos. A reação de substituição nucleofílica entre o anidrido acético e a hidroxilamina está representada.

![](/midia/enem/2018/q109/c76a25db-af2f-4985-8997-70ef8cd8ee8c.webp)

O produto A é favorecido em relação ao B, por um fator de![](/midia/enem/2018/q109/2c759bdf-637c-482b-9454-e0e5763ddfba.webp). Em um estudo de possível substituição do uso de hidroxilamina, foram testadas as moléculas numeradas de 1 a 5.

![](/midia/enem/2018/q109/d38bf50f-c0b3-47ab-9561-6d571044de07.webp)

Dentre as moléculas testadas, qual delas apresentou menor reatividade?', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 110 · CN · Biologia · Genética e biotecnologia · H3
  (2018, 110, 2, NULL, 'CN', 'Biologia', 'Genética e biotecnologia', 3, 111533, 'Um estudante relatou que o mapeamento do DNA da cevada foi quase todo concluído e seu código genético desvendado. Chamou atenção para o número de genes que compõem esse código genético e que a semente da cevada, apesar de pequena, possui um genoma mais complexo que o humano, sendo boa parte desse código constituída de sequências repetidas. Nesse contexto, o conceito de código genético está abordado de forma equivocada.

Cientificamente esse conceito é definido como', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 111 · CN · Biologia · Ecologia e meio ambiente · H28
  (2018, 111, 2, NULL, 'CN', 'Biologia', 'Ecologia e meio ambiente', 28, 87724, 'A polinização, que viabiliza o transporte do grão de pólen de uma planta até o estigma de outra, pode ser realizada biótica ou abioticamente. Nos processos abióticos, as plantas dependem de fatores como o vento e a água.

A estratégia evolutiva que resulta em polinização mais eficiente quando esta depende do vento é o(a)', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 112 · CN · Física · Eletricidade e magnetismo · H5
  (2018, 112, 2, NULL, 'CN', 'Física', 'Eletricidade e magnetismo', 5, 89518, 'Muitos _smartphones_ e _tablets_ não precisam mais de teclas, uma vez que todos os comandos podem ser dados ao se pressionar a própria tela. Inicialmente essa tecnologia foi proporcionada por meio das telas resistivas, formadas basicamente por duas camadas de material condutor transparente que não se encostam até que alguém as pressione, modificando a resistência total do circuito de acordo com o ponto onde ocorre o toque.

A imagem é uma simplificação do circuito formado pelas placas, em que **A** e **B** representam pontos onde o circuito pode ser fechado por meio do toque

![](/midia/enem/2018/q112/fe59e8fd-4175-4ab2-b2f5-3928a9780c42.webp)

Qual é a resistência equivalente no circuito provocada por um toque que fecha o circuito no ponto A?', 'C', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 113 · CN · Biologia · Citologia e bioquímica · H2
  (2018, 113, 2, NULL, 'CN', 'Biologia', 'Citologia e bioquímica', 2, 111653, 'Companhias que fabricam jeans usam cloro para o clareamento, seguido de lavagem. Algumas estão substituindo o cloro por substâncias ambientalmente mais seguras como peróxidos, que podem ser degradados por enzimas chamadas peroxidases. Pensando nisso, pesquisadores inseriram genes codificadores de peroxidases em leveduras cultivadas nas condições de clareamento e lavagem dos _jeans_ e selecionaram as sobreviventes para produção dessas enzimas.

TORTORA, G. J.; FUNKE, B. R.; CASE, C. L. **Microbiologia**. Rio de Janeiro: Artmed, 2016 (adaptado).

Nesse caso, o uso dessas leveduras modificadas objetiva', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 114 · CN · Química · Transformações e reações químicas · H25
  (2018, 114, 2, NULL, 'CN', 'Química', 'Transformações e reações químicas', 25, 59858, 'Por meio de reações químicas que envolvem carboidratos, lipídeos e proteínas, nossas células obtêm energia e produzem gás carbônico e água. A oxidação da glicose no organismo humano libera energia, conforme ilustra a equação química, sendo que aproximadamente 40% dela é disponibilizada para atividade muscular.

![](/midia/enem/2018/q114/b62114db-3b79-4fb5-a23e-59488db9d92c.webp)

Na oxidação de 1,0 grama de glicose, a energia obtida para atividade muscular, em quilojoule, é mais próxima de', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 115 · CN · Física · Eletricidade e magnetismo · H23
  (2018, 115, 2, NULL, 'CN', 'Física', 'Eletricidade e magnetismo', 23, 86222, 'Alguns peixes, como o poraquê, a enguia-elétrica da Amazônia, podem produzir uma corrente elétrica quando se encontram em perigo. Um poraquê de 1 metro de comprimento, em perigo, produz uma corrente em torno de 2 ampères e uma voltagem de 600 volts.

O quadro apresenta a potência aproximada de  
equipamentos elétricos.

![](/midia/enem/2018/q115/90c1db98-dd8a-4239-bd75-ae54ba9335aa.webp)

O equipamento elétrico que tem potência similar àquela produzida por esse peixe em perigo é o(a)', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 116 · CN · Física · Eletricidade e magnetismo · H22
  (2018, 116, 2, NULL, 'CN', 'Física', 'Eletricidade e magnetismo', 22, 76034, 'Células solares à base de![](/midia/enem/2018/q116/2d27898b-8b13-4d5b-bb48-e79640308974.webp) sensibilizadas por corantes (S) são promissoras e poderão vir a substituir as células de silício. Nessas células, o corante adsorvido sobre o ![](/midia/enem/2018/q116/6e7c4773-4fd4-43cf-baae-47d2e874e74c.webp) é responsável por absorver a energia luminosa ![](/midia/enem/2018/q116/9a3c2e7d-6301-4343-bb7c-cd88c3bedc79.webp), e o corante excitado (S\*) é capaz de transferir elétrons para o ![](/midia/enem/2018/q116/c41d5271-b539-48b4-b4b1-118459e8e8e0.webp). Um esquema dessa célula e os processos envolvidos estão ilustrados na figura. A conversão de energia solar em elétrica ocorre por meio da sequência de reações apresentadas.

![](/midia/enem/2018/q116/53bc5276-aff8-461d-9dfc-57f3d1fe0731.webp)

A reação 3 é fundamental para o contínuo funcionamento da célula solar, pois', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 117 · CN · Biologia · Citologia e bioquímica · H29
  (2018, 117, 2, NULL, 'CN', 'Biologia', 'Citologia e bioquímica', 29, 82909, 'O nível metabólico de uma célula pode ser determinado pela taxa de síntese de RNAs e proteínas, processos dependentes de energia. Essa diferença na taxa de síntese de biomoléculas é refletida na abundância e características morfológicas dos componentes celulares. Em uma empresa de produção de hormônios proteicos a partir do cultivo de células animais, um pesquisador deseja selecionar uma linhagem com o metabolismo de síntese mais elevado, dentre as cinco esquematizadas na figura.

![](/midia/enem/2018/q117/4b3d2a34-a1a5-4b5f-8293-7653201b3b7b.webp)

Qual linhagem deve ser escolhida pelo pesquisador?', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 118 · CN · Física · Energia, trabalho e potência · H17
  (2018, 118, 2, NULL, 'CN', 'Física', 'Energia, trabalho e potência', 17, 12199, 'Alguns materiais sólidos são compostos por átomos que interagem entre si formando ligações que podem ser covalentes, iônicas ou metálicas. A figura apresenta a energia potencial de ligação em função da distância interatômica em um sólido cristalino. Analisando essa figura, observa-se que, na temperatura de zero kelvin, a distância de equilíbrio da ligação entre os átomos ![](/midia/enem/2018/q118/c3a08a34-5f0d-4c3b-b059-fd9e900a0058.webp) corresponde ao valor mínimo de energia potencial. Acima dessa temperatura, a energia térmica fornecida aos átomos aumenta sua energia cinética e faz com que eles oscilem em torno de uma posição de equilíbrio média (círculos cheios), que é diferente para cada temperatura. A distância de ligação pode variar sobre toda a extensão das linhas horizontais, identificadas com o valor da temperatura, de ![](/midia/enem/2018/q118/49d99020-413d-488e-ac43-e1432472a2d3.webp) a ![](/midia/enem/2018/q118/323c4fa7-5454-4c32-9106-8d1661e599db.webp), (temperaturas crescentes).

![](/midia/enem/2018/q118/16ce5a8c-32e1-4d14-8099-e826813bad45.webp)

O deslocamento observado na distância média revela o fenômeno da', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 119 · CN · Biologia · Saúde e doenças · H30
  (2018, 119, 2, NULL, 'CN', 'Biologia', 'Saúde e doenças', 30, 111720, 'A utilização de extratos de origem natural tem recebido a atenção de pesquisadores em todo o mundo, principalmente nos países em desenvolvimento que são altamente acometidos por doenças infecciosas e parasitárias. Um bom exemplo dessa utilização são os produtos de origem botânica que combatem insetos.

O uso desses produtos pode auxiliar no controle da', 'C', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 120 · CN · Física · Ondas, óptica e radiação · H6
  (2018, 120, 2, NULL, 'CN', 'Física', 'Ondas, óptica e radiação', 6, 111395, 'Nos manuais de instalação de equipamentos de som há o alerta aos usuários para que observem a correta polaridade dos fios ao realizarem as conexões das caixas de som. As figuras ilustram o esquema de conexão das caixas de som de um equipamento de som mono, no qual os alto-falantes emitem as mesmas ondas. No primeiro caso, a ligação obedece às especificações do fabricante e no segundo mostra uma ligação na qual a polaridade está invertida.

![](/midia/enem/2018/q120/e403cea9-6388-436a-b720-04624eb01c32.webp)

O que ocorre com os alto-falantes E e D se forem conectados de acordo com o segundo esquema?', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 121 · CN · Química · Materiais, ligações e propriedades · H27
  (2018, 121, 2, NULL, 'CN', 'Química', 'Materiais, ligações e propriedades', 27, 111414, 'O manejo adequado do solo possibilita a manutenção de sua fertilidade à medida que as trocas de nutrientes entre matéria orgânica, água, solo e o ar são mantidas para garantir a produção. Algumas espécies iônicas de alumínio são tóxicas, não só para a planta, mas para muitos organismos como as bactérias responsáveis pelas transformações no ciclo do nitrogênio. O alumínio danifica as membranas das células das raízes e restringe a expansão de suas paredes, com isso, a planta não cresce adequadamente. Para promover benefícios para a produção agrícola, é recomendada a remediação do solo utilizando calcário ![](/midia/enem/2018/q121/be0e44ab-e93f-421a-9834-2ca269bffbe2.webp)

BRADY, N. C.; WEIL, R. R. **Elementos da natureza e propriedades dos solos**. Porto Alegre: Bookman, 2013 (adaptado)

Essa remediação promove no solo o(a)', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 122 · CN · Física · Mecânica: movimento e forças · H7
  (2018, 122, 2, NULL, 'CN', 'Física', 'Mecânica: movimento e forças', 7, 111761, 'Visando a melhoria estética de um veículo, o vendedor de uma loja sugere ao consumidor que ele troque as rodas de seu automóvel de aro 15 polegadas para aro 17 polegadas, o que corresponde a um diâmetro maior do conjunto roda e pneu.

Duas consequências provocadas por essa troca de
aro são:', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 123 · CN · Biologia · Ecologia e meio ambiente · H9
  (2018, 123, 2, NULL, 'CN', 'Biologia', 'Ecologia e meio ambiente', 9, 111637, 'As células e os organismos precisam realizar trabalho para permanecerem vivos e se reproduzirem. A energia metabólica necessária para a realização desse trabalho é oriunda da oxidação de combustíveis, gerados no ciclo do carbono, por meio de processos capazes de interconverter diferentes formas da energia.

![](/midia/enem/2018/q123/3977558a-4f02-4074-8df4-aaba2d29cf9c.webp)

Nesse ciclo, a formação de combustíveis está vinculada à conversão de energia', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 124 · CN · Química · Química orgânica · H12
  (2018, 124, 2, NULL, 'CN', 'Química', 'Química orgânica', 12, 111612, 'O petróleo é uma fonte de energia de baixo custo e de larga utilização como matéria-prima para uma grande variedade de produtos. É um óleo formado de várias substâncias de origem orgânica, em sua maioria hidrocarbonetos de diferentes massas molares.

São utilizadas técnicas de separação para obtenção dos componentes comercializáveis do petróleo.  
Além disso, para aumentar a quantidade de frações comercializáveis, otimizando o produto de origem fóssil, utiliza-se o processo de craqueamento.

O que ocorre nesse processo?', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 125 · CN · Física · Ondas, óptica e radiação · H1
  (2018, 125, 2, NULL, 'CN', 'Física', 'Ondas, óptica e radiação', 1, 111463, 'Afigura representa um prisma óptico, constituído de um material transparente, cujo índice de refração é crescente com a frequência da luz que sobre ele incide. Um feixe luminoso, composto por luzes vermelha, azul e verde, incide na face A, emerge na face B e, após ser refletido por um espelho. Incide num flime para fotografia colorida, revelando três pontos.

![](/midia/enem/2018/q125/faf4306c-e3a9-448e-9c71-e0e9cf89cf0f.webp)

Observando os pontos luminosos revelados no flime, de baixo para cima, constatam-se as seguintes cores:', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 126 · CN · Química · Química orgânica · H10
  (2018, 126, 2, NULL, 'CN', 'Química', 'Química orgânica', 10, 111411, 'Tensoativos são compostos orgânicos que possuem comportamento anfifílico. Isto é, possuem duas regiões,  
uma hidrofóbica e outra hidrofílica. O principal tensoativo aniônico sintético surgiu na década de 1940 e teve grande  
aceitação no mercado de detergentes em razão do melhor desempenho comparado ao do sabão. No entanto, o uso desse produto provocou grandes problemas ambientais, dentre eles a resistência ã degradação biológica, por causa dos diversos carbonos terciários na cadela que compõe a porção hidrofóbica desse tensoativo aniônico. As ramificações na cadela dificultam sua degradação, levando ã persistência no melo ambiente por longos períodos. Isso levou a sua substituição na maioria dos países por tensoativos biodegradáveis, ou seja, com cadeias alquílicas lineares.

PENTEADO, J. C. P.; EL SEOUD, O. A.; CARVALHO, L. R. F. \[…\]: uma abordagem ambiental e analítica. **Química Nova**, n. 5, 2006 (adaptado).

Qual a fórmula estrutural do tensoativo persistente no ambiente mencionado no texto?', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 127 · CN · Biologia · Botânica e diversidade dos seres vivos · H13
  (2018, 127, 2, NULL, 'CN', 'Biologia', 'Botânica e diversidade dos seres vivos', 13, 97446, 'Considere, em um fragmento ambiental, uma árvore matriz com frutos (M) e outras cinco que produziram flores e são apenas doadoras de pólen (DP1, DP2, DP3, DP4 e DP5). Foi excluída a capacidade de autopolinização das árvores. Os genótipos da matriz, da semente (S1) e das prováveis fontes de pólen foram obtidos pela análise de dois locos (loco A e loco B) de marcadores de DNA, conforme a figura.

![](/midia/enem/2018/q127/df359b30-1d9a-49fd-859e-e609f90c2f0f.webp)

A progênie S1 recebeu o pólen de qual doadora?', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 128 · CN · Física · Mecânica: movimento e forças · H3
  (2018, 128, 2, NULL, 'CN', 'Física', 'Mecânica: movimento e forças', 3, 111564, 'Em desenhos animados é comum vermos a personagem tentando impulsionar um barco soprando ar contra a vela para compensar a falta de vento. Algumas vezes usam o próprio fôlego, foles ou ventiladores. Estudantes de um laboratório didático resolveram investigar essa possibilidade. Para isso, usaram dois pequenos carros de plástico, **A** e **B**, instalaram sobre estes pequenas ventoinhas e fixaram verticalmente uma cartolina de curvatura  
parabólica para desempenhar uma função análoga á vela de um barco. No carro **B** inverteu-se o sentido da ventoinha e manteve-se a vela, a fim de manter as características físicas do barco, massa e formato da cartolina. As figuras representam os carros produzidos. A montagem do carro **A** busca simular a situação dos desenhos  
animados, pois a ventoinha está direcionada para a vela.

![](/midia/enem/2018/q128/d495fbfc-cf80-4e39-b7c7-6f0535ddac0a.webp)

Com os carros orientados de acordo com as figuras, os estudantes ligaram as ventoinhas, aguardaram o fluxo de ar ficar permanente e determinaram os módulos das velocidades médias dos carros ![](/midia/enem/2018/q128/05a5be22-7db9-49d7-bfef-aa2c714bdfad.webp) e ![](/midia/enem/2018/q128/db724714-6e79-48e0-b29d-63add6f356cc.webp) para o mesmo intervalo de tempo.

A respeito das intensidades das velocidades médias e do sentido de movimento do carro A, os estudantes observaram que:', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 129 · CN · Física · Ondas, óptica e radiação · H22
  (2018, 129, 2, NULL, 'CN', 'Física', 'Ondas, óptica e radiação', 22, 27417, 'Muitos primatas, incluindo nós humanos, possuem visão tricromática: têm três pigmentos visuais na retina sensíveis à luz de uma determinada faixa de comprimentos de onda. Informalmente, embora os pigmentos em si não possuam cor, estes são conhecidos como pigmentos“azul”, “verde” e “vermelho” e estão associados ã cor que causa grande excitação (ativação). A sensação que temos ao observar um objeto colorido decorre da ativação relativa dos três pigmentos. Ou seja, se estimulássemos a retina com uma luz na faixa de 530 nm (retângulo I no gráfico), não excitaríamos o pigmento “azul”, o pigmento “verde” seria ativado ao máximo e o “vermelho” seria ativado em aproximadamente 75%, e Isso nos daria a sensação de ver uma cor amarelada. Já uma luz na faixa de comprimento de onda de 600 nm (retângulo II) estimularia o pigmento “verde” um pouco e o “vermelho” em cerca de 75%, e Isso nos daria a sensação de ver laranja-avermelhado. No entanto, há características genéticas presentes em alguns indivíduos, conhecidas coletivamente como Daltonismo, em que um ou mais pigmentos não funcionam perfeitamente.

![](/midia/enem/2018/q129/9bee0ff0-7f58-4c46-be40-3e206588848a.webp)

Caso estimulássemos a retina de um indivíduo com essa característica, que não possuísse o pigmento conhecido como “verde”, com as luzes de 530 nm e 600 nm na mesma intensidade luminosa, esse indivíduo seria incapaz de', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 130 · CN · Química · Modelos atômicos e tabela periódica · H24
  (2018, 130, 2, NULL, 'CN', 'Química', 'Modelos atômicos e tabela periódica', 24, 40203, 'O grafeno é uma forma alotrópica do carbono constituído por uma folha planar (arranjo bidimensional) de átomos de carbono compactados e com a espessura de apenas um átomo. Sua estrutura é hexagonal, conforme a figura.

![](/midia/enem/2018/q130/f157dd85-9329-4b99-b81a-87bcc30eddad.webp)

Nesse arranjo, os átomos de carbono possuem hibridação', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 131 · CN · Física · Mecânica: movimento e forças · H20
  (2018, 131, 2, NULL, 'CN', 'Física', 'Mecânica: movimento e forças', 20, 17449, 'Um projetista deseja construir um brinquedo que lance um pequeno cubo ao longo de um trilho horizontal, e o dispositivo precisa oferecer a opção de mudar a velocidade de lançamento. Para isso, ele utiliza uma mola e um trilho onde o atrito pode ser desprezado, conforme a figura.

![](/midia/enem/2018/q131/03a1218e-507e-4616-ab2e-207b26d46671.webp)

Para que a velocidade de lançamento do cubo seja aumentada quatro vezes, o projetista deve', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 132 · CN · Química · Soluções, ácidos, bases e sais · H24
  (2018, 132, 2, NULL, 'CN', 'Química', 'Soluções, ácidos, bases e sais', 24, 46621, 'As abelhas utilizam a sinalização química para distinguir a abelha-rainha de uma operária, sendo capazes de reconhecer diferenças entre moléculas. A rainha produz o sinalizador químico conhecido como ácido _9-hidroxidec-2-enoico_, enquanto as abelhas-operárias produzem ácido _10-hidroxidec-2-enoico_.  
Nós podemos distinguir as abelhas-operárias e rainhas  
por sua aparência, mas, entre si, elas usam essa  
sinalização química para perceber a diferença. Pode-se  
dizer que veem por meio da química.

LE COUTEUR, R; BURRESON, J. **Os botões de Napoleão**: as 17 moléculas que mudaram a história. Rio de Janeiro: Jorge Zahar, 2006 (adaptado).

As moléculas dos sinalizadores químicos produzidas pelas abelhas rainha e operária possuem diferença na', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 133 · CN · Biologia · Ecologia e meio ambiente · H16
  (2018, 133, 2, NULL, 'CN', 'Biologia', 'Ecologia e meio ambiente', 16, 85700, 'Insetos podem apresentar três tipos de desenvolvimento. Um deles, a holometabolia (desenvolvimento completo), é constituído pelas fases de ovo, larva, pupa e adulto sexualmente maduro, que ocupam diversos hábitats. Os insetos com holometabolia pertencem às ordens mais numerosas em termos de espécies conhecidas.

Esse tipo de desenvolvimento está relacionado a um maior número de espécies em razão da', 'C', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 134 · CN · Física · Mecânica: movimento e forças · H20
  (2018, 134, 2, NULL, 'CN', 'Física', 'Mecânica: movimento e forças', 20, 83440, 'Talvez você já tenha bebido suco usando dois canudinhos iguais. Entretanto, pode-se verificar que, se colocar um canudo imerso no suco e outro do lado de fora do líquido, fazendo a sucção simultaneamente em ambos, você terá dificuldade em bebê-lo.

Essa dificuldade ocorre porque o(a)', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 135 · CN · Biologia · Botânica e diversidade dos seres vivos · H9
  (2018, 135, 2, NULL, 'CN', 'Biologia', 'Botânica e diversidade dos seres vivos', 9, 62289, 'O alemão Fritz Haber recebeu o Prêmio Nobel de química de 1918 pelo desenvolvimento de um processo viável para a síntese da amônia (NH3). Em seu discurso de premiação, Haber justificou a importância do feito dizendo que:  
“Desde a metade do século passado, tornou-se  
conhecido que um suprimento de nitrogênio é uma  
necessidade básica para o aumento das safras de  
alimentos; entretanto, também se sabia que as plantas  
não podem absorver o nitrogênio em sua forma simples,  
que é o principal constituinte da atmosfera. Elas precisam  
que o nitrogênio seja combinado \[…\] para poderem  
assimilá-lo.  
Economias agrícolas basicamente mantêm o balanço do nitrogênio ligado. No entanto, com o advento da era industrial, os produtos do solo são levados de onde cresce a colheita para lugares distantes, onde são consumidos, fazendo com que o nitrogênio ligado não retorne ã terra da qual foi retirado.  
Isso tem gerado a necessidade econômica mundial de abastecer o solo com nitrogênio ligado. \[…\] A demanda por nitrogênio, tal como a do carvão, indica quão diferente nosso modo de vida se tornou com relação ao das pessoas que, com seus próprios corpos, fertilizam o solo que cultivam.  
Desde a metade do último século, nós vínhamos aproveitando o suprimento de nitrogênio do salitre que a natureza tinha depositado nos desertos montanhosos do Chile. Comparando o rápido crescimento da demanda com a extensão calculada desses depósitos, ficou claro que em meados do século atual uma emergência seríssima seria inevitável, a menos que a química encontrasse uma saída.”

HABER, F. **The Synthesis of Ammonia from its Elements.** Disponível em: www.nobelprize.org. Acesso em: 13jul. 2013 (adaptado)

De acordo com os argumentos de Haber, qual fenômeno teria provocado o desequilíbrio no “balanço do nitrogênio ligado”?', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 136 · MT · Matemática · Aritmética e conjuntos numéricos · H1
  (2018, 136, 2, NULL, 'MT', 'Matemática', 'Aritmética e conjuntos numéricos', 1, 82123, 'A Transferência Eletrônica Disponível (TED) é uma transação financeira de valores entre diferentes bancos. Um economista decide analisar os valores enviados por meio de TEDs entre cinco bancos (1, 2, 3, 4 e 5) durante um mês. Para isso, ele dispõe esses  valores em uma matriz A = \[aij\], em que ![1 \leq i \leq 5](/midia/enem/2018/q136/23c2a29c-f447-4817-ac9b-03321d6090a0.latex) e ![1 \leq j \leq 5](/midia/enem/2018/q136/c8fdaeee-1c56-433d-a4dc-b2c1e43a94a4.latex), e o elemento aij corresponde ao total proveniente das operações feitas via TED, em milhão de real, transferidos do banco _i_ para o banco _j_ durante o mês. Observe que os elementos a_ij_ \= 0, uma vez que TED é uma transferência entre bancos distintos. Esta é a matriz obtida para essa análise:

![](/midia/enem/2018/q136/d3c26019-2157-4edf-8f8b-6e53f876deab.webp)

Com base nessas informações, o banco que transferiu a maior quantia via TED é o banco', 'A', 1.75065, 2.4194, 0.14805, NULL, 'habilidade'),
  -- Questão 137 · MT · Matemática · Porcentagem e matemática financeira · H18
  (2018, 137, 2, NULL, 'MT', 'Matemática', 'Porcentagem e matemática financeira', 18, 111477, 'Um contrato de empréstimo prevê que quando uma parcela é paga de forma antecipada, conceder-se-á uma redução de juros de acordo com o período de antecipação. Nesse caso, paga-se o valor presente, que é o valor, naquele momento, de uma quantia que deveria ser paga em uma data futura. Um valor presente _P_ submetido a juros compostos com taxa _i_, por um período de tempo _n_, produz um valor futuro _V_ determinado pela fórmula:

![](/midia/enem/2018/q137/477c2dff-f10a-4655-bf0c-8a3babc99e12.webp)

Em um contrato de empréstimo com sessenta parcelas fixas mensais, de R$820,00, a uma taxa de juros de 1,32% ao mês, junto com a trigésima parcela será paga antecipadamente uma outra parcela, desde que o desconto seja superior a 25% do valor da parcela.

Utilize 0,2877 como aproximação para In ![](/midia/enem/2018/q137/2061f394-d117-48f8-a334-f76269a6c036.webp) e 0,0131 como aproximação para In (1,0132).

A primeira das parcelas que poderá ser antecipada junto com a 30ª é a', 'C', 0.83472, 3.8538, 0.16719, NULL, 'palavras-chave'),
  -- Questão 138 · MT · Matemática · Equações e inequações · H22
  (2018, 138, 2, NULL, 'MT', 'Matemática', 'Equações e inequações', 22, 32189, 'Um jogo pedagógico utiliza-se de uma interface algébrico-geométrica do seguinte modo: os alunos devem eliminar os pontos do plano cartesiano dando “tiros”, seguindo trajetórias que devem passar pelos pontos escolhidos. Para dar os tiros, o aluno deve escrever em uma janela do programa a equação cartesiana de uma reta ou de uma circunferência que passa pelos pontos e pela origem do sistema de coordenadas. Se o tiro for dado por meio da equação da circunferência, cada ponto diferente da origem que for atingido vale 2 pontos. Se o tiro for dado por meio da equação de uma reta, cada ponto diferente da origem que for atingido vale 1 ponto. Em uma situação de jogo, ainda restam os  seguintes pontos para serem eliminados: A(0 ; 4), 6(4 ; 4), C(4 ; 0), D(2 ; 2) e E(0; 2).

![](/midia/enem/2018/q138/da8a254c-332c-4417-b998-1bde73398c79.webp)

Passando pelo ponto A, qual equação forneceria a maior pontuação?', 'E', 1.86031, 2.95, 0.17211, NULL, 'palavras-chave'),
  -- Questão 139 · MT · Matemática · Leitura de gráficos e tabelas · H26
  (2018, 139, 2, NULL, 'MT', 'Matemática', 'Leitura de gráficos e tabelas', 26, 111725, 'Sobre um sistema cartesiano considera-se uma malha formada por circunferências de raios com medidas dadas por números naturais e por 12 semirretas com extremidades na origem, separadas por ângulos de ![](/midia/enem/2018/q139/d84b3e68-0894-4239-a9ec-c8e469562e5c.webp) conforme a figura.

![](/midia/enem/2018/q139/156b89f8-d720-4f70-a5d9-81bbfe878262.webp)

Suponha que os objetos se desloquem apenas pelas semirretas e pelas circunferências dessa malha, não podendo passar pela origem (0;0).  
Considere o valor de _π_ com aproximação de, pelo menos, uma casa decimal.

Para realizar o percurso mais curto possível ao longo da malha, do ponto B até o ponto A, um objeto deve percorrer uma distância igual a:', 'A', 1.47034, 3.31311, 0.1424, NULL, 'habilidade'),
  -- Questão 140 · MT · Matemática · Geometria plana · H13
  (2018, 140, 2, NULL, 'MT', 'Matemática', 'Geometria plana', 13, 86988, 'Um artesão possui potes cilíndricos de tinta cujas medidas externas são 4 cm de diâmetro e 6 cm de altura. Ele pretende adquirir caixas organizadoras para armazenar seus potes de tinta, empilhados verticalmente com tampas voltadas para cima, de forma que as caixas possam ser fechadas. No mercado,  existem cinco opções de caixas organizadoras, com tampa, em formato de  paralelepípedo reto retângulo, vendidas pelo mesmo preço, possuindo as seguintes dimensões internas:

![](/midia/enem/2018/q140/14af8ae1-e147-45e4-85d1-1b26d33a047e.webp)

Qual desses modelos o artesão deve adquirir para conseguir armazenar o maior número de potes por caixa?', 'D', 1.41648, 1.88079, 0.16685, NULL, 'palavras-chave'),
  -- Questão 141 · MT · Matemática · Aritmética e conjuntos numéricos · H3
  (2018, 141, 2, NULL, 'MT', 'Matemática', 'Aritmética e conjuntos numéricos', 3, 30331, 'A prefeitura de um pequeno município do interior decide colocar postes para  iluminação ao longo de uma estrada retilínea, que inicia em uma praça central e termina numa fazenda na zona rural. Como a praça já possui iluminação, o primeiro poste será colocado a 80 metros da praça, o segundo, a 100 metros, o terceiro, a 120 metros, e assim sucessivamente, mantendo-se sempre uma distância de vinte metros entre os postes, até que o último poste seja colocado a uma distância de 1 380 metros da praça.

Se a prefeitura pode pagar, no máximo, R$ 8 000,00 por poste colocado, o maior valor que poderá gastar com a colocação desses postes é', 'C', 2.55414, 2.6677, 0.22815, NULL, 'habilidade'),
  -- Questão 142 · MT · Matemática · Geometria analítica · H20
  (2018, 142, 2, NULL, 'MT', 'Matemática', 'Geometria analítica', 20, 66805, 'De acordo com a Lei Universal da Gravitação, proposta por Isaac Newton, a intensidade da força gravitacional _F_ que a Terra exerce sobre um satélite em órbita circular é proporcional à massa _m_ do satélite e inversamente proporcional ao quadrado do raio r da órbita, ou seja,

![](/midia/enem/2018/q142/dc1a457c-9fe4-4646-b999-1da5174f0402.webp)

No plano cartesiano, três satélites, A, B e C, estão representados, cada um, por um ponto (m ; r) cujas coordenadas são, respectivamente, a massa do satélite e o raio da sua órbita em torno da Terra.

![](/midia/enem/2018/q142/e0273eee-f427-4e03-8aba-d467449a753c.webp)

Com base nas posições relativas dos pontos no gráfico, deseja-se comparar as intensidades ![](/midia/enem/2018/q142/d3968814-fa4b-40eb-921d-9b874a4e1392.webp) da força gravitacional que a Terra exerce sobre os satélites A, B e C, respectivamente.

As intensidades  expressas no gráfico satisfazem a relação', 'E', 4.68954, 1.506, 0.12012, NULL, 'palavras-chave'),
  -- Questão 143 · MT · Matemática · Razão, proporção e regra de três · H16
  (2018, 143, 2, NULL, 'MT', 'Matemática', 'Razão, proporção e regra de três', 16, 15292, 'Os tipos de prata normalmente vendidos são 975, 950 e 925. Essa classificação é feita de acordo com a sua pureza. Por exemplo, a prata 975 é a substância constituída de 975 partes de prata pura e 25 partes de cobre em 1 000 partes da substância. Já a prata 950 é constituída de 950 partes de prata pura e 50 de cobre em 1 000; e a prata 925 é constituída de 925 partes de prata pura e 75 partes de cobre em 1 000. Um ourives possui 10 gramas de prata 925 e deseja obter 40 gramas de prata 950 para produção de uma joia.

Nessas condições, quantos gramas de prata e de cobre, respectivamente, devem ser fundidos com os 10 gramas de prata 925?', 'B', 3.33463, 1.86899, 0.21641, NULL, 'habilidade'),
  -- Questão 144 · MT · Matemática · Aritmética e conjuntos numéricos · H5
  (2018, 144, 2, NULL, 'MT', 'Matemática', 'Aritmética e conjuntos numéricos', 5, 111468, 'Em um aeroporto, os passageiros devem submeter suas bagagens a uma das cinco máquinas de raio-X disponíveis ao adentrarem a sala de embarque. Num dado instante, o tempo gasto por essas máquinas para escanear a bagagem de cada passageiro e o número de pessoas presentes em cada fila estão apresentados em um painel, como mostrado na figura.

![](/midia/enem/2018/q144/c95def0f-e520-4774-9ff2-00ab5e8ab0c1.webp)

Um passageiro, ao chegar à sala de embarque desse aeroporto no instante indicado, visando esperar o menor tempo possível, deverá se dirigir à máquina', 'B', 1.36078, 1.1564, 0.02623, NULL, 'habilidade'),
  -- Questão 145 · MT · Matemática · Estatística · H27
  (2018, 145, 2, NULL, 'MT', 'Matemática', 'Estatística', 27, 32905, 'A Comissão Interna de Prevenção de Acidentes (CIPA) de uma empresa,  observando os altos custos com os frequentes acidentes de trabalho ocorridos, fez, a pedido da diretoria, uma pesquisa do número de acidentes sofridos por funcionários. Essa pesquisa, realizada com uma amostra de 100 funcionários, norteará as ações da empresa na política de segurança no trabalho.  
Os resultados obtidos estão no quadro.

![](/midia/enem/2018/q145/bc57dd00-a683-42ea-95a4-b3ffd7949f55.webp)

A média do número de acidentes por funcionário na amostra que a CIPA apresentará à diretoria da empresa é', 'D', 2.18007, 1.80201, 0.15123, NULL, 'habilidade'),
  -- Questão 146 · MT · Matemática · Grandezas, medidas e escalas · H10
  (2018, 146, 2, NULL, 'MT', 'Matemática', 'Grandezas, medidas e escalas', 10, 111524, 'Numa atividade de treinamento realizada no Exército de um determinado país, três equipes – Alpha, Beta e Gama – foram designadas a percorrer diferentes caminhos, todos com os mesmos pontos de partida e de chegada.  
• A equipe Alpha realizou seu percurso em 90 minutos com uma velocidade média de 6,0 km/h.  
• A equipe Beta também percorreu sua trajetória em 90 minutos, mas sua velocidade média foi de 5,0 km/h.  
• Com uma velocidade média de 6,5 km/h, a equipe Gama concluiu seu caminho em 60 minutos.  
Com base nesses dados, foram comparadas as distâncias ![](/midia/enem/2018/q146/fb3e90c2-53bf-4913-98a9-f14b290c135d.webp) percorridas pelas três equipes.

A ordem das distâncias percorridas pelas equipes Alpha, Beta e Gama é', 'A', 3.86138, 1.36143, 0.14915, NULL, 'habilidade'),
  -- Questão 147 · MT · Matemática · Porcentagem e matemática financeira · H4
  (2018, 147, 2, NULL, 'MT', 'Matemática', 'Porcentagem e matemática financeira', 4, 97059, 'O colesterol total de uma pessoa é obtido pela soma da taxa do seu “colesterol bom” com a taxa do seu “colesterol ruim”. Os exames periódicos, realizados em um paciente adulto, apresentaram taxa normal de “colesterol bom”, porém, taxa do “colesterol ruim” (também chamado LDL) de 280 mg/dL. O quadro apresenta uma classificação de acordo com as taxas de LDL em adultos.

![](/midia/enem/2018/q147/38704883-6fae-4379-b321-b5d918656a3a.webp)

O paciente, seguindo as recomendações médicas sobre estilo de vida e alimentação, realizou o exame logo após o primeiro mês, e a taxa de LDL reduziu 25%. No mês seguinte, realizou novo exame e constatou uma redução de mais 20% na taxa de LDL.

De acordo com o resultado do segundo exame, a classificação da taxa de LDL do paciente é', 'D', 3.05583, 1.34943, 0.10809, NULL, 'palavras-chave'),
  -- Questão 148 · MT · Matemática · Funções · H19
  (2018, 148, 2, NULL, 'MT', 'Matemática', 'Funções', 19, 48921, 'Uma empresa deseja iniciar uma campanha publicitária divulgando uma promoção para seus possíveis consumidores. Para esse tipo de campanha, os meios mais viáveis são a distribuição de panfletos na rua e anúncios na rádio local. Considera-se que a população alcançada pela distribuição de panfletos seja igual ã quantidade de panfletos distribuídos, enquanto que a alcançada por um anúncio na rádio seja igual à quantidade de ouvintes desse anúncio. O custo de cada anúncio na rádio é de R$ 120,00, e a estimativa é de que seja ouvido por 1 500 pessoas. Já a produção e a distribuição dos panfletos custam R$ 180,00 cada 1 000 unidades. Considerando que cada pessoa será alcançada por um único desses meios de divulgação, a empresa pretende investir em ambas as mídias.

Considere X e Y os valores (em real) gastos em anúncios na rádio e com panfletos, respectivamente.

O número de pessoas alcançadas pela campanha será dado pela expressão', 'A', 2.1454, 2.05264, 0.19268, NULL, 'habilidade'),
  -- Questão 149 · MT · Matemática · Grandezas, medidas e escalas · H14
  (2018, 149, 2, NULL, 'MT', 'Matemática', 'Grandezas, medidas e escalas', 14, 111535, 'A inclinação de uma rampa é calculada da seguinte maneira: para cada metro medido na horizontal, mede-se x centímetros na vertical. Diz-se, nesse caso, que a rampa tem inclinação de x%, como no exemplo da figura:

![](/midia/enem/2018/q149/7cd35de7-0953-4f3c-81c7-91d49f3e2f05.webp)

A figura apresenta um projeto de uma rampa de acesso a uma garagem residencial cuja base, situada 2 metros abaixo do nível da rua, tem 8 metros de comprimento.

![](/midia/enem/2018/q149/f33abdb8-3adb-4c94-8a4f-6e477d249440.webp)

Depois de projetada a rampa, o responsável pela obra foi informado de que as normas técnicas do município onde ela está localizada exigem que a inclinação máxima de uma rampa de acesso a uma garagem residencial seja de 20%.  
Se a rampa projetada tiver inclinação superior a 20%, o nível da garagem deverá ser alterado para diminuir o percentual de inclinação, mantendo o comprimento da base da rampa.

Para atender às normas técnicas do município, o nível da garagem deverá ser', 'A', 1.32842, 2.32157, 0.20359, NULL, 'habilidade'),
  -- Questão 150 · MT · Matemática · Probabilidade · H29
  (2018, 150, 2, NULL, 'MT', 'Matemática', 'Probabilidade', 29, 111718, 'Para ganhar um prêmio, uma pessoa deverá retirar, sucessivamente e sem reposição, duas bolas pretas de uma mesma urna.  
Inicialmente, as quantidades e cores das bolas são como descritas a seguir:  
• Urna A – Possui três bolas brancas, duas bolas pretas e uma bola verde;  
• Urna B – Possui seis bolas brancas, três bolas pretas e uma bola verde;  
• Urna C – Possui duas bolas pretas e duas bolas verdes;  
• Urna D – Possui três bolas brancas e três bolas pretas.  
A pessoa deve escolher uma entre as cinco opções apresentadas:  
• Opção 1 – Retirar, aleatoriamente, duas bolas da urna A;  
• Opção 2 – Retirar, aleatoriamente, duas bolas da urna B;  
• Opção 3 – Passar, aleatoriamente, uma bola da urna C para a urna A; após isso, retirar, aleatoriamente, duas bolas da urna A;  
• Opção 4 – Passar, aleatoriamente, uma bola da urna D para a urna C; após isso, retirar, aleatoriamente, duas bolas da urna C;  
• Opção 5 – Passar, aleatoriamente, uma bola da urna C para a urna D; após isso, retirar, aleatoriamente, duas bolas da urna D.

Com o objetivo de obter a maior probabilidade possível de ganhar o prêmio, a pessoa deve escolher a opção', 'E', 0.24681, 3.47775, 0.02647, NULL, 'palavras-chave'),
  -- Questão 151 · MT · Matemática · Funções · H23
  (2018, 151, 2, NULL, 'MT', 'Matemática', 'Funções', 23, 111554, 'A Ecofont possui _design_ baseado na velha fonte Vera Sans. Porém, ela tem um diferencial: pequenos buraquinhos circulares congruentes, e em todo o seu corpo, presentes em cada símbolo. Esses furos proporcionam um gasto de tinta menor na hora da impressão.

![](/midia/enem/2018/q151/e405bd59-e5e2-4ca8-885b-52cd9a249d2d.webp)

Suponha que a palavra ECO esteja escrita nessa fonte, com tamanho 192, e que seja composta por letras formadas por quadrados de lados x com furos circulares de raio ![](/midia/enem/2018/q151/57de2d97-79b3-412f-b898-74d8da95dc5f.webp) Para que a área a ser pintada seja reduzida a ![](/midia/enem/2018/q151/54cbb144-7f20-4ae7-aeb6-f1d179294f74.webp) da área inicial, pretende-se reduzir o tamanho da fonte. Sabe-se que, ao alterar o tamanho da fonte, o tamanho da letra é alterado na mesma proporção.

Nessas condições, o tamanho adequado da fonte será', 'B', 2.77807, 3.31893, 0.28666, NULL, 'habilidade'),
  -- Questão 152 · MT · Matemática · Funções · H20
  (2018, 152, 2, NULL, 'MT', 'Matemática', 'Funções', 20, 96201, 'Para criar um logotipo, um profissional da área de _design_ gráfico deseja construí-lo utilizando o conjunto de pontos do plano na forma de um triângulo,  exatamente como mostra a imagem.

![](/midia/enem/2018/q152/30a16007-c0c0-48d8-afa8-5a4b353de0ab.webp)

Para construir tal imagem utilizando uma ferramenta gráfica, será necessário escrever algebricamente o conjunto que representa os pontos desse gráfico.

Esse conjunto é dado pelos pares ordenados tais que', 'B', 3.58407, 2.94242, 0.1875, NULL, 'habilidade'),
  -- Questão 153 · MT · Matemática · Geometria plana · H8
  (2018, 153, 2, NULL, 'MT', 'Matemática', 'Geometria plana', 8, 15884, 'A figura mostra uma praça circular que contém um chafariz em seu centro e, em seu entorno, um passeio. Os círculos que definem a praça e o chafariz são concêntricos.

![](/midia/enem/2018/q153/222ea15d-d436-4e73-8297-5e4a490f851a.webp)

O passeio terá seu piso revestido com ladrilhos. Sem condições de calcular os raios, pois o chafariz está cheio, um engenheiro fez a seguinte medição: esticou uma trena tangente ao chafariz, medindo a distância entre dois pontos _A_ e _B_, conforme a figura. Com isso, obteve a medida do segmento de reta _AB_: 16 m.

![](/midia/enem/2018/q153/1d6e5ac1-393a-426c-95c0-c70622ddc252.webp)

Dispondo apenas dessa medida, o engenheiro calculou corretamente a medida da área do passeio, em metro quadrado.

A medida encontrada pelo engenheiro foi', 'D', 1.0681, 2.89341, 0.16386, NULL, 'habilidade'),
  -- Questão 154 · MT · Matemática · Probabilidade · H30
  (2018, 154, 2, NULL, 'MT', 'Matemática', 'Probabilidade', 30, 111434, 'Um _designer_ de jogos planeja um jogo que faz uso de um tabuleiro de dimensão  n x n, com ![](/midia/enem/2018/q154/9362959c-1289-4dc6-b20f-48073903e287.webp)no qual cada jogador, na sua vez, coloca uma peça sobre uma das casas vazias do tabuleiro. Quando uma peça é posicionada, a região formada pelas casas que estão na mesma linha ou coluna dessa peça é chamada de zona de combate dessa peça. Na figura está ilustrada a zona de combate de uma peça colocada em uma das casas de um tabuleiro de dimensão 8 x 8.

![](/midia/enem/2018/q154/0068d482-0227-4b01-b0d9-39e450ef5215.webp)

O tabuleiro deve ser dimensionado de forma que a probabilidade de se posicionar a segunda peça aleatoriamente, seguindo a regra do jogo, e esta ficar sobre a zona de combate da primeira, seja inferior a ![](/midia/enem/2018/q154/bbc3b943-e82f-4763-a5c5-058753ed2f88.webp)

A dimensão mínima que o designer deve adotar para esse tabuleiro é', 'D', 1.1816, 3.44272, 0.1365, NULL, 'palavras-chave'),
  -- Questão 155 · MT · Matemática · Geometria plana · H7
  (2018, 155, 2, NULL, 'MT', 'Matemática', 'Geometria plana', 7, 111594, 'O remo de assento deslizante é um esporte que faz uso de um barco e dois remos do mesmo tamanho. A figura mostra uma das posições de uma técnica chamada afastamento.

![](/midia/enem/2018/q155/f37e4605-4e3a-4335-beb3-c941cd9f8e05.webp)

Nessa posição, os dois remos se encontram no ponto A e suas outras extremidades estão indicadas pelos pontos B e C. Esses três pontos formam um triângulo ABC cujo ângulo ![](/midia/enem/2018/q155/8504e1af-d94a-4a73-96e9-f59d6b4fa9c4.webp)  tem medida de 170°.

O  tipo de triângulo com vértices nos pontos A, B e C, no momento em que o remador está nessa posição, é', 'E', 2.66415, 1.64983, 0.09545, NULL, 'habilidade'),
  -- Questão 156 · MT · Matemática · Estatística · H29
  (2018, 156, 2, NULL, 'MT', 'Matemática', 'Estatística', 29, 28815, 'Um rapaz estuda em uma escola que fica longe de sua casa, e por isso precisa utilizar o transporte público. Como é muito observador, todos os dias ele anota a hora exata (sem considerar os segundos) em que o ônibus passa pelo ponto de espera. Também notou que nunca consegue chegar ao ponto de ônibus antes de 6h 15 min da manhã. Analisando os dados coletados durante o mês de fevereiro, o  qual teve 21 dias letivos, ele concluiu que 6 h 21 min foi o que mais se repetiu, e que a mediana do conjunto de dados é 6 h 22 min.

A probabilidade de que, em algum dos dias letivos de fevereiro, esse rapaz tenha apanhado o ônibus antes de 6 h 21 min da manhã é, no máximo,', 'D', 2.15655, 3.72556, 0.14695, NULL, 'habilidade'),
  -- Questão 157 · MT · Matemática · Grandezas, medidas e escalas · H11
  (2018, 157, 2, NULL, 'MT', 'Matemática', 'Grandezas, medidas e escalas', 11, 29500, 'Um mapa é a representação reduzida e simplificada de uma localidade. Essa redução, que é feita com o uso de uma escala, mantém a proporção do espaço representado em relação ao espaço real.  
Certo mapa tem escala 1 : 58 000 000.

![](/midia/enem/2018/q157/4eb455e0-2c2e-46d3-83d6-d589c334a2c3.webp)

Considere que, nesse mapa, o segmento de reta que liga o navio à marca do tesouro meça 7,6 cm.

A medida real, em quilômetro, desse segmento de reta é', 'A', 2.44385, 1.98197, 0.08633, NULL, 'habilidade'),
  -- Questão 158 · MT · Matemática · Razão, proporção e regra de três · H5
  (2018, 158, 2, NULL, 'MT', 'Matemática', 'Razão, proporção e regra de três', 5, 82367, 'Um produtor de milho utiliza uma área de 160 hectares para as suas atividades agrícolas. Essa área é dividida em duas partes: uma de 40 hectares, com maior produtividade, e outra, de 120 hectares, com menor produtividade. A produtividade é dada pela razão entre a produção, em tonelada, e a área cultivada. Sabe-se que a área de 40 hectares tem produtividade igual a 2,5 vezes à  
da outra. Esse fazendeiro pretende aumentar sua produção total em 15%,  aumentando o tamanho da sua propriedade. Para tanto, pretende comprar uma parte de uma fazenda vizinha, que possui a mesma produtividade da parte de 120 hectares de suas terras.

Qual é a área mínima, em hectare, em que o produtor precisará comprar?', 'B', 1.46307, 2.90397, 0.16934, NULL, 'palavras-chave'),
  -- Questão 159 · MT · Matemática · Geometria espacial · H9
  (2018, 159, 2, NULL, 'MT', 'Matemática', 'Geometria espacial', 9, 111609, '_Minecraft_ é um jogo virtual que pode auxiliar no desenvolvimento de conhecimentos relacionados a espaço e forma. É possível criar casas, edifícios, monumentos e até naves espaciais, tudo em escala real, através do empilhamento de cubinhos.  
Um jogador deseja construir um cubo com dimensões 4 x 4 x 4. Ele já empilhou alguns dos cubinhos necessários, conforme a figura.

![](/midia/enem/2018/q159/3165700a-a712-45c3-9e96-cbcc942d98e7.webp)

Os cubinhos que ainda faltam empilhar para finalizar a construção do cubo, juntos, formam uma peça única, capaz de completar a tarefa.

O formato da peça capaz de completar o cubo 4 x 4 x 4 é', 'A', 1.91344, 0.1217, 0.34263, NULL, 'palavras-chave'),
  -- Questão 160 · MT · Matemática · Estatística · H27
  (2018, 160, 2, NULL, 'MT', 'Matemática', 'Estatística', 27, 111487, 'De acordo com um relatório recente da Agência Internacional de Energia (AIE), o mercado de veículos elétricos atingiu um novo marco em 2016, quando foram vendidos mais de 750 mil automóveis da categoria. Com isso, o total de carros elétricos vendidos no mundo alcançou a marca de 2 milhões de unidades desde que os primeiros modelos começaram a ser comercializados em 2011. No Brasil, a expansão das vendas também se verifica. A marca A, por exemplo, expandiu suas vendas no ano de 2016, superando em 360 unidades as vendas de 2015, conforme representado no gráfico.

![](/midia/enem/2018/q160/f5d1ad10-fc7b-4607-8c40-c152182706dd.webp)

A média anual do número de carros vendidos pela marca A, nos anos representados no gráfico, foi de', 'D', 3.53913, 1.54995, 0.19735, NULL, 'habilidade'),
  -- Questão 161 · MT · Matemática · Funções · H22
  (2018, 161, 2, NULL, 'MT', 'Matemática', 'Funções', 22, 86027, 'Para apagar os focos A e B de um incêndio, que estavam a uma distância de 30m um do outro, os bombeiros de um quartel decidiram se posicionar de modo que a distância de um bombeiro ao foco A, de temperatura mais elevada, fosse sempre o dobro da distância desse bombeiro ao foco B, de temperatura menos elevada.

Nestas condições, a maior distância, em metro, que dois bombeiros poderiam ter entre eles é', 'B', 1.4909, 3.45729, 0.09597, NULL, 'habilidade'),
  -- Questão 162 · MT · Matemática · Aritmética e conjuntos numéricos · H2
  (2018, 162, 2, NULL, 'MT', 'Matemática', 'Aritmética e conjuntos numéricos', 2, 62736, 'Torneios de tênis, em geral, são disputados em sistema de eliminatória simples. Nesse sistema, são disputadas partidas entre dois competidores, com a eliminação do perdedor e promoção do vencedor para a fase seguinte. Dessa forma, se na 1ª fase o torneio conta com 2_n_ competidores, então na 2ª fase restarão _n_ competidores, e assim sucessivamente até a partida final.  
Em um torneio de tênis, disputado nesse sistema, participam 128 tenistas.

Para se definir o campeão desse torneio, o número de partidas necessárias é dado por', 'E', 2.43503, 1.6332, 0.12168, NULL, 'habilidade'),
  -- Questão 163 · MT · Matemática · Aritmética e conjuntos numéricos · H4
  (2018, 163, 2, NULL, 'MT', 'Matemática', 'Aritmética e conjuntos numéricos', 4, 30294, 'O artigo 33 da lei brasileira sobre drogas prevê a pena de reclusão de 5 a 15 anos para qualquer pessoa que seja condenada por tráfico ilícito ou produção não autorizada de drogas. Entretanto, caso o condenado seja réu primário, com bons antecedentes criminais, essa pena pode sofrer uma redução de um sexto a dois terços.

Suponha que um réu primário, com bons antecedentes criminais, foi condenado pelo artigo 33 da lei brasileira sobre drogas.

Após o benefício da redução de pena, sua pena poderá variar de', NULL, NULL, NULL, NULL, 'Item desconsiderado pelo INEP no cálculo da nota (Anulado)', 'habilidade'),
  -- Questão 164 · MT · Matemática · Sequências e progressões · H3
  (2018, 164, 2, NULL, 'MT', 'Matemática', 'Sequências e progressões', 3, 29938, 'Um edifício tem a numeração dos andares iniciando no térreo (T), e continuando com primeiro, segundo, terceiro, …, até o último andar. Uma criança entrou no elevador e, tocando no painel, seguiu uma sequência de andares, parando, abrindo e fechando a porta em diversos andares. A partir de onde entrou a criança, o elevador subiu sete andares, em seguida desceu dez, desceu mais treze, subiu nove, desceu quatro e parou no quinto andar, finalizando a sequência. Considere que, no trajeto seguido pela criança, o elevador parou uma vez no último andar do edifício.

De acordo com as informações dadas, o último andar do edifício é o', 'C', 1.15923, 1.57022, 0.17437, NULL, 'palavras-chave'),
  -- Questão 165 · MT · Matemática · Aritmética e conjuntos numéricos · H2
  (2018, 165, 2, NULL, 'MT', 'Matemática', 'Aritmética e conjuntos numéricos', 2, 83742, 'O Salão do Automóvel de São Paulo é um evento no qual vários fabricantes expõem seus modelos mais recentes de veículos, mostrando, principalmente, suas inovações em design e tecnologia.  
Disponível em: http://g1.globo.com. Acesso em: 4 fev. 2015 (adaptado).

Uma montadora pretende participar desse evento com dois estandes, um na entrada e outro na região central do salão, expondo, em cada um deles, um carro compacto e uma caminhonete. Para compor os estandes, foram disponibilizados pela montadora quatro carros compactos, de modelos distintos, e seis caminhonetes de diferentes cores para serem escolhidos aqueles que serão expostos. A posição dos carros dentro de cada estande é irrelevante.

Uma expressão que fornece a quantidade de maneiras diferentes que os estandes podem ser compostos é', 'C', 1.78838, 2.97454, 0.24777, NULL, 'habilidade'),
  -- Questão 166 · MT · Matemática · Estatística · H28
  (2018, 166, 2, NULL, 'MT', 'Matemática', 'Estatística', 28, 12922, 'Os alunos da disciplina de estatística, em um curso universitário, realizam quatro avaliações por semestre com os pesos de 20%, 10%, 30% e 40%, respectivamente.  
No final do semestre, precisam obter uma média nas quatro avaliações de, no mínimo, 60 pontos para serem aprovados. Um estudante dessa disciplina obteve os seguintes pontos nas três primeiras avaliações: 46, 60 e 50, respectivamente.

O mínimo de pontos que esse estudante precisa obter na quarta avaliação para ser aprovado é', 'C', 3.0651, 1.86549, 0.14637, NULL, 'habilidade'),
  -- Questão 167 · MT · Matemática · Probabilidade · H28
  (2018, 167, 2, NULL, 'MT', 'Matemática', 'Probabilidade', 28, 53559, 'O gerente do setor de recursos humanos de uma empresa está organizando uma avaliação em que uma das etapas é um jogo de perguntas e respostas. Para essa etapa, ele classificou as perguntas, pelo nível de dificuldade, em fácil, médio e difícil, e escreveu cada pergunta em cartões para colocação em uma urna.

Contudo, após depositar vinte perguntas de diferentes níveis na urna, ele observou que 25% delas eram de nível fácil. Querendo que as perguntas de nível fácil sejam a maioria, o gerente decidiu acrescentar mais perguntas de nível fácil à urna, de modo que a probabilidade de o primeiro participante retirar, aleatoriamente, uma pergunta de nível fácil seja de 75%.

Com essas informações, a quantidade de perguntas de nível fácil que o gerente deve acrescentar à urna é igual a', 'D', 2.92985, 1.87774, 0.13712, NULL, 'palavras-chave'),
  -- Questão 168 · MT · Matemática · Porcentagem e matemática financeira · H24
  (2018, 168, 2, NULL, 'MT', 'Matemática', 'Porcentagem e matemática financeira', 24, 111512, 'A raiva é uma doença viral e infecciosa, transmitida por mamíferos. A campanha nacional de vacinação antirrábica tem o objetivo de controlar a circulação do vírus da raiva canina e felina, prevenindo a raiva humana. O gráfico mostra a cobertura (porcentagem de vacinados) da campanha, em cães, nos anos de 2013, 2015 e 2017, no município de Belo Horizonte, em Minas Gerais. Os valores das coberturas dos anos de 2014 e 2016 não estão informados no gráfico e deseja-se estimá-los. Para tal, levou-se em consideração que a variação na cobertura de vacinação da campanha antirrábica, nos períodos de 2013 a 2015 e de 2015 a 2017, deu-se de forma linear.

![](/midia/enem/2018/q168/cc2d3b70-86a9-4939-9193-7a240258c191.webp)

Qual teria sido a cobertura dessa campanha no ano de 2014?', 'B', 2.94976, 1.27294, 0.19298, NULL, 'palavras-chave'),
  -- Questão 169 · MT · Matemática · Grandezas, medidas e escalas · H11
  (2018, 169, 2, NULL, 'MT', 'Matemática', 'Grandezas, medidas e escalas', 11, 111557, 'Uma empresa de comunicação tem a tarefa de elaborar um material publicitário de um estaleiro para divulgar um novo navio, equipado com um guindaste de 15m de altura e uma esteira de 90 m de comprimento. No desenho desse navio, a representação do guindaste deve ter sua altura entre 0,5 cm e 1 cm, enquanto a esteira deve apresentar comprimento superior a 4 cm. Todo o desenho deverá ser feito em uma escala 1 : X.

Os valores possíveis para X são, apenas,', 'C', 1.67338, 3.02425, 0.21851, NULL, 'habilidade'),
  -- Questão 170 · MT · Matemática · Funções · H19
  (2018, 170, 2, NULL, 'MT', 'Matemática', 'Funções', 19, 84768, 'Em 2014 foi inaugurada a maior roda-gigante do mundo, a _High Roller_, situada em Las Vegas. A figura representa um esboço dessa roda-gigante, no qual o ponto A representa uma de suas cadeiras:

![](/midia/enem/2018/q170/b84e9f23-d18e-4f36-9917-643beaf719e3.webp)

A partir da posição indicada, em que o segmento _OA_ se encontra paralelo ao plano do solo, rotaciona-se a _High Roller_ no sentido anti-horário, em torno do ponto _O_. Sejam _t_ o ângulo determinado pelo segmento _OA_ em relação à sua posição inicial, e _f_ a função que descreve a altura do ponto _A_, em relação ao solo, em função de _t_. Após duas voltas completas, _f_ tem o seguinte gráfico:

A expressão da função altura é dada por', 'A', 2.42824, 2.08891, 0.13961, NULL, 'habilidade'),
  -- Questão 171 · MT · Matemática · Geometria plana · H6
  (2018, 171, 2, NULL, 'MT', 'Matemática', 'Geometria plana', 6, 111692, 'A rosa dos ventos é uma figura que representa oito sentidos, que dividem o círculo em partes iguais.

![](/midia/enem/2018/q171/17c9e8b1-0b8b-49a5-80c9-d7b32e25a0b3.webp)

Uma câmera de vigilância está fixada no teto de um shopping e sua lente pode ser direcionada remotamente, através de um controlador, para qualquer sentido. A lente da câmera está apontada inicialmente no sentido Oeste e o seu controlador efetua três mudanças consecutivas, a saber:  
• 1ª mudança: 135° no sentido anti-horário;  
• 2ª mudança: 60° no sentido horário;  
• 3ª mudança: 45° no sentido anti-horário.  
Após a 3ª mudança, ele é orientado a reposicionar a câmera, com a menor amplitude possível, no sentido Noroeste (_NO_) devido a um movimento suspeito de um cliente.

Qual mudança de sentido o controlador deve efetuar para reposicionar a câmera?', 'E', 2.43833, 1.50312, 0.09519, NULL, 'habilidade'),
  -- Questão 172 · MT · Matemática · Leitura de gráficos e tabelas · H25
  (2018, 172, 2, NULL, 'MT', 'Matemática', 'Leitura de gráficos e tabelas', 25, 98294, 'Na teoria das eleições, o Método de Borda sugere que, em vez de escolher um candidato, cada juiz deve criar um _ranking_ de sua preferência para os concorrentes (isto é, criar uma lista com a ordem de classificação dos concorrentes). A este ranking é associada uma pontuação: um ponto para o último colocado no _ranking_, dois pontos para o penúltimo, três para o antepenúltimo, e assim sucessivamente. Ao final, soma-se a pontuação atribuída a cada concorrente por cada um dos juízes.

Em uma escola houve um concurso de poesia no qual cinco alunos concorreram a um prêmio, sendo julgados por 25 juízes. Para a escolha da poesia vencedora foi utilizado o Método de Borda. Nos quadros, estão apresentados os _rankings_ dos juízes e a frequência de cada _ranking_.

![](/midia/enem/2018/q172/36a8ea01-988a-4748-8a82-5c9a2607cbdb.webp)

A poesia vencedora foi a de', 'E', 1.25148, 0.88381, 0.13308, NULL, 'habilidade'),
  -- Questão 173 · MT · Matemática · Razão, proporção e regra de três · H15
  (2018, 173, 2, NULL, 'MT', 'Matemática', 'Razão, proporção e regra de três', 15, 111628, 'Os guindastes são fundamentais em canteiros de obras, no manejo de materiais pesados como vigas de aço. A figura ilustra uma sequência de estágios em que um  guindaste iça uma viga de aço que se encontra inicialmente no solo.

![](/midia/enem/2018/q173/ace966fb-7b1a-431d-9b54-2c57b1e78d0d.webp)

Na figura, o ponto O representa a projeção ortogonal do cabo de aço sobre o plano do chão e este se mantém na vertical durante todo o movimento de içamento da viga, que se inicia no tempo t = 0 (estágio 1) e finaliza no ![](/midia/enem/2018/q173/a57ff676-4fd7-4821-b75c-cf675966c899.webp) (estágio 3). Uma das extremidades da viga é içada verticalmente a partir do ponto O, enquanto que a outra extremidade desliza sobre o solo em direção ao ponto O. Considere que o cabo de aço utilizado pelo guindaste para içar a viga fique sempre na posição vertical. Na figura, o ponto M representa o ponto médio do segmento que representa a viga.

![](/midia/enem/2018/q173/a776c7e1-aebd-4f91-b40e-861331c1db77.webp)

O gráfico que descreve a distância do ponto M ao ponto O, em função do tempo, entre, é', 'A', 1.23644, 3.86545, 0.18943, NULL, 'habilidade'),
  -- Questão 174 · MT · Matemática · Razão, proporção e regra de três · H17
  (2018, 174, 2, NULL, 'MT', 'Matemática', 'Razão, proporção e regra de três', 17, 111523, 'Com o avanço em ciência da computação, estamos próximos do momento em que o número de transistores no processador de um computador pessoal será da mesma ordem de grandeza que o número de neurônios em um cérebro humano, que é da ordem de 100 bilhões.  
Uma das grandezas determinantes para o desempenho de um processador é a densidade de transistores, que é o número de transistores por centímetro quadrado. Em 1986, uma empresa fabricava um processador contendo 100 000 transistores distribuídos em 0,25 cm² de área. Desde então, o número de transistores por centímetro quadrado que se pode colocar em um processador dobra a cada dois anos (Lei de Moore).

Disponível em: www.pocket-lint.com. Acesso em: 1 dez. 2017 (adaptado).

Considere 0,30 como aproximação para 
Em que ano a empresa atingiu ou atingirá a densidade de 100 bilhões de transistores?', 'C', 0.89075, 3.58175, 0.2242, NULL, 'habilidade'),
  -- Questão 175 · MT · Matemática · Funções · H21
  (2018, 175, 2, NULL, 'MT', 'Matemática', 'Funções', 21, 18456, 'Uma loja vende automóveis em N parcelas iguais sem juros. No momento de contratar o financiamento, caso o cliente queira aumentar o prazo, acrescentando mais 5 parcelas, o valor de cada uma das parcelas diminui R$200,00, ou se ele quiser diminuir o prazo, com 4 parcelas a menos, o valor de cada uma das parcelas sobe R$ 232,00. Considere ainda que, nas três possibilidades de pagamento, o valor do automóvel é o mesmo, todas são sem juros e não ê dado desconto em nenhuma das situações.

Nessas condições, qual é a quantidade N de parcelas a serem pagas de acordo com a proposta inicial da loja?', 'B', 2.60715, 3.02371, 0.30706, NULL, 'habilidade'),
  -- Questão 176 · MT · Matemática · Leitura de gráficos e tabelas · H26
  (2018, 176, 2, NULL, 'MT', 'Matemática', 'Leitura de gráficos e tabelas', 26, 61172, 'O salto ornamental é um esporte em que cada competidor realiza seis saltos. A nota em cada salto é calculada pela soma das notas dos juízes, multiplicada pela nota de partida (o grau de dificuldade de cada salto). Fica em primeiro lugar o atleta que obtiver a maior soma das seis notas recebidas.  
O atleta 10 irá realizar o último salto da final. Ele observa no Quadro 1, antes de executar o salto, o recorte do quadro parcial de notas com a sua classificação e a dos três primeiros lugares atê aquele momento.

![](/midia/enem/2018/q176/858eaa5e-d8db-41d2-b16e-b2a312bb6f29.webp)

Ele precisa decidir com seu treinador qual salto deverá realizar. Os dados dos possíveis tipos de salto estão no Quadro 2.

![](/midia/enem/2018/q176/404191f9-8cdb-4a30-80b6-b7d08af2d364.webp)

O atleta optará pelo salto com a maior probabilidade de obter a nota estimada, de maneira que lhe permita alcançar o primeiro lugar.

Considerando essas condições, o salto que o atleta deverá escolher é o de tipo', 'C', 1.88752, 2.03259, 0.09961, NULL, 'habilidade'),
  -- Questão 177 · MT · Matemática · Leitura de gráficos e tabelas · H25
  (2018, 177, 2, NULL, 'MT', 'Matemática', 'Leitura de gráficos e tabelas', 25, 32953, 'Devido ao não cumprimento das metas definidas para a campanha de vacinação contra a gripe comum e o vírus H1N1 em um ano, o Ministério da Saúde anunciou a prorrogação da campanha por mais uma semana. A tabela apresenta as quantidades de pessoas vacinadas dentre os cinco grupos de risco até a data de início da prorrogação da campanha

![](/midia/enem/2018/q177/386a9f9b-dd80-4081-9bde-da2ac43d1940.webp)

Qual é a porcentagem do total de pessoas desses grupos de risco já vacinadas?', 'D', 3.16831, 1.44943, 0.19086, NULL, 'habilidade'),
  -- Questão 178 · MT · Matemática · Funções · H21
  (2018, 178, 2, NULL, 'MT', 'Matemática', 'Funções', 21, 5990, 'Durante uma festa de colégio, um grupo de alunos organizou uma rifa. Oitenta alunos faltaram à festa e não participaram da rifa. Entre os que compareceram, alguns compraram três bilhetes, 45 compraram 2 bilhetes, e muitos compraram apenas um. O total de alunos que comprou um único bilhete era 20% do número total de bilhetes vendidos, e o total de bilhetes vendidos excedeu em 33 o número total de alunos do colégio.

Quantos alunos compraram somente um bilhete?', 'D', 1.929, 3.008, 0.185, NULL, 'habilidade'),
  -- Questão 179 · MT · Matemática · Geometria plana · H8
  (2018, 179, 2, NULL, 'MT', 'Matemática', 'Geometria plana', 8, 98070, 'Um quebra-cabeça consiste em recobrir um quadrado com triângulos retângulos isósceles, como ilustra a figura.

![](/midia/enem/2018/q179/f90ac045-3059-4503-a9c5-2275ede0c308.webp)

Uma artesã confecciona um quebra-cabeça como o descrito, de tal modo que a menor das peças é um triângulo retângulo isósceles cujos catetos medem 2 cm.

![](/midia/enem/2018/q179/3fc75c6b-0e16-4686-857b-155ddd7ad50c.webp) ![](/midia/enem/2018/q179/5eabdb02-5a5d-4cc2-befb-903521158327.webp) ![](/midia/enem/2018/q179/6cbaacc0-e621-4e81-9314-bbd6d9120ad2.webp)

O quebra-cabeça, quando montado, resultará em um quadrado cuja medida do lado, em centímetro, é', 'A', 2.10243, 1.89084, 0.11933, NULL, 'habilidade'),
  -- Questão 180 · MT · Matemática · Geometria espacial · H12
  (2018, 180, 2, NULL, 'MT', 'Matemática', 'Geometria espacial', 12, 85892, 'Para decorar um cilindro circular reto será usada uma faixa retangular de papel transparente, na qual está desenhada em negrito uma diagonal que forma 30° com a borda inferior. O raio da base do cilindro mede 6/π cm, e ao enrolar a faixa obtém-se uma linha em formato de hélice, como na figura.

![](/midia/enem/2018/q180/aefa4129-634d-4a56-9c4b-704b4c98c97b.webp)

O valor da medida da altura do cilindro, em centímetro, é', 'B', 0.32259, 4.77908, 0.02107, NULL, 'palavras-chave')
) AS v(ano, numero, dia, lingua, area, disciplina, conteudo, habilidade,
       codigo_item, enunciado, gabarito, tri_a, tri_b, tri_c, motivo, metodo)
JOIN area a ON a.sigla = v.area
JOIN disciplina d ON d.area_id = a.id AND d.nome = v.disciplina
JOIN conteudo c ON c.disciplina_id = d.id AND c.nome = v.conteudo
JOIN habilidade h ON h.area_id = a.id AND h.codigo = v.habilidade
ON CONFLICT DO NOTHING;

-- Alternativas (900)
INSERT INTO alternativa (questao_id, letra, texto)
SELECT q.id, v.letra, v.texto
FROM (VALUES
  (2018, 1, 'espanhol', 'A', 'Relação mística que se estabelece entre Plácida e seu filho Santiago.'),
  (2018, 1, 'espanhol', 'B', 'Destino trágico de Santiago, que Plácida foi incapaz de prever nos sonhos.'),
  (2018, 1, 'espanhol', 'C', 'Descompasso entre a felicidade de Santiago nos sonhos e seu azar na realidade.'),
  (2018, 1, 'espanhol', 'D', 'Crença de Plácida na importância da interpretação dos sonhos para mudar o futuro.'),
  (2018, 1, 'espanhol', 'E', 'Presença recorrente de elementos sombrios que se revelam nos sonhos de Santiago.'),
  (2018, 2, 'espanhol', 'A', 'Reduz o contingente de mão de obra.'),
  (2018, 2, 'espanhol', 'B', 'Inibe a corrupção na construção civil.'),
  (2018, 2, 'espanhol', 'C', 'Facilita o controle da qualidade da obra.'),
  (2018, 2, 'espanhol', 'D', 'Apresenta um modelo arquitetônico conciso.'),
  (2018, 2, 'espanhol', 'E', 'Otimiza os custos da construção de edifícios.'),
  (2018, 3, 'espanhol', 'A', 'Delega ao governo o destino de seus impostos.'),
  (2018, 3, 'espanhol', 'B', 'Escolhe projetos que terão isenção de impostos.'),
  (2018, 3, 'espanhol', 'C', 'Destina parte de seus impostos para custeio de programas sociais.'),
  (2018, 3, 'espanhol', 'D', 'Determina a criação de impostos para implantação de projetos sociais.'),
  (2018, 3, 'espanhol', 'E', 'Seleciona vários programas para beneficiar cidadãos vulneráveis socialmente.'),
  (2018, 4, 'espanhol', 'A', 'Ampliar o número de línguas ofertadas para enriquecer o conteúdo.'),
  (2018, 4, 'espanhol', 'B', 'Divulgar o estudo de diferentes idiomas e culturas para atrair os estudantes'),
  (2018, 4, 'espanhol', 'C', 'Privilegiar o estudo de línguas maternas para valorizar os aspectos regionais.'),
  (2018, 4, 'espanhol', 'D', 'Explorar as relações entre as línguas estudadas para promover a diversidade.'),
  (2018, 4, 'espanhol', 'E', 'Debater as práticas sobre multilinguismo para formar melhor os professores de línguas.'),
  (2018, 5, 'espanhol', 'A', 'Provocá-los de forma velada.'),
  (2018, 5, 'espanhol', 'B', 'Dar voz ao movimento popular.'),
  (2018, 5, 'espanhol', 'C', 'Fomentar o engajamento do leitor.'),
  (2018, 5, 'espanhol', 'D', 'Favorecer o diálogo entre governo e sociedade.'),
  (2018, 5, 'espanhol', 'E', 'Instaurar dúvidas sobre a legitimidade da causa.'),
  (2018, 6, NULL, 'A', 'Inclusão de todos na Agenda 2030.'),
  (2018, 6, NULL, 'B', 'Extinção da intolerância entre os indivíduos.'),
  (2018, 6, NULL, 'C', 'Discussão desse tema desde a educação básica.'),
  (2018, 6, NULL, 'D', 'Conquista de direitos para todos os povos e nações.'),
  (2018, 6, NULL, 'E', 'Promoção da dignidade humana em todos os lugares.'),
  (2018, 7, NULL, 'A', 'Discurso formal da língua portuguesa.'),
  (2018, 7, NULL, 'B', 'Registro padrão próprio da língua escrita.'),
  (2018, 7, NULL, 'C', 'Seleção lexical restrita à esfera da medicina.'),
  (2018, 7, NULL, 'D', 'Fidelidade ao jargão da linguagem publicitária.'),
  (2018, 7, NULL, 'E', 'Uso de marcas linguísticas típicas da oralidade.'),
  (2018, 8, NULL, 'A', 'Local de origem dos interlocutores.'),
  (2018, 8, NULL, 'B', 'Estado emocional dos interlocutores.'),
  (2018, 8, NULL, 'C', 'Grau de coloquialidade da comunicação.'),
  (2018, 8, NULL, 'D', 'Nível de intimidade entre os interlocutores.'),
  (2018, 8, NULL, 'E', 'Conhecimento compartilhado na comunicação.'),
  (2018, 9, NULL, 'A', 'Minimiza o alcance da comunicação digital.'),
  (2018, 9, NULL, 'B', 'Refuta ideias preconcebidas sobre o brasileiro.'),
  (2018, 9, NULL, 'C', 'Relativiza responsabilidades sobre a noção de respeito.'),
  (2018, 9, NULL, 'D', 'Exemplifica conceitos contidos na literatura e na sociologia.'),
  (2018, 9, NULL, 'E', 'Expõe a ineficácia dos estudos para alterar tal comportamento.'),
  (2018, 10, NULL, 'A', 'Incorpora seletivamente o discurso do seu opressor.'),
  (2018, 10, NULL, 'B', 'Submete-se à discriminação como meio de fortalecimento.'),
  (2018, 10, NULL, 'C', 'Engaja-se na denúncia do passado de opressão e injustiças.'),
  (2018, 10, NULL, 'D', 'Sofre uma perda de identidade e de noção de pertencimento.'),
  (2018, 10, NULL, 'E', 'Acredita esporadicamente na utopia de uma sociedade igualitária.'),
  (2018, 11, NULL, 'A', 'Estabelecer limites entre o corpo e a composição.'),
  (2018, 11, NULL, 'B', 'Fazer do corpo um suporte privilegiado de expressão.'),
  (2018, 11, NULL, 'C', 'Discutir políticas e ideologias sobre o corpo como arte.'),
  (2018, 11, NULL, 'D', 'Compreender a autonomia do corpo no contexto da obra.'),
  (2018, 11, NULL, 'E', 'Destacar o corpo do artista em contato com o expectador.'),
  (2018, 12, NULL, 'A', 'Buscam convencer o leitor, incitando o uso do aplicativo.'),
  (2018, 12, NULL, 'B', 'Definem o aplicativo, revelando o ponto de vista da autora,.'),
  (2018, 12, NULL, 'C', 'Evidenciam a subjetividade, explorando a entonação emotiva.'),
  (2018, 12, NULL, 'D', 'Expõem dados sobre o aplicativo, usando linguagem denotativa.'),
  (2018, 12, NULL, 'E', 'Objetivam manter um diálogo com o leitor, recorrendo a uma indagação.'),
  (2018, 13, NULL, 'A', 'Medicalizada, que relaciona a prática de exercícios físicos por qualquer indivíduo à promoção da saúde.'),
  (2018, 13, NULL, 'B', 'Ampliada, que considera aspectos sociais intervenientes na prática de exercícios no cotidiano.'),
  (2018, 13, NULL, 'C', 'Crítica, que associa a interferência das tarefas da casa ao sedentarismo do indivíduo.'),
  (2018, 13, NULL, 'D', 'Focalizada, que atribui ao indivíduo a responsabilidade pela prevenção de doenças.'),
  (2018, 13, NULL, 'E', 'Geracional, que preconiza a representação do culto à jovialidade.'),
  (2018, 14, NULL, 'A', 'Configura uma discussão sobre os altos índices de abuso físico contra as peruanas.'),
  (2018, 14, NULL, 'B', 'Propõe um novo formato no enredo dos concursos de beleza feminina'),
  (2018, 14, NULL, 'C', 'Condena o rigor estético exigido pelos concursos tradicionais.'),
  (2018, 14, NULL, 'D', 'Recupera informações sensacionalistas a respeito desse tema.'),
  (2018, 14, NULL, 'E', 'Subverte a função social da fala das candidatas a miss.'),
  (2018, 15, NULL, 'A', 'Configura o estreitamento da linguagem poética.'),
  (2018, 15, NULL, 'B', 'Reflete as lacunas da lucidez em desconstrução.'),
  (2018, 15, NULL, 'C', 'Projeta a persistência das emoções reprimidas.'),
  (2018, 15, NULL, 'D', 'Repercute a consciência da agonia antecipada.'),
  (2018, 15, NULL, 'E', 'Revela a fragmentação das relações humanas.'),
  (2018, 16, NULL, 'A', 'Amalgamada pelo processo comum de desertificação e de solidão.'),
  (2018, 16, NULL, 'B', 'Fortalecida pela adversidade extensiva à terra e aos seres vivos'),
  (2018, 16, NULL, 'C', 'Redimensionada pela intensidade da luz e da exuberância local.'),
  (2018, 16, NULL, 'D', 'Imersa num drama existencial de identidade e de origem.'),
  (2018, 16, NULL, 'E', 'Imobilizada pela escassez e pela opressão do ambiente.'),
  (2018, 17, NULL, 'A', 'Primeira pessoa do singular para imprimir subjetividade ao relato de mais uma desilusão amorosa.'),
  (2018, 17, NULL, 'B', 'Ironia para tratar da relação com os celulares na era de produtos altamente descartáveis.'),
  (2018, 17, NULL, 'C', 'Frases feitas na apresentação de situações amorosas estereotipadas para construir a ambientação do texto.'),
  (2018, 17, NULL, 'D', 'Quebra de expectativa como estratégia argumentativa para ocultar informações.'),
  (2018, 17, NULL, 'E', 'Verbos no tempo pretérito para enfatizar uma aproximação com os fatos abordados ao longo do texto.'),
  (2018, 18, NULL, 'A', 'Estruturas sintáticas semelhantes, para reforçar a velocidade das mudanças da vida.'),
  (2018, 18, NULL, 'B', 'Marcas de interlocução, para aproximar o leitor das experiências vividas pela autora.'),
  (2018, 18, NULL, 'C', 'Formas verbais no presente, para exprimir reais possibilidades de concretização das ações.'),
  (2018, 18, NULL, 'D', 'Construções de oposição, para enfatizar que as expectativas são afetadas pelo inesperado.'),
  (2018, 18, NULL, 'E', 'Sequências descritivas, para promover a identificação do leitor com as situações apresentadas.'),
  (2018, 19, NULL, 'A', 'Criação de memes.'),
  (2018, 19, NULL, 'B', 'Ampliação da blogosfera.'),
  (2018, 19, NULL, 'C', 'Supremacia das ideias cibernéticas.'),
  (2018, 19, NULL, 'D', 'Comercialização de pontos de vista.'),
  (2018, 19, NULL, 'E', 'Banalização do comércio eletrônico.'),
  (2018, 20, NULL, 'A', 'Conflito com os interesses de poder.'),
  (2018, 20, NULL, 'B', 'Silêncio em nome do equilíbrio familiar.'),
  (2018, 20, NULL, 'C', 'Medo instaurado pelas ameaças de punição.'),
  (2018, 20, NULL, 'D', 'Choque imposto pela distância entre as gerações.'),
  (2018, 20, NULL, 'E', 'Apego aos protocolos de conduta segundo os gêneros.'),
  (2018, 21, NULL, 'A', 'Reverência de um povo a seu país.'),
  (2018, 21, NULL, 'B', 'Gênero solene de característica protocolar.'),
  (2018, 21, NULL, 'C', 'Canção concebida sem interferência da oralidade.'),
  (2018, 21, NULL, 'D', 'Escrita de uma fase mais antiga da língua portuguesa.'),
  (2018, 21, NULL, 'E', 'Artefato cultural respeitado por todo o povo brasileiro.'),
  (2018, 22, NULL, 'A', 'Apagamento da identidade linguística.'),
  (2018, 22, NULL, 'B', 'Planejamento linguístico no espaço urbano.'),
  (2018, 22, NULL, 'C', 'Presença marcante da tradição oral na cidade.'),
  (2018, 22, NULL, 'D', 'Disputa de comunidades linguísticas diferentes.'),
  (2018, 22, NULL, 'E', 'Poluição visual promovida pelo multilinguismo.'),
  (2018, 23, NULL, 'A', 'Julgamento da mulher fora do espaço doméstico.'),
  (2018, 23, NULL, 'B', 'Relato sobre as condições de trabalho no Estado Novo.'),
  (2018, 23, NULL, 'C', 'Destaque a grupos populares na condição de protagonistas'),
  (2018, 23, NULL, 'D', 'Processo de inclusão do palavrão nos hábitos de linguagem.'),
  (2018, 23, NULL, 'E', 'Vínculo entre as transformações urbanas e os papéis femininos.'),
  (2018, 24, NULL, 'A', 'Impessoalidade, na organização da objetividade das informações, como em “Este artigo tem por finalidade” e “Evidencia-se”.'),
  (2018, 24, NULL, 'B', 'Seleção lexical, no desenvolvimento sequencial do texto, como em “imaginário racista” e “estética do negro”.'),
  (2018, 24, NULL, 'C', 'Metaforização, relativa à construção dos sentidos figurados, como nas expressões “descolonização estética” e “discurso midiático-publicitário”.'),
  (2018, 24, NULL, 'D', 'Nominalização, produzida por meio de processos derivacionais na formação de palavras, como “inferiorização” e “desvalorização”.'),
  (2018, 24, NULL, 'E', 'Adjetivação, organizada para criar uma terminologia antirracista, como em “ética da diversidade” e “descolonização estética”.'),
  (2018, 25, NULL, 'A', 'Romper com a linearidade das ações da narrativa literária.'),
  (2018, 25, NULL, 'B', 'Ilustrar de modo fidedigno passagens representativas da história.'),
  (2018, 25, NULL, 'C', 'Articular a tensão do romance à desproporcionalidade das formas.'),
  (2018, 25, NULL, 'D', 'Potencializar a dramaticidade do episódio com recursos das artes visuais.'),
  (2018, 25, NULL, 'E', 'Desconstruir a diagramação do texto literário pelo desequilíbrio da composição.'),
  (2018, 26, NULL, 'A', 'Procura entender o próximo, assumindo atitudes positivas como simpatia, empatia, honestidade, compaixão, confiança e solidariedade, o que caracteriza o valor da igualdade.'),
  (2018, 26, NULL, 'B', 'Faz com que todos possam ser iguais e receber o mesmo tratamento, assegurando imparcialidade, oportunidades e tratamentos iguais para todos, o que caracteriza o valor da amizade.'),
  (2018, 26, NULL, 'C', 'Dá o melhor de si na vivência das diversas atividades relacionadas ao esporte ou aos jogos, participando e progredindo de acordo com seus objetivos, o que caracteriza o valor da coragem.'),
  (2018, 26, NULL, 'D', 'Manifesta a habilidade de enfrentar a dor, o sofrimento, o medo, a incerteza e a intimidação nas atividades, agindo corretamente contra a vergonha, a desonra e o desânimo, o que caracteriza o valor da determinação.'),
  (2018, 26, NULL, 'E', 'Inclui em suas ações o fair play (jogo limpo), a honestidade, o sentimento positivo de consideração por outra pessoa, o conhecimento dos seus limites, a valorização de sua própria saúde e o combate ao doping, o que caracteriza o valor do respeito.'),
  (2018, 27, NULL, 'A', 'Evidenciar a descoberta recente que comprova a explosão de matéria e energia.'),
  (2018, 27, NULL, 'B', 'Resumir os resultados de uma pesquisa que trouxe evidências para a teoria do Big Bang.'),
  (2018, 27, NULL, 'C', 'Sintetizar a ideia de que a teoria da expansão de matéria e energia substitui a teoria da explosão.'),
  (2018, 27, NULL, 'D', 'Destacar a experiência que confirma uma investigação anterior sobre a teoria de matéria e energia.'),
  (2018, 27, NULL, 'E', 'Condensar a conclusão de que a explosão de matéria e energia ocorre em um ponto microscópico.'),
  (2018, 28, NULL, 'A', 'Reaproveitamento de material.'),
  (2018, 28, NULL, 'B', 'Facilidade na separação do lixo.'),
  (2018, 28, NULL, 'C', 'Melhoria da condição do catador.'),
  (2018, 28, NULL, 'D', 'Preservação de recursos naturais.'),
  (2018, 28, NULL, 'E', 'Geração de renda para o trabalhador.'),
  (2018, 29, NULL, 'A', 'Ressignificação do jogo de luz e sombra, nos moldes surrealistas.'),
  (2018, 29, NULL, 'B', 'Imposição do acaso sobre a técnica, como crítica à arte realista.'),
  (2018, 29, NULL, 'C', 'Composição experimental, fragmentada e de contornos difusos.'),
  (2018, 29, NULL, 'D', 'Abstração radical, voltada para a própria linguagem fotográfica.'),
  (2018, 29, NULL, 'E', 'Imitação de formas humanas, com base em diferentes objetos.'),
  (2018, 30, NULL, 'A', 'Representação da infância, redimensionada no resgate da memória.'),
  (2018, 30, NULL, 'B', 'Associação de imagens desconexas, articuladas por uma fala delirante.'),
  (2018, 30, NULL, 'C', 'Expressão autobiográfica, fundada no relato de experiências de alteridade.'),
  (2018, 30, NULL, 'D', 'Incorporação de elementos fantásticos, explicitada por versos incoerentes'),
  (2018, 30, NULL, 'E', 'Transgressão à razão, ecoada na desconstrução de referências temporais.'),
  (2018, 31, NULL, 'A', 'Fomentaram uma tecnocracia, promovendo uma vivência mais lúdica e irreverente.'),
  (2018, 31, NULL, 'B', 'Promoveram o surgimento de atletas mais habilidosos, para que fossem inovadores.'),
  (2018, 31, NULL, 'C', 'Incentivaram a associação dessa manifestação à fruição, favorecendo o improviso.'),
  (2018, 31, NULL, 'D', 'Tornaram a modalidade em um produto a ser consumido, negando sua dimensão criativa.'),
  (2018, 31, NULL, 'E', 'Contribuíram para esse esporte ter mais jogadores, bem como acompanhado de torcedores.'),
  (2018, 32, NULL, 'A', 'Disposição cênica dos artistas no espaço teatral.'),
  (2018, 32, NULL, 'B', 'Integração de diversas linguagens artísticas.'),
  (2018, 32, NULL, 'C', 'Sobreposição entre música e texto literário.'),
  (2018, 32, NULL, 'D', 'Manutenção de um diálogo com o público.'),
  (2018, 32, NULL, 'E', 'Adoção de um enredo como fio condutor.'),
  (2018, 33, NULL, 'A', 'Reportagem, pois busca convencer o interlocutor da tese defendida ao longo do texto.'),
  (2018, 33, NULL, 'B', 'Resumo, pois promove o contato rápido do leitor com uma informação desconhecida.'),
  (2018, 33, NULL, 'C', 'Sinopse, pois sintetiza as informações relevantes de uma obra de modo impessoal.'),
  (2018, 33, NULL, 'D', 'Instrução, pois ensina algo por meio de explicações sobre uma obra específica.'),
  (2018, 33, NULL, 'E', 'Resenha, pois apresenta uma produção intelectual de forma crítica.'),
  (2018, 34, NULL, 'A', 'Evidenciar a simetria na disposição das peças.'),
  (2018, 34, NULL, 'B', 'Materializar a técnica sem função utilitária.'),
  (2018, 34, NULL, 'C', 'Abandonar a regularidade na composição.'),
  (2018, 34, NULL, 'D', 'Anular possibilidades de leituras afetivas.'),
  (2018, 34, NULL, 'E', 'Integrar o suporte em sua constituição.'),
  (2018, 35, NULL, 'A', 'Hipocrisia do discurso alicerçado sobre o senso comum.'),
  (2018, 35, NULL, 'B', 'Mudança de paradigmas de imagem atribuídos à mulher.'),
  (2018, 35, NULL, 'C', 'Tentativa de estabelecer preceitos da psicologia feminina.'),
  (2018, 35, NULL, 'D', 'Importância da correlação entre ações e efeitos causados.'),
  (2018, 35, NULL, 'E', 'Valorização da sensibilidade como característica de gênero.'),
  (2018, 36, NULL, 'A', 'Terminologia mencionada é incorreta.'),
  (2018, 36, NULL, 'B', 'Nomeação minimiza a percepção subjetiva.'),
  (2018, 36, NULL, 'C', 'Palavra é aplicada a outro espaço geográfico.'),
  (2018, 36, NULL, 'D', 'Designação atribuída ao termo é desconhecida.'),
  (2018, 36, NULL, 'E', 'Definição modifica o significado do termo no dicionário.'),
  (2018, 37, NULL, 'A', 'Ter mais de mil palavras conhecidas.'),
  (2018, 37, NULL, 'B', 'Ter palavras diferentes de uma linguagem secreta.'),
  (2018, 37, NULL, 'C', 'Ser consolidado por objetos formais de registro.'),
  (2018, 37, NULL, 'D', 'Ser utilizado por advogados em situações formais.'),
  (2018, 37, NULL, 'E', 'Ser comum em conversas no ambiente de trabalho.'),
  (2018, 38, NULL, 'A', 'Alternância das pessoas do discurso que determinam o foco narrativo.'),
  (2018, 38, NULL, 'B', 'Utilização de formas verbais que marcam tempos narrativos variados.'),
  (2018, 38, NULL, 'C', 'Indeterminação dos sujeitos de ações que caracterizam os eventos narrados.'),
  (2018, 38, NULL, 'D', 'Justaposição de frases que relacionam semanticamente os acontecimentos narrados.'),
  (2018, 38, NULL, 'E', 'Recorrência de expressões adverbiais que organizam temporalmente a narrativa.'),
  (2018, 39, NULL, 'A', 'Trazem informações explícitas sobre a presença do glúten.'),
  (2018, 39, NULL, 'B', 'Oferecem várias opções de sabor para esses consumidores.'),
  (2018, 39, NULL, 'C', 'Classificam o produto como adequado para o consumidor celíaco.'),
  (2018, 39, NULL, 'D', 'Influenciam o consumo de alimentos especiais para esses consumidores.'),
  (2018, 39, NULL, 'E', 'Variam na forma de apresentação de informações relevantes para esse público.'),
  (2018, 40, NULL, 'A', 'Limite predeterminado de extensão do texto.'),
  (2018, 40, NULL, 'B', 'Interesse pela participação de jovens.'),
  (2018, 40, NULL, 'C', 'Atualidade do enredo proposto.'),
  (2018, 40, NULL, 'D', 'Fidelidade a fatos cotidianos.'),
  (2018, 40, NULL, 'E', 'Dinâmica da sequência narrativa.'),
  (2018, 41, NULL, 'A', 'Indicação de diversos canais de atendimento.'),
  (2018, 41, NULL, 'B', 'Divulgação do Centro de Defesa da Mulher.'),
  (2018, 41, NULL, 'C', 'Informação sobre a duração da campanha.'),
  (2018, 41, NULL, 'D', 'Apresentação dos diversos apoiadores.'),
  (2018, 41, NULL, 'E', 'Utilização da imagem das três mulheres.'),
  (2018, 42, NULL, 'A', 'Referência à censura e à opressão para alegorizar a falta de liberdade de expressão característica da época.'),
  (2018, 42, NULL, 'B', 'Valorização de situações do cotidiano para atenuar os sentimentos de revolta em relação ao governo instituído.'),
  (2018, 42, NULL, 'C', 'Utilização de metáforas e ironias para expressar um olhar crítico em relação à situação social e política do país.'),
  (2018, 42, NULL, 'D', 'Tendência realista para documentar com verossimilhança o drama da população brasileira durante o Regime Militar.'),
  (2018, 42, NULL, 'E', 'Sobreposição das manifestações populares pelo discurso oficial para destacar o autoritarismo do momento histórico.'),
  (2018, 43, NULL, 'A', 'Argumento biológico para justificar desigualdades históricas e sociais.'),
  (2018, 43, NULL, 'B', 'Discurso midiático que atua historicamente na desconstrução do mito do sexo frágil.'),
  (2018, 43, NULL, 'C', 'Apelo para a preservação do futebol como uma modalidade praticada apenas pelos homens.'),
  (2018, 43, NULL, 'D', 'Olhar feminista que qualifica o futebol como uma atividade masculinizante para as mulheres.'),
  (2018, 43, NULL, 'E', 'Receio de que sua inserção subverta o “esporte-rei” ao demonstrarem suas capacidades de jogo.'),
  (2018, 44, NULL, 'A', 'Seleção de cópias integrais.'),
  (2018, 44, NULL, 'B', 'Busca em sites especializados.'),
  (2018, 44, NULL, 'C', 'Simulação da atividade docente.'),
  (2018, 44, NULL, 'D', 'Comparação de padrões estruturais.'),
  (2018, 44, NULL, 'E', 'Identificação de sequência de fonemas.'),
  (2018, 45, NULL, 'A', 'Deslocamento das tecnologias de suas funções habituais.'),
  (2018, 45, NULL, 'B', 'Perspectiva de funcionamento do dispositivo de GPS.'),
  (2018, 45, NULL, 'C', 'Ato de guiar sua bicicleta pelas ruas da cidade.'),
  (2018, 45, NULL, 'D', 'Análise dos problemas de mobilidade urbana.'),
  (2018, 45, NULL, 'E', 'Foco na promoção cultural da sua cidade.'),
  (2018, 46, NULL, 'A', 'Preservação cultural dos territórios ocupados.'),
  (2018, 46, NULL, 'B', 'Formação humanitária da sociedade europeia.'),
  (2018, 46, NULL, 'C', 'Catalogação de dados úteis aos propósitos colonialistas.'),
  (2018, 46, NULL, 'D', 'Desenvolvimento de técnicas matemáticas de construção de cartas.'),
  (2018, 46, NULL, 'E', 'Consolidação do conhecimento topográfico como campo acadêmico.'),
  (2018, 47, NULL, 'A', 'Surgimento do monasticismo guerreiro, ocasionado pelas cruzadas.'),
  (2018, 47, NULL, 'B', 'Descentralização do poder eclesiástico, produzida pelo feudalismo.'),
  (2018, 47, NULL, 'C', 'Alastramento da peste bubônica, provocado pela expansão comercial.'),
  (2018, 47, NULL, 'D', 'Afirmação da fraternidade mendicante, estimulada pela reforma espiritual.'),
  (2018, 47, NULL, 'E', 'Criação das faculdades de medicina, promovida pelo renascimento urbano.'),
  (2018, 48, NULL, 'A', 'Imposição ideológica e normas hierárquicas.'),
  (2018, 48, NULL, 'B', 'Determinação divina e soberania monárquica.'),
  (2018, 48, NULL, 'C', 'Intervenção consensual e autonomia comunitária.'),
  (2018, 48, NULL, 'D', 'Mediação jurídica e regras contratualistas.'),
  (2018, 48, NULL, 'E', 'Gestão coletiva e obrigações tributárias.'),
  (2018, 49, NULL, 'A', 'Reunir os antagonismos das opiniões ao método dialético.'),
  (2018, 49, NULL, 'B', 'Ajustar a clareza do conhecimento ao inatismo das ideias.'),
  (2018, 49, NULL, 'C', 'Associar a certeza do intelecto à imutabilidade da verdade.'),
  (2018, 49, NULL, 'D', 'Conciliar o rigor da investigação à inquietude do questionamento.'),
  (2018, 49, NULL, 'E', 'Compatibilizar as estruturas do pensamento aos princípios fundamentais.'),
  (2018, 50, NULL, 'A', 'Impacto do medo da corrida armamentista.'),
  (2018, 50, NULL, 'B', 'Democratização do acesso à escola pública.'),
  (2018, 50, NULL, 'C', 'Preconceito de gênero no transporte coletivo.'),
  (2018, 50, NULL, 'D', 'Deflagração do movimento por igualdade civil.'),
  (2018, 50, NULL, 'E', 'Eclosão da rebeldia no comportamento juvenil.'),
  (2018, 51, NULL, 'A', 'Reiterar a ortodoxia religiosa contra os heréticos.'),
  (2018, 51, NULL, 'B', 'Sustentar racionalmente doutrina alicerçada na fé.'),
  (2018, 51, NULL, 'C', 'Explicar as virtudes teologais pela demonstração.'),
  (2018, 51, NULL, 'D', 'Flexibilizar a interpretação oficial dos textos sagrados.'),
  (2018, 51, NULL, 'E', 'Justificar pragmaticamente crença livre de dogmas.'),
  (2018, 52, NULL, 'A', 'Predisposição ao conhecimento.'),
  (2018, 52, NULL, 'B', 'Submissão ao transcendente.'),
  (2018, 52, NULL, 'C', 'Tradição epistemológica.'),
  (2018, 52, NULL, 'D', 'Condição original.'),
  (2018, 52, NULL, 'E', 'Vocação política.'),
  (2018, 53, NULL, 'A', 'Expansão de áreas metropolitanas.'),
  (2018, 53, NULL, 'B', 'Emancipação de novos municípios.'),
  (2018, 53, NULL, 'C', 'Consolidação de domínios jurídicos.'),
  (2018, 53, NULL, 'D', 'Articulação de redes multiescalares.'),
  (2018, 53, NULL, 'E', 'Redefinição de regiões administrativas.'),
  (2018, 54, NULL, 'A', 'Utilização do trabalho escravo.'),
  (2018, 54, NULL, 'B', 'Implantação de polos urbanos.'),
  (2018, 54, NULL, 'C', 'Devastação de áreas naturais.'),
  (2018, 54, NULL, 'D', 'Ocupação de terras indígenas.'),
  (2018, 54, NULL, 'E', 'Expropriação de riquezas locais.'),
  (2018, 55, NULL, 'A', 'Busca da neutralidade política.'),
  (2018, 55, NULL, 'B', 'Estímulo à competição comercial.'),
  (2018, 55, NULL, 'C', 'Subordinação à potência hegemônica.'),
  (2018, 55, NULL, 'D', 'Elasticidade das fronteiras geográficas.'),
  (2018, 55, NULL, 'E', 'Compartilhamento de pesquisas científicas.'),
  (2018, 56, NULL, 'A', '![Alternativa A](/midia/enem/2018/q056/9ad1e865-74b9-4c33-991e-eab7f66ae7d2.webp)'),
  (2018, 56, NULL, 'B', '![Alternativa B](/midia/enem/2018/q056/4ecfea3f-1d67-4668-9041-ad8b9be69038.webp)'),
  (2018, 56, NULL, 'C', '![Alternativa C](/midia/enem/2018/q056/5b7d9bd1-6080-4c31-b025-a76d140a508d.webp)'),
  (2018, 56, NULL, 'D', '![Alternativa D](/midia/enem/2018/q056/ea71e02b-2a5b-4f59-a99f-ed2cbe8fa18f.webp)'),
  (2018, 56, NULL, 'E', '![Alternativa E](/midia/enem/2018/q056/abae7699-1f0c-46f4-8556-55b915d9552f.webp)'),
  (2018, 57, NULL, 'A', 'Feminista.'),
  (2018, 57, NULL, 'B', 'Sufragista.'),
  (2018, 57, NULL, 'C', 'Socialista.'),
  (2018, 57, NULL, 'D', 'Republicano.'),
  (2018, 57, NULL, 'E', 'Abolicionista.'),
  (2018, 58, NULL, 'A', 'Conter a abertura econômica para conseguir a adesão das elites.'),
  (2018, 58, NULL, 'B', 'Impedir a ingerência externa para garantir a conservação de direitos.'),
  (2018, 58, NULL, 'C', 'Regulamentar os meios de comunicação para coibir os partidos de oposição.'),
  (2018, 58, NULL, 'D', 'Aprovar os projetos reformistas para atender a mobilização de setores trabalhistas.'),
  (2018, 58, NULL, 'E', 'Incrementar o processo de desestatização para diminuir a pressão da opinião pública.'),
  (2018, 59, NULL, 'A', 'Fraqueza bélica dos protestantes batavos.'),
  (2018, 59, NULL, 'B', 'Comércio transatlântico da África ocidental.'),
  (2018, 59, NULL, 'C', 'Auxílio financeiro dos negociantes flamengos.'),
  (2018, 59, NULL, 'D', 'Diplomacia internacional dos Estados ibéricos.'),
  (2018, 59, NULL, 'E', 'Interesse econômico dos senhores de engenho.'),
  (2018, 60, NULL, 'A', 'Migração massiva de pessoas atingidas por catástrofe natural.'),
  (2018, 60, NULL, 'B', 'Hibridização cultural de grupos caracterizados por homogeneidade social.'),
  (2018, 60, NULL, 'C', 'Desmobilização voluntária de militantes cooptados por seitas extremistas.'),
  (2018, 60, NULL, 'D', 'Peregrinação religiosa de fiéis orientados por lideranças fundamentalistas.'),
  (2018, 60, NULL, 'E', 'Desterritorialização forçada de populações afetadas por conflitos armados.'),
  (2018, 61, NULL, 'A', 'Autonomia de atuação das multinacionais.'),
  (2018, 61, NULL, 'B', 'Descentralização da cobrança tributária.'),
  (2018, 61, NULL, 'C', 'Flexibilização das reservas cambiais.'),
  (2018, 61, NULL, 'D', 'Liberdade de remessa de ganhos.'),
  (2018, 61, NULL, 'E', 'Captação de recursos do exterior.'),
  (2018, 62, NULL, 'A', 'abdicação da interferência militar em conflito local.'),
  (2018, 62, NULL, 'B', 'busca da preeminência étnica sobre o espaço nacional.'),
  (2018, 62, NULL, 'C', 'admissão da participação proativa em blocos regionais.'),
  (2018, 62, NULL, 'D', 'rompimento com os interesses geopolíticos das potências globais.'),
  (2018, 62, NULL, 'E', 'compromisso com as resoluções emanadas dos organismos internacionais.'),
  (2018, 63, NULL, 'A', 'Cobertura vegetal com porte arbóreo.'),
  (2018, 63, NULL, 'B', 'Barreiras orográficas com altitudes elevadas.'),
  (2018, 63, NULL, 'C', 'Pressão atmosférica com diferença acentuada.'),
  (2018, 63, NULL, 'D', 'Superfície continental com refletividade intensa.'),
  (2018, 63, NULL, 'E', 'Correntes marinhas com direções convergentes.'),
  (2018, 64, NULL, 'A', 'Expressão do valor das festividades da população pobre.'),
  (2018, 64, NULL, 'B', 'Ferramenta para submeter os cativos ao trabalho forçado.'),
  (2018, 64, NULL, 'C', 'Estratégia de subversão do poder da monarquia portuguesa.'),
  (2018, 64, NULL, 'D', 'Elemento de conversão dos escravos ao catolicismo romano.'),
  (2018, 64, NULL, 'E', 'Instrumento para minimizar o sentimento de desamparo social.'),
  (2018, 65, NULL, 'A', 'Intensificação do uso de contêineres.'),
  (2018, 65, NULL, 'B', 'Compactação das áreas de estocagem.'),
  (2018, 65, NULL, 'C', 'Burocratização dos serviços de alfândega.'),
  (2018, 65, NULL, 'D', 'Redução da profundidade dos atracadouros.'),
  (2018, 65, NULL, 'E', 'Superação da especialização dos cargueiros.'),
  (2018, 66, NULL, 'A', 'Aproximação entre inovação e saberes antigos.'),
  (2018, 66, NULL, 'B', 'Conciliação entre revelação e metafísica platônica.'),
  (2018, 66, NULL, 'C', 'Vinculação entre escolástica e práticas de pesquisa.'),
  (2018, 66, NULL, 'D', 'Separação entre teologia e fundamentalismo religioso.'),
  (2018, 66, NULL, 'E', 'Contraposição entre clericalismo e liberdade de pensamento.'),
  (2018, 67, NULL, 'A', 'Redução do volume dos rios'),
  (2018, 67, NULL, 'B', 'Expansão do lençol freático'),
  (2018, 67, NULL, 'C', 'Diminuição do índice de chuvas'),
  (2018, 67, NULL, 'D', 'Retração do nível dos reservatórios'),
  (2018, 67, NULL, 'E', 'Ampliação do escoamento superficial'),
  (2018, 68, NULL, 'A', 'Implantar as missões cristãs entre as comunidades submetidas.'),
  (2018, 68, NULL, 'B', 'Utilizar a superioridade física dos mercenários africanos.'),
  (2018, 68, NULL, 'C', 'Explorar as rivalidades existentes entre os povos nativos.'),
  (2018, 68, NULL, 'D', 'Introduzir vetores para a disseminação de doenças epidêmicas.'),
  (2018, 68, NULL, 'E', 'Comprar terras para o enfraquecimento das teocracias autóctones.'),
  (2018, 69, NULL, 'A', 'Censura moral das produções culturais.'),
  (2018, 69, NULL, 'B', 'Limite do processo de distensão política.'),
  (2018, 69, NULL, 'C', 'Interferência militar de países estrangeiros.'),
  (2018, 69, NULL, 'D', 'Representação social das agremiações partidárias.'),
  (2018, 69, NULL, 'E', 'Representação social das agremiações partidárias.'),
  (2018, 70, NULL, 'A', 'Valorização dos conhecimentos acumulados.'),
  (2018, 70, NULL, 'B', 'Exposição nos meios de comunicação.'),
  (2018, 70, NULL, 'C', 'Aprofundamento da vivência espiritual.'),
  (2018, 70, NULL, 'D', 'Fortalecimento das relações interpessoais.'),
  (2018, 70, NULL, 'E', 'Reconhecimento na esfera artística.'),
  (2018, 71, NULL, 'A', 'Engajamento de civis analfabetos após a emergência de guerras externas.'),
  (2018, 71, NULL, 'B', 'Insatisfação de militares positivistas após a consolidação da política dos governadores.'),
  (2018, 71, NULL, 'C', 'Rebaixamento de comandantes veteranos após a repressão a insurreições milenaristas.'),
  (2018, 71, NULL, 'D', 'Sublevação das classes populares do campo após a instituição do alistamento obrigatório.'),
  (2018, 71, NULL, 'E', 'Manutenção da mentalidade escravocrata da oficialidade após a queda do regime imperial.'),
  (2018, 72, NULL, 'A', 'Primazia de saberes locais.'),
  (2018, 72, NULL, 'B', 'Ausência de ação antrópica.'),
  (2018, 72, NULL, 'C', 'Insuficiência de recursos naturais.'),
  (2018, 72, NULL, 'D', 'Necessidade de manejo ambiental.'),
  (2018, 72, NULL, 'E', 'Predominância de práticas agropecuárias.'),
  (2018, 73, NULL, 'A', 'Construção de vias terrestres.'),
  (2018, 73, NULL, 'B', 'Preservação do meio ambiente.'),
  (2018, 73, NULL, 'C', 'Preservação do meio ambiente.'),
  (2018, 73, NULL, 'D', 'Intimidação contínua da população local.'),
  (2018, 73, NULL, 'E', 'Domínio cognitivo da configuração espacial.'),
  (2018, 74, NULL, 'A', 'Destacar a sabedoria inata do líder governamental.'),
  (2018, 74, NULL, 'B', 'Atender a necessidade familiar de obediência infantil.'),
  (2018, 74, NULL, 'C', 'Promover o desenvolvimento consistente das atitudes solidárias.'),
  (2018, 74, NULL, 'D', 'Conquistar a aprovação política por meio do apelo carismático.'),
  (2018, 74, NULL, 'E', 'Estimular o interesse acadêmico por meio de exercícios intelectuais.'),
  (2018, 75, NULL, 'A', 'Estabilização da pirâmide etária.'),
  (2018, 75, NULL, 'B', 'Conclusão da transição demográfica.'),
  (2018, 75, NULL, 'C', 'Contenção da entrada de imigrantes.'),
  (2018, 75, NULL, 'D', 'Elevação do crescimento vegetativo.'),
  (2018, 75, NULL, 'E', 'Formação de espaços superpovoados.'),
  (2018, 76, NULL, 'A', 'Negligência das religiões cristãs sobre as moléstias.'),
  (2018, 76, NULL, 'B', 'Desconhecimento das origens das crenças tradicionais.'),
  (2018, 76, NULL, 'C', 'Preferência da população pelos tratamentos alopáticos.'),
  (2018, 76, NULL, 'D', 'Abandono pela comunidade das práticas terapêuticas de magia.'),
  (2018, 76, NULL, 'E', 'Condenação pela ciência dos conhecimentos populares de cura.'),
  (2018, 77, NULL, 'A', 'Árido, com déficit hídrico.'),
  (2018, 77, NULL, 'B', 'Subtropical, com baixas temperaturas.'),
  (2018, 77, NULL, 'C', 'Temperado, com invernos frios e secos.'),
  (2018, 77, NULL, 'D', 'Tropical, com sazonalidade das chuvas.'),
  (2018, 77, NULL, 'E', 'Equatorial, com pluviosidade abundante.'),
  (2018, 78, NULL, 'A', 'Superação da cultura patriarcal.'),
  (2018, 78, NULL, 'B', 'Influência de igrejas protestantes.'),
  (2018, 78, NULL, 'C', 'Pressão do governo revolucionário.'),
  (2018, 78, NULL, 'D', 'Fragilidade das oligarquias regionais.'),
  (2018, 78, NULL, 'E', 'Campanha de extensão da cidadania.'),
  (2018, 79, NULL, 'A', 'Esperança, tida como confiança no porvir.'),
  (2018, 79, NULL, 'B', 'Justiça, interpretada como retidão de caráter.'),
  (2018, 79, NULL, 'C', 'Temperança, marcada pelo domínio da vontade.'),
  (2018, 79, NULL, 'D', 'Coragem, definida como fortitude na dificuldade.'),
  (2018, 79, NULL, 'E', 'Prudência, caracterizada pelo correto uso da razão.'),
  (2018, 80, NULL, 'A', 'Afirmação das origens ancestrais.'),
  (2018, 80, NULL, 'B', 'Fragilização das redes de sociabilidade.'),
  (2018, 80, NULL, 'C', 'Padronização das políticas educacionais.'),
  (2018, 80, NULL, 'D', 'Fragmentação das propriedades agrícolas.'),
  (2018, 80, NULL, 'E', 'Globalização das tecnologias de comunicação.'),
  (2018, 81, NULL, 'A', 'Liberação da circulação de pessoas.'),
  (2018, 81, NULL, 'B', 'Preponderância dos limites naturais.'),
  (2018, 81, NULL, 'C', 'Supressão dos obstáculos aduaneiros.'),
  (2018, 81, NULL, 'D', 'Desvalorização da noção de nacionalismo.'),
  (2018, 81, NULL, 'E', 'Seletividade dos mecanismos segregadores.'),
  (2018, 82, NULL, 'A', 'Constituição de frentes quentes barrando as chuvas convectivas.'),
  (2018, 82, NULL, 'B', 'Formação de anticiclone impedindo a entrada de umidade.'),
  (2018, 82, NULL, 'C', 'Presença de nebulosidade na região de cordilheira.'),
  (2018, 82, NULL, 'D', 'Avanço de massas polares para o continente.'),
  (2018, 82, NULL, 'E', 'Baixa pressão atmosférica no litoral.'),
  (2018, 83, NULL, 'A', 'Essência da ética cristã.'),
  (2018, 83, NULL, 'B', 'Natureza universal da tradição.'),
  (2018, 83, NULL, 'C', 'Certezas inabaláveis da experiência.'),
  (2018, 83, NULL, 'D', 'Abrangência da compreensão humana.'),
  (2018, 83, NULL, 'E', 'Interpretações da realidade circundante.'),
  (2018, 84, NULL, 'A', 'Identificação forçada de homens analfabetos.'),
  (2018, 84, NULL, 'B', 'Monitoramento legal dos pleitos legislativos.'),
  (2018, 84, NULL, 'C', 'Repressão explícita ao exercício de direito.'),
  (2018, 84, NULL, 'D', 'Propaganda direcionada à população do campo.'),
  (2018, 84, NULL, 'E', 'Cerceamento policial dos operários sindicalizados.'),
  (2018, 85, NULL, 'A', 'Disponibilidade de rotas e terras férteis como base da dominação política.'),
  (2018, 85, NULL, 'B', 'Proximidade de áreas populosas como afirmação da superioridade bélica.'),
  (2018, 85, NULL, 'C', 'Submissão à hierarquia e à lei islâmica como controle do poder real.'),
  (2018, 85, NULL, 'D', 'Fuga da península arábica como afastamento dos conflitos sucessórios.'),
  (2018, 85, NULL, 'E', 'Ocupação de região fronteiriça como contenção do avanço mongol.'),
  (2018, 86, NULL, 'A', 'Subsidiar os cultivos de base familiar.'),
  (2018, 86, NULL, 'B', 'Favorecer as práticas de fertilização química.'),
  (2018, 86, NULL, 'C', 'Restringir o emprego de maquinário moderno.'),
  (2018, 86, NULL, 'D', 'Controlar a expansão de sistemas de irrigação.'),
  (2018, 86, NULL, 'E', 'Regulamentar o uso de sementes selecionadas.'),
  (2018, 87, NULL, 'A', 'Pudor inato e instinto maternal.'),
  (2018, 87, NULL, 'B', 'Fragilidade física e necessidade de aceitação.'),
  (2018, 87, NULL, 'C', 'Isolamento social e procura de autoconhecimento.'),
  (2018, 87, NULL, 'D', 'Dependência econômica e desejo de ostentação.'),
  (2018, 87, NULL, 'E', 'Mentalidade fútil e conduta hedonista.'),
  (2018, 88, NULL, 'A', 'Conservação do bioma nativo.'),
  (2018, 88, NULL, 'B', 'Estagnação do setor primário.'),
  (2018, 88, NULL, 'C', 'Utilização de madeira de reflorestamento.'),
  (2018, 88, NULL, 'D', 'Redução da produção de móveis.'),
  (2018, 88, NULL, 'E', 'Retração da indústria alimentícia.'),
  (2018, 89, NULL, 'A', 'Conclusão operacional obtida por lógica dedutiva.'),
  (2018, 89, NULL, 'B', 'Visão de mundo marcada por preconceitos morais.'),
  (2018, 89, NULL, 'C', 'Hábito social condicionado pela religiosidade popular.'),
  (2018, 89, NULL, 'D', 'Conhecimento empírico apropriado pelo senso comum.'),
  (2018, 89, NULL, 'E', 'Padrão de preservação construído por experimentação dirigida.'),
  (2018, 90, NULL, 'A', 'Justificação teísta do direito.'),
  (2018, 90, NULL, 'B', 'Rigidez da hierarquia de classe.'),
  (2018, 90, NULL, 'C', 'Ênfase formalista na administração.'),
  (2018, 90, NULL, 'D', 'Protagonismo do Executivo no poder.'),
  (2018, 90, NULL, 'E', 'Centralidade do indivíduo na sociedade.'),
  (2018, 91, NULL, 'A', 'Movimento vibracional dos átomos, que leva ao encurtamento e à relaxação das ligações'),
  (2018, 91, NULL, 'B', 'Isomerização das ligações N=N, sendo a forma cis do polímero mais compacta que a trans.'),
  (2018, 91, NULL, 'C', 'Tautomerização das unidades monoméricas do polímero, que leva a um composto mais compacto.'),
  (2018, 91, NULL, 'D', 'Ressonância entre os elétrons π do grupo azo e os do anel aromático que encurta as ligações duplas.'),
  (2018, 91, NULL, 'E', 'Variação conformacional das ligações N=N, que resulta em estruturas com diferentes áreas de superfície.'),
  (2018, 92, NULL, 'A', '27.'),
  (2018, 92, NULL, 'B', '32.'),
  (2018, 92, NULL, 'C', '37.'),
  (2018, 92, NULL, 'D', '58.'),
  (2018, 92, NULL, 'E', '67.'),
  (2018, 93, NULL, 'A', 'A tampa de betume.'),
  (2018, 93, NULL, 'B', 'O vestígio de ácido.'),
  (2018, 93, NULL, 'C', 'A barra de ferro.'),
  (2018, 93, NULL, 'D', 'O tubo de cobre.'),
  (2018, 93, NULL, 'E', 'O vaso de barro.'),
  (2018, 94, NULL, 'A', 'Realizar a fermentação lática.'),
  (2018, 94, NULL, 'B', 'Metabolizar aerobicamente a glicose.'),
  (2018, 94, NULL, 'C', 'Produzir aminoácidos a partir de ácidos graxos.'),
  (2018, 94, NULL, 'D', 'Transformar ácidos graxos em glicogênio.'),
  (2018, 94, NULL, 'E', 'Estimular a utilização do glicogênio.'),
  (2018, 95, NULL, 'A', '![Alternativa A](/midia/enem/2018/q095/d24c3089-bc61-4838-89bc-ed8ae201afef.webp)'),
  (2018, 95, NULL, 'B', '![Alternativa B](/midia/enem/2018/q095/4b63ad48-2f25-44a1-9f32-5b74ff0d44d7.webp)'),
  (2018, 95, NULL, 'C', '![Alternativa C](/midia/enem/2018/q095/2e52de04-cc84-416c-bdd9-6352f3706703.webp)'),
  (2018, 95, NULL, 'D', '![Alternativa D](/midia/enem/2018/q095/91481e67-279c-41d7-a544-7132ceeb79e2.webp)'),
  (2018, 95, NULL, 'E', '![Alternativa E](/midia/enem/2018/q095/628ce4f1-4cea-40b7-9518-74cca8780389.webp)'),
  (2018, 96, NULL, 'A', 'Hidrolisar os lipídios.'),
  (2018, 96, NULL, 'B', 'Agir como detergentes.'),
  (2018, 96, NULL, 'C', 'Tornar os lipídios anfifílicos.'),
  (2018, 96, NULL, 'D', 'Promover a secreção de lipases.'),
  (2018, 96, NULL, 'E', 'Estimular o trânsito intestinal dos lipídios.'),
  (2018, 97, NULL, 'A', 'Elétrico da onda de rádio agita elétrons da bobina.'),
  (2018, 97, NULL, 'B', 'Elétrico da onda de rádio cria uma tensão na bobina.'),
  (2018, 97, NULL, 'C', 'Magnético da onda de rádio induz corrente na bobina.'),
  (2018, 97, NULL, 'D', 'Magnético da onda de rádio aquece os fios da bobina.'),
  (2018, 97, NULL, 'E', 'Magnético da onda de rádio diminui a ressonância no interior da bobina.'),
  (2018, 98, NULL, 'A', 'Propicia o fluxo gênico.'),
  (2018, 98, NULL, 'B', 'Intensifica o manejo de espécies.'),
  (2018, 98, NULL, 'C', 'Amplia o processo de ocupação humana.'),
  (2018, 98, NULL, 'D', 'Aumenta o número de indivíduos nas populações.'),
  (2018, 98, NULL, 'E', 'Favorece a formação de ilhas de proteção integral.'),
  (2018, 99, NULL, 'A', '![Alternativa A](/midia/enem/2018/q099/15d1914c-bd03-4dfb-93fb-00ea59ffa5c2.webp)'),
  (2018, 99, NULL, 'B', '![Alternativa B](/midia/enem/2018/q099/39217f9f-218c-48c6-bf9c-788e6509d8d5.webp)'),
  (2018, 99, NULL, 'C', '![Alternativa C](/midia/enem/2018/q099/06a8896c-bc0f-48ab-b602-78665e39653d.webp)'),
  (2018, 99, NULL, 'D', '![Alternativa D](/midia/enem/2018/q099/2cce7be0-9e94-4b6f-aad6-687db7f435a2.webp)'),
  (2018, 99, NULL, 'E', '![Alternativa E](/midia/enem/2018/q099/8de912e3-67b5-430a-8408-165fc86858ac.webp)'),
  (2018, 100, NULL, 'A', 'Redução da síntese de DNA, acelerando o ciclo celular.'),
  (2018, 100, NULL, 'B', 'Saída imediata do ciclo celular, antecipando a proteção do DNA.'),
  (2018, 100, NULL, 'C', 'Ativação de outras proteínas reguladoras, induzindo a apoptose.'),
  (2018, 100, NULL, 'D', 'Manutenção da estabilidade genética, favorecendo a longevidade.'),
  (2018, 100, NULL, 'E', 'Proliferação celular exagerada, resultando na formação de um tumor.'),
  (2018, 101, NULL, 'A', 'Existência de numerosas glândulas sudoríparas na epiderme.'),
  (2018, 101, NULL, 'B', 'Eliminação de excretas nitrogenadas de forma concentrada.'),
  (2018, 101, NULL, 'C', 'Desenvolvimento do embrião no interior de ovo com casca.'),
  (2018, 101, NULL, 'D', 'Capacidade de controlar a temperatura corporal.'),
  (2018, 101, NULL, 'E', 'Respiração realizada por pulmões foliáceos.'),
  (2018, 102, NULL, 'A', 'Reagindo como agente oxidante.'),
  (2018, 102, NULL, 'B', 'Deslocando o equilíbrio químico.'),
  (2018, 102, NULL, 'C', 'Diminuindo a energia de ativação.'),
  (2018, 102, NULL, 'D', 'Precipitando cloreto de mercúrio.'),
  (2018, 102, NULL, 'E', 'Absorvendo a energia da luz visível.'),
  (2018, 103, NULL, 'A', '8,6 hertz.'),
  (2018, 103, NULL, 'B', '13,5 hertz.'),
  (2018, 103, NULL, 'C', '375 hertz.'),
  (2018, 103, NULL, 'D', '1 350 hertz.'),
  (2018, 103, NULL, 'E', '4 860 hertz.'),
  (2018, 104, NULL, 'A', 'Pinça.'),
  (2018, 104, NULL, 'B', 'Alicate.'),
  (2018, 104, NULL, 'C', 'Quebra-nozes.'),
  (2018, 104, NULL, 'D', 'Carrinho de mão.'),
  (2018, 104, NULL, 'E', 'Abridor de garrafa.'),
  (2018, 105, NULL, 'A', 'Terem elétrons no subnível f'),
  (2018, 105, NULL, 'B', 'Serem elementos de transição interna.'),
  (2018, 105, NULL, 'C', 'Pertencerem ao mesmo grupo na tabela periódica.'),
  (2018, 105, NULL, 'D', 'Terem seus elétrons mais externos nos níveis 4 e 5, respectivamente.'),
  (2018, 105, NULL, 'E', 'Estarem localizados na família dos alcalinos terrosos e alcalinos, respectivamente.'),
  (2018, 106, NULL, 'A', 'Bertioga e Marambaia; Alcobaça e Olivença.'),
  (2018, 106, NULL, 'B', 'Itirapina e Itapeva; Marambaia e Massambaba.'),
  (2018, 106, NULL, 'C', 'Itirapina e Marambaia; Alcobaça e Itirapina.'),
  (2018, 106, NULL, 'D', 'Itirapina e Peti; Alcobaça e Marambaia.'),
  (2018, 106, NULL, 'E', 'Itirapina e Olivença; Marambaia e Peti.'),
  (2018, 107, NULL, 'A', 'Ampliação da variabilidade genética.'),
  (2018, 107, NULL, 'B', 'Produção de frutos das duas espécies.'),
  (2018, 107, NULL, 'C', 'Manutenção do genótipo da planta híbrida.'),
  (2018, 107, NULL, 'D', 'Reprodução de clones das plantas parentais.'),
  (2018, 107, NULL, 'E', 'Modificação do genoma decorrente da transgenia.'),
  (2018, 108, NULL, 'A', '![Alternativa A](/midia/enem/2018/q108/5bf4be63-9cdc-4345-9373-3ac1c875eecf.webp)'),
  (2018, 108, NULL, 'B', '![Alternativa B](/midia/enem/2018/q108/46eada6c-6947-40db-a273-d617a5c919fb.webp)'),
  (2018, 108, NULL, 'C', '![Alternativa C](/midia/enem/2018/q108/001d6f5b-f5c2-4515-9473-cc7f7fbd7fbc.webp)'),
  (2018, 108, NULL, 'D', '![Alternativa D](/midia/enem/2018/q108/01b43818-603a-4b13-989c-4b35205fb693.webp)'),
  (2018, 108, NULL, 'E', '![Alternativa E](/midia/enem/2018/q108/d6e28a0e-c225-4098-9735-31a69e9072ba.webp)'),
  (2018, 109, NULL, 'A', '1'),
  (2018, 109, NULL, 'B', '2'),
  (2018, 109, NULL, 'C', '3'),
  (2018, 109, NULL, 'D', '4'),
  (2018, 109, NULL, 'E', '5'),
  (2018, 110, NULL, 'A', 'Trincas de nucleotídeos que codificam os aminoácidos.'),
  (2018, 110, NULL, 'B', 'Localização de todos os genes encontrados em um genoma.'),
  (2018, 110, NULL, 'C', 'Codificação de sequências repetidas presentes em um genoma.'),
  (2018, 110, NULL, 'D', 'Conjunto de todos os RNAs mensageiros transcritos em um organismo.'),
  (2018, 110, NULL, 'E', 'Todas as sequências de pares de bases presentes em um organismo.'),
  (2018, 111, NULL, 'A', 'Diminuição do cálice.'),
  (2018, 111, NULL, 'B', 'Alongamento do ovário.'),
  (2018, 111, NULL, 'C', 'Disponibilização do néctar.'),
  (2018, 111, NULL, 'D', 'Intensificação da cor das pétalas.'),
  (2018, 111, NULL, 'E', 'Aumento do número de estames.'),
  (2018, 112, NULL, 'A', '![Alternativa A](/midia/enem/2018/q112/a8daacce-2963-4265-b69d-59f96f3fb4c6.webp)'),
  (2018, 112, NULL, 'B', '![Alternativa B](/midia/enem/2018/q112/4f0d6fdc-8e57-4a96-8b66-fb746604c8af.webp)'),
  (2018, 112, NULL, 'C', '![Alternativa C](/midia/enem/2018/q112/5273706e-79db-463f-a8aa-3a7b49fe04d1.webp)'),
  (2018, 112, NULL, 'D', '![Alternativa D](/midia/enem/2018/q112/e668e88c-a069-4cba-9e81-8259219a152e.webp)'),
  (2018, 112, NULL, 'E', '![Alternativa E](/midia/enem/2018/q112/7caf2b8c-8ebe-403b-a7cb-ef0fde264fb3.webp)'),
  (2018, 113, NULL, 'A', 'Reduzir a quantidade de resíduos tóxicos nos efluentes da lavagem.'),
  (2018, 113, NULL, 'B', 'Eliminar a necessidade de tratamento da água consumida.'),
  (2018, 113, NULL, 'C', 'Elevar a capacidade de clareamento dos jeans.'),
  (2018, 113, NULL, 'D', 'Aumentar a resistência do jeans a peróxidos.'),
  (2018, 113, NULL, 'E', 'Associar ação bactericida ao clareamento.'),
  (2018, 114, NULL, 'A', '6,2.'),
  (2018, 114, NULL, 'B', '15,6.'),
  (2018, 114, NULL, 'C', '70,0.'),
  (2018, 114, NULL, 'D', '622,2.'),
  (2018, 114, NULL, 'E', '1 120,0.'),
  (2018, 115, NULL, 'A', 'Exaustor.'),
  (2018, 115, NULL, 'B', 'Computador.'),
  (2018, 115, NULL, 'C', 'Aspirador de pó.'),
  (2018, 115, NULL, 'D', 'Churrasqueira elétrica.'),
  (2018, 115, NULL, 'E', 'Secadora de roupas.'),
  (2018, 116, NULL, 'A', '![Alternativa A](/midia/enem/2018/q116/3eaf75c7-ef77-48b0-aad3-94a8b52a6ce2.webp)'),
  (2018, 116, NULL, 'B', '![Alternativa B](/midia/enem/2018/q116/b6068734-cd1c-4dc6-ab56-a68d692dc4ea.webp)'),
  (2018, 116, NULL, 'C', '![Alternativa C](/midia/enem/2018/q116/6d6ead61-fc78-43c3-8636-bd86b858325b.webp)'),
  (2018, 116, NULL, 'D', '![Alternativa D](/midia/enem/2018/q116/8f024003-e8cd-4bc0-8000-464bdf4a0778.webp)'),
  (2018, 116, NULL, 'E', '![Alternativa E](/midia/enem/2018/q116/85dd2cd6-fc8f-4f02-802f-7a0b7d0533c1.webp)'),
  (2018, 117, NULL, 'A', 'I'),
  (2018, 117, NULL, 'B', 'II'),
  (2018, 117, NULL, 'C', 'III'),
  (2018, 117, NULL, 'D', 'IV'),
  (2018, 117, NULL, 'E', 'V'),
  (2018, 118, NULL, 'A', 'Ionização.'),
  (2018, 118, NULL, 'B', 'Dilatação.'),
  (2018, 118, NULL, 'C', 'Dissociação.'),
  (2018, 118, NULL, 'D', 'Quebra de ligações covalentes.'),
  (2018, 118, NULL, 'E', 'Formação de ligações metálicas.'),
  (2018, 119, NULL, 'A', 'Esquistossomose.'),
  (2018, 119, NULL, 'B', 'Leptospirose.'),
  (2018, 119, NULL, 'C', 'Leishmaniose.'),
  (2018, 119, NULL, 'D', 'Hanseníase.'),
  (2018, 119, NULL, 'E', 'Aids.'),
  (2018, 120, NULL, 'A', 'O alto-falante E funciona normalmente e o D entra em curto-circuito e não emite som.'),
  (2018, 120, NULL, 'B', 'O alto-falante E emite ondas sonoras com frequências ligeiramente diferentes do alto-falante D provocando o fenômeno de batimento.'),
  (2018, 120, NULL, 'C', 'O alto-falante E emite ondas sonoras com frequências e fases diferentes do alto-falante D provocando o fenômeno conhecido como ruído.'),
  (2018, 120, NULL, 'D', 'O alto-falante E emite ondas sonoras que apresentam um lapso de tempo em relação às emitidas pelo alto-falante D provocando o fenômeno de reverberação.'),
  (2018, 120, NULL, 'E', 'O alto-falante E emite ondas sonoras em oposição de fase às emitidas pelo alto-falante D provocando o fenômeno de interferência destrutiva nos pontos equidistantes aos alto-falantes.'),
  (2018, 121, NULL, 'A', 'Diminuição do pH, deixando-o fértil.'),
  (2018, 121, NULL, 'B', 'Solubilização do alumínio, ocorrendo sua lixiviação pela chuva.'),
  (2018, 121, NULL, 'C', 'Interação do íon cálcio com o íon alumínio, produzindo uma liga metálica.'),
  (2018, 121, NULL, 'D', 'Reação do carbonato de cálcio com os íons alumínio, formando alumínio metálico.'),
  (2018, 121, NULL, 'E', 'Aumento da sua alcalinidade, tornando os íons alumínio menos disponíveis.'),
  (2018, 122, NULL, 'A', 'Elevar a posição do centro de massa do veículo tornando-o mais instável e aumentar a velocidade do automóvel em relação à indicada no velocímetro.'),
  (2018, 122, NULL, 'B', 'Abaixar a posição do centro de massa do veículo tornando-o mais instável e diminuir a velocidade do automóvel em relação à indicada no velocímetro.'),
  (2018, 122, NULL, 'C', 'Elevar a posição do centro de massa do veículo tornando-o mais estável e aumentar a velocidade do automóvel em relação à indicada no velocímetro.'),
  (2018, 122, NULL, 'D', 'Abaixar a posição do centro de massa do veículo tornando-o mais estável e diminuir a velocidade do automóvel em relação à indicada no velocímetro.'),
  (2018, 122, NULL, 'E', 'Elevar a posição do centro de massa do veículo tornando-o mais estável e diminuir a velocidade do automóvel em relação à indicada no velocímetro.'),
  (2018, 123, NULL, 'A', 'Térmica em cinética.'),
  (2018, 123, NULL, 'B', 'Química em térmica.'),
  (2018, 123, NULL, 'C', 'Eletroquímica em calor.'),
  (2018, 123, NULL, 'D', 'Cinética em eletromagnética.'),
  (2018, 123, NULL, 'E', 'Eletromagnética em química.'),
  (2018, 124, NULL, 'A', 'Transformação das frações do petróleo em outras moléculas menores.'),
  (2018, 124, NULL, 'B', 'Reação de óxido-redução com transferência de elétrons entre as moléculas.'),
  (2018, 124, NULL, 'C', 'Solubilização das frações do petróleo com a utilização de diferentes solventes.'),
  (2018, 124, NULL, 'D', 'Decantação das moléculas com diferentes massas molares pelo uso de centrífugas.'),
  (2018, 124, NULL, 'E', 'Separação dos diferentes componentes do petróleo em função de suas temperaturas de ebulição.'),
  (2018, 125, NULL, 'A', 'Vermelha, verde, azul.'),
  (2018, 125, NULL, 'B', 'Verde, vermelha, azul.'),
  (2018, 125, NULL, 'C', 'Azul, verde, vermelha.'),
  (2018, 125, NULL, 'D', 'Verde, azul, vermelha.'),
  (2018, 125, NULL, 'E', 'Azul, vermelha, verde.'),
  (2018, 126, NULL, 'A', '![Alternativa A](/midia/enem/2018/q126/18a1a695-3875-42e4-b0e6-d09c1ff2fb9e.webp)'),
  (2018, 126, NULL, 'B', '![Alternativa B](/midia/enem/2018/q126/65314b26-df11-4c65-b9a4-2e929f3bed25.webp)'),
  (2018, 126, NULL, 'C', '![Alternativa C](/midia/enem/2018/q126/0b3728a9-32f0-4108-8a7e-69c7837294ed.webp)'),
  (2018, 126, NULL, 'D', '![Alternativa D](/midia/enem/2018/q126/d357f745-daf2-4896-aae4-31d37518249c.webp)'),
  (2018, 126, NULL, 'E', '![Alternativa E](/midia/enem/2018/q126/07feaa5b-fe43-4a5e-b16e-681dd649252e.webp)'),
  (2018, 127, NULL, 'A', 'DP1'),
  (2018, 127, NULL, 'B', 'DP2'),
  (2018, 127, NULL, 'C', 'DP3'),
  (2018, 127, NULL, 'D', 'DP4'),
  (2018, 127, NULL, 'E', 'DP5'),
  (2018, 128, NULL, 'A', '![Alternativa A](/midia/enem/2018/q128/ede4adfd-1e77-4e98-bb85-8bffcad6e198.webp)'),
  (2018, 128, NULL, 'B', '![Alternativa B](/midia/enem/2018/q128/ceda7adf-3ef3-4eba-8a94-29e2860b55c7.webp)'),
  (2018, 128, NULL, 'C', '![Alternativa C](/midia/enem/2018/q128/491fca7f-e493-4082-9fba-5f11c5a99b7d.webp)'),
  (2018, 128, NULL, 'D', '![Alternativa D](/midia/enem/2018/q128/b8ef24ad-f22f-44e5-af5c-18e94e3c8a10.webp)'),
  (2018, 128, NULL, 'E', '![Alternativa E](/midia/enem/2018/q128/c7002ed9-1acb-47ef-b652-132264c0402f.webp)'),
  (2018, 129, NULL, 'A', 'Identificar o comprimento de onda do amarelo, uma vez que não possui o pigmento “verde”.'),
  (2018, 129, NULL, 'B', 'Ver o estímulo de comprimento de onda laranja, pois não haveria estimulação de um pigmento visual.'),
  (2018, 129, NULL, 'C', 'Detectar ambos os comprimentos de onda, uma vez que a estimulação dos pigmentos estaria prejudicada.'),
  (2018, 129, NULL, 'D', 'Visualizar o estímulo do comprimento de onda roxo, já que este se encontra na outra ponta do espectro.'),
  (2018, 129, NULL, 'E', 'Distinguir os dois comprimentos de onda, pois ambos estimulam o pigmento “vermelho” na mesma intensidade.'),
  (2018, 130, NULL, 'A', '![Alternativa A](/midia/enem/2018/q130/d029f546-2caa-4c45-af74-7356a1af2896.webp)'),
  (2018, 130, NULL, 'B', '![Alternativa B](/midia/enem/2018/q130/ef61175f-00ef-4ff1-b880-6538aae6b88c.webp)'),
  (2018, 130, NULL, 'C', '![Alternativa C](/midia/enem/2018/q130/aa335cca-aea9-48dc-a827-5f70251932e0.webp)'),
  (2018, 130, NULL, 'D', '![Alternativa D](/midia/enem/2018/q130/cf09ab18-09eb-4f8b-9eea-9a279f075603.webp)'),
  (2018, 130, NULL, 'E', '![Alternativa E](/midia/enem/2018/q130/a920f72f-4765-460a-bc91-7181db910d5b.webp)'),
  (2018, 131, NULL, 'A', 'Manter a mesma mola e aumentar duas vezes a sua deformação.'),
  (2018, 131, NULL, 'B', 'Manter a mesma mola e aumentar quatro vezes a sua deformação.'),
  (2018, 131, NULL, 'C', 'Manter a mesma mola e aumentar dezesseis vezes a sua deformação.'),
  (2018, 131, NULL, 'D', 'Trocar a mola por outra de constante elástica duas vezes maior e manter a deformação.'),
  (2018, 131, NULL, 'E', 'Trocar a mola por outra de constante elástica quatro vezes maior e manter a deformação.'),
  (2018, 132, NULL, 'A', 'Fórmula estrutural.'),
  (2018, 132, NULL, 'B', 'Fórmula molecular.'),
  (2018, 132, NULL, 'C', 'Identificação dos tipos de ligação.'),
  (2018, 132, NULL, 'D', 'Contagem do número de carbonos.'),
  (2018, 132, NULL, 'E', 'Identificaçáo dos grupos funcionais.'),
  (2018, 133, NULL, 'A', 'Proteção na fase de pupa, favorecendo a sobrevivência de adultos férteis.'),
  (2018, 133, NULL, 'B', 'Produção de muitos ovos, larvas e pupas, aumentando o número de adultos.'),
  (2018, 133, NULL, 'C', 'Exploração de diferentes nichos, evitando a competição entre as fases da vida.'),
  (2018, 133, NULL, 'D', 'Ingestão de alimentos em todas as fases de vida, garantindo o surgimento do adulto.'),
  (2018, 133, NULL, 'E', 'Utilização do mesmo alimento em todas as fases, otimizando a nutrição do organismo.'),
  (2018, 134, NULL, 'A', 'Força necessária para a sucção do ar e do suco simultaneamente dobra de valor'),
  (2018, 134, NULL, 'B', 'Densidade do ar é menor que a do suco, portanto, o volume de ar aspirado é muito maior que o volume de suco.'),
  (2018, 134, NULL, 'C', 'Velocidade com que o suco sobe deve ser constante nos dois canudos, o que é impossível com um dos canudos de fora.'),
  (2018, 134, NULL, 'D', 'Peso da coluna de suco é consideravelmente maior que o peso da coluna de ar, o que dificulta a sucção do líquido.'),
  (2018, 134, NULL, 'E', 'Pressão no interior da boca assume praticamente o mesmo valor daquela que atua sobre o suco.'),
  (2018, 135, NULL, 'A', 'O esgotamento das reservas de salitre no Chile.'),
  (2018, 135, NULL, 'B', 'O aumento da exploração de carvão vegetal e carvão mineral.'),
  (2018, 135, NULL, 'C', 'A redução da fertilidade do solo nas economias agrícolas.'),
  (2018, 135, NULL, 'D', 'A intensificação no fluxo de pessoas do campo para as cidades.'),
  (2018, 135, NULL, 'E', 'A necessidade das plantas de absorverem sais de nitrogênio disponíveis no solo.'),
  (2018, 136, NULL, 'A', '1.'),
  (2018, 136, NULL, 'B', '2.'),
  (2018, 136, NULL, 'C', '3.'),
  (2018, 136, NULL, 'D', '4.'),
  (2018, 136, NULL, 'E', '5.'),
  (2018, 137, NULL, 'A', '56ª'),
  (2018, 137, NULL, 'B', '55ª'),
  (2018, 137, NULL, 'C', '52ª'),
  (2018, 137, NULL, 'D', '51ª'),
  (2018, 137, NULL, 'E', '45ª'),
  (2018, 138, NULL, 'A', 'X = 0'),
  (2018, 138, NULL, 'B', 'Y = 0'),
  (2018, 138, NULL, 'C', 'X² + y² =16'),
  (2018, 138, NULL, 'D', 'X² + (y-2)² = 4'),
  (2018, 138, NULL, 'E', '(x -2 )² + ( y - 2 )² = 8'),
  (2018, 139, NULL, 'A', '![Alternativa A](/midia/enem/2018/q139/1d1d2cb9-d3f2-40bd-8788-ceb1aaaf1252.webp)'),
  (2018, 139, NULL, 'B', '![Alternativa B](/midia/enem/2018/q139/3d56d354-9153-49b1-bfe6-34dba6a2b043.webp)'),
  (2018, 139, NULL, 'C', '![Alternativa C](/midia/enem/2018/q139/6adf9c16-37c7-4686-89e7-dc05a22c1a47.webp)'),
  (2018, 139, NULL, 'D', '![Alternativa D](/midia/enem/2018/q139/8161d961-7997-4971-b30d-427924fc0ac8.webp)'),
  (2018, 139, NULL, 'E', '![Alternativa E](/midia/enem/2018/q139/aa89cb88-6296-4a65-8d57-ebe259edc4b0.webp)'),
  (2018, 140, NULL, 'A', 'I'),
  (2018, 140, NULL, 'B', 'II'),
  (2018, 140, NULL, 'C', 'III'),
  (2018, 140, NULL, 'D', 'IV'),
  (2018, 140, NULL, 'E', 'V'),
  (2018, 141, NULL, 'A', 'R$512 000,00.'),
  (2018, 141, NULL, 'B', 'R$520 000,00.'),
  (2018, 141, NULL, 'C', 'R$528 000,00.'),
  (2018, 141, NULL, 'D', 'R$552 000,00.'),
  (2018, 141, NULL, 'E', 'R$584 000,00.'),
  (2018, 142, NULL, 'A', '![Alternativa A](/midia/enem/2018/q142/993e8313-806c-473d-8428-0b3492e00ac1.webp)'),
  (2018, 142, NULL, 'B', '![Alternativa B](/midia/enem/2018/q142/195a22d0-866c-4e0e-8f3c-a7a8ba722a6f.webp)'),
  (2018, 142, NULL, 'C', '![Alternativa C](/midia/enem/2018/q142/60ef05e0-6434-4896-a3ac-8b276be82837.webp)'),
  (2018, 142, NULL, 'D', '![Alternativa D](/midia/enem/2018/q142/afd76d6b-e678-477b-ac84-be18a9bfb155.webp)'),
  (2018, 142, NULL, 'E', '![Alternativa E](/midia/enem/2018/q142/1f581f02-617c-46ec-8e9d-dca345861942.webp)'),
  (2018, 143, NULL, 'A', '29,25 e 0,75'),
  (2018, 143, NULL, 'B', '28,75 e 1,25'),
  (2018, 143, NULL, 'C', '28,50 e 1,50'),
  (2018, 143, NULL, 'D', '27,75 e 2,25'),
  (2018, 143, NULL, 'E', '25,00 e 5,00'),
  (2018, 144, NULL, 'A', '1.'),
  (2018, 144, NULL, 'B', '2.'),
  (2018, 144, NULL, 'C', '3.'),
  (2018, 144, NULL, 'D', '4.'),
  (2018, 144, NULL, 'E', '5.'),
  (2018, 145, NULL, 'A', '0,15.'),
  (2018, 145, NULL, 'B', '0,30.'),
  (2018, 145, NULL, 'C', '0,50.'),
  (2018, 145, NULL, 'D', '1,11.'),
  (2018, 145, NULL, 'E', '2,22.'),
  (2018, 146, NULL, 'A', '![Alternativa A](/midia/enem/2018/q146/1fb8607c-0374-442f-a914-d45118679f4f.webp)'),
  (2018, 146, NULL, 'B', '![Alternativa B](/midia/enem/2018/q146/9652da77-3886-44df-909f-c3a7f1cc66d7.webp)'),
  (2018, 146, NULL, 'C', '![Alternativa C](/midia/enem/2018/q146/94830fa5-25d8-499d-a527-501c1c28c8cb.webp)'),
  (2018, 146, NULL, 'D', '![Alternativa D](/midia/enem/2018/q146/03f32730-2de7-4b08-a122-d4dc42b8bcce.webp)'),
  (2018, 146, NULL, 'E', '![Alternativa E](/midia/enem/2018/q146/f9dece31-c3d4-4018-adce-a72296ef5aaa.webp)'),
  (2018, 147, NULL, 'A', 'Ótima.'),
  (2018, 147, NULL, 'B', 'Próxima de ótima.'),
  (2018, 147, NULL, 'C', 'Limite'),
  (2018, 147, NULL, 'D', 'Alta.'),
  (2018, 147, NULL, 'E', 'Muito alta.'),
  (2018, 148, NULL, 'A', '![Alternativa A](/midia/enem/2018/q148/815e56d4-7cf2-461e-b709-d3b3cc046213.webp)'),
  (2018, 148, NULL, 'B', '![Alternativa B](/midia/enem/2018/q148/a81a1d03-16e2-4934-8f48-901d1c2c8d0a.webp)'),
  (2018, 148, NULL, 'C', '![Alternativa C](/midia/enem/2018/q148/3b53ea9e-c3b3-47f1-a112-d94a02a89929.webp)'),
  (2018, 148, NULL, 'D', '![Alternativa D](/midia/enem/2018/q148/69efff97-2140-4f41-a084-51cb3aa9d1fb.webp)'),
  (2018, 148, NULL, 'E', '![Alternativa E](/midia/enem/2018/q148/4f37fa96-41c0-48d4-b071-319fe84388a3.webp)'),
  (2018, 149, NULL, 'A', 'Elevado em 40 cm.'),
  (2018, 149, NULL, 'B', 'Elevado em 50 cm.'),
  (2018, 149, NULL, 'C', 'Mantido no mesmo nível.'),
  (2018, 149, NULL, 'D', 'Rebaixado em 40 cm.'),
  (2018, 149, NULL, 'E', 'Rebaixado em 50 cm.'),
  (2018, 150, NULL, 'A', '1.'),
  (2018, 150, NULL, 'B', '2.'),
  (2018, 150, NULL, 'C', '3.'),
  (2018, 150, NULL, 'D', '4.'),
  (2018, 150, NULL, 'E', '5.'),
  (2018, 151, NULL, 'A', '64.'),
  (2018, 151, NULL, 'B', '48.'),
  (2018, 151, NULL, 'C', '24.'),
  (2018, 151, NULL, 'D', '21.'),
  (2018, 151, NULL, 'E', '12.'),
  (2018, 152, NULL, 'A', '![Alternativa A](/midia/enem/2018/q152/ba7275fc-dc07-4b42-94d6-da6c53844fa8.webp)'),
  (2018, 152, NULL, 'B', '![Alternativa B](/midia/enem/2018/q152/fea69a4e-b568-4a4e-a2a3-bf30a6e8d34c.webp)'),
  (2018, 152, NULL, 'C', '![Alternativa C](/midia/enem/2018/q152/a3a18021-6219-406f-81a0-8057aceea09e.webp)'),
  (2018, 152, NULL, 'D', '![Alternativa D](/midia/enem/2018/q152/37ae63c0-96c9-40d4-b88f-75223b31607a.webp)'),
  (2018, 152, NULL, 'E', '![Alternativa E](/midia/enem/2018/q152/e9743309-471e-43e8-a2de-71d1739329df.webp)'),
  (2018, 153, NULL, 'A', '4π.'),
  (2018, 153, NULL, 'B', '8π.'),
  (2018, 153, NULL, 'C', '48π.'),
  (2018, 153, NULL, 'D', '64π.'),
  (2018, 153, NULL, 'E', '192π.'),
  (2018, 154, NULL, 'A', '4 x 4.'),
  (2018, 154, NULL, 'B', '6 x 6.'),
  (2018, 154, NULL, 'C', '9 x 9.'),
  (2018, 154, NULL, 'D', '10 x 10.'),
  (2018, 154, NULL, 'E', '11 x 11.'),
  (2018, 155, NULL, 'A', 'Retângulo escaleno.'),
  (2018, 155, NULL, 'B', 'Acutângulo escaleno.'),
  (2018, 155, NULL, 'C', 'Acutângulo isósceles.'),
  (2018, 155, NULL, 'D', 'Obtusângulo escaleno.'),
  (2018, 155, NULL, 'E', 'Obtusângulo isósceles.'),
  (2018, 156, NULL, 'A', '4/21'),
  (2018, 156, NULL, 'B', '5/21'),
  (2018, 156, NULL, 'C', '6/21'),
  (2018, 156, NULL, 'D', '7/21'),
  (2018, 156, NULL, 'E', '8/21'),
  (2018, 157, NULL, 'A', '4 408.'),
  (2018, 157, NULL, 'B', '7 632.'),
  (2018, 157, NULL, 'C', '44 080.'),
  (2018, 157, NULL, 'D', '76 316.'),
  (2018, 157, NULL, 'E', '440 800.'),
  (2018, 158, NULL, 'A', '36'),
  (2018, 158, NULL, 'B', '33'),
  (2018, 158, NULL, 'C', '27'),
  (2018, 158, NULL, 'D', '24'),
  (2018, 158, NULL, 'E', '21'),
  (2018, 159, NULL, 'A', '![Alternativa A](/midia/enem/2018/q159/7e00d062-f3ef-413c-a6c6-8101297adb78.webp)'),
  (2018, 159, NULL, 'B', '![Alternativa B](/midia/enem/2018/q159/fac127c0-476f-4865-95e1-fc57636f7213.webp)'),
  (2018, 159, NULL, 'C', '![Alternativa C](/midia/enem/2018/q159/cbc5a41d-a91a-4869-b508-c47eab7acea0.webp)'),
  (2018, 159, NULL, 'D', '![Alternativa D](/midia/enem/2018/q159/2f93160d-cde0-4da6-914c-8be65a4cf0e6.webp)'),
  (2018, 159, NULL, 'E', '![Alternativa E](/midia/enem/2018/q159/e953ba55-bf4d-433f-8d1a-514afba2a67e.webp)'),
  (2018, 160, NULL, 'A', '192.'),
  (2018, 160, NULL, 'B', '240.'),
  (2018, 160, NULL, 'C', '252.'),
  (2018, 160, NULL, 'D', '320.'),
  (2018, 160, NULL, 'E', '420.'),
  (2018, 161, NULL, 'A', '30.'),
  (2018, 161, NULL, 'B', '40.'),
  (2018, 161, NULL, 'C', '45.'),
  (2018, 161, NULL, 'D', '60.'),
  (2018, 161, NULL, 'E', '68.'),
  (2018, 162, NULL, 'A', '2 X 128'),
  (2018, 162, NULL, 'B', '64 + 32 + 16 + 8 + 4 + 2'),
  (2018, 162, NULL, 'C', '128 + 64 + 32 + 16 + 8 + 4 + 2 + 1'),
  (2018, 162, NULL, 'D', '128 + 64 + 32 + 16 + 8 + 4 + 2'),
  (2018, 162, NULL, 'E', '64 + 32 + 16 + 8+ 4 + 2+ 1'),
  (2018, 163, NULL, 'A', '1 ano e 8 meses a 12 anos e 6 meses.'),
  (2018, 163, NULL, 'B', '1 ano e 8 meses a 5 anos.'),
  (2018, 163, NULL, 'C', '3 anos e 4 meses a 10 anos.'),
  (2018, 163, NULL, 'D', '4 anos e 2 meses a 5 anos.'),
  (2018, 163, NULL, 'E', '4 anos e 2 meses a 12 anos e 6 meses.'),
  (2018, 164, NULL, 'A', '16º'),
  (2018, 164, NULL, 'B', '22º'),
  (2018, 164, NULL, 'C', '23º'),
  (2018, 164, NULL, 'D', '25º'),
  (2018, 164, NULL, 'E', '32º'),
  (2018, 165, NULL, 'A', '![Alternativa A](/midia/enem/2018/q165/8a4d9acc-9b18-4293-9f6c-497c494f016d.webp)'),
  (2018, 165, NULL, 'B', '![Alternativa B](/midia/enem/2018/q165/2ebeb5be-8227-4178-9641-4b0a73914b53.webp)'),
  (2018, 165, NULL, 'C', '![Alternativa C](/midia/enem/2018/q165/e6a7bd56-205b-4909-b7e2-997d45edf6d5.webp)'),
  (2018, 165, NULL, 'D', '![Alternativa D](/midia/enem/2018/q165/a309bdb0-fe6a-4deb-86a0-2b602347e266.webp)'),
  (2018, 165, NULL, 'E', '![Alternativa E](/midia/enem/2018/q165/af3980ac-cba2-48cd-aa9c-75da41077140.webp)'),
  (2018, 166, NULL, 'A', '29,8.'),
  (2018, 166, NULL, 'B', '71,0.'),
  (2018, 166, NULL, 'C', '74,5.'),
  (2018, 166, NULL, 'D', '75,5.'),
  (2018, 166, NULL, 'E', '84,0.'),
  (2018, 167, NULL, 'A', '10.'),
  (2018, 167, NULL, 'B', '15.'),
  (2018, 167, NULL, 'C', '35.'),
  (2018, 167, NULL, 'D', '40.'),
  (2018, 167, NULL, 'E', '45.'),
  (2018, 168, NULL, 'A', '62,3%'),
  (2018, 168, NULL, 'B', '63,0%'),
  (2018, 168, NULL, 'C', '63,5%'),
  (2018, 168, NULL, 'D', '64,0%'),
  (2018, 168, NULL, 'E', '65,5%'),
  (2018, 169, NULL, 'A', 'X > 1 500.'),
  (2018, 169, NULL, 'B', 'X < 3 000.'),
  (2018, 169, NULL, 'C', '1 500 < X < 2 250.'),
  (2018, 169, NULL, 'D', '1 500 < X < 3 000.'),
  (2018, 169, NULL, 'E', '2 250 < X < 3 000.'),
  (2018, 170, NULL, 'A', 'F(t) = 80sen(t) + 88'),
  (2018, 170, NULL, 'B', 'F(t) = 80cos(t) + 8 8'),
  (2018, 170, NULL, 'C', 'F(t) = 88cos(t) + 168'),
  (2018, 170, NULL, 'D', 'F(t) = 168sen(t) + 88cos(t)'),
  (2018, 170, NULL, 'E', 'F(t) = 88sen(t) + 168cos(t)'),
  (2018, 171, NULL, 'A', '75° no sentido horário.'),
  (2018, 171, NULL, 'B', '105° no sentido anti-horário.'),
  (2018, 171, NULL, 'C', '120° no sentido anti-horário.'),
  (2018, 171, NULL, 'D', '135° no sentido anti-horário.'),
  (2018, 171, NULL, 'E', '165° no sentido horário.'),
  (2018, 172, NULL, 'A', 'Edu.'),
  (2018, 172, NULL, 'B', 'Dani.'),
  (2018, 172, NULL, 'C', 'Caio.'),
  (2018, 172, NULL, 'D', 'Bia.'),
  (2018, 172, NULL, 'E', 'Ana.'),
  (2018, 173, NULL, 'A', '![Alternativa A](/midia/enem/2018/q173/ff2abae2-528e-4337-8115-3f45241150f7.webp)'),
  (2018, 173, NULL, 'B', '![Alternativa B](/midia/enem/2018/q173/f1baf187-1d0f-440c-bf5e-ddf90a972eb9.webp)'),
  (2018, 173, NULL, 'C', '![Alternativa C](/midia/enem/2018/q173/be3758af-749d-40c8-861c-79e0cc06eaa0.webp)'),
  (2018, 173, NULL, 'D', '![Alternativa D](/midia/enem/2018/q173/744395ff-a1d2-4989-9c4e-ab3599aae57f.webp)'),
  (2018, 173, NULL, 'E', '![Alternativa E](/midia/enem/2018/q173/a2c79be7-a0af-4389-a011-16d1b661007d.webp)'),
  (2018, 174, NULL, 'A', '1999'),
  (2018, 174, NULL, 'B', '2002'),
  (2018, 174, NULL, 'C', '2022'),
  (2018, 174, NULL, 'D', '2026'),
  (2018, 174, NULL, 'E', '2146'),
  (2018, 175, NULL, 'A', '20'),
  (2018, 175, NULL, 'B', '24'),
  (2018, 175, NULL, 'C', '29'),
  (2018, 175, NULL, 'D', '40'),
  (2018, 175, NULL, 'E', '58'),
  (2018, 176, NULL, 'A', 'T1.'),
  (2018, 176, NULL, 'B', 'T2.'),
  (2018, 176, NULL, 'C', 'T3.'),
  (2018, 176, NULL, 'D', 'T4.'),
  (2018, 176, NULL, 'E', 'T5.'),
  (2018, 177, NULL, 'A', '12'),
  (2018, 177, NULL, 'B', '18'),
  (2018, 177, NULL, 'C', '30'),
  (2018, 177, NULL, 'D', '40'),
  (2018, 177, NULL, 'E', '50'),
  (2018, 178, NULL, 'A', '34'),
  (2018, 178, NULL, 'B', '42'),
  (2018, 178, NULL, 'C', '47'),
  (2018, 178, NULL, 'D', '48'),
  (2018, 178, NULL, 'E', '79'),
  (2018, 179, NULL, 'A', '![Alternativa A](/midia/enem/2018/q179/cffd9e29-a8e1-4ab9-8e46-24ec536138c5.webp)'),
  (2018, 179, NULL, 'B', '![Alternativa B](/midia/enem/2018/q179/80266f09-674e-4edd-a349-05c7d22ad5fc.webp)'),
  (2018, 179, NULL, 'C', '![Alternativa C](/midia/enem/2018/q179/8d325c60-94d7-4eb0-a780-db03877a4d0b.webp)'),
  (2018, 179, NULL, 'D', '![Alternativa D](/midia/enem/2018/q179/2e70100e-b60a-4924-adfc-ed2d2a8e6ea4.webp)'),
  (2018, 179, NULL, 'E', '![Alternativa E](/midia/enem/2018/q179/4903bfee-6848-4a2f-b393-2a45fa498cef.webp)'),
  (2018, 180, NULL, 'A', '![Alternativa A](/midia/enem/2018/q180/790c259f-eca9-4bdb-b3ec-55577fcedf9c.webp)'),
  (2018, 180, NULL, 'B', '![Alternativa B](/midia/enem/2018/q180/da175caf-5e27-4ecf-8caa-f4ac6440c4bb.webp)'),
  (2018, 180, NULL, 'C', '![Alternativa C](/midia/enem/2018/q180/6dab86df-3603-49cd-b6a0-b25f4906eb77.webp)'),
  (2018, 180, NULL, 'D', '![Alternativa D](/midia/enem/2018/q180/6fc6dddc-7fe1-4dab-85c8-e43fa3eda51c.webp)'),
  (2018, 180, NULL, 'E', '![Alternativa E](/midia/enem/2018/q180/6f7a278d-b55a-499d-a86c-5afdf99a748c.webp)')
) AS v(ano, numero, lingua, letra, texto)
JOIN questao q ON q.ano = v.ano AND q.numero = v.numero AND q.lingua_estrangeira IS NOT DISTINCT FROM v.lingua
ON CONFLICT DO NOTHING;

-- Conferência: a migration falha (e é desfeita) se alguma linha não encontrou suas chaves.
DO $$
DECLARE
  total_questoes integer := (SELECT COUNT(*) FROM questao WHERE ano = 2018);
  total_alternativas integer := (SELECT COUNT(*) FROM alternativa al JOIN questao q ON q.id = al.questao_id WHERE q.ano = 2018);
BEGIN
  IF total_questoes <> 180 OR total_alternativas <> 900 THEN
    RAISE EXCEPTION 'Carga do ENEM 2018 incompleta: % questões e % alternativas (esperado: 180 e 900)',
      total_questoes, total_alternativas;
  END IF;
END $$;
