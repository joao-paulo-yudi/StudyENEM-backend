-- =============================================================================
-- estudenem · Banco de questões do ENEM 2021 (1ª aplicação, caderno AZUL)
--
-- Gerado automaticamente por backend/tools/enem-import/importar_enem.py.
-- NÃO EDITE MANUALMENTE: altere o importador e gere o arquivo novamente.
-- Executado pela migration CargaEnem2021 (Estudenem.Infrastructure/Persistence/Migrations).
--
-- Fontes:
--   INEP, Microdados do ENEM 2021 (ITENS_PROVA_2021.csv): gabarito oficial, habilidade,
--     parâmetros da TRI e itens desconsiderados.
--   API pública enem.dev: enunciados, alternativas e imagens das questões 6 a 180; 1 a 5 de espanhol.
--   INEP, cadernos de prova do caderno azul: conferência e correção das alternativas.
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
  ('CH', 'História', 'Brasil Império'),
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
  ('CH', 'Sociologia', 'Trabalho e sociedade'),
  ('CH', 'Sociologia', 'Cidadania, Estado e direitos'),
  ('CH', 'Sociologia', 'Tecnologia, mídia e sociedade'),
  ('CN', 'Física', 'Mecânica: movimento e forças'),
  ('CN', 'Física', 'Energia, trabalho e potência'),
  ('CN', 'Física', 'Gravitação e astronomia'),
  ('CN', 'Física', 'Eletricidade e magnetismo'),
  ('CN', 'Física', 'Ondas, óptica e radiação'),
  ('CN', 'Física', 'Calor e termodinâmica'),
  ('CN', 'Química', 'Modelos atômicos e tabela periódica'),
  ('CN', 'Química', 'Transformações e reações químicas'),
  ('CN', 'Química', 'Soluções, ácidos, bases e sais'),
  ('CN', 'Química', 'Química orgânica'),
  ('CN', 'Química', 'Química ambiental e energia'),
  ('CN', 'Biologia', 'Citologia e bioquímica'),
  ('CN', 'Biologia', 'Genética e biotecnologia'),
  ('CN', 'Biologia', 'Evolução'),
  ('CN', 'Biologia', 'Ecologia e meio ambiente'),
  ('CN', 'Biologia', 'Fisiologia humana e animal'),
  ('CN', 'Biologia', 'Botânica e diversidade dos seres vivos'),
  ('CN', 'Biologia', 'Saúde e doenças'),
  ('MT', 'Matemática', 'Aritmética e conjuntos numéricos'),
  ('MT', 'Matemática', 'Razão, proporção e regra de três'),
  ('MT', 'Matemática', 'Porcentagem e matemática financeira'),
  ('MT', 'Matemática', 'Grandezas, medidas e escalas'),
  ('MT', 'Matemática', 'Geometria plana'),
  ('MT', 'Matemática', 'Geometria espacial'),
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
  ('LC', 2021, 499.9782, 108.0873, 3000, 0.0293, 0.0512),
  ('CH', 2021, 501.489, 112.3105, 3000, 0.0288, 0.0506),
  ('CN', 2021, 501.1445, 113.1026, 3000, 0.0288, 0.0512),
  ('MT', 2021, 500.0194, 129.6457, 3000, 0.0291, 0.0508)
) AS v(area, ano, intercepto, inclinacao, participantes, rmse, erro_maximo)
JOIN area a ON a.sigla = v.area
ON CONFLICT DO NOTHING;

-- Questões (180)
INSERT INTO questao (area_id, disciplina_id, conteudo_id, habilidade_id, ano, numero, dia, lingua_estrangeira,
                     codigo_item_inep, enunciado, gabarito, tri_a, tri_b, tri_c, motivo_exclusao_tri, metodo_classificacao)
SELECT a.id, d.id, c.id, h.id, v.ano, v.numero, v.dia, v.lingua,
       v.codigo_item, v.enunciado, v.gabarito, v.tri_a, v.tri_b, v.tri_c, v.motivo, v.metodo
FROM (VALUES
  -- Questão 1 (espanhol) · LC · Espanhol · Interpretação de texto em língua espanhola · H7
  (2021, 1, 1, 'espanhol', 'LC', 'Espanhol', 'Interpretação de texto em língua espanhola', 7, 112042, 'Se reunieron en un volumen todas las entrevistas  
dadas por el poeta y dramaturgo Federico García Lorca.  
Lorca concedió 133 entrevistas; leyéndolas se sabrá  
qué estaba por detrás de la poética del escritor andaluz.  
Sobre su obra declaró en una de ellas: “No he sido nunca  
poeta de minoría. He tratado de poner en mis poemas  
lo de todos los tiempos, lo permanente, lo humano.  
A mí me ataca lo humano, es el elemento fundamental en  
toda obra de arte”. Y en otra dijo: “Hoy no interesa más  
que una problemática: lo social. La obra que no siga esa  
dirección está condenada al fracaso, aunque sea muy  
buena”. En su última entrevista, de junio de 1936, Lorca  
se muestra profético: “Ni el poeta ni nadie tiene la clave y  
el secreto del mundo. Quiero ser bueno. Sé que la poesía  
eleva y creo firmemente que si hay un más allá tendré la  
agradable sorpresa de encontrarme con él. Pero el dolor  
del hombre y la injusticia constante que mana del mundo,  
y mi propio cuerpo y mi propio pensamiento, me evitan  
trasladar mi casa a las estrellas”

AYÉN, X. Retrato del poeta como “muchachón gitanazo”. Disponivel em: www.clarin.com.  
Acesso em: 8 dez. 2017 (adaptado),

Esse trecho da resenha de um livro de entrevistas concedidas por Federico García Lorca tem por finalidade', 'C', 2.00076, 0.26863, 0.0789, NULL, 'habilidade'),
  -- Questão 2 (espanhol) · LC · Espanhol · Interpretação de texto em língua espanhola · H8
  (2021, 2, 1, 'espanhol', 'LC', 'Espanhol', 'Interpretação de texto em língua espanhola', 8, 89505, '**Amuleto**

Lo único cierto es que llegué a México en 1965 y me planté en casa de León Felipe y en casa de Pedro Garfias y les dije aquí estoy para lo que gusten mandar. Y les debí de caer simpática, porque antipática no soy, aunque a veces soy pesada, pero antipática nunca. Y lo primero que hice fue coger una escoba y ponerme a barrer el suelo de sus casas y luego a limpiar las ventanas y cada vez que podía les pedía dinero y les hacia compra. Y ellos me decían con ese tono español tan peculiar, esa musiquilla distinta que no los abandonó nunca, como si encircularan las zetas y las ces y como si dejaran a las eses más huérfanas y libidinosas que nunca, Auxilio, me decian, deja ya de trasegar por el piso, Auxilio, deja esos papeles tranquilos, mujer, que el polvo siempre se ha avenido con la literatura.

BOLAÑO, R. A. Tres novelas. Barcelona: Circulo de Lectores, 2003.

No fragmento do romance, a uruguaia Auxilio narra a experiência que viveu no México ao trabalhar voluntariamente para dois escritores espanhóis. Com base na relação com os escritores, ela reflete sobre a(s)', 'A', 1.49099, 1.12765, 0.17633, NULL, 'habilidade'),
  -- Questão 3 (espanhol) · LC · Espanhol · Interpretação de texto em língua espanhola · H5
  (2021, 3, 1, 'espanhol', 'LC', 'Espanhol', 'Interpretação de texto em língua espanhola', 5, 117572, 'Hoy, en cuestión de segundos uno es capaz de conocer la vida de un individuo o las actividades que lleva a cabo sin necesidad de contacto personal; las RRSS tienen la poderosa virtud de convocar concentraciones de gentes con idearios comunes y generar movimientos como la Primavera Árabe, por ejemplo.  
Bajo ese parámetro, cualquier incidente puede ser inmediatamente reportado por grabación o filmación, por lo que a los aparatos celulares, más allá de su utilidad en términos de conversación, habria que calificarlos como “la guillotina del siglo XXI”.  
Así es. Son éstos los que han pasado a convertirse en artefactos con cuyo uso se han develado conversaciones, acuerdos, negociados, chantajes y un sin fin de hechos que han dado curso a procesos de naturaleza legal e investigativa que han tumbado gobiernos, empresas, empresarios, políticos y que, incluso, ha servido en un caso reciente, para que un inocente recupere su libertad tras cuatro años de injusto encierro.

Disponível em: https:/elpotosi.net. Acesso em: 24. jun. 2021.

O texto trata da evolução inerente às funcionalidades de recursos tecnológicos. A expressão “la guillotina del siglo XXI” destaca que os celulares de hoje podem', 'E', 2.02578, 1.05526, 0.05391, NULL, 'habilidade'),
  -- Questão 4 (espanhol) · LC · Espanhol · Interpretação de texto em língua espanhola · H5
  (2021, 4, 1, 'espanhol', 'LC', 'Espanhol', 'Interpretação de texto em língua espanhola', 5, 85244, 'En el suelo, apoyado en el mostrador, se acurrucaba, inmóvil como una cosa, un hombre muy viejo. Los muchos años lo habían reducido y pulido como las aguas a una piedra o las generaciones de los hombres a una sentencia. Era oscuro, chico y reseco, y estaba como fuera del tiempo, en una eternidad.

BORGES, J. L. Artificios. Madri: Alianza Cien, 1995

No âmbito literário, são mobilizados diferentes recursos que visam à expressividade. No texto, a analogia estabelecida pela expressão “como las aguas a una piedra” tem a função de', 'A', 3.01335, 0.18654, 0.26635, NULL, 'habilidade'),
  -- Questão 5 (espanhol) · LC · Espanhol · Interpretação de texto em língua espanhola · H6
  (2021, 5, 1, 'espanhol', 'LC', 'Espanhol', 'Interpretação de texto em língua espanhola', 6, 118223, '![](/midia/enem/2021/q005-espanhol/c966af60-b276-459d-8a9f-d0f78ef25988.webp)

A charge evoca uma situação de assombro frente a uma realidade que assola as sociedades contemporâneas. Seu efeito humorístico reside na crítica diante do(a)', 'A', 2.81886, -0.37712, 0.19554, NULL, 'habilidade'),
  -- Questão 6 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H1
  (2021, 6, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 1, 15069, 'Um asteroide de cerca de um mil metros diâmetro, viajando a 288 mil quilômetros por hora, passou a uma distância insignificante – em termos cósmicos – da Terra, pouco mais do dobre da distância que nos separa da Lua. Segundo os cálculos matemáticos, o asteroide cruzou a órbita da Terra e somente não colidiu porque ela não estava naquele ponto de interseção. Se ele tivesse sido capturado pelo campo gravitacional do nosso planeta e colidido, o impacto equivaleria a 40 bilhões de toneladas de TNT, ou o equivalente à explosão de 40 mil bombas de hidrogênio, conforme calcularam os computadores operados pelos astrônomos do programa de Exploração do Sistema Solar da Nasa; se caísse no continente, abriria uma cratera de cinco quilômetros, no mínimo, e destruiria tudo o que houvesse num raio de milhares de outros; se desabasse no oceano, provocaria maremotos que devastariam imensas regiões costeiras. Enfim, uma visão do Apocalipse.

Disponível em: http:/bdjur.stj.jus.br. Acesso em: 23 abr. 2010.

Qual estratégia caracteriza o texto como uma notícia alarmante?', 'B', 1.77244, 0.23114, 0.00953, NULL, 'habilidade'),
  -- Questão 7 · LC · Língua Portuguesa · Variação linguística e norma-padrão · H25
  (2021, 7, 1, NULL, 'LC', 'Língua Portuguesa', 'Variação linguística e norma-padrão', 25, 120165, '**A draga**

A gente não sabia se aquela draga tinha nascido ali, no porto, como um pé de árvore ou uma duna.  
– E que fosse uma casa de peixes?  
Meia dúzia de loucos e bêbados moravam dentro dela, enraizados em suas ferragens.  
Dos viventes da draga era um o meu amigo Mário-pega-sapo.  
\[…\]  
Quando Mário morreu, um literato oficial, em necrológico caprichado, chamou-o de Mário-Captura-Sapo! Ai que dor!  
Ao literato cujo fazia-lhe nojo a forma coloquial.  
Queria _captura_ em vez de _pega_ para não macular (sic) a língua nacional lá dele…  
\[…\]  
Da velha draga  
Abrigo de vagabundos e de bêbados, restaram as expressões: _estar na draga_, _viver na draga_ por estar _sem dinheiro_, _viver na miséria_  
Que ora ofereço ao filólogo Aurélio Buarque de Hollanda  
Para que as registre em seus léxicos  
Pois o povo já as registrou.

BARROS, M. **Gramática expositiva do chão**: poesia quase toda. Rio de Janeiro: Civilização Brasileira, 1990 (fragmento).

Ao criticar o preciosismo linguístico do literato e ao sugerir a dicionarização de expressões locais, o poeta expressa uma concepção de língua que', 'D', 2.9592, 0.57101, 0.16401, NULL, 'habilidade'),
  -- Questão 8 · LC · Língua Portuguesa · Texto argumentativo e intencionalidade · H24
  (2021, 8, 1, NULL, 'LC', 'Língua Portuguesa', 'Texto argumentativo e intencionalidade', 24, 118073, 'O documentário _O menino que fez um museu_, direção de Sérgio Utsch, produção independente de brasileiro e britânicos, gravado no Nordeste em 2016, mais precisamente no distrito Dom Quintino, zona rural do Crato, foi premiado em Londres, pela _Foreign Press Associations_ (FPA), a associação de correspondentes estrangeiros mais antiga do mundo, fundada em 1888.

De acordo com o diretor, _O menino que fez um museu_ foi o único trabalho produzido por equipes fora do eixo Estados-Unidos-Europa entre os finalistas. O documentário conta a história de um Brasil profundo, desconhecido até mesmo por muitos brasileiros. É apresentado com o carisma de Pedro Lucas Feitosa, 11 anos.

Quanto tinha 10 anos, Pedro Lucas criou o Museu de Luyiz Gonzaga, que fica distrito de Dom Quintino. A ideia surgiu após uma visita que o garoto fez, em 2013, quando tinha 8 anos, ao Museu do Gonzagão, em Exu, Pernambuco. Pedro decidiu criar o próprio lugar de exposição para homenagear o rei e o local escolhido foi a casa da sua bisavó já falecida, que fica ao lado da casa dele, na rua Alto de Antena.

Disponível em: www.opovo.com.br. Acesso em> 18 abr. 2018

No segundo parágrafo, uma citação afirma que o documentário “foi o único trabalho produzido por equipes fora do eixo Estados Unidos-Europa entre os finalistas”. No texto, esse recurso expressa uma estratégia argumentativa que reforça a', 'C', 1.68791, 0.79504, 0.13105, NULL, 'habilidade'),
  -- Questão 9 · LC · Língua Portuguesa · Gêneros textuais e funções da linguagem · H20
  (2021, 9, 1, NULL, 'LC', 'Língua Portuguesa', 'Gêneros textuais e funções da linguagem', 20, 86462, '**A volta do marido pródigo**  
– Bom dia, seu Marrinha! Como passou de ontem?  
– Bem. Já sabe, não é? Só ganha meio dia. \[…\]  
Lá além, Generoso cotuca Tercino:  
– \[…\] Vai em festa, dorme que-horas, e, quando chega, ainda é todo enfeitado e salamistrão!…  
– Que é que hei de fazer, seu Marrinha… Amanheci com uma nevralgia… Fiquei com cisma de apanhar friagem…  
– Hum…  
– Mas o senhor vai ver como eu toco o meu serviço e ainda faço este povo trabalhar…  
\[…\]  
Pintão suou para desprender um pedrouço, e teve de pular para trás, para que a laje lhe não esmagasse um pé. Pragueja:  
– Quem não tem brio engorda!  
– É… Esse sujeito só é isso, e mais isso… – opina Sidu.  
– Também, tudo p’ra ele sai bom, e no fim dá certo…  
– diz Correia, suspirando e retomando o enxadão. –  
“P’ra uns, as vacas morrem … p’ra outros até boi pega a parir…”.  
Seu Marra já concordou:  
– Está bem, seu Laio, por hoje, como foi por doença, eu aponto o dia todo. Que é a última vez!… E agora, deixa de conversa fiada e vai pegando a ferramenta!

ROSA, J. G. **Sagarana**. Rio de Janeiro: José Olympio, 1967.

Esse texto tem importância singular como patrimônio linguístico para a preservação da cultura nacional devido', 'D', 2.38262, 0.23283, 0.11832, NULL, 'habilidade'),
  -- Questão 10 · LC · Língua Portuguesa · Gêneros textuais e funções da linguagem · H18
  (2021, 10, 1, NULL, 'LC', 'Língua Portuguesa', 'Gêneros textuais e funções da linguagem', 18, 97519, '**Intenso e original, Son of Saul retrata horror do holocausto**

Centenas de filmes sobre o holocausto já foram produzidos em diversos países do mundo, mas nenhum é tão intenso como o húngaro Son of Saul, do estreante em longa-metragens László Nemes, vencedor do Grande Prêmio do Júri no último Festival de Cannes.  
Ao contrário da grande maioria das produções do gênero, que costuma oferecer uma variedade de informações didáticas e não raro cruza diferentes pontos de vista sobre o horror do campo de concentração, o filme acompanha apenas um personagem.  
Ele é Saul (Géza Rohrig), um dos encarregados de conduzir as execuções de judeus como ele que, por um dia e meio, luta obsessivamente para que um menino já morto – que pode ou não ser seu filho – tenha um enterro digno e não seja simplesmente incinerado.  
O acompanhamento da jornada desse prisioneiro é no sentido mais literal que o cinema pode proporcionar: a câmera está o tempo todo com o personagem, seja por sobre sobre seus ombros, seja como um _close_ em primeiro plano ou em sua visão subjetiva. O que se passa ao seu redor é secundário, muitas vezes desfocado.  
Saul percorre diferentes divisões de Auschwitz à procura de um rabino que possa conduzir o enterro da criança, e por isso pouco se envolve nos planos de fuga que os companheiros tramam e, quando o faz, geralmente atrapalha. “Você abandonou os vivos para cuidar de um morto”, acusa um deles.  
Ver toda essa _via crucis_ é por vezes duro e exige certa entrega do espectador, mas certamente é daquelas experiências cinematográficas que permanecem na cabeça por muito tempo.  
O longa já está sendo apontado como o grande favorito ao Oscar de filme estrangeiro. Se levar a estatueta, certamente não faltará quem diga que a Academia tem uma preferência por quem aborda a 2ª Guerra. Por mais que exista uma dose de verdade na afirmação, premiar uma abordagem tão ousada e radical como _Son of Soul_ não deixaria de ser um passo à frente dos votantes.

**Carta Capital**. n. 873, 22 out. 2015.

A resenha é, normalmente, um texto de base argumentativa. Na resenha do filme Son of Saul, o trecho da sequência argumentativa que se constitui como opinião implícita é', 'E', 2.39514, -0.22063, 0.05035, NULL, 'habilidade'),
  -- Questão 11 · LC · Língua Portuguesa · Gêneros textuais e funções da linguagem · H20
  (2021, 11, 1, NULL, 'LC', 'Língua Portuguesa', 'Gêneros textuais e funções da linguagem', 20, 68920, '**Sinhá**

Se a dona se banhou  
Eu não estava lá  
Por Deus Nosso Senhor  
Eu não olhei Sinhá  
Estava lá na roça  
Sou de olhar ninguém  
Não tenho mais cobiça  
Nem enxergo bem

Para que me pôr no tronco  
Para que me aleijar  
Eu juro a vosmecê  
Que nunca vi Sinhá  
\[…\]  
Por que talhar meu corpo  
Eu não olhei Sinhá  
Para que que vosmincê  
Meus olhos vai furar  
Eu choro em iorubá  
Mas oro por Jesus  
Para que que vassuncê  
Me tira a luz.

CHICO BUARQUE; JOÃO BOSCO. **Chico**. Rio de Janeiro: Biscoito Fino, 2011 (fragmento).

No fragmento da letra da canção, o vocabulário empregado e a situação retratada são relevantes para o patrimônio linguístico e identitário do país, na medida em que', 'A', 0.96148, -0.66104, 0.01713, NULL, 'habilidade'),
  -- Questão 12 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H2
  (2021, 12, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 2, 118201, '![](/midia/enem/2021/q012/6ac63b3f-c328-4663-80e1-4753ac661fec.webp)

Disponível em: www.deskgram.org. Acesso em: 12 dez. 2018 (adaptado).

A associação entre o texto verbal e as imagens da garrafa e do cão configura recurso expressivo que busca', 'D', 0.79399, -0.42733, 0.23668, NULL, 'habilidade'),
  -- Questão 13 · LC · Língua Portuguesa · Texto argumentativo e intencionalidade · H21
  (2021, 13, 1, NULL, 'LC', 'Língua Portuguesa', 'Texto argumentativo e intencionalidade', 21, 118251, '![](/midia/enem/2021/q013/413aa5b4-682c-42d8-897f-d80e47edaba8.webp)

HENFIL. Disponível em: https://medium.com. Acesso em: 29 out. 2018 (adaptado).

Nessa tirinha, produzida na década de 1970, os recursos verbais e não verbais sinalizam a finalidade de', 'C', 0.27414, 4.27494, 0.08273, NULL, 'habilidade'),
  -- Questão 14 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H3
  (2021, 14, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 3, 120342, '**A crise dos refugiados imortalizada para sempre no fundo do mar**

![](/midia/enem/2021/q014/f8c80e87-3875-4c67-b82d-85d73404d502.webp)

TAYLOR, J. C. A balsa de Lampedusa. Instalação. Museu Atlântico, Lanzarote, Canárias, 2016 (detalhe)

A balsa de Lampedusa, nome da obra do artista britânicos Jason de Caires Taylor, é uma das instalações criadas por ele para compor o acervo do primeiro museu submarino da Europa, o Museu Atlântico, localizado em Lanzarote, uma das ilhas do arquipélago das Canárias.

Lampedusa é o nome da ilha italiana onde a grande maioria dos refugiados que saem da África ou de países como Síria, Líbano e Iraque tenta chegar para conseguir asilo no continente europeu.

As esculturas do Museu Atlântico icam a 14 metros de profundidade nas águas cristalinas de Lanzarote.

Na balsa, estão dez pessoas. Todas têm no rosto a expressão do abandono. Entre elas, há algumas crianças. Uma delas, uma menina debruçada sobre a beira do bote, olha sem esperança o horizonte. A imagem é tão forte que dispensa qualquer palavra. Exatamente o papel da arte.

Disponível em: http://conexaoplaneta.com.br. Acesso em: 22 jun. 2019 (adaptado).

Além de apresentar ao público a obra A balsa de Lampedusa, essa reportagem cumpre, paralelamente, a função de chamar a atenção para', 'E', 1.58638, 1.45518, 0.22273, NULL, 'habilidade'),
  -- Questão 15 · LC · Artes · Produção e recepção de textos artísticos · H14
  (2021, 15, 1, NULL, 'LC', 'Artes', 'Produção e recepção de textos artísticos', 14, 120646, '**TEXTO I**

Correu à sala dos retratos, abriu o piano, sentou-se e espalmou as mãos no teclado. Começou a tocar alguma coisa própria, uma inspiração real e pronta, uma polca, uma polca buliçosa, como dizem os anúncios. Nenhuma repulsa da parte do compositor; os dedos iam arrancando as notas, ligando-as, meneando-as; dir-se-ia que a musa compunha e bailava a um tempo. \[…….\] Compunha só, teclando ou escrevendo, sem os vãos esforços da véspera, sem exasperação, sem nada pedir ao céu, sem interrogar os olhos de Mozart. Nenhum tédio. Vida, graça, novidade, escorriam-lhe da alma como de uma fonte perene.

ASSIS, M. Um homem célebre. Disponivel em: www.biblio.com.br.  
Acesso em: 2 jun. 2019.

**TEXTO II**

Um homem célebre expõe o suplicio do músico popular que busca atingir a sublimidade da obra-prima clássica, e com ela a galeria dos imortais, mas que é traído por uma disposição interior incontrolável que o empurra implacavelmente na direção oposta. Pestana, célebre nos saraus, salões, bailes e ruas do Rio de Janeiro por suas composições irresistivelmente dançantes, esconde-se dos rumores à sua volta num quarto povoado de ícones da grande música europeia, mergulha nas sonatas do classicismo vienense, prepara-se para o supremo salto criativo e, quando dá por si, é o autor de mais uma inelutável e saltitante polca.

WISNIK, J. M. Machado maxixe: o caso Pestana. Teresa: revista de literatura brasileira,  
2004 (adaptado).

O conto de Machado de Assis faz uma referência velada a maxixe, gênero musical inicialmente associado à escravidão e à mestiçagem. No Texto II, o conflito do personagem em compor obras do gênero é representativo da', 'D', 1.57672, 1.15232, 0.16243, NULL, 'habilidade'),
  -- Questão 16 · LC · Língua Portuguesa · Texto argumentativo e intencionalidade · H24
  (2021, 16, 1, NULL, 'LC', 'Língua Portuguesa', 'Texto argumentativo e intencionalidade', 24, 86515, '**Devagar, devagarinho**

Desacelerar é preciso. Acelerar não é  preciso. Afobados e voltados para o próprio umbigo, operamos, automatizados, falas robóticas e silêncios glaciais. Ilustra bem esse estado de espírito a música Sinal fechado (1969), de Paulinho de Viola. Trata-se da história de dois sujeitos que se encontram inesperadamente em um sinal de trânsito. A conversa entre ambos, porém, se deu rápida e rasteira. Logo, os personagens se despedem, com a promessa de se verem em outra oportunidade. Percebe-se um registro de comunicação vazia e superficial, cuja tônica foi o contato ligeiro e superficial construído pelos interlocutores: “Olá, como vai? / Estou indo, e você, tudo bem? / Tudo bem, eu vou indo correndo, / pegar meu lugar no futuro. E você? / Quanto tempo… / Pois é, quanto tempo… / Me perdoe a pressa / é a alma dos nossos negócios… / Oh! Não tem de quê. / Eu também só ando a cem”.  
O culto à velocidade, no contexto apresentado, se coloca como fruto de um imediatismo processual que celebra o alcance dos fins sem dimensionar a qualidade dos meios necessários para atingir determinado propósito. Tal conjuntura favorece a lei do menor esforço – a comodidade – e prejudica a lei do maior esforço – a dignidade.  
Como modelo alternativo à cultura _fast_, temos o movimento _slow life_, cujo propósito, resumidamente, é conscientizar as pessoas de que a pressa é inimiga da perfeição e do prazer, buscando assim reeducar seus sentidos para desfrutar melhor os sabores da vida.

SILVA, M. F. L. **Boletim UFMG**, n. 1 749, set. 2011 (adaptado).

Nesse artigo de opinião, a apresentação da letras da canção Sinal Fechado é uma estratégia argumentativa que visa sensibilizar o leitor porque', 'B', 2.19688, 0.92018, 0.10506, NULL, 'habilidade'),
  -- Questão 17 · LC · Educação Física · Práticas corporais e cultura corporal · H9
  (2021, 17, 1, NULL, 'LC', 'Educação Física', 'Práticas corporais e cultura corporal', 9, 120170, 'A história do futebol brasileiro contém, ao longo de um século, registros de episódios racistas. Eis o paradoxo: se, de um lado, a atividade futebolística era depreciada aos olhos da “boa sociedade” como profissão destinada aos pobres, negros e marginais, de outro, achava-se investida do poder de representar e projetar a nação em escala mundial. A Copa do Mundo no Brasil, em 1950, viria a se constituir, nesse sentido, em uma rara oportunidade. Contudo, na decisão contra o Uruguai sobreveio o inesperado revés. As crônicas esportivas elegiam o goleiro Barbosa e o defensor Bigode como bodes expiatórios, “descarregando nas costas” dos jogadores os “prejuízos” da derrota. Uma chibata moral, eis a a sentença proferida no tribunal do brancos. Nos anos 1970, por não atender às expectativas normativas suscitadas pelo estereótipo do “bom negro”, Paulo César Lima foi classificado como “jogador – problema”. Ele esboçava a revolta da chibata no futebol brasileiro. Enquanto Barbosa e Bigode, sem alternativa suportaram o linchamento moral na derrota 1950, Paulo César contra-atacava os que pretendiam condená-lo pelo insucesso de 1974. O jogador assumia as cores e as causas defendidas pela esquadra dos pretos em todas as esferas da vida social. “Sinto na pele esse racismo subjacente” revelou a imprensa francesa: “Isto é, ninguém ousa pronunciar a palavra ‘racismo’. Mas posso garantir que ele existe, mesmo na seleção Brasileira”. Sua ousadia constituiu em pronunciar a palavra interdita no espaço simbólico do discurso oficial para reafirmar o mito da democracia racial.
Disponível em: https://observatorioracialfutebol.com.br. Acesso em: 22 jun. 2019 (adaptado)
O texto atribui o enfraquecimento do mito da democracia racial no futebol à', 'E', 1.9866, 1.65243, 0.11374, NULL, 'habilidade'),
  -- Questão 18 · LC · Artes · Produção e recepção de textos artísticos · H12
  (2021, 18, 1, NULL, 'LC', 'Artes', 'Produção e recepção de textos artísticos', 12, 31981, '![](/midia/enem/2021/q018/d3122745-1e96-431c-a368-b901c0e3dd5d.jpg)

MEIRRELES, V. Moema, Óleo sobre tela, 129 cm x 190 cm. Masp, São Paulo, 1866.

Disponível em: www.masp.art.br. Acesso em: 13 ago. 2012 (adaptado).

Nessa obra, que retrata uma cena de Caramuru, célebre poema épico brasileiro, a filiação à estética romântica manifesta-se na', 'D', 2.08211, 0.59859, 0.17197, NULL, 'habilidade'),
  -- Questão 19 · LC · Educação Física · Práticas corporais e cultura corporal · H9
  (2021, 19, 1, NULL, 'LC', 'Educação Física', 'Práticas corporais e cultura corporal', 9, 118218, 'Coincidindo com o Dia Internacional dos Direitos da Infância, foram apresentados diversos trabalhos que mostram as mudanças que afetam a vida das crianças. Um desses estudos compara o que sonham e brincam as crianças hoje em relação às dos anos de 1990. E o que se descobriu é que as crianças têm agora menos lazer e estão mais sobrecarregadas por deveres e atividades extracurriculares do que as de 25 anos atrás. As crianças de hoje não só dedicam menos tempo para brincar, como também, quando brincam, a maioria não o faz com outros crianças no parque, na rua ou na praça, mas em casa e muitas vezes sozinhas. E já não brincam tanto com brinquedos, mas com aparelhos eletrônicos, entre os quais predemonia o jogo individual com a máquina.

OLIVIA, M. P. O direito da criança ao lazer… e a crescer sem carências.  
El País, 20 nov. 2015 (adaptado).

O texto indica que as transformações nas experiências lúdicas na infância', 'D', 2.68787, 0.62089, 0.26778, NULL, 'habilidade'),
  -- Questão 20 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H30
  (2021, 20, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 30, 120623, 'O coreógrafo e bailarino Didier Mulleras se destaca como um dos criadores que descobriram a dança de outro ponto de vista. _Mini@tures_ é uma experiência emblemática entre movimento, computador, internet e vídeo. Com os recursos da computação gráfica, a dança das miniaturas pode caber na palma da mão. Pelo fato de usar a internet como palco, o processo de criação das miniaturas de dança levou em consideração os limites de tempo de download e o tamanho do arquivo, para que um número maios de “espectadores” pudesse assistir. A graça das miniaturas está justamente na contaminação entre mídias: corpo/dança/computação gráfica/internet. De fato, é a rede que faz a maior diferença nesse grupo. _Mini@tures_ explora uma nova dimensão que descobre o espaço-tempo da web e conquista um novo território para a dança contemporânea. A qualquer hora, dança on-line.

SPANGHERO, M. **A dança dos encéfalos acesos.**  
São Paulo: Itaú Cultural, 2003 (adaptado).

Considerado o primeiro projeto de dança contemporânea concebido para a rede, esse trabalho é apresentado como inovador por', 'D', 1.58074, 1.24997, 0.12025, NULL, 'habilidade'),
  -- Questão 21 · LC · Língua Portuguesa · Texto argumentativo e intencionalidade · H22
  (2021, 21, 1, NULL, 'LC', 'Língua Portuguesa', 'Texto argumentativo e intencionalidade', 22, 83331, '**Texto I**

**O mito da estiagem em São Paulo**

Os estoques de água doce são inesgotáveis, na medida em que são alimentados principalmente pelos oceanos, infinitos via evaporação e precipitação, ou seja, pelo ciclo hidrológico, que depende de forças físicas as quais o homem nunca poderá interromper. Enquanto existirem, o ciclo funcionará e os estoques de água doce nos continentes serão repostos indefinidamente.  
Obviamente que a água não se distribui equitativamente pelo planeta. Há regiões com muita água, normalmente na zona tropical, na qual a evaporação é maior, e regiões áridas, onde, por razões específicas da dinâmica climática, as taxas de evaporação são maiores do que a precipitação, gerando déficit de reposição de estoques de água doce.

Disponível em: www.cartanaescola.com.br. Acesso em: 17 jan. 2015 (adaptado)

**Texto II**

O processo de sedimentação no fundo do lago de reservatório é um processo lento. Os sedimentos vão formando argila, que é uma rocha impermeável. Então, a água daquele lago não vai alimentar os aquíferos. Mesmo tendo muita quantidade de água superficial, ela não consegue penetrar no solo para alimentar os aquíferos. Se não for usada no consumo, ela vai simplesmente evaporar e vai cair em outro lugar, qual os aquíferos não conseguem recuperar seu nível, porque não recebem água.

Disponível em: www.jornalopcao.com.br. Acesso em: 17 jan. 2015 (adaptado)

Os textos I e II abordam a situação dos reservatórios de água doce do planeta. Entretanto, a divergência entre eles está na ideia de que é possível', 'A', 2.89764, 0.57674, 0.16815, NULL, 'habilidade'),
  -- Questão 22 · LC · Língua Portuguesa · Variação linguística e norma-padrão · H26
  (2021, 22, 1, NULL, 'LC', 'Língua Portuguesa', 'Variação linguística e norma-padrão', 26, 86329, 'Os linguistas têm notado a expansão do tratamento informal. “Tenho 78 anos e devia ser tratado por _senhor_, mas meus alunos mais jovens me tratam por _você_“, diz o professor Ataliba Castilho, aparentemente sem se incomodar com a informalidade, inconcebível em seus tempos de estudante. O você, porém, não reinará sozinho. O _tu_ predomina em Porto Alegre e convive com o você no Rio de Janeiro e em Recife, enquanto você é o tratamento predominante em São Paulo, Curitiba, Belo Horizonte e Salvador. O _tu_ já era mais próximo e menos formal que _você_ nas quase 500 cartas do acervo on-line de uma instituição universitária, quase todas de poetas, políticos e outras personalidades do final do século XIX e início do XX.

Disponível em: http://revistapesquisa.fapesp.br. Acesso em: 21 abr. 2015 (adaptado).

No texto, constata-se que os usos de pronomes variaram ao longo do tempo e que atualmente têm empregos diversos pelas regiões do Brasil. Esse processo revela que', 'B', 1.80201, 0.20928, 0.18024, NULL, 'habilidade'),
  -- Questão 23 · LC · Artes · Produção e recepção de textos artísticos · H14
  (2021, 23, 1, NULL, 'LC', 'Artes', 'Produção e recepção de textos artísticos', 14, 119763, 'O solo A morte do cisne, criado em 1905 pelo russo Mikhail Fokine a partir da música do compositor francês Camille Saint-Saens, retrata o último voo de um cisne antes de morrer. Na versão original, uma bailarina com figurino a agonia da ave se debatendo até desfalecer.

Em 2012, John Lennon da Silva, de 20 anos, morador do bairro de São Mateus, na Zona Leste de São Paulo, elaborou um novo jeito de dançar a coreografia imortalizada pela bailarina Anna Pavlova. No lugar de um colã e das sapatilhas, vestiu calça jeans, camiseta e tênis. Em vez de balé, trouxe o estilo _popping da street dance_. Sua apresentação inovadora de A morte do cisne, que foi ao ar no programa _Se ela dança, eu danço_, virou hit no Youtube

Disponível em: www.correiobrazilliense.com.br. Acesso em: 18 jun. 2019 (adaptado).

A forma original de John Lennon da Silva reinterpretar a coreografia de A morte do cisne demonstra que', 'B', 3.83474, 0.4663, 0.21265, NULL, 'habilidade'),
  -- Questão 24 · LC · Literatura · Texto literário e contexto de produção · H15
  (2021, 24, 1, NULL, 'LC', 'Literatura', 'Texto literário e contexto de produção', 15, 118240, 'Seus primeiros anos de detento foram difíceis; aos poucos entendeu como o sistema funciona. Apanhou dezenas de vezes, teve o crânio esmagado, o maxilar deslocado, braços e pernas quebrados; por fim, um dia ficou lesionado da perna quando foi jogado da laje de um pavilhão. Nem todas as vezes ele soube por que apanhou, muito menos da última, quando foi deixado para morrer, mas sobreviveu. Seu corpo, moído no inferno, aguarda o fim dos seus dias. Já não questiona mais. Obedece. Cumpre as ordens. Baixa a cabeça e se retira. Apanha, às vezes com motivo, às vezes sem. Por onde passou, derramaram seu sangue. Seu rastro pode ser seguido. Intriga ter sobrevivido durante tantos anos. Pouquíssimos chegaram à terceira idade encarcerados.

MAIA, A. P. **Assim na terra como embaixo da terra**. Rio de Janeiro: Record, 2017.

A narrativa concentra sua força expressiva no manejo de recursos formais e numa representação ficcional que', 'B', NULL, NULL, NULL, 'Parâmetros não convergiram na calibração: item desconsiderado pelo INEP no cálculo da nota', 'habilidade'),
  -- Questão 25 · LC · Literatura · Texto literário e contexto de produção · H16
  (2021, 25, 1, NULL, 'LC', 'Literatura', 'Texto literário e contexto de produção', 16, 118279, '– O senhor pensa que só porque o deixaram morar neste país pode logo ir fazendo o que quer? Nunca ouviu falar num troço chamado autoridades constituídas? Não sabe que tem de conhecer as leis do país? Não sabe que existe uma coisa chamada Exército Brasileiro, que o senhor tem de respeitar? Que negócio é esse? {…\] Eu ensino o senhor a cumprir a lei, ali no duro: “dura lex”! Seus filhos são uns moleques e outra vez que eu souber que andaram incomodando o General, vai tudo em cana. Morou? Sei como tratar gringos feito o senhor. \[…\] Foi então que a mulher do vizinho do General interveio:  
– Era tudo que o senhor tinha a dizer a meu marido? Odelegado apenas olhou-a, espantado com o atrevimento.  
– Pois então fique sabendo que eu também sei tratar tipos como o senhor. Meu marido não é gringo nem meus filhos são moleques. Se por acaso importunaram o General, ele que viesse falar comigo, pois o senhor que sou brasileira, sou prima de um Major do Exército, sobrinha de um Coronel, e filha de um General! Morou? Estarrecido, o delegado só teve força para engolir em seco e balbuciar humildemente: – Da ativa, minha senhora?.

SABINO, F. A mulher do vizinho. In: **Os melhores contos**. Rio de Janeiro: Record, 1986.

A representação do discurso intimidador engendrada no fragmento é responsável por', 'B', 3.09031, 2.70264, 0.06863, NULL, 'habilidade'),
  -- Questão 26 · LC · Língua Portuguesa · Gêneros textuais e funções da linguagem · H18
  (2021, 26, 1, NULL, 'LC', 'Língua Portuguesa', 'Gêneros textuais e funções da linguagem', 18, 118269, 'Os velhos papéis, quando não são consumidos pelo fogo, às vezes acordam de seu sono para contar notícias do passado.  
É assim que se descobre algo novo de um nome antigo, sobre o qual já se julgava saber tudo, como Machado de Assis.  
Por exemplo, você provavelmente não sabe que o autor carioca, morto em 1908, escreveu uma letra do hino nacional em 1867 — e não poderia saber mesmo, porque os versos seguiam inéditos. Até hoje.  
Essa letra acaba de ser descoberta, em um jornal antigo de Florianópolis, pelo pesquisador independente Felipe Rissato.  
“Das florestas em que habito/ Solto um canto varonil:/ Em honra e glória de Pedro/ O gigante do Brasil”, diz o começo do hino, composto de sete estrofes em redondilhas maiores, ou seja, versos de sete sílabas poéticas. O trecho também é o refrão da música.  
O Pedro mencionado é o imperador Dom Pedro II. O bruxo do Cosme Velho compôs a letra para o aniversário de 42 anos do monarca, em 2 de dezembro daquele ano — o hino seria apresentado naquele dia no teatro da cidade de Desterro, antigo nome de Florianópolis.

**Disponível em: www.revistaprosaversoarte.com. Acesso em 4 dez. 2018 (adaptado).**

Considerando-se as operações de retomada de informações do texto, há interdependência entre as expressões', 'D', 0.88199, 2.40855, 0.2075, NULL, 'habilidade'),
  -- Questão 27 · LC · Artes · Produção e recepção de textos artísticos · H12
  (2021, 27, 1, NULL, 'LC', 'Artes', 'Produção e recepção de textos artísticos', 12, 15105, '![](/midia/enem/2021/q027/bce50f89-8fb3-4929-8065-7c7710a91f39.webp)

A revolução estética brasiliense empurrou os designers de móveis dos anos 1950 e início dos 1960 para o novo. Induzidos a abandonar o gosto rebuscado pelo colonial, a trocar Ouro Preto por Brasília, eles criaram um mobiliário contemporâneo que ainda hoje vemos nas lojas e nas salas de espera de consultórios e escritórios, Colada no uso de madeiras nobres, como o jacarandá e a peroba, e em materiais de revestimento como o couro e a palhinha, desenvolveu-se uma tendência feita de linhas retas e curvas suaves, nos moldes da capital no Cerrado.

CHAVES, D. Disponível em: www.veja.abril.com.br. Acesso em: 29 jul. 2010.

Na reportagem sobre os 50 anos de Brasília, de Débora Chaves, com a reprodução fotográfica de cadeiras e poltronas de Sérgio Rodrigues, verifica-se que os elementos da estética brasiliense', 'E', 1.54517, 1.71461, 0.23079, NULL, 'habilidade'),
  -- Questão 28 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H28
  (2021, 28, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 28, 120627, '**Thumbs Up**  
Ponto positivo para o Facebook, que vai dar uma ajeitada na casa para, quem sabe, não ser mais conhecido como espaço da treta. Durante a F8, sua conferência anual, a empresa anunciou a maior mudança de design do serviço em 5 anos. Agora, o polêmico feed de notícias deixa de ser o protagonista, e o queridinho da rede social se torna o segmento de Grupos (é o Orkut fazendo escola?). Segundo Mark Zuckerberg, mais de 1 bilhão de usuários mensais entraram nessa aba do aplicativo, e 400 mil deles já estão integrados em grupos de “assuntos significativos”. O objetivo agora é aumentar o tráfego, oferecendo mais sugestões e ferramentas especiais para quem gerencia essas comunidades. Além disso, o Marketplace, que já tem mais de 800 milhões de usuários, vai ganhar mais atenção e integração. Com isso, parece que há um novo padrão se montando na rede social: sai o feed, entra a segmentação, que pode ser uma boa porta para monetização nos próximos anos. No mesmo evento, Zuckerberg também disse que o futuro do Facebook é a privacidade, mas não deu muitos detalhes de como vai proteger seus clientes daqui para frente. Evitar que vazamentos de dados dos usuários aconteçam é um bom começo.  
#FicaaDica

Disponível em: https://thebrief.us16.list-manage.com. Acesso em: 3 maio 2019 (adaptado).

O texto relata que uma rede social virtual realizará sua maior mudança de design dos últimos anos. Esse fato revela que as tecnologias de informação e comunicação', 'B', 1.99613, 1.20044, 0.05794, NULL, 'habilidade'),
  -- Questão 29 · LC · Língua Portuguesa · Texto argumentativo e intencionalidade · H23
  (2021, 29, 1, NULL, 'LC', 'Língua Portuguesa', 'Texto argumentativo e intencionalidade', 23, 96262, '**Reaprender a ler notícias**

Não dá mais para ler um jornal, revista ou assistir a um telejornal da mesma forma que fazíamos até o surgimento da rede mundial de computadores. O Observatório da Imprensa antecipou isso lá nos idos de 1996 quando cunhou o slogan “Você nunca mais vai ler o jornal do mesmo jeito”. De fato, hoje já não basta mais ler o que está escrito ou falado para estar bem informado. É preciso conhecer as entrelinhas e saber que não há objetividade e nem isenção absolutas, porque cada ser humano vê o mundo de uma forma diferente. Ter um pé atrás passou a ser regra básica número um de quem passa os olhos por um primeiro página, capa de revista ou chamadas de um noticiário na TV.  
Há uma diferença importante entre desconfiar de tudo e procurar ver o maior número possível de lados de um mesmo fato, dado ou evento. Apenas desconfiar não resolve porque se trata de um atitude passiva. É claro, tudo começa com a dúvida, mas a partir dela é necessário ser proativo, ou seja, investigar, estudar, procurar os elementos ocultos que sempre existem numa notícia. No começo é um esforço solitário que pode se tornar coletivo à medida que mais pessoas descobrem sua vulnerabilidade informativa.

Disponível em: www.observatoriodaimprensa.com.br. Acesso em: 30 set. 2015 (adaptado).

No texto, os argumentos apresentados permitem inferir que o objetivo do autor é convencer os leitores a', 'C', 2.71876, 0.24855, 0.1477, NULL, 'habilidade'),
  -- Questão 30 · LC · Língua Portuguesa · Variação linguística e norma-padrão · H27
  (2021, 30, 1, NULL, 'LC', 'Língua Portuguesa', 'Variação linguística e norma-padrão', 27, 120154, 'Não que Pelino fosse químico, longe disso; mas era sábio, era gramático. Ninguém escrevia em Tubiacanga que não levasse bordoada do Capitão Pelino, e mesmo quando se falava em algum homem notável lá no Rio, ele não deixava de dizer: “Não há dúvida! O homem tem talento, mas escreve: ‘um outro’, ‘de resto’…” E contraía os lábios como se tivesse engolido alguma cousa amarga.  
Toda a vila de Tubiacanga acostumou-se a respeitar o solene Pelino, que corrigia e emendava as maiores glórias nacionais. um sábio…  
Ao entardecer, depois de ler um pouco o Sotero, o Candido de Figueiredo ou o Castro Lopes, e de ter passado mais uma vez a tintura nos cabelos, o velho mestre-escola saía vagarosamente de casa, muito abotoado no seu paletó de brim mineiro, e encaminhava-se para a botica do Bastos a dar dous dedos de prosa. Conversar é um modo de dizer, porque era Pelino avaro de palavras, limitando-se tão-somente a ouvir. Quando, porém, dos lábios de alguém escapava a menor incorreção de linguagem, intervinha e emendava. “Eu asseguro, dizia o agente do Correio, que…” Por aí, o mestre-escola intervinha com mansuetude evangélica: “Não diga ‘asseguro’, Senhor Bernardes; em português é garanto”.  
E a conversa continuava depois da emenda, para ser de novo interrompida por uma outra. Por essas e outras, houve muitos palestradores que se afastaram, mas Pelino, indiferente, seguro dos seus deveres, continuava o seu apostolado de vernaculismo.

BARRETO, L. **A Nova Califórnia.** Disponível em: www.dominiopublico.gov.br. Acesso em 24 jul. 2019.

Do ponto de vista linguístico, a defesa da norma-padrão pelo personagem caracteriza-se por', 'E', 2.51375, 1.26329, 0.13472, NULL, 'habilidade'),
  -- Questão 31 · LC · Educação Física · Práticas corporais e cultura corporal · H11
  (2021, 31, 1, NULL, 'LC', 'Educação Física', 'Práticas corporais e cultura corporal', 11, 118205, 'O skate apareceu como forma de vivência no lazer em períodos de baixa nas ondas e ficou conhecido como “surfinho”. No início foram utilizados eixos e rodinhas de patins pregados numa madeira qualquer, para sua composição, sendo as rodas de borracha ou ferro. O grande marco na história do skate ocorreu em 1974, quando o engenheiro químico chamado Frank Nasworthy descobriu o uretano, material mais flexível, que oferecia mais aderência às rodas. A dependência dos skatistas em relação a esse novo material igualmente alavancou o surgimento de novas manobras e possibilitou a um maior número de pessoas inexperientes começar a prática dessa modalidade. O resultado foi a criação de campeonatos, marcas, fábricas e lojas especializadas.

ARMBRUST, I; LAURD, G, A, A. O skate e suas possibilidades educacionais. Motriz, jul-set, 2010 (adaptado).

De acordo com o texto, diversos fatores ao longo do tempo', 'A', 1.01454, 0.06185, 0.06182, NULL, 'habilidade'),
  -- Questão 32 · LC · Língua Portuguesa · Gêneros textuais e funções da linguagem · H19
  (2021, 32, 1, NULL, 'LC', 'Língua Portuguesa', 'Gêneros textuais e funções da linguagem', 19, 120375, '**Estojo escolar**

Rio de Janeiro – Noite dessas, ciscando num desses canais a cabo, vi uns caras oferecendo maravilhas eletrônicas, bastava telefonar e eu receberia um notebook capaz de me ajudar a fabricar um navio, uma estação espacial.  
\[…\] Como pretendo viajar esses dias, habilitei-me a comprar aquilo que os caras anunciavam como um top do top em matéria de computador portátil.  
No sábado, recebi um embrulho complicado que necessitava de um manual de instruções para ser aberto.  
\[…\] De repente, como vem acontecendo nos últimos tempos, houve um corte na memória e vi diante de mim meu primeiro estojo escolar. Tinha 5 anos e ia para para o jardim de infância.  
Era uma caixinha comprida, envernizada, com uma tampa que corria nas bordas do corpo principal. Dentro, arrumados em divisões, havia lápis coloridos, um apontador, uma lapiseira cromada, uma régua de 20cm e uma borracha para apagar meus erros.  
\[…\] Da caixinha vinha um cheiro gostoso, cheiro que nunca esqueci e que me tonteava de prazer. \[…\]  
O notebook que agora abro é negro e, em matéria de cheiro, é abominável. Cheira vilmente a telefone celular, a cabine de avião, a aparelho de ultrassonografia onde outro dia uma moça veio ver como sou por dentro. Acho que piorei de estojo e de vida.

CONY, C. H. Crônicas para ler na escola. São Paulo. Objetiva, 2009 (adaptado)

No texto, há marcas da função da linguagem que nele predomina. Essas marcas são responsáveis por colocar em foco o(a)', 'D', 2.39615, 1.63316, 0.20335, NULL, 'habilidade'),
  -- Questão 33 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H4
  (2021, 33, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 4, 18745, '![](/midia/enem/2021/q033/3f0c8ec0-de44-43da-a545-967701e6128f.webp)

LEMONS, A. **Artistas brasileiras**. Belo Horizonte Miguilim,2018.

O que assegura o reconhecimento desse texto em quadrinhos como prefácio é o(a)', 'A', 2.3308, 1.6301, 0.13047, NULL, 'habilidade'),
  -- Questão 34 · LC · Língua Portuguesa · Texto argumentativo e intencionalidade · H21
  (2021, 34, 1, NULL, 'LC', 'Língua Portuguesa', 'Texto argumentativo e intencionalidade', 21, 120340, '![](/midia/enem/2021/q034/5b366c12-2eaa-4383-87b3-22400a733b71.webp)

No texto, os recursos verbais e não verbais empregados têm por objetivo', 'B', 0.5311, 0.41917, 0.23722, NULL, 'habilidade'),
  -- Questão 35 · LC · Literatura · Texto literário e contexto de produção · H17
  (2021, 35, 1, NULL, 'LC', 'Literatura', 'Texto literário e contexto de produção', 17, 39441, '**Singular ocorrência**

– Há ocorrências bem singulares. Está vendo aquela dama que vai entrando na igreja da Cruz? Parou agora no adro para dar uma esmola.  
– De preto?  
– Justamente; lá vai entrando; entrou.  
– Não ponha mais na carta. Esse olhar está dizendo que a dama é uma recordação de outro tempo, e não há de ser muito tempo, a julgar pelo corpo: é moça de truz.  
– Deve ter quarenta e seis anos.  
– Ah, conservada. Vamos lá; deixe de olhar para o chão e conte-me tudo. Está viúva, naturalmente?  
– Não.  
– Bem; o marido ainda vive. É velho?  
– Não é casada.  
– Solteira?  
– Assim, assim. Deve chamar-se hoje D. Maria de tal. Em 1860 florescia com o nome familiar de Marocas. Não era costureira, nem proprietária, nem mestra de meninas; vá excluindo as profissões e chegará lá. Morava na Rua do Sacramento. Já então era esbelta, e, seguramente, mais linda do que hoje; modos sérios, linguagem limpa.

ASSIS, M. Machado de Assis: seus 30 melhores contos.  
Rio de Janeiro: Aguilar, 1961.

No diálogo, descortinam-se aspectos da condição da mulher em meados do século XIX. O ponto de vista dos personagens manifesta conceitos segundo os quais a mulher', 'D', 1.19989, 0.74738, 0.0877, NULL, 'habilidade'),
  -- Questão 36 · LC · Artes · Produção e recepção de textos artísticos · H13
  (2021, 36, 1, NULL, 'LC', 'Artes', 'Produção e recepção de textos artísticos', 13, 120560, '**TEXTO I**

![](/midia/enem/2021/q036/8cc80c2a-cef4-4d6c-99a3-4f383b9fa2e2.webp)

**TEXTO II**

As máscarqas não foram feitas para serem usadas; elas se concentram apenas nas possibilidades antropomórficas dos recepientes plásticos descartados e, ao mesmo tempo, chamam a atenção para a quantidade de lixo que se acumula em quase todas as cidades ou aldeias africanas.

FARTHINGS, S. Tudo sobre arte

Romuald Hazoumé costuma dizer que sua obra apenas manda de volta ao oeste o refugode uma sociedade de consumo cada vez mais invasiva. A obra desse artista africano que vive no Benin denota o(a)', 'B', 1.99754, 2.27789, 0.292, NULL, 'habilidade'),
  -- Questão 37 · LC · Língua Portuguesa · Texto argumentativo e intencionalidade · H23
  (2021, 37, 1, NULL, 'LC', 'Língua Portuguesa', 'Texto argumentativo e intencionalidade', 23, 120643, '**Comportamento geral**  
Você deve estampar sempre um ar de alegria  
E dizer: tudo bem melhorado  
Você deve rezar pelo bem do patrão  
E esquecer que está desempregado

Você merece  
Você merece  
Tudo vai bem, tudo legal  
Cerveja, samba, e amanhã, seu Zé  
Se acabarem com teu carnaval

Você deve aprender a baixar a cabeça  
E dizer sempre: muito obrigado  
São palavras que ainda te deixam deixar  
Por ser homem bem disciplinado

Deve pois só fazer pelo bem da nação  
Tudo aquilo que for ordenado  
Pra ganhar um fuscão no juízo final  
E diploma de bem-comportado

GONZAGUINHA, **Luiz Gonzaga Jr**. Rio de Janeiro: Odeon, 1973 (fragmento).

Pela análise do tema e dos procedimentos argumentativos utilizados na letra da canção composta por Gonzaguinha na década de 1970, insere-se o objetivo de', 'A', 2.94256, 0.17547, 0.22258, NULL, 'habilidade'),
  -- Questão 38 · LC · Literatura · Texto literário e contexto de produção · H16
  (2021, 38, 1, NULL, 'LC', 'Literatura', 'Texto literário e contexto de produção', 16, 118302, 'Se for possível, manda-me dizer:  
– É lua cheia. A casa está vazia –  
Manda-me dizer, e o paraíso  
Há de ficar mais perto, e mais recente  
Me há de parecer teu rosto incerto.  
Manda-me buscar se tens o dia  
Tão longo como a noite. Se é verdade  
Que sem mim só vês monotonia.  
E se te lembras do brilho das marés  
De alguns peixes rosados  
Numas águas  
E dos meus pés molhados, manda-me dizer:  
– É lua nova –  
E revestida de luz te volto a ver.

HILST, H. **Júbilio, memória, noviciado da paixão**. São Paulo: Cia das Letras, 2018.

Falando ao outro, o eu lírico revela-se vocalizando um desejo que remete ao', 'C', 1.4717, 2.17279, 0.19556, NULL, 'habilidade'),
  -- Questão 39 · LC · Língua Portuguesa · Variação linguística e norma-padrão · H25
  (2021, 39, 1, NULL, 'LC', 'Língua Portuguesa', 'Variação linguística e norma-padrão', 25, 118231, '**Falso moralista**

Você condena o que a moçada anda fazendo  
e não aceita o teatro de revista  
arte moderna pra você não vale nada  
e até vedete você diz não ser artista

Você se julga um tanto bom e até perfeito  
Por qualquer coisa deita logo falação  
Mas eu conheço bem o seu defeito  
e não vou fazer segredo não

Você é visto toda sexta no Joá  
e não é só no Carnaval que vai pros bailes se acabar  
Fim de semana você deixa a companheira  
e no bar com os amigos bebe bem a noite inteira

Segunda-feira chega na repartição  
pede dispensa para ir ao oculista  
e vai curar sua ressaca simplesmente  
Você não passa de um falso moralista

NELSON SARGENTO. **Sonho de um sambista**. São Paulo: Eldorado, 1979.

As letras de samba normalmente se caracterizam por apresentarem marcas informais do uso da língua. Nessa letra de Nelson Sagento, são exemplos dessas marcas', 'A', 1.42609, -0.65267, 0.00765, NULL, 'habilidade'),
  -- Questão 40 · LC · Literatura · Texto literário e contexto de produção · H17
  (2021, 40, 1, NULL, 'LC', 'Literatura', 'Texto literário e contexto de produção', 17, 118250, '**Introdução a Alda**

Dizem que ninguém mais a ama. Dizem que foi uma boa pessoa. Sua filha de doze anos não a visita nunca e talvez raramente se lembre dela. Puseram-na numa cidade triste de uniformes azuis e janelecos brancos, de onde não pôde mais sair. Lá, todos gritaram-lhe irritados, mal se aproximava, ou lhe batem, como se faz com sacos de areia para treinar os músculos.  
Sei que para todos ela já não é, e ninguém lhe daria uma maçã cheirosa, bem vermelha. Mas não é verdade que alguém não a possa mais amar. Eu amo-a. Amo-a quando a vejo por trás das grades de um palácio, onde se refugiou princesa, chegada pelos caminhos da dor. Quando fora do reino sente o mundo de mil lanças, e selvagem prepara-se, posta no olhar. Amo-a quando criança brinca na areia sem medo. Uns pés descalços, uma mulher sem intenções. Cerecada de mundo, às vezes sofrendo-o ainda.

CANÇADO, M. L. **O sofredor do ver**. Belo Horizonte: Autêntica, 2015.

Ao descrever uma mulher internada em um hospital psiquiátrico, o narrador compõe um quadro que expressa sua percepção', 'C', 1.91893, 0.83254, 0.0852, NULL, 'habilidade'),
  -- Questão 41 · LC · Literatura · Texto literário e contexto de produção · H16
  (2021, 41, 1, NULL, 'LC', 'Literatura', 'Texto literário e contexto de produção', 16, 37831, '**O pavão vermelho**

Ora, a alegria, este pavão vermelho,  
está morando em meu quintal agora,  
Vem pousar como um sol em meu joelho  
quando é estridente em meu quintal a aurora.

Clarim de lacre, este pavão vermelho  
sobrepuja os pavões que estão lá fora.  
É uma festa de púrpura. E o assemelho  
a uma chama do lábaro da aurora.

É o próprio doge a se mirar no espelho.  
E a cor vermelha chega a ser sonora  
neste pavão pomposo e de chavelho.

Pavões lilases possui outrora.  
Depois que amei este pavão vermelho,  
os meus outros pavões foram-se embora.

COSTA, S. **Poesia completa**: Sosígenes Costa. Salvador: Conselho Estadual de Cultura, 2001.

Na construção do soneto, as cores representam um recurso poético que configura uma imagem com a qual o eu lírico', 'D', 0.66145, 1.56218, 0.00747, NULL, 'habilidade'),
  -- Questão 42 · LC · Educação Física · Práticas corporais e cultura corporal · H10
  (2021, 42, 1, NULL, 'LC', 'Educação Física', 'Práticas corporais e cultura corporal', 10, 118293, '![](/midia/enem/2021/q042/35808b01-8e6b-477b-a7c1-f9c562ab88e2.webp)

A obra, da década de 1960, pertence ao movimento artístico _Pop Art_, explora a beleza e a sensualidade do corpo feminino em uma situação de divertimento. Historicamente, a sociedade inventou e continua reinventando o corpo como objeto de intervenções sociais, buscando atender aos valores e costumes de cada época.

LICHTENSTEIN, R. **Garota com bola**. Óleo sobre tela, 153 cm x 91,9 cm. Museu de Arte Moderna de nova York, 1961. Disponível em: www.moma.org. Acesso em: 4 dez. 2018.

Na produção desses preceitos, a erotização do corpo feminino tem sido constituída pela', 'C', 0.80105, 2.47968, 0.05719, NULL, 'habilidade'),
  -- Questão 43 · LC · Artes · Produção e recepção de textos artísticos · H13
  (2021, 43, 1, NULL, 'LC', 'Artes', 'Produção e recepção de textos artísticos', 13, 118258, '![](/midia/enem/2021/q043/4a8b22dd-c3bc-4968-8e13-32ae14a5bddb.webp)

D’SALETE, M. Cumbe. São Paulo: Veneta. 2016, p. 10-11 (adaptado).

A sequência dos quadrinhos conjuga lirismo e violência ao', 'D', NULL, NULL, NULL, 'Parâmetros não convergiram na calibração: item desconsiderado pelo INEP no cálculo da nota', 'habilidade'),
  -- Questão 44 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H29
  (2021, 44, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 29, 120639, 'Naquele tempo, Itaguaí, que, como as demais vilas, arraiais e povoações da colônia, não dispunha de imprensa, tinha dois modos de divulgar uma notícia; ou por meio de cartazes manuscritos e pregados na porta da Câmara, e da matriz; – ou por meio de matraca.  
Eis em que consistia este segundo uso. Contratava-se um home, por um ou mais dias, para andar as ruas do povoado, com uma matraca na mão. De quando em quando tocava a matraca, reunia-se gente, e ele anunciava o que lhe incumbiam, – um remédio para sezões, umas terras lavradias, um soneto, um donativo eclesiástico, a melhor tesoura da vila, o mais belo discurso do ano, etc. O sistema tinha inconvenientes para a paz pública; mas era conservado pela grande energia de divulgação que possuía. Por exemplo, um dos vereadores desfrutava a reputação de perfeito educador de cobras e macacos, e aliás nunca domesticara um só desses bichos; mas tinha o cuidado de fazer trabalhar a matraca todos os meses. E dizem as crônicas que algumas pessoas afirmavam ter visto cascavéis dançando no peito do vereador; afirmação perfeitamente falsa, mas só devida à absoluta confiança no sistema. Verdade, verdade, nem todas as instituições do antigo _regímen_ mereciam o desprezo do nosso século.

ASSIS, M. **O alienista**. Disponível em: www.dominiopublico.gov.br.  
Acesso em 2 jun. 2019 (adaptado).

O fragmento faz uma referência irônica a formas de divulgação e circulação de informações em uma localidade sem imprensa. Ao destacar a confiança da população no sistema da matraca, o narrador associa esse recurso à disseminação de', 'D', 2.45537, 0.7477, 0.10142, NULL, 'habilidade'),
  -- Questão 45 · LC · Língua Portuguesa · Texto argumentativo e intencionalidade · H23
  (2021, 45, 1, NULL, 'LC', 'Língua Portuguesa', 'Texto argumentativo e intencionalidade', 23, 86594, 'No ano em que o maior clarinetista que o Brasil conheceu, Abel Ferreira, faria 100 anos, o choro dá mostras de vivacidade. É quase um paradoxo que essa riquíssima manifestação da genuína alma brasileira seja forte o suficiente para driblar a falta de incentivos oficiais, a insensibilidade dos meios de comunicação e a amnésia generalizada. “Ele trazia a alma brasileira derramada em sua sonoridade ímpar. Artur da Távola, seguramente seu maior admirador, foi quem melhor o definiu, ‘alma sertaneja, toque mozarteano''”.  O acervo do músico autodidata nascido na mineira Coromandel, autor de 50 músicas, entre as quais _Chorando baixinho_ (1942), que o consagrou, amigo e parceiro de Pixinguinha, com quem gravou _Ingênuo_ (1958), permanece com os herdeiros à espera de compilação adequada. O Museu da Imagem e do Som do Rio de Janeiro tem a guarda do saz e do clarinete, doados em 1995.  
Na avaliação de Leonor Bianchi, editora da _Revista do Choro_, “a música instrumental fica apartada do que é popular porque não vai à sala de concerto. O público em geral tem interesse em samba, pagode e axé”. Ela atribui essa situação à falta de conhecimento e à pouca divulgação do gênero nas escolas.

FERRAZ, A. Disponível em: www.cartacapital.com.br. Acesso em: 22 abr. 2015 (adaptado).

Considerando-se o contexto, o gênero e o público-alvo, os argumentos trazidos pela autora do texto buscam', 'C', 2.2723, 1.56986, 0.20724, NULL, 'habilidade'),
  -- Questão 46 · CH · Sociologia · Trabalho e sociedade · H16
  (2021, 46, 1, NULL, 'CH', 'Sociologia', 'Trabalho e sociedade', 16, 118049, 'Seu turno de trabalho acabou, você já está em casa e é hora do jantar da família. Mas, em vez de relaxar, você começa a pensar na possibilidade de ter recebido alguma mensagem importante no e-mail profissional ou no grupo de WhatsApp da empresa. Imediatamente, você fica distante. Momentos depois, com alguns toques na tela do celular, você está de volta ao ambiente de trabalho. O jantar e a família ficaram em segundo plano.

A simples vontade de checar mensagens do trabalho pós-expediente prejudica sua saúde -e a de sua família. Disponível em: www.bbc.com. Acesso em: 4 dez. 2018.

O texto indica práticas as relações cotidianas do trabalho que causam para o indivíduo a', 'B', 1.54377, 0.59033, 0.19087, NULL, 'palavras-chave'),
  -- Questão 47 · CH · Geografia · Espaço agrário, indústria e economia · H18
  (2021, 47, 1, NULL, 'CH', 'Geografia', 'Espaço agrário, indústria e economia', 18, 86369, 'Quando a taxa de remuneração do capital excede  
substancialmente a taxa de crescimento da economia,  
pela lógica, a riqueza herdada aumenta mais rápido do  
que a renda e a produção. Então, basta aos herdeiros  
poupar uma parte limitada da renda de seu capital para  
que ele cresça mais rápido do que a economia como  
um todo. Sob essas condições, é quase inevitável que  
a riqueza herdada supere a riqueza constituída durante  
uma vida de trabalho, e que a concentração do capital  
atinja níveis muito altos.

PIKETTY, T. O capital no século XXI. Rio de Janeiro: Intrínseca, 2014 (adaptado).

Considerando os princípios que legitimam as democracias liberais, a lógica econômica descrita no
texto enfraquece o(a)', 'A', 1.73639, 1.33796, 0.29641, NULL, 'palavras-chave'),
  -- Questão 48 · CH · Geografia · Espaço agrário, indústria e economia · H29
  (2021, 48, 1, NULL, 'CH', 'Geografia', 'Espaço agrário, indústria e economia', 29, 118058, 'Atualmente, o Programa de Melhoramento “Uvas do Brasil” utiliza métodos clássicos de melhoramento, como seleção massal, seleção clonal e hibridações. Ações de ajuste de manejo de seleções avançadas vêm sendo desenvolvidas paralelamente a Programa de Melhoramento, no sentido de viabilização desses materiais. Ao longo dos seus 40 anos, uma grande equipe técnica trabalhou para executar projetos de pesquisa para atender às necessidades e às demandas de diferentes atores da vitivinicultura nacional, incluindo produtores de uvas de mesa para exportação do semiárido nordestino, viticultores interessados em produzir sucos em regiões tropicais ou pequenos produtores familiares da região da Serra Gaúcha, interessados em melhorar a qualidade do vinho artesanal que produzem.

Programa de Melhoramento Genético “Uvas do Brasil”. Disponível em: www.embrapa.br.  
Acesso em: 24 nov. 2018 (adaptado).

Para melhorar a produção agrícola nas regiões mencionadas, as técnicas referidas no texto buscaram
adaptar o cultivo aos(às)', 'D', 2.2169, 1.61961, 0.16574, NULL, 'palavras-chave'),
  -- Questão 49 · CH · História · Idade Moderna e Contemporânea · H14
  (2021, 49, 1, NULL, 'CH', 'História', 'Idade Moderna e Contemporânea', 14, 125655, '**TEXTO I**

Portadoras de mensagem espiritual do passado, as obras monumentais de cada povo perduram no presente como o testemunho vivo de suas tradições  
seculares. A humanidade, cada vez mais consciente da unidade dos valores humanos, as considera um bem comum e, perante as gerações futuras, se reconhece solidariamente responsável por preservá-las, impondo a si mesma o dever de transmiti-las a plenitude de sua autenticidade.

Carta de Veneza, 31 de maio de 1964. Disponível em: www.iphan.gov.br.  
Acesso em: 7 out. 2019.

**TEXTO II**

Os sistemas tradicionais de proteção se mostram cada vez menos eficientes diante do processo acelerado de urbanização e transformação de nossa sociedade. A legislação de proteção peca por considerar o monumento, até certo ponto, desvinculado da realidade socioeconômica. O tombamento, ao decretar a imutabilidade do monumento, provoca a redução de seu valor venal e o abandono, o que é uma causa, ainda que lenta, de destruição inevitável.

TELLES, L. S. Manual do patrimônio histórico. Porto Alegre; Caxias do Sul:  
Escola Superior de Teologia São Lourenço de Brides, 1977 (adaptado).

Escritos m temporalidade histórica aproximada, os textos se distanciam a apresentarem pontos de vista diferentes sobre a(s)', 'C', 2.36532, 0.38656, 0.25854, NULL, 'habilidade'),
  -- Questão 50 · CH · Geografia · Espaço agrário, indústria e economia · H28
  (2021, 50, 1, NULL, 'CH', 'Geografia', 'Espaço agrário, indústria e economia', 28, 125707, '**TEXTO I**

Em 2016, foram gerados 44,7 milhões de toneladas de resíduos eletrônicos, um aumento de 8% na comparação com 2014. Especialistas previram um crescimento de mais 17%, para 52,2 milhões de toneladas, até 2021.

Disponível em: https://nacoesunidas.org. Acesso em: 12 out.2019 (adaptado).

**TEXTO II**

Há ainda quem exporte deliberadamente lixo eletrônico para o Gana. É mais caro reciclar devidamente os resíduos no mundo industrializado, onde até existem os recursos e a tecnologia. Um negócio muito mais lucrativo é vender o lixo eletrônico a negociantes locais, que o importam alegando tratar-se de material usado. Os negociantes depois vendem o lixo aos jovens no mercado, ou noutro lado, que o desmantelam e extraem os fios de cobre. Estes são derretidos em lareiras ao ar livre, poluindo o ar e, muitas vezes, intoxicando diretamente os próprios jovens.

KALEDZI, I.; SOUZA, G. Disponivel em: www.dw.com. Acesso em: 12 out. 2019 (adaptado).

No contexto das discussões ambientais, as práticas descritas nos textos refletem um padrão de relações derivado do(a):', 'B', 3.51888, 1.67763, 0.13429, NULL, 'palavras-chave'),
  -- Questão 51 · CH · Geografia · Geografia física e questões ambientais · H29
  (2021, 51, 1, NULL, 'CH', 'Geografia', 'Geografia física e questões ambientais', 29, 98128, 'Preços justos e autorizações de uso da água devem garantir de forma adequada que a retirada de água, bem como o retorno de efluentes, mantenham operações eficientes e ambientalmente sustentáveis, de maneira que sejam adaptáveis às peculiaridades e necessidades da indústria e da irrigação em larga escala, bem como às atividades da agricultura em  
pequena escala e de subsistência.

UNESCO. Relatório Mundial das Nações Unidas sobre Desenvolvimento dos  
Recursos Hídricos. Agua para um mundo sustentável. Unesco, 2015.

Considerando o debate sobre segurança hídrica, a proposta apresentada no texto está pautada no(a)', 'A', 0.76584, 0.78405, 0.01834, NULL, 'palavras-chave'),
  -- Questão 52 · CH · Geografia · Geopolítica e cartografia · H7
  (2021, 52, 1, NULL, 'CH', 'Geografia', 'Geopolítica e cartografia', 7, 52843, 'Durante os anos de 1854-55, o governo brasileiro – por meio de sua representação diplomática em Londres – e os livre-cambistas ingleses  
– nas colunas do Daily News e na Câmara dos Comuns – aumentaram a pressão pela revogação da Lei Aberdeen. O governo britânico, entretanto, ainda receava que, sem um tratado anglo-brasileiro satisfatório para substituí-la, não haveria nada que impedisse os brasileiros de um dia voltarem aos seus velhos hábitos.

BETHELL, L. A abolição do comércio brasileiro de escravos.  
Brasília: Senado Federal, 2002 (adaptado).

As tensões diplomáticas expressas no texto indicam o interesse britânico em', 'D', 1.80371, 1.3784, 0.16635, NULL, 'habilidade'),
  -- Questão 53 · CH · Geografia · Geografia física e questões ambientais · H5
  (2021, 53, 1, NULL, 'CH', 'Geografia', 'Geografia física e questões ambientais', 5, 125676, 'Famoso por ser o encantador de viúvas da cidade de Cabaceiras, na Paraíba, Zé de Sila é um contador de histórias parecido com o personagem Chicó, do Auto da Compadecida. Ele defende veementemente que a oração da avó sustentava mais a chuva. “Quando era pequeno e  
chovia por aqui, ajudava minha avó colocando os pratos emborcados no terreiro para diminuir o vento. Ela fazia isso e rezava para a chuva durar mais”, diz Zé de Sila.

GALDINO, V.; BARBOSA, R. C. **Artistas por um dia**?  
João Pessoa: Editora Universitária, 2009.

A destacar expressões e vivências populares do
cotidiano, o texto mobiliza os seguintes aspectos da
diversidade regional:', 'B', 1.26786, 0.66068, 0.11201, NULL, 'palavras-chave'),
  -- Questão 54 · CH · Sociologia · Trabalho e sociedade · H16
  (2021, 54, 1, NULL, 'CH', 'Sociologia', 'Trabalho e sociedade', 16, 96872, 'O uso de novas tecnologias envolve a assimilação de uma cultura empresarial na qual haja a integração entre as propostas de modernização tecnológica e a racionalização. Nem sempre o uso de novas tecnologias é  
apenas um processo técnico na medida em que pressupõe uma nova orientação no controle do capital, no processo produtivo e na qualificação da mão de obra. Dos diversos efeitos que derivaram dessa orientação, a terceirização, a precarização e a flexibilização aparecem  
com constância como características do paradigma flexível, em substituição a modelo taylorista-fordista.

HERÉDIA, V. Novas tecnologias nos processos de trabalho: efeitos da  
reestruturação produtiva. Scripta Nova, n. 170, ago. 2004 (adaptado).

O uso de novas tecnologias relacionado a controle empresarial é criticado no texto em razão da', 'C', 2.15046, 1.07751, 0.23671, NULL, 'palavras-chave'),
  -- Questão 55 · CH · Geografia · Espaço agrário, indústria e economia · H8
  (2021, 55, 1, NULL, 'CH', 'Geografia', 'Espaço agrário, indústria e economia', 8, 112084, 'A categoria de refugiado carrega em si as noções de transitoriedade, provisoriedade e temporalidade. Os refugiados situam-se entre o país de origem e o país de destino. A transitarem entre os dois universos,  
ocupam posição marginal, tanto em termos identitários – assentada na falta de pertencimento pleno enquanto membros da comunidade receptora e nos vínculos introjetados por códigos partilhados com a comunidade de quanto em termos jurídicos, a deixarem de exercitar, a menos em caráter temporário, o status de cidadãos no país de origem e portar o status de  
refugiados no país receptor.

MOREIRA, J. B. Refugiados no Brasil: reflexes acerca do processo de integração local.  
REMHU, n. 43, jul.-dez. 2014 (adaptado).

A condição de transitoriedade dos refugiados no Brasil, conforme abordada no texto, é provocada pela associação entre', 'E', 3.21414, 1.1317, 0.10829, NULL, 'palavras-chave'),
  -- Questão 56 · CH · História · Brasil Império · H27
  (2021, 56, 1, NULL, 'CH', 'História', 'Brasil Império', 27, 118206, 'Mulheres naturalistas raramente figuraram a corrida por conhecer terras exóticas. No século XIX, mulheres como Lady Charlotte Canning eventualmente coletavam espécimes botânicos, mas quase sempre no papel de esposas coloniais, viajando para locais onde seus maridos as levavam e não em busca de seus próprios projetos científicos.

SOMBRIO, M. M. O. Em busca pelo campo – Mulheres em expedições cientificas  
no Brasil em meados do século XX. Cadernos Pagu, n. 48, 2016.

No contexto do século XIX, a relação das mulheres com o campo cientifico, descrita no texto, é representativa da', 'D', 1.90077, 1.56953, 0.14464, NULL, 'palavras-chave'),
  -- Questão 57 · CH · Geografia · Espaço agrário, indústria e economia · H21
  (2021, 57, 1, NULL, 'CH', 'Geografia', 'Espaço agrário, indústria e economia', 21, 87238, 'Nos setores mais altamente desenvolvidos da sociedade contemporânea, o transplante de necessidades sociais para individuais é de tal modo eficaz que a diferença entre elas parece puramente teórica. As criaturas se reconhecem em suas mercadorias; encontram sua alma em seu automóvel, casa em patamares, utensílios de cozinha.

MARCUSE, H. A ideologia da sociedade industrial: o homem unidimensional.  
Rio de Janeiro: Zahar, 1979.

O texto indica que, no capitalismo, a satisfação dos desejos pessoais é influenciada por', 'D', 1.08479, 1.43975, 0.12871, NULL, 'palavras-chave'),
  -- Questão 58 · CH · Geografia · Espaço urbano e população · H19
  (2021, 58, 1, NULL, 'CH', 'Geografia', 'Espaço urbano e população', 19, 111817, 'A vida das pessoas se modifica com a mesma rapidez com que se reproduz a cidade. O lugar da festa, do encontro quase desaparecem; o número de brincadeiras infantis nas ruas diminui – as crianças quase não são vistas; os pedaços da cidade são vendidos, no mercado, como mercadorias; árvores são destruídas, praças transformadas em concreto. Por outro lado, os habitantes parecem perder na cidade suas próprias referências. A imagem de uma grande cidade hoje é tão mutante que se assemelha à de  
um grande guindaste, aliás, a presença maciça destes, das britadeiras, das betoneiras nos dão o limite do processo de transformação diária ao qual está submetida a cidade.

CARLOS, A. F. A. A cidade. São Paulo: Contexto, 2011 (adaptado).

No contexto das grandes cidades brasileiras, a situação apresentada no texto vem ocorrendo como consequência da', 'E', 1.77083, 0.61191, 0.09361, NULL, 'palavras-chave'),
  -- Questão 59 · CH · Geografia · Geografia física e questões ambientais · H27
  (2021, 59, 1, NULL, 'CH', 'Geografia', 'Geografia física e questões ambientais', 27, 125885, 'No semiárido brasileiro, o sertanejo desenvolveu uma acuidade detalhada para a observação dos fenômenos, a longo dos tempos, presenciados na natureza, em especial para a previsão do tempo e do clima, utilizando  
como referência a posição dos astros, constelação e nuvens. Conforme os sertanejos, a estação vai ser chuvosa quando a primeira lua cheia de janeiro “sair vermelha, por detrás de uma barra de nuvens”, mas “se surgir prateada, é sinal de seca”

MAIA, D.; MAIA, A. C. A utilização dos ditos populares e da observação do tempo para a climatologia escolar no ensino fundamental I1. GeoTextos, n. 1, jul. 2010 (adaptado).

O texto expõe a produção de um conhecimento que se constitui pela', 'B', 3.46336, 0.36928, 0.17747, NULL, 'palavras-chave'),
  -- Questão 60 · CH · Sociologia · Cidadania, Estado e direitos · H24
  (2021, 60, 1, NULL, 'CH', 'Sociologia', 'Cidadania, Estado e direitos', 24, 111875, 'Vocês que fazem parte dessa massa  
Que passa nos projetos do futuro  
E duro tanto ter que caminhar  
E dar muito mais do que receber  
E, ô, ô, vida de gado  
Povo marcado  
E, povo feliz!

ZÉ RAMALHO. A peleja do diabo com o dono do céu.  
Rio de Janeiro: Sony, 1979 (fragmento).

Qual comportamento coletivo é criticado no trecho da letra da canção lançada em 1979?', 'B', 3.51856, 0.89984, 0.18464, NULL, 'habilidade'),
  -- Questão 61 · CH · Geografia · Espaço urbano e população · H18
  (2021, 61, 1, NULL, 'CH', 'Geografia', 'Espaço urbano e população', 18, 111789, 'Desde 2009, a área portuária carioca vem sofrendo grandes transformações realizadas no escopo da operação urbana consorciada conhecida como Porto Maravilha. Parte importante na tentativa de tomar o Rio de Janeiro um polo de serviços internacional, a “revitalização” urbana deveria deixar para trás uma paisagem geográfica que ainda recordava a cidade do início do século passado para abrir espaço, em seu lugar, à instalação de modernas torres comerciais, espaços de consumo e lazer inéditos e cerca de cem mil novos moradores, uma nova configuração socioespacial capaz de alçar a área portuária do Rio de Janeiro ao patamar dos _waterfronts_ de Baltimore, Barcelona e Buenos Aires.

LACERDA, L; WERNECK. M; RIBEIRO, N. Cortiços de hoje na cidade do amanhã. **E-metropolis**, n. 30, set; 2017.

As intervenções urbanas descritas derivam de um processo socioespacial que busca a', 'A', 1.9399, 0.2371, 0.14756, NULL, 'palavras-chave'),
  -- Questão 62 · CH · Geografia · Espaço agrário, indústria e economia · H20
  (2021, 62, 1, NULL, 'CH', 'Geografia', 'Espaço agrário, indústria e economia', 20, 89649, 'Constatou-se uma ínfima inserção da indústria brasileira nas novas tecnologias ancoradas na microeletrônica, capazes de acarretar elevação da produtividade nacional de forma sustentada. Os motores do crescimento nacional, há décadas, são os grupos relacionados a _commodities_ agroindustriais e à indústria representativa do antigo padrão fordista de produção, esta última também limitada pela baixa potencialidade futura de desencadear inovações tecnológicas capazes de proporcionar elevação sustentada da produtividade.

AREND, M. **A industrialização do Brasil antes a nova divisão internacional do trabalho.** Disponível em: www.ipea.gov.br. Acesso em: 16 jul. 2015 (adaptado).

Um efeito desse cenário para a sociedade brasileira tem sido o (a)', 'D', 2.49925, 1.72549, 0.13091, NULL, 'palavras-chave'),
  -- Questão 63 · CH · Geografia · Espaço agrário, indústria e economia · H30
  (2021, 63, 1, NULL, 'CH', 'Geografia', 'Espaço agrário, indústria e economia', 30, 111936, 'As atividades mineradores têm criado conflitos com extrativistas, quilombolas, pequenos agricultores, ribeirinhos, pescadores artesanais e povos indígenas. Em geral, estes sujeitos têm encontrado grande dificuldade de reproduzi suas dinâmicas territoriais depois da instalação da atividade mineradora , nem sempre com reconhecimento do impacto ao seu território pelo Estado e pela empresa, ficando sem qualquer tipo de compensação econômica. Em outros casos, nem a compensação econômica tem sido capaz de evitar esgarçamento das relações sociais destes grupos que sofrem com a reconstrução abrupta das suas identidades e de suas dinâmicas territoriais.

PALHETA, J. M. et al. Conflitos pelo uso do território na Amazônica mineral. **Mercator**, n. 16. 2017.

O texto apresenta uma relação entre atividade econômica e organização social marcada pelo(a)', 'B', 1.98717, 1.20976, 0.16546, NULL, 'palavras-chave'),
  -- Questão 64 · CH · História · Idade Moderna e Contemporânea · H11
  (2021, 64, 1, NULL, 'CH', 'História', 'Idade Moderna e Contemporânea', 11, 96289, 'Por maioria, nós não entendemos uma quantidade relativa maior, mas a determinação de uma estado ou de um padrão em relação ao qual tanto as quantidades maiores quanto as menores serão ditas minoritárias. Maioria supõe um estado de dominação. É nesse sentido que as mulheres, as crianças e também os animais são minoritários.

DELEUXE, G.; GUATTARI, F. **Mil platô**s. São Paulo: Editora 34, 2012 (adaptado).

No texto, a caracterização de uma minoria decorre da existência de', 'C', 2.16518, 1.84941, 0.13178, NULL, 'habilidade'),
  -- Questão 65 · CH · Sociologia · Trabalho e sociedade · H23
  (2021, 65, 1, NULL, 'CH', 'Sociologia', 'Trabalho e sociedade', 23, 118135, 'Ao mesmo tempo, graças às amplas possibilidades que tive de observar a classe média, vossa adversária, rapidamente concluí que vós tendes razão, inteira razão, em não esperar dele qualquer ajuda. Seus interesses são diametralmente opostos aos vossos, mesmo que ela procure incessantemente afirmar o contrário e vos queira persuadir que sente a maior simpatia por vossa sorte. Mas seus atos desmentem suas palavras.

ENGELS, F. **A situação da classe trabalhadora na Inglaterra.** São Paulo: Boitempo, 2010.

No texto, o autor apresenta delineamentos éticos que correspondem ao (s)', 'A', 1.60808, -0.32296, 0.09046, NULL, 'palavras-chave'),
  -- Questão 66 · CH · Sociologia · Cidadania, Estado e direitos · H12
  (2021, 66, 1, NULL, 'CH', 'Sociologia', 'Cidadania, Estado e direitos', 12, 98208, 'Houve crescimento de 74% da população brasileira encarcerada entre 2005 e 2012. As análises possibilitaram identificar o perfil da população que está nas prisões do país: homens, jovens (abaixo de 29 anos), negros, com ensino fundamental incompleto, acusados de crimes patrimoniais e, no caso dos presos adultos, condenados e cumprindo regime fechado e, majoritariamente, com penas de quatro até oito anos.

BRASIL. Mapa do encarceramento: os jovens do Brasil.  
Brasília: Presidência da República, 2015.

Nesse contexto, as políticas públicas para minimizar a problemática descrita devem privilegiar a', 'B', 2.65063, 0.47062, 0.1495, NULL, 'palavras-chave'),
  -- Questão 67 · CH · Geografia · Espaço urbano e população · H26
  (2021, 67, 1, NULL, 'CH', 'Geografia', 'Espaço urbano e população', 26, 125722, 'Nem guerras, nem revoltas. Os incêndios eram o mais frequente tormento da vida urbana no Regnum Italicum. Entre 880 e 1080, as cidades estiveram constantemente entregues ao apetite das chamas. A certa altura, a documentação parece vencer pela insistência do vocabulário, levando até o leitor mais crítico a cogitar que os medievais tinham razão ao tratar aqueles acontecimentos como castigos que antecediam o julgamento final. Como um quinto cavaleiro apocalíptico, o incêndio agia ao feitio da peste ou da fome: vagando mundo afora, retornava de tempos em tempos e expurgava justos e pecadores num tormento derradeiro, como insistiam os textos do século X. O impacto acarretado sobre as relações sociais era imediato e prolongava-se para além da destruição material. As medidas proclamadas pelas autoridades faziam mais do que reparar os danos e reconstruir a paisagem: elas convertiam a devastação em ocasião para alterar e expandir não só a topografia urbana, mas as práticas sociais até então vigentes.

RUST, L. D. Uma calamidade insaciável. Rev. Bras. Hist., n. 72, maio-ago. 2016 (adaptado).

De acordo com o texto, a catástrofe descrita impactava as sociedades medievais por proporcionar a', 'E', 2.36414, 1.17248, 0.09949, NULL, 'palavras-chave'),
  -- Questão 68 · CH · Sociologia · Tecnologia, mídia e sociedade · H22
  (2021, 68, 1, NULL, 'CH', 'Sociologia', 'Tecnologia, mídia e sociedade', 22, 111925, 'O protagonismo indígena vem optando por uma estratégia de “des-invisibilização”, valendo-se da dinâmica das novas tecnologias. Em outubro de 2012, após receberem uma liminar lhes negando o direito a permanecer em suas terras, os Guarani de Pyelito Kue divulgaram uma carta na qual se dispunham a morrer, mas não a sair de suas terras. Essse fato foi amplamente divulgado, gerando uma grande mobilização na internet, que levou milhares de pessoas a escolherem seu lado, divulgando a hashtag “#somostodosGuarani-Kaiowá” ou acrescentando o sobrenome Guarani-Kaiowá a seus nomes nos perfis das principais redes sociais.

CAPIBERIBE, A.; BONILLA, O. A ocupação do Congresso: contra o que lutam os índios? Estudos Avançados, n. 83, 2015 (adaptado).

A estratégia comunicativa adotada pelos indígenas, no contexto em pauta, teve por efeito', 'E', 2.88658, 0.55124, 0.13869, NULL, 'palavras-chave'),
  -- Questão 69 · CH · Geografia · Espaço urbano e população · H8
  (2021, 69, 1, NULL, 'CH', 'Geografia', 'Espaço urbano e população', 8, 81914, 'O governo Vargas, principalmente durante o Estado Novo (1937-1945), pretendeu construir um Estado capaz de criar uma nova sociedade. Uma dimensão-chave desse projeto tinha no território seu foco principal. Não por acaso, foram criadas então instituições encarregadas de fornecer dados confiáveis para a ação do governo, como o Conselho Nacional de Geografia, o Conselho Nacional de Cartografia, o Conselho Nacional de Estatística e o Instituto Brasileiro de Geografia e Estatística (IBGE), este de 1938.

LIPPI, L. A conquista do Oeste. Disponivel em: http://cpdoc.fgv.br.  
Acesso em: 7 nov. 2014 (adaptado).

A criação dessas instituições pelo governo Vargas representava uma estratégia política de', 'C', 1.85709, 0.94313, 0.1916, NULL, 'palavras-chave'),
  -- Questão 70 · CH · Geografia · Espaço urbano e população · H26
  (2021, 70, 1, NULL, 'CH', 'Geografia', 'Espaço urbano e população', 26, 125732, 'Foram esses cientistas Xavante que esclareceram os mistérios da germinação de cada uma das sementes. Eles tinham o conhecimento para quebrar a dormência.  
O fogo era fundamental para muitas; para outras, o caminho para despertar passava pelo sistema digestivo dos animais silvestres. “Essa planta nasce depois que fazemos a caçada com fogo, diziam eles, esta outra quando a anta caga a semente, aquela precisa ser comida pelo lobo”. Aliando os conhecimentos dos cientistas da aldeia e da cidade, essa área do Cerrado foi recuperada totalmente.

PAPPIANI, A. Tecnologias indígenas: esplendor e captura.  
Disponível m: https://outraspalavras.net.  
Acesso em: 10 out. 2019 (adaptado).

No texto, a relação socioespacial dos indígenas evidencia a importância do(a)', 'C', 3.34532, 0.29978, 0.23028, NULL, 'palavras-chave'),
  -- Questão 71 · CH · Geografia · Geografia física e questões ambientais · H30
  (2021, 71, 1, NULL, 'CH', 'Geografia', 'Geografia física e questões ambientais', 30, 96669, 'Desde os primórdios da formação da crosta terrestre até os dias de hoje, as rochas formadas vêm sendo continuamente destruídas. Os produtos resultantes da destruição das rochas são transportados pela água, vento e gelo a toda superfície terrestre, acionados pelo calor e pela gravidade. Cessada a energia transportadora, são depositados nas regiões mais baixas da crosta, podendo formar pacotes rochosos.

LEINZ, V. Geologia geral. São Paulo: Editora Nacional, 1989.

As transformações na superfície terrestre, conforme descritas no texto, compõem o seguinte processo geomorfológico:', 'A', 1.57179, 0.86617, 0.2021, NULL, 'habilidade'),
  -- Questão 72 · CH · Geografia · Espaço urbano e população · H10
  (2021, 72, 1, NULL, 'CH', 'Geografia', 'Espaço urbano e população', 10, 125907, 'A participação social no planejamento e na gestão urbanos ganhou impulso a partir do Estatuto da Cidade (Lei n. 10.257/2001), que estabeleceu condições para elaboração de planos diretores participativos, instrumentos esses indutores da expansão urbana e do ordenamento territorial que, a princípio, devem buscar representar os interesses dos diversos segmentos da sociedade.  
No entanto, é notório o limite à representação dos interesses das camadas sociais menos favorecidas nesse processo. Este rumo deve ser corrigido e deve-se continuar buscando mecanismos de inclusão dos interesses de toda a sociedade.

Caderno Objetivos de Desenvolvimento Sustentável – ODS n. 11: tornar  
as cidades e os assentamentos humanos inclusivos, seguros, resilientes  
e sustentáveis. Brasília: Ipea, 2019.

Qual media promove a participação social descrita no texto?', 'E', 2.28342, 0.77519, 0.16873, NULL, 'palavras-chave'),
  -- Questão 73 · CH · História · Brasil República · H15
  (2021, 73, 1, NULL, 'CH', 'História', 'Brasil República', 15, 88342, 'Quando Getúlio Vargas se suicidou, em agosto de 1954, o país parecia à beira do caos. Acuado por uma grave crise política, o velho líder preferiu uma bala no peito à humilhação de aceitar uma nova deposição, como a que sofrera em outubro de 1945. Entretanto, ao contrário do que imaginavam os inimigos, ao ruído do estampido não se seguiu o silêncio que cerca a derrota.

REIS FILHO, D. A. O Estado à sombra de Vargas.  
Revista Nossa História, n. 7, maio 2004.

O evento analisado no texto teve como repercussão imediata na politica nacional a', 'A', 1.63154, 1.32755, 0.10703, NULL, 'palavras-chave'),
  -- Questão 74 · CH · História · Brasil Colônia · H2
  (2021, 74, 1, NULL, 'CH', 'História', 'Brasil Colônia', 2, 112114, 'Eu, Dom João, pela graça de Deus, faço saber a V. Mercê que me aprouve banir para essa cidade vários ciganos – homens, mulheres e crianças –  
devido ao seu escandaloso procedimento neste reino. Tiveram ordem de seguir em diversos navios destinados a esse porto, e, tendo eu proibido, por lei recente, o uso da sua língua habitual, ordeno a V. Mercê que cumpra essa lei sob ameaça de penalidades, não permitindo que ensinem dita língua a seus filhos, de maneira que daqui por diante o seu uso desapareça.

TEIXEIRA, R. C. História dos ciganos no Brasil.  
Recife: Núcleo de Estudos Ciganos, 2008.

A ordem emanada da Coroa portuguesa para sua colônia americana, em 1718, apresentava um tratamento da identidade cultural pautado em', 'B', 2.47232, 1.18879, 0.1676, NULL, 'palavras-chave'),
  -- Questão 75 · CH · História · Brasil Colônia · H27
  (2021, 75, 1, NULL, 'CH', 'História', 'Brasil Colônia', 27, 111880, 'De um lado, ancorados pela prática médica europeia, por outro, pela terapêutica indígena, com seu amplo uso da flora nativa, os jesuítas foram os reais iniciadores do exercício de uma medicina híbrida que se tornou marca do Brasil colonial. Alguns religiosos vinham de Portugal já versados nas artes de curar, mas a maioria aprendeu na prática diária as funções que deveriam ser atribuídas a um físico, cirurgião, barbeiro ou boticário.

Gurgel, C. **Doenças e curas**: o Brasil nos primeiros séculos.  
São Paulo: Contexto, 2010 (adaptado).

Conforme o texto, o que caracteriza a construção da prática medicinal descrita é a', 'E', 2.52898, 1.12459, 0.15048, NULL, 'palavras-chave'),
  -- Questão 76 · CH · História · Antiguidade e Idade Média · H23
  (2021, 76, 1, NULL, 'CH', 'História', 'Antiguidade e Idade Média', 23, 95822, 'Desde o século XII que a cristandade ocidental era agitada pelo desafio lançado pela cultura profana – a dos romances de cavalaria, mas também a cultura folclórica dos camponeses e igualmente a dos citadinos, de caráter mais jurídicos – à cultura eclesiástica, cujo veículo era o latim. Francisco de Assis veio alterar a situação, propondo aos seus ouvintes uma mensagem acessível a todos e, simultaneamente, enobrecendo a língua vulgar através do seu uso na religião

VAUCHEZ, A. **A espiritualidade da Idade Média Ocidental, séc. VIII-XIII.**

Lisboa: Estampa, 1995.

O comportamento desse religioso demonstra uma preocupação com as características assumidas pela Igreja e com as desigualdades sociais compartilhada no seu tempo pelos(as)', 'B', 0.86436, 3.26888, 0.11203, NULL, 'palavras-chave'),
  -- Questão 77 · CH · Sociologia · Tecnologia, mídia e sociedade · H4
  (2021, 77, 1, NULL, 'CH', 'Sociologia', 'Tecnologia, mídia e sociedade', 4, 125716, '**Por que o Brasil continuou um só enquanto a América espanhola se dividiu em vários países?** 

Para o historiados brasileiro José Murilo de Carvalho, no Brasil, parte da sociedade era muito mais coesa ideologicamente do que a espanhola. Carvalho argumenta que isso se deveu à tradição burocrática portuguesa. “Portugal nunca permitiu a criação de universidade em sua colônia”. Por outro lado, na América espanhola, entre 1772 e 1872, 150 mil estudantes se formaram em universidades locais. Para o historiador mexicano Alfredo Ávila Rueda, as universidade na América espanhola eram, em sua maioria, reacionárias. Nesse sentido, o historiados mexicano diz acreditar que a livre circulação de impressos (jornais, livros e panfletos) na América espanhola, que não era permitida na América portuguesa (a proibição só foi revertida em 1808), teve função muito mais importante na construção de regionalismos do que propriamente as universidades.

BARRUCHO, L. Disponível em: wwww.bbc.com. Acesso em: 8 set. 2019 (adaptado).

Os pontos de vista dos historiadores referidos no texto são divergentes em relação ao', 'A', 2.56315, 0.92494, 0.16284, NULL, 'palavras-chave'),
  -- Questão 78 · CH · História · Idade Moderna e Contemporânea · H14
  (2021, 78, 1, NULL, 'CH', 'História', 'Idade Moderna e Contemporânea', 14, 118129, '**TEXTO I** 

Macaulay enfatizou o glorioso acontecimento representado pela luta do Parlamento contra Carlos I em prol da liberdade política e religiosa do povo inglês; significou o primeiro confronto entre a liberdade e a tirania real, primeiro combate em favor do Iluminismo e do Liberalismo.

ARRUDA, J. J. A. Perspectiva da Revolução Inglesa. **Rev. Bras. Hist.** n. 7, 1984 (adaptado)

**TEXTO II** 

A Revolução Inglesa, como todas as revoluções, foi causada pela ruptura da velha sociedade, e não pelos desejos da velha burguesia. Na década de 1640, camponeses se revoltaram contra os cercamentos, tecelões contra a miséria resultante da depressão e os crentes contra o Anticristo a fim de instalar o reino de Cristo na Terra.

HILL. C. Uma revolução burguesa? **Rev. Bras. Hist.** n. 7. 1984 (adaptado)

A concepção de Revolução Inglesa apresentada no Texto II diferencia-se da do Texto I ao destacar a existência de', 'A', 3.22966, 0.96248, 0.14036, NULL, 'palavras-chave'),
  -- Questão 79 · CH · Geografia · Espaço agrário, indústria e economia · H17
  (2021, 79, 1, NULL, 'CH', 'Geografia', 'Espaço agrário, indústria e economia', 17, 118012, 'As grandes empresas seriam, certamente, representação de um exercício de poder, ante o grau de autonomia de ação de que dispõem. O que se pretende salientar é a ideia de enclave: plantas industriais que estabelecem relações escassas com o entorno, mas exercem grande influência na economia extralocal.

DAVIDOVICH. F. Estado do Rio de Janeiro: o urbano metropolitano. Hipóteses e questões. **GeoUERJ**, n.21, 2010.

Que tipo de ação tomada por empresas reflete a forma de territorialização da produção industrial apresentada no texto?', 'E', 1.52448, 2.04577, 0.21371, NULL, 'palavras-chave'),
  -- Questão 80 · CH · Geografia · Geografia física e questões ambientais · H9
  (2021, 80, 1, NULL, 'CH', 'Geografia', 'Geografia física e questões ambientais', 9, 88561, 'Numa sociedade em transição, a marcha da mudança, em diferentes graus, está impressa em todos os aspectos da ordem social, especialmente no jogo político, que nessas sociedades sempre apresenta padrões característicos de ambivalência, cujas raízes sociais se encontram na coexistência de dois padrões de estrutura social: o padrão tradicional, em declínio, e o novo, emergente, em expansão. Em tais situações, é possível encontrar, simultaneamente, apoio para uma orientação política ou para outra que seja exatamente o oposto. O padrão ambivalente do processo político, nas sociedades em desenvolvimento, é o que explica um dos seus trações mais salientes, e que consiste na tendência ao adiamento das grandes decisões. Resulta dai que a inércia política ou a convulsão política pode se suceder uma à outra em períodos surpreendentemente curtos.

PINTO, L, A. C. **Sociologia e desenvolvimento.** Rio de Janeiro: Civilização Brasileira. 1975 (adaptado).

De acordo com a perspectiva apresentada, central no pensamento social brasileiro dos anos 1950 e 1960, o desenvolvimento do país foi marcado por', 'C', 1.78332, 2.10818, 0.177, NULL, 'palavras-chave'),
  -- Questão 81 · CH · Sociologia · Trabalho e sociedade · H25
  (2021, 81, 1, NULL, 'CH', 'Sociologia', 'Trabalho e sociedade', 25, 95563, '**Manifesto dos Pioneiros da Educação Nova – 1932**

A Educação Nova, alargando a sua finalidade para além dos limites das classes, assume, com uma feição mais humana, a sua verdadeira função social, preparando-se para formar “a hierarquia democrática” pela “hierarquia das capacidades”, recrutadas em todos os grupos sociais, a que se abrem as mesmas oportunidades de educação. Ela tem, por objeto, organizar e desenvolver os meios de ação durável com o fim de “dirigir os desenvolvimentos natural e integral do ser humano em cada uma das etapas de seu crescimento”, de acordo com uma certa concepção do mundo.

Disponível em: www.histedbr.fe.unicamp.br. Acesso em: 7 out. 2015.

Os autores do manifesto citado procuravam contrapor-se ao caráter oligárquico da sociedade brasileira. Nesse sentido, o trecho propõe uma relação necessária entre', 'B', 1.50299, 0.57725, 0.18681, NULL, 'palavras-chave'),
  -- Questão 82 · CH · Filosofia · Filosofia antiga e medieval · H1
  (2021, 82, 1, NULL, 'CH', 'Filosofia', 'Filosofia antiga e medieval', 1, 86998, 'Sócrates: “Quem não sabe o que uma coisa é, como poderia saber de que tipo de coisa ela é? Ou te parece ser possível alguém que não conhece absolutamente quem é Mênon, esse alguém saber se ele é belo, se é rico e ainda se é nobre? Parece-te ser isso possível? Assim, Mênon, que coisa afirmas ser a virtude?”.

PLATÃO. Mênon. Rio de Janeiro: PUC-RIO; São Paulo: Loyola, 2001 (adaptado).

A atitude apresentada na interlocução do filósofo com Mênon é um exemplo da utilização do(a)', 'B', 1.8994, 0.84844, 0.2609, NULL, 'palavras-chave'),
  -- Questão 83 · CH · História · Povos indígenas, africanos e diversidade cultural · H5
  (2021, 83, 1, NULL, 'CH', 'História', 'Povos indígenas, africanos e diversidade cultural', 5, 118059, 'No seio de diversos povos africanos, nomeadamente no antigo Reino do Congo, existem testemunhos gráficos de que a escrita tomava várias formas. Exemplo disso são as tampas de panela esculpidas em baixo-relevo do povo Woyo (região de Cabinda), com cenas e provérbios do cotidianos, desenhos na terra ou areia, imagens gravadas ou inscritas nos bastões de chefe ou em pedras sagradas , mas, sobretudo, movimentos do corpo humano inscritos num gestual familiar. Entre Woyo existia o costume de os pais oferecerem aos filhos testos ou tampas de panelas entalhados, transmitindo uma espécie de recado, com signos codificados que traduziam orientações para conseguir uma boa relação conjugal, ter sensatez na escolha do cônjuge e estar alerta para as dificuldades do casamento.

RODRIGUES, M. R. A. M; TAVARES, A. C. P; Singularidades museológicas de uma tábua com esculturas em diálogo: do alambamento ao casamento em Cabinda (Angola). **Anais do Museu Paulista**, n.2, maio-ago. 2017 (adaptado).

Para o povo Woyo, os artefatos culturais mencionados no texto cumprem a função de uma', 'A', 3.04986, 0.83936, 0.23466, NULL, 'palavras-chave'),
  -- Questão 84 · CH · História · Povos indígenas, africanos e diversidade cultural · H5
  (2021, 84, 1, NULL, 'CH', 'História', 'Povos indígenas, africanos e diversidade cultural', 5, 111846, 'O torém dependia de organização familiar, sendo brincado por pessoas com vínculos de parentesco e afinidade que viviam no local. Era visto como uma brincadeira, um entretenimento feito para os próprios participantes e seus conhecidos. O tempo do caju era o pretexto para sua realização, sendo chamadas várias pessoas da região a fim de tomar mocororó, bebida fermentada do caju.

VALLE, C. G. O. Torém/Toré: tradições e invenção no quadro de multiplicidade  
étnica do Ceará contemporâneo. In: GRUNEWALD, R. A. (Org.). Toré: regime  
encantado dos índios do Nordeste. Recife: Fundaj-Massangana, 2005.

O ritual mencionado no texto atribui à manifestação cultural de grupos indígenas do Nordeste brasileiro a função de', 'B', 3.22135, 1.15587, 0.18835, NULL, 'palavras-chave'),
  -- Questão 85 · CH · História · Brasil Império · H1
  (2021, 85, 1, NULL, 'CH', 'História', 'Brasil Império', 1, 88365, '![](/midia/enem/2021/q085/c53f5bbe-8ad7-418f-aaf9-93f3234d36d5.webp)

No anúncio publicado na segunda metade do século XIX, qual a estratégia de resistência escrava apresentada?', 'A', 1.29208, 1.81119, 0.20192, NULL, 'palavras-chave'),
  -- Questão 86 · CH · Filosofia · Filosofia moderna e contemporânea · H1
  (2021, 86, 1, NULL, 'CH', 'Filosofia', 'Filosofia moderna e contemporânea', 1, 112129, 'A filosofia é como uma árvore, cujas raízes são a metafísica; o tronco, a física, e os ramos que saem do tronco são todas as outras ciências, que se reduzem a três principais: a medicina, a mecânica e a moral,  
entendendo por moral a mais elevada e a mais perfeita porque pressupõe um saber integral das outras ciências, e é o último grau da sabedoria.

DESCARTES, R. Princípios da filosofia. Lisboa: Edições 70, 1997 (adaptado).

Essa construção alegórica de Descartes, acerca da condição epistemológica da filosofia, tem como
 objetivo', 'A', 1.22, 0.04233, 0.19344, NULL, 'palavras-chave'),
  -- Questão 87 · CH · Filosofia · Filosofia moderna e contemporânea · H3
  (2021, 87, 1, NULL, 'CH', 'Filosofia', 'Filosofia moderna e contemporânea', 3, 96415, 'Minha fórmula para o que há de grande no individuo é amor fati: nada desejar além daquilo que é, nem diante de si, nem atrás de si, nem nos séculos dos séculos. Não se contentar em suportar o inelutável, e ainda menos dissimula-lo, mas amá-lo.

NIETZSCHE apud FERRY, L. Aprender a viver: filosofia para os novos tempos.  
Rio de Janeiro: Objetiva, 2010 (adaptado).

Essa fórmula indicada por Nietzsche consiste em uma crítica à tradição cristã que', 'E', 2.49173, 1.57817, 0.16145, NULL, 'palavras-chave'),
  -- Questão 88 · CH · História · Antiguidade e Idade Média · H11
  (2021, 88, 1, NULL, 'CH', 'História', 'Antiguidade e Idade Média', 11, 96369, 'É preciso usar de violência e rebater varonilmente os apetites dos sentidos sem atender ao que a carne quer ou não quer, mas trabalhando por sujeitá-la ao espírito, ainda que se revolte. Cumpre castigá-la e curvá-la à sujeição, a tal ponto que esteja disposta para tudo, sabendo  
contentar-se com pouco e deleitar-se com a simplicidade, sem resmungar por qualquer incômodo.

KEMPIS, T. Imitação de Cristo. Petrópolis: Vozes, 2015

Qual característica do ascetismo medieval é destacada no texto?', 'E', 2.56529, 1.19286, 0.16157, NULL, 'palavras-chave'),
  -- Questão 89 · CH · Geografia · Geopolítica e cartografia · H6
  (2021, 89, 1, NULL, 'CH', 'Geografia', 'Geopolítica e cartografia', 6, 33940, '![](/midia/enem/2021/q089/e99742b0-7668-451c-8ee6-7f98be4183a4.webp)

Considerando as informações apresentadas, o prédio do Congresso Nacional, em Brasília, no dia 21 de junho, às 12 horas, projetará sua sombra para a direção', 'B', 2.20524, 2.56419, 0.13887, NULL, 'habilidade'),
  -- Questão 90 · CH · Geografia · Geografia física e questões ambientais · H4
  (2021, 90, 1, NULL, 'CH', 'Geografia', 'Geografia física e questões ambientais', 4, 125656, 'EIGENHEER, E. M. **Lixo:** a limpeza urbana através dos tempos. Porto Alegre: Gráfica Palloti, 2009.

**Texto II**  
A repugnante tarefa de carregar lixo e os dejetos da casa para as praças e praias era geralmente destinada ao único escravo da família ou ao de menor status ou valor. Todas as noites, depois das dez horas, os escravos conhecidos popularmente como “tigres” levavam tubos ou barris de excremento e lixo sobre a cabeça pelas ruas do Rio.

KARACH, M. C. **A vida dos escravos no Rio de Janeiro, 1808-1850.** Rio de Janeiro: Cia. das letras, 2000.

A ação representada na imagem e descrita no texto evidencia uma prática do cotidiano nas cidades no Brasil nos séculos XVIII e XIX caracterizada pela', 'B', 2.13734, 0.664, 0.25431, NULL, 'palavras-chave'),
  -- Questão 91 · CN · Química · Soluções, ácidos, bases e sais · H12
  (2021, 91, 2, NULL, 'CN', 'Química', 'Soluções, ácidos, bases e sais', 12, 117867, 'No cultivo por hidroponia, são utilizados soluções nutritivas contendo macronutrientes e micronutrientes essenciais. Além dos nutrientes, o pH é um parâmetro de extrema importância, uma vez que ele afeta a preparação da solução nutritiva e a absorção dos nutrientes pelas plantas. Para o cultivo de alface, valores de pH entre 5,5 e 6,5 são ideais para o seu desenvolvimento. As correções de pH são feitas pela adição de compostos ácidos ou básicos, mas não devem introduzir elementos nocivos às plantas. Na tabela, são apresentados alguns dados da composição da solução nutritiva de referência para esse cultivo. Também é apresentada a composição de uma solução preparada por um produtor de cultivo hidropônico.

![](/midia/enem/2021/q091/1dc57326-df5b-4852-aedc-5839a54129ec.webp)

LENZI, E; FAVERO, L. O. B; LUCHESE, E. B. **Introdução à química da água:** ciência, vida e sobrevivência. Rio de Janeiro: LTC, 2012 (adaptado).

Para correção do pH da solução nutritiva preparada, esse produtor pode empregar uma solução de', 'E', 2.57831, 1.34841, 0.19923, NULL, 'palavras-chave'),
  -- Questão 92 · CN · Física · Ondas, óptica e radiação · H1
  (2021, 92, 2, NULL, 'CN', 'Física', 'Ondas, óptica e radiação', 1, 63095, 'O sino dos ventos é composto por várias barras metálicas de mesmo material e espessura, mas de comprimentos diferentes, conforme a figura.

![](/midia/enem/2021/q092/5bb60323-94e3-4bc4-bd57-90725682dd94.webp)

Considere f1 e v1, respectivamente, como a frequência fundamental e a velocidade de propagação do som emitido pela barra de menor comprimento, e f2 e v2 são essas mesmas grandezas para o som emitido pela barra de maior comprimento.

As relações entre as frequências fundamentais e entre as velocidades de propagação são, respectivamente,', 'D', 3.01758, 1.65693, 0.15293, NULL, 'palavras-chave'),
  -- Questão 93 · CN · Biologia · Evolução · H28
  (2021, 93, 2, NULL, 'CN', 'Biologia', 'Evolução', 28, 68355, 'O polvo mimético apresenta padrões cromáticos e comportamentos muito curiosos. Frequentemente, muda a orientação de seus tentáculos, assemelhando-se a alguns animais. As imagens 1, 3, e 5 apresentam polvos mimetizando, respectivamente, um peixe-linguado (2), um peixe-leão (4) e uma serpente-marinha (6).

![](/midia/enem/2021/q093/63fd588f-0f17-4c2b-b0cb-ed3acf8b7f70.webp)

NORMAN, M. D.; FINN, J.; TREGENZA, T. Dynamic mimicry in an Indo-Malayan octopus. In: Proceedings of the Royal Society B: Biological Sciences, n. 268, out. 2021.

Disponível em: www.researchgate.net. Acesso em: 15 mar. 2014 (adaptado).

Do ponto de vista evolutivo, a capacidade apresentada se estabeleceu porque os polvos', 'E', 1.89221, 0.64628, 0.16333, NULL, 'palavras-chave'),
  -- Questão 94 · CN · Física · Mecânica: movimento e forças · H20
  (2021, 94, 2, NULL, 'CN', 'Física', 'Mecânica: movimento e forças', 20, 85781, 'A figura foi extraída de um antigo jogo de computadores, chamado _Bang! Bang!_

![](/midia/enem/2021/q094/5a37495e-68a2-43fb-ac41-13a2fcc55e79.webp)

No jogo, dois competidores controlam os canhões  **A**  e  **B**  , disparando balas alternadamente com o objetivo de atingir o canhão do adversário; para isso, atribuem valores estimados para o módulo de velocidade inicial de disparo ![](/midia/enem/2021/q094/435840f2-c28e-427b-82f4-c210044547ee.webp)   e para o ângulo de disparo ![](/midia/enem/2021/q094/708a0541-6e2f-4256-ab6e-24d3b0a9a668.webp).

Em determinado momento de uma partida, o competidor  **B**  deve disparar; ele sabe que a bala disparada anteriormente, = 53 °, Passou tangenciando o Ponto  **P**  .

No jogo,  ![](/midia/enem/2021/q094/c86c266a-40df-44d7-bc37-00fb42361fd1.webp) é igual a 10 m / s 2. Considere sen 53 ° = 0,8, cos 53 ° = 0,6 e desprezível a ação de dissipativas.

Disponível em:  [http://mebdownloads.butzke.net.br](http://mebdownloads.butzke.net.br/) . Acesso em: 18 abr. 2015 (adaptado).

Com base nas distâncias dadas e mantendo o último ângulo de disparo, qual deveria ser, aproximadamente, o menor valor de   ![](/midia/enem/2021/q094/0fea5329-7b51-4107-b32c-9e80dbb06407.webp) que permitiria ao disparo pelo canhão  **B**  atingir o canhão  **A?**

Com base nas distâncias dadas e mantendo o último ângulo de disparo, qual deveria ser, aproximadamente, o menor valor de que permitiria ao disparo pelo canhão  B  atingir o canhão  A?', 'C', 0.77238, 3.24395, 0.19069, NULL, 'palavras-chave'),
  -- Questão 95 · CN · Química · Química ambiental e energia · H27
  (2021, 95, 2, NULL, 'CN', 'Química', 'Química ambiental e energia', 27, 117843, 'Os pesticidas organoclorados foram amplamente empregados na agricultura, contudo, em razão das suas elevadas toxicidades e persistências no meio ambiente, eles foram banidos. Considere a aplicação de 500 g de um pesticida organoclorado em uma cultura e que, em certas condições, o tempo de meia-vida do pesticida no solo seja de 5 anos.

A massa do pesticida no decorrer de 35 anos será mais próxima de', 'A', 4.13911, 0.76309, 0.13487, NULL, 'habilidade'),
  -- Questão 96 · CN · Biologia · Citologia e bioquímica · H15
  (2021, 96, 2, NULL, 'CN', 'Biologia', 'Citologia e bioquímica', 15, 63600, 'A sequência de nucleotídeos do RNA mensageiro presentes em um gene de um fungo, constituída de sete códons, está escrita a seguir

![](/midia/enem/2021/q096/5b6529ba-c1eb-4122-b4de-a281d26d7c5c.webp)

Pesquisadores submeteram a sequência a mutações independentes. Sabe-se que os códons UAG e UAA são terminais, ou seja, indicam a interrupção da tradução.

Qual mutação produzirá a menor proteína?', 'B', 2.78598, 1.12828, 0.24608, NULL, 'palavras-chave'),
  -- Questão 97 · CN · Química · Química orgânica · H19
  (2021, 97, 2, NULL, 'CN', 'Química', 'Química orgânica', 19, 12401, 'A simples atitude de não jogar direto no lixo ou no ralo da pia o óleo de cozinha usado pode contribuir para a redução da poluição ambiental. Mas o que fazer com o óleo vegetal que não será mais usado? Não existe um modelo ideal de descarte, mas uma alternativa simples tem sido reaproveitá-lo para fazer sabão. Para isso, são necessários, além do próprio óleo, água e soda cáustica.

LOBO, I. **Sabão feito com óleo de cozinha**. Disponível em: http://pga.pgr.mpf.gov.br. Acesso em: 29 fev. 2012 (adaptado).

Com base no texto, a reação química que permite o reaproveitamento do óleo vegetal é denominada', 'E', 1.83234, 0.97623, 0.19551, NULL, 'palavras-chave'),
  -- Questão 98 · CN · Biologia · Fisiologia humana e animal · H14
  (2021, 98, 2, NULL, 'CN', 'Biologia', 'Fisiologia humana e animal', 14, 111498, 'Durante o desenvolvimento embrionário humano ocorre uma comunicação entre os átrios direito e esquerdo através do forame oval (ou forame de Botal). Essa comunicação não causa prejuízos à circulação do bebê em formação, exceto se ela perdurar após o nascimento.

Os prejuízos no período embrionário são evitados porque a circulação fetal se assemelha à dos (as)', 'D', 0.7292, 3.81485, 0.10881, NULL, 'palavras-chave'),
  -- Questão 99 · CN · Biologia · Ecologia e meio ambiente · H9
  (2021, 99, 2, NULL, 'CN', 'Biologia', 'Ecologia e meio ambiente', 9, 126594, 'Na cidade de São Paulo, as ilhas de calor são responsáveis pela alteração da direção do fluxo da brisa marítima que deveria atingir a região de mananciais. Mas, ao cruzar a ilha de calor, a brisa marítima agora encontra um fluxo de ar vertical, que transfere para ela energia térmica absorvidas das superfícies quentes da cidade, deslocando-a para altas altitudes. Dessa maneira, há condensação e chuvas fortes no centro da cidade, em vez de na região de mananciais. A imagem apresenta os três subsistemas que trocam energia nesse fenômeno.

No processo de fortes chuvas no centro da cidade de São Paulo,  há dois mecanismos dominantes de transferência de calor: entre o Sol e ilha de calor, e entre a ilha de calor e a brisa marítima.

VIVEIROS, M. **Ilhas de calor afastam chuvas de represas.**

Disponível em: www2.feis.unesp.br. Acesso em: 3 de dez. 2019 (adaptado).

![](/midia/enem/2021/q099/0fa56a37-800a-48a2-9fea-f9447e6455eb.webp)

Esses mecanismos são, respectivamente,', 'A', 2.7664, 0.51395, 0.30712, NULL, 'habilidade'),
  -- Questão 100 · CN · Física · Mecânica: movimento e forças · H3
  (2021, 100, 2, NULL, 'CN', 'Física', 'Mecânica: movimento e forças', 3, 117898, 'No seu estudo sobre a queda dos corpos, Aristóteles afirmava que se abandonarmos corpos leves e pesados de uma mesma altura, o mais pesado chegaria mais rápido ao solo. Essa ideia está apoiada em algo que é difícil de refutar, a observação direta da realidade baseada no senso comum.

Após, uma aula de física, dois colegas estavam discutindo sobre a queda dos corpos, e um tentava convencer o outro de que tinha razão:

Colega A: “O corpo mais pesado cai mais rápido que um menos pesado, quando largado de uma mesma altura. Eu provo, largando uma pedra e uma rolha. A pedra chega antes. Pronto! Tá provado!”.

Colega B: “Eu não acho! Peguei uma folha de papel esticado e deixei cair. Quando amassei, ela caiu mais rápido. Como isso é possível? Se era a mesma folha de papel, deveria cair do mesmo jeito. Tem que ter outra explicação!”.

HÜLSENDEGER, M. Uma análise das concepções dos alunos sobre a queda dos corpos. Caderno Brasileiro de Ensino de Física, n. 3, dez. 2004 (adaptado).

O aspecto físico comum que explica a diferença de comportamento dos corpos em queda nessa discussão é o(a)', 'B', 2.68999, 0.6514, 0.15907, NULL, 'palavras-chave'),
  -- Questão 101 · CN · Química · Química orgânica · H25
  (2021, 101, 2, NULL, 'CN', 'Química', 'Química orgânica', 25, 48911, 'A obtenção de etanol utilizando a cana-de-açúcar envolve a fermentação dos monossacarídeos formadores da sacarose contida no melaço. Um desses formadores é a glicose (C6H12O6), cuja fermentação produz cerca de 50 g de etanol a partir de 100 g de glicose, conforme a equação química descrita.

![](/midia/enem/2021/q101/0fe7f1b0-85ec-430e-b869-2956e9707dba.webp)

Em uma condição específica de fermentação, obtém-se 80% de conversão em etanol que, após sua purificação, apresenta densidade igual a 0,80 g/mL. O melaço utilizado apresentou 50 kg de monossacarídeos na forma de glicose.

O volume de etanol, em litro, obtido nesse processo é mais próximo de', 'C', 1.98857, 1.61387, 0.29096, NULL, 'palavras-chave'),
  -- Questão 102 · CN · Física · Eletricidade e magnetismo · H5
  (2021, 102, 2, NULL, 'CN', 'Física', 'Eletricidade e magnetismo', 5, 62293, 'É possível ligar aparelhos elétricos de baixa corrente utilizando materiais comuns de laboratório no lugar das tradicionais pilhas. A ilustração apresenta uma montagem que faz funcionar um cronômetro digital.

![](/midia/enem/2021/q102/17f47198-3b4c-42ca-bedf-c8b41c41b0d6.webp)

Utilizando a representação de projetos elétricos, o circuito equivalente a esse sistema é', 'B', 3.00296, 1.17427, 0.16918, NULL, 'palavras-chave'),
  -- Questão 103 · CN · Química · Soluções, ácidos, bases e sais · H7
  (2021, 103, 2, NULL, 'CN', 'Química', 'Soluções, ácidos, bases e sais', 7, 88260, 'Um técnico analisou um lote de analgésicos que supostamente estava fora das especificações. A composição prevista era 100mg de ácido acetilsalicílico por comprimido (princípio ativo, cuja estrutura está apresentada na figura), além do amido e da celulosa (componentes inertes). O técnico realizou os seguintes testes:

1) obtenção da massa do comprimido;  
2) medição da densidade do comprimido;  
3) verificação do pH com papel indicador;  
4) determinação da temperatura de fusão do comprimido;  
5) titulação com solução aquosa de NaOH.

Após a realização dos testes, o lote do medicamento foi reprovado porque a quantidade de ácido acetilsalicílico por comprimido foi de apenas 40% da esperada.

![](/midia/enem/2021/q103/6edd1246-645b-4642-8af9-1a528c701dfc.webp)

O teste permitiu reprovar o lote de analgésicos foi o de número', 'E', 2.12286, 1.66345, 0.22982, NULL, 'palavras-chave'),
  -- Questão 104 · CN · Biologia · Botânica e diversidade dos seres vivos · H10
  (2021, 104, 2, NULL, 'CN', 'Biologia', 'Botânica e diversidade dos seres vivos', 10, 117795, 'O rompimento da barragem de rejeitos de mineração no município mineiro de Mariana e o derramamento de produtos tóxicos nas águas do Rio Doce, ocorridos em 2015, ainda têm consequências para os organismos que habitam o Parque Nacional Marinho de Abrolhos, localizado a mais de 1 000 quilômetros de distância. Esse desastre ambiental afetou o fitoplâncton, as esponjas, as algas macroscópicas, os peixes herbívoros e os golfinhos.

FRAINER, G.; SICILIANO, S.; TAVARES, D. C. Fransciscana calls for help: \[…\]. **International Whaling Commission, Conference Paper**, jun. 2016 (adaptado)

Concentrações mais elevadas dos compostos citados são encontradas em', 'B', 3.24877, 1.21839, 0.09433, NULL, 'palavras-chave'),
  -- Questão 105 · CN · Física · Eletricidade e magnetismo · H20
  (2021, 105, 2, NULL, 'CN', 'Física', 'Eletricidade e magnetismo', 20, 59907, 'Duas esferas carregadas com cargas iguais em módulo e sinais contrários estão ligadas por uma haste rígida isolante na forma de haltere. O sistema se movimenta sob ação da gravidade numa região que tem um campo magnético horizontal uniforme  ![](/midia/enem/2021/q105/81f45a24-eda2-40b3-8e46-768ee75a8807.webp), da esquerda para a direita. A imagem apresenta o sistema visto de cima para baixo, no mesmo sentido da aceleração da gravidade ![](/midia/enem/2021/q105/57f95cd7-65b6-4b83-8f6d-f86599749ee5.webp) que atua na região.

![](/midia/enem/2021/q105/6e9bf09f-092e-49cf-b2f9-2885d0f29c26.webp)

Visto de cima, o diagrama esquemático das forças magnéticas que atuam no sistema, no momento inicial em que as cargas penetram na região de campo magnético, está representado em', 'A', 2.3659, 2.02542, 0.14126, NULL, 'palavras-chave'),
  -- Questão 106 · CN · Física · Ondas, óptica e radiação · H22
  (2021, 106, 2, NULL, 'CN', 'Física', 'Ondas, óptica e radiação', 22, 117891, 'A icterícia, popularmente conhecida por amarelão, é uma patologia frequente em recém-nascidos. Um bebê com icterícia não consegue metabolizar e excretar de forma eficiente a bilirrubina. Com isso, o acúmulo dessa substância deixa-o com a pele amarelada. A fototerapia é um tratamento de icterícia neonatal, que consiste na irradiação de luz no bebê. Na presença de luz, a bilirrubina é convertida no seu isômero lumirrubina que, por ser mais solúvel em água, é excretada pela bile ou pela urina. A imagem ilustra o que ocorre nesse tratamento.

MOREIRA, M. et. al. O recém-nascido de alto risco: teoria e prática do cuidar \[on-line\]. Rio de Janeiro: Fiocruz, 2004 (adaptado).

![](/midia/enem/2021/q106/71d07d1a-9ecf-401c-bd00-2dae5366c8f8.webp)

Na fototerapia, a luz provoca a conversão de bilirrubina no seu isômero', 'C', 0.81733, 2.29106, 0.15388, NULL, 'palavras-chave'),
  -- Questão 107 · CN · Física · Energia, trabalho e potência · H6
  (2021, 107, 2, NULL, 'CN', 'Física', 'Energia, trabalho e potência', 6, 60284, 'Analisando a ficha técnica de um automóvel popular, verificam-se algumas características em relação ao seu desempenho. Considerando o mesmo automóvel em duas versões, uma delas funcionando a álcool e outra, a gasolina, tem-se os dados apresentados no quadro, em relação ao desempenho de cada motor.

Considerando desprezível a resistência do ar, qual versão apresenta a maior potência?', 'C', 1.89764, 1.77374, 0.22707, NULL, 'palavras-chave'),
  -- Questão 108 · CN · Física · Gravitação e astronomia · H3
  (2021, 108, 2, NULL, 'CN', 'Física', 'Gravitação e astronomia', 3, 98108, '**TEXTO I**

No cordel intitulado Senhor dos Anéis, de autoria de Gonçalo Ferreira da Silva, lê-se a sextilha:

A distância em relação  
Ao nosso planeta amado  
Pouco menos que a do Sol  
Ele está distanciado  
E menos denso que a água  
Quando no normal estado

MEDEIROS, A.; AGRA, J. T. M., A astronomia na literatura de cordel,

**Física na Escola,** n. 1, abr. 2010 (fragmento)

**TEXTO II**

Distâncias médias dos planetas ao Sol e suas densidades médias

**Características dos planetas.** Disponível em: www.astronoo.com.

Acesso em: 8 de nov. 2019 (adaptado)

Considerando os versos de sextilha e as informações da tabela, a qual planeta o cordel faz referência?', 'D', 2.76968, 0.71695, 0.24269, NULL, 'palavras-chave'),
  -- Questão 109 · CN · Química · Modelos atômicos e tabela periódica · H17
  (2021, 109, 2, NULL, 'CN', 'Química', 'Modelos atômicos e tabela periódica', 17, 89864, 'Cientistas da Universidade de New South Wales, na Austrália, demonstraram em 2012 que a Lei de Ohm é válida mesmo para fios finíssimos, cuja área da seção reta compreende alguns poucos átomos. A tabela apresenta as áreas e comprimentos de alguns dos fios construídos (respectivamente com as mesmas unidades de medida). Considere que a resistividade mantém-se constante para todas as geometrias (uma aproximação confirmada pelo estudo).

![](/midia/enem/2021/q109/0ab7fc90-d04f-4f68-b31e-61c943c94208.webp)

WEBER, S. B. et al. Ohm1s Law Survivers to the atomice sacle.

**Science**, n. 335, jan. 2012 (adaptado)

As resistências elétricas dos fios, em ordem crescente, são', 'C', 2.59028, 1.66716, 0.26726, NULL, 'palavras-chave'),
  -- Questão 110 · CN · Química · Química ambiental e energia · H9
  (2021, 110, 2, NULL, 'CN', 'Química', 'Química ambiental e energia', 9, 111623, 'Organismos autótrofos e heterótrofos realizam processos complementares que associam os ciclos do carbono e do oxigênio. O carbono fixado pela energia luminosa ou a partir de compostos inorgânicos é eventualmente degradado pelos organismos, resultando em fontes de carbono como metano ou gás carbônico. Ainda, outros compostos orgânicos são catabolizados pelos seres, com menor rendimento energético, produzindo compostos secundários (subprodutos) que podem funcionar como combustíveis ambientais.

O processo metabólico associado à expressão combustíveis ambientais é a', 'B', 2.5914, 1.40589, 0.13998, NULL, 'palavras-chave'),
  -- Questão 111 · CN · Química · Química ambiental e energia · H4
  (2021, 111, 2, NULL, 'CN', 'Química', 'Química ambiental e energia', 4, 39279, 'Uma escola iniciou o processo educativo para implantação da coleta seletiva e destino de materiais recicláveis. Para atingir seus objetivos, a instituição planejou:

1) Sensibilizar a comunidade escolar, desenvolvendo atividades em sala e extraclasse de maneira contínua;

2) capacitar o pessoal responsável pela limpeza da escola quanto aos novos procedimentos adotados com a coleta seletiva; e

3) distribuir coletores de materiais recicláveis específicos nas salas, pátio e outros ambientes para acondicionamento dos resíduos.

Para completar a ação proposta no ambiente escolar, o que falta ser inserido no planejamento?', 'B', 1.41618, 0.30941, 0.07884, NULL, 'palavras-chave'),
  -- Questão 112 · CN · Biologia · Genética e biotecnologia · H11
  (2021, 112, 2, NULL, 'CN', 'Biologia', 'Genética e biotecnologia', 11, 85079, 'Os búfalos são animais considerados rústicos pelos criadores e, por isso, são deixados no campo sem controle reprodutivo. Por causa desse tipo de criação, a consanguinidade é favorecida, proporcionando o aparecimento de enfermidades, como o albinismo, defeitos cardíacos, entre outros. Separar os animais de forma adequada minimizaria a ocorrência desses problemas.

DAME,M. C. F. RIET-CORREA, F: SCHILF, A. L; **Pesq. Vet. Bras.**, n. 7. 2013 (adaptado).

Qual procedimento biotecnológico prévio é recomendado nessa situação?', 'E', 0.92989, -0.72714, 0.02105, NULL, 'palavras-chave'),
  -- Questão 113 · CN · Química · Transformações e reações químicas · H24
  (2021, 113, 2, NULL, 'CN', 'Química', 'Transformações e reações químicas', 24, 66339, 'O ciclo do cobre é um experimento didático em que o cobre metálico é utilizado como reagente de partida. Após uma sequência de reações (I, II, III, IV e V), o cobre retorna ao seu estado inicial ao final do ciclo.

![](/midia/enem/2021/q113/38fbcbee-5f16-4758-a90a-94f670c1f5a0.webp)

A reação de redução do cobre ocorre na etapa', 'E', 3.2481, 1.38461, 0.17112, NULL, 'palavras-chave'),
  -- Questão 114 · CN · Biologia · Fisiologia humana e animal · H14
  (2021, 114, 2, NULL, 'CN', 'Biologia', 'Fisiologia humana e animal', 14, 19227, 'Um dos exames clínicos mais tradicionais para medir a capacidade reflexa dos indivíduos é o exame do reflexo patelar. Esse exame consiste na estimulação da patela, um pequeno osso localizado na parte anterior da articulação do joelho, com um pequeno martelo. A resposta reflexa ao estímulo é caracterizada pelo levantamento da perna em que o estímulo foi aplicado.

Qual região específica do sistema nervoso coordena essa resposta?', 'B', 2.39928, 1.65732, 0.14967, NULL, 'palavras-chave'),
  -- Questão 115 · CN · Física · Calor e termodinâmica · H23
  (2021, 115, 2, NULL, 'CN', 'Física', 'Calor e termodinâmica', 23, 111647, 'Na montagem de uma cozinha para um restaurante, a escolha do material correto para as panelas é importante, pois a panela que conduz mais calor é capaz de cozinhar os alimentos mais rapidamente e, com isso, há economia de gás. A taxa de condução do calor depende da condutividade k do material da sua área A, da diferença de temperatura ![](/midia/enem/2021/q115/2d6e91e5-edc0-42dc-8b15-14cf474b9dff.webp)T e da espessura d do material, sendo dada pela relação ![](/midia/enem/2021/q115/cdd13f89-f9a8-4c42-9a4b-2a687770790a.webp). Em panelas com dois materiais, a taxa de condução é dada por ![](/midia/enem/2021/q115/196bcb78-55e8-43c8-bd2c-4e6634418379.webp), em que ![](/midia/enem/2021/q115/e648c99c-9415-48a9-9b60-81d772fe7be5.webp) e ![](/midia/enem/2021/q115/db100305-3044-4e95-951d-2a7f9486e2fc.webp) são as espessuras dos dois materiais, e ![](/midia/enem/2021/q115/c00b2af8-4e60-4741-9aea-ec1ced38dc3c.webp) e ![](/midia/enem/2021/q115/03cf9ca5-959a-491c-bf13-23843a84270c.webp) são as condutividades de cada material. Os materiais mais comuns no mercado para panelas são o alumínio (k = 20 W/m K), o ferro (k = 8 W/m K) e ao aço (k = 5 W/m K) combinado com o cobre (k = 40 W/m K).

Compara-se uma panela de ferro, uma de alumínio e uma composta de ![](/midia/enem/2021/q115/6022cc3f-b163-4fd4-b19d-c53afe7aa71b.webp) da espessura em cobre e ![](/midia/enem/2021/q115/6f91e72e-1734-445a-8e8d-13678bcefe0e.webp) da espessura em aço, todas com a mesma espessura total e com a mesma área de fundo.

A ordem crescente da mais econômica para a menos econômica é', 'B', 2.72669, 1.99105, 0.20284, NULL, 'palavras-chave'),
  -- Questão 116 · CN · Química · Transformações e reações químicas · H19
  (2021, 116, 2, NULL, 'CN', 'Química', 'Transformações e reações químicas', 19, 84502, 'As águas subterrâneas têm sido contaminadas pelo uso de pesticidas na agricultura. Entre as várias substâncias usualmente encontradas, algumas são apresentadas na figura. A distinção dessas substâncias pode ser feita por meio de uma análise química qualitativa, ou seja, determinando sua presença mediante a adição de um reagente específico. O hidróxido de sódio é capaz de identificar a presença de um desses pesticidas pela reação ácido-base de Brönsted-Lowry.

![](/midia/enem/2021/q116/203d51e2-8b23-40bc-8962-2a8ad628c649.webp)

O teste positivo será observado com o pesticida', 'C', 2.1616, 2.43316, 0.3388, NULL, 'palavras-chave'),
  -- Questão 117 · CN · Química · Química ambiental e energia · H8
  (2021, 117, 2, NULL, 'CN', 'Química', 'Química ambiental e energia', 8, 98020, 'Com o aumento da população de suínos no Brasil, torna-se necessária a adoção de métodos para reduzir o potencial poluidor dos resíduos dessa agroindústria, uma vez que, comparativamente ao esgoto doméstico, os dejetos suínos são 200 vezes mais poluentes. Sendo assim, a utilização desses resíduos como matéria-prima na obtenção de combustíveis é uma alternativa que permite diversificar a matriz energética nacional, ao mesmo tempo em que parte dos recursos hídricos do país são preservados.

BECK, A. M. Resíduos suínos como alternativa energética sustentável. XXVII Encontro Nacional de Engenharia de Produção. Anais ENEGEP, Foz do Iguaçu, 2007 (adaptado).

O biocombustível a que se refere o texto é o', 'B', 1.36007, 1.79781, 0.13996, NULL, 'palavras-chave'),
  -- Questão 118 · CN · Biologia · Saúde e doenças · H30
  (2021, 118, 2, NULL, 'CN', 'Biologia', 'Saúde e doenças', 30, 86378, 'A curcumina, uma das substâncias que confere a cor alaranjada ao açafrão, pode auxiliar no combate à dengue quando adicionada à água de criadouros do mosquito transmissor. Essa substância acumula-se no intestino do inseto após ser ingerida com a água do criadouro e, quando ativada pela luz, induz a produção de espécies reativas de oxigênio que danificam de forma fatal o tecido do tubo digestório.

TOLEDO, K. Corante do açafrão pode ser útil no combate à dengue. Disponível em: http://agencia.fapesp.br. Acesso em: 25 abr. 2015. (adaptado).

A forma de combate relatada tem como atividade o(a)', 'D', NULL, NULL, NULL, 'Parâmetros não convergiram na calibração: item desconsiderado pelo INEP no cálculo da nota', 'palavras-chave'),
  -- Questão 119 · CN · Física · Mecânica: movimento e forças · H19
  (2021, 119, 2, NULL, 'CN', 'Física', 'Mecânica: movimento e forças', 19, 84331, 'Com o objetivo de identificar a melhor espécie produtora de madeira para construção 9com resistência mecânica e à degradação), foram analisadas as estruturas anatômicas de cinco espécies, conforme o quadro.

![](/midia/enem/2021/q119/10bb6002-7436-4c10-b35c-8f90cd159c56.webp)

Qual espécie corresponde ao objetivo proposto?', 'A', 2.53465, 2.4095, 0.0954, NULL, 'palavras-chave'),
  -- Questão 120 · CN · Física · Ondas, óptica e radiação · H22
  (2021, 120, 2, NULL, 'CN', 'Física', 'Ondas, óptica e radiação', 22, 111544, 'No outono, as folhas de árvores mudam de cor, de verde para tons de amarelo, castanho, laranja e vermelho. A cor de verde das folhas deve-se ao pigmento clorofila. Nas plantas de folhas caducas, a produção de clorofila diminui e o tom verde desvanece, permitindo assim que outros pigmentos, como o caroteno, de coloração amarelo-alaranjado, e a antocianina, de tons avermelhados, passem a dominar a tonalidade das folhas. A coloração observada se dá em função da interação desses pigmentos com a radiação solar.

Conforme apresentado no espectro de absorção, as moléculas de clorofila absorvem a radiação solar nas regiões do azul e do vermelho, assim a luz refletida pelas folhas tem falta desses dois tons e as vemos na cor verde. Já as antocianinas absorvem a luz desde o azul até o verde. Nesse caso, a luz refletida pelas folhas que contêm antocianinas aparece conforme as cores complementares, ou seja, vermelho-alaranjado.

![](/midia/enem/2021/q120/958924b2-26fa-4dbd-b73e-385bb284062f.webp)

Disponível em: https://vidauniversoydemas.wordpress.com. Acesso em: 6 dez. 2017 (adaptado)

Em qual faixa do espectro visível os carotenos absorvem majoritariamente?', 'A', 2.35776, 1.39005, 0.14902, NULL, 'palavras-chave'),
  -- Questão 121 · CN · Biologia · Saúde e doenças · H16
  (2021, 121, 2, NULL, 'CN', 'Biologia', 'Saúde e doenças', 16, 78726, 'Entre 2014 e 2016, as regiões central e oeste da África sofreram um grave epidemia de febre hemorrágica causada pelo vírus ebola, que se manifesta em até 21 dias após a infecção e cuja taxa de letalidade (enfermos que vão a óbito) pode chegar a 90%. Em regiões de clima tropical e subtropical, um outro vírus também pode causar febre hemorrágica: o vírus da dengue, que, embora tenha período de incubação menor (até 10 dias), apresenta taxa de letalidade abaixo de 1%.

Disponível em: www.who.int. Acesso em: 1 fev. 2017 (adaptado).

Segundo as informações do texto e aplicando princípios de evolução biológica às relações do tipo patógeno-hospedeiro, qual dos dois vírus infecta seres humanos há mais tempo?', 'E', 1.27392, 1.76469, 0.13413, NULL, 'palavras-chave'),
  -- Questão 122 · CN · Química · Química ambiental e energia · H8
  (2021, 122, 2, NULL, 'CN', 'Química', 'Química ambiental e energia', 8, 82265, 'A imagem apresenta as etapas do funcionamento de uma estação individual para tratamento do esgoto residencial.

![](/midia/enem/2021/q122/17802e92-7e27-4479-b0ba-f8a3b4c951a8.webp)

TAVARES, K. **Estações de tratamento de esgoto individuais permitem a reutilização da água.** Disponível em: https://extra.globo.com. Acesso em: 18 nov 2014 (adaptado).

Em qual etapa decanta-se o lodo a ser separado do esgoto residencial?', 'C', 2.63278, 0.67271, 0.32905, NULL, 'palavras-chave'),
  -- Questão 123 · CN · Biologia · Botânica e diversidade dos seres vivos · H29
  (2021, 123, 2, NULL, 'CN', 'Biologia', 'Botânica e diversidade dos seres vivos', 29, 85525, 'O plantio por estaquia é um método de propagação de plantas no qual partes de um espécime são colocadas no solo para produzir novas gerações. Na floricultura, é comum utilizar o caule das roseiras para estaquia, pois a propagação da planta é positiva em razão da aplicação de auxinas na porção inferior do caule.

A utilização de auxinas no método de estaquia das roseiras contribui para', 'D', 0.49099, 1.72446, 0.02266, NULL, 'palavras-chave'),
  -- Questão 124 · CN · Química · Química ambiental e energia · H2
  (2021, 124, 2, NULL, 'CN', 'Química', 'Química ambiental e energia', 2, 117627, 'O emprego de células de combustível a hidrogênio pode ser uma tecnologia adequada ao transporte automotivo. O quadro apresenta características de cinco tecnologias mais proeminentes de células de combustível.

![](/midia/enem/2021/q124/df5d7675-a414-4e3d-914e-116d7bd061ac.webp)

Testes operacionais com esses tipos de células têm indicado que as melhores alternativas para veículos são as que operam em baixos níveis de energia térmica, são formadas por membranas de eletrólitos poliméricos e ocorrem em meio ácido.

THOMAS, S; ZALBOWITZ, M. **Full cells**: green power. Losalamos National Laboratory. Los Alamos, NM, 1999 (adaptado).

A tecnologia testada mais adequada para o emprego em veículos automotivos é a célula de combustível', 'C', 2.28165, 0.59099, 0.22224, NULL, 'palavras-chave'),
  -- Questão 125 · CN · Física · Calor e termodinâmica · H21
  (2021, 125, 2, NULL, 'CN', 'Física', 'Calor e termodinâmica', 21, 81640, 'Considere a tirinha, na situação em que a temperatura do ambiente é inferior à temperatura corporal dos personagens.

![](/midia/enem/2021/q125/b977d1f8-d938-495f-9ead-68872c377b37.webp)

O incômodo mencionado pelo personagem da tirinha deve-se ao fato de que, em dias úmidos,', 'B', 1.7041, 1.93672, 0.18178, NULL, 'palavras-chave'),
  -- Questão 126 · CN · Física · Eletricidade e magnetismo · H5
  (2021, 126, 2, NULL, 'CN', 'Física', 'Eletricidade e magnetismo', 5, 14944, 'Um garoto precisa montar um circuito que acenda três lâmpadas de cores diferentes, uma de cada vez. Ele dispõe das lâmpadas, de fios, uma bateria e dois interruptores, como ilustrado, junto com seu símbolo de três pontos. Quando esse interruptor fecha AB, abre BC e vice-versa.

![](/midia/enem/2021/q126/0628bf6f-7d5c-4dc6-befa-149ef1567926.webp)

O garoto fez cinco circuitos elétricos usando os dois interruptores, mas apenas um satisfaz a sua necessidade. Esse circuito é representado por', 'D', 1.20474, 2.12158, 0.23447, NULL, 'palavras-chave'),
  -- Questão 127 · CN · Biologia · Botânica e diversidade dos seres vivos · H16
  (2021, 127, 2, NULL, 'CN', 'Biologia', 'Botânica e diversidade dos seres vivos', 16, 97577, 'Estudo aponta que a extinção de preguiças-gigantes, cuja base da dieta eram frutos e sementes, provocou impactos consideráveis na vegetação do Pantanal brasileiro. A flora, embora não tenha desaparecido, tornou-se menos abundante que no passado, além de ocupar áreas mais restritas.

BICUDO, F. Jardineiro da pesada. Ecologia. **Pesquisa Fapesp**, ed. 231, maio 2015 (adaptado).

O evento descrito com a flora ocorreu em razão da redução', 'C', 1.73579, -0.23373, 0.13306, NULL, 'palavras-chave'),
  -- Questão 128 · CN · Física · Eletricidade e magnetismo · H23
  (2021, 128, 2, NULL, 'CN', 'Física', 'Eletricidade e magnetismo', 23, 111546, 'Carros elétricos estão cada vez mais baratos, no entanto, os órgãos governamentais e a indústria se preocupam com o tempo de recarga das baterias, que é muito mais  lento quando comparado ao tempo gasto para encher o tanque de combustível. Portanto, os usuários de transporte individual precisam se conscientizar dos ganhos ambientais dessa mudança e planejar com antecedência seus percursos, pensando em pausas necessárias para recargas.

Após realizar um percurso de 110km, um motorista pretende recarregar as baterias de seu carro elétrico, que tem um desempenho médio de 5,0 km/kWh, usando um carregador ideal que opera a uma tensão de 220 V e é percorrido por uma corrente de 20 A.

Quantas horas são necessárias para recarregar a energia utilizadas nesse percurso?', 'D', 3.28052, 1.65567, 0.21068, NULL, 'palavras-chave'),
  -- Questão 129 · CN · Biologia · Botânica e diversidade dos seres vivos · H16
  (2021, 129, 2, NULL, 'CN', 'Biologia', 'Botânica e diversidade dos seres vivos', 16, 87718, 'Nas angiospermas, além da fertilização da oosfera, existe uma segunda fertilização que resulta num tecido triploide.

Essa segunda fertilização foi importante evolutivamente, pois viabilizou a formação de um tecido de', 'B', 3.29305, 1.87858, 0.17777, NULL, 'palavras-chave'),
  -- Questão 130 · CN · Química · Química orgânica · H24
  (2021, 130, 2, NULL, 'CN', 'Química', 'Química orgânica', 24, 54019, 'Com o objetivo de proporcionar aroma e sabor a diversos alimentos, a indústria alimentícia se utiliza de flavorizantes. Em geral, essas substâncias são ésteres, como as apresentadas no quadro.

![](/midia/enem/2021/q130/dd0ea14c-aaa3-49b0-94c5-a514996ea0f6.webp)

O aroma do flavorizante derivado do ácido etanoico e que apresenta cadeia carbônica saturada é de', 'B', 3.87694, 1.86924, 0.19867, NULL, 'palavras-chave'),
  -- Questão 131 · CN · Física · Ondas, óptica e radiação · H1
  (2021, 131, 2, NULL, 'CN', 'Física', 'Ondas, óptica e radiação', 1, 54959, 'O eletrocardiograma é um exame cardíaco que mede a intensidade dos sinais elétricos advindo do coração.

![](/midia/enem/2021/q131/a87188b9-ef4f-48a8-bc38-b94443bea787.webp)

De acordo com o eletrocardiograma apresentado, qual foi o número de batimentos cardíacos por minuto desse paciente durante o exame?', 'B', 2.15669, 1.23172, 0.29573, NULL, 'habilidade'),
  -- Questão 132 · CN · Biologia · Genética e biotecnologia · H13
  (2021, 132, 2, NULL, 'CN', 'Biologia', 'Genética e biotecnologia', 13, 111664, 'A deficiência de lipase ácida lisossômica é uma doença hereditária associada a um gene do cromossomo 10. Os pais dos pacientes podem não saber que são portadores dos genes da doença até o nascimento do primeiro filho afetado. Quando ambos os progenitores são portadores, existe uma chance, em quatro, de que seu bebê possa nascer com essa doença.

ANDERSON, R. A. et. al. In: Situ Localization of the Genetic Locus Encoding the Lysosomal Acid Lipase/Cholesteryl Esterase (LIPA) Deficient in Wolman Disease to Chromosome 10q23.2-q23.3. **Genomics**, n. 1, jan, 1993 (adaptado).

Essa é uma doença hereditária de caráter', 'A', 2.45876, 0.44934, 0.19743, NULL, 'palavras-chave'),
  -- Questão 133 · CN · Física · Eletricidade e magnetismo · H5
  (2021, 133, 2, NULL, 'CN', 'Física', 'Eletricidade e magnetismo', 5, 88403, 'O quadro lista alguns dispositivos eletrônicos que estão presentes no dia a dia, bem como a faixa de força eletromotriz necessária ao seu funcionamento.

![](/midia/enem/2021/q133/7c6e4c3d-7d86-480f-9b8d-7724ac2f3928.webp)

Considere que uma bateria é construída pela associação em série de três pilhas de lítio-iodo, nas condições-padrão, conforme as semiequações de redução apresentadas.

![](/midia/enem/2021/q133/4e5f2e9f-79d3-4a10-a4dc-cbff60aaa875.webp)

Essa bateria é adequada para o funcionamento de qual dispositivo eletrônico?', 'D', 2.9738, 1.96749, 0.12076, NULL, 'palavras-chave'),
  -- Questão 134 · CN · Física · Calor e termodinâmica · H6
  (2021, 134, 2, NULL, 'CN', 'Física', 'Calor e termodinâmica', 6, 117980, 'O alcoolômetro Gay Lussac é um instrumento destinado a medir o teor de álcool, em porcentagem de volume (v/v), de soluções de água e álcool na faixa de 0º GL a 100ºGL, com divisões de 0,1ºGL. A concepção do alcoolômetro se baseia no princípio de flutuabilidade de Arquimedes, semelhante ao funcionamento de um densímetro. A escala do instrumento é aferida a 20ºC, sendo necessária a correção da medida, caso a temperatura da solução não esteja na temperatura de aferição. É apresentada parte da tabela de correção de um alcoolômetro, com a temperatura.

![](/midia/enem/2021/q134/7c4c3c55-a6c0-4f80-a379-f316fb889544.webp)

**Manual alcoolômetro Gay Lussac**. Disponível em: www.incoterm.com.br. Acesso em: 4 dez. 2018 (adaptado).

É necessário a correção da medida do instrumento, pois um aumento na temperatura promove o(a)', 'C', 1.7383, 1.40697, 0.1367, NULL, 'palavras-chave'),
  -- Questão 135 · CN · Química · Química orgânica · H18
  (2021, 135, 2, NULL, 'CN', 'Química', 'Química orgânica', 18, 46813, 'O Prêmio Nobel de Química de 2000 deveu-se à descoberta e ao desenvolvimento de polímeros condutores. Esses materiais têm ampla aplicação em novos dispositivos eletroluminescentes (LEDs), células fotovoltaicas etc. Uma propriedade-chave de um polímero condutor é a presença de ligações duplas conjugadas ao longo da cadeia principal do polímero.

ROCHA FILHO, R. C. Polímeros condutores: descoberta e aplicações. **Química Nova na Escola**. n. 12, 2000 (adaptado).

Um exemplo desse polímero é representado pela estrutura', 'D', 2.76737, 1.53283, 0.1128, NULL, 'palavras-chave'),
  -- Questão 136 · MT · Matemática · Razão, proporção e regra de três · H2
  (2021, 136, 2, NULL, 'MT', 'Matemática', 'Razão, proporção e regra de três', 2, 15209, 'Um segmento de reta está dividido em duas partes  
na proporção áurea quando o todo está para uma das  
partes na mesma razão em que essa parte está para a  
outra. Essa constante de proporcionalidade é comumente  
representada pela letra grega ρ, e seu valor é dado pela  
solução positiva da equação ρ²=ρ+1

Assim como a potência ρ², as potências superiores  
de ρ podem ser expressas da forma aρ + b, em que a e b  
são inteiros positivos, como apresentad0o no quadro.

![](/midia/enem/2021/q136/291c6b71-3d02-4e67-af59-81f33cec15f5.webp)

A potência ρ7, escrita na forma aρ+b (a e b são inteiros positivos), é', 'E', 1.38496, 1.73939, 0.14078, NULL, 'palavras-chave'),
  -- Questão 137 · MT · Matemática · Geometria espacial · H6
  (2021, 137, 2, NULL, 'MT', 'Matemática', 'Geometria espacial', 6, 126019, 'O Atomiuim, representado na imagem é um  
dos principais pontos turísticos de Bruxelas. Ele foi  
construído em 1958 para a primeira grande exposição  
mundial depois da Segunda Guerra Mundial, a Feira  
Mundial de Bruxelas.  
Trata-se de uma estrutura metálica construída no  
formato de um cubo. Essa estrutura está apoiada por um  
dos vértices sobre uma base paralela ao plano do solo,  
e a diagonal do cubo, contendo esse vértice, é ortogonal  
ao plano da base. Centradas nos vértices desse cubo,  
foram construídas oito esferas metálicas, e uma outra  
esfera foi construída centrada no ponto de interseção das  
diagonais do cubo. As oito esferas sobre os vértices são  
interligadas segundo suas arestas, e a esfera central se  
conecta a elas pelas diagonais do cubo.  
Todas essas interligações são feitas por tubos  
cilíndricos que possuem escadas em seu interior,  
permitindo o deslocamento de pessoas pela parte  
interna da estrutura. Na diagonal ortogonal à base, o  
deslocamento é feito por um elevador, que permite o  
deslocamento entre as esferas da base e a esfera do  
ponto mais alto, passando pela esfera central.

Considere um visitante que se deslocou pelo interior  
do Atomium sempre em linha reta e seguindo o menor trajeto entre dois vértices, passand0 por todas as arestas e todas as diagonais do cubo.

![](/midia/enem/2021/q137/adb90310-f1c2-41fa-a3a4-a250c1141a16.webp)

A projeção ortogonal sobre o plano do solo do trajeto percorrido por esse visitante é representada por', 'E', 0.37654, 4.78322, 0.0371, NULL, 'palavras-chave'),
  -- Questão 138 · MT · Matemática · Aritmética e conjuntos numéricos · H2
  (2021, 138, 2, NULL, 'MT', 'Matemática', 'Aritmética e conjuntos numéricos', 2, 117674, 'A Copa do Brasil teve, até a edição de 2018, 15 times diferentes como campeões da competição, conforme  
apresentado na imagem. Suponha que, como homenagem aos times campeões, a Confederação Brasileira de Futebol  
(CBF) pretenda colocar um painel na sua sede. Esse painel teria 6 linhas e, em cada uma delas, 5 placas, referentes  
a cada edição da competição, com o nome do time vencedor, o brasão e o ano do título. © painel deve ser fabricado  
de modo que a primeira linha só tenha clubes gaúchos (Internacional, Grêmio e Juventude); a segunda, apenas times  
cariocas (Flamengo, Vasco e Fluminense); a terceira, somente times mineiros (Cruzeiro e Atlético Mineiro);, a quarta,  
exclusivamente clubes paulistas (Corinthians, Palmeiras, Santos, Paulista FC, Santo André), e as duas últimas sem  
nenhuma restrição.

![](/midia/enem/2021/q138/d0a6a844-fff4-400b-9b0c-d1afbc285b3c.webp)

Qual a expressão determina a quantidade de painéis diferentes que a CBF poderá montar', NULL, NULL, NULL, NULL, 'Item desconsiderado pelo INEP no cálculo da nota (Anulado)', 'habilidade'),
  -- Questão 139 · MT · Matemática · Estatística · H29
  (2021, 139, 2, NULL, 'MT', 'Matemática', 'Estatística', 29, 95820, 'Uma rede de hamburgueria tem três franquias em  
cidades distintas. Visando incluir um novo tipo de lanche  
no cardápio, o gerente de marketing da rede sugeriu que  
fossem colocados à venda cinco novos tipos de lanche,  
em edições especiais. Os lanches foram oferecidos pelo  
mesmo período de tempo em todos os franqueados,  
O tipo que apresentasse a maior média por franquia  
seria incluído definitivamente no cardápio. Terminado o  
período de experiência, a gerência recebeu um relatório  
descrevendo as quantidades vendidas, em unidade, de  
cada um dos cinco tipos de lanche nas três franquias

![](/midia/enem/2021/q139/0c2cb7d1-b950-436a-8eab-6051b344e8ab.webp)

Com base nessas informações, a gerência decidiu incluir no cardápio o lanche de tipo', 'E', 1.50171, 0.5697, 0.1956, NULL, 'habilidade'),
  -- Questão 140 · MT · Matemática · Estatística · H29
  (2021, 140, 2, NULL, 'MT', 'Matemática', 'Estatística', 29, 96226, 'Uma grande rede de supermercados adota um sistema de avaliação dos faturamentos de suas filiais, considerando a média de faturamento mensal em milhão. A matriz da rede paga uma comissão para os representantes dos supermercados que atingirem uma média de faturamento mensal (_M_), conforme apresentado no quadro.

![](/midia/enem/2021/q140/cbdf6628-0ce6-4923-adc0-4a603e947ba4.webp)

Um supermercado da rede obteve os faturamentos num dado ano, conforme apresentado no quadro.

![](/midia/enem/2021/q140/8211832d-2fa2-4b4f-b408-002d118ffe73.webp)

Nas condições apresentadas, os representantes desse supermercado avaliam que receberão, no ano seguinte a comissão de tipo', 'B', 2.43365, 1.57204, 0.13348, NULL, 'habilidade'),
  -- Questão 141 · MT · Matemática · Funções · H19
  (2021, 141, 2, NULL, 'MT', 'Matemática', 'Funções', 19, 117692, 'Aplicativos que gerenciam serviços de hospedagem  
têm ganhado espaço no Brasil e no mundo por oferecer  
opções diferenciadas em termos de localização e valores  
de hospedagem. Em um desses aplicativos, o preço P a  
ser pago pela hospedagem é calculado considerando um  
preço por diária d, acrescido de uma taxa fixa de limpeza L  
e de uma taxa de serviço. Essa taxa de serviço é um valor  
percentual s calculado sobre o valor pago pelo total das  
diárias.

Nessa situação, o preço a ser pago ao aplicativo para uma hospedagem de n diárias pode ser obtido pela expressão', 'A', 2.10164, 1.59278, 0.09668, NULL, 'habilidade'),
  -- Questão 142 · MT · Matemática · Probabilidade · H30
  (2021, 142, 2, NULL, 'MT', 'Matemática', 'Probabilidade', 30, 117731, 'O organizador de uma competição de lançamento de  
dados pretende tornar o campeonato mais competitivo.  
Pelas regras atuais da competição, numa rodada, o  
jogador lança 3 dardos e pontua caso acerte pelo menos um deles no alvo. O organizador considera que, em média, os jogadores tem, em cada lançamento, 1/2 de probabilidade de acertar um dardo no alvo.  
A fim de tornar o jogo mais atrativo, planeja modificar  
as regras de modo que a probabilidade de um jogador  
pontuar em uma rodada seja igual ou superior a 9/10. Para  
isso, decide aumentar a quantidade de dardos a serem  
lançados em cada rodada.

Com base nos valores considerados pelo organizador da competição, a quantidade mínima de dardos que devem ser disponibilizados em uma rodada para tornar o jogo mais atrativo é', 'B', 3.77336, 2.88467, 0.17343, NULL, 'palavras-chave'),
  -- Questão 143 · MT · Matemática · Leitura de gráficos e tabelas · H26
  (2021, 143, 2, NULL, 'MT', 'Matemática', 'Leitura de gráficos e tabelas', 26, 86433, 'O gráfico apresenta o nível de ocupação dos cinco reservatórios de água que abasteciam uma cidade em 2 de Fevereiro de 2015.

![](/midia/enem/2021/q143/6658b31a-c862-4622-87b2-28e09d19a6d0.webp)

Nessa data, o reservatório com o maior volume de água era o', 'D', 1.67858, 0.94544, 0.07498, NULL, 'habilidade'),
  -- Questão 144 · MT · Matemática · Estatística · H27
  (2021, 144, 2, NULL, 'MT', 'Matemática', 'Estatística', 27, 39923, 'Uma pessoa realizou uma pesquisa com alguns alunos de uma escola, coletando suas idades, e organizou esses dados no gráfico.

![](/midia/enem/2021/q144/0f754876-c1f5-41b1-bea6-3935cb1a5304.webp)

Qual é a média das idades, em ano, desses alunos?', 'D', 3.3336, 1.47451, 0.06764, NULL, 'habilidade'),
  -- Questão 145 · MT · Matemática · Estatística · H28
  (2021, 145, 2, NULL, 'MT', 'Matemática', 'Estatística', 28, 59925, 'Em um estudo realizado pelo IBGE em quatro estados e no Distrito Federal, com mais de 5 mil pessoas com 10 anos ou mais, observou-se que a leitura ocupa, em média, apenas seis minutos do dia de cada pessoa.  
Na faixa de idade de 10 a 24 anos, a média diária é de três minutos. No entanto, no grupo de idades entre 24 e 60 anos, o tempo médio diário dedicado à leitura é de 5 minutos. Entre os mais velhos, com 60 anos ou mais, a média é de 12 minutos.  
A quantidade de pessoas entrevistadas de cada faixa de idade seguiu a distribuição percentual descrita no quadro.

![](/midia/enem/2021/q145/9fa287d2-647c-4f7e-87a9-e58f5130bed7.webp)

Os valores de x e y do quadro são, respectivamente, iguais a', 'C', 1.41349, 2.47483, 0.26937, NULL, 'habilidade'),
  -- Questão 146 · MT · Matemática · Estatística · H28
  (2021, 146, 2, NULL, 'MT', 'Matemática', 'Estatística', 28, 111459, 'Um zootecnista pretende testar se uma nova ração  
para coelhos é mais eficiente do que a que ele vem  
utilizando atualmente. A ração atual proporciona uma  
massa média de 10 kg por coelho, com um desvio padrão  
de 1 kg, alimentado com essa ração durante um período  
de três meses.  
O zootecnista selecionou uma amostra de coelhos e  
os alimentou com a nova ração pelo mesmo período de  
tempo. Ao final, anotou a massa de cada coelho, obtendo  
um desvio padrão de 1,5 kg para a distribuição das  
massas dos coelhos dessa amostra.  
Para avaliar a eficiência dessa ração, ele utilizará  
o coeficiente de variação (CV) que é uma medida de  
dispersão definida por CV =S/X, em que s representa o  
desvio padrão X, a média das massas dos coelhos que  
foram alimentados com uma determinada ração.  
O zootecnista substituirá a ração que vinha utilizando  
pela nova, caso o coeficiente de variação da distribuição  
das massas dos coelhos que foram alimentados com a  
nova ração for menor do que o coeficiente de variação  
da distribuição das massas dos coelhos que foram  
alimentados com a ração atual.

A substituição da ração ocorrerá se a média da distribuição das massas dos coelhos da amostra, em quilograma, for superior', 'E', 3.23662, 1.93237, 0.16879, NULL, 'habilidade'),
  -- Questão 147 · MT · Matemática · Estatística · H25
  (2021, 147, 2, NULL, 'MT', 'Matemática', 'Estatística', 25, 84258, 'A Cifra de César é um exemplo de um método de codificação de mensagens usado por Júlio César para se comunicar com seus generais.  
No método, cada letra era trocada por uma letra que aparecia no alfabeto um número fixo de casas adiante (ou atrás) de forma cíclica. A seguir temos um exemplo em que cada letra é substituída pela que vem três posições à frente.

![](/midia/enem/2021/q147/114ddf31-06d9-41cf-a588-a987226385e6.webp)

Para quebrar um código como esse, a análise de frequências das letras de um texto é uma ferramenta importante.  
Uma análise do texto do romance O guarani, de José de Alencar, que é composto por 491 631 letras, gerou o seguinte gráfico de frequências:

![](/midia/enem/2021/q147/a5256e30-3984-4503-aaa0-41b95d681d71.webp)

Após codificar esse texto com a regra do exemplo fornecido, faz-se nova analise de frequência no texto codificado.
As quatro letras mais frequentes, em ordem decrescente de frequência, do texto codificado são', 'C', 1.85811, 1.0645, 0.1004, NULL, 'palavras-chave'),
  -- Questão 148 · MT · Matemática · Estatística · H27
  (2021, 148, 2, NULL, 'MT', 'Matemática', 'Estatística', 27, 30751, 'O quadro apresenta o número de terremotos de magnitude maior ou igual a 7, na escala de Richter, ocorridos em nosso planeta nos anos 2000 e 2011.

![](/midia/enem/2021/q148/4e954c86-a11f-49f4-b82b-b9cee8375883.webp)

Um pesquisador acredita que a mediana representa bem o número anual típico de terremotos em um período. Segundo esse pesquisador, o número anual típico de terremotos de magnitude maior ou igual a 7 é', 'C', 1.62419, 1.46799, 0.17131, NULL, 'habilidade'),
  -- Questão 149 · MT · Matemática · Porcentagem e matemática financeira · H24
  (2021, 149, 2, NULL, 'MT', 'Matemática', 'Porcentagem e matemática financeira', 24, 97598, 'A receita R de uma empresa ao final de um mês é o volume de dinheiro captado com a venda de mercadorias ou com a prestação de serviços nesse mês, e a despesa D é todo a dinheiro utilizado para pagamento de salários, contas de água e luz, impostos, entre outros. O lucro mensal obtido ao final do mês é a diferença entre a receita e a despesa registradas no mês. O gráfico apresenta as receitas e despesas, em milhão de real, de uma empresa ao final dos cinco primeiros meses de um dado ano

![](/midia/enem/2021/q149/2586c4f9-b00d-4ccf-8828-8e86a105d85b.webp)

A previsão para os próximos meses é que o lucro mensal não seja inferior ao maior lucro obtido até o mês de Maio.
Nessas condições, o lucro mensal para os próximos meses deve ser maior ou igual ao do mês de', 'B', 1.91435, 1.09123, 0.14146, NULL, 'palavras-chave'),
  -- Questão 150 · MT · Matemática · Leitura de gráficos e tabelas · H25
  (2021, 150, 2, NULL, 'MT', 'Matemática', 'Leitura de gráficos e tabelas', 25, 15454, 'A depressão caracteriza-se por um desequilíbrio na química cerebral. Os neurônios de um deprimido não respondem bem as estímulos dos neurotransmissores.  
Os remédios que combatem a depressão têm o objetivo de restabelecer a química cerebral. Com o aumento gradativo de casos de depressão, a venda desses medicamentos está em crescente evolução, conforme ilustra o gráfico.

![](/midia/enem/2021/q150/76a52739-74da-4cbd-9cf8-c62522ed889f.webp)

No período de 2005 a 2009, o aumento percentual no volume de vendas foi de', 'C', 2.32415, 1.68956, 0.10646, NULL, 'habilidade'),
  -- Questão 151 · MT · Matemática · Leitura de gráficos e tabelas · H26
  (2021, 151, 2, NULL, 'MT', 'Matemática', 'Leitura de gráficos e tabelas', 26, 85219, 'Um casal está planejando comprar um apartamento  
de dois quartos num bairro de uma cidade e consultou  
a página de uma corretora de imóveis, encontrando  
105 apartamentos de dois quartos à venda no bairro  
desejado. Eles usaram um aplicativo da corretora para  
gerar a distribuição dos preços do conjunto de imóveis  
selecionados.  
O gráfico ilustra a distribuição de frequências dos  
preços de venda dos apartamentos dessa lista (em  
mil reais), no qual as faixas de preço são dadas por  
\]300, 400\], \]400, 5001, \]500, 600\], \]00, 700\], \]700, 800\],  
\]800, 900\], \]900, 1 000\], \]1 000, 1 100\], \]1 100, 1 200\] e  
\]1 200, 1 300\].  
A mesma corretora anuncia que cerca de 50% dos  
apartamentos de dois quartos nesse bairro, publicados  
em sua página, têm preço de venda inferior a 550 mil reais.  
No entanto, o casal achou que essa última informação  
não era compatível com o gráfico obtido.

![](/midia/enem/2021/q151/53a174a0-d119-4132-ade4-2cc79b864ee2.webp)

Com base no gráfico obtido, o menor preço, p (em mil reais), para o qual pelo menos 50% dos apartamentos apresenta preço inferior a p', 'C', 1.53863, 1.95839, 0.19274, NULL, 'habilidade'),
  -- Questão 152 · MT · Matemática · Equações e inequações · H21
  (2021, 152, 2, NULL, 'MT', 'Matemática', 'Equações e inequações', 21, 81869, 'Para a comunicação entre dois navios é utilizado um sistema de codificação com base em valores numéricos. Para isso, são consideradas as operações triângulo ![](/midia/enem/2021/q152/566c5d72-c957-4664-b7f7-e1b92f024e70.webp) e estrela \*, definidas sobre o conjunto dos números reais por x![](/midia/enem/2021/q152/60957aae-73c8-44ad-8f75-7191b1d65c70.webp)y = x² + xy – y² e x \* y = xy + x.

O navio que deseja enviar uma mensagem deve fornecer um valor de entrada b, que irá gerar um valor de saída, a ser enviado ao navio receptor, dado pela soma da duas maiores soluções da equação (a![](/midia/enem/2021/q152/b78eb0e6-f154-443d-a6f5-1ffeb2ff1252.webp)b)\*(b![](/midia/enem/2021/q152/54a56c94-9682-42f3-98b2-fc5a0fef2dba.webp)a) = 0. Cada valor possível de entrada e saída representa uma mensagem diferente já conhecida pelos dois navios.

Um navio deseja enviar ao outro a mensagem “ATENÇÃO!”. Para isso, deve utilizar o valor de entrada b=1.

Dessa forma, o valor recebido pelo navio receptor será', 'E', 0.38226, 4.96788, 0.08061, NULL, 'palavras-chave'),
  -- Questão 153 · MT · Matemática · Grandezas, medidas e escalas · H11
  (2021, 153, 2, NULL, 'MT', 'Matemática', 'Grandezas, medidas e escalas', 11, 117852, 'Um parque temático brasileiro construiu uma réplica em miniatura do castelo de Liechtenstein. O castelo original, representado na imagem, está situado na Alemanha e foi reconstruído entre os anos de 1840 e 1842, após duas destruições causadas por guerras.

![](/midia/enem/2021/q153/6826c1c9-9c1c-401f-b721-af14ad303f2e.jpg)

O castelo possui uma ponte de 38,4m de comprimento e 1,68m de largura. O artesão que trabalhou para o parque produziu a réplica do castelo, em escala. Nessa obra, as medidas do comprimento e da largura da ponte eram, respectivamente, 160cm e 7 cm.

A escala utilizada para fazer a réplica é', 'C', 2.14382, 1.53236, 0.18146, NULL, 'habilidade'),
  -- Questão 154 · MT · Matemática · Leitura de gráficos e tabelas · H24
  (2021, 154, 2, NULL, 'MT', 'Matemática', 'Leitura de gráficos e tabelas', 24, 89238, 'A demografia médica é o estudo da população de médicos no Brasil nos aspectos quantitativo e qualitativo, sendo um dos seus objetivos fazer projeções sobre a necessidade da formação de novos médicos. Um desses estudos gerou um conjunto de dados que aborda a evolução do número de médicos e da população brasileira por várias décadas. O quadro apresenta parte desses dados.

![](/midia/enem/2021/q154/06fed6e4-4341-487f-8c3a-6352bba5bfd1.webp)

Segundo uma projeção estatística, a variação do número de médicos e o da população brasileira de 2010 para 2020 será a média entre a variação de 1990 para 2000 e a de 2000 para 2010. Com o resultado dessa projeção, determina-se o número de médicos por mil habitantes no ano de 2020.

Disponível em: www.cremesp.org.br. Acesso em: 24 jun. 2015 (adaptado)

O número, com duas casas na parte decimal, mais próximo do número de médicos por mil habitantes no ano de 2020 seria de', 'D', 1.92749, 2.43343, 0.24023, NULL, 'habilidade'),
  -- Questão 155 · MT · Matemática · Porcentagem e matemática financeira · H18
  (2021, 155, 2, NULL, 'MT', 'Matemática', 'Porcentagem e matemática financeira', 18, 117675, 'Um atleta produz sua própria refeição com custo fixo de R$ 10,00. Ela é composta por 400g de frango, 600g de batata-doce e uma hortaliça. Atualmente, os preços dos produtos para essa refeição são:

![](/midia/enem/2021/q155/0eb41d8c-7cd8-4398-96c2-b160d666be33.webp)

Em relação a esses preços, haverá um aumento de 50% no preço do quilograma de batata-doce, e os outros preços não serão alterados. O atleta deseja manter o custo da refeição, a quantidade de batata-doce e a hortaliça. Portanto, terá que reduzir a quantidade de frango.

Qual deve ser a redução percentual da quantidade de frango para que o atleta alcance seu objetivo?', 'C', 2.23694, 1.91314, 0.17071, NULL, 'palavras-chave'),
  -- Questão 156 · MT · Matemática · Funções · H20
  (2021, 156, 2, NULL, 'MT', 'Matemática', 'Funções', 20, 67990, 'Uma mola é solta da posição distendida conforme a figura. A figura à direita representa o gráfico da posição _P_ (em cm) da massa m em função do tempo _t_ (em segundo) em um sistema de coordenadas cartesianas. Esse movimento periódico é descrito por uma expressão do tipo P(t) = ![](/midia/enem/2021/q156/22072ec1-3b3b-4ad6-a4b6-dffd6253a376.webp) ou P(t) = ![](/midia/enem/2021/q156/86b2ce7b-d131-40db-9629-e618470679c7.webp), em que A>0 é a amplitude de deslocamento máximo e ![](/midia/enem/2021/q156/f1cfe3fa-6396-47ed-b60b-48d48194225e.webp) é a frequência, que se relaciona com o período T pela fórmula ![](/midia/enem/2021/q156/38bd8acb-9ed5-402c-a6df-271fb1614213.webp).

Considere a ausência de quaisquer forças dissipativas.

![](/midia/enem/2021/q156/9e69ba46-7bc0-40c9-b81e-bdae664b1ae1.webp)

A expressão algébrica que representa as posições P(t) da massa m, ao longo do tempo, no gráfico, é', 'A', 1.72104, 2.33151, 0.16043, NULL, 'habilidade'),
  -- Questão 157 · MT · Matemática · Aritmética e conjuntos numéricos · H4
  (2021, 157, 2, NULL, 'MT', 'Matemática', 'Aritmética e conjuntos numéricos', 4, 96222, 'Uma construtora, pretendendo investir na construção de imóveis em uma metrópole com cinco grandes regiões, fez uma pesquisa sobre a quantidade de famílias que mudaram de uma região para outra, de modo a determinar qual região foi o destino do maior fluxo de famílias, sem levar em consideração o número de famílias que deixaram a região. Os valores da pesquisa estão dispostos em uma matriz A = ![](/midia/enem/2021/q157/8c6e4e74-df9c-40f8-8252-dbdeaea6b052.webp), i, j ![](/midia/enem/2021/q157/be8d14c5-515d-49fd-ac32-96ff68aec07f.webp) {1, 2, 3, 4, 5}, em que o elemento ![](/midia/enem/2021/q157/d9158cca-6b4e-48a2-bfdb-ffe3e0bc450d.webp) corresponde ao total de famílias (em dezena) que se mudaram da região i para a região j durante um certo período, e o elemento ![](/midia/enem/2021/q157/9e0b26da-8c61-4aad-b6d1-2266960860e0.webp) é considerado nulo, uma vez que somente são consideradas mudanças entre regiões distintas. A seguir, está apresentada a matriz com os dados da pesquisa.

![](/midia/enem/2021/q157/7d732410-1899-40e4-ab0d-c9cac5de4aeb.webp)

Qual região foi selecionada para o investimento da construtora?', 'E', 2.05592, 2.38315, 0.1479, NULL, 'habilidade'),
  -- Questão 158 · MT · Matemática · Razão, proporção e regra de três · H16
  (2021, 158, 2, NULL, 'MT', 'Matemática', 'Razão, proporção e regra de três', 16, 59786, 'Para realizar um voo entre duas cidades que distam 2 000 km uma da outra, uma companhia aérea utilizava um modelo de aeronave A, capaz de transportar até 200 passageiros. Quando uma dessas aeronaves está lotada de passageiros, o consumo de combustível é de 0,02 litro por quilômetro e por passageiro. Essa companhia resolveu trocar o modelo de aeronave A pelo modelo de aeronave B, que é capaz de transportar 10% de passageiros a mais do que o modelo A, mas consumindo 10% menos combustível por quilômetro e por passageiro.

A quantidade de combustível consumida pelo modelo de aeronave B, em relação à do modelo de aeronave B, em relação à do modelo de aeronave A, em um voo lotado entre as duas cidades, é', 'B', 2.1684, 2.3852, 0.14308, NULL, 'habilidade'),
  -- Questão 159 · MT · Matemática · Razão, proporção e regra de três · H16
  (2021, 159, 2, NULL, 'MT', 'Matemática', 'Razão, proporção e regra de três', 16, 88357, 'Em uma corrida automobilística, os carros podem fazer paradas nos boxes para efetuar trocar de pneus. Nessas trocas, o trabalho é feito por um grupo de três pessoas em cada pneu. Considere que os grupos iniciam o trabalho no mesmo instante, trabalham à mesma velocidade e cada grupo trabalha em um único pneu. Com os quatro grupos completos, são necessários 4 segundos para que a troca seja efetuada. O tempo gasto por um grupo para trocar um pneu é inversamente proporcional ao número de pessoas trabalhando nele. Em uma dessas paradas, um dos trabalhadores passou mal, não pôde participar da troca e nem foi substituído, de forma que um dos quatro grupos de troca ficou reduzido.

Nessa parada específica, com um dos grupos reduzido, qual foi o tempo gasto, em segundo, para trocar os quatro pneus?', 'A', 2.34295, 2.34886, 0.13174, NULL, 'habilidade'),
  -- Questão 160 · MT · Matemática · Razão, proporção e regra de três · H17
  (2021, 160, 2, NULL, 'MT', 'Matemática', 'Razão, proporção e regra de três', 17, 117902, 'Um  nutricionista verificou, na dieta diária do seu cliente, a falta de 800mg do mineral A, de 1 000 mg do mineral B e de 1 200 mg do mineral C. Por isso, recomendou a compra de suplementos alimentares que forneçam os minerais faltantes e informou que não haveria problema se consumisse mais desses minerais do que o recomendado.

O cliente encontrou cinco suplementos, vendidos em sachês unitários, cujos preços e as quantidades dos minerais estão apresentados a seguir:

*   Suplemento I: contém 50mg do mineral A, 100mg do mineral B e 200 mg do mineral C e custa R$2,00;
*   Suplemento II: contém 800mg do mineral A, 250mg do mineral B e 200 mg do mineral C e custa R$3,00;
*   Suplemento III: contém 250mg do mineral A, 1 000mg do mineral B e 300 mg do mineral C e custa R$5,00;
*   Suplemento IV: contém 600mg do mineral A, 500mg do mineral B e 1 000 mg do mineral C e custa R$6,00;
*   Suplemento V: contém 400mg do mineral A, 800mg do mineral B e 1 200 mg do mineral C e custa R$8,00;

O cliente decidiu comprar sachês de um único suplemento no qual gastasse menos dinheiro e ainda suprisse a falta de minerais indicada pelo nutricionista, mesmo que consumisse alguns deles além de sua necessidade.

Nessas condições, o cliente deverá comprar sachês do suplemento', 'D', 2.8311, 1.0422, 0.22906, NULL, 'habilidade'),
  -- Questão 161 · MT · Matemática · Razão, proporção e regra de três · H15
  (2021, 161, 2, NULL, 'MT', 'Matemática', 'Razão, proporção e regra de três', 15, 111716, 'O administrador de um teatro percebeu que, com o ingresso do evento a R$20,00, um show conseguia atrair 200 pessoas e que, a cada R$1,00 de redução no preço do ingresso, o número de pessoas aumentava em 40. Ele sabe que os donos do teatro só admitem trabalhar com valores inteiros para os ingressos, pela dificuldade de disponibilizar troco, e pretende convencê-los a diminuir o preço do ingresso. Assim, apresentará um gráfico da arrecadação em função do valor do desconto no preço atual do ingresso.

O gráfico que mais se assemelha ao que deve ser elaborado pelo administrador é', 'E', 2.68165, 2.10496, 0.14922, NULL, 'habilidade'),
  -- Questão 162 · MT · Matemática · Razão, proporção e regra de três · H15
  (2021, 162, 2, NULL, 'MT', 'Matemática', 'Razão, proporção e regra de três', 15, 88518, 'O quadro representa a relação entre o preço de um produto (R) e seu respectivo imposto devido (l).

![](/midia/enem/2021/q162/cc601335-5c45-493b-aa9d-b7c58c7b107a.webp)

O gráfico que melhor representa essa relação é', 'A', 2.25826, 1.27898, 0.13427, NULL, 'habilidade'),
  -- Questão 163 · MT · Matemática · Grandezas, medidas e escalas · H10
  (2021, 163, 2, NULL, 'MT', 'Matemática', 'Grandezas, medidas e escalas', 10, 117831, 'A relação de Newton-Laplace estabelece que o módulo volumétrico de um fluído é diretamente proporcional ao quadrado da velocidade do som (em metro por segundo) no fluido e à sua densidade (em quilograma por meto cúbico), com uma constante de proporcionalidade adimensional.

Nessa relação, a unidade de medida adequada para o módulo volumétrico é', 'B', 2.46378, 2.21305, 0.18781, NULL, 'habilidade'),
  -- Questão 164 · MT · Matemática · Funções · H22
  (2021, 164, 2, NULL, 'MT', 'Matemática', 'Funções', 22, 111521, 'Uma pessoa pretende viajar por uma companhia aérea que despacha gratuitamente uma mala com até 10kg.

Em duas viagens que realizou, essa pessoa utilizou a mesma mala e conseguiu 10 kg com as seguintes combinações de itens:

![](/midia/enem/2021/q164/eab2c90e-a45f-482b-997d-a5c2f6931726.webp)

Para ter certeza de que sua bagagem terá massa de 10 kg, ela decide levar essa mala com duas calças, um sapato e o máximo de camisetas, admitindo que itens do mesmo tipo têm a mesma massa.

Qual a quantidade máxima de camisetas que essa pessoa poderá levar?', 'B', 1.02386, 0.77599, 0.14727, NULL, 'habilidade'),
  -- Questão 165 · MT · Matemática · Grandezas, medidas e escalas · H12
  (2021, 165, 2, NULL, 'MT', 'Matemática', 'Grandezas, medidas e escalas', 12, 117832, 'Um automóvel apresenta um desempenho médio de 16 km/L. Um engenheiro desenvolveu um novo motor a combustão que economiza, em relação ao consumo do motor anterior, 0,1 L de combustível a cada 10 km percorridos.

O valor do desempenho médio do automóvel com o novo motor, em quilômetro por litro, expresso com uma casa decimal, é', 'D', 2.72456, 2.09992, 0.08091, NULL, 'habilidade'),
  -- Questão 166 · MT · Matemática · Geometria plana · H9
  (2021, 166, 2, NULL, 'MT', 'Matemática', 'Geometria plana', 9, 66618, 'O projeto de um contêiner, em forma de paralelepípedo reto retangular, previa a pintura dos dois lados (interno e externo) de cada uma das quatro paredes com tinta acrílica e a pintura do piso interno com tinta epóxi. O construtor havia pedido, a cinco fornecedores diferentes, orçamentos das tintas necessárias, mas, antes de iniciar a obra, resolveu mudar o projeto original, alterando o comprimento e a largura para o dobro do originalmente previsto, mantendo inalterada a altura. Ao pedir novos orçamentos aos fornecedores, para as novas dimensões, cada um deu uma resposta diferente sobre as novas quantidades de tinta necessárias.

Em relação ao previsto para o projeto original, as novas quantidades de tinta necessárias informadas pelos fornecedores foram as seguintes:

–  Fornecedor I: “O dobro, tanto para as paredes quanto para o piso”.

– Fornecedor II: “O dobro para as paredes e quatro vezes para o piso”.

– Fornecedor III: “Quatro vezes, tanto para as paredes quanto para o piso.”

– Fornecedor IV: “Quatro vezes para as paredes e o dobro para o piso.”

– Fornecedor V: “Oito vezes para as paredes e quatro vezes para o piso.”

Analisando as informações dos fornecedores, o construtor providenciará a quantidade adequada de material. Considere a porta de acesso do contêiner como parte de uma das paredes.

Qual dos fornecedores prestou as informações adequadas, devendo ser o escolhido pelo construtor para aquisição do material?', 'B', 2.37606, 1.82229, 0.17489, NULL, 'habilidade'),
  -- Questão 167 · MT · Matemática · Geometria espacial · H14
  (2021, 167, 2, NULL, 'MT', 'Matemática', 'Geometria espacial', 14, 82880, 'Um povoado com 100 habitantes está passando por uma situação de seca prolongada e os responsáveis pela administração pública local decidem contratar a construção de um reservatório. Ele deverá ter a forma de um cilindro circular reto, cuja base tenha 5 metros de diâmetro interno, e atender à demanda de água da população por um período de exatamente sete dias consecutivos. No oitavo dia, o reservatório vazio é completamente reabastecido por carros-pipa.

Considere que o consumo médio diário por habitante é de 120 litros de água. Use 3 como aproximação para ![](/midia/enem/2021/q167/42cbdc11-82db-44e3-8f1b-367c1b0e5853.webp)

Nas condições apresentadas, o reservatório deverá ser construído com uma altura interna mínima, em metro, igual a', 'D', 2.15753, 1.94018, 0.20437, NULL, 'palavras-chave'),
  -- Questão 168 · MT · Matemática · Geometria espacial · H7
  (2021, 168, 2, NULL, 'MT', 'Matemática', 'Geometria espacial', 7, 117624, 'Num octaedro regular, duas faces são consideradas opostas quando não têm nem arestas, nem vértices em comum. Na figura, observa-se um octaedro regular e uma de suas planificações, na qual há uma face colorida na cor cinza escuro e outras quatro faces numeradas.

![](/midia/enem/2021/q168/71fccb41-8caa-485c-b7af-c1c537c4148b.webp)

Qual(is) face(s) ficará(ão) oposta(s) à face de cor cinza escuro, quando o octaedro for reconstruído a partir da planificação dada?', 'E', 1.50255, 2.16194, 0.08889, NULL, 'palavras-chave'),
  -- Questão 169 · MT · Matemática · Geometria plana · H8
  (2021, 169, 2, NULL, 'MT', 'Matemática', 'Geometria plana', 8, 30420, 'O instrumento da percussão conhecido como triângulo é composto por uma barra fina de aço, dobrada em um formato que se assemelha a um triângulo, com uma abertura e uma haste, conforme ilustra a Figura 1.

![](/midia/enem/2021/q169/d9c2223e-0155-480d-bfd2-0d0fd39cb200.webp)

Uma empresa de brindes promocionais contrata uma fundição para a produção de miniaturas de instrumentos desse tipo. A fundição produz, inicialmente, peças com o formato de uma triângulo equilátero de altura h, conforme ilustra a Figura 2. Após esse processo, cada peça é aquecida, deformando os cantos, e cortada em um dos vértices, dando origem à miniatura. Assuma que não ocorram perdas de material no processo de produção, de forma que o comprimento da barra utilizada seja igual ao perímetro do triângulo equilátero representado na Figura 2.

Considere 1,7 como valor aproximado para √3.

Nessas condições, o valor que mais se aproxima da medida do comprimento da barra, em centímetro, é

Nessas condições, o valor que mais se aproxima da medida do comprimento da barra, em centímetro, é:', 'D', 1.50712, 2.23062, 0.13965, NULL, 'habilidade'),
  -- Questão 170 · MT · Matemática · Geometria plana · H8
  (2021, 170, 2, NULL, 'MT', 'Matemática', 'Geometria plana', 8, 27471, 'Uma pessoa comprou uma caneca para tomar sopa, conforme ilustração.

![](/midia/enem/2021/q170/4b81cbbc-0e2d-486f-9a21-2cbe5160b172.webp)

Sabe-se que 1 cm³ = 1 mL e que o topo da caneca é uma circunferência de diâmetro (D) medindo 10 cm, e a base é um círculo de diâmetro (d) medindo 8 cm. Além disso, sabe-se que a altura (h) dessa caneca mede 12 cm (distância entre o centro das circunferências do topo e da base).

Utilize 3 como aproximação para π.

Qual é a capacidade volumétrica, em milimitro, dessa caneca?', 'C', 1.45834, 2.40851, 0.19555, NULL, 'habilidade'),
  -- Questão 171 · MT · Matemática · Geometria plana · H13
  (2021, 171, 2, NULL, 'MT', 'Matemática', 'Geometria plana', 13, 88461, 'O dono de uma loja pretende usar cartões imantados para a sua divulgação de sua loja. A empresa que fornecerá o serviço lhe informa que o custo de fabricação do cartão é de R$0,01 por centímetro quadrado e que disponibiliza modelos tendo como faces úteis para impressão:

*   um triângulo equilátero de lado 12 cm;
*   um quadrado de lado 8 cm;
*   um retângulo de lados 11 cm e 8 cm;
*   um hexágono regular de lado 6cm;
*   um círculo de diâmetro 10 cm.

O dono da loja está disposto a pagar, no máximo, R$0,80 por cartão. Ele escolherá, dentro desse limite de preço, o modelo que tiver maior área de impressão.

Use 3 como aproximação para π e use 1,7 como aproximação para √3.

Nessas condições, o modelo que deverá ser escolhido tem como face útil para impressão um', 'E', 2.26058, 1.88581, 0.08167, NULL, 'palavras-chave'),
  -- Questão 172 · MT · Matemática · Porcentagem e matemática financeira · H4
  (2021, 172, 2, NULL, 'MT', 'Matemática', 'Porcentagem e matemática financeira', 4, 86767, 'Um ciclista amador de 61 anos de idade utilizou um monitor cardíaco para medir suas frequências cardíacas em quatro diferentes tipos de trechos do percurso. Os resultados das frequências cardíacas máximas alcançadas nesses trechos foram:

![](/midia/enem/2021/q172/604532ed-546c-43dc-a7eb-3b0b3bfca440.webp)

Sabe-se que a faixa aeróbica ideal para o ganho de condicionamento físico é entre 65% e 85% da frequência cardíaca máxima (Fc máx), que, por sua vez, é determinada pela fórmula:

Fc máx. = 220 – idades,

em que a idade é dada em ano e Fc máx. é dada em bpm (batimento por minuto).

Os trechos do percurso nos quais esse ciclista se mantém dentro de sua faixa aeróbica ideal, para o ganho de condicionamento físico, são:', 'D', 1.71655, 1.49877, 0.15898, NULL, 'palavras-chave'),
  -- Questão 173 · MT · Matemática · Aritmética e conjuntos numéricos · H4
  (2021, 173, 2, NULL, 'MT', 'Matemática', 'Aritmética e conjuntos numéricos', 4, 30781, 'Um lava-rápido oferece dois tipos de lavagem de veículos: lavagem simples, ao preço de R$ 20,00, e lavagem completa, ao preço de R$35,00. Para cobrir as despesas com produtos e funcionários, e não ter prejuízos, o lava-rápido deve ter uma receita diária de, pelo menos, R$300,00.

Para não ter prejuízo, o menor número de lavagens diárias que o lava rápido deve efetuar é', 'C', 1.44209, 1.37865, 0.14881, NULL, 'habilidade'),
  -- Questão 174 · MT · Matemática · Porcentagem e matemática financeira · H5
  (2021, 174, 2, NULL, 'MT', 'Matemática', 'Porcentagem e matemática financeira', 5, 83741, 'Após a consulta médica, um paciente deve seguir um tratamento composto por três medicamentos: X, Y e Z. O paciente, para adquirir os três medicamentos, faz um orçamento em três farmácias diferentes, conforme o quadro.

![](/midia/enem/2021/q174/a9b99537-f174-43b1-9ee0-90b5bdfe57ad.webp)

Dessas farmácias, algumas oferecem descontos:

*   na compra dos medicamentos X e Y na Farmácia 2, recebe-se um desconto de 20% em ambos os produtos, independentemente da compra do medicamento Z, e não há desconto para o medicamento Z;
*   na compra dos 3 medicamentos na Farmácia 3, recebe-se 20% de desconto no valor total da compra.

O paciente deseja efetuar a compra de modo a minimizar duas despesa com os medicamentos.

De acordo com as informações fornecidas, o paciente deve comprar os medicamentos da seguinte forma:', 'C', 1.35014, 1.30326, 0.25759, NULL, 'palavras-chave'),
  -- Questão 175 · MT · Matemática · Geometria plana · H7
  (2021, 175, 2, NULL, 'MT', 'Matemática', 'Geometria plana', 7, 111476, 'Muitos brinquedos que frequentemente são encontrados em praças e parques públicos apresentam formatos de figuras geométricas bidimensionais e tridimensionais. Uma empresa foi contratada para desenvolver uma nova forma de brinquedo. A proposta apresentada pela empresa foi de uma estrutura formada apenas por hastes metálicas, conectadas umas às outras, como apresentado na figura. As hastes de mesma tonalidade e espessura são congruentes.

![](/midia/enem/2021/q175/604fdc09-c098-44f6-9b6f-002210df4c34.webp)

Com base na proposta apresentada, quantas figuras geométricas planas de cada tipo são formadas pela união das hastes?', 'A', 1.47905, 1.59921, 0.16153, NULL, 'habilidade'),
  -- Questão 176 · MT · Matemática · Aritmética e conjuntos numéricos · H1
  (2021, 176, 2, NULL, 'MT', 'Matemática', 'Aritmética e conjuntos numéricos', 1, 67554, 'O sistema de numeração romano ainda é utilizado na indicação de capítulos e volumes de livros, na designação de séculos e, em ordem cronológica, de papas e reis de mesmo nome. São utilizadas sete letras do alfabeto:  
Quatro fundamentais: I (vale 1); X (vale 10); C (vale 100) e M (vale 1 000).  
Três secundárias: V (vale 5); L (vale 50); e D (vale 500).

As regras para escrever números romanos são:  
1\. Não existe símbolo correspondente ao zero;  
2\. Os símbolos fundamentais podem ser repetidos até três vezes e seus valores são adicionados. Exemplo: XXX = 30;  
3\. Uma letra posta à esquerda de outra de maior valor indica subtração dos respectivos valores. Exemplo: IX = 10 – 1 = 9;  
4\. Uma letra posta à direita de outra de maior valor indica adição dos respectivos valores. Exemplo: XI = 10 + 1 = 11

Em uma cidade europeia há uma placa indicando o ano de sua fundação: MCDLXIX.

Quantos anos de fundação essa cidade comemorará em 2050?', 'D', 1.68298, 1.21252, 0.14575, NULL, 'habilidade'),
  -- Questão 177 · MT · Matemática · Aritmética e conjuntos numéricos · H1
  (2021, 177, 2, NULL, 'MT', 'Matemática', 'Aritmética e conjuntos numéricos', 1, 37576, 'Uma das bases mais utilizadas para representar um número é a base decimal. Entretanto, os computadores trabalham com números na base binária. Nessa base, qualquer número natural é representado usando apenas os algarismos 0 e 1. Por exemplo, as representações dos números 9 e 12, na base binárias, são 1001 e 1100, respectivamente. A operação de adição, na base binária, segue um algoritmo similar ao utilizado na base decimal, como detalhado no quadro:

Por exemplo, na base binária, a soma dos números 10 e 10 é 100, como apresentado:

![](/midia/enem/2021/q177/e82478b8-f2bb-43db-88d0-49359625343c.webp)

Considerando as informações do texto, o resultado da adição 9 + 12 será representado, na base binária, por', 'D', 2.48037, 1.4025, 0.20245, NULL, 'habilidade'),
  -- Questão 178 · MT · Matemática · Aritmética e conjuntos numéricos · H3
  (2021, 178, 2, NULL, 'MT', 'Matemática', 'Aritmética e conjuntos numéricos', 3, 30836, 'Uma unidade de medida comum usada para a expressar áreas de terrenos de grandes dimensões é o hectare, que equivale a 10 000 m². Um fazendeiro decide fazer um loteamento utilizando 3 hectares de sua fazenda, dos quais 0,9 hectare será usado para a construção de ruas e calçadas e o restante será dividido em terrenos com área de 300 m² cada um. Os 20 primeiros terrenos vendidos terão preços promocionais de R$ 20 000,00 cada, e os demais, R$ 30 000,00 cada.

Nas condições estabelecidas, o valor total, em real, obtido, pelo fazendeiro com a venda de todos os terrenos será igual a', 'C', 3.29525, 1.21452, 0.20483, NULL, 'habilidade'),
  -- Questão 179 · MT · Matemática · Aritmética e conjuntos numéricos · H2
  (2021, 179, 2, NULL, 'MT', 'Matemática', 'Aritmética e conjuntos numéricos', 2, 117923, 'Uma pessoa produzirá uma fantasia utilizando como materiais: 2 tipos de tecidos diferentes e 5 tipos distintos de pedras ornamentais. Essa pessoa tem à sua disposição 6 tecidos diferentes e 15 pedras ornamentais distintas.

A quantidade de fantasias com materiais diferentes que podem ser produzidas é representada pela expressão', 'A', 2.75345, 1.87459, 0.13839, NULL, 'habilidade'),
  -- Questão 180 · MT · Matemática · Aritmética e conjuntos numéricos · H3
  (2021, 180, 2, NULL, 'MT', 'Matemática', 'Aritmética e conjuntos numéricos', 3, 24895, 'Os diretores de uma escola precisam construir um laboratório para uso dos alunos. Há duas possibilidades:

(i) um laboratório do tipo A, com capacidade para 100 usuário, a um custo de 180 mil reais e gastos de 60 mil reais por ano para manutenção;

(ii) um laboratório do tipo B, com capacidade para 80 usuários, a um custo de 120 mil reais e gastos com manutenção de 16 mil reais por ano.

Considera-se que, em qualquer caso, o laboratório implantado será utilizado na totalidade de sua capacidade.

A economia da escola, na utilização de um laboratório tipo B, em vez de um laboratório tipo A, num período de 4 anos, por usuário, será de', 'B', 1.78096, 1.71637, 0.13024, NULL, 'habilidade')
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
  (2021, 1, 'espanhol', 'A', 'Ressaltar a atração do entrevistado por questões misticas.'),
  (2021, 1, 'espanhol', 'B', 'Divulgar a comoção das elites com as obras do entrevistado.'),
  (2021, 1, 'espanhol', 'C', 'Salientar o compromisso do entrevistado com as questões sociais.'),
  (2021, 1, 'espanhol', 'D', 'Mostrar a atualidade das bras poéticas e teatrais do entrevistado.'),
  (2021, 1, 'espanhol', 'E', 'Criticar o interesse do entrevistado por particularidades da vida humana.'),
  (2021, 2, 'espanhol', 'A', 'Variação linguística do espanhol.'),
  (2021, 2, 'espanhol', 'B', 'Sujeira dos livros de literatura.'),
  (2021, 2, 'espanhol', 'C', 'Distintas maneiras de acolher do mexicano.'),
  (2021, 2, 'espanhol', 'D', 'Orientações sobre a limpeza das casas dos espanhóis.'),
  (2021, 2, 'espanhol', 'E', 'Dificuldades de comunicação entre patrão e empregada.'),
  (2021, 3, 'espanhol', 'A', 'Oferecer recursos com funções múltiplas.'),
  (2021, 3, 'espanhol', 'B', 'Reunir usuários com ideias semelhantes.'),
  (2021, 3, 'espanhol', 'C', 'Divulgar informação instantânea.'),
  (2021, 3, 'espanhol', 'D', 'Organizar movimentos sociais.'),
  (2021, 3, 'espanhol', 'E', 'Assumir utilidade jurídica.'),
  (2021, 4, 'espanhol', 'A', 'Enfatizar a ação do tempo sobre a personagem.'),
  (2021, 4, 'espanhol', 'B', 'Descrever a objetificação do ambiente.'),
  (2021, 4, 'espanhol', 'C', 'Expor a anacronia da personagem'),
  (2021, 4, 'espanhol', 'D', 'Caracterizar o espaço do conto.'),
  (2021, 4, 'espanhol', 'E', 'Narrar a perenidade da velhice'),
  (2021, 5, 'espanhol', 'A', 'Constatação do ser humano como o responsável pela condição caótica do mundo.'),
  (2021, 5, 'espanhol', 'B', 'Apelo à religiosidade diante das dificuldades enfrentadas pela humanidade.'),
  (2021, 5, 'espanhol', 'C', 'Indignação dos trabalhadores em face das injustiças sociais.'),
  (2021, 5, 'espanhol', 'D', 'Veiculação de informações trágicas pelos telejornais.'),
  (2021, 5, 'espanhol', 'E', 'Manipulação das notícias difundidas pelas mídias.'),
  (2021, 6, NULL, 'A', 'A descrição da velocidade do asteroide.'),
  (2021, 6, NULL, 'B', 'A recorrência de formulações hipotéticas.'),
  (2021, 6, NULL, 'C', 'A referência à opinião dos astrônomos.'),
  (2021, 6, NULL, 'D', 'A utilização da locução adverbial "no mínimo".'),
  (2021, 6, NULL, 'E', 'A comparação com a distância da Lua à Terra.'),
  (2021, 7, NULL, 'A', 'Contrapõe características da escrita e da fala.'),
  (2021, 7, NULL, 'B', 'Ironiza a comunicação fora da norma-padrão.'),
  (2021, 7, NULL, 'C', 'Substitui regionalismos por registros formais.'),
  (2021, 7, NULL, 'D', 'Valoriza o uso de variedades populares.'),
  (2021, 7, NULL, 'E', 'Defende novas regras gramaticais.'),
  (2021, 8, NULL, 'A', 'Originalidade da iniciativa de homenagem à vida vida e à obra de Luiz Gonzaga.'),
  (2021, 8, NULL, 'B', 'Falta de concorrentes ao prêmio de uma das associações mais antigas do mundo.'),
  (2021, 8, NULL, 'C', 'Proeza da premiação de uma história ambientada no interior do Nordeste brasileiro.'),
  (2021, 8, NULL, 'D', 'Escassez de investimentos para a produção cinematográfica independente no país.'),
  (2021, 8, NULL, 'E', 'Importância da parceria entre brasileiros e britânicos para a realização das filmagens'),
  (2021, 9, NULL, 'A', 'À menção a enfermidades que indicam falta de cuidado pessoal.'),
  (2021, 9, NULL, 'B', 'À referência a profissões já extintas que caracterizam a vida no campo.'),
  (2021, 9, NULL, 'C', 'Aos nomes de personagens que acentuam aspectos de sua personalidade.'),
  (2021, 9, NULL, 'D', 'Ao emprego de ditados populares que resgatam memórias e saberes coletivos.'),
  (2021, 9, NULL, 'E', 'Às descrições de costumes regionais que desmistificam crenças e superstições.'),
  (2021, 10, NULL, 'A', '"[...] do estreante em longa-metragens László Nemes, vencedor do Grande Prêmio do Júri no último Festival de Cannes".'),
  (2021, 10, NULL, 'B', '"Ele é Saul (Géza Rohring), um dos encarregados de conduzir as execuções de judeus [...]".'),
  (2021, 10, NULL, 'C', '"[...] a câmera está o tempo todo com o personagem, seja por sobre seus ombros, seja como um close [...]".'),
  (2021, 10, NULL, 'D', '"Saul percorre diferentes divisões de Auschwitz à procura de um rabino que possa conduzir o enterro da criança [...]".'),
  (2021, 10, NULL, 'E', '"[...] premiar uma abordagem tão ousada e radical como Son of Saul não deixaria de ser um passo à frente dos votantes".'),
  (2021, 11, NULL, 'A', 'Remetem à violência física e simbólica contra os povos escravizados.'),
  (2021, 11, NULL, 'B', 'Valorizam as influências da cultura africana sobre a música nacional.'),
  (2021, 11, NULL, 'C', 'Relativizam o sincretismo constitutivo das práticas religiosas brasileiras.'),
  (2021, 11, NULL, 'D', 'Narram os infortúnios da relação amorosa entre membros de classes sociais diferentes.'),
  (2021, 11, NULL, 'E', 'Problematizam as diferentes visões de mundo na sociedade durante o período colonial.'),
  (2021, 12, NULL, 'A', 'A estimular denúncias de maus-tratos contra animais.'),
  (2021, 12, NULL, 'B', 'Desvincular o conceito de descarte da ideia de negligência.'),
  (2021, 12, NULL, 'C', 'Incentivar campanhas de adoção de animais em situação de rua.'),
  (2021, 12, NULL, 'D', 'Sensibilizar o público em relação ao abandono de animais domésticos.'),
  (2021, 12, NULL, 'E', 'Alertar a população sobre as sanções legais acerca de uma prática criminosa.'),
  (2021, 13, NULL, 'A', 'Reforçar a luta por direitos civis.'),
  (2021, 13, NULL, 'B', 'Explicitar a autonomia feminina.'),
  (2021, 13, NULL, 'C', 'Ironizar as condições de igualdade.'),
  (2021, 13, NULL, 'D', 'Estimular a abdicação da vida social.'),
  (2021, 13, NULL, 'E', 'Criticar as obrigações de maternidade.'),
  (2021, 14, NULL, 'A', 'A ilha de Lanzarote, localizada no arquipélago das Canárias, com vocação para o turismo.'),
  (2021, 14, NULL, 'B', 'As muitas vidas perdidas nas travessias marítimas em embarcações precárias ao longo dos séculos.'),
  (2021, 14, NULL, 'C', 'A inovação relativa à construção de um museu no fundo do mar, que só pode ser visitado por mergulhadores.'),
  (2021, 14, NULL, 'D', 'A construção do museu submarino como um memorial para as centenas de imigrantes mortos nas travessias pelo mar.'),
  (2021, 14, NULL, 'E', 'A arte como perpetuadora de episódios marcantes da humanidade de que têm de ser relembrados para que não tomem a acontecer.'),
  (2021, 15, NULL, 'A', 'Pouca complexidade musical das composições ajustadas ao gosto do grande público.'),
  (2021, 15, NULL, 'B', 'Prevalência de referências musicais africanas no imaginário da população brasileira.'),
  (2021, 15, NULL, 'C', 'Incipiente atribuição de prestígio social a músicas instrumentais feitas para a dança.'),
  (2021, 15, NULL, 'D', 'Tensa relação entre o erudito e o popular na constituição da música brasileira.'),
  (2021, 15, NULL, 'E', 'Importância atribuída à música clássica a sociedade brasileira do século XIX.'),
  (2021, 16, NULL, 'A', 'Adverte sobre os riscos que o ritmo acelerado da vida oferece.'),
  (2021, 16, NULL, 'B', 'Exemplifica o fato criticado no texto com uma situação concreta.'),
  (2021, 16, NULL, 'C', 'Contrapõe situações de aceleração e de serenidade na vida das pessoas.'),
  (2021, 16, NULL, 'D', 'Questiona o clichê sobre a rapidez e a aceleração da vida moderna'),
  (2021, 16, NULL, 'E', 'Apresenta soluções para a cultura da correria que as pessoas vivenciam hoje.'),
  (2021, 17, NULL, 'A', 'Responsabilização dos jogadores negros pela derrota na final da Copa de 1950.'),
  (2021, 17, NULL, 'B', 'Projeção mundial da nação por um esporte antes destinados aos pobres.'),
  (2021, 17, NULL, 'C', 'Depreciação de um esporte associado a marginalidade.'),
  (2021, 17, NULL, 'D', 'Interdição da palavra "racismo" no contexto esportivo.'),
  (2021, 17, NULL, 'E', 'Atitude contestadora de um "jogador-problema".'),
  (2021, 18, NULL, 'A', 'Exaltação do retrato fiel da beleza feminina.'),
  (2021, 18, NULL, 'B', 'Tematização da fragilidade humana diante da morte.'),
  (2021, 18, NULL, 'C', 'Ressignificação de obras do cânone literário nacional.'),
  (2021, 18, NULL, 'D', 'Representação dramática e idealizada do corpo da índia.'),
  (2021, 18, NULL, 'E', 'Oposição entre a condição humana e a natureza primitiva.'),
  (2021, 19, NULL, 'A', 'Fomentaram as relações sociais entre as crianças.'),
  (2021, 19, NULL, 'B', 'Tornaram o lazer uma prática difundida entre as crianças.'),
  (2021, 19, NULL, 'C', 'Incentivaram a criação de novos espaços para se divertir.'),
  (2021, 19, NULL, 'D', 'Promoveram uma vivência corporal menor ativa.'),
  (2021, 19, NULL, 'E', 'Contribuíram para o aumento do tempo dedicado para brincar.'),
  (2021, 20, NULL, 'A', 'Adotar uma perspectiva conceitual como contraposição à tradição de grandes espetáculos.'),
  (2021, 20, NULL, 'B', 'Criar novas formas de financiamento ao utilizar a internet para divulgação das apresentações'),
  (2021, 20, NULL, 'C', 'Privilegiar movimentos gerados por computação gráfica, com a substituição do palco pela tela.'),
  (2021, 20, NULL, 'D', 'Produzir uma arte multimodal, com o intuito de ampliar as possibilidades de expressão estética'),
  (2021, 20, NULL, 'E', 'Redefinir a extensão e o propósito do espetáculo para adaptá-lo ao perfil de diferentes usuários'),
  (2021, 21, NULL, 'A', 'Manter os estoques de água doce.'),
  (2021, 21, NULL, 'B', 'Utilizar a água superficial para o consumo.'),
  (2021, 21, NULL, 'C', 'Repor os estoques de água doce em regiões áridas.'),
  (2021, 21, NULL, 'D', 'Reduzir as taxas de precipitação e evaporação da água.'),
  (2021, 21, NULL, 'E', 'Equalizar a distribuição de água doce nas diferentes regiões'),
  (2021, 22, NULL, 'A', 'A escolha de "você" ou de "tu" está condicionada à idade da pessoa que usa o pronome.'),
  (2021, 22, NULL, 'B', 'A possibilidade de se usar tanto "tu" quanto "você" caracteriza a diversidade da língua.'),
  (2021, 22, NULL, 'C', 'O pronome "tu" tem sido empregado em situações informais por todo o país.'),
  (2021, 22, NULL, 'D', 'A ocorrência simultânea de "tu" e de "você" evidencia a inexistência da distinção entre níveis de formalidade.'),
  (2021, 22, NULL, 'E', 'O emprego de "você" em documentos escritos demonstra que a língua tende a se manter inalterada.'),
  (2021, 23, NULL, 'A', 'A composição da coreografia foi influenciada pela escolha do figurino.'),
  (2021, 23, NULL, 'B', 'A criação artística é beneficiada pelo encontro de modelos oriundos de diferentes realidades socioculturais.'),
  (2021, 23, NULL, 'C', 'A variação entre os modos de dançar uma mesma música evidencia a hierarquia que marca manifestações artísticas.'),
  (2021, 23, NULL, 'D', 'A formação erudita à qual o dançarino não teve acesso, resulta em artistas que só conhecem a estética da arte popular.'),
  (2021, 23, NULL, 'E', 'A interpretação, por homens, de coreografias originalmente concebidas para mulheres exige uma adaptação complexa.'),
  (2021, 24, NULL, 'A', 'Buscam perpetuar visões do senso comum.'),
  (2021, 24, NULL, 'B', 'Trazem à tona atitudes de um estado de exceção.'),
  (2021, 24, NULL, 'C', 'Promovem a interlocução com grupos silenciados.'),
  (2021, 24, NULL, 'D', 'Inspiram o sentimento de justiça por meio da empatia.'),
  (2021, 24, NULL, 'E', 'Recorrem ao absurdo como forma de traduzir a realidade.'),
  (2021, 25, NULL, 'A', 'Ironizar atitudes e ideias xenofóbicas.'),
  (2021, 25, NULL, 'B', 'Conferir à narrativa um tom anedótico.'),
  (2021, 25, NULL, 'C', 'Dissimular o ponto de vista do narrador.'),
  (2021, 25, NULL, 'D', 'Acentuar a hostilidade das personagens.'),
  (2021, 25, NULL, 'E', 'Exaltar relações de poder estereotipadas.'),
  (2021, 26, NULL, 'A', '"Os velho papéis" e "É assim".'),
  (2021, 26, NULL, 'B', '"algo novo" e "sobre o qual."'),
  (2021, 26, NULL, 'C', '"um nome antiga" e "Por exemplo."'),
  (2021, 26, NULL, 'D', '"O gigante do Brasil" e "O Pedro mencionado."'),
  (2021, 26, NULL, 'E', '"o imperador Dom Pedro II" e "O bruxo do Cosme Velho".'),
  (2021, 27, NULL, 'A', 'Aparecem definidos nas linhas retas dos objetos.'),
  (2021, 27, NULL, 'B', 'Expressam o desenho rebuscado por meio das linhas.'),
  (2021, 27, NULL, 'C', 'Mostram a expressão assimétrica das linhas curvas suaves.'),
  (2021, 27, NULL, 'D', 'Apontam a unidade de matéria-prima utilizada em sua fabricação.'),
  (2021, 27, NULL, 'E', 'Surgem na simplificação das informação visuais de cada composição.'),
  (2021, 28, NULL, 'A', 'Buscam oferecer mais privacidade.'),
  (2021, 28, NULL, 'B', 'Assimilam os comportamentos dos usuários.'),
  (2021, 28, NULL, 'C', 'Promovem maior interação em ambientes virtuais.'),
  (2021, 28, NULL, 'D', 'Oferecem mais facilidades para obter cada vez mais lucro.'),
  (2021, 28, NULL, 'E', 'Evoluem para ficar mais parecidas umas com as outras.'),
  (2021, 29, NULL, 'A', 'Buscarem fontes de informação comprometidas com a verdade.'),
  (2021, 29, NULL, 'B', 'Privilegiarem notícias veiculadas em jornais de grande circulação.'),
  (2021, 29, NULL, 'C', 'Adotarem uma postura crítica em relação às informações recebidas.'),
  (2021, 29, NULL, 'D', 'Questionarem a prática jornalística anterior ao surgimento da internet.'),
  (2021, 29, NULL, 'E', 'Valorizarem reportagem redigidas com imparcialidade diante dos fatos.'),
  (2021, 30, NULL, 'A', 'Contestar o ensino de regras em detrimento do conteúdo das informações.'),
  (2021, 30, NULL, 'B', 'Resgatar valores patrióticos relacionados às tradições da língua portuguesa.'),
  (2021, 30, NULL, 'C', 'Adotar uma perspectiva complacente em relação aos desvios gramaticais.'),
  (2021, 30, NULL, 'D', 'Invalidar os usos da língua pautados pelos preceitos da gramática normativa.'),
  (2021, 30, NULL, 'E', 'Desconsiderar diferentes níveis de formalidade nas situações de comunicação.'),
  (2021, 31, NULL, 'A', 'Contribuíram para a democratização do skate.'),
  (2021, 31, NULL, 'B', 'Evidenciaram as demandas comerciais dos skatistas.'),
  (2021, 31, NULL, 'C', 'Definiram a carreira de skatista profissional.'),
  (2021, 31, NULL, 'D', 'Permitiram que a prática social do skate substituísse o surfe.'),
  (2021, 31, NULL, 'E', 'Indicaram a autonomia dos praticantes de skate.'),
  (2021, 32, NULL, 'A', 'Mensagem, elevando-a à categoria de objeto estético do mundo das artes.'),
  (2021, 32, NULL, 'B', 'Código, transformando a linguagem utilizada no texto na própria temática abordada.'),
  (2021, 32, NULL, 'C', 'Contexto, fazendo das informações presentes no texto seu aspecto essencial.'),
  (2021, 32, NULL, 'D', 'Enunciador, buscando expressar sua atitude em relação ao conteúdo do enunciado.'),
  (2021, 32, NULL, 'E', 'Interlocutor, considerando-o responsável pelo direcionamemento dado à narrativa pelo enunciador.'),
  (2021, 33, NULL, 'A', 'Função de apresentação do livro.'),
  (2021, 33, NULL, 'B', 'Apelo emocional apoiado nas imagens.'),
  (2021, 33, NULL, 'C', 'Descrição do processo criativo da autora.'),
  (2021, 33, NULL, 'D', 'Referência à mescla dos trabalhos manual e digital.'),
  (2021, 33, NULL, 'E', 'Uso de elementos gráficos voltados para o público-alvo.'),
  (2021, 34, NULL, 'A', 'Divulgar informações científicas sobre o uso indiscriminado de aparelhos celulares.'),
  (2021, 34, NULL, 'B', 'Influenciar o leitor a mudar atitudes e hábitos considerados prejudicados às crianças.'),
  (2021, 34, NULL, 'C', 'Relacionar o uso da tecnologia aos efeitos decorrentes da falta de exercícios físicos.'),
  (2021, 34, NULL, 'D', 'Indicar medidas eficazes para desestimular a utilização de telefones pelo público infantil.'),
  (2021, 34, NULL, 'E', 'Sugerir aos pais e responsáveis a subtituição de dispositivos mpoveis por atividades lúdicas.'),
  (2021, 35, NULL, 'A', 'Encontra um modo de dignificar-se na prática da caridade.'),
  (2021, 35, NULL, 'B', 'Preserva a aparência jovem conforme seu estilo de vida.'),
  (2021, 35, NULL, 'C', 'Condiciona seu bem-estar à estabilidade do casamento.'),
  (2021, 35, NULL, 'D', 'Tem sua identidade e seu lugar referendados pelo homem.'),
  (2021, 35, NULL, 'E', 'Renuncia à sua participação no mercado de trabalho.'),
  (2021, 36, NULL, 'A', 'Empobrecimento do valor artístico pela combinação de diferentes matérias-primas.'),
  (2021, 36, NULL, 'B', 'Reposicionamento estético de objetos por meio da mudança de função.'),
  (2021, 36, NULL, 'C', 'Convite aos espectadores para interagir e completar obras inacabadas.'),
  (2021, 36, NULL, 'D', 'Militância com temas da ecologia que marcam o continente africano.'),
  (2021, 36, NULL, 'E', 'Realidade precária de suas condições de produção artística.'),
  (2021, 37, NULL, 'A', 'Ironizar a incorporação de ideias e atitudes conformistas.'),
  (2021, 37, NULL, 'B', 'Convencer o público sobre a importância dos deveres cívicos.'),
  (2021, 37, NULL, 'C', 'Relacionar o discurso religioso à resolução de problemas sociais.'),
  (2021, 37, NULL, 'D', 'Questionar o valor atribuído pela população às festas populares.'),
  (2021, 37, NULL, 'E', 'Defender uma postura coletiva indiferente aos valores dominantes.'),
  (2021, 38, NULL, 'A', 'Ceticismo quanto à possibilidade do reencontro.'),
  (2021, 38, NULL, 'B', 'Tédio provocado pela distância física do ser amado.'),
  (2021, 38, NULL, 'C', 'Sonho de autorrealização desenhado pela memória.'),
  (2021, 38, NULL, 'D', 'Julgamento implícito das atitudes de quem se afasta.'),
  (2021, 38, NULL, 'E', 'Questionamento sobre o significado do amor ausente.'),
  (2021, 39, NULL, 'A', '"falação" e "pros bailes".'),
  (2021, 39, NULL, 'B', '"você" e "teatro de revista".'),
  (2021, 39, NULL, 'C', '"perfeito" e "Carnaval".'),
  (2021, 39, NULL, 'D', '''bebe bem" e "oculista"'),
  (2021, 39, NULL, 'E', '"curar e "falso moralista".'),
  (2021, 40, NULL, 'A', 'Irônica quanto aos efeitos do abandono familiar.'),
  (2021, 40, NULL, 'B', 'Resignada em face dos métodos terapêuticos em vigor.'),
  (2021, 40, NULL, 'C', 'Alimentada pela imersão lírica no espaço da segregação.'),
  (2021, 40, NULL, 'D', 'Inspirada pelo universo pouco conhecido da mente humana.'),
  (2021, 40, NULL, 'E', 'Demarcada por uma linguagem alinhada à busca da lucidez.'),
  (2021, 41, NULL, 'A', 'Revela a intenção de isolar-se em seu espaço.'),
  (2021, 41, NULL, 'B', 'Simboliza a beleza e o esplendor da natureza.'),
  (2021, 41, NULL, 'C', 'Experimenta a fusão de percepções sensoriais.'),
  (2021, 41, NULL, 'D', 'Metaforiza a conquista de sua plena realização.'),
  (2021, 41, NULL, 'E', 'Expressa uma visão de mundo mística e espiritualizada.'),
  (2021, 42, NULL, 'A', 'Realização de exercícios físicos sistemáticos e excessivos.'),
  (2021, 42, NULL, 'B', 'Utilização de medicamentos e produtos estéticos.'),
  (2021, 42, NULL, 'C', 'Educação do gesto, da vontade e do comportamento.'),
  (2021, 42, NULL, 'D', 'Construção de espaços para vivência de práticas corporais.'),
  (2021, 42, NULL, 'E', 'Promoção de novas experiências de movimento humano no lazer.'),
  (2021, 43, NULL, 'A', 'Sugerir a impossibilidade de manutenção dos afetos.'),
  (2021, 43, NULL, 'B', 'Revelar os corpos marcados pela brutalidade colonial.'),
  (2021, 43, NULL, 'C', 'Representar o abatimento diante da desumanidade vivida.'),
  (2021, 43, NULL, 'D', 'Acentuar a resistência identitária dos povos escravizados.'),
  (2021, 43, NULL, 'E', 'Expor os sujeitos alijados de sua ancestralidade pelo exílio.'),
  (2021, 44, NULL, 'A', 'Campanhas políticas.'),
  (2021, 44, NULL, 'B', 'Anúncios publicitários.'),
  (2021, 44, NULL, 'C', 'Notícias de apelo popular.'),
  (2021, 44, NULL, 'D', 'Informações não fidedignas.'),
  (2021, 44, NULL, 'E', 'Serviços de utilidade pública.'),
  (2021, 45, NULL, 'A', 'Atribuir o desconhecimento da obra de Aberl Ferreira ao ensino de música nas escolas.'),
  (2021, 45, NULL, 'B', 'Reivindicar mais investimentos estatais para a preservação do acervo musical nacional.'),
  (2021, 45, NULL, 'C', 'Destacar a relevância histórica e a riqueza estética do choro no cenário musical brasileiro'),
  (2021, 45, NULL, 'D', 'Apresentar ao leitor dados biográficos pouco conhecidos sobre a trajetória de Abel Ferreira.'),
  (2021, 45, NULL, 'E', 'Constatar a impopularidade do choro diante da preferência do público por músicas populares.'),
  (2021, 46, NULL, 'A', 'Proteção da vida privada.'),
  (2021, 46, NULL, 'B', 'Ampliação de atividades extras.'),
  (2021, 46, NULL, 'C', 'Elevação de tapas burocráticas.'),
  (2021, 46, NULL, 'D', 'Diversificação do lazer recreativo.'),
  (2021, 46, NULL, 'E', 'Desobrigação de afazeres domésticos.'),
  (2021, 47, NULL, 'A', 'Ideologia do mérito.'),
  (2021, 47, NULL, 'B', 'Direito de nascimento.'),
  (2021, 47, NULL, 'C', 'Eficácia da legislação'),
  (2021, 47, NULL, 'D', 'Ganho das financeiras.'),
  (2021, 47, NULL, 'E', 'Eficiência dos mercados.'),
  (2021, 48, NULL, 'A', 'Espécies nativas ameaçadas.'),
  (2021, 48, NULL, 'B', 'Cadeias econômicas autônomas.'),
  (2021, 48, NULL, 'C', 'Estruturas fundiárias tradicionais.'),
  (2021, 48, NULL, 'D', 'Elementos ambientais singulares.'),
  (2021, 48, NULL, 'E', 'Mercados consumidores internos.'),
  (2021, 49, NULL, 'A', 'Ampliação do comércio de imagens sacras.'),
  (2021, 49, NULL, 'B', 'Substituição de materiais de valor artístico.'),
  (2021, 49, NULL, 'C', 'Políticas de conservação de bens culturais.'),
  (2021, 49, NULL, 'D', 'Defesa da privatização de sítios arqueológicos.'),
  (2021, 49, NULL, 'E', 'Medidas de salvaguarda de peças museológicas.'),
  (2021, 50, NULL, 'A', 'Exercício pleno da cidadania.'),
  (2021, 50, NULL, 'B', 'Divisão internacional do trabalho.'),
  (2021, 50, NULL, 'C', 'Gestão empresarial do toyotismo.'),
  (2021, 50, NULL, 'D', 'Concepção sustentável da economia.'),
  (2021, 50, NULL, 'E', 'Protecionismo alfandegário dos Estados.'),
  (2021, 51, NULL, 'A', 'Distribuição equitativa do abastecimento.'),
  (2021, 51, NULL, 'B', 'Monitoramento do fornecimento urbano.'),
  (2021, 51, NULL, 'C', 'Racionamento da capacidade fluvial.'),
  (2021, 51, NULL, 'D', 'Revitalização gradativa de solos.'),
  (2021, 51, NULL, 'E', 'Geração de produtos recicláveis.'),
  (2021, 52, NULL, 'A', 'Estabelecer jurisdição conciliadora.'),
  (2021, 52, NULL, 'B', 'Compartilhar negócios marítimos.'),
  (2021, 52, NULL, 'C', 'Fomentar políticas higienistas.'),
  (2021, 52, NULL, 'D', 'Manter a proibição comercial.'),
  (2021, 52, NULL, 'E', 'Promover o negócio familiar.'),
  (2021, 53, NULL, 'A', 'Alianças afetivas conectadas a ritual matrimonial. B Práticas místicas associadas a patrimônio cultural. © Manifestações teatrais atreladas a imaginário político. d Narrativas filmicas relacionadas às intempéries climáticas. © Argumentações literárias interligadas às catástrofes ambientais.'),
  (2021, 53, NULL, 'B', 'Práticas místicas associadas a patrimônio cultural. Manifestações teatrais atreladas a imaginário político. d Narrativas filmicas relacionadas às intempéries climáticas. © Argumentações literárias interligadas às catástrofes ambientais.'),
  (2021, 53, NULL, 'C', 'Manifestações teatrais atreladas a imaginário político.'),
  (2021, 53, NULL, 'D', 'Narrativas filmicas relacionadas às intempéries climáticas.'),
  (2021, 53, NULL, 'E', 'Argumentações literárias interligadas às catástrofes ambientais.'),
  (2021, 54, NULL, 'A', 'Operacionalização da tarefa laboral.'),
  (2021, 54, NULL, 'B', 'Capacitação de profissionais liberais.'),
  (2021, 54, NULL, 'C', 'Fragilização das relações de trabalho.'),
  (2021, 54, NULL, 'D', 'Hierarquização dos cargos executivos.'),
  (2021, 54, NULL, 'E', 'Aplicação dos conhecimentos da ciência.'),
  (2021, 55, NULL, 'A', 'A ascensão social e burocracia estatal.'),
  (2021, 55, NULL, 'B', 'Miscigenação étnica e limites fronteiriços.'),
  (2021, 55, NULL, 'C', 'Desqualificação profissional e ação policial.'),
  (2021, 55, NULL, 'D', 'Instabilidade financeira e crises econômicas.'),
  (2021, 55, NULL, 'E', 'Desenraizamento cultural e insegurança legal.'),
  (2021, 56, NULL, 'A', 'Afirmação da igualdade de gênero.'),
  (2021, 56, NULL, 'B', 'Transformação dos espaços de lazer.'),
  (2021, 56, NULL, 'C', 'Superação do pensamento patriarcal.'),
  (2021, 56, NULL, 'D', 'Incorporação das estratificações sociais.'),
  (2021, 56, NULL, 'E', 'Substituição das atividades domésticas.'),
  (2021, 57, NULL, 'A', 'Políticas estatais de divulgação.'),
  (2021, 57, NULL, 'B', 'Incentivos controlados de consumo.'),
  (2021, 57, NULL, 'C', 'Prescrições coletivas de organização.'),
  (2021, 57, NULL, 'D', 'Mecanismos subjetivos de identificação.'),
  (2021, 57, NULL, 'E', 'Repressões racionalizadas do narcisismo.'),
  (2021, 58, NULL, 'A', 'Manutenção dos modos de convívio social.'),
  (2021, 58, NULL, 'B', 'Preservação da essência do espaço público.'),
  (2021, 58, NULL, 'C', 'Ampliação das normas de controle ambiental'),
  (2021, 58, NULL, 'D', 'Flexibilização das regras de participação política.'),
  (2021, 58, NULL, 'E', 'Alteração da organização da paisagem geográfica.'),
  (2021, 59, NULL, 'A', 'Técnica científica.'),
  (2021, 59, NULL, 'B', 'Experiência perceptiva.'),
  (2021, 59, NULL, 'C', 'Negação das tradições.'),
  (2021, 59, NULL, 'D', 'Padronização das culturas.'),
  (2021, 59, NULL, 'E', 'Uniformização das informações.'),
  (2021, 60, NULL, 'A', 'Militância política.'),
  (2021, 60, NULL, 'B', 'Passividade social.'),
  (2021, 60, NULL, 'C', 'Altruísmo religioso.'),
  (2021, 60, NULL, 'D', 'Autocontrole moral.'),
  (2021, 60, NULL, 'E', 'Inconformismo eleitoral.'),
  (2021, 61, NULL, 'A', 'Intensificação da participação na competividade global.'),
  (2021, 61, NULL, 'B', 'Contenção da especulação no mercado imobiliário.'),
  (2021, 61, NULL, 'C', 'Democratização da habitação popular.'),
  (2021, 61, NULL, 'D', 'Valorização das funções tradicionais.'),
  (2021, 61, NULL, 'E', 'Priorização da gestão participativa.'),
  (2021, 62, NULL, 'A', 'Barateamento da cesta básica.'),
  (2021, 62, NULL, 'B', 'Retorno à estatização econômica.'),
  (2021, 62, NULL, 'C', 'Ampliação do poder de consumo.'),
  (2021, 62, NULL, 'D', 'Subordinação aos fluxos globais.'),
  (2021, 62, NULL, 'E', 'Incentivo à política de modernização.'),
  (2021, 63, NULL, 'A', 'Escassez de incentivo cultural.'),
  (2021, 63, NULL, 'B', 'Rompimento de vínculos locais.'),
  (2021, 63, NULL, 'C', 'Carência de investimento financeiro.'),
  (2021, 63, NULL, 'D', 'Estabelecimento de práticas agroecológicas.'),
  (2021, 63, NULL, 'E', 'Enriquecimento das comunidades autóctones.'),
  (2021, 64, NULL, 'A', 'Ameaças de extinção social.'),
  (2021, 64, NULL, 'B', 'Políticas de incentivos estatais.'),
  (2021, 64, NULL, 'C', 'Relações de natureza arbitrária.'),
  (2021, 64, NULL, 'D', 'Valorações de conexões simétricas.'),
  (2021, 64, NULL, 'E', 'Hierarquizações de origem biológica.'),
  (2021, 65, NULL, 'A', 'Conceito de luta de classes.'),
  (2021, 65, NULL, 'B', 'Alicerce da ideia de mais-valia.'),
  (2021, 65, NULL, 'C', 'Fundamentos do método científico.'),
  (2021, 65, NULL, 'D', 'Paradigmas do processo indagativo.'),
  (2021, 65, NULL, 'E', 'Domínios do fetichismo da mercadoria.'),
  (2021, 66, NULL, 'A', 'Flexibilização do Código Civil.'),
  (2021, 66, NULL, 'B', 'Promoção da inclusão social.'),
  (2021, 66, NULL, 'C', 'Redução da maioridade penal.'),
  (2021, 66, NULL, 'D', 'Contenção da corrupção política.'),
  (2021, 66, NULL, 'E', 'Expansão do período de reclusão.'),
  (2021, 67, NULL, 'A', 'Correção dos métodos preventivos e das regras sanitárias.'),
  (2021, 67, NULL, 'B', 'Revelação do descaso público e das degradações ambientais.'),
  (2021, 67, NULL, 'C', 'Transformação do imaginário popular e das crenças religiosas.'),
  (2021, 67, NULL, 'D', 'Remodelação dos sistemas políticos e das administrações locais.'),
  (2021, 67, NULL, 'E', 'Reconfiguração dos espaços ocupados e das dinâmicas comunitárias.'),
  (2021, 68, NULL, 'A', 'Enfraquecer as formas de militância política.'),
  (2021, 68, NULL, 'B', 'Abalar a identidade de povos tradicionais.'),
  (2021, 68, NULL, 'C', 'Inserir as comunidades no mercado global.'),
  (2021, 68, NULL, 'D', 'Distanciar os grupos de culturas locais.'),
  (2021, 68, NULL, 'E', 'Angariar o apoio de segmentos étnicos externos.'),
  (2021, 69, NULL, 'A', 'Levantar informações para a preservação da paisagem dos sertões.'),
  (2021, 69, NULL, 'B', 'Controlar o crescimento exponencial da população brasileira.'),
  (2021, 69, NULL, 'C', 'Obter conhecimento científico das diversidades'),
  (2021, 69, NULL, 'D', 'Conter o fluxo migratório do campo para a cidade.'),
  (2021, 69, NULL, 'E', 'Propor a criação de novas unidades da federação.'),
  (2021, 70, NULL, 'A', 'Prática agrícola para a logística nacional.'),
  (2021, 70, NULL, 'B', 'Cultivo de hortaliças para o consumo urbano.'),
  (2021, 70, NULL, 'C', 'Saber tradicional para a conservação ambiental.'),
  (2021, 70, NULL, 'D', 'Criação de gado para o aprimoramento genético.'),
  (2021, 70, NULL, 'E', 'Reflorestamento comercial para a produção orgânica.'),
  (2021, 71, NULL, 'A', 'Ciclo sedimentar.'),
  (2021, 71, NULL, 'B', 'Instabilidade sísmica.'),
  (2021, 71, NULL, 'C', 'Intemperismo biológico.'),
  (2021, 71, NULL, 'D', 'Derramamento basáltico.'),
  (2021, 71, NULL, 'E', 'Compactação superficial.'),
  (2021, 72, NULL, 'A', 'Redução dos impostos municipais.'),
  (2021, 72, NULL, 'B', 'Privatização dos espaços públicos.'),
  (2021, 72, NULL, 'C', 'Adensamento das áreas de comércio.'),
  (2021, 72, NULL, 'D', 'Valorização dos condomínios fechados.'),
  (2021, 72, NULL, 'E', 'Fortalecimento das associações de bairro.'),
  (2021, 73, NULL, 'A', 'Reação popular.'),
  (2021, 73, NULL, 'B', 'Intervenção militar.'),
  (2021, 73, NULL, 'C', 'Abertura democrática.'),
  (2021, 73, NULL, 'D', 'Campanha anticomunista.'),
  (2021, 73, NULL, 'E', 'Radicalização oposicionista.'),
  (2021, 74, NULL, 'A', 'Converter grupos infiéis à religião oficial.'),
  (2021, 74, NULL, 'B', 'Suprimir formas divergentes de interação social.'),
  (2021, 74, NULL, 'C', 'Evitar envolvimento estrangeiro a economia local.'),
  (2021, 74, NULL, 'D', 'Reprimir indivíduos engajados em revoltas nativistas.'),
  (2021, 74, NULL, 'E', 'Controlar manifestações artísticas de comunidades autóctones.'),
  (2021, 75, NULL, 'A', 'Adoção de rituais místicos.'),
  (2021, 75, NULL, 'B', 'Rejeição dos dogmas cristãos.'),
  (2021, 75, NULL, 'C', 'Superação da tradição popular.'),
  (2021, 75, NULL, 'D', 'Imposição da farmacologia nativa.'),
  (2021, 75, NULL, 'E', 'Conjugação de saberes empíricos.'),
  (2021, 76, NULL, 'A', 'Senhores feudais.'),
  (2021, 76, NULL, 'B', 'Movimentos heréticos.'),
  (2021, 76, NULL, 'C', 'Integrantes das Cruzadas.'),
  (2021, 76, NULL, 'D', 'Corporações de ofícios.'),
  (2021, 76, NULL, 'E', 'Universidades medievais.'),
  (2021, 77, NULL, 'A', 'Papel desempenhado pelas instituições de ensino na criação das múltiplas identidades.'),
  (2021, 77, NULL, 'B', 'Controle exercido pelos grupos de imprensa na centralização das esferas administrativas.'),
  (2021, 77, NULL, 'C', 'Abandono sofrido pelas comunidades de docentes na concepção de coletividades políticas.'),
  (2021, 77, NULL, 'D', 'Lugar ocupado pelas associações de acadêmicos no fortalecimento das agremiações estudantis.'),
  (2021, 77, NULL, 'E', 'Protagonismo assumido pelos meios de comunicação no desenvolvimento das nações alfabetizadas.'),
  (2021, 78, NULL, 'A', 'Pluralidade das demandas sociais.'),
  (2021, 78, NULL, 'B', 'Homogeneidade das lutas religiosas.'),
  (2021, 78, NULL, 'C', 'Unicidade das abordagens históricas.'),
  (2021, 78, NULL, 'D', 'Superficialidade dos interesses políticos.'),
  (2021, 78, NULL, 'E', 'Superioridade dos aspectos econômicos.'),
  (2021, 79, NULL, 'A', 'Criação de vilas operárias.'),
  (2021, 79, NULL, 'B', 'Promoção de eventos comunitários.'),
  (2021, 79, NULL, 'C', 'Recuperação de áreas degradas.'),
  (2021, 79, NULL, 'D', 'Incorporação de saberes tradicionais.'),
  (2021, 79, NULL, 'E', 'Importação de mão de obra qualificada.'),
  (2021, 80, NULL, 'A', 'Radicalidade nas agendas de reforma das elites dirigentes.'),
  (2021, 80, NULL, 'B', 'Anomalias na execução dos planos econômicos ortodoxos.'),
  (2021, 80, NULL, 'C', 'Descompassos na construção de quadros institucionais modernos.'),
  (2021, 80, NULL, 'D', 'Ilegitimidade na atuação dos movimentos de representação classista.'),
  (2021, 80, NULL, 'E', 'Vagarosidade na dinâmica de aperfeiçoamento dos programas partidários.'),
  (2021, 81, NULL, 'A', 'Ensino técnico e mercado de trabalho.'),
  (2021, 81, NULL, 'B', 'Acesso à escola e valorização do mérito.'),
  (2021, 81, NULL, 'C', 'Ampliação de vagas e formação de gestores.'),
  (2021, 81, NULL, 'D', 'Disponibilidade de financiamento e pesquisa avançada.'),
  (2021, 81, NULL, 'E', 'Remuneração de professores e extinção do analfabetismo.'),
  (2021, 82, NULL, 'A', 'Escrita epistolar'),
  (2021, 82, NULL, 'B', 'Método dialético'),
  (2021, 82, NULL, 'C', 'Linguagem trágica'),
  (2021, 82, NULL, 'D', 'Explicação fisicalista'),
  (2021, 82, NULL, 'E', 'Suspensão judicativa'),
  (2021, 83, NULL, 'A', 'Pedagogia dos costumes sociais.'),
  (2021, 83, NULL, 'B', 'Imposição das formas de comunicação.'),
  (2021, 83, NULL, 'C', 'Desvalorização dos comportamentos da juventude.'),
  (2021, 83, NULL, 'D', 'Destituição dos valores do matrimônio.'),
  (2021, 83, NULL, 'E', 'Etnografia das celebrações religiosas.'),
  (2021, 84, NULL, 'A', 'Celebrar a história oficial.'),
  (2021, 84, NULL, 'B', 'Estimular a coesão social.'),
  (2021, 84, NULL, 'C', 'Superar a atividade artesanal.'),
  (2021, 84, NULL, 'D', 'Manipular a memória individual.'),
  (2021, 84, NULL, 'E', 'Modernizar o comércio tradicional.'),
  (2021, 85, NULL, 'A', 'Criação de relações de trabalho.'),
  (2021, 85, NULL, 'B', 'Fundação de territórios quilombolas.'),
  (2021, 85, NULL, 'C', 'Suavização da aplicação de normas.'),
  (2021, 85, NULL, 'D', 'Regularização das funções da remuneradas.'),
  (2021, 85, NULL, 'E', 'Constituição de economia de subsistência.'),
  (2021, 86, NULL, 'A', 'Sustentar a unidade essencial do conhecimento.'),
  (2021, 86, NULL, 'B', 'Refutar o elemento fundamental das crenças.'),
  (2021, 86, NULL, 'C', 'Impulsionar o pensamento especulativo.'),
  (2021, 86, NULL, 'D', 'Recepcionar o método experimental.'),
  (2021, 86, NULL, 'E', 'Incentivar a suspensão dos juízos.'),
  (2021, 87, NULL, 'A', 'Combate as práticas sociais de cunho afetivo.'),
  (2021, 87, NULL, 'B', 'Impede o avanço científico no contexto moderno.'),
  (2021, 87, NULL, 'C', 'Associa os cultos pagãos à sacralização da natureza.'),
  (2021, 87, NULL, 'D', 'Condena os modelos filosóficos da Antiguidade Clássica.'),
  (2021, 87, NULL, 'E', 'Consagra a realização humana ao campo transcendental.'),
  (2021, 88, NULL, 'A', 'Exaltação do ritualismo litúrgico.'),
  (2021, 88, NULL, 'B', 'Afirmação do pensamento racional.'),
  (2021, 88, NULL, 'C', 'Desqualificação da atividade laboral.'),
  (2021, 88, NULL, 'D', 'Condenação da alimentação impura.'),
  (2021, 88, NULL, 'E', 'Desvalorização da materialidade corpórea.'),
  (2021, 89, NULL, 'A', 'Norte'),
  (2021, 89, NULL, 'B', 'Sul'),
  (2021, 89, NULL, 'C', 'Leste'),
  (2021, 89, NULL, 'D', 'Oeste'),
  (2021, 89, NULL, 'E', 'Nordeste'),
  (2021, 90, NULL, 'A', 'Valorização do trabalho braçal.'),
  (2021, 90, NULL, 'B', 'Reiteração das hierarquias sociais.'),
  (2021, 90, NULL, 'C', 'Sacralização das atividades laborais.'),
  (2021, 90, NULL, 'D', 'Superação das exclusões econômicas.'),
  (2021, 90, NULL, 'E', 'Ressignificação das heranças religiosas.'),
  (2021, 91, NULL, 'A', '![Alternativa A](/midia/enem/2021/q091/0cd7f916-3dc7-48f8-b5df-b84c91755f2a.webp)'),
  (2021, 91, NULL, 'B', '![Alternativa B](/midia/enem/2021/q091/cade51a2-4217-4ca2-960d-be2ee1e8bd2e.webp)'),
  (2021, 91, NULL, 'C', '![Alternativa C](/midia/enem/2021/q091/560b8732-72e1-4c95-8022-67102ebf31ec.webp)'),
  (2021, 91, NULL, 'D', '![Alternativa D](/midia/enem/2021/q091/6b02a86e-77a0-4ba0-8829-a91c987e4e7b.webp)'),
  (2021, 91, NULL, 'E', '![Alternativa E](/midia/enem/2021/q091/cac9eb61-efc4-42a4-8163-2e4a4c6d2f1e.webp)'),
  (2021, 92, NULL, 'A', 'F1< f2 e v1 < v2.'),
  (2021, 92, NULL, 'B', 'F1 < f2 e v1 = v2.'),
  (2021, 92, NULL, 'C', 'F1< f2 e v1 > v2.'),
  (2021, 92, NULL, 'D', 'F1 > f2 e v1 = v2.'),
  (2021, 92, NULL, 'E', 'F1 > f2 e v1 > v2.'),
  (2021, 93, NULL, 'A', 'Originaram-se do mesmo ancestral que esses animais.'),
  (2021, 93, NULL, 'B', 'Passaram por mutações similares a esses organismos.'),
  (2021, 93, NULL, 'C', 'Observaram esses animais em seus nichos ecológicos.'),
  (2021, 93, NULL, 'D', 'Resultaram de convergência adaptativa com essas espécies.'),
  (2021, 93, NULL, 'E', 'Sobrevivem às pressões seletivas com esses comportamentos'),
  (2021, 94, NULL, 'A', '30 m/s'),
  (2021, 94, NULL, 'B', '35 m/s'),
  (2021, 94, NULL, 'C', '40 m/s'),
  (2021, 94, NULL, 'D', '45 m/s'),
  (2021, 94, NULL, 'E', '50 m/s'),
  (2021, 95, NULL, 'A', '3,9 g.'),
  (2021, 95, NULL, 'B', '31, 2 g.'),
  (2021, 95, NULL, 'C', '62,5 g.'),
  (2021, 95, NULL, 'D', '125,0 g.'),
  (2021, 95, NULL, 'E', '250,0 g.'),
  (2021, 96, NULL, 'A', 'Deleção de G no códon 3.'),
  (2021, 96, NULL, 'B', 'Substituição de C por U no códon 4.'),
  (2021, 96, NULL, 'C', 'Substituição de G por C no códon 6.'),
  (2021, 96, NULL, 'D', 'Substituição de A por G no códon 7.'),
  (2021, 96, NULL, 'E', 'Deleção dos dois primeiros nucleotídeos no códon 5.'),
  (2021, 97, NULL, 'A', 'Redução.'),
  (2021, 97, NULL, 'B', 'Epoxidação.'),
  (2021, 97, NULL, 'C', 'Substituição.'),
  (2021, 97, NULL, 'D', 'Esterificação.'),
  (2021, 97, NULL, 'E', 'Saponificação.'),
  (2021, 98, NULL, 'A', 'Aves, porque a pequena circulação e a grande circulação estão presentes.'),
  (2021, 98, NULL, 'B', 'Répteis, porque a mistura de sangue é minimizada por um metabolismo lento.'),
  (2021, 98, NULL, 'C', 'Crocodilianos, porque a separação dos ventrículos impede a mistura sanguínea.'),
  (2021, 98, NULL, 'D', 'Peixes, porque a circulação é simples, ocorrendo uma passagem única pelo coração.'),
  (2021, 98, NULL, 'E', 'Anfíbios, porque pressões diferenciais isolam temporalmente o sangue venoso do arterial.'),
  (2021, 99, NULL, 'A', 'Irradiação e convecção.'),
  (2021, 99, NULL, 'B', 'Irradiação e irradiação.'),
  (2021, 99, NULL, 'C', 'Condução e irradiação.'),
  (2021, 99, NULL, 'D', 'Convecção e irradiação.'),
  (2021, 99, NULL, 'E', 'Convecção e convecção.'),
  (2021, 100, NULL, 'A', 'Peso dos corpos.'),
  (2021, 100, NULL, 'B', 'Resistência do ar.'),
  (2021, 100, NULL, 'C', 'Massa dos corpos.'),
  (2021, 100, NULL, 'D', 'Densidade dos corpos.'),
  (2021, 100, NULL, 'E', 'Aceleração da gravidade.'),
  (2021, 101, NULL, 'A', '16.'),
  (2021, 101, NULL, 'B', '20.'),
  (2021, 101, NULL, 'C', '25.'),
  (2021, 101, NULL, 'D', '64.'),
  (2021, 101, NULL, 'E', '100.'),
  (2021, 102, NULL, 'A', '![Alternativa A](/midia/enem/2021/q102/35f28219-f7b0-4365-a7fc-58c08c95b366.webp)'),
  (2021, 102, NULL, 'B', '![Alternativa B](/midia/enem/2021/q102/a1addbaa-02a6-44a3-9499-fec69b941fb5.webp)'),
  (2021, 102, NULL, 'C', '![Alternativa C](/midia/enem/2021/q102/cf629285-ed23-44ed-8e08-fa20b10594c2.webp)'),
  (2021, 102, NULL, 'D', '![Alternativa D](/midia/enem/2021/q102/b1484eea-6e7c-4966-93fb-08f6170457d2.webp)'),
  (2021, 102, NULL, 'E', '![Alternativa E](/midia/enem/2021/q102/be16054b-4b26-4819-b0cb-b9f6b17c3f36.webp)'),
  (2021, 103, NULL, 'A', '1'),
  (2021, 103, NULL, 'B', '2'),
  (2021, 103, NULL, 'C', '3'),
  (2021, 103, NULL, 'D', '4'),
  (2021, 103, NULL, 'E', '5'),
  (2021, 104, NULL, 'A', 'Esponjas.'),
  (2021, 104, NULL, 'B', 'Golfinhos.'),
  (2021, 104, NULL, 'C', 'Fitoplâncton.'),
  (2021, 104, NULL, 'D', 'Peixes herbívoros.'),
  (2021, 104, NULL, 'E', 'Algas macroscópicas.'),
  (2021, 105, NULL, 'A', '![Alternativa A](/midia/enem/2021/q105/q105-a.webp)'),
  (2021, 105, NULL, 'B', '![Alternativa B](/midia/enem/2021/q105/687ce5ec-dd77-42de-b36f-2783bcb67736.webp)'),
  (2021, 105, NULL, 'C', '![Alternativa C](/midia/enem/2021/q105/91a18cde-42ad-42f5-862d-b78c16ee7f0a.webp)'),
  (2021, 105, NULL, 'D', '![Alternativa D](/midia/enem/2021/q105/67c0a2c9-deab-456f-8508-1099c98277f8.webp)'),
  (2021, 105, NULL, 'E', '![Alternativa E](/midia/enem/2021/q105/b68b115c-a5ed-4665-99a7-01cdc4305c38.webp)'),
  (2021, 106, NULL, 'A', 'Ótico'),
  (2021, 106, NULL, 'B', 'Funcional'),
  (2021, 106, NULL, 'C', 'De cadeia'),
  (2021, 106, NULL, 'D', 'De posição'),
  (2021, 106, NULL, 'E', 'Geométrico'),
  (2021, 107, NULL, 'A', 'Como a versão a gasolina consegue a maior aceleração, esta é a que desenvolve a maior potência.'),
  (2021, 107, NULL, 'B', 'Como a versão a gasolina atinge a maior valor de energia cinética, esta é a que desenvolve a maior potência.'),
  (2021, 107, NULL, 'C', 'Como a versão a álcool apresenta a maior taxa de variação de energia cinética, esta é a que desenvolve a maior potência.'),
  (2021, 107, NULL, 'D', 'Como ambas as versões apresentam a mesma variação de velocidade no cálculo da aceleração, a potência desenvolvida é a mesma.'),
  (2021, 107, NULL, 'E', 'Como a versão a gasolina fica com o motor trabalhando por mais tempo para atingir os 100 km/h, esta é a que desenvolve a maior potência.'),
  (2021, 108, NULL, 'A', 'Mercúrio'),
  (2021, 108, NULL, 'B', 'Júpiter'),
  (2021, 108, NULL, 'C', 'Urano'),
  (2021, 108, NULL, 'D', 'Saturno'),
  (2021, 108, NULL, 'E', 'Netuno'),
  (2021, 109, NULL, 'A', 'R1 < R2 < R3< R4'),
  (2021, 109, NULL, 'B', 'R2 < R1 < R3< R4'),
  (2021, 109, NULL, 'C', 'R2 < R3 < R1< R4'),
  (2021, 109, NULL, 'D', 'R4 < R1 < R3< R2'),
  (2021, 109, NULL, 'E', 'R4 < R3 < R2< R1'),
  (2021, 110, NULL, 'A', 'Fotossíntese.'),
  (2021, 110, NULL, 'B', 'Fermentação.'),
  (2021, 110, NULL, 'C', 'Quimiossíntese.'),
  (2021, 110, NULL, 'D', 'Respiração aeróbica.'),
  (2021, 110, NULL, 'E', 'Fosforilação oxidativa.'),
  (2021, 111, NULL, 'A', 'Realizar campanhas educativas de sensibilização em bairros vizinhos para fortalecer a coleta seletiva.'),
  (2021, 111, NULL, 'B', 'Filmar parceria com a prefeitura ou cooperativa de catadores para recolhimento dos materiais recicláveis e destinação apropriada.'),
  (2021, 111, NULL, 'C', 'Organizar visitas ao lixão ou aterro local para identificar aspectos importantes sobre a disposição final do lixo.'),
  (2021, 111, NULL, 'D', 'Divulgar na rádio local, no local impresso e nas redes sociais que a escola está realizando a coleta seletiva.'),
  (2021, 111, NULL, 'E', 'Colocar recipientes coletores de lixo reciclável fora da escola para entrega voluntária pela população.'),
  (2021, 112, NULL, 'A', 'Transgenia.'),
  (2021, 112, NULL, 'B', 'Terapia gênica.'),
  (2021, 112, NULL, 'C', 'Vacina de DNA.'),
  (2021, 112, NULL, 'D', 'Clonagem terapêutica.'),
  (2021, 112, NULL, 'E', 'Mapeamento genético.'),
  (2021, 113, NULL, 'A', 'I.'),
  (2021, 113, NULL, 'B', 'II.'),
  (2021, 113, NULL, 'C', 'III.'),
  (2021, 113, NULL, 'D', 'IV.'),
  (2021, 113, NULL, 'E', 'V.'),
  (2021, 114, NULL, 'A', 'Ponte.'),
  (2021, 114, NULL, 'B', 'Medula.'),
  (2021, 114, NULL, 'C', 'Cerebelo.'),
  (2021, 114, NULL, 'D', 'Hipotálamo.'),
  (2021, 114, NULL, 'E', 'Neuro-hipófise.'),
  (2021, 115, NULL, 'A', 'Cobre-aço, alumínio e ferro.'),
  (2021, 115, NULL, 'B', 'Alumínio, cobre-aço e ferro'),
  (2021, 115, NULL, 'C', 'Cobre-aço, ferro e alumínio'),
  (2021, 115, NULL, 'D', 'Alumínio, ferro e cobre-aço'),
  (2021, 115, NULL, 'E', 'Ferro, alumínio e cobre-aço'),
  (2021, 116, NULL, 'A', 'I'),
  (2021, 116, NULL, 'B', 'II'),
  (2021, 116, NULL, 'C', 'III'),
  (2021, 116, NULL, 'D', 'IV'),
  (2021, 116, NULL, 'E', 'V'),
  (2021, 117, NULL, 'A', 'Etanol'),
  (2021, 117, NULL, 'B', 'Biogás'),
  (2021, 117, NULL, 'C', 'Butano'),
  (2021, 117, NULL, 'D', 'Metanol'),
  (2021, 117, NULL, 'E', 'Biodiesel'),
  (2021, 118, NULL, 'A', 'Morte do indivíduo adulto.'),
  (2021, 118, NULL, 'B', 'Redução da eclosão dos ovos.'),
  (2021, 118, NULL, 'C', 'Comprometimento da metamorfose.'),
  (2021, 118, NULL, 'D', 'Impedimento do desenvolvimento da larva.'),
  (2021, 118, NULL, 'E', 'Repelência da forma transmissora da doença.'),
  (2021, 119, NULL, 'A', '1'),
  (2021, 119, NULL, 'B', '2'),
  (2021, 119, NULL, 'C', '3'),
  (2021, 119, NULL, 'D', '4'),
  (2021, 119, NULL, 'E', '5'),
  (2021, 120, NULL, 'A', 'Entre o violeta e o azul.'),
  (2021, 120, NULL, 'B', 'Entre o azul e o verde.'),
  (2021, 120, NULL, 'C', 'Entre o verde e o amarelo.'),
  (2021, 120, NULL, 'D', 'Entre o amarelo e o laranja.'),
  (2021, 120, NULL, 'E', 'Entre o laranja e o vermelho.'),
  (2021, 121, NULL, 'A', 'Ebola, pois o maior período de incubação reflete duração mais longa do processo de coevolução patógeno-hospedeiro.'),
  (2021, 121, NULL, 'B', 'Dengue, pois o menor período de incubação reflete duração mais longa do processo de coevolução patógeno-hospedeiro.'),
  (2021, 121, NULL, 'C', 'Ebola, cuja alta letalidade indica maior eficiência do vírus em parasitar seus hospedeiros, estabelecida ao longo de sua evolução.'),
  (2021, 121, NULL, 'D', 'Ebola, cujos surtos epidêmicos concentram-se no continente africano, reconhecido como berço da origem evolutiva dos seres humanos.'),
  (2021, 121, NULL, 'E', 'Dengue, cuja baixa letalidade indica maior eficiência do vírus em parasitar seus hospedeiros, estabelecida ao longo da coevolução patógeno-hospedeiro.'),
  (2021, 122, NULL, 'A', '1'),
  (2021, 122, NULL, 'B', '2'),
  (2021, 122, NULL, 'C', '3'),
  (2021, 122, NULL, 'D', '5'),
  (2021, 122, NULL, 'E', '6'),
  (2021, 123, NULL, 'A', 'Floração da planta.'),
  (2021, 123, NULL, 'B', 'Produção de gemas laterais.'),
  (2021, 123, NULL, 'C', 'Formação de folhas maiores.'),
  (2021, 123, NULL, 'D', 'Formação de raízes adventícias.'),
  (2021, 123, NULL, 'E', 'Produção de compostos energéticos.'),
  (2021, 124, NULL, 'A', 'AFC.'),
  (2021, 124, NULL, 'B', 'MSFC.'),
  (2021, 124, NULL, 'C', 'PEM.'),
  (2021, 124, NULL, 'D', 'PAFC.'),
  (2021, 124, NULL, 'E', 'SOFC.'),
  (2021, 125, NULL, 'A', 'A temperatura do vapor-d''água presente no ar é alta.'),
  (2021, 125, NULL, 'B', 'O suor apresenta maior dificuldade para evaporar do corpo.'),
  (2021, 125, NULL, 'C', 'A taxa de absorção de radiação pelo corpo torna-se maior.'),
  (2021, 125, NULL, 'D', 'O ar torna-se mau condutor e dificulta o processo de liberação de calor.'),
  (2021, 125, NULL, 'E', 'O vapor-d''água presente no ar condensa-se ao entrar em contato com a pele.'),
  (2021, 126, NULL, 'A', '![Alternativa A](/midia/enem/2021/q126/25d6d416-c4fd-44ab-a585-e6bfc841f167.webp)'),
  (2021, 126, NULL, 'B', '![Alternativa B](/midia/enem/2021/q126/0a7dfcb5-69d0-4c21-b3e9-8d8c3e3855d6.webp)'),
  (2021, 126, NULL, 'C', '![Alternativa C](/midia/enem/2021/q126/870e3957-2d89-4115-ba0b-653d28d95f19.webp)'),
  (2021, 126, NULL, 'D', '![Alternativa D](/midia/enem/2021/q126/1557b1da-03f1-4bd4-a456-05a62bebb592.webp)'),
  (2021, 126, NULL, 'E', '![Alternativa E](/midia/enem/2021/q126/d9e73712-b6a3-4e5d-afd8-ce5a8cfa379f.webp)'),
  (2021, 127, NULL, 'A', 'Da produção de flores.'),
  (2021, 127, NULL, 'B', 'Do tamanho das plantas.'),
  (2021, 127, NULL, 'C', 'De fatores de disseminação das sementes.'),
  (2021, 127, NULL, 'D', 'Da quantidade de semente por fruto.'),
  (2021, 127, NULL, 'E', 'Dos hábitats disponíveis para as plantas.'),
  (2021, 128, NULL, 'A', '0,005'),
  (2021, 128, NULL, 'B', '0,125'),
  (2021, 128, NULL, 'C', '2,5'),
  (2021, 128, NULL, 'D', '5,0'),
  (2021, 128, NULL, 'E', '8,0'),
  (2021, 129, NULL, 'A', 'Nutrição para o fruto.'),
  (2021, 129, NULL, 'B', 'Reserva para o embrião.'),
  (2021, 129, NULL, 'C', 'Revestimento para a semente.'),
  (2021, 129, NULL, 'D', 'Proteção para o megagametófito.'),
  (2021, 129, NULL, 'E', 'Vascularização para a planta jovem.'),
  (2021, 130, NULL, 'A', 'Kiwi.'),
  (2021, 130, NULL, 'B', 'Banana.'),
  (2021, 130, NULL, 'C', 'Pêssego.'),
  (2021, 130, NULL, 'D', 'Rum.'),
  (2021, 130, NULL, 'E', 'Uva.'),
  (2021, 131, NULL, 'A', '30'),
  (2021, 131, NULL, 'B', '60'),
  (2021, 131, NULL, 'C', '100'),
  (2021, 131, NULL, 'D', '120'),
  (2021, 131, NULL, 'E', '180'),
  (2021, 132, NULL, 'A', 'Recessivo.'),
  (2021, 132, NULL, 'B', 'Dominante.'),
  (2021, 132, NULL, 'C', 'Codominante.'),
  (2021, 132, NULL, 'D', 'Poligênico.'),
  (2021, 132, NULL, 'E', 'Polialélico.'),
  (2021, 133, NULL, 'A', 'I'),
  (2021, 133, NULL, 'B', 'II'),
  (2021, 133, NULL, 'C', 'III'),
  (2021, 133, NULL, 'D', 'IV'),
  (2021, 133, NULL, 'E', 'V'),
  (2021, 134, NULL, 'A', 'Aumento da dissociação da água.'),
  (2021, 134, NULL, 'B', 'Aumento da densidade da água e do álcool.'),
  (2021, 134, NULL, 'C', 'Mudança do volume dos materiais por dilatação.'),
  (2021, 134, NULL, 'D', 'Aumento da concentração de álcool durante a medida.'),
  (2021, 134, NULL, 'E', 'Alteração das propriedades químicas da mistura álcool e água.'),
  (2021, 135, NULL, 'A', '![Alternativa A](/midia/enem/2021/q135/92f582f4-0041-4251-a9d7-8feabaaa8bfa.webp)'),
  (2021, 135, NULL, 'B', '![Alternativa B](/midia/enem/2021/q135/1d579e5b-921a-4afb-90f1-49618e3a2269.webp)'),
  (2021, 135, NULL, 'C', '![Alternativa C](/midia/enem/2021/q135/94c80fa9-2e44-4853-8079-0ae4478a6016.webp)'),
  (2021, 135, NULL, 'D', '![Alternativa D](/midia/enem/2021/q135/33d1ee01-ba72-4108-97ce-5e4307659fff.webp)'),
  (2021, 135, NULL, 'E', '![Alternativa E](/midia/enem/2021/q135/99804a25-fcf0-4a95-be82-d601f1e98a33.webp)'),
  (2021, 136, NULL, 'A', '5ρ+3'),
  (2021, 136, NULL, 'B', '7ρ+2'),
  (2021, 136, NULL, 'C', '9ρ+6'),
  (2021, 136, NULL, 'D', '11ρ+7'),
  (2021, 136, NULL, 'E', '13ρ+8'),
  (2021, 137, NULL, 'A', '![Alternativa A](/midia/enem/2021/q137/79821b1f-7009-4322-8af7-3ae58951064a.webp)'),
  (2021, 137, NULL, 'B', '![Alternativa B](/midia/enem/2021/q137/a5e4c57e-4230-4b52-b3ea-e1b06cb99fa8.webp)'),
  (2021, 137, NULL, 'C', '![Alternativa C](/midia/enem/2021/q137/035954ad-5098-40f0-91bd-d0e2946fc930.webp)'),
  (2021, 137, NULL, 'D', '![Alternativa D](/midia/enem/2021/q137/2110fe80-816b-4c42-841b-746be19abc6a.webp)'),
  (2021, 137, NULL, 'E', '![Alternativa E](/midia/enem/2021/q137/92f0272e-9fb9-4787-9fe3-fe0051a11e8e.webp)'),
  (2021, 138, NULL, 'A', '![Alternativa A](/midia/enem/2021/q138/280b031c-3cd8-44f6-b0fd-7fe30bc5d42a.webp)'),
  (2021, 138, NULL, 'B', '![Alternativa B](/midia/enem/2021/q138/bc565433-565f-4f16-bbca-6b1e693306ab.webp)'),
  (2021, 138, NULL, 'C', '![Alternativa C](/midia/enem/2021/q138/3425a80a-ef16-44bd-b66c-b689dc1c7cd2.webp)'),
  (2021, 138, NULL, 'D', '![Alternativa D](/midia/enem/2021/q138/1df14680-6d8b-4e0a-8421-afd3b0db18a3.webp)'),
  (2021, 138, NULL, 'E', '![Alternativa E](/midia/enem/2021/q138/7ab4be57-7af0-4722-b7c3-1b331c40830b.webp)'),
  (2021, 139, NULL, 'A', 'I.'),
  (2021, 139, NULL, 'B', 'II.'),
  (2021, 139, NULL, 'C', 'III.'),
  (2021, 139, NULL, 'D', 'IV.'),
  (2021, 139, NULL, 'E', 'V.'),
  (2021, 140, NULL, 'A', 'I.'),
  (2021, 140, NULL, 'B', 'II.'),
  (2021, 140, NULL, 'C', 'III.'),
  (2021, 140, NULL, 'D', 'IV.'),
  (2021, 140, NULL, 'E', 'V'),
  (2021, 141, NULL, 'A', 'P=d.n + L + d.n.s'),
  (2021, 141, NULL, 'B', 'P=d.n + L + d.s'),
  (2021, 141, NULL, 'C', 'P= d+ L +s'),
  (2021, 141, NULL, 'D', 'P= d.n.s + L'),
  (2021, 141, NULL, 'E', 'P= d.n + L +s'),
  (2021, 142, NULL, 'A', '2'),
  (2021, 142, NULL, 'B', '4'),
  (2021, 142, NULL, 'C', '6'),
  (2021, 142, NULL, 'D', '9'),
  (2021, 142, NULL, 'E', '10'),
  (2021, 143, NULL, 'A', 'I.'),
  (2021, 143, NULL, 'B', 'II.'),
  (2021, 143, NULL, 'C', 'III.'),
  (2021, 143, NULL, 'D', 'IV.'),
  (2021, 143, NULL, 'E', 'V.'),
  (2021, 144, NULL, 'A', '9'),
  (2021, 144, NULL, 'B', '12'),
  (2021, 144, NULL, 'C', '18'),
  (2021, 144, NULL, 'D', '19'),
  (2021, 144, NULL, 'E', '27'),
  (2021, 145, NULL, 'A', '10 e 80.'),
  (2021, 145, NULL, 'B', '10 e 90.'),
  (2021, 145, NULL, 'C', '20 e 60.'),
  (2021, 145, NULL, 'D', '20 e 80.'),
  (2021, 145, NULL, 'E', '25 e 5'),
  (2021, 146, NULL, 'A', '5,0.'),
  (2021, 146, NULL, 'B', '9,5.'),
  (2021, 146, NULL, 'C', '10,0.'),
  (2021, 146, NULL, 'D', '10,5.'),
  (2021, 146, NULL, 'E', '15,0.'),
  (2021, 147, NULL, 'A', 'A,E,O e S.'),
  (2021, 147, NULL, 'B', 'D, E, F e G.'),
  (2021, 147, NULL, 'C', 'D, E, F e G.'),
  (2021, 147, NULL, 'D', 'D,H,R e V.'),
  (2021, 147, NULL, 'E', 'X, B L e P.'),
  (2021, 148, NULL, 'A', '11.'),
  (2021, 148, NULL, 'B', '15.'),
  (2021, 148, NULL, 'C', '15,5.'),
  (2021, 148, NULL, 'D', '15,7.'),
  (2021, 148, NULL, 'E', '17,5.'),
  (2021, 149, NULL, 'A', 'Janeiro.'),
  (2021, 149, NULL, 'B', 'Fevereiro.'),
  (2021, 149, NULL, 'C', 'Março.'),
  (2021, 149, NULL, 'D', 'Abril.'),
  (2021, 149, NULL, 'E', 'Maio.'),
  (2021, 150, NULL, 'A', '45,4.'),
  (2021, 150, NULL, 'B', '54,5.'),
  (2021, 150, NULL, 'C', '120.'),
  (2021, 150, NULL, 'D', '220.'),
  (2021, 150, NULL, 'E', '283,2.'),
  (2021, 151, NULL, 'A', '600.'),
  (2021, 151, NULL, 'B', '700.'),
  (2021, 151, NULL, 'C', '800.'),
  (2021, 151, NULL, 'D', '900.'),
  (2021, 151, NULL, 'E', '1000.'),
  (2021, 152, NULL, 'A', '![Alternativa A](/midia/enem/2021/q152/c1747ad2-3295-4d07-af4a-018d7c412877.webp)'),
  (2021, 152, NULL, 'B', '![Alternativa B](/midia/enem/2021/q152/e3a76aed-69fd-4c41-a7ac-532a64efbcf3.webp)'),
  (2021, 152, NULL, 'C', '![Alternativa C](/midia/enem/2021/q152/2340c837-a802-4570-be90-91fc8a3a0a6f.webp)'),
  (2021, 152, NULL, 'D', '![Alternativa D](/midia/enem/2021/q152/fc88fa35-1166-4a50-8b3e-98825f086b76.webp)'),
  (2021, 152, NULL, 'E', '![Alternativa E](/midia/enem/2021/q152/51026f4e-2d93-4516-b1e1-65e937a6e88a.webp)'),
  (2021, 153, NULL, 'A', '1 : 576'),
  (2021, 153, NULL, 'B', '1 : 240'),
  (2021, 153, NULL, 'C', '1 : 24'),
  (2021, 153, NULL, 'D', '1 : 4,2'),
  (2021, 153, NULL, 'E', '1 : 2,4'),
  (2021, 154, NULL, 'A', '0,17'),
  (2021, 154, NULL, 'B', '0,49'),
  (2021, 154, NULL, 'C', '1,71'),
  (2021, 154, NULL, 'D', '2,06'),
  (2021, 154, NULL, 'E', '3,32'),
  (2021, 155, NULL, 'A', '12,5'),
  (2021, 155, NULL, 'B', '28,0'),
  (2021, 155, NULL, 'C', '30,0'),
  (2021, 155, NULL, 'D', '50,0'),
  (2021, 155, NULL, 'E', '70,0'),
  (2021, 156, NULL, 'A', '-3 cos (2t)'),
  (2021, 156, NULL, 'B', '-3 sen (2t)'),
  (2021, 156, NULL, 'C', '3 cos (2t)'),
  (2021, 156, NULL, 'D', '-6 cos (2t)'),
  (2021, 156, NULL, 'E', '6 cos (2t)'),
  (2021, 157, NULL, 'A', '1'),
  (2021, 157, NULL, 'B', '2'),
  (2021, 157, NULL, 'C', '3'),
  (2021, 157, NULL, 'D', '4'),
  (2021, 157, NULL, 'E', '5'),
  (2021, 158, NULL, 'A', '10% menor'),
  (2021, 158, NULL, 'B', '1% menor'),
  (2021, 158, NULL, 'C', 'Igual'),
  (2021, 158, NULL, 'D', '1% maior'),
  (2021, 158, NULL, 'E', '11% maior'),
  (2021, 159, NULL, 'A', '6,0'),
  (2021, 159, NULL, 'B', '5,7'),
  (2021, 159, NULL, 'C', '5,0'),
  (2021, 159, NULL, 'D', '4,5'),
  (2021, 159, NULL, 'E', '4,4'),
  (2021, 160, NULL, 'A', 'I'),
  (2021, 160, NULL, 'B', 'II'),
  (2021, 160, NULL, 'C', 'III'),
  (2021, 160, NULL, 'D', 'IV'),
  (2021, 160, NULL, 'E', 'V'),
  (2021, 161, NULL, 'A', '![Alternativa A](/midia/enem/2021/q161/71c29cd7-d512-4f07-a66b-d9c7384ebcf1.webp)'),
  (2021, 161, NULL, 'B', '![Alternativa B](/midia/enem/2021/q161/a22cdccd-2be3-48b7-b37e-3253586d2fe0.webp)'),
  (2021, 161, NULL, 'C', '![Alternativa C](/midia/enem/2021/q161/13b92c32-cd4b-4f3c-9699-3d0916f6d516.webp)'),
  (2021, 161, NULL, 'D', '![Alternativa D](/midia/enem/2021/q161/83ffed50-3e9d-46d0-9cb6-5acf0cd42d98.webp)'),
  (2021, 161, NULL, 'E', '![Alternativa E](/midia/enem/2021/q161/9536b3b7-3d03-40b4-abea-658166fee917.webp)'),
  (2021, 162, NULL, 'A', '![Alternativa A](/midia/enem/2021/q162/41839cfc-4413-4111-b228-b6f835d314f6.webp)'),
  (2021, 162, NULL, 'B', '![Alternativa B](/midia/enem/2021/q162/8e1d0658-17c6-447f-8852-a80221b9661f.webp)'),
  (2021, 162, NULL, 'C', '![Alternativa C](/midia/enem/2021/q162/070fd147-aeb8-4211-9ace-d2ddecb2bc76.webp)'),
  (2021, 162, NULL, 'D', '![Alternativa D](/midia/enem/2021/q162/a69d9997-7244-40d9-b945-11e7ac108a91.webp)'),
  (2021, 162, NULL, 'E', '![Alternativa E](/midia/enem/2021/q162/b9498a83-138e-4d4e-8eb9-b9ec50dcf5f4.webp)'),
  (2021, 163, NULL, 'A', '![Alternativa A](/midia/enem/2021/q163/b08497a6-4df2-4f61-96f2-f125293d21a4.webp)'),
  (2021, 163, NULL, 'B', '![Alternativa B](/midia/enem/2021/q163/e8929184-06b7-4b2c-a7bf-8682d4d92231.webp)'),
  (2021, 163, NULL, 'C', '![Alternativa C](/midia/enem/2021/q163/381b63e2-88a8-405f-ab1e-ae5e1ef6b266.webp)'),
  (2021, 163, NULL, 'D', '![Alternativa D](/midia/enem/2021/q163/ef0b4b69-a758-420e-a3fa-b7b5e0a2b06c.webp)'),
  (2021, 163, NULL, 'E', '![Alternativa E](/midia/enem/2021/q163/2770886b-3ccc-4ff7-8e35-59674a921fa9.webp)'),
  (2021, 164, NULL, 'A', '22'),
  (2021, 164, NULL, 'B', '24'),
  (2021, 164, NULL, 'C', '26'),
  (2021, 164, NULL, 'D', '33'),
  (2021, 164, NULL, 'E', '39'),
  (2021, 165, NULL, 'A', '15,9'),
  (2021, 165, NULL, 'B', '16,1'),
  (2021, 165, NULL, 'C', '16,4'),
  (2021, 165, NULL, 'D', '17,4'),
  (2021, 165, NULL, 'E', '18,0'),
  (2021, 166, NULL, 'A', 'I'),
  (2021, 166, NULL, 'B', 'II'),
  (2021, 166, NULL, 'C', 'III'),
  (2021, 166, NULL, 'D', 'IV'),
  (2021, 166, NULL, 'E', 'V'),
  (2021, 167, NULL, 'A', '1,12'),
  (2021, 167, NULL, 'B', '3,10'),
  (2021, 167, NULL, 'C', '4,35'),
  (2021, 167, NULL, 'D', '4,48'),
  (2021, 167, NULL, 'E', '5,60'),
  (2021, 168, NULL, 'A', '1, 2, 3 e 4'),
  (2021, 168, NULL, 'B', '1 e 3'),
  (2021, 168, NULL, 'C', '1'),
  (2021, 168, NULL, 'D', '2'),
  (2021, 168, NULL, 'E', '4'),
  (2021, 169, NULL, 'A', '9,07.'),
  (2021, 169, NULL, 'B', '13,60.'),
  (2021, 169, NULL, 'C', '20,40.'),
  (2021, 169, NULL, 'D', '27,18.'),
  (2021, 169, NULL, 'E', '36,24.'),
  (2021, 170, NULL, 'A', '216'),
  (2021, 170, NULL, 'B', '408'),
  (2021, 170, NULL, 'C', '732'),
  (2021, 170, NULL, 'D', '2196'),
  (2021, 170, NULL, 'E', '2928'),
  (2021, 171, NULL, 'A', 'Triângulo'),
  (2021, 171, NULL, 'B', 'Quadrado'),
  (2021, 171, NULL, 'C', 'Retângulo'),
  (2021, 171, NULL, 'D', 'Hexágono'),
  (2021, 171, NULL, 'E', 'Círculo'),
  (2021, 172, NULL, 'A', 'Leve no plano, forte no plano, subida moderada e subida forte.'),
  (2021, 172, NULL, 'B', 'Leve no plano, forte no plano e subida moderada.'),
  (2021, 172, NULL, 'C', 'Forte no plano, subida moderada e subida forte.'),
  (2021, 172, NULL, 'D', 'Forte no plano e subida moderada.'),
  (2021, 172, NULL, 'E', 'Leve no plano e subida forte.'),
  (2021, 173, NULL, 'A', '6'),
  (2021, 173, NULL, 'B', '8'),
  (2021, 173, NULL, 'C', '9'),
  (2021, 173, NULL, 'D', '15'),
  (2021, 173, NULL, 'E', '20'),
  (2021, 174, NULL, 'A', 'X, Y e Z na Farmácia 1.'),
  (2021, 174, NULL, 'B', 'X e Y na Farmácia 1, e Z na Farmácia 3.'),
  (2021, 174, NULL, 'C', 'X e Y na Farmácia 2, e Z na Farmácia 3.'),
  (2021, 174, NULL, 'D', 'X na Farmácia 2, e Y e Z na Farmácia 3.'),
  (2021, 174, NULL, 'E', 'X, Y e Z na Farmácia 3.'),
  (2021, 175, NULL, 'A', '12 trapézios isósceles e 12 quadrados.'),
  (2021, 175, NULL, 'B', '24 trapézios isósceles e 12 quadrados.'),
  (2021, 175, NULL, 'C', '12 paralelogramos e 12 quadrados.'),
  (2021, 175, NULL, 'D', '8 trapézios isósceles e 12 quadrados.'),
  (2021, 175, NULL, 'E', '12 trapézios escalenos e 12 retângulos.'),
  (2021, 176, NULL, 'A', '379'),
  (2021, 176, NULL, 'B', '381'),
  (2021, 176, NULL, 'C', '579'),
  (2021, 176, NULL, 'D', '581'),
  (2021, 176, NULL, 'E', '601'),
  (2021, 177, NULL, 'A', '101'),
  (2021, 177, NULL, 'B', '1101'),
  (2021, 177, NULL, 'C', '1111'),
  (2021, 177, NULL, 'D', '10101'),
  (2021, 177, NULL, 'E', '11001'),
  (2021, 178, NULL, 'A', '700 000'),
  (2021, 178, NULL, 'B', '1 600 000'),
  (2021, 178, NULL, 'C', '1 900 000'),
  (2021, 178, NULL, 'D', '2 200 000'),
  (2021, 178, NULL, 'E', '2 800 000'),
  (2021, 179, NULL, 'A', '![Alternativa A](/midia/enem/2021/q179/7551285a-0dd2-404f-9756-f6153809bb6b.webp)'),
  (2021, 179, NULL, 'B', '![Alternativa B](/midia/enem/2021/q179/ec6aed66-8609-4de8-8e4e-e352f8504ff0.webp)'),
  (2021, 179, NULL, 'C', '![Alternativa C](/midia/enem/2021/q179/e7db8ec1-87ee-4181-8cdc-f3de1667bd46.webp)'),
  (2021, 179, NULL, 'D', '![Alternativa D](/midia/enem/2021/q179/7e9a8152-4cad-499f-a704-e336986e83a5.webp)'),
  (2021, 179, NULL, 'E', '![Alternativa E](/midia/enem/2021/q179/0e4dc469-3dcf-46e2-abb9-7218a2ae6fff.webp)'),
  (2021, 180, NULL, 'A', '1,31 mil reais'),
  (2021, 180, NULL, 'B', '1,90 mil reais'),
  (2021, 180, NULL, 'C', '2,30 mil reais'),
  (2021, 180, NULL, 'D', '2,36 mil reais'),
  (2021, 180, NULL, 'E', '2,95 mil reais')
) AS v(ano, numero, lingua, letra, texto)
JOIN questao q ON q.ano = v.ano AND q.numero = v.numero AND q.lingua_estrangeira IS NOT DISTINCT FROM v.lingua
ON CONFLICT DO NOTHING;

-- Conferência: a migration falha (e é desfeita) se alguma linha não encontrou suas chaves.
DO $$
DECLARE
  total_questoes integer := (SELECT COUNT(*) FROM questao WHERE ano = 2021);
  total_alternativas integer := (SELECT COUNT(*) FROM alternativa al JOIN questao q ON q.id = al.questao_id WHERE q.ano = 2021);
BEGIN
  IF total_questoes <> 180 OR total_alternativas <> 900 THEN
    RAISE EXCEPTION 'Carga do ENEM 2021 incompleta: % questões e % alternativas (esperado: 180 e 900)',
      total_questoes, total_alternativas;
  END IF;
END $$;
