-- =============================================================================
-- estudenem · Banco de questões do ENEM 2017 (1ª aplicação, caderno AZUL)
--
-- Gerado automaticamente por backend/tools/enem-import/importar_enem.py.
-- NÃO EDITE MANUALMENTE: altere o importador e gere o arquivo novamente.
-- Executado pela migration CargaEnem2017 (Estudenem.Infrastructure/Persistence/Migrations).
--
-- Fontes:
--   INEP, Microdados do ENEM 2017 (ITENS_PROVA_2017.csv): gabarito oficial, habilidade,
--     parâmetros da TRI e itens desconsiderados.
--   API pública enem.dev: enunciados, alternativas e imagens das questões 6 a 180; 1 a 5 de espanhol.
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

-- Conteúdos (objetos de conhecimento) (54)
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
  ('CH', 'Filosofia', 'Ética e política'),
  ('CH', 'Sociologia', 'Trabalho e sociedade'),
  ('CH', 'Sociologia', 'Cidadania, Estado e direitos'),
  ('CH', 'Sociologia', 'Tecnologia, mídia e sociedade'),
  ('CH', 'Sociologia', 'Pensamento sociológico'),
  ('CN', 'Física', 'Mecânica: movimento e forças'),
  ('CN', 'Física', 'Energia, trabalho e potência'),
  ('CN', 'Física', 'Eletricidade e magnetismo'),
  ('CN', 'Física', 'Ondas, óptica e radiação'),
  ('CN', 'Física', 'Calor e termodinâmica'),
  ('CN', 'Química', 'Modelos atômicos e tabela periódica'),
  ('CN', 'Química', 'Transformações e reações químicas'),
  ('CN', 'Química', 'Estequiometria e grandezas químicas'),
  ('CN', 'Química', 'Materiais, ligações e propriedades'),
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
  ('MT', 'Matemática', 'Análise combinatória'),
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
  ('LC', 2017, 499.9777, 108.0829, 3000, 0.1327, 7.0913)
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
  (2017, 1, 1, 'espanhol', 'LC', 'Espanhol', 'Interpretação de texto em língua espanhola', 5, 23183, '**El carpintero**

Orlando Goicoechea reconoce las maderas por el olor, de qué árboles vienen, qué edad tienen, y oliéndolas sabe si fueron cortadas a tiempo o a destiempo y les adivina los posibles contratiempos.

Al cabo de tantos años de trabajo, Orlando se ha dado el lujo de comprarse un video, y ve una película tras otra.

No sabía que eras loco por cine le dice el vecino.

Y Orlando le explica que no, que a él ni le va ni le viene, pero gracias al video puede detener las películas para estudiar los muebles.

GALEANO, E. Disponivel em: http://elcajondesastre.blogcindarrio.com. Acesso em: 18 abr. 2012.

No conto de Galeano, a expressão ni le va ni le viene encerra uma opinião a respeito de cinema que', 'E', 2.49389, 0.83639, 0.14535, NULL, 'habilidade'),
  -- Questão 2 (espanhol) · LC · Espanhol · Interpretação de texto em língua espanhola · H6
  (2017, 2, 1, 'espanhol', 'LC', 'Espanhol', 'Interpretação de texto em língua espanhola', 6, 33118, '**El virus del papiloma humano (HPV) también es un problema de hombres**

Para algunos hombres, el virus del papiloma humano (HPV) es algo muy lejano. Se olvidan de que ellos también se infectan y de que, al contagiarnos, nos están regalando un pasaporte mágico para el cáncer cérvico-uterino — segunda causa de muerte entre las mujeres de México —; incluso me ha tocado escuchar en boca de algunos de ellos que “sólo se trata de una infeccioncita”. Pues bien, el HPV también es un problema de hombres, no sólo porque propaga la infección entre la población femenina, sino también porque este virus produce otros problemas de salud tanto en hombres como en mujeres, incluyendo verrugas genitales y cáncer de boca y garganta que, si bien no son tan conocidos o alarmantes por su cantidad, como otros tipos de cáncer, también constituyen un riesgo. Por lo anterior, la Academia Americana de Pediatría decidió enfrentarse al HPV mediante vacunas que se ponen tanto a mujeres como hombres. Los especialistas afirman que la vacuna es más efectiva si se administra antes de que el niño se vuelva sexualmente activo, y responde mejor en el organismo de varones entre 9 y 15 años.

ALBITER, K. Disponível em: http://vivirmexico.com. Acesso em: 10 jul. 2012 (adaptado).

O texto aborda a temática do HPV. Ao discorrer sobre o contágio e a prevenção do papiloma humano, a autora informa aos leitores que esse vírus é', 'D', 1.94293, 0.55952, 0.2057, NULL, 'habilidade'),
  -- Questão 3 (espanhol) · LC · Espanhol · Interpretação de texto em língua espanhola · H8
  (2017, 3, 1, 'espanhol', 'LC', 'Espanhol', 'Interpretação de texto em língua espanhola', 8, 88785, 'Aquí estoy establecido,  
En los Estados Unidos,  
Diez años pasaron ya,  
En que crucé de mojado,  
Papeles no he arreglado,  
Sigo siendo un ilegal.  
Tengo mi esposa y mis hijos,  
Que me los traje muy chicos,  
Y se han olvidado ya,  
De mi México querido,  
Del que yo nunca me olvido,  
Y no puedo regresar.  
\[…\]  
Mis hijos no hablan conmigo,  
Otro idioma han aprendido,  
Y olvidado el español,  
Piensan como americanos,  
Niegan que son mexicanos,  
Aunque tengan mi color.

LOS TIGRES DEL NORTE. **Jaula de oro**. Woodland Hills, Califórnia: Fonovisa, 1986 (fragmento).

A letra de canção coloca em cena um dilema por vezes vivenciado por imigrantes. Esse dilema se configura no sentimento do pai em relação ao(à)', 'B', 1.84579, 0.38141, 0.13359, NULL, 'habilidade'),
  -- Questão 4 (espanhol) · LC · Espanhol · Interpretação de texto em língua espanhola · H6
  (2017, 4, 1, 'espanhol', 'LC', 'Espanhol', 'Interpretação de texto em língua espanhola', 6, 60767, '**Emotivo encuentro en la universidad pública**

El entonces mandatario uruguayo recibió el cariño de sus compatriotas residentes en Nueva York e informó sobre la evolución del país, las políticas de gobierno, los avances y cuentas pendientes. Como en ocasiones similares, se multiplicaron las muestras de respeto y emoción. “Una nación es un formidable sentimiento de un ‘nosotros’”, dijo.

Mujica comenzó su discurso relatando lo recogido de otras experiencias de comunidades en el exilio. “Muchos de ustedes echaron raíces, tienen hijos y no pueden cometer la agresión de descuajarle la vida. Tienen que cargar con esa nostalgia de ser de allá, pero estar acá”, dijo.

“Estamos metidos en la lucha por mejorar las circunstancias, con el sueño de que las generaciones que vengan, puedan venir con más soltura, con más apoyo”, dijo el Presidente.

Mujica se refirió a algunas críticas que reciben algunas políticas sociales. “Nos acusan de que damos sin contrapartida. Nos dicen ‘a la gente no hay que darle pescado, sino enseñarle a pescar’. Sí — razonó el Presidente —, pero cuando le afanaste la caña, le afanaste el bote, ¿qué le vas a pedir? Para atrás no arreglamos, arreglamos para adelante.”

Disponível em: www.republica.com.uy. Acesso em: 26 set. 2013 (adaptado).

No discurso dirigido aos compatriotas radicados em Nova York, o então presidente Mujica expressa o desejo de que os cidadãos que vivem no Uruguai', 'E', 1.8619, 1.70239, 0.25075, NULL, 'habilidade'),
  -- Questão 5 (espanhol) · LC · Espanhol · Interpretação de texto em língua espanhola · H8
  (2017, 5, 1, 'espanhol', 'LC', 'Espanhol', 'Interpretação de texto em língua espanhola', 8, 47905, '**El eclipse**

Cuando Fray Bartolomé Arrazola se sintió perdido aceptó que ya nada podría salvarlo. La selva poderosa de Guatemala lo había apresado, implacable y definitiva. Ante su ignorancia topográfica se sentó con tranquilidad a esperar la muerte. Al despertar se encontró rodeado por un grupo de indígenas de rostro impasible que se disponía a sacrificarlo ante un altar, un altar que a Bartolomé le pareció como el lecho en que descansaría, al fin, de sus temores, de su destino, de sí mismo. Tres años en el país le habían conferido un mediano dominio de las lenguas nativas. Intentó algo. Dijo algunas palabras que fueron comprendidas. Entonces floreció en él una idea que tuvo por digna de su talento y de su cultura universal y de su arduo conocimiento de Aristóteles. Recordó que para ese día se esperaba un eclipse total de sol. Y dispuso, en lo más íntimo, valerse de aquel conocimiento para engañar a sus opresores y salvar la vida. — Si me matáis — les dijo — puedo hacer que el sol se oscurezca en su altura. Los indígenas lo miraron fijamente y Bartolomé sorprendió la incredulidad en sus ojos. Vio que se produjo un pequeño consejo, y esperó confiado, no sin cierto desdén. Dos horas después el corazón de Fray Bartolomé Arrazola chorreaba su sangre vehemente sobre la piedra de los sacrificios (brillante bajo la opaca luz de un sol eclipsado), mientras uno de los indígenas recitaba sin ninguna inflexión de voz, sin prisa, una por una las infinitas fechas en que se producirían eclipses solares y lunares, que los astrónomos de la comunidad maya habían previsto y anotado en sus códices sin la valiosa ayuda de Aristóteles.

MONTERROSO, A. **Obras completas y otros cuentos**. Bogotá: Norma, 1994 (adaptado).

No texto, confrontam-se duas visões de mundo: a da cultura ocidental, representada por Frei Bartolomé Arrazola, e a da mítica pré-hispânica, representada pela comunidade indígena maia. Segundo a narrativa,', 'E', 3.12504, 0.77877, 0.16214, NULL, 'habilidade'),
  -- Questão 6 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H1
  (2017, 6, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 1, 62046, '**Romanos usavam redes sociais há dois mil anos, diz livro**

Ao tuitar ou comentar embaixo do _post_ de um de seus vários amigos no Facebook, você provavelmente se sente privilegiado por viver em um tempo na história em que é possível alcançar de forma imediata uma vasta rede de contatos por meio de um simples clique no botão “enviar”. Você talvez também reflita sobre como as gerações passadas puderam viver sem mídias sociais, desprovidas da capacidade de verem e serem vistas, de receber, gerar e interagir com uma imensa carga de informações. Mas o que você talvez não saiba é que os seres humanos usam ferramentas de interação social há mais de dois mil anos. É o que afirma Tom Standage, autor do livro _Writing on the Wall — Social Media, The first 2 000 Years_ (Escrevendo no mural — mídias sociais, os primeiros 2 mil anos, em tradução livre).

Segundo Standage, Marco Túlio Cícero, filósofo e político romano, teria sido, junto com outros membros da elite romana, precursor do uso de redes sociais. O autor relata como Cícero usava um escravo, que posteriormente tornou-se seu escriba, para redigir mensagens em rolos de papiro que eram enviados a uma espécie de rede de contatos. Estas pessoas, por sua vez, copiavam seu texto, acrescentavam seus próprios comentários e repassavam adiante. “Hoje temos computadores e banda larga, mas os romanos tinham escravos e escribas que transmitiam suas mensagens”, disse Standage à BBC Brasil. “Membros da elite romana escreviam entre si constantemente, comentando sobre as últimas movimentações políticas e expressando opiniões.”

Além do papiro, outra plataforma comumente utilizada pelos romanos era uma tábua de cera do tamanho e da forma de um _tablet_ moderno, em que escreviam recados, perguntas ou transmitiam os principais pontos da _acta diurna_, um “jornal” exposto diariamente no Fórum de Roma. Essa tábua, o “iPad da Roma Antiga”, era levada por um mensageiro até o destinatário, que respondia embaixo da mensagem.

NIDECKER, F. Disponível em: www.bbc.co.uk. Acesso em: 7 nov. 2013 (adaptado).

Na reportagem, há uma comparação entre tecnologias de comunicação antigas e atuais. Quanto ao gênero mensagem, identifica-se como característica que perdura ao longo dos tempos o(a)', 'B', 1.74404, -0.16537, 0.03589, NULL, 'habilidade'),
  -- Questão 7 · LC · Literatura · Texto literário e contexto de produção · H16
  (2017, 7, 1, NULL, 'LC', 'Literatura', 'Texto literário e contexto de produção', 16, 88888, 'Garcia tinha-se chegado ao cadáver, levantara o lenço e contemplara por alguns instantes as feições  
defuntas. Depois, como se a morte espiritualizasse tudo, inclinou-se e beijou-a na testa. Foi nesse momento que Fortunato chegou à porta. Estacou assombrado; não podia ser o beijo da amizade, podia ser o epílogo de um livro adúltero \[…\].  
Entretanto, Garcia inclinou-se ainda para beijar outra vez o cadáver, mas então não pôde mais. O beijo rebentou em soluços, e os olhos não puderam conter as lágrimas, que vieram em borbotões, lágrimas de amor calado, e irremediável desespero. Fortunato, à porta, onde ficara, saboreou tranquilo essa explosão de dor moral que foi longa, muito longa, deliciosamente longa.

ASSIS, M. A causa secreta, Disponível em: www.dominimopublico.gov.br  
Acesso em: 9 out. 2015.

No fragmento, o narrador adota um ponto de vista que acompanha a perspectiva de Fortunato. O que singulariza esse procedimento narrativo é o registro do(a)', 'D', 2.13756, 0.64551, 0.09542, NULL, 'habilidade'),
  -- Questão 8 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H29
  (2017, 8, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 29, 23784, 'Mas assim que penetramos no universo da web, descobrimos que ele constitui não apenas um imenso “território” em expansão acelerada, mas que também oferece inúmeros “mapas”, filtros, seleções para ajudar o navegante a orientar-se. O melhor guia para a web é a própria web. Ainda que seja preciso ter a paciência  
de explorá-la. Ainda que seja preciso arriscar-se a ficar perdido, aceitar “a perda de tempo” para familiarizar-se com esta terra estranha. Talvez seja preciso ceder por um instante a seu aspecto lúdico para descobrir, no desvio de um link, os sites que mais se aproximam de nossos interesses profissionais ou de nossas paixões e que poderão, portanto, alimentar da melhor maneira possível nossa jornada pessoal.

LÉVY, P. Cibercultura. São Paulo: Editora 34, 1999.

O usuário iniciante sente-se não raramente desorientado no oceano de informações e possibilidades disponíveis na rede mundial de computadores. Nesse sentido, Pierre Lévy destaca como um dos principais aspectos da internet o(a)', 'A', 1.04729, 1.07423, 0.25133, NULL, 'habilidade'),
  -- Questão 9 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H4
  (2017, 9, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 4, 38057, '**TEXTO I**  
Terezinha de Jesus  
De uma queda foi ao chão  
Acudiu três cavalheiros  
Todos os três de chapéu na mão

O primeiro foi seu pai  
O segundo, seu irmão  
O terceiro foi aquele  
A quem Tereza deu a mão

ATISTA, M. F. B. M.; SANTOS, I. M. F. (Org.). **Cancioneiro da Paraíba**. João Pessoa: Grafset, 1993 (adaptado).

**TEXTO II**  
Outra interpretação é feita a partir das condições sociais daquele tempo. Para a ama e para a criança para quem cantava a cantiga, a música falava do casamento como um destino natural na vida da mulher, na sociedade brasileira do século XIX, marcada pelo patriarcalismo. A música prepara a moça para o seu destino não apenas inexorável, mas desejável: o casamento, estabelecendo uma hierarquia de obediência (pai, irmão mais velho, marido), de acordo com a época e circunstâncias de sua vida.

Disponível em: http://provsjose.blogspot.com.br. Acesso em: 5 dez. 2012.

O comentário do texto II sobre o texto I evoca a mobilização da língua oral que, em determinados
contextos,', 'E', 2.08536, 0.3332, 0.10324, NULL, 'habilidade'),
  -- Questão 10 · LC · Língua Portuguesa · Gêneros textuais e funções da linguagem · H18
  (2017, 10, 1, NULL, 'LC', 'Língua Portuguesa', 'Gêneros textuais e funções da linguagem', 18, 39670, 'Essas moças tinham o vezo de afirmar o contrário do que desejavam. Notei a singularidade quando principiaram a elogiar o meu paletó cor de macaco. Examinavam-no sérias, achavam o pano e os aviamentos de qualidade superior , o feitio admirável. Envaideci-me: nunca havia reparado em tais vantagens. Mas os gabas se prolongaram, trouxeram-me desconfiança. Percebi afinal que elas zombavam e não me susceptibilizei. Longe disso: achei curiosa aquela maneira de falar pelo avesso, diferente das grosserias a que me habituara. Em geral me diziam com franqueza que a roupa não me assentava no corpo, sobrava nos sovacos.

RAMOS, G. **Infância**. Rio de Janeiro: Record, 1994.

Por meio de recursos linguísticos, os textos mobilizam estratégias para introduzir e retomar ideias, promovendo a progressão do tema. No fragmento transcrito, um novo aspecto do tema é introduzido pela expressão', 'D', 2.13914, 0.93986, 0.11246, NULL, 'habilidade'),
  -- Questão 11 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H28
  (2017, 11, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 28, 48314, '![](/midia/enem/2017/q011/55ed62f2-789b-4797-9449-8f163efcac59.jpg)

O consumidor do século XXI, chamado de novo consumidor social, tende a se comportar de modo diferente do consumidor tradicional. Pela associação das características apresentadas no diagrama, infere-se que esse novo consumidor sofre influência da', 'A', 2.60576, -0.0301, 0.2009, NULL, 'habilidade'),
  -- Questão 12 · LC · Língua Portuguesa · Gêneros textuais e funções da linguagem · H20
  (2017, 12, 1, NULL, 'LC', 'Língua Portuguesa', 'Gêneros textuais e funções da linguagem', 20, 30469, '**A língua tupi no Brasil**

Há 300 anos, morar na vila de São Paulo de Piratininga (peixe seco, em tupi) era quase sinônimo de falar língua de índio. Em cada cinco habitantes da cidade, só dois conheciam o português. Por isso, em 1698, o governador da província, Artur de Sá e Meneses, implorou a Portugal que só mandasse padres que soubessem “a língua geral dos índios”, pois “aquela gente não se explica em outro idioma”.

Derivado do dialeto de São Vicente, o tupi de São Paulo se desenvolveu e se espalhou no século XVII, graças ao isolamento geográfico da cidade e à atividade pouco cristã dos mamelucos paulistas: as bandeiras, expedições ao Sertão em busca de escravos índios. Muitos bandeirantes nem sequer falavam o português ou se expressavam mal. Domingos Jorge Velho, o paulista que destruiu o Ouilombo dos Palmares em 1694, foi descrito pelo bispo de Pernambuco como “um bárbaro que nem falar sabe”. Em suas andanças, essa gente batizou lugares como Avanhandava (lugar onde o índio corre), Pindamonhangaba (lugar de fazer anzol) e Itu (cachoeira). E acabou inventando uma nova língua. “

Os escravos dos bandeirantes vinham de mais de 100 tribos diferentes”, conta o historiador e antropólogo John Monteiro, da Universidade Estadual de Campinas. “Isso mudou o tupi paulista, que, além da influência do português, ainda recebia palavras de outros idiomas.” O resultado da mistura ficou conhecido como língua geral do sul, uma espécie de tupi facilitado.

ÂNGELO, C. Disponível em: <http://super.abril.com.br>. Acesso em: 8 ago. 2012. (Adaptado).

O texto trata de aspectos sócio-históricos da formação linguística nacional. Ouanto ao papel do tupinaformação do português brasileiro, depreende-se que essa língua indígena', 'A', 1.8824, 1.22143, 0.09514, NULL, 'habilidade'),
  -- Questão 13 · LC · Literatura · Texto literário e contexto de produção · H15
  (2017, 13, 1, NULL, 'LC', 'Literatura', 'Texto literário e contexto de produção', 15, 84380, '**O farrista**

Quando o almirante Cabral

Pôs as patas no Brasil

O anjo da guarda dos índios

Estava passeando em Paris.

Quando ele voltou de viagem

O holandês já está aqui.

O anjo respira alegre:

“Não faz mal, isto é boa gente,

Vou arejar outra vez.”

O anjo transpôs a barra,

Diz adeus a Pernambuco,

Faz barulho, vuco-vuco,

Tal e qual o zepelim

Mas deu um vento no anjo,

Ele perdeu a memória.

E não voltou nunca mais.

MENDES, M. **História do Brasil**. Rio de Janeiro: Nova Fronteira, 1992

A Obra de Murilo Mendes situa-se na fase inicial do Modernismo, cujas propostas estéticas transparecem, no poema, por um eu lírico que', 'B', 1.56281, 1.55459, 0.11684, NULL, 'habilidade'),
  -- Questão 14 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H4
  (2017, 14, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 4, 32266, 'PROPAGANDA – O exame dos textos e mensagens de Propaganda revela que ele apresenta posições parciais, que refletem apenas o pensamento de uma minoria, como se exprimissem, em vez disso a convicção de uma população; trata-se, no fundo, de convencer o ouvinte ou leitor de que, em termos de opinião, está fora do caminho certo, e de induzi-lo a aderir às teses que lhes são apresentadas, por um mecanismo bem conhecido da psicologia social, o do conformismo induzido por pressões do grupo sobre o indivíduo isolado.

BOBBIP, N.; MATTEUCCI, N.; PASQUINO, G. **Dicionário de política.** Brasília: UnB, 1998 (adaptado).

De acordo com o texto, as estratégias argumentativas e o uso da linguagem na produção da propaganda favorecem a', 'C', 3.89954, 0.57072, 0.16429, NULL, 'habilidade'),
  -- Questão 15 · LC · Língua Portuguesa · Texto argumentativo e intencionalidade · H23
  (2017, 15, 1, NULL, 'LC', 'Língua Portuguesa', 'Texto argumentativo e intencionalidade', 23, 44273, '**Sítio Gerimum**

Este é o meu lugar (…)

Meu Gerimum é com g

Você pode ter estranhado

Gerimum em abundância

Aqui era plantado

E com a letra g

Meu lugar foi registrado.

OLIVEIRA, H. D. **Língua Portuguesa,** n. 88, fev. 2013 (fragmento)

Nos versos de um menino de 12 anos, o emprego da palavra “Gerimum”grafada com a letra “g” tem por objetivo', 'E', 0.76939, 0.2678, 0.01939, NULL, 'habilidade'),
  -- Questão 16 · LC · Língua Portuguesa · Texto argumentativo e intencionalidade · H22
  (2017, 16, 1, NULL, 'LC', 'Língua Portuguesa', 'Texto argumentativo e intencionalidade', 22, 31174, '**TEXTO I**

**Criatividade em publicidade: teorias e reflexões**

Resumo: O presente artigo aborda uma questão primordial na publicidade: a criatividade. Apesar de aclamada pelos departamentos de Criação das agências, devemos ter a consciência de que nem todo anúncio é, de fato, criativo. A partir do resgate teórico, no qual os Conceitos são tratados à luz da publicidade, busca-se estabelecer a compreensão dos temas. Para elucidar tais questões, é analisada uma campanha impressa da marca XXXX. As reflexões apontam que a publicidade criativa é essencialmente simples e apresenta uma releitura do cotidiano.

Depexe, S D. **Travessias: Pesquisas em Educação, Cultura, Linguagem e Artes,** n. 2, 2008.

![](/midia/enem/2017/q016/8690291a-b2de-43d2-a535-5727ad02d022.webp)

Os dois textos apresentados versam sobre o tema Criatividade. O Texto I é um resumo de Caráter Científico e o Texto II, uma homenagem promovida por um site de publicidade. De que maneira O Texto II exemplifica o conceito de criatividade em publicidade apresentado no Texto I?', 'C', 1.58641, 1.20521, 0.23911, NULL, 'habilidade'),
  -- Questão 17 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H30
  (2017, 17, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 30, 18642, '**Textos e hipertextos: procurando o equilíbrio**

Há um medo por parte dos pais e de alguns professores de as crianças desaprenderem quando navegam, medo de elas viciarem, de obterem informação não confiável, de elas se isolarem do mundo real, como se o computador fosse um agente do mal, um vilão. Esse medo é reforçado pela mídia, que costuma apresentar o computador como um agente negativo na aprendizagem e na socialização dos usuários. Nós sabemos que ninguém corre o risco de desaprender quando navega, seja em ambientes digitais ou em materiais impressos, mas é preciso ver o que se está aprendendo e algumas vezes interferir nesse processo a fim de otimizar ou orientar a aprendizagem, mostrando aos usuários outros temas, outros caminhos, outras possibilidades diferentes daquelas que eles encontraram sozinhos ou daquelas que eles costumam usar. É preciso, algumas vezes, negociar o uso para que ele não seja exclusivo, uma vez que há outros meios de comunicação, outros meios de informação e outras alternativas de lazer. É uma questão de equilibrar e não de culpar.

COSCARELLI, C. V. **Linguagem em (Dis)curso**, n. 3, set.-dez. 2009.

A autora incentiva o uso da internet pelos estudantes, ponderando sobre a necessidade de orientação a esse uso, pois essa tecnologia', 'D', 2.08588, 0.48827, 0.20928, NULL, 'habilidade'),
  -- Questão 18 · LC · Literatura · Texto literário e contexto de produção · H16
  (2017, 18, 1, NULL, 'LC', 'Literatura', 'Texto literário e contexto de produção', 16, 85411, '**O mundo revivido**

Sobre esta casa e’as árvores que o tempo  
esqueceu de levar. Sobre o curral  
de pedra e paz e de outras vacas tristes  
chorando a lua e a noite sem bezerros.

Sobre a parede larga deste açude  
onde outras cobras verdes se arrastavam,  
e pondo o sol nos seus olhos parados  
iam colhendo sua safra de sapos.

Sob as constelações do sul que a noite  
armava e desarmava: as Três Marias,  
o Cruzeiro distante e o Sete-Estrelo.

Sobre este mundo revivido em vão,  
a lembrança de primos, de cavalos,  
de silêncio perdido para sempre.

DOBAL, H. **A província deserta** . Rio de Janeiro: Artenova, 1974.

No processo de reconstituição do tempo vivido, o eu lírico projeta um conjunto de imagens cujo lirismo se fundamenta no', 'A', 1.96111, 1.137, 0.10859, NULL, 'habilidade'),
  -- Questão 19 · LC · Educação Física · Práticas corporais e cultura corporal · H9
  (2017, 19, 1, NULL, 'LC', 'Educação Física', 'Práticas corporais e cultura corporal', 9, 84042, 'A ascensão social por meio do esporte mexe com o imaginário das pessoas, pois em poucos anos um adolescente pode se tornar milionário caso tenha um bom desempenho esportivo. Muitos meninos de famílias pobres jogam com o objetivo de conseguir dinheiro para oferecer uma boa qualidade de vida à família. Isso aproximou mais ainda o futebol das camadas mais pobres da sociedade, tornando-o cada vez mais popular.

Acontece que esses jovens sonham com fama e dinheiro, enxergando no futebol o único caminho possível para o sucesso. No entanto, eles não sabem da grande dificuldade que existe no início dessa jornada em que a minoria alcança a carreira profissional. Esses garotos abandonam a escola pela ilusão de vencer no futebol, à qual a maioria sucumbe.

O caminho até o profissionalismo acontece por meio de um longo processo seletivo que os jovens têm de percorrer. Caso não seja selecionado, esse atleta poderá ter que abandonar a carreira involuntariamente por falta de uma equipe que o acolha. Alguns podem acabar em subempregos, à margem da sociedade, ou até mesmo em vícios de correntes dese fracasso e dessa desilusão. Isso acontece porque no auge da sua formação escolar e na Condição juvenil de desenvolvimento, eles não se preparam e não são devidamente orientados para buscar alternativas de experiências mais amplas de ocupação fora e além do futebol.

BALZANO, O N MORAIS, J. S. **A formação do jogador de futebol e sua relação Com a escola** EFDeportes, n. 172, set 2012 (adaptado)

Ao abordar o fato de, no Brasil, muitos jovens depositarem suas esperanças de futuro no futebol, o texto critica o(a)', 'E', 2.68914, 0.1005, 0.04255, NULL, 'habilidade'),
  -- Questão 20 · LC · Língua Portuguesa · Gêneros textuais e funções da linguagem · H20
  (2017, 20, 1, NULL, 'LC', 'Língua Portuguesa', 'Gêneros textuais e funções da linguagem', 20, 29586, '**Declaração de amor**

Esta é uma confissão de amor: amo a língua portuguesa. Ela não é fácil. Não é maleável. \[…\] A língua portuguesa é um verdadeiro desafio para quem escreve. Sobretudo para quem escreve tirando das coisas e das pessoas a primeira capa de superficialismo.

Às vezes ela reage diante de um pensamento mais c omplicado. As vezes se assusta com o imprevisível de uma frase. Eu gosto de manejá-la – Como gostava de estar montada num cavalo e guiá-lo pelas rédeas, às vezes a galope. Eu queria que a língua portuguesa chegasse ao máximo em minhas mãos. E este desejo todos os que escrevem têm. Um Camões e outros iguais não bastaram para nos dar para sempre uma herança de língua já feita. Todos nós que escrevemos estamos fazendo do túmulo do pensamento alguma coisa que lhe dê vida.

Essas dificuldades, nós as temos. Mas não fale do encantamento de lidar com uma língua que não foi aprofundada. O que recebi de herança não me chega.

Se eu fosse muda e também não pudesse escrever, e me perguntassem a que língua eu queria pertencer, eu diria. inglês, que é preciso e belo. Mas, como não nasci muda e pude escrever, tornou-se absolutamente claro para mim que eu queria mesmo era escrever em português. Eu até queria não ter aprendido outras línguas: só para que a minha abordagem do português fosse virgem e límpida.

LISPECTOR, C. **A descoberta do mundo** Rio de Janeiro Rocco, 1999 (adaptado).

O trecho em que Clarice Lispector declara seu amor pela língua portuguesa, acentuando seu caráter patrimonial e Sua capacidade de renovação, é', 'B', 3.0576, 1.26179, 0.08981, NULL, 'habilidade'),
  -- Questão 21 · LC · Artes · Produção e recepção de textos artísticos · H12
  (2017, 21, 1, NULL, 'LC', 'Artes', 'Produção e recepção de textos artísticos', 12, 36865, '![](/midia/enem/2017/q021/fd0a9410-0d3c-4f08-b88c-7b37485ca130.webp)

**TEXTO II**  
Na sua produção, Goeldi buscou refletir seu caminho  pessoal e político, sua melancolia e paixão sobre os intensos aspectos mais latentes em sua obra, como: cidades, peixes, urubus, caveiras, abandono, solidão, drama e medo.

ZULIETTI, L. F. **Goeldi: da melancolia ao inevitável**. Revista de Arte, Mídia e Política. Acesso em: 24 abr. 2017 (adaptado).

O gravador Oswaldo Goeldi recebeu influências de  um movimento artístico europeu do início do século XX, que apresenta as características reveladas nos traços da obra de', 'A', 1.16082, -0.47212, 0.00887, NULL, 'habilidade'),
  -- Questão 22 · LC · Língua Portuguesa · Texto argumentativo e intencionalidade · H22
  (2017, 22, 1, NULL, 'LC', 'Língua Portuguesa', 'Texto argumentativo e intencionalidade', 22, 61636, '**TEXTO I**

A língua ticuna é o idioma mais falado entre os indígenas brasileiros. De acordo com o pesquisador Aryon Rodrigues, há 40 mil índios que falam o idioma. A maioria mora ao longo do Rio Solimões, no Alto Amazonas. É a maior nação indígena do Brasil, sendo também encontrada no Peru e na Colômbia. Os ticunas falam uma língua considerada isolada, que não mantém semelhança com nenhuma outra língua indígena e apresenta complexidades em sua fonologia e sintaxe.

Sua característica principal é o uso de diferentes alturas na voz.

O uso intensivo da língua não chega a ser ameaçado pela proximidade de cidades ou mesmo pela convivência com falantes de outras línguas no interior da própria área ticuna: nas aldeias, esses outros falantes são minoritários e acabam por se submeter à realidade ticuna, razão pela qual, talvez, não representem uma ameaça linguística.

Lingua Portuguesa, n. 52, few 2010 (adaptado)

**TEXTO II**

**Riqueza da língua**

“O inglês está destinado a ser uma língua mundial em sentido mais amplo do que o latim foi na era passada e o francês é na presente”, dizia o presidente americano John Adams no século XVIII. A profecia se cumpriu o inglês é hoje a língua franca da globalização. No extremo oposto da economia linguística mundial, estão as línguas de pequenas comunidades declinantes. Calcula-se que hoje se falem de 6 000 a 7 000 línguas no mundo todo. Quase metade delas deve desaparecer nos próximos 100 anos, A última edição do Ethnologue – o mais abrangente estudo sobre as línguas mundiais -, de 2005, listava 516 línguas em risco de extinção.

Veja, n. 36, set 2007 (adaptado).

Os textos tratam de línguas de culturas completamente diferentes, cujas realidades se aproximam em função do(a)', 'D', 2.10962, 0.66029, 0.15184, NULL, 'habilidade'),
  -- Questão 23 · LC · Língua Portuguesa · Gêneros textuais e funções da linguagem · H19
  (2017, 23, 1, NULL, 'LC', 'Língua Portuguesa', 'Gêneros textuais e funções da linguagem', 19, 86768, '**A atrizes**

Naturalmente

Ela sorria

Mas não me dava trela

Trocava a roupa

Na minha frente

E ia bailar sem mais aquela

Escolhia qualquer um

Lançava olhares

Debaixo do meu nariz

Dançava colada

Em novos pares

Com um pé atrás

Com um pé a fim

–

Surgiram outras

Naturalmente

Sem nem olhar a minha Cara

Tomavam banho

Na minha frente

Para Sair com outro cara

Porém nunca me importei

Com tais amantes

(…)

com tantos filmes

Na minha mente

É natural que toda atriz

Presentemente represente

Muito para mim

CHICOBUARQUE **Carioca**, Rio de Janeiro Biscoito Fino, 2006 (fragmento)

Na Canção, Chico Buarque trabalha uma determinada função da linguagem para marcar a subjetividade do eu lírico ante as atrizes que ele admira. A intensidade dessa admiração está marcada em', 'E', 2.1562, -0.11227, 0.02547, NULL, 'habilidade'),
  -- Questão 24 · LC · Literatura · Texto literário e contexto de produção · H15
  (2017, 24, 1, NULL, 'LC', 'Literatura', 'Texto literário e contexto de produção', 15, 82891, 'E aqui, antes de continuar este espetáculo, e necessário que façamos uma advertência a todos e a cada um. Neste momento, achamos fundamental que cada um tome uma posição definida. Sem que cada um tome uma posição definida, não é possível continuarmos. É fundamental que cada um tome uma posição, seja para a esquerda, seja para a direita. Admitimos mesmo que alguns tomem uma posição neutra, fiquem de braços cruzados. Mas é preciso que cada um, uma vez tomada sua posição, fique nela! Porque senão, companheiros, as cadeiras do teatro rangem muito e ninguém ouve nada.

FERNANDES, M.; RANGEL, F. **Liberdade, liberdade**. Porto Alegre: L&PM, 2009,

A peça Liberdade, liberdade, encenada em 1964, apresenta o impasse vivido pela sociedade brasileira em face do regime vigente. Esse impasse é representado no fragmento pelo(a)', 'D', 2.01242, 0.70413, 0.0707, NULL, 'habilidade'),
  -- Questão 25 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H1
  (2017, 25, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 1, 77759, '**Uma noite em 67**, de Renato Tera e Ricardo Calil.  
Editora Planeta, 296 páginas.  
Mas foi um noite, aquela noite de sábado 21 de outubro de 1967, que parou o nosso país. Parou pra ver a finalíssima do III Festival da Record, quando um jovem de 24 anos chamado Eduardo Lobo, o Edu Lobo, saiu carregado do Teatro Paramount em São Paulo depois de ganhar o prêmio máximo do festival com _Ponteio_, que cantou acompanhado da charmosa e iniciante Marília Medalha.

Foi naquele noite que Chico Buarque entoou sua _Roda viva_ ao lado do MPB-4 de Magro, o arranjador. Que Caetano Veloso brilhou cantando _Alegria_, a_legria_ com a plateia ao com das guitarras dos Beat Boys, que Gilberto Gil apresentou a tropicalista _Domingo no parque_ com os Mutantes.

Aquela noite que acabou virando filme, em 2010, nas mãos de Renato Terra e Ricardo Calil, agora virou livro. O livro que está sendo lançado agora é a história daquela noite, ampliada e em estado que no jargão jornalístico chamamos de matéria bruta. Quem viu o filme vai se deliciar com as histórias – e algumas fofocas – que cada um tem para contar, agora sem os contes necessários que um filme exige. E quem não viu o filme tem diante de si um livro de histórias, pensando bem, de História.

VILLAS, A. Disponível em: www.cartacapital.com.br. Acessado em: 18 jun. 2014 (adaptado).

Considerando os elementos constitutivos dos gêneros textuais circulantes na sociedade, nesse fragmento de resenha predominam', 'E', 3.12296, 1.51979, 0.13822, NULL, 'habilidade'),
  -- Questão 26 · LC · Educação Física · Práticas corporais e cultura corporal · H10
  (2017, 26, 1, NULL, 'LC', 'Educação Física', 'Práticas corporais e cultura corporal', 10, 90150, 'Apesar de muitas crianças e adolescentes terem a Barbie como um exemplo de beleza, um infográfico feito pelo _site_ Rehabs.com comprovou que, caso uma mulher tivesse as medidas da boneca de plástico, ela nem estaria viva.

Não é exatamente uma novidade que as proporções da boneca mais famosa do mundo são absurdas para o mundo real. Ativistas que lutam pela construção de uma autoimagem mais saudável, pesquisadores de distúrbios alimentares e pessoas que se preocupam com o impacto da indústria cultural na psique humana apontam, há anos, a influência de modelos como a Barbie na distorção do corpo feminino.

_Pescoço_  
Com um pescoço duas vezes mais longo e 15 centímetros mais fino do que o de uma mulher, a Barbie seria incapaz de manter sua cabeça levantada.

_Cintura_  
Com uma cintura de 40 centímetros (menor do que a sua cabeça), a Barbie da vida real só teria espaço em seu corpo para acomodar metade de um rim e alguns centímetros de intestino.

_Quadril_  
O índice que mede a relação entre a cintura e o quadril da Barbie é de 0,56, o que significa que a medida da sua cintura representa 56% da circunferência de seu quadril. Esse mesmo índice, em uma mulher americana média, é de 0,8.

Disponivel em: http://oglobo.globo.com. Acesso em: 2 maio 2015.

Ao abordar as possíveis influências da indústria de brinquedos sobre a representação do corpo feminino, o texto analisa a', 'D', 0.69642, 0.37615, 0.01312, NULL, 'habilidade'),
  -- Questão 27 · LC · Língua Portuguesa · Variação linguística e norma-padrão · H26
  (2017, 27, 1, NULL, 'LC', 'Língua Portuguesa', 'Variação linguística e norma-padrão', 26, 68416, '**Nuances**

Euforia: alegria barulhenta. Felicidade: alegria silenciosa.

Gravar: quando o ator é de televisão. Filmar: quando ele quer deixar claro que não é de televisão.

Grávida: em qualquer ocasião. Gestante: em filas e assentos preferenciais.

Guardar: na gaveta. Salvar: no Computador. Salvaguardar: no Exército.

Menta: no sorvete, na bala ou no xarope.

Hortelã: na horta ou no suco de abacaxi.

Peça: quando você vai assistir. Espetáculo: quando você está em cartaz com ele.

DUVIVIER, G. Folha de S. Paulo, 24 mar. 2014 (adaptado)

O texto trata da diferença de sentido entre vocábulos muito próximos. Essa diferença é apresentada considerando-se a(s)', 'B', 3.16493, -0.22125, 0.10679, NULL, 'habilidade'),
  -- Questão 28 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H2
  (2017, 28, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 2, 55771, '![](/midia/enem/2017/q028/de217b18-c918-4279-a59c-131b0d8f4276.webp)

Campanhas publicitárias podem evidenciar problemas sociais. O Cartaz tem como finalidade', 'B', 1.24399, -0.10378, 0.02618, NULL, 'habilidade'),
  -- Questão 29 · LC · Língua Portuguesa · Gêneros textuais e funções da linguagem · H19
  (2017, 29, 1, NULL, 'LC', 'Língua Portuguesa', 'Gêneros textuais e funções da linguagem', 19, 29181, '**TEXTO I**

Fundamentam-se as regras da Gramática Normativa nas obras dos grandes escritores, em cuja linguagem as classes ilustradas põem o seu ideal de perfeição, porque nela é que se espelha o que o uso idiomático estabilizou e consagrou.

LIMA, C. H. R. Gramática normativa da língua portuguesa, Rio de Janeiro José Olympio, 1989

**TEXTO II**

Gosto de dizer. Direi melhor: gosto de palavrar. As palavras são para mim corpos tocáveis, sereias visíveis, sensualidades incorporadas. Talvez porque a sensualidade real não tem para mim interesse de nenhuma espécie – nem sequer mental ou de sonho -, transmudou-se-me o desejo para aquilo que em mim Cria ritmos Verbais, ou os escuta de Outros. Estremeço se dizem bem. Tal página de Fialho, tal página de Chateaubriand, fazem formigar toda a minha vida em todas as veias, fazem-me raivar tremulamente quieto de um prazer inatingível que estou tendo. Tal página, até, de Vieira, na sua fria perfeição de engenharia sintáctica, me faz tremer como um ramo ao vento, num delírio passivo de coisa movida.

PESSOA, F. O livro do desassossego São Paulo Brasiliense, 1986

A linguagem cumpre diferentes funções no processo de comunicação. A função que predomina nos textos I e II', 'B', 3.63616, 1.38377, 0.12723, NULL, 'habilidade'),
  -- Questão 30 · LC · Literatura · Texto literário e contexto de produção · H15
  (2017, 30, 1, NULL, 'LC', 'Literatura', 'Texto literário e contexto de produção', 15, 86322, '**Contranarciso**  
em mim  
eu vejo o outro  
e outro  
e outro

enfim dezenas  
trens passando  
vagões cheios de gente  
centenas  
o outro  
que há em mim  
é você  
você  
e você  
assim como  
eu estou em você  
eu estou nele  
em nós  
e só quando  
estamos em nós  
estamos em paz  
mesmo que estejamos a sós

Leminsky P. Toda poesia. São Paulo: Cia. das Letras, 2013.

A busca pela identidade constitui uma faceta da tradição literária, redimensionada pelo olhar contemporâneo. No poema, essa nova dimensão revela a', 'D', 2.04412, 0.95386, 0.16042, NULL, 'habilidade'),
  -- Questão 31 · LC · Educação Física · Práticas corporais e cultura corporal · H11
  (2017, 31, 1, NULL, 'LC', 'Educação Física', 'Práticas corporais e cultura corporal', 11, 32474, 'No esporte-participação ou esporte popular, a manifestação ocorre no princípio do prazer lúdico, que tem como finalidade o bem-estar social dos seus praticantes. Está associado intimamente com o lazer e o tempo livre e ocorre em espaços não comprometidos com o tempo e fora das obrigações da vida diária. Tem como propósitos a descontração, a diversão, o desenvolvimento pessoal e o relacionamento com as pessoas. Pode-se afirmar que o esporte-participação, por ser a dimensão social do esporte mais inter-relacionada com os caminhos democráticos, equilibra o quadro de desigualdades de oportunidades esportivas encontrado na dimensão esporte-performance. Enquanto o esporte-performance só permite sucesso aos talentos ou àqueles que tiveram condições, o esporte-participação favorece o prazer a todos que dele desejarem tomar parte.

GODTSFRIEDT, J. **Esporte e sua relação com a sociedade: uma síntese bibliográfica.** EFDeportes, n. 142, mar. 2010.

O sentido de esporte-participação construído no texto está fundamentalmente presente', 'E', 2.06409, 0.0301, 0.21739, NULL, 'habilidade'),
  -- Questão 32 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H3
  (2017, 32, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 3, 31891, 'Segundo quadro  
Uma sala da prefeitura. O ambiente é modesto. Durante a mutação, ouve-se um dobrado e vivas a Odorico, “viva o prefeito” etc. Estão em cena Dorotéa, Juju, Dirceu, Dulcinéa, o vigário e Odorico. Este último, à janela, discursa.

ODORICO – povo sucupirano! Agoramente já investido no cargo de Prefeito, aqui estou para receber a confirmação, a ratificação, a autenticação e por que não dizer a sagração do povo que me elegeu.

Aplausos vêm de fora.

ODORICO – eu prometi que meu primeiro ato como prefeito seria ordenar a construção do cemitério.

Aplausos, aos quais se incorporam as personagens em cena.

ODORICO – (continuando o discurso:) Botando de lado os entretantos e partindo pros finalmente, é uma alegria poder anunciar que prafrentemente vocês já poderão morrer descansados, tranquilos e desconstrangidos, na certeza de que vão ser sepultados aqui mesmo, nesta terra morna e cheirosa de Sucupira. E quem votou em mim, basta dizer isso ao padre na hora da extrema-unção, que tem enterro e cova de graça, conforme o prometido.

GOMES, D. **O bem amado**, Rio de Janeiro, Ediouro, 2012

O gênero peça teatral tem o entretenimento como uma de suas funções. Outra função relevante do gênero, explícita nesse trecho de O bem amado, é', 'A', 3.51134, 0.53792, 0.16756, NULL, 'habilidade'),
  -- Questão 33 · LC · Língua Portuguesa · Variação linguística e norma-padrão · H27
  (2017, 33, 1, NULL, 'LC', 'Língua Portuguesa', 'Variação linguística e norma-padrão', 27, 19655, 'João/Zero (Wagner Moura) é um cientista genial, mas infeliz porque há 20 anos atrás foi humilhado publicamente durante uma festa e perdeu Helena (Alinne Moraes), uma antiga e eterna paixão. Certo dia, uma experiência com um de seus inventos permite que ele faça uma viagem no tempo, retornando para aquela época e podendo interferir no seu destino. Mas quando ele retorna, descobre que sua vida mudou totalmente e agora precisa encontrar um jeito de mudar essa história, nem que para isso tenha que voltar novamente ao passado. Será que ele conseguirá acertar as coisas?

Disponível em: http://adorocinema.com. Acesso em: 4 out. 2011.

Qual aspecto da organização gramatical atualiza os eventos apresentados na resenha, contribuindo para despertar o interesse do leitor pelo filme?', 'B', 3.16284, 2.20447, 0.15292, NULL, 'habilidade'),
  -- Questão 34 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H2
  (2017, 34, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 2, 7069, '![](/midia/enem/2017/q034/e4b37290-3bc4-4ef6-b757-9065f855a1e6.webp)

Os textos publicitários são produzidos para cumprir determinadas funções comunicativas. Os objetivos desse cartaz estão voltados para a conscientização dos brasileiros sobre a necessidade de', 'B', 2.56455, -0.514, 0.08064, NULL, 'habilidade'),
  -- Questão 35 · LC · Língua Portuguesa · Texto argumentativo e intencionalidade · H24
  (2017, 35, 1, NULL, 'LC', 'Língua Portuguesa', 'Texto argumentativo e intencionalidade', 24, 90020, '**Aí pelas três da tarde**  
Nesta sala atulhada de mesas, máquinas e papéis, onde invejáveis escreventes dividiram entre si o bom senso do mundo, aplicando-se em ideias claras apesar do ruído e do mormaço, seguros ao se pronunciarem sobre problemas que afligem o homem moderno (espécie da qual você, milenarmente cansado, talvez se sinta um tanto excluído), largue tudo de repente sob os olhares a sua volta, componha uma cara de louco quieto e perigoso, faça os gestos mais calmos quanto os tais escribas mais severos, dê um largo “ciao” ao trabalho do dia, assim como quem se despede da vida, e surpreenda pouco mais tarde, com sua presença em hora tão insólita, os que estiveram em casa ocupados na limpeza dos armários, que você não sabia antes como era conduzida. Convém não responder aos olhares interrogativos, deixando crescer, por instantes, a intensa expectativa que se instala. Mas não exagere na medida e suba sem demora ao quarto, libertando aí os pés das meias e dos sapatos, tirando a roupa do corpo como se  retirasse a importância das coisas, pondo-se enfim em vestes mínimas, quem sabe até em pelo, mas sem ferir o decoro (o seu decoro, está claro), e aceitando ao mesmo tempo, como boa verdade provisória, toda mudança de comportamento.

NASSAR, R. **Menina a caminho**. São Paulo: Cia. das Letras, 1997.

Em textos de diferentes gêneros, algumas estratégias argumentativas referem-se a recursos linguístico-discursivos mobilizados para envolver o leitor. No texto, caracteriza-se como estratégia de envolvimento a', 'C', 2.11132, 1.36576, 0.19052, NULL, 'habilidade'),
  -- Questão 36 · LC · Artes · Produção e recepção de textos artísticos · H14
  (2017, 36, 1, NULL, 'LC', 'Artes', 'Produção e recepção de textos artísticos', 14, 30995, '![](/midia/enem/2017/q036/1cdf0e43-8744-480a-9e9c-1a408d15b0cf.webp)

A obra de Rubem Valentim apresenta emblemas que, baseando-se em signos de religiões afro-brasileiras, se transformam em produção artística. A obra Emblema 78 relaciona-se com o Modernismo em virtude da', 'C', 1.09319, 3.12888, 0.23786, NULL, 'habilidade'),
  -- Questão 37 · LC · Artes · Produção e recepção de textos artísticos · H12
  (2017, 37, 1, NULL, 'LC', 'Artes', 'Produção e recepção de textos artísticos', 12, 29528, '![](/midia/enem/2017/q037/4d4a90d7-9743-432c-8710-dacb137ea2d5.webp)

A instalação Dengo transformou a sala do MAM-SP em um ambiente singular, explorando como principal característica artística a', 'A', 1.36953, 0.02916, 0.02133, NULL, 'habilidade'),
  -- Questão 38 · LC · Língua Portuguesa · Variação linguística e norma-padrão · H25
  (2017, 38, 1, NULL, 'LC', 'Língua Portuguesa', 'Variação linguística e norma-padrão', 25, 68284, 'Naquela manhã de céu limpo e ar leve, devido à chuva torrencial da noite anterior, saí a caminhar com o sol ainda escondido para tomar tenência dos primeiros movimentos da vida na roça. Num demorou nem um tiquinho e o cheiro intenso do café passado por Dona Linda me invadiu as narinas e fez a fome se acordar daquela rema letárgica derivada da longa noite de sono. Levei as mãos até a água que corria pela bica feita de bambu e o contato gelado foi de arrepiar. Mas fui em frente e levei as mãos em concha até o rosto. Com o impacto, recuei e me faltou o fôlego por alguns instantes, mas o despertar foi imediato. Já aceso, entrei na cozinha na buscação de derrubar a fome e me acercar do aconchego do calor do fogão à lenha. Foi quando dei reparo da figura esguia e discreta de uma senhora acompanhada de um garoto aparentando uns cinco anos de idade já aboletada na ponta da mesa em proseio íntimo com a dona da casa. Depois de um vigoroso “Bom dia!”, de um vaporoso aperto de mãos nas  apresentações de praxe, fiquei sabendo que Dona Flor de Maio levava o filho Adão para tratamento das feridas que pipocavam por seu corpo, provocando pequenas pústulas de bordas avermelhadas.

GUIÂO, M. Disponível em: www.revistaecologico.com.br. Acesso em: 10 mar. 2014 (adaptado)

A variedade linguística da narrativa é adequada à descrição dos fatos. Por isso, a escolha de determinadas palavras e expressões usadas no texto está a serviço da', 'B', 1.96831, 0.74872, 0.12595, NULL, 'habilidade'),
  -- Questão 39 · LC · Língua Portuguesa · Variação linguística e norma-padrão · H25
  (2017, 39, 1, NULL, 'LC', 'Língua Portuguesa', 'Variação linguística e norma-padrão', 25, 39530, 'Zé Araújo começou a cantar num tom triste, dizendo aos curiosos que começaram a chegar que uma mulher tinha se ajoelhado aos pés da santa cruz e jurado em nome de Jesus um grande  amor, mas jurou e não cumpriu,  fingiu e me enganou, pra mim você mentiu, pra Deus você pecou, o coração tem razões que a própria razão desconhece, faz promessas e juras, depois esquece.  
O caboclo estava triste e inspirado. Depois dessa canção que arrepiou os cabelos da Neusa, emendou com uma valsa mais arretada ainda, cheia de palavras difíceis, mas bonita que só a gota serena. Era a história de uma boneca encantadora vista numa vitrine de cristal sobre o soberbo pedestal. Zé Araújo fechava os olhos e soltava a voz:

  
Seus cabelos tinham a cor/ Do sol a irradiar/  
Fulvos raios de amor./ Seus olhos eram circúnvagos/  
Do romantismo azul dos lagos/ Mãos liriais, uns braços divinais,/

Um corpo alvo sem par/ E os pésmuito pequenos./Enfim eu vi nesta boneca/ Uma perfeita Vênus.

CASTRO, N. L. **As pelejas de Ojuara o homem que desafiou o diabo.** São Paulo: Arx, 2006 (adaptado).

O comentário do narrador do romance “[…] emendou com uma valsa mais arretada ainda, cheia de palavras difíceis, mas bonita que só a gota serena” relaciona-se ao fato de que essa valsa é representativa de uma variedade linguística', 'A', 2.55207, 1.54953, 0.14433, NULL, 'habilidade'),
  -- Questão 40 · LC · Literatura · Texto literário e contexto de produção · H17
  (2017, 40, 1, NULL, 'LC', 'Literatura', 'Texto literário e contexto de produção', 17, 84452, 'A lavadeira começou a viver como uma serviçal que impõe respeito e não mais como escrava. Mas essa regalia súbita foi efêmera. Meus irmãos, nos frequentes deslizes que adulteravam este novo relacionamento, eram dardejados pelo olhar severo de Emilie; eles nunca suportaram de bom grado que uma índia passasse a comer na mesa da sala, usando os mesmos talheres e pratos, e comprimindo com os lábios o mesmo cristal dos copos e a mesma porcelana das xícaras de café. Uma espécie de asco e repulsa tingia-lhes o rosto, já não comiam com a mesma saciedade e recusavam-se a elogiar os pastéis de picadinho de carneiro, os folheados de nata e tâmara, e o arroz com amêndoas, dourado, exalando um cheiro de cebola tostada. Aquela mulher, sentada e muda, com o rosto rastreado de rugas, era capaz de tirar o sabor e o odor dos alimentos e de suprimir a voz e o gesto como se o seu silêncio ou a sua presença que era só silêncio impedisse o outro de viver.

HATOUM, M. **Relato de um certo Oriente****.** São Paulo: Cia. das Letras, 2000.

Ao apresentar uma situação de tensão em família, o narrador destila, nesse fragmento, uma percepção das relações humanas e sociais demarcada pelo', 'A', 3.11514, 0.51239, 0.23312, NULL, 'habilidade'),
  -- Questão 41 · LC · Língua Portuguesa · Texto argumentativo e intencionalidade · H21
  (2017, 41, 1, NULL, 'LC', 'Língua Portuguesa', 'Texto argumentativo e intencionalidade', 21, 96950, '![](/midia/enem/2017/q041/6947db40-b30c-4455-afa0-b713f578c798.webp)

Revista Bolsa, 1986. In: CARRASCOZA, J. A. **A evolução do texto publicitário**: a associação de palavras como elemento de sedução na publicidade. São Paulo: Futura, 1999 (adaptado).

Nesse cartaz publicitário de uma empresa de papel e celulose, a combinação dos elementos verbais e não verbais visa', 'E', 0.70988, 2.33551, 0.13044, NULL, 'habilidade'),
  -- Questão 42 · LC · Educação Física · Práticas corporais e cultura corporal · H9
  (2017, 42, 1, NULL, 'LC', 'Educação Física', 'Práticas corporais e cultura corporal', 9, 85925, '**Fim de semana no parque**  
Olha o meu povo nas favelas e vai perceber  
Daqui eu vejo uma caranga do ano  
Toda equipada e o tiozinho guiando  
Com seus filhos ao lado estão indo ao parque  
Eufóricos brinquedos eletrônicos  
Automaticamente eu imagino  
A molecada lá da área como é que tá  
Provavelmente correndo pra lá e pra cá  
Jogando bola descalços nas ruas de terra  
É, brincam do jeito que dá  
\[…\]  
Olha só aquele clube, que da hora  
Olha aquela quadra, olha aquele campo, olha  
Olha quanta gente  
Tem sorveteria, cinema, piscina quente

\[…\]  
Aqui não vejo nenhum clube poliesportivo  
Pra molecada frequentar nenhum incentivo  
O investimento no lazer é muito escasso  
O centro comunitário é um fracasso

RACIONAIS MCs. **Racionais MCs**. São Paulo: Zimbabwue, 1994 (fragmento)

A letra da canção apresenta uma realidade social quanto à distribuição distinta dos espaços de lazer que', 'D', 2.56616, 0.42016, 0.15803, NULL, 'habilidade'),
  -- Questão 43 · LC · Artes · Produção e recepção de textos artísticos · H14
  (2017, 43, 1, NULL, 'LC', 'Artes', 'Produção e recepção de textos artísticos', 14, 53474, '![](/midia/enem/2017/q043/b01a5852-707f-4dad-9d93-63376b294f3e.webp)

**TEXTO II**  
**Speto**  
Paulo César Silva, mais conhecido como Speto, é um grafiteiro paulista envolvido com o _skate_ e a música. O fortalecimento de sua arte ocorreu, em 1999, pela oportunidade de ver de perto as referências que trazia há tempos, ao passar por diversas cidades do Norte do Brasil em uma turnê com a banda O Rappa

Revista Zupi, n. 19, 2010

O grafite do artista paulista Speto, exposto no Museu Afro Brasil, revela elementos da cultura brasileira reconhecidos', 'D', 1.33397, -0.02592, 0.00728, NULL, 'habilidade'),
  -- Questão 44 · LC · Língua Portuguesa · Variação linguística e norma-padrão · H25
  (2017, 44, 1, NULL, 'LC', 'Língua Portuguesa', 'Variação linguística e norma-padrão', 25, 55024, 'O homem disse, Está a chover, e depois, Quem é você, Não sou daqui, Anda à procura de comida, Sim, há quatro dias que não comemos, E como sabe que são quatro dias, É um cálculo, Está sozinha, Estou com o meu marido e uns companheiros, Quantos são, Ao todo, sete, Se estão a pensar em ficar conosco, tirem daí o sentido, já somos muitos, Só estamos de passagem, Donde vêm, Estivemos internados desde que a cegueira começou, Ah, sim, a quarentena, não serviu de nada, Por que diz isso, Deixaram-nos sair, Houve um incêndio e nesse momento percebemos que os soldados que nos vigiavam tinham desaparecido, E saíram, Sim, Os vossos soldados devem ter sido dos últimos a cegar, toda a gente está cega, Toda a gente, a cidade toda, o país,

SARAMAGO, J. **Ensaio sobra a cegueira**. São Paulo: Cia. das Letras, 1995.

A cena retrata as experiências das personagens em um país atingido por uma epidemia. No diálogo, a violação de determinadas regras de pontuação', 'C', 4.51018, 0.6145, 0.19567, NULL, 'habilidade'),
  -- Questão 45 · LC · Artes · Produção e recepção de textos artísticos · H13
  (2017, 45, 1, NULL, 'LC', 'Artes', 'Produção e recepção de textos artísticos', 13, 60715, '![](/midia/enem/2017/q045/33994a70-00e3-4055-a383-d8a650b0b6ab.webp)

**TEXTO II**

No verão de 1954, o artista Robert Rauschenberg (n.1925) criou o termo combine para se referir a suas novas obras que possuíam aspectos tanto da pintura como da escultura.

Em 1958, Cama foi selecionada para ser incluída em uma exposição de jovens artistas americanos e  italianos no Festival dos dois Mundos em Spoleto, na Itália. Os responsáveis pelo festival, entretanto, se recusaram a expor a obra e a removeram para um depósito.

Embora o mundo da arte debatesse a inovação de se pendurar uma cama numa parede, Rauschenberg considerava sua obra “um dos quadros mais acolhedores que já pintei, mas sempre tive medo de que alguém quisesse se enfiar nela”.

DEMPSEY, A. **Estilos, escolas e movimentos****: guia enciclopédico da arte moderna**.  
São Paulo: Cosac e Naify, 2003.

A obra de Rauschenberg chocou o público na época em que foi feita, e recebeu forte influência de um movimento artístico que se caracterizava pela', 'B', 3.47859, 0.89063, 0.1198, NULL, 'habilidade'),
  -- Questão 46 · CH · História · Povos indígenas, africanos e diversidade cultural · H5
  (2017, 46, 1, NULL, 'CH', 'História', 'Povos indígenas, africanos e diversidade cultural', 5, 44604, 'No império africano do Mali, no século XIV, Tombuctu foi centro de um comércio internacional onde tudo era negociado — sal, escravos, marfim etc. Havia também um grande comércio de livros de história, medicina, astronomia e matemática, além de grande concentração de estudantes. A importância cultural de Tombuctu pode ser percebida por meio de um velho provérbio: “O sal vem do norte, o ouro vem do sul, mas as palavras de Deus e os tesouros da sabedoria vêm de Tombuctu”.

ASSUMPÇÃO, J. E. **África: uma história a ser reescrita**. In: MACEDO, J. R. (Org.). Desvendando a história da África. Porto Alegre: UFRGS, 2008 (adaptado).

Uma explicação para o dinamismo dessa cidade e sua importância histórica no período mencionado era o(a)', 'C', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 47 · CH · História · Idade Moderna e Contemporânea · H9
  (2017, 47, 1, NULL, 'CH', 'História', 'Idade Moderna e Contemporânea', 9, 38250, 'Após a Declaração Universal dos Direitos Humanos pela ONU, em 1948, a Unesco publicou estudos de cientistas de todo o mundo que desqualificaram as doutrinas racistas e demonstraram a unidade do gênero humano. Desde então, a maioria dos próprios cientistas europeus passou a reconhecer o caráter discriminatório da pretensa superioridade racial do homem branco e a condenar as aberrações cometidas em seu nome.

SILVEIRA, R. Os selvagens e a massa: papel do racismo científico na montagem da hegemonia ocidental. Afro-Ásia, n. 23, 1999 (adaptado).

A posição assumida pela Unesco, a partir de 1948, foi motivada por acontecimentos então recentes, dentre os quais se destacava o(a)', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 48 · CH · Filosofia · Ética e política · H23
  (2017, 48, 1, NULL, 'CH', 'Filosofia', 'Ética e política', 23, 43284, 'A moralidade, Bentham exortava, não é uma questão de agradar a Deus, muito menos de fidelidade a regras abstratas. A moralidade é a tentativa de criar a maior quantidade de felicidade possível neste mundo. Ao decidir o que fazer, deveríamos, portanto, perguntar qual curso de conduta promoveria a maior quantidade de felicidade para todos aqueles que serão afetados.

RACHELS, J. Os elementos dafilosofia moral. Barueri-SP: Manole, 2006.

Os parâmetros da ação indicados no texto estão em conformidade com uma', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 49 · CH · História · Brasil Colônia · H3
  (2017, 49, 1, NULL, 'CH', 'História', 'Brasil Colônia', 3, 81598, 'Fala-se muito nos dias de hoje em direitos do homem. Pois bem: foi no século XVIII — em 1789, precisamente — que uma Assembleia Constituinte produziu e proclamou em Paris a Declaração dos Direitos do Homem e do Cidadão. Essa Declaração se impôs como necessária para um grupo de revolucionários, por ter sido preparada por uma mudança no plano das ideias e das mentalidades: o lluminismo.

FORTES, L. R. S. O lluminismo e os reis filósofos. São Paulo: Brasiliense, 1981 (adaptado).

Correlacionando temporalidades históricas, o texto apresenta uma concepção de pensamento que tem como uma de suas bases a', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 50 · CH · História · Povos indígenas, africanos e diversidade cultural · H13
  (2017, 50, 1, NULL, 'CH', 'História', 'Povos indígenas, africanos e diversidade cultural', 13, 8172, 'Art. 231. São reconhecidos aos índios sua organização social, costumes, línguas, crenças e tradições, e os direitos originários sobre as terras que tradicionalmente ocupam, competindo à União demarcá-las, proteger e fazer respeitar todos os seus bens.

BRASIL. Constituição da República Federativa do Brasil de 1988. Disponível em: www.planalto.gov.br. Acesso em: 27 abr. 2017.

A persistência das reivindicações relativas à aplicação desse preceito normativo tem em vista a vinculação histórica fundamental entre', 'C', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 51 · CH · Sociologia · Trabalho e sociedade · H2
  (2017, 51, 1, NULL, 'CH', 'Sociologia', 'Trabalho e sociedade', 2, 49683, '![](/midia/enem/2017/q051/5a5e8107-449f-49a6-84c0-67a4db52eb4f.webp)

A fotografia, datada de 1860, é um indício da cultura escravista no Brasil, ao expressara', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 52 · CH · Geografia · Espaço urbano e população · H19
  (2017, 52, 1, NULL, 'CH', 'Geografia', 'Espaço urbano e população', 19, 82228, 'A configuração do espaço urbano da região do Entorno do Distrito Federal assemelha-se às demais aglomerações urbanas e regiões metropolitanas do país, onde é facilmente identificável a constituição de um centro dinâmico e desenvolvido, onde se concentram as oportunidades de trabalho e os principais serviços, e a constituição de uma região periférica concentradora de população de baixa renda, com acesso restrito às principais atividades com capacidade de acumulação e produtividade, e aos serviços sociais e infraestrutura básica.

CAIADO, M. C. **A migração intrametropolitana e o processo de estruturação do espaço urbano da Região Integrada de Desenvolvimento do Distrito Federal e Entorno.** In: HOGAN, D. J. et al. (Org ). Migração e ambiente nas aglomerações urbanas. Campinas: Nepo/Unicamp, 2002.

A organização interna do aglomerado urbano descrito é resultado da ocorrência do processo de', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 53 · CH · Geografia · Espaço agrário, indústria e economia · H7
  (2017, 53, 1, NULL, 'CH', 'Geografia', 'Espaço agrário, indústria e economia', 7, 45306, 'México, Colômbia, Peru e Chile decidiram seguir um caminho mais curto para a integração regional. Os quatro países, em meados de 2012, criaram a Aliança do Pacífico e eliminaram, em 2013, as tarifas aduaneiras de 90% do total de produtos comercializados entre suas fronteiras.

OLIVEIRA, E. **Aliança do Pacífico se fortalece e Mercosul fica à sua sombra**. O Globo, 24 fev. 2013 (adaptado)

O acordo descrito no texto teve como objetivo econômico para os países-membros', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 54 · CH · Geografia · Geografia física e questões ambientais · H26
  (2017, 54, 1, NULL, 'CH', 'Geografia', 'Geografia física e questões ambientais', 26, 84226, '![](/midia/enem/2017/q054/b4587b09-f5c4-4e31-a586-0a1ea9b169c1.webp)

A leitura dos dados revela que as áreas com maior cobertura vegetal têm o potencial de intensificar o processo de', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 55 · CH · Geografia · Geografia física e questões ambientais · H28
  (2017, 55, 1, NULL, 'CH', 'Geografia', 'Geografia física e questões ambientais', 28, 83848, 'O desgaste acelerado sempre existirá se o agricultor não tiver o devido cuidado de combater as causas, relacionadas a vários processos, tais como: empobrecimento químico e lixiviação provocados pelo esgotamento causado pelas colheitas e pela lavagem vertical de nutrientes da água que se infiltra no solo, bem como pela retirada de elementos nutritivos com as colheitas. Os nutrientes retirados, quando não repostos, são comumente substituídos por elementos tóxicos, como, por exemplo, o alumínio.

LEPSCH, I. **Formação e conservação dos solos.** São Paulo: Oficina de Textos, 2002 (adaptado).

A dinâmica ambiental exemplificada no texto gera a seguinte consequência para o solo agricultável:', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 56 · CH · Geografia · Espaço agrário, indústria e economia · H18
  (2017, 56, 1, NULL, 'CH', 'Geografia', 'Espaço agrário, indústria e economia', 18, 84165, 'Os maiores consumidores da infraestrutura logística para exportação no Brasil são os produtos a granel, dentre os quais se destacam o minério de ferro, petróleo e seus derivados e a soja, que, por possuírem baixo valor agregado, e por serem movimentados em grandes volumes, necessitam de uma infraestrutura de grande porte e baixos custos. No caso da soja, a infraestrutura deixa muito a desejar, resultando em enormes filas de navios, caminhões e trens, que, por ficarem grande parte do tempo ociosos nas filas, têm seu custo majorado, onerando fortemente o exportador, afetando sua margem de lucro e ameaçando nossa competitividade internacional.

FLEURY, P F. **A infraestrutura e os desafios logísticos das exportações brasileiras.** Rio de Janeiro: CEL; Coppead; UFRJ, 2005 (adaptado).

No contexto do início do século XXI, uma ação para solucionar os problemas logísticos da soja apresentados no texto seria a', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 57 · CH · Geografia · Espaço agrário, indústria e economia · H17
  (2017, 57, 1, NULL, 'CH', 'Geografia', 'Espaço agrário, indústria e economia', 17, 84192, 'A diversidade de atividades relacionadas ao setor terciário reforça a tendência mais geral de desindustrialização de muitos dos países desenvolvidos sem que estes, contudo, percam o comando da economia. Essa mudança implica nova divisão internacional do trabalho, que não é mais apoiada na clara segmentação setorial das atividades econômicas.

RIO, G. A. P. **A espacialidade da economia.** In: CASTRO, I. E.; GOMES, P. C. C.; CORRÊA, R. L. (Org.). **Olhares geográficos: modos de ver e viver o espaço.** Rio de Janeiro: Bertrand Brasil, 2012 (adaptado).

Nesse contexto, o fenômeno descrito tem como um de seus resultados a', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 58 · CH · Sociologia · Pensamento sociológico · H24
  (2017, 58, 1, NULL, 'CH', 'Sociologia', 'Pensamento sociológico', 24, 20109, 'Muitos países se caracterizam por terem populações multiétnicas. Com frequência, evoluíram desse modo ao longo de séculos. Outras sociedades se tornaram multiétnicas mais rapidamente, como resultado de políticas incentivando a migração, ou por conta de legados coloniais e imperiais.

GIDDENS,A. **Sociologia**. Porto Alegre: Penso, 2012 (adaptado)

Do ponto de vista do funcionamento das democracias contemporâneas, o modelo de sociedade descrito demanda, simultaneamente,', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 59 · CH · Geografia · Geografia física e questões ambientais · H6
  (2017, 59, 1, NULL, 'CH', 'Geografia', 'Geografia física e questões ambientais', 6, 81916, '![](/midia/enem/2017/q059/6948e245-25f2-4e37-80be-48b113665300.webp)

![](/midia/enem/2017/q059/0d9be71d-f646-45e8-b381-585fb13d1613.webp)

As temperaturas médias mensais e as taxas de pluviosidade expressas no climograma apresentam o clima típico da seguinte cidade:', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 60 · CH · Geografia · Espaço agrário, indústria e economia · H24
  (2017, 60, 1, NULL, 'CH', 'Geografia', 'Espaço agrário, indústria e economia', 24, 82451, 'Procuramos demonstrar que o desenvolvimento pode ser visto como um processo de expansão das liberdades reais que as pessoas desfrutam. O enfoque nas liberdades humanas contrasta com visões mais restritas de desenvolvimento, como as que identificam desenvolvimento com crescimento do Produto Nacional Bruto, ou industrialização. O crescimento do PNB pode ser muito importante como um meio de expandir as liberdades. Mas as liberdades dependem também de outros determinantes, como os serviços de educação e saúde e os direitos civis.

SEN, A. **Desenvolvimento como liberdade.** São Paulo: Cia. das Letras, 2010.

A concepção de desenvolvimento proposta no texto fundamenta-se no vínculo entre', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 61 · CH · Geografia · Espaço agrário, indústria e economia · H9
  (2017, 61, 1, NULL, 'CH', 'Geografia', 'Espaço agrário, indústria e economia', 9, 31360, 'A primeira Guerra do Golfo, genuinamente apoiada pelas Nações Unidas e pela comunidade internacional, assim como a reação imediata ao Onze de Setembro, demonstravam a força da posição dos Estados Unidos na era pós-soviética.

HOBSBAWM, E. **Globalização, democracia e terrorismo**. São Paulo: Cia. das Letras, 2007.

Um aspecto que explica a força dos Estados Unidos, apontada pelo texto, reside no(a)', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 62 · CH · Geografia · Espaço agrário, indústria e economia · H8
  (2017, 62, 1, NULL, 'CH', 'Geografia', 'Espaço agrário, indústria e economia', 8, 78146, 'O New Deal visa restabelecer o equilíbrio entre o custo de produção e o preço, entre a cidade e o campo, entre os preços agrícolas e os preços industriais, reativar o mercado interno — o único que é importante —, pelo controle de preços e da produção, pela revalorização dos salários e do poder aquisitivo das massas, isto é, dos lavradores e operários, e pela regulamentação das condições de emprego.

CROUZET,M. Os Estados perante a crise. In: História geral das civilizações.São Paulo: Difel, 1966(adaptado).

Tendo como referência os condicionantes históricos do entreguerras, as medidas governamentais descritas objetivavam', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 63 · CH · História · Brasil República · H1
  (2017, 63, 1, NULL, 'CH', 'História', 'Brasil República', 1, 25316, 'E venham, então, os alegres incendiários de dedos carbonizados! Vamos! Ateiem fogo às estantes das bibliotecas! Desviem o curso dos canais, para inundar os museus! Empunhem as picaretas, os machados, os martelos e deitem abaixo sem piedade as cidades veneradas!

MARINETTI, F.T. **Manifesto futurista.** Disponível em : www.sibila.com.br. Acesso em: 2 Ago.2012(adaptado).

Que princípio marcante do Futurismo e comum a várias correntes artísticas e culturais das primeiras três décadas do século XX está destacado no texto?', 'C', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 64 · CH · História · Brasil República · H12
  (2017, 64, 1, NULL, 'CH', 'História', 'Brasil República', 12, 67329, 'Uma sociedade é uma associação mais ou menos autossuficiente de pessoas que em suas relações mútuas reconhecem certas regras de conduto com obrigatórias e que, na maioria das vezes, agem de acordo com elas. Uma sociedade é bom ordenada não apenas quando está planejada para promover o bem de seus membros, mas quando é também efetivamente regulada por uma concepção pública de justiça. Isto é, trata-se de uma sociedade na qual todos aceitam, e sabem que os outros aceitam, o mesmo princípio de justiça.

RAWLS, J. **Uma teoria da justiça**. São Paulo: Martins Fontes, 1997. Adaptado.

A visão expressa nesse texto do século XX remete a qual aspecto do pensamento moderno?', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 65 · CH · Filosofia · Filosofia antiga e medieval · H3
  (2017, 65, 1, NULL, 'CH', 'Filosofia', 'Filosofia antiga e medieval', 3, 96575, 'A representação de Demócrito é semelhante à de Anaxágoras, na medida em que um infinitamente múltiplo é a origem; mas nele a determinação dos princípios fundamentais aparece de maneira tal que contém aquilo que para o que foi formado não é, absolutamente, o aspecto simples para si. Por exemplo, partículas de carne e de ouro seriam princípios que, através de sua concentração, formam aquilo que aparece como figura.

HEGEL, G.W. Crítica moderna. In:SOUZA, J.C. (Org.). Os pré-socráticos: vida e obra. São Paulo: Nova Cultural, 2000 (adaptado).

O texto faz uma apresentação crítica acerca do pensamento de Demócrito, segundo o qual o “princípio constitutivo das coisas” estava representado pelo(a)', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 66 · CH · Filosofia · Filosofia antiga e medieval · H11
  (2017, 66, 1, NULL, 'CH', 'Filosofia', 'Filosofia antiga e medieval', 11, 66214, 'Uma conversação de tal natureza transforma o ouvinte; o contato de Sócrates paralisa e embaraça; leva a refletir sobre si mesmo, a imprimir à atenção uma direção incomum: os temperamentais, como Alcibíades, sabem que encontrarão junto dele todo o bem de que são capazes, mas fogem porque receiam essa imfuência poderosa, que os leva a se censurarem. É sobretudo a esses jovens, muitos quase crianças, que ele tenta imprimir sua orientação.

BRÉHIER,E. História da filosofia. São Paulo: Mestre Jou, 1977.

O texto evidencia características do modo de vida socrático, que se baseava na', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 67 · CH · Sociologia · Cidadania, Estado e direitos · H12
  (2017, 67, 1, NULL, 'CH', 'Sociologia', 'Cidadania, Estado e direitos', 12, 75940, 'A grande maioria dos países ocidentais democráticos adotou o Tribunal Constitucional como mecanismo de controle dos demais poderes. A inclusão dos Tribunais no cenário político implicou alterações no cálculo para a implementação de políticas públicas. O governo, além de negociar seu plano político com o Parlamento, teve que se preocupar em não infringir a Constituição. Essa nova arquitetura institucional propiciou o desenvolvimento de um ambiente político que viabilizou a participação do Judiciário nos processos decisórios.

CARVALHO, E. R. **Revista de Sociologia e Política**, n. 23, nov. 2004 (adaptado).

O texto faz referência a uma importante mudança na dinâmica de funcionamento dos Estados contemporâneos que, no caso brasileiro, teve como consequência a', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 68 · CH · Geografia · Geografia física e questões ambientais · H29
  (2017, 68, 1, NULL, 'CH', 'Geografia', 'Geografia física e questões ambientais', 29, 84128, 'Ao destruir uma paisagem de árvores de troncos retorcidos, folhas e arbustos ásperos sobre os solos ácidos, não raro laterizados ou tomados pelas formas bizarras dos cupinzeiros, essa modernização lineariza e aparentemente não permite que se questione a pretensão modernista de que a forma deve seguir a função.

HAESBAERT,R. **“Gaúchos” e baianos no “novo” Nordeste: entre a globalização econômica e a reinvenção das identidades territoriais**. In: CASTRO, I.E; GOMES,P.C.; CORRÊA,R.L.(Org.). Brasil:questões atuais da reorganização do território. Rio de Janeiro: Bertrand Brasil, 2008.

O processo descrito ocorre em um área biogeográfica com predomínio de vegetação', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 69 · CH · Geografia · Geografia física e questões ambientais · H17
  (2017, 69, 1, NULL, 'CH', 'Geografia', 'Geografia física e questões ambientais', 17, 6990, 'A instalação de uma refinaria obedece a diversos fatores técnicos. Um dos mais importantes é a localização, que deve ser próxima tanto dos centros de consumo como das áreas de produção. A Petrobras possui refinarias estrategicamente distribuídas pelo país. Elas são responsáveis pelo processamento de milhões de barris de petróleo por dia, suprindo o mercado com derivados que podem ser obtidos a partir de petróleo nacional ou importado.

Murta, Energia: o vício da civilização, crise energética e alternativas sustentáveis. Rio de Janeiro Caramond 2011

A territorialização de uma unidade produtiva depende de diversos fatores locacionais. A partir da leitura do texto, o fator determinante para a instalação das refinarias de petróleo é a proximidade a', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 70 · CH · Geografia · Espaço agrário, indústria e economia · H16
  (2017, 70, 1, NULL, 'CH', 'Geografia', 'Espaço agrário, indústria e economia', 16, 43294, 'Mas era sobretudo a lã que os compradores, vindos da Flandres ou da Itália, procuravam por toda a parte. Para satisfazê-los, as raças foram melhoradas através do aumento progressivo das suas dimensões. Esse crescimento prosseguiu durante todo o século XIII, e as abadias da Ordem de Cister, onde eram utilizados os métodos mais racionais de criação de gado, desempenharam certamente um papel determinante nesse aperfeiçoamento.

DUBYG. Economia rural e vida no campo no Ocidente medieval Lisboa: Estampa, 1987 (adaptado)

O texto aponta para a relação entre aperfeiçoamento da atividade pastoril e avanço técnico na Europa Ocidental feudal, que resultou do(a)', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 71 · CH · Geografia · Geografia física e questões ambientais · H14
  (2017, 71, 1, NULL, 'CH', 'Geografia', 'Geografia física e questões ambientais', 14, 76970, '![](/midia/enem/2017/q071/3b3f7bfa-864f-4176-8792-3363bca336a6.webp)

Comparando os dados das hidrelétricas, uma característica territorial positiva de Belo Monte é o(a)', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 72 · CH · Geografia · Geografia física e questões ambientais · H27
  (2017, 72, 1, NULL, 'CH', 'Geografia', 'Geografia física e questões ambientais', 27, 79027, 'Trata-se da perda progressiva da produtividade de biomas inteiros, afetando parcelas muito expressivas dos domínios subúmidos e semiáridos em todas as regiões quentes do mundo. É nessas áreas, ecologicamente transicionais, que pressão sobre a biomassa se faz sentir com muita força, devido à retirada da cobertura florestal, ao superpastoreio e às atividades mineradoras não controladas, desencadeando um quadro agudo de degradação ambiental, refletido pela incapacidade de suporte para o desenvolvimento de espécies vegetais, seja uma floresta natural ou plantações agrícolas.

CONTI, J. B. A geografia física e as relações sociedade-natureza no mundo tropical, In: CARLOS, A. F. A. (Org.). **Novos caminhos da geografia**. São Paulo:

O texto enfatiza uma consequência da relação conflituosa entre a sociedade humana e o ambiente, que diz respeito', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 73 · CH · Geografia · Espaço urbano e população · H8
  (2017, 73, 1, NULL, 'CH', 'Geografia', 'Espaço urbano e população', 8, 67012, 'O fenômeno da mobilidade populacional vem, desde as últimas décadas do século XX, apresentando transformações significativas no seu comportamento, não só no Brasil como também em outras partes do mundo. Esses novos processos se materializam, entre outros aspectos, na dimensão interna, pelo redirecionamento dos fluxos migratórios para as cidades médias, em detrimento dos grandes centros urbanos; pelos deslocamentos de curta duração e a distâncias menores; pelos movimentos pendulares, que passam a assumir maior relevância nas estratégias de sobrevivência, não mais restritos aos grandes aglomerados urbanos.

OLIVEIRA, L. A. P. **Reflexões sobre os deslocamentos populacionais no Brasil.** Rio de Janeiro: IBGE, 2011 (adaptado).

A redefinição dos fluxos migratórios internos no Brasil, no período apontado no texto, tem como causa a intensificação do processo de', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 74 · CH · Sociologia · Cidadania, Estado e direitos · H22
  (2017, 74, 1, NULL, 'CH', 'Sociologia', 'Cidadania, Estado e direitos', 22, 47012, 'A participação da mulher no processo de decisão política ainda é extremamente limitada em praticamente todos os países, independentemente do regime econômico e social e da estrutura institucional vigente em casa um deles. É fato público e notório, além de empiricamente comprovado, que as mulheres estão em geral sub-representadas nos órgãos do poder, pois a proporção não corresponde jamais ao peso relativo dessa parte da população.

TABAK, G, **Mulheres públicas**: participação política e poder. Rio de Janeiro: Letra Capital, 2002.

No âmbito do Poder Legislativo brasileiro, a tentativa de reverter esse quadro de sub-representação tem envolvido a implementação, pelo Estado, de', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 75 · CH · Geografia · Geopolítica e cartografia · H15
  (2017, 75, 1, NULL, 'CH', 'Geografia', 'Geopolítica e cartografia', 15, 37521, 'Palestinos se agruparam em frente a aparelhos de televisão e telas montadas ao ar livre em Ramalah, na Cisjordânia, para acompanhar o voto da resolução que pedia o reconhecimento da chamada Palestina como um Estado observador não membro da Organização das Nações Unidas (ONU). O objetivo era esperar pelo nascimento, ao menos formal, de um Estado palestino. Depois da aprovação da resolução, centenas de pessoas foram à praça da cidade com bandeiras palestinas, soltaram fogos de artifício, fizeram buzinaços e dançaram pelas ruas. Aprovada com 138 votos dos 193 da Assembleia-Geral, a resolução eleva o _status_ do Estado palestino perante a organização.

**Palestinos comemoram elevação de _status_ na ONU com bandeiras e fogos**. Disponível em: http://folha.com. Acesso em: 4 dez. 2012 (adaptado).

A mencionada resolução da ONU referendou o(a)', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 76 · CH · História · Povos indígenas, africanos e diversidade cultural · H11
  (2017, 76, 1, NULL, 'CH', 'História', 'Povos indígenas, africanos e diversidade cultural', 11, 29085, 'Sou filho natural de uma negra, africana livre, da Costa da Mina (Nagô de Nação), de nome Luiza Mahin, pagã, que sempre recusou o batismo e a doutrina cristã. Minha mãe era baixa de estatura, magra, bonita, a cor era de um preto retinto e sem lustro, tinha os dentes alvíssimos como a neve, era muito altiva, geniosa, insofrida. Dava-se ao comércio — era quitandeira, muito laboriosa e, mais de uma vez, na Bahia, foi presa como suspeita de envolver-se em planos de insurreição de escravos, que não tiveram efeito.

AZEVEDO, E. “Lá vai verso!”: Luiz Gama e as primeiras trovas burlescas de Getulino. In: CHALHOUB, S.; PEREIRA, L. A. M. **A história contada**: capítulos de história social da literatura no Brasil. Rio de Janeiro: Nova Fronteira, 1998 (adaptado).

Nesse trecho de suas memórias, Luiz Gama ressalta a importância dos(as)', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 77 · CH · Geografia · Geopolítica e cartografia · H6
  (2017, 77, 1, NULL, 'CH', 'Geografia', 'Geopolítica e cartografia', 6, 8456, '![](/midia/enem/2017/q077/6f74082c-ebf5-4382-8a8e-4e4bb09c08cf.webp)

SALGADO-LABOURIAU, M. L. **História ecológica da Terra**. São Paulo: Edgard Blucher, 1994 (adaptado).

Nas imagens constam informações sobre a formação de brisas em áreas litorâneas. Esse processo é resultado de', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 78 · CH · Sociologia · Tecnologia, mídia e sociedade · H21
  (2017, 78, 1, NULL, 'CH', 'Sociologia', 'Tecnologia, mídia e sociedade', 21, 25281, 'Durante o Estado Novo, os encarregados da propaganda procuraram aperfeiçoar-se na arte da empolgação e envolvimento das “multidões” através das mensagens políticas. Nesse tipo de discurso, o significado das palavras importa pouco, pois, como declarou Goebbels, “não falamos para dizer alguma coisa, mas para obter determinado efeito”.

CAPELATO, M. H. Propaganda política e controle dos meios de comunicação. In: PANDOLFI, D. (Org.). **Repensando o Estado Novo**. Rio de Janeiro: FGV, 1999.

O controle sobre os meios de comunicação foi uma marca do Estado Novo, sendo fundamental à propaganda política, na medida em que visava', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 79 · CH · História · Antiguidade e Idade Média · H4
  (2017, 79, 1, NULL, 'CH', 'História', 'Antiguidade e Idade Média', 4, 83836, '**TEXTO I**

Sólon é o primeiro nome grego que nos vem à mente quando terra e dívida são mencionadas juntas. Logo depois de 600 a.C., ele foi designado “legislador” em Atenas, com poderes sem precedentes, porque a exigência de redistribuição de terras e o cancelamento das dívidas não podiam continuar bloqueados pela oligarquia dos proprietários de terra por meio da força ou de pequenas concessões.

FINLEY, M. **Economia e sociedade na Grécia antiga**. São Paulo: WMF Martins Fontes, 2013 (adaptado).

**TEXTO II**

A “Lei das Doze Tábuas” se tornou um dos textos fundamentais do direito romano, uma das principais heranças romanas que chegaram até nós. A publicação dessas leis, por volta de 450 a.C., foi importante, pois o conhecimento das “regras do jogo” da vida em sociedade é um instrumento favorável ao homem comum e potencialmente limitador da hegemonia e arbítrio dos poderosos.

FUNARI, P. P. **Grécia e Roma**. São Paulo: Contexto, 2011 (adaptado).

O ponto de convergência entre as realidades sociopolíticas indicadas nos textos consiste na ideia de que a', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 80 · CH · Geografia · Espaço agrário, indústria e economia · H15
  (2017, 80, 1, NULL, 'CH', 'Geografia', 'Espaço agrário, indústria e economia', 15, 30150, 'Com a Lei de Terras de 1850, o acesso à terra só passou a ser possível por meio da compra com pagamento em dinheiro. Isso limitava, ou mesmo praticamente impedia, o acesso à terra para os trabalhadores escravos que conquistavam a liberdade.

OLIVEIRA, A. U. Agricultura brasileira: transformações recentes. In: ROSS, J. L. S. **Geografia do** **Brasil**. São Paulo: Edusp. 2009.

O fato legal evidenciado no texto acentuou o processo de', 'C', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 81 · CH · História · Brasil República · H10
  (2017, 81, 1, NULL, 'CH', 'História', 'Brasil República', 10, 82449, 'Estão aí, como se sabe, dois candidatos à presidência, os senhores Eduardo Gomes e Eurico Dutra, e um terceiro, o senhor Getúlio Vargas, que deve ser candidato de algum grupo político oculto, mas é também o candidato popular. Porque há dois “queremos”: o “queremos” dos que querem ver se continuam nas posições e o “queremos” popular… Afinal, o que é que o senhor Getúlio Vargas é? É fascista? É comunista? É ateu? É cristão? Quer sair? Quer ficar? O povo, entretanto, parece que gosta dele por isso mesmo, porque ele é “à moda da casa”.

**A Democracia**. 16 set. 1945, apud GOMES, A. C.; D’ARAÚJO, M. C. **Getulismo e trabalhismo**. São Paulo: Ática, 1989.

O movimento político mencionado no texto caracterizou-se por', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 82 · CH · História · Brasil República · H2
  (2017, 82, 1, NULL, 'CH', 'História', 'Brasil República', 2, 7962, 'O instituto popular, de acordo com o exame da razão, fez da figura do alferes Xavier o principal dos inconfidentes, e colocou os seus parceiros a meia ração de glória. Merecem, decerto, a nossa estima aqueles outros; eram patriotas. Mas o que se ofereceu a carregar com os pecadores de Israel, o que chorou de alegria quando viu comutada a pena de morte dos seus companheiros, pena que só ia ser executada nele, o enforcado, o esquartejado, o decapitado, esse tem de receber o prêmio na proporção do martírio, e ganhar por todos, visto que pagou por todos.

ASSIS, M. **Gazeta de Notícias**, n. 114, 24 abr. 1892.

No processo de transição para a República, a narrativa machadiana sobre a Inconfidência Mineira associa', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 83 · CH · Geografia · Espaço agrário, indústria e economia · H13
  (2017, 83, 1, NULL, 'CH', 'Geografia', 'Espaço agrário, indústria e economia', 13, 24935, 'No período anterior ao golpe militar de 1964, os documentos episcopais indicavam para os bispos que o desenvolvimento econômico, e claramente o desenvolvimento capitalista, orientando-se no sentido da justa distribuição da riqueza, resolveria o problema da miséria rural e, consequentemente, suprimiria a possibilidade do proselitismo e da expansão comunista entre os camponeses. Foi nesse sentido que o golpe de Estado, de 31 de março de 1964, foi acolhido pela Igreja.

MARTINS, J. S. **A política do Brasil**: lúmpen e místico. São Paulo: Contexto, 2011 (adaptado).

Em que pesem as divergências no interior do clero após a instalação da ditadura civil-militar, o posicionamento mencionado no texto fundamentou-se no entendimento da hierarquia católica de que o(a)', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 84 · CH · Sociologia · Cidadania, Estado e direitos · H25
  (2017, 84, 1, NULL, 'CH', 'Sociologia', 'Cidadania, Estado e direitos', 25, 27214, 'O conceito de democracia, no pensamento de Habermas, é construído a partir de uma dimensão procedimental, calcada no discurso e na deliberação. A legitimidade democrática exige que o processo de tomada de decisões políticas ocorra a partir de uma ampla discussão pública, para somente então decidir. Assim, o caráter deliberativo corresponde a um processo coletivo de ponderação e análise, permeado pelo discurso, que antecede a decisão.

VITALE, D. Jürgen Habermas, modernidade e democracia deliberativa. **Cadernos do CRH (UFBA)**, v. 19, 2006 (adaptado).

O conceito de democracia proposto por Jürgen Habermas pode favorecer processos de inclusão social. De acordo com o texto, é uma condição para que isso aconteça o(a)', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 85 · CH · Filosofia · Filosofia moderna e contemporânea · H23
  (2017, 85, 1, NULL, 'CH', 'Filosofia', 'Filosofia moderna e contemporânea', 23, 47840, 'Uma pessoa vê-se forçada pela necessidade a pedir dinheiro emprestado. Sabe muito bem que não poderá pagar, mas vê também que não lhe emprestarão nada se não prometer firmemente pagar em prazo determinado. Sente a tentação de fazer a promessa; mas tem ainda consciência bastante para perguntar a si mesma: não é proibido e contrário ao dever livrar-se de apuros desta maneira? Admitindo que se decida a fazê-lo, a sua máxima de ação seria: quando julgo estar em apuros de dinheiro, vou pedi-lo emprestado e prometo pagá-lo, embora saiba que tal nunca sucederá.

KANT, I. **Fundamentação da metafísica dos costumes**. São Paulo: Abril Cultural, 1980.

De acordo com a moral kantiana, a “falsa promessa de pagamento” representada no texto', 'C', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 86 · CH · Geografia · Geografia física e questões ambientais · H30
  (2017, 86, 1, NULL, 'CH', 'Geografia', 'Geografia física e questões ambientais', 30, 18647, 'O terremoto de 8,8 na escala Richter que atingiu a costa oeste do Chile, em fevereiro, provocou mudanças significativas no mapa da região. Segundo uma análise preliminar, toda a cidade de Concepción se deslocou pelo menos três metros para o oeste. Buenos Aires moveu-se cerca de 2,5 centímetros para oeste, enquanto Santiago, mais próxima do local do evento, deslocou-se quase 30 centímetros para o oeste-sudoeste. As cidades de Valparaíso, no Chile, e Mendoza, na Argentina, também tiveram suas posições alteradas significativamente (13,4 centímetros e 8,8 centímetros, respectivamente).

**Revista InfoGNSS**, Curitiba, ano 6, n. 31, 2010.

No texto, destaca-se um tipo de evento geológico frequente em determinadas partes da superfície terrestre. Esses eventos estão concentrados em', 'C', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 87 · CH · Geografia · Geografia física e questões ambientais · H26
  (2017, 87, 1, NULL, 'CH', 'Geografia', 'Geografia física e questões ambientais', 26, 79005, '![](/midia/enem/2017/q087/a29bc279-ba56-4fe4-aeb0-ff72098524ca.webp)

Disponível em: http://img0.cptec.inpe.br. Acesso em: 25 ago. 2014 (adaptado).

![](/midia/enem/2017/q087/d6ce35bb-244b-48b8-9647-e22f10d2a987.webp)

Disponível em: http://imagens.climatempo.com.br. Acesso em: 25 ago. 2014 (adaptado).

No dia em que foram colhidos os dados meteorológicos apresentados, qual fator climático foi determinante para explicar os índices de umidade relativa do ar nas regiões Nordeste e Sul?', 'C', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 88 · CH · Filosofia · Filosofia antiga e medieval · H1
  (2017, 88, 1, NULL, 'CH', 'Filosofia', 'Filosofia antiga e medieval', 1, 24918, 'Se, pois, para as coisas que fazemos existe um fim que desejamos por ele mesmo e tudo o mais é desejado no interesse desse fim; evidentemente tal fim será o bem, ou antes, o sumo bem. Mas não terá o conhecimento, porventura, grande influência sobre essa vida? Se assim é, esforcemo-nos por determinar, ainda que em linhas gerais apenas, o que seja ele e de qual das ciências ou faculdades constitui o objeto. Ninguém duvidará de que o seu estudo pertença à arte mais prestigiosa e que mais verdadeiramente se pode chamar a arte mestra. Ora, a política mostra ser dessa natureza, pois é ela que determina quais as ciências que devem ser estudadas num Estado, quais são as que cada cidadão deve aprender, e até que ponto; e vemos que até as faculdades tidas em maior apreço, como a estratégia, a economia e a retórica, estão sujeitas a ela. Ora, como a política utiliza as demais ciências e, por outro lado, legisla sobre o que devemos e o que não devemos fazer, a finalidade dessa ciência deve abranger as das outras, de modo que essa finalidade será o bem humano.

ARISTÓTELES. Ética a Nicômaco. In: **Pensadores**. São Pauto: Nova Cultural, 1991 (adaptado).

Para Aristóteles, a relação entre o sumo bem e a organização da pólis pressupõe que', 'C', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 89 · CH · Geografia · Espaço agrário, indústria e economia · H20
  (2017, 89, 1, NULL, 'CH', 'Geografia', 'Espaço agrário, indústria e economia', 20, 23043, 'O comércio soube extrair um bom proveito da interatividade própria do meio tecnológico. A possibilidade de se obter um alto desenho do perfil de interesses do usuário, que deverá levar às últimas consequências o princípio da oferta como isca para o desejo consumista, foi o principal deles.

SANTAELLA, L. **Culturas e artes do pós-humano**: da cultura das mídias à cibercultura. São Paulo: Paulus, 2003 (adaptado).

Do ponto de vista comercial, o avanço das novas tecnologias, indicado no texto, está associado à', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 90 · CH · História · Povos indígenas, africanos e diversidade cultural · H4
  (2017, 90, 1, NULL, 'CH', 'História', 'Povos indígenas, africanos e diversidade cultural', 4, 49661, '![](/midia/enem/2017/q090/382a1a12-19d7-4c42-8e94-fd33fd9c9477.webp)

Elaborada em 1969, a releitura contida na Figura 2 revela aspectos de uma trajetória e obra dedicadas à', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 91 · CN · Química · Transformações e reações químicas · H7
  (2017, 91, 2, NULL, 'CN', 'Química', 'Transformações e reações químicas', 7, 29460, 'A toxicidade de algumas substâncias é normalmente representada por um índice conhecido como DL50 (dose letal mediana). Ele representa a dosagem aplicada a uma população de seres vivos que mata 50% desses indivíduos e é normalmente medido utilizando-se ratos como cobaias. Esse índice é muito importante para os seres humanos, pois ao se extrapolar os dados obtidos com o uso de cobaias, pode-se determinar o nível tolerável de contaminação de alimentos, para que possam ser consumidos de forma segura pelas pessoas. O quadro apresenta três pesticidas e suas toxicidades. A unidade mg/kg indica a massa da substância ingerida pela massa da cobaia.

![](/midia/enem/2017/q091/1af39a67-d332-437c-8496-b3627d2f1dfd.webp)

Sessenta ratos, com massa de 200 g cada, foram divididos em três grupos de vinte. Três amostras de ração, contaminadas, cada uma delas com um dos pesticidas indicados no quadro, na concentração de 3 mg por grama de ração, foram administradas para cada grupo de cobaias. Cada rato consumiu 100g de ração.

Qual(ais) grupo(s) terá(ão) uma mortalidade mínima de 10 ratos?', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 92 · CN · Biologia · Saúde e doenças · H2
  (2017, 92, 2, NULL, 'CN', 'Biologia', 'Saúde e doenças', 2, 59980, 'Os medicamentos são rotineiramente utilizados pelo ser humano com o intuito de diminuir ou, por muitas vezes, curar possíveis transtornos de saúde. Os antibióticos são grupos de fármacos inseridos no tratamento de doenças causadas por bactérias.

Na terapêutica das doenças mencionadas, alguns desses fármacos atuam', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 93 · CN · Física · Eletricidade e magnetismo · H17
  (2017, 93, 2, NULL, 'CN', 'Física', 'Eletricidade e magnetismo', 17, 81339, 'Dispositivos eletrônicos que utilizam materiais de baixo custo, como polímeros semicondutores, têm sido desenvolvidos para monitorar a concentração de amônia (gás tóxico e incolor) em granjas avícolas. A polianilina é um polímero semicondutor que tem o valor de sua resistência elétrica nominal quadruplicado quando exposta a altas concentrações de amônia. Na ausência de amônia, a polianilina se comporta como um resistor ôhmico e a sua resposta elétrica é mostrada no gráfico.

![](/midia/enem/2017/q093/a9180abf-7120-4dab-a63a-7e8bcb09b559.webp)

O valor da resistência elétrica da polianilina na presença de altas concentrações de amônia, em ohm, é igual a', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 94 · CN · Biologia · Citologia e bioquímica · H11
  (2017, 94, 2, NULL, 'CN', 'Biologia', 'Citologia e bioquímica', 11, 81944, 'Pesquisadores conseguiram estimular a absorção de energia luminosa em plantas graças ao uso de nanotubos de carbono. Para isso, nanotubos de carbono “se inseriram” no interior dos cloroplastos por uma montagem espontânea, através das membranas dos cloroplastos. Pigmentos da planta absorvem as radiações luminosas, os elétrons são “excitados” e se deslocam no interior de membranas dos cloroplastos, e a planta utiliza em seguida essa energia elétrica para a fabricação de açúcares. Os nanotubos de carbono podem absorver comprimentos de onda habitualmente não utilizados pelos cloroplastos, e os pesquisadores tiveram a ideia de utilizá-los como “antenas”, estimulando a conversão de energia solar pelos cloroplastos, com o aumento do transporte de elétrons. Nanotubos de carbono incrementam a fotossíntese de plantas.

Disponível em: http://lqes.iqm.unicamp.br. Acesso em: 14 nov. 2014 (adaptado).

O aumento da eficiência fotossintética ocorreu pelo fato de os nanotubos de carbono promoverem diretamente a', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 95 · CN · Química · Soluções, ácidos, bases e sais · H8
  (2017, 95, 2, NULL, 'CN', 'Química', 'Soluções, ácidos, bases e sais', 8, 43722, 'A eletrólise é um processo não espontâneo de grande importância para a indústria química. Uma de suas aplicações é a obtenção do gás cloro e do hidróxido de sódio, a partir de uma solução aquosa de cloreto de sódio. Nesse procedimento, utiliza-se uma célula eletroquímica, como ilustrado.

![](/midia/enem/2017/q095/e4765f64-939a-40ef-a345-e9ca0d1a3c8b.webp)

No processo eletrolítico ilustrado, o produto secundário obtido é o', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 96 · CN · Biologia · Ecologia e meio ambiente · H9
  (2017, 96, 2, NULL, 'CN', 'Biologia', 'Ecologia e meio ambiente', 9, 89981, 'Uma grande virada na moderna história da agricultura ocorreu depois da Segunda Guerra Mundial. Após a guerra, os governos haviam se deparado com um enorme excedente de nitrato de amônio, ingrediente usado na fabricação de explosivos. A partir daí as fábricas de munição foram adaptadas para começar a produzir fertilizantes tendo como componente principal os nitratos.

SOUZA, F. A. **Agricultura natural/orgânica como instrumento de fixação biológica e manutenção do nitrogênio no solo: um modelo sustentável de MDL.**  
Disponível em: www.planetaorganico.com.br. Acesso em: 17 jul. 2015 (adaptado).

No ciclo natural do nitrogênio, o equivalente ao principal componente desses fertilizantes industriais é produzido na etapa de', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 97 · CN · Biologia · Citologia e bioquímica · H3
  (2017, 97, 2, NULL, 'CN', 'Biologia', 'Citologia e bioquímica', 3, 40150, 'Um fato corriqueiro ao se cozinhar arroz é o derramamento de parte da água de cozimento sobre a chama azul do fogo, mudando-a para uma chama amarela. Essa mudança de cor pode suscitar interpretações diversas, relacionadas às substâncias presentes na água de cozimento. Além do sal de cozinha (NaCl), nela se encontram carboidratos, proteínas e sais minerais.

Cientificamente, sabe-se que essa mudança de cor da chama ocorre pela', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 98 · CN · Biologia · Evolução · H16
  (2017, 98, 2, NULL, 'CN', 'Biologia', 'Evolução', 16, 47418, 'A classificação biológica proposta por Whittaker permite distinguir cinco grandes linhas evolutivas utilizando, como critérios de classificação, a organização celular e o modo de nutrição. Woese e seus colaboradores, com base na comparação das sequências que codificam o RNA ribossômico dos seres vivos, estabeleceram relações de ancestralidade entre os grupos e concluíram que os procariontes do reino Monera não eram um grupo coeso do ponto de vista evolutivo.

![](/midia/enem/2017/q098/a50cb779-35c0-41a2-a622-5e38cb707ac9.webp)

A diferença básica nas classificações citadas é que a mais recente se baseia fundamentalmente em', 'C', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 99 · CN · Física · Mecânica: movimento e forças · H2
  (2017, 99, 2, NULL, 'CN', 'Física', 'Mecânica: movimento e forças', 2, 83923, 'Em uma colisão frontal entre dois automóveis, a força que o cinto de segurança exerce sobre o tórax e abdômen do motorista pode causar lesões graves nos órgãos internos. Pensando na segurança do seu produto, um fabricante de automóveis realizou testes em cinco modelos diferentes de cinto. Os testes simularam uma colisão de 0,30 segundo de duração, e os bonecos que representavam os ocupantes foram equipados com acelerômetros. Esse equipamento registra o módulo da desaceleração do boneco em função do tempo. Os parâmetros como massa dos bonecos, dimensões dos cintos e velocidade imediatamente antes e após o impacto foram os mesmos para todos os testes. O resultado final obtido está no gráfico de aceleração por tempo.

![](/midia/enem/2017/q099/04a95fbc-a686-452f-a85a-b5ff100a5b6c.webp)

Qual modelo de cinto oferece menor risco de lesão interna ao motorista?', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 100 · CN · Biologia · Fisiologia humana e animal · H30
  (2017, 100, 2, NULL, 'CN', 'Biologia', 'Fisiologia humana e animal', 30, 42006, 'Pesquisadores criaram um tipo de plaqueta artificial, feita com um polímero gelatinoso coberto de anticorpos, que promete agilizar o processo de coagulação quando injetada no corpo. Se houver sangramento, esses anticorpos fazem com que a plaqueta mude sua forma e se transforme em uma espécie de rede que gruda nas lesões dos vasos sanguíneos e da pele.

MOUTINHO, S. **Coagulação acelerada.** Disponível em: http://cienciahoje.uol.com.br.  
Acesso em: 19 fev. 2013 (adaptado).

Qual a doença cujos pacientes teriam melhora de seu estado de saúde com o uso desse material?', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 101 · CN · Física · Ondas, óptica e radiação · H22
  (2017, 101, 2, NULL, 'CN', 'Física', 'Ondas, óptica e radiação', 22, 81968, 'A figura mostra como é a emissão de radiação eletromagnética para cinco tipos de lâmpada: haleto metálico, tungstênio, mercúrio, xênon e LED (diodo emissor de luz). As áreas marcadas em cinza são proporcionais à intensidade da energia liberada pela lâmpada. As linhas pontilhadas mostram a sensibilidade do olho humano aos diferentes comprimentos de onda. UV e IV são as regiões do ultravioleta e do infravermelho, respectivamente.

Um arquiteto deseja iluminar uma sala usando uma lâmpada que produza boa iluminação, mas que não aqueça o ambiente.

![](/midia/enem/2017/q101/0e9fcc06-6aa7-443d-bfaa-0485813ea263.webp)

Qual tipo de lâmpada melhor atende ao desejo do arquiteto?', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 102 · CN · Química · Materiais, ligações e propriedades · H27
  (2017, 102, 2, NULL, 'CN', 'Química', 'Materiais, ligações e propriedades', 27, 56286, 'Partículas microscópicas existentes na atmosfera funcionam como núcleos de condensação de vapor de água que, sob condições adequadas de temperatura e pressão, propiciam a formação das nuvens e consequentemente das chuvas. No ar atmosférico, tais partículas são formadas pela reação de ácidos (H X  
com a base NH3, de forma natural ou antropogênica, dando origem a sais de amônio (NH4X , de acordo com a  
equação química genérica:

HX (g) + NH3 (g) –> NH4X (s)

FELIX, E. P.; CARDOSO, A. A. F**atores ambientais que afetam a precipitação úmida.**  
Química Nova na Escola, n. 21, maio 2005 (adaptado).

A fixação de moléculas de vapor de água pelos núcleos de condensação ocorre por', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 103 · CN · Física · Ondas, óptica e radiação · H17
  (2017, 103, 2, NULL, 'CN', 'Física', 'Ondas, óptica e radiação', 17, 84291, 'Em uma linha de transmissão de informações por fibra óptica, quando um sinal diminui sua intensidade para valores inferiores a 10 dB, este precisa ser retransmitido. No entanto, intensidades superiores a 100 dB não podem ser transmitidas adequadamente. A figura apresenta como se dá a perda de sinal (perda óptica) para diferentes comprimentos de onda para certo tipo de fibra óptica.

![](/midia/enem/2017/q103/5885e74b-985f-472a-83a9-525ec6b3e918.webp)

Qual é a máxima distância, em km, que um sinal pode ser enviado nessa fibra sem ser necessária uma retransmissão?', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 104 · CN · Biologia · Evolução · H19
  (2017, 104, 2, NULL, 'CN', 'Biologia', 'Evolução', 19, 62247, 'A técnica do carbono-14 permite a datação de fósseis pela medição dos valores de emissão beta desse isótopo presente no fóssil. Para um ser em vida, o máximo são 15 emissões beta/(min g). Após a morte, a quantidade de 14C se reduz pela metade a cada 5 730 anos.

A prova do carbono 14. Disponível em: http://noticias.terra.com.br. Acesso em: 9 nov. 2013 (adaptado).

Considere que um fragmento fóssil de massa igual a 30 g foi encontrado em um sítio arqueológico, e a medição de radiação apresentou 6 750 emissões beta por hora. A idade desse fóssil, em anos, é', 'C', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 105 · CN · Física · Energia, trabalho e potência · H23
  (2017, 105, 2, NULL, 'CN', 'Física', 'Energia, trabalho e potência', 23, 76032, 'A figura mostra o funcionamento de uma estação híbrida de geração de eletricidade movida a energia eólica e biogás. Essa estação possibilita que a energia gerada no parque eólico seja armazenada na forma de gás hidrogênio, usado no fornecimento de energia para a rede elétrica comum e para abastecer células a combustível.

![](/midia/enem/2017/q105/fdcdfdb2-4a95-45ce-910c-fe237a92283a.webp)

Mesmo com ausência de ventos por curtos períodos, essa estação continua abastecendo a cidade onde está
instalada, pois o(a)', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 106 · CN · Química · Química orgânica · H3
  (2017, 106, 2, NULL, 'CN', 'Química', 'Química orgânica', 3, 87974, 'Na Idade Média, para elaborar preparados a partir de plantas produtoras de óleos essenciais, as coletas das espécies eram realizadas ao raiar do dia. Naquela época, essa prática era fundamentada misticamente pelo efeito mágico dos raios lunares, que seria anulado pela emissão dos raios solares. Com a evolução da ciência,  
foi comprovado que a coleta de algumas espécies ao raiar do dia garante a obtenção de material com maiores quantidades de óleos essenciais.

A explicação científica que justifica essa prática se baseia na', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 107 · CN · Física · Ondas, óptica e radiação · H22
  (2017, 107, 2, NULL, 'CN', 'Física', 'Ondas, óptica e radiação', 22, 81971, 'A epilação a laser (popularmente conhecida como depilação a laser) consiste na aplicação de uma fonte de luz para aquecer e causar uma lesão localizada e controlada nos folículos capilares. Para evitar que outros tecidos sejam danificados, selecionam-se comprimentos de onda que são absorvidos pela melanina presente nos pelos, mas que não afetam a oxi-hemoglobina do sangue e a água dos tecidos da região em que o tratamento será aplicado. A figura mostra como é a absorção de diferentes comprimentos de onda pela melanina, oxi-hemoglobina e água.

![](/midia/enem/2017/q107/d7140b05-a8ee-4974-a104-7a6097572b07.webp)

Qual é o comprimento de onda, em nm, ideal para a epilação a laser?', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 108 · CN · Física · Mecânica: movimento e forças · H1
  (2017, 108, 2, NULL, 'CN', 'Física', 'Mecânica: movimento e forças', 1, 59829, 'O brinquedo pula-pula (cama elástica) é composto por uma lona circular flexível horizontal presa por molas à sua borda. As crianças brincam pulando sobre ela, alterando e alternando suas formas de energia. Ao pular verticalmente, desprezando o atrito com o ar e os movimentos de rotação do corpo enquanto salta, uma criança realiza um movimento periódico vertical em torno da posição de equilíbrio da lona (h = 0), passando pelos pontos de máxima e de mínima alturas, hmáx e hmin, respectivamente.

Esquematicamente, o esboço do gráfico da energia cinética da criança em função de sua posição vertical na situação descrita é:', 'C', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 109 · CN · Biologia · Fisiologia humana e animal · H12
  (2017, 109, 2, NULL, 'CN', 'Biologia', 'Fisiologia humana e animal', 12, 49555, 'O fenômeno da piracema (subida do rio) é um importante mecanismo que influencia a reprodução de algumas espécies de peixes, pois induz o processo que estimula a queima de gordura e ativa mecanismos hormonais complexos, preparando-os para a reprodução. Intervenções antrópicas nos ambientes aquáticos, como a construção de barragens, interferem na reprodução desses animais.

MALTA, P **Impacto ambiental das barragens hidrelétricas**. Disponível em: http://futurambiental.com. Acesso em: 10 maio 2013 (adaptado).

Essa intervenção antrópica prejudica a piracema porque reduz o(a)', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 110 · CN · Física · Eletricidade e magnetismo · H5
  (2017, 110, 2, NULL, 'CN', 'Física', 'Eletricidade e magnetismo', 5, 64059, 'Fusível é um dispositivo de proteção contra sobrecorrente em circuitos. Quando a corrente que passa por esse componente elétrico é maior que sua máxima corrente nominal, o fusível queima. Dessa forma, evita que a corrente elevada danifique os aparelhos do circuito. Suponha que o circuito elétrico mostrado seja alimentado por uma fonte de tensão U e que o fusível suporte uma corrente nominal de 500 mA.

![](/midia/enem/2017/q110/eb184743-fe6a-4dd1-9f70-81a4885f121f.webp)

Qual é o máximo valor da tensão U para que o fusível não queime?', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 111 · CN · Biologia · Ecologia e meio ambiente · H4
  (2017, 111, 2, NULL, 'CN', 'Biologia', 'Ecologia e meio ambiente', 4, 26843, 'Os botos-cinza (Sotalia guianensis), mamíferos da família dos golfinhos, são excelentes indicadores da poluição das áreas em que vivem, pois passam toda a sua vida — cerca de 30 anos — na mesma região. Além disso, a espécie acumula mais contaminantes em seu organismo, como o mercúrio, do que outros animais da sua cadeia alimentar.

MARCOLINO, B. **Sentinelas do mar.** Disponível em:  http://cienciahoje.uol.com.br. Acesso em: 1 ago. 2012 (adaptado).

Os botos-cinza acumulam maior concentração dessas substâncias porque', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 112 · CN · Física · Ondas, óptica e radiação · H1
  (2017, 112, 2, NULL, 'CN', 'Física', 'Ondas, óptica e radiação', 1, 78598, 'O trombone de Quincke é um dispositivo experimental utilizado para demonstrar o fenômeno da interferência de ondas sonoras. Uma fonte emite ondas sonoras de determinada frequência na entrada do dispositivo. Essas ondas se dividem pelos dois caminhos (ADC e AEC) e se encontram no ponto C, a saída do dispositivo, onde se posiciona um detector. O trajeto ADC pode ser aumentado pelo deslocamento dessa parte do dispositivo. Com o trajeto ADC igual ao AEC, capta-se um som muito intenso na saída. Entretanto, aumentando-se gradativa mente o trajeto ADC, até que ele fique como mostrado na figura, a intensidade do som na saída fica praticamente nula. Desta forma, conhecida a velocidade do som no interior do tubo (320 m/s), é possível determinar o valor da frequência do som produzido pela fonte.

![](/midia/enem/2017/q112/098eea36-23cb-47c4-a57a-e7fddbd056eb.webp)

O valor da frequência, em hertz, do som produzido pela fonte sonora é', 'C', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 113 · CN · Química · Química ambiental e energia · H25
  (2017, 113, 2, NULL, 'CN', 'Química', 'Química ambiental e energia', 25, 60582, 'A farinha de linhaça dourada é um produto natural que oferece grandes benefícios para o nosso organismo. A maior parte dos nutrientes da linhaça encontra-se no óleo desta semente, rico em substâncias lipossolúveis com massas moleculares elevadas. A farinha também apresenta altos teores de fibras proteicas insolúveis em água, celulose, vitaminas lipossolúveis e sais minerais hidrossolúveis.

Considere o esquema, que resume um processo de separação dos componentes principais da farinha de linhaça dourada.

![](/midia/enem/2017/q113/22e78b2d-34e1-436e-b7d9-0b3f44a11dc7.webp)

O óleo de linhaça será obtido na fração', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 114 · CN · Química · Química orgânica · H24
  (2017, 114, 2, NULL, 'CN', 'Química', 'Química orgânica', 24, 11590, 'O biodiesel é um biocombustível obtido a partir de fontes renováveis, que surgiu como alternativa ao uso do diesel de petróleo para motores de combustão interna. Ele pode ser obtido pela reação entre triglicerídeos, presentes em óleos vegetais e gorduras animais, entre outros, e álcoois de baixa massa molar, como o metanol ou etanol, na presença de um catalisador, de acordo com a equação química:

![](/midia/enem/2017/q114/edc31bcf-bb5f-438b-8349-9b5eb2945835.webp)

A função química presente no produto que representa o biodiesel é', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 115 · CN · Química · Transformações e reações químicas · H7
  (2017, 115, 2, NULL, 'CN', 'Química', 'Transformações e reações químicas', 7, 23921, 'As centrífugas são equipamentos utilizados em laboratórios, clínicas e indústrias. Seu funcionamento faz uso da aceleração centrífuga obtida pela rotação de um recipiente e que serve para a separação de sólidos em suspensão em líquidos ou de líquidos misturados entre si.

RODITI, I. **Dicionário Houaiss de física.** Rio de Janeiro: Objetiva, 2005 (adaptado).

Nesse aparelho, a separação das substâncias ocorre em função', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 116 · CN · Biologia · Citologia e bioquímica · H15
  (2017, 116, 2, NULL, 'CN', 'Biologia', 'Citologia e bioquímica', 15, 66897, 'Visando explicar uma das propriedades da membrana plasmática, fusionou-se uma célula de camundongo com uma célula humana, formando uma célula híbrida. Em seguida, com o intuito de marcar as proteínas de membrana, dois anticorpos foram inseridos no experimento, um específico para as proteínas de membrana do camundongo e outro para as proteínas de membrana humana. Os anticorpos foram visualizados ao microscópio por meio de fluorescência de cores diferentes.

![](/midia/enem/2017/q116/40eeb203-2784-4815-91a7-0daaa4bee826.webp)

A mudança observada da etapa 3 para a etapa 4 do experimento ocorre porque as proteínas', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 117 · CN · Biologia · Genética e biotecnologia · H13
  (2017, 117, 2, NULL, 'CN', 'Biologia', 'Genética e biotecnologia', 13, 88958, 'A distrofia muscular Duchenne (DMD) é uma doença causada por uma mutação em um gene localizado no cromossomo X. Pesquisadores estudaram uma família na qual gêmeas monozigóticas eram portadoras de um alelo mutante recessivo para esse gene (heterozigóticas). O interessante é que uma das gêmeas apresentava o fenótipo relacionado ao alelo mutante, isto é, DMD, enquanto a sua irmã apresentava fenótipo normal.

RICHARDS, C. S. et al. The American Journal of Human Genetics, n. 4, 1990 (adaptado).

A diferença na manifestação da DMD entre as gêmeas pode ser explicada pela', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 118 · CN · Química · Soluções, ácidos, bases e sais · H10
  (2017, 118, 2, NULL, 'CN', 'Química', 'Soluções, ácidos, bases e sais', 10, 84223, 'Para se adequar às normas ambientais atuais, as construtoras precisam prever em suas obras a questão do uso de materiais de modo a minimizar os impactos causados no local. Entre esses materiais está o chamado concregrama ou pisograma, que é um tipo de revestimento composto por peças de concreto com áreas vazadas, preenchidas com solo gramado. As figuras apresentam essas duas formas de piso feitos de concreto.

![](/midia/enem/2017/q118/a8363c3c-d505-4111-a8ad-ad0544f91b6b.webp)

A utilização desse tipo de piso em uma obra tem o objetivo de evitar, no solo, a', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 119 · CN · Química · Soluções, ácidos, bases e sais · H8
  (2017, 119, 2, NULL, 'CN', 'Química', 'Soluções, ácidos, bases e sais', 8, 68394, 'Diversos produtos naturais podem ser obtidos de plantas por processo de extração. O lapachol é da classe das naftoquinonas. Sua estrutura apresenta uma hidroxila enólica (pKa = 6,0) que permite que este composto seja isolado da serragem dos ipês por extração com solução adequada, seguida de filtração simples. Considere que pKa = -log Ka, em que Ka é a constante ácida da reação de ionização do lapachol.

![](/midia/enem/2017/q119/cf7185d3-5e84-42ad-974b-2332feadd919.webp)

Qual solução deve ser usada para extração do lapachol da serragem do ipê com maior eficiência?', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 120 · CN · Física · Mecânica: movimento e forças · H20
  (2017, 120, 2, NULL, 'CN', 'Física', 'Mecânica: movimento e forças', 20, 18349, 'Alguns tipos de dessalinizadores usam o processo de osmose reversa para obtenção de água potável a partir da água salgada. Nesse método, utiliza-se um recipiente contendo dois compartimentos separados por uma membrana semipermeável: em um deles coloca-se água salgada e no outro recolhe-se a água potável. A aplicação de pressão mecânica no sistema faz a água fluir de um compartimento para o outro. O movimento das moléculas de água através da membrana é controlado pela pressão osmótica e pela pressão mecânica aplicada.

Para que ocorra esse processo é necessário que as resultantes das pressões osmótica e mecânica apresentem', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 121 · CN · Física · Energia, trabalho e potência · H21
  (2017, 121, 2, NULL, 'CN', 'Física', 'Energia, trabalho e potência', 21, 82421, 'A invenção do LED azul, que permite a geração de outras cores para compor a luz branca, permitiu a construção de lâmpadas energeticamente mais eficientes e mais duráveis do que as incandescentes e fluorescentes. Em um experimento de laboratório, pretende-se associar duas pilhas em série para acender um LED azul que requer 3,6 volts para o seu funcionamento. Considere as semirreações de redução e seus respectivos potenciais mostrados no quadro.

![](/midia/enem/2017/q121/a24d966d-cf85-4572-b774-9251fc9796a2.webp)

Qual associação em série de pilhas fornece diferença de potencial, nas condições-padrão, suficiente para acender o LED azul?', 'C', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 122 · CN · Química · Estequiometria e grandezas químicas · H25
  (2017, 122, 2, NULL, 'CN', 'Química', 'Estequiometria e grandezas químicas', 25, 30022, 'O ácido acetilsalicílico, AAS (massa molar igual a 180 g/mol), é sintetizado a partir da reação do ácido salicílico (massa molar igual a 138 g/mol) com anidrido acético, usando-se ácido sulfúrico como catalisador, conforme a equação química:

![](/midia/enem/2017/q122/49f07218-d755-44c2-90b2-00ce72f5f81e.webp)

Após a síntese, o AAS é purificado e o rendimento flnal é de aproximadamente 50%. Devido às suas propriedades farmacológicas (antitérmico, analgésico, anti-inflamatório e antitrombótico), o AAS é utilizado como medicamento na forma de comprimidos, nos quais se emprega tipicamente uma massa de 500 mg dessa substância.

Uma indústria farmacêutica pretende fabricar um lote de 900 mil comprimidos, de acordo com as especificações do texto. Qual é a massa de ácido salicílico, em kg, que deve ser empregada para esse fim?', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 123 · CN · Biologia · Botânica e diversidade dos seres vivos · H28
  (2017, 123, 2, NULL, 'CN', 'Biologia', 'Botânica e diversidade dos seres vivos', 28, 42557, 'A Mata Atlântica caracteriza-se por uma grande diversidade de epífitas, como as bromélias. Essas plantas estão adaptadas a esse ecossistema e conseguem captar luz, água e nutrientes mesmo vivendo sobre as árvores.

Disponível em: www.ib.usp.br. Acesso em: 23 fev. 2013 (adaptado).

Essas espécies captam água do(a)', 'C', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 124 · CN · Química · Estequiometria e grandezas químicas · H26
  (2017, 124, 2, NULL, 'CN', 'Química', 'Estequiometria e grandezas químicas', 26, 88873, 'O ferro é encontrado na natureza na forma de seus minérios, tais como a hematita (α\-Fe2O3), a magnetita (Fe3O4) e a wustita (FeO). Na siderurgia, o ferro gusa é obtido pela fusão de minérios de ferro em altos fornos em condições adequadas. Uma das etapas nesse processo é a formação de monóxido de carbono. O CO (gasoso) é utilizado para reduzir o FeO (sólido), conforme a equação química:  

FeO (s) + CO (g) –>  Fe (s) + CO2 (g)  

Considere as seguintes equações termoquímicas:  
Fe2O3 (s) + 3 CO (g) –> 2 Fe (s) + 3 CO2 (g) ∆rH = –25 kJ/mol de Fe2O3  
3 FeO (s) + CO2 (g) –> Fe3O4 (s) + CO (g) ∆rH = –36 kJ/mol de CO2  
2 Fe3O4 (s) + CO2 (g)  –> 3 Fe2O3 (s) + CO (g) ∆rH = +47 kJ/mol de CO2

O valor mais próximo de ∆rH em kJ/mol de FeO, para a reação indicada do FeO (sólido) com o CO (gasoso) é', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 125 · CN · Biologia · Genética e biotecnologia · H14
  (2017, 125, 2, NULL, 'CN', 'Biologia', 'Genética e biotecnologia', 14, 61269, 'A reação em cadeia da polimerase (PCR, na sigla em inglês) é uma técnica de biologia molecular que permite replicação in vitro do DNA de forma rápida. Essa técnica surgiu na década de 1980 e permitiu avanços científicos em todas as áreas de investigação genômica. A dupla hélice é estabilizada por ligações hidrogênio, duas entre as bases adenina (A) e timina (T) e três entre as bases guanina (G) e citosina (C). Inicialmente, para que o DNA possa ser replicado, a dupla hélice precisa ser totalmente desnaturada (desenrolada) pelo aumento da temperatura, quando são desfeitas as ligações hidrogênio entre as diferentes bases nitrogenadas.

Qual dos segmentos de DNA será o primeiro a desnaturar totalmente durante o aumento da temperatura na reação de PCR?', 'C', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 126 · CN · Química · Modelos atômicos e tabela periódica · H18
  (2017, 126, 2, NULL, 'CN', 'Química', 'Modelos atômicos e tabela periódica', 18, 81780, 'No ar que respiramos existem os chamados “gases inertes”. Trazem curiosos nomes gregos, que significam “o Novo”, “o Oculto”, “o Inativo”. E de fato são de tal modo inertes, tão satisfeitos em sua condição, que não interferem em nenhuma reação química, não se combinam com nenhum outro elemento e justamente por esse motivo ficaram sem ser observados durante séculos: só em 1962 um químico, depois de longos e engenhosos esforços, conseguiu forçar “o Estrangeiro” (o xenônio) a combinar-se fugazmente com o flúor ávido e vivaz, a façanha pareceu tão  extraordinária que lhe foi conferido o Prêmio Nobel.

LEVI, P. **A tabela periódica**. Rio de Janeiro: Relume-Dumará, 1994 (adaptado)

Qual propriedade do flúor justifica sua escolha como reagente para o processo mencionado?', 'C', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 127 · CN · Física · Calor e termodinâmica · H6
  (2017, 127, 2, NULL, 'CN', 'Física', 'Calor e termodinâmica', 6, 43703, 'No manual fornecido pelo fabricante de uma ducha elétrica de 220V é apresentado um gráfico com a variação da temperatura da água em função da vazão para três condições (morno, quente e superquente). Na condição superquente, a potência dissipada é de 6500 W.

Considere o calor específico da água igual a 4200 J/(kg C) e a densidade da água igual a 1 kg/L.

![](/midia/enem/2017/q127/95c962ac-5ff6-42db-8e84-677b9d77e56f.webp)

Com base nas informações dadas, a potência na condição morno corresponde a que fração da potência na condição superquente?', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 128 · CN · Biologia · Citologia e bioquímica · H14
  (2017, 128, 2, NULL, 'CN', 'Biologia', 'Citologia e bioquímica', 14, 18231, 'A retina é um tecido sensível à luz, localizado na parte posterior do olho, onde ocorre o processo de formação de imagem. Nesse tecido, encontram-se vários tipos celulares específicos. Um desses tipos celulares são cones, os quais convertem os diferentes comprimentos de onda da luz visível em sinais elétricos, que são transmitidos pelo nervo óptico até o cérebro.

Disponível em: www.portaldaretina.com.br. Acesso em: 13 jun. 2012 (adaptado)

Em relação à visão, a degeneração desse tipo celular irá', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 129 · CN · Física · Eletricidade e magnetismo · H5
  (2017, 129, 2, NULL, 'CN', 'Física', 'Eletricidade e magnetismo', 5, 11793, 'Em algumas residências, cercas eletrificadas são utilizadas com o objetivo de afastar possíveis invasores. Uma cerca eletrificada funciona com uma diferença de potencial elétrico de aproximadamente 10 000 V. Para que não seja letal, a corrente que pode ser transmitida através de uma pessoa não deve ser maior do que 0,01 A. Já a resistência elétrica corporal entre as mãos e os pés de uma pessoa é da ordem de 1000 Ω

Para que a corrente não seja letal a uma pessoa que toca a cerca eletrificada, o gerador de tensão deve possuir uma resistência interna que, em relação à do corpo humano, é', 'C', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 130 · CN · Química · Transformações e reações químicas · H18
  (2017, 130, 2, NULL, 'CN', 'Química', 'Transformações e reações químicas', 18, 60699, 'A cromatografia em papel é um método de separação que se baseia na migração diferencial dos componentes de uma mistura entre duas fases imiscíveis. Os componentes da amostra são separados entre a fase estacionária e a fase móvel em movimento no papel. A fase estacionária consiste de celulose praticamente pura, que pode absorver até 22% de água. É a água absorvida que funciona como fase estacionária líquida e que interage com a fase móvel, também líquida (partição líquido-líquido). Os componentes capazes de formar interações intermoleculares mais fortes com a fase estacionária migram mais lentamente.

Uma mistura de hexano com 5% (v/v) de acetona foi utilizada como fase móvel na separação dos componentes de um extrato vegetal obtido a partir de pimentões. Considere que esse extrato contém as substâncias representadas.

RIBEIRO, N.M.; NUNES, C. R. Análise de pigmentos de pimentões por cromatografia em papel, **Química Nova na Escola**, n.29, ago. 2008 (adaptado).

![](/midia/enem/2017/q130/5e013833-b780-40ce-ae64-9f1dd61cb6fa.webp)

A substância presente na mistura que migra mais lentamente é o(a)', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 131 · CN · Física · Mecânica: movimento e forças · H20
  (2017, 131, 2, NULL, 'CN', 'Física', 'Mecânica: movimento e forças', 20, 43880, 'Um motorista que atende a uma chamada de celular é levado à desatenção, aumentando a possibilidade de acidentes ocorrerem em razão do aumento de seu tempo de reação. Considere dois motoristas, o primeiro atento e o segundo utilizando o celular enquanto dirige. Eles aceleram seus carros inicialmente a 1,00 m/s². Em resposta a uma emergência, freiam com uma desaceleração igual a 5,00 m/s². O motorista atento aciona o freio à velocidade de 14,0 m/s, enquanto o desatento, em situação análoga, leva 1,00 segundo a mais para iniciar a frenagem.

Que distância o motorista desatento percorre a mais do que o motorista atento, até a parada total dos carros?', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 132 · CN · Química · Soluções, ácidos, bases e sais · H19
  (2017, 132, 2, NULL, 'CN', 'Química', 'Soluções, ácidos, bases e sais', 19, 8757, 'Uma das estratégias para conservação de alimentos é o salgamento, adição de cloreto de sódio (NaCl), historicamente utilizado por tropeiros, vaqueiros e sertanejos para conservar carnes de boi, porco e peixe.

O que ocorre com as células presentes nos alimentos preservados com essa técnica?', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 133 · CN · Física · Eletricidade e magnetismo · H21
  (2017, 133, 2, NULL, 'CN', 'Física', 'Eletricidade e magnetismo', 21, 48655, 'Para demonstrar o processo de transformação de energia mecânica em elétrica, um estudante constrói um pequeno gerador utilizando:

*   \-um fio de cobre de diâmetro D enrolado em N espiras circulares de área A;
*   \-dois ímãs que criam no espaço entre eles um campo magnético uniforme de intensidade B; e
*   \-um sistema de engrenagens que lhe permite girar as espiras em torno de um eixo com uma frequência f.

Ao fazer o gerador funcionar, o estudante obteve uma tensão máxima V e uma corrente de curto-circuito i.

Para dobrar o valor da tensão máxima V do gerador mantendo constante o Valor da corrente de Curto i, o estudante deve dobrar o(a)', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 134 · CN · Química · Química orgânica · H24
  (2017, 134, 2, NULL, 'CN', 'Química', 'Química orgânica', 24, 17983, 'A ozonólise, reação utilizada na indústria madeireira para a produção de papel, é utilizada em escala de laboratório na síntese de aldeídos e cetonas. As duplas ligações dos alcenos são clivadas pela oxidação com o ozônio (O3), em presença de água e zinco metálico, e a reação produz aldeídos e/ou cetonas, dependendo do grau de substituição da ligação dupla. Ligações duplas dissubstituídas geram cetonas, enquanto as ligações duplas terminais ou monossubstituídas dão origem a aldeídos, como mostra o esquema.

![](/midia/enem/2017/q134/473049c4-f31e-4efc-b18b-e808378bc090.webp)

Considere a ozonólise do composto 1-fenil-2-metilprop-1-eno:

![](/midia/enem/2017/q134/4ebacf49-d6c6-4b9d-a586-ed1b1cadd538.webp)

MARTINO, A. **Química, a ciência global.** Goiânia: Editora W, 2014 (adaptado)

Quais são os produtos formados nessa reação?', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 135 · CN · Biologia · Citologia e bioquímica · H29
  (2017, 135, 2, NULL, 'CN', 'Biologia', 'Citologia e bioquímica', 29, 48663, 'A terapia celular tem sido amplamente divulgada como revolucionária, por permitir a regeneração de tecidos a partir de células novas. Entretanto, a técnica de se introduzirem novas células em um tecido, para o tratamento de enfermidades em indivíduos, já era aplicada rotineiramente em hospitais.

A que técnica refere-se o texto?', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 136 · MT · Matemática · Funções · H19
  (2017, 136, 2, NULL, 'MT', 'Matemática', 'Funções', 19, 87141, 'Um empréstimo foi feito à taxa mensal de i%, usando juros compostos, em oito parcelas fixas e iguais a P.

O devedor tem a possibilidade de quitar a dívida antecipadamente a qualquer momento, pagando para isso o valor atual das parcelas ainda a pagar. Após pagar a 5ª parcela, resolve quitar a dívida no ato de pagar a 6ª parcela.

A expressão que corresponde ao valor total pago pela quitação do empréstimo é:', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 137 · MT · Matemática · Funções · H23
  (2017, 137, 2, NULL, 'MT', 'Matemática', 'Funções', 23, 84945, 'Para realizar a viagem dos sonhos, uma pessoa precisava fazer um empréstimo no valor de R$ 5000,00. Para pagar as prestações, dispõe de, no máximo, R$ 400,00 mensais. Para esse valor de empréstimo, o valor da prestação (P) é calculado em função do número de prestações (n) segundo a fórmula

![](/midia/enem/2017/q137/e7e3ca34-7beb-43f1-bef0-8691dd8922f5.webp)

Se necessário, utilize 0,005 como aproximação para log 1,013; 2,602 como aproximação para log 400; 2,525 como aproximação para log 335.

De acordo com a fórmula dada, o menor número de parcelas cujos valores não comprometem o limite definido pela pessoa é', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 138 · MT · Matemática · Geometria plana · H8
  (2017, 138, 2, NULL, 'MT', 'Matemática', 'Geometria plana', 8, 11758, 'Raios de luz solar estão atingindo a superfície de um lago formando um ângulo X com a sua superfície, conforme indica a figura.

Em determinadas condições, pode-se supor que a intensidade luminosa desses raios, na superfície do lago, seja dada aproximadamente por I(x) = k . sen(x)

sendo k uma constante, e supondo-se que X está entre 0° e 90º.

![](/midia/enem/2017/q138/7d715e4d-7f9b-43a6-8f5e-4f0e1e782780.webp)

Quando x = 30º, a intensidade luminosa se reduz a qual percentual de seu valor máximo?', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 139 · MT · Matemática · Funções · H20
  (2017, 139, 2, NULL, 'MT', 'Matemática', 'Funções', 20, 68172, 'Os congestionamentos de trânsito constituem um problema que aflige, todos os dias, milhares de motoristas brasileiros. O gráfico ilustra a situação, representando, ao longo de um intervalo definido de tempo, a variação da velocidade de um veículo durante um congestionamento.

![](/midia/enem/2017/q139/cae1675d-9ef1-41d5-b0c6-f0a0df4b56b7.webp)

Quantos minutos o veículo permaneceu imóvel ao longo do intervalo de tempo total analisado?', 'C', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 140 · MT · Matemática · Geometria plana · H12
  (2017, 140, 2, NULL, 'MT', 'Matemática', 'Geometria plana', 12, 43906, 'Um garçom precisa escolher uma bandeja de base retangular para servir quatro taças de espumante que precisam ser dispostas em uma única fileira, paralela ao lado maior da bandeja, e com suas bases totalmente apoiadas na bandeja. A base e a borda superior das taças são círculos de raio 4 cm e 5 cm, respectivamente.

![](/midia/enem/2017/q140/40dd65c7-1ff1-420a-a8b1-27f26691f08b.webp)

A bandeja a ser escolhida deverá ter uma área mínima, em centímetro quadrado, igual a', 'C', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 141 · MT · Matemática · Aritmética e conjuntos numéricos · H5
  (2017, 141, 2, NULL, 'MT', 'Matemática', 'Aritmética e conjuntos numéricos', 5, 96088, 'Em uma cantina, o sucesso de venda no verão são sucos preparados à base de polpa de frutas. Um dos sucos mais vendidos é o de morango com acerola, que é preparado com 2/3 de polpa de morango e 1/3 de polpa de acerola.

Para o comerciante, as polpas são vendidas em embalagens de igual volume. Atualmente, a embalagem da polpa de morango custa R$ 18,00 e a de acerola, R$ 14,70. Porém, está prevista uma alta no preço da embalagem da polpa de acerola no próximo mês, passando a custar R$ 15,30.

Para não aumentar o preço do suco, o comerciante negociou com o fornecedor uma redução no preço da embalagem da polpa de morango.

A redução, em real, no preço da embalagem da polpa de morango deverá ser de', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 142 · MT · Matemática · Grandezas, medidas e escalas · H13
  (2017, 142, 2, NULL, 'MT', 'Matemática', 'Grandezas, medidas e escalas', 13, 45300, 'Um casal realiza sua mudança de domicílio e necessita colocar numa caixa de papelão um objeto cúbico, de 80 cm de aresta, que não pode ser desmontado. Eles têm à disposição cinco caixas, com diferentes dimensões, conforme descrito:

• Caixa 1: 86 cm x 86 cm x 86 cm  
• Caixa 2: 75 cm x 82 cm x 90 cm  
• Caixa 3: 85 cm x 82 cm x 90 cm  
• Caixa 4: 82 cm x 95 cm x 82 cm  
• Caixa 5: 80 cm x 95 cm x 85 cm

O casal precisa escolher uma caixa na qual o objeto caiba, de modo que sobre o menor espaço livre em seu interior.

A caixa escolhida pelo casal deve ser a de número', 'C', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 143 · MT · Matemática · Aritmética e conjuntos numéricos · H2
  (2017, 143, 2, NULL, 'MT', 'Matemática', 'Aritmética e conjuntos numéricos', 2, 82352, 'Um brinquedo infantil caminhão-cegonha é formado por uma carreta e dez carrinhos nela transportados, conforme a figura.

![](/midia/enem/2017/q143/c62c83ca-4ab4-4be7-b882-cedb9116763a.webp)

No setor de produção da empresa que fabrica esse brinquedo, é feita a pintura de todos os carrinhos para que o aspecto do brinquedo fique mais atraente. São utilizadas as cores amarelo, branco, laranja e verde, e cada carrinho é pintado apenas com uma cor. O caminhão-cegonha tem uma cor fixa. A empresa determinou que em todo caminhão-cegonha deve haver pelo menos um carrinho de cada uma das quatro cores disponíveis. Mudança de posição dos carrinhos no caminhão-cegonha não gera um novo modelo do brinquedo.

Com base nessas informações, quantos são os modelos distintos do brinquedo caminhão-cegonha que essa empresa poderá produzir?', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 144 · MT · Matemática · Grandezas, medidas e escalas · H14
  (2017, 144, 2, NULL, 'MT', 'Matemática', 'Grandezas, medidas e escalas', 14, 11720, 'Uma empresa especializada em conservação de piscinas utiliza um produto para tratamento da água cujas especificações técnicas sugerem que seja adicionado 1,5 mL desse produto para cada 1 000 L de água da piscina. Essa empresa foi contratada para cuidar de uma piscina de base retangular, de profundidade constante igual a 1,7 m, com largura e comprimento iguais a 3 m e 5 m, respectivamente. O nível da lâmina d’água dessa piscina é mantido a 50 cm da borda da piscina.

A quantidade desse produto, em mililitro, que deve ser adicionada a essa piscina de modo a atender às suas especificações técnicas é', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 145 · MT · Matemática · Razão, proporção e regra de três · H17
  (2017, 145, 2, NULL, 'MT', 'Matemática', 'Razão, proporção e regra de três', 17, 86907, 'Um instituto de pesquisas eleitorais recebe uma encomenda na qual a margem de erro deverá ser de, no máximo, 2 pontos percentuais (0,02).

O instituto tem 5 pesquisas recentes, P1 a P5, sobre o tema objeto da encomenda e irá usar a que tiver o erro menor que o pedido.

Os dados sobre as pesquisas são os seguintes:

![](/midia/enem/2017/q145/2cf08ed8-74ba-469c-9e95-8e264b79394b.webp)

em que σ é um parâmetro e N é o número de pessoas  
entrevistadas pela pesquisa.

Qual pesquisa deverá ser utilizada?', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 146 · MT · Matemática · Aritmética e conjuntos numéricos · H3
  (2017, 146, 2, NULL, 'MT', 'Matemática', 'Aritmética e conjuntos numéricos', 3, 40005, 'Em um teleférico turístico, bondinhos saem de estações ao nível do mar e do topo de uma montanha. A travessia dura 1,5 minuto e ambos os bondinhos se deslocam à mesma velocidade. Quarenta segundos após o bondinho A partir da estação ao nível do mar, ele cruza com o bondinho B, que havia saído do topo da montanha.

Quantos segundos após a partida do bondinho B partiu o bondinho A?', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 147 · MT · Matemática · Leitura de gráficos e tabelas · H25
  (2017, 147, 2, NULL, 'MT', 'Matemática', 'Leitura de gráficos e tabelas', 25, 17360, 'Num dia de tempestade, a alteração na profundidade de um rio, num determinado local, foi registrada durante um período de 4 horas. Os resultados estão indicados no gráfico de linhas. Nele, a profundidade h, registrada às 13 horas, não foi anotada e, a partir de h, cada unidade sobre o eixo vertical representa um metro.

![](/midia/enem/2017/q147/285302d4-e938-4376-a2f3-3f320be38b8c.webp)

Foi informado que entre 15 horas e 16 horas, a profundidade do rio diminuiu em 10%.

Às 16 horas, qual é a profundidade do rio, em metro, no local onde foram feitos os registros?', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 148 · MT · Matemática · Geometria espacial · H7
  (2017, 148, 2, NULL, 'MT', 'Matemática', 'Geometria espacial', 7, 43322, 'Uma rede hoteleira dispõe de cabanas simples na ilha de Gotland, na Suécia, conforme Figura 1. A estrutura de sustentação de cada uma dessas cabanas está representada na Figura 2. A ideia é permitir ao hóspede uma estada livre de tecnologia, mas conectada com a natureza

![](/midia/enem/2017/q148/aff2b260-7282-4164-b347-1cd2ebdf4951.webp)

A forma geométrica da superfície cujas arestas estão representadas na Figura 2 é', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 149 · MT · Matemática · Probabilidade · H29
  (2017, 149, 2, NULL, 'MT', 'Matemática', 'Probabilidade', 29, 85776, 'A figura ilustra uma partida de Campo Minado, o jogo presente em praticamente todo computador pessoal. Quatro quadrados em um tabuleiro 16 x 16 foram abertos, e os números em suas faces indicam quantos dos seus 8 vizinhos contêm minas (a serem evitadas). O número 40 no canto inferior direito é o número total de minas no tabuleiro, cujas posições foram escolhidas ao acaso, de forma uniforme, antes de se abrir qualquer quadrado.

![](/midia/enem/2017/q149/d94daac4-0e76-47a6-bdec-90200af5b3c0.webp)

Em sua próxima jogada, o jogador deve escolher dentre os quadrados marcados com as letras P, Q, R, S e T um para abrir, sendo que deve escolher aquele com a menor probabilidade de conter uma mina.

O jogador deverá abrir o quadrado marcado com a letra', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 150 · MT · Matemática · Geometria plana · H9
  (2017, 150, 2, NULL, 'MT', 'Matemática', 'Geometria plana', 9, 95556, 'A imagem apresentada na figura é uma cópia em preto e branco da tela quadrada intitulada O peixe, de Marcos Pinto, que foi colocada em uma parede para exposição e fixada nos pontos A e B.

Por um problema na fixação de um dos pontos, a tela se desprendeu, girando rente à parede. Após o giro, ela ficou posicionada como ilustrado na figura, formando um ângulo de 45° com a linha do horizonte.

![](/midia/enem/2017/q150/e2c89b3e-9c0a-4707-86d9-ea6b70f3cd11.webp)

Para recolocar a tela na sua posição original, deve-se girá-la, rente à parede, no menor ângulo possível inferior a 360°

A forma de recolocar a tela na posição original, obedecendo ao que foi estabelecido, é girando-a em um ângulo de', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 151 · MT · Matemática · Estatística · H30
  (2017, 151, 2, NULL, 'MT', 'Matemática', 'Estatística', 30, 96485, 'A avaliação de rendimento de alunos de um curso universitário baseia-se na média ponderada das notas obtidas nas disciplinas pelos respectivos números de créditos, como mostra o quadro:

![](/midia/enem/2017/q151/deda154b-bdf4-471b-b4a7-85c1dfae90c1.webp)

Quanto melhor a avaliação de um aluno em determinado período letivo, maior sua prioridade na escolha de disciplinas para o período seguinte.

Determinado aluno sabe que se obtiver avaliação “Bom” ou “Excelente” conseguirá matrícula nas disciplinas que deseja. Ele já realizou as provas de 4 das 5 disciplinas em que está matriculado, mas ainda não realizou a prova da disciplina I, conforme o quadro.

![](/midia/enem/2017/q151/7ea7b9c7-5a2c-4d4e-899d-834c2b5f4af2.webp)

Para que atinja seu objetivo, a nota mínima que ele deve conseguir na disciplina I é', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 152 · MT · Matemática · Razão, proporção e regra de três · H15
  (2017, 152, 2, NULL, 'MT', 'Matemática', 'Razão, proporção e regra de três', 15, 29915, 'A água para o abastecimento de um prédio é armazenada em um sistema formado por dois reservatórios idênticos, em formato de bloco retangular, ligados entre si por um cano igual ao cano de entrada, conforme ilustra a figura.

![](/midia/enem/2017/q152/8a5c8c84-dc4a-434c-95d8-ac7e8a188f0b.webp)

A água entra no sistema pelo cano de entrada no Reservatório 1 a uma vazão constante e, ao atingir o nível do cano de ligação, passa a abastecer o Reservatório 2. Suponha que, inicialmente, os dois reservatórios estejam vazios.

Qual dos gráficos melhor descreverá a altura h do nível da água no Reservatório 1, em função do volume V de água no sistema?', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 153 · MT · Matemática · Geometria plana · H8
  (2017, 153, 2, NULL, 'MT', 'Matemática', 'Geometria plana', 8, 16539, 'A manchete demonstra que o transporte de grandes cargas representa cada vez mais preocupação quando feito em vias urbanas.

**Caminhão entala em viaduto no Centro**

Um caminhão de grande porte entalou embaixo do viaduto no cruzamento das avenidas Borges de Medeiros e Loureiro da Silva no sentido Centro-Bairro, próximo à Ponte de Pedra, na capital. Esse veículo vinha de São Paulo para Porto Alegre e transportava três grandes tubos, conforme ilustrado na foto.

![](/midia/enem/2017/q153/fab0cf9a-a91f-4842-8d0b-ea7d9cf7dab3.webp)

Considere que o raio externo de cada cano da imagem seja 0,60 m e que eles estejam em cima de uma carroceria cuja parte superior está a 1,30 m do solo. O desenho representa a vista traseira do empilhamento dos canos.

![](/midia/enem/2017/q153/e76c0b65-e180-4f4a-9bd0-aef3b42965d8.webp)

A margem de segurança recomendada para que um veículo passe sob um viaduto é que a altura total do veículo com a carga seja, no mínimo, 0,50 m menor do que a altura do vão do viaduto.

Considere 1,7 como aproximação para (3)1/2

Qual deveria ser a altura mínima do viaduto, em metro, para que esse caminhão pudesse passar com segurança sob seu vão?', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 154 · MT · Matemática · Geometria plana · H6
  (2017, 154, 2, NULL, 'MT', 'Matemática', 'Geometria plana', 6, 40235, 'Um menino acaba de se mudar para um novo bairro e deseja ir à padaria. Pediu ajuda a um amigo que lhe forneceu um mapa com pontos numerados, que representam cinco locais de interesse, entre os quais está a padaria. Além disso, o amigo passou as seguintes instruções: a partir do ponto em que você se encontra, representado pela letra X, ande para oeste, vire à direita na primeira rua que encontrar, siga em frente e vire à esquerda na próxima rua. A padaria estará logo a seguir

![](/midia/enem/2017/q154/e003f9f9-7641-401e-9a08-2226bde38679.webp)

A padaria está representada pelo ponto numerado com', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 155 · MT · Matemática · Estatística · H29
  (2017, 155, 2, NULL, 'MT', 'Matemática', 'Estatística', 29, 41047, 'Três alunos, X, Y e Z, estão matriculados em um curso de inglês. Para avaliar esses alunos, o professor optou por fazer cinco provas. Para que seja aprovado nesse curso, o aluno deverá ter a média aritmética das notas das cinco provas maior ou igual a 6. Na tabela, estão dispostas as notas que cada aluno tirou em cada prova.

![](/midia/enem/2017/q155/fb7df640-ed2c-4e7f-99d5-93815129aa75.webp)

Com base nos dados da tabela e nas informações dadas, ficará(ão) reprovado(s)', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 156 · MT · Matemática · Geometria plana · H9
  (2017, 156, 2, NULL, 'MT', 'Matemática', 'Geometria plana', 9, 85691, 'Uma desenhista projetista deverá desenhar uma tampa de panela em forma circular. Para realizar esse desenho, ela dispõe, no momento, de apenas um compasso, cujo comprimento das hastes é de 10 cm, um transferidor e uma folha de papel com um plano cartesiano. Para esboçar o desenho dessa tampa, ela afastou as hastes do compasso de forma que o ângulo formado por elas fosse de 120o. A ponta seca está representada pelo ponto C, a ponta do grafite está representada pelo ponto B e a cabeça do compasso está representada pelo ponto A conforme a figura.

![](/midia/enem/2017/q156/85a380fd-271f-48cc-99fd-ebb68a0032bc.webp)

Após concluir o desenho, ela o encaminha para o setor de produção. Ao receber o desenho com a indicação do raio da tampa, verificará em qual intervalo este se encontra e decidirá o tipo de material a ser utilizado na sua fabricação, de acordo com os dados.

![](/midia/enem/2017/q156/9fbeb0c5-eaec-4613-89d7-585bc786b147.webp)

O tipo de material a ser utilizado pelo setor de produção será', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 157 · MT · Matemática · Aritmética e conjuntos numéricos · H1
  (2017, 157, 2, NULL, 'MT', 'Matemática', 'Aritmética e conjuntos numéricos', 1, 60584, 'Uma pessoa ganhou uma pulseira formada por pérolas esféricas, na qual faltava uma das pérolas. A figura indica a posição em que estaria faltando esta pérola.

![](/midia/enem/2017/q157/a3037c5e-69fb-4c42-8587-ba4c6c0f81b4.webp)

Ela levou a jóia a um joalheiro que verificou que a medida do diâmetro dessas pérolas era 4 milímetros. Em seu estoque, as pérolas do mesmo tipo e formato, disponíveis para reposição, tinham diâmetros iguais a: 4,025 mm; 4,100 mm; 3,970 mm; 4,080 mm e 3,099 mm.

O joalheiro então colocou na pulseira a pérola cujo diâmetro era o mais próximo do diâmetro das pérolas originais.

A pérola colocada na pulseira pelo joalheiro tem diâmetro, em milímetro, igual a', 'C', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 158 · MT · Matemática · Grandezas, medidas e escalas · H11
  (2017, 158, 2, NULL, 'MT', 'Matemática', 'Grandezas, medidas e escalas', 11, 29086, 'Em uma de suas viagens, um turista comprou uma lembrança de um dos monumentos que visitou. Na base do objeto há informações dizendo que se trata de uma peça em escala 1: 400, e que seu volume é de 25 cm3.

O volume do monumento original, em metro cúbico, é de', 'C', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 159 · MT · Matemática · Análise combinatória · H4
  (2017, 159, 2, NULL, 'MT', 'Matemática', 'Análise combinatória', 4, 81410, 'Uma bicicleta do tipo mountain bike tem uma coroa com 3 engrenagens e uma catraca com 6 engrenagens, que, combinadas entre si, determinam 18 marchas (número de engrenagens da coroa vezes o número de engrenagens da catraca).

![](/midia/enem/2017/q159/c66f38e4-cac9-40bd-ab40-dcc28709d1f2.webp)

Os números de dentes das engrenagens das coroas e das catracas dessa bicicleta estão listados no quadro.

![](/midia/enem/2017/q159/71fe199d-31a3-491a-9ed1-4f4266bcec67.webp)

Sabe-se que o número de voltas efetuadas pela roda traseira a cada pedalada é calculado dividindo-se a quantidade de dentes da coroa pela quantidade de dentes da catraca.

Durante um passeio em uma bicicleta desse tipo, deseja-se fazer um percurso o mais devagar possível, escolhendo, para isso, uma das seguintes combinações de engrenagens (coroa x catraca):

![](/midia/enem/2017/q159/1e1958eb-584c-47db-9aff-348f62def6d6.webp)

A combinação escolhida para realizar esse passeio da forma desejada é', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 160 · MT · Matemática · Aritmética e conjuntos numéricos · H3
  (2017, 160, 2, NULL, 'MT', 'Matemática', 'Aritmética e conjuntos numéricos', 3, 60724, 'O comitê organizador da Copa do Mundo 2014 criou a logomarca da Copa, composta de uma figura plana e o slogan “Juntos num só ritmo”, com mãos que se unem formando a taça Fifa. Considere que o comitê organizador resolvesse utilizar todas as cores da bandeira nacional (verde, amarelo, azul e branco) para colorir a logomarca, de forma que regiões vizinhas tenham cores diferentes.

![](/midia/enem/2017/q160/f334ade2-9e0c-4a56-b232-855e5320a966.webp)

De quantas maneiras diferentes o comitê organizador da Copa poderia pintar a logomarca com as cores citadas?', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 161 · MT · Matemática · Funções · H21
  (2017, 161, 2, NULL, 'MT', 'Matemática', 'Funções', 21, 40717, 'Viveiros de lagostas são construídos, por cooperativas locais de pescadores, em formato de prismas reto-retangulares, fixados ao solo e com telas flexíveis de mesma altura, capazes de suportar a corrosão marinha. Para cada viveiro a ser construído, a cooperativa utiliza integralmente 100 metros lineares dessa tela, que é usada apenas nas laterais.

![](/midia/enem/2017/q161/1ab19169-92f4-402e-9e53-2eedef827715.webp)

Quais devem ser os valores de X e de Y, em metro, para que a área da base do viveiro seja máxima?', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 162 · MT · Matemática · Equações e inequações · H22
  (2017, 162, 2, NULL, 'MT', 'Matemática', 'Equações e inequações', 22, 89162, 'O fisiologista inglês Archibald Vivian Hill propôs, em seus estudos, que a velocidade V de contração de um músculo ao ser submetido a um peso p é dada pela equação (p + a) (v +b) = K, com a, b e K constantes.

Um fisioterapeuta, com o intuito de maximizar o efeito benéfico dos exercícios que recomendaria a um de seus pacientes, quis estudar essa equação e a classificou desta forma:

##### **TIPO DE CURVA**

**Semirreta oblíqua**

**Semirreta horizontal**

**Ramo de parábola**

**Arco de circunferência**

**Ramo de hipérbola**

O fisioterapeuta analisou a dependência entre v e p na equação de Hill e a classificou de acordo com sua representação geométrica no plano cartesiano, utilizando o par de coordenadas (p. V). Admita que K> 0.

Disponível em: http://rspb.royalsocietypublishing.org. Acesso em: 14jul2015 (adaptado).

O gráfico da equação que o fisioterapeuta utilizou para maximizar o efeito dos exercícios é do tipo', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 163 · MT · Matemática · Aritmética e conjuntos numéricos · H4
  (2017, 163, 2, NULL, 'MT', 'Matemática', 'Aritmética e conjuntos numéricos', 4, 43940, '![](/midia/enem/2017/q163/b4c6dcfc-5f86-46af-9f78-dd94358a2301.webp)

O acesso aos elevadores tem os seguintes custos:  
• Subir pelo elevador 1: R$ 0,15;  
• Subir pelo elevador 2: R$ 1,80;  
• Descer pelo elevador 1: R$ 0,10;  
• Descer pelo elevador 2: R$ 2,30.

O custo da passagem do teleférico partindo do topo do mirante 1 para o topo do mirante 2 é de R$ 2,00, e do topo do mirante 2 para o topo do mirante 1 é de R$ 2,50.

Qual é o menor custo, em real, para uma pessoa visitar os topos dos dois mirantes e retornar ao solo?', 'C', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 164 · MT · Matemática · Razão, proporção e regra de três · H16
  (2017, 164, 2, NULL, 'MT', 'Matemática', 'Razão, proporção e regra de três', 16, 27493, 'A mensagem digitada no celular, enquanto você dirige, tira a sua atenção e, por isso, deve ser evitada. Pesquisas mostram que um motorista que dirige um carro a uma velocidade constante percorre “às cegas” (isto é, sem ter visão da pista) uma distância proporcional ao tempo gasto ao olhar para o celular durante a digitação da mensagem. Considere que isso de fato aconteça. Suponha que dois motoristas (_X_ e _Y_) dirigem com a mesma velocidade constante e digitam a mesma mensagem em seus celulares. Suponha, ainda, que o tempo gasto pelo motorista _X_ olhando para seu celular enquanto digita a mensagem corresponde a 25% do tempo gasto pelo motorista _Y_ para executar a mesma tarefa.

Disponível em: http://g1.globo.com. Acesso em: 21 jul. 2012 (adaptado).

A razão entre as distâncias percorridas às cegas por X e Y, nessa ordem, é igual a', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 165 · MT · Matemática · Leitura de gráficos e tabelas · H26
  (2017, 165, 2, NULL, 'MT', 'Matemática', 'Leitura de gráficos e tabelas', 26, 96366, '![](/midia/enem/2017/q165/c4d1bd98-124e-4136-9db8-7df0ddc7fdde.webp)

Ao ser divulgado esse resultado em jornal, o Gráfico 1 foi cortado durante a diagramação, como mostra o Gráfico 2.

![](/midia/enem/2017/q165/6200b8f9-1e5e-46a5-8516-7e24a6a79bd8.webp)

Apesar de os valores apresentados estarem corretos e a largura das colunas ser a mesma, muitos leitores criticaram o formato do Gráfico 2 impresso no jornal, alegando que houve prejuízo visual para o candidato B.

A diferença entre as razões da altura da coluna B pela coluna A nos gráficos 1 e 2 é', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 166 · MT · Matemática · Funções · H19
  (2017, 166, 2, NULL, 'MT', 'Matemática', 'Funções', 19, 83860, '![](/midia/enem/2017/q166/41a14ec3-8c43-4dc3-b116-be74098827c0.webp)

A função P(t) obtida, por este cientista, ao analisar o caso específico foi', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 167 · MT · Matemática · Grandezas, medidas e escalas · H12
  (2017, 167, 2, NULL, 'MT', 'Matemática', 'Grandezas, medidas e escalas', 12, 23866, '![](/midia/enem/2017/q167/7bf9f382-d44e-49aa-b785-8f24191c1fb5.webp)

Para atingir todos os seus objetivos, o chefe deverá cortar a calota do melão numa altura h, em centímetro, igual a', 'C', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 168 · MT · Matemática · Funções · H21
  (2017, 168, 2, NULL, 'MT', 'Matemática', 'Funções', 21, 17384, '![](/midia/enem/2017/q168/24aef861-9c64-4357-ab76-d58d4bf20931.webp)

Qual a medida da altura H, em metro, indicada na Figura 2?', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 169 · MT · Matemática · Leitura de gráficos e tabelas · H26
  (2017, 169, 2, NULL, 'MT', 'Matemática', 'Leitura de gráficos e tabelas', 26, 29402, '![](/midia/enem/2017/q169/2a8f5ab3-e6e4-4457-8cb4-1fefac4ab935.webp)

Analisando os gráficos do computador, a maior taxa de aumento no tempo de acesso, da sexta-feira para o sábado, foi no site', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 170 · MT · Matemática · Aritmética e conjuntos numéricos · H1
  (2017, 170, 2, NULL, 'MT', 'Matemática', 'Aritmética e conjuntos numéricos', 1, 81452, 'Neste modelo de termômetro, os filetes na cor preta registram as temperaturas mínima e máxima do dia anterior e os filetes na cor cinza registram a temperatura ambiente atual, ou seja, no momento da leitura do termômetro.

![](/midia/enem/2017/q170/7264cbc1-0ae7-4f5d-976a-228c6d2e1184.webp)

Por isso ele tem duas colunas. Na da esquerda, os números estão em ordem crescente, de cima para baixo, de -30 °C até 50 °C. Na coluna da direita, os números estão ordenados de forma crescente, de baixo para cima, de -30 °C até 50 °C.

A leitura é feita da seguinte maneira:  
• a temperatura mínima é indicada pelo nível inferior do filete preto na coluna da esquerda;  
• a temperatura máxima é indicada pelo nível inferior do filete preto na coluna da direita;  
• a temperatura atual é indicada pelo nível superior dos filetes cinza nas duas colunas.

Disponível em: www.if.ufrgs.br. Acesso em: 28 ago. 2014 (adaptado).

Qual é a temperatura máxima mais aproximada registrada nesse termômetro?', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 171 · MT · Matemática · Funções · H22
  (2017, 171, 2, NULL, 'MT', 'Matemática', 'Funções', 22, 87751, '![](/midia/enem/2017/q171/3bb8824e-3a19-4855-a081-9cc594573f03.webp)

Um pivô de três torres (T1, T2 e T3) será instalado em uma fazenda, sendo que as distâncias entre torres consecutivas bem como da base à torre T1 são iguais a 50 m. O fazendeiro pretende ajustar as velocidades das torres, de tal forma que o pivô efetue uma volta completa em 25 horas. Use 3 como aproximação para π.

Para atingir seu objetivo, as velocidades das torres T1, T2 e T3 devem ser, em metro por hora, de', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 172 · MT · Matemática · Leitura de gráficos e tabelas · H25
  (2017, 172, 2, NULL, 'MT', 'Matemática', 'Leitura de gráficos e tabelas', 25, 89339, '![](/midia/enem/2017/q172/3cab013f-abdc-4a51-8c74-6c0771ab0c6e.webp)

O número de horas em que os dois reservatórios contêm a mesma quantidade de água é', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 173 · MT · Matemática · Grandezas, medidas e escalas · H10
  (2017, 173, 2, NULL, 'MT', 'Matemática', 'Grandezas, medidas e escalas', 10, 87821, 'Para uma temporada das corridas de Fórmula 1, a capacidade do tanque de combustível de cada carro passou a ser de 100 kg de gasolina. Uma equipe optou por utilizar uma gasolina com densidade de 750 gramas por litro, iniciando a corrida com o tanque cheio. Na primeira parada de reabastecimento, um carro dessa equipe apresentou um registro em seu computador de bordo acusando o consumo de quatro décimos da gasolina originalmente existente no tanque. Para minimizar o peso desse carro e garantir o término da corrida, a equipe de apoio reabasteceu o carro com a terça parte do que restou no tanque na chegada ao reabastecimento.

Disponível em: www.superdanilof1page.com.br. Acesso em: 6 jul. 2015 (adaptado).

A quantidade de gasolina utilizada, em litro, no reabastecimento foi', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 174 · MT · Matemática · Estatística · H27
  (2017, 174, 2, NULL, 'MT', 'Matemática', 'Estatística', 27, 30042, '![](/midia/enem/2017/q174/8da9e00a-e25a-4467-8f2f-53488edb0a1f.webp)

IBGE. Pesquisa mensal de emprego. Disponível em: www.ibge.gov.br. Acesso em: 30 jul. 2012 (adaptado).

A mediana dessa taxa de desemprego, no período de março de 2008 a abril de 2009, foi de', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 175 · MT · Matemática · Estatística · H28
  (2017, 175, 2, NULL, 'MT', 'Matemática', 'Estatística', 28, 66556, 'Qual a probabilidade de que esta pessoa tenha observado exatamente um sinal na cor verde?', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 176 · MT · Matemática · Razão, proporção e regra de três · H18
  (2017, 176, 2, NULL, 'MT', 'Matemática', 'Razão, proporção e regra de três', 18, 60235, 'A energia solar vai abastecer parte da demanda de energia do _campus_ de uma universidade brasileira. A instalação de painéis solares na área dos estacionamentos e na cobertura do hospital pediátrico será aproveitada nas instalações universitárias e também ligada na rede da companhia elétrica distribuidora de energia.  
O projeto inclui 100 m2 de painéis solares que ficarão instalados nos estacionamentos, produzindo energia elétrica e proporcionando sombra para os carros. Sobre o hospital pediátrico serão colocados aproximadamente 300 m2 de painéis, sendo 100 m2 para gerar energia elétrica utilizada no _campus_, e 200 m2 para geração de energia térmica, produzindo aquecimento de água utilizada nas caldeiras do hospital.  
Suponha que cada metro quadrado de painel solar para energia elétrica gere uma economia de 1 kWh por dia e cada metro quadrado produzindo energia térmica permita economizar 0,7 kWh por dia para a universidade. Em uma segunda fase do projeto, será aumentada em 75% a área coberta pelos painéis solares que geram energia elétrica. Nessa fase também deverá ser ampliada a área de cobertura com painéis para geração de energia térmica.

Disponível em: http://agenciabrasil.ebc.com.br. Acesso em: 30 out. 2013 (adaptado).

Para se obter o dobro da quantidade de energia economizada diariamente, em relação à primeira fase, a área total dos painéis que geram energia térmica, em metro quadrado, deverá ter o valor mais próximo de', 'C', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 177 · MT · Matemática · Aritmética e conjuntos numéricos · H5
  (2017, 177, 2, NULL, 'MT', 'Matemática', 'Aritmética e conjuntos numéricos', 5, 95803, '![](/midia/enem/2017/q177/56a01150-592b-4611-8550-81876ca345ec.webp)

As letras do alfabeto, entre as 26 possíveis, bem como os dígitos, entre os 10 possíveis, podem se repetir em qualquer das opções.  
A empresa quer escolher uma opção de formato cujo número de senhas distintas possíveis seja superior ao número esperado de clientes, mas que esse número não seja superior ao dobro do número esperado de clientes.

A opção que mais se adequa às condições da empresa é', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 178 · MT · Matemática · Leitura de gráficos e tabelas · H24
  (2017, 178, 2, NULL, 'MT', 'Matemática', 'Leitura de gráficos e tabelas', 24, 38563, '![](/midia/enem/2017/q178/9f831180-9696-4e04-9744-29b02d88f8e8.webp)

Se a quantidade de jogadores for 8, quantas partidas serão realizadas?', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 179 · MT · Matemática · Estatística · H28
  (2017, 179, 2, NULL, 'MT', 'Matemática', 'Estatística', 28, 61485, 'Qual é a probabilidade de esse morador se atrasar para o serviço no dia para o qual foi dada a estimativa de chuva?', 'C', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 180 · MT · Matemática · Razão, proporção e regra de três · H16
  (2017, 180, 2, NULL, 'MT', 'Matemática', 'Razão, proporção e regra de três', 16, 9189, 'O instante em que a água dessa piscina terminar de escoar completamente está compreendido entre', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade')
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
  (2017, 1, 'espanhol', 'A', 'Desconstrói a ideia central do conto sobre a importância das atividades de lazer.'),
  (2017, 1, 'espanhol', 'B', 'Contradiz a percepção que o narrador tem em relação à profissão exercida por Orlando.'),
  (2017, 1, 'espanhol', 'C', 'Revela o descaso do narrador com relação ao ofício desempenhado por Orlando.'),
  (2017, 1, 'espanhol', 'D', 'Reforça a impressão do vizinho de que Orlando gostava de filmes.'),
  (2017, 1, 'espanhol', 'E', 'Evidencia a extrema devoção do carpinteiro ao seu ofício.'),
  (2017, 2, 'espanhol', 'A', 'Estudado pela Academia Americana de Pediatria por seus efeitos em crianças.'),
  (2017, 2, 'espanhol', 'B', 'Responsável pelo aumento de casos de câncer na população jovem mexicana.'),
  (2017, 2, 'espanhol', 'C', 'Ignorado pelos homens por se restringir à população feminina.'),
  (2017, 2, 'espanhol', 'D', 'Combatido por vacinas que devem ser aplicadas tanto em mulheres quanto em homens.'),
  (2017, 2, 'espanhol', 'E', 'Classificado como um problema superável pela facilidade com que se enfrenta a infecção.'),
  (2017, 3, 'espanhol', 'A', 'Diluição de sua identidade latino-americana, advinda do contato cotidiano com o outro.'),
  (2017, 3, 'espanhol', 'B', 'Distanciamento dos filhos, gerado pela apropriação da língua e da cultura do outro.'),
  (2017, 3, 'espanhol', 'C', 'Preconceito étnico-racial sofrido pelos imigrantes mexicanos no novo país.'),
  (2017, 3, 'espanhol', 'D', 'Desejo de se integrar à nova cultura e de se comunicar na outra língua.'),
  (2017, 3, 'espanhol', 'E', 'Vergonha perante os filhos de viver ilegalmente em outro país.'),
  (2017, 4, 'espanhol', 'A', 'Apoiem as políticas públicas afirmativas.'),
  (2017, 4, 'espanhol', 'B', 'Integrem-se ao processo de globalização.'),
  (2017, 4, 'espanhol', 'C', 'Cultivem o sentimento nacionalista.'),
  (2017, 4, 'espanhol', 'D', 'Ofereçam uma contrapartida à nação.'),
  (2017, 4, 'espanhol', 'E', 'Tenham melhores condições de vida.'),
  (2017, 5, 'espanhol', 'A', 'Os catequizadores espanhóis avalizam os saberes produzidos pelas comunidades indígenas hispano-americanas.'),
  (2017, 5, 'espanhol', 'B', 'Os indígenas da comunidade maia mostram-se perplexos diante da superioridade do conhecimento aristotélico do frei espanhol.'),
  (2017, 5, 'espanhol', 'C', 'O catequizador espanhol Arrazola apresenta-se adaptado às culturas autóctones, ao promover a interlocução entre os conhecimentos aristotélico e indígena.'),
  (2017, 5, 'espanhol', 'D', 'O episódio representa, de forma neutra, o significado do conhecimento ancestral indígena, quando comparado ao conhecimento ocidental.'),
  (2017, 5, 'espanhol', 'E', 'Os conhecimentos acadêmicos de Arrazola são insuficientes para salvá-lo da morte, ante a sabedoria astronômica da cultura maia.'),
  (2017, 6, NULL, 'A', 'Imediatismo das respostas.'),
  (2017, 6, NULL, 'B', 'Compartilhamento de informações.'),
  (2017, 6, NULL, 'C', 'Interferência direta de outros no texto original.'),
  (2017, 6, NULL, 'D', 'Recorrência de seu uso entre membros da elite.'),
  (2017, 6, NULL, 'E', 'Perfil social dos envolvidos na troca comunicativa.'),
  (2017, 7, NULL, 'A', 'Indignação face à suspeita do adultério da esposa.'),
  (2017, 7, NULL, 'B', 'Tristeza compartilhada pela perda da mulher amada.'),
  (2017, 7, NULL, 'C', 'Espanto diante da demonstração de afeto de Garcia.'),
  (2017, 7, NULL, 'D', 'Prazer da personagem em relação ao sofrimento alheio.'),
  (2017, 7, NULL, 'E', 'Superação do ciúme pela comoção decorrente da morte.'),
  (2017, 8, NULL, 'A', 'Espaço aberto para a aprendizagem.'),
  (2017, 8, NULL, 'B', 'Grande número de ferramentas de pesquisa.'),
  (2017, 8, NULL, 'C', 'Ausência de mapas ou guias explicativos.'),
  (2017, 8, NULL, 'D', 'Infinito número de páginas virtuais'),
  (2017, 8, NULL, 'E', 'Dificuldade de acesso aos sites de pesquisa.'),
  (2017, 9, NULL, 'A', 'Assegura a existência de pensamentos contrários à ordem vigente.'),
  (2017, 9, NULL, 'B', 'Mantém a heterogeneidade das formas de relações sociais.'),
  (2017, 9, NULL, 'C', 'Conserva a influência religiosa sobre certas culturas.'),
  (2017, 9, NULL, 'D', 'Preserva a diversidade cultural e comportamental.'),
  (2017, 9, NULL, 'E', 'Reforça comportamentos e padrões culturais.'),
  (2017, 10, NULL, 'A', '"a singularidade".'),
  (2017, 10, NULL, 'B', '"tais vantagens".'),
  (2017, 10, NULL, 'C', '"os gabos".'),
  (2017, 10, NULL, 'D', '"Longe disso".'),
  (2017, 10, NULL, 'E', '"Em geral".'),
  (2017, 11, NULL, 'A', 'Cultura do comércio eletrônico.'),
  (2017, 11, NULL, 'B', 'Busca constante pelo menor preço.'),
  (2017, 11, NULL, 'C', 'Divulgação de informações pelas empresas.'),
  (2017, 11, NULL, 'D', 'Necessidade recorrente de consumo.'),
  (2017, 11, NULL, 'E', 'Postura comum aos consumidores tradicionais.'),
  (2017, 12, NULL, 'A', 'Contribuiu efetivamente para o léxico, com nomes relativos aos traços característicos dos lugares designados.'),
  (2017, 12, NULL, 'B', 'Originou o português falado em São Paulo no século XVII, em cuja base gramatical também está a fala de variadas etnias indígenas.'),
  (2017, 12, NULL, 'C', 'Desenvolveu-se sob influência dos trabalhos de catequese dos padres portugueses, vindos de Lisboa.'),
  (2017, 12, NULL, 'D', 'Misturou-se aos falares africanos, em razão das interações entre portugueses e negros nas investidas contra o Ouilombo dos Palmares.'),
  (2017, 12, NULL, 'E', 'Expandiu-se paralelamente ao português falado pelo colonizador, e juntos originaram a língua dos bandeirantes paulistas.'),
  (2017, 13, NULL, 'A', 'Configura um ideal de nacionalidade pela integração regional.'),
  (2017, 13, NULL, 'B', 'Remonta ao colonialismo assente sob um viés iconoclasta.'),
  (2017, 13, NULL, 'C', 'Repercute as manifestações do sincretismo religioso.'),
  (2017, 13, NULL, 'D', 'Descreve a gênese da formação do povo brasileiro.'),
  (2017, 13, NULL, 'E', 'Promove inovações no repertório linguístico.'),
  (2017, 14, NULL, 'A', 'Reflexão da sociedade sobre os produtos anunciados.'),
  (2017, 14, NULL, 'B', 'Difusão do pensamento e das preferências das grandes massas.'),
  (2017, 14, NULL, 'C', 'Imposição das ideias e posições de grupos específicos.'),
  (2017, 14, NULL, 'D', 'Decisão consciente do consumidor a respeito de sua compra.'),
  (2017, 14, NULL, 'E', 'Identificação dos interesses do responsável pelo produto divulgado.'),
  (2017, 15, NULL, 'A', 'Valorizar usos informais caracterizadores da norma nacional.'),
  (2017, 15, NULL, 'B', 'Confirmar o uso da norma-padrão em contexto da linguagem poética.'),
  (2017, 15, NULL, 'C', 'Enfatizar um processo recorrente na transformação da língua portuguesa.'),
  (2017, 15, NULL, 'D', 'Registrar a diversidade étnica e linguística presente no território brasileiro.'),
  (2017, 15, NULL, 'E', 'Reafirmar discursivamente a forte relação do falante com seu lugar de origem.'),
  (2017, 16, NULL, 'A', 'Fazendo menção ao difícil trabalho das mães em criar seus filhos.'),
  (2017, 16, NULL, 'B', 'Promovendo uma leitura simplista do papel materno em seu trabalho de criar os filhos.'),
  (2017, 16, NULL, 'C', 'Explorando a polissemia do termo “criação”.'),
  (2017, 16, NULL, 'D', 'Recorrendo a uma estrutura linguística simples.'),
  (2017, 16, NULL, 'E', 'Utilizando recursos gráficos diversificados.'),
  (2017, 17, NULL, 'A', 'Está repleta de informações confiáveis que constituem fonte única para a aprendizagem dos alunos.'),
  (2017, 17, NULL, 'B', 'Exige dos pais e professores que proíbam seu uso abusivo para evitar que se torne um vício.'),
  (2017, 17, NULL, 'C', 'Tende a se tomar um agente negativo na aprendizagem e na socialização de crianças e jovens.'),
  (2017, 17, NULL, 'D', 'Possibilita maior ampliação do conhecimento de mundo quando a aprendizagem é direcionada.'),
  (2017, 17, NULL, 'E', 'Leva ao isolamento do mundo real e ao uso exclusivo do computador se a navegação for desmedida.'),
  (2017, 18, NULL, 'A', 'Inventário das memórias evocadas afetivamente.'),
  (2017, 18, NULL, 'B', 'Reflexo da saudade no desejo de voltar à infância.'),
  (2017, 18, NULL, 'C', 'Sentimento de inadequação com o presente vivido.'),
  (2017, 18, NULL, 'D', 'Ressentimento com as perdas materiais e humanas.'),
  (2017, 18, NULL, 'E', 'Lapso no fluxo temporal dos eventos trazidos à cena.'),
  (2017, 19, NULL, 'A', 'Despreparo dos jogadores de futebol para ajudarem suas famílias a superar a miséria.'),
  (2017, 19, NULL, 'B', 'Garantia de ascensão social dos jovens pela carreira de jogador de futebol.'),
  (2017, 19, NULL, 'C', 'Falta de investimento dos clubes para que os atletas possam atuar profissionalmente e viver do futebol.'),
  (2017, 19, NULL, 'D', 'Investimento reduzido dos atletas profissionais em sua formação escolar, gerando frustração e desilusão profissional no esporte.'),
  (2017, 19, NULL, 'E', 'Despreocupação dos sujeitos com uma formação paralela à esportiva, para habilitá-los a atuar em Outros setores da vida.'),
  (2017, 20, NULL, 'A', '“A língua portuguesa é um verdadeiro desafio para quem escreve.”'),
  (2017, 20, NULL, 'B', '“Um Camões e outros iguais não bastaram para nos dar para sempre uma herança de língua já feita.”'),
  (2017, 20, NULL, 'C', '“Todos nós que escrevemos estamos fazendo do túmulo do pensamento alguma coisa que lhe dê Vida.”'),
  (2017, 20, NULL, 'D', '“Mas não falei do encantamento de lidar com uma língua que não foi aprofundada.”'),
  (2017, 20, NULL, 'E', '“Eu até queria não ter aprendido outras línguas: só para que a minha abordagem do português fosse Virgem e límpida.”'),
  (2017, 21, NULL, 'A', '![Alternativa A](/midia/enem/2017/q021/6aad415a-2159-4c14-909c-2dee498d8fe2.webp)'),
  (2017, 21, NULL, 'B', '![Alternativa B](/midia/enem/2017/q021/07e33910-d1e5-4593-8f33-df4d23f43409.webp)'),
  (2017, 21, NULL, 'C', '![Alternativa C](/midia/enem/2017/q021/efc2a958-b93f-42fa-a443-cf34e4866765.webp)'),
  (2017, 21, NULL, 'D', '![Alternativa D](/midia/enem/2017/q021/d2e0dcdd-0234-4ff8-8a6a-f19074af24cf.webp)'),
  (2017, 21, NULL, 'E', '![Alternativa E](/midia/enem/2017/q021/154e689a-5a77-4bfd-bfb8-0e2a86097c72.webp)'),
  (2017, 22, NULL, 'A', 'Semelhança no modo de expansão.'),
  (2017, 22, NULL, 'B', 'Preferência de uso na modalidade falada.'),
  (2017, 22, NULL, 'C', 'Modo de organização das regras sintáticas.'),
  (2017, 22, NULL, 'D', 'Predomínio em relação às outras línguas de contato.'),
  (2017, 22, NULL, 'E', 'Fato de motivarem o desaparecimento de línguas minoritárias.'),
  (2017, 23, NULL, 'A', '“Naturalmente. Ela sorria/ Mas não me dava trela”'),
  (2017, 23, NULL, 'B', '“Tomavam banho/ Na minha frente/ Para sair com outro Cara”.'),
  (2017, 23, NULL, 'C', '“Surgiram outras Naturalmente/ Sem nem olhar a minha Cara”.'),
  (2017, 23, NULL, 'D', '“Escolhia qualquer um/Lançava olhares / Debaixo do meu nariz”.'),
  (2017, 23, NULL, 'E', '“É natural que toda atriz Presentemente represente/ Muito para mim”.'),
  (2017, 24, NULL, 'A', 'Barulho excessivo produzido pelo ranger das cadeiras do teatro.'),
  (2017, 24, NULL, 'B', 'Indicação da neutralidade como a melhor opção ideológica naquele momento.'),
  (2017, 24, NULL, 'C', 'Constatação da censura em função do engajamento social do texto dramático.'),
  (2017, 24, NULL, 'D', 'Correlação entre o alinhamento politico e a posição corporal dos espectadores.'),
  (2017, 24, NULL, 'E', 'Interrupção do espetáculo em virtude do comportamento inadequado do público.'),
  (2017, 25, NULL, 'A', 'Caracterização de personalidades do contexto musical brasileiro dos anos 1960.'),
  (2017, 25, NULL, 'B', 'Questões polêmicas direcionadas à produção musical brasileira nos anos 1960.'),
  (2017, 25, NULL, 'C', 'Relatos de experiências de artistas sobre os festivais de música de 1967.'),
  (2017, 25, NULL, 'D', 'Explicação sobre o quadro cultural do Brasil durante a década de 1960.'),
  (2017, 25, NULL, 'E', 'Opinião a respeito de uma obra sobre cena musical de 1967.'),
  (2017, 26, NULL, 'A', 'Noção de beleza globalizada veiculada pela indústria cultural.'),
  (2017, 26, NULL, 'B', 'Influência da mídia para a adoção de um estilo de vida salutar pelas mulheres.'),
  (2017, 26, NULL, 'C', 'Relação entre a alimentação saudável e o padrão de corpo instituído pela boneca.'),
  (2017, 26, NULL, 'D', 'Proporcionalidade entre a representação do corpo da boneca e a do corpo humano.'),
  (2017, 26, NULL, 'E', 'Influência mercadológica na construção de uma auto imagem positiva do corpo feminino'),
  (2017, 27, NULL, 'A', 'Alternâncias na sonoridade.'),
  (2017, 27, NULL, 'B', 'Adequação às situações de uso.'),
  (2017, 27, NULL, 'C', 'Marcação flexional das palavras.'),
  (2017, 27, NULL, 'D', 'Grafia na norma-padrão da língua.'),
  (2017, 27, NULL, 'E', 'Categorias gramaticais das palavras.'),
  (2017, 28, NULL, 'A', 'Alertar os homens agressores sobre as consequências de seus atos,'),
  (2017, 28, NULL, 'B', 'Conscientizar a população sobre a necessidade de denunciar a violência doméstica.'),
  (2017, 28, NULL, 'C', 'Instruir as mulheres sobre o que fazer em casos de agressão.'),
  (2017, 28, NULL, 'D', 'Despertar nas crianças a capacidade de reconhecer atos de violência doméstica.'),
  (2017, 28, NULL, 'E', 'Exigir das autoridades ações preventivas contra a Violência doméstica.'),
  (2017, 29, NULL, 'A', 'Destaca o “como” se elabora a mensagem, Considerando-se a seleção, Combinação e sonoridade do texto.'),
  (2017, 29, NULL, 'B', 'Coloca o foco no “Com o quê” se constrói a mensagem, sendo o código utilizado o seu próprio objeto.'),
  (2017, 29, NULL, 'C', 'Focaliza o “quem” produz a mensagem, mostrando seu posicionamento e suas impressões pessoais.'),
  (2017, 29, NULL, 'D', 'O orienta-se no “para quem” se dirige a mensagem, estimulando a mudança de seu comportamento.'),
  (2017, 29, NULL, 'E', 'Enfatiza sobre “o quê” versa a mensagem, apresentada com palavras precisas e objetivas.'),
  (2017, 30, NULL, 'A', 'Ausência de traços identitários.'),
  (2017, 30, NULL, 'B', 'Angústia com a solidão em público.'),
  (2017, 30, NULL, 'C', 'Valorização da descoberta do “eu” autêntico.'),
  (2017, 30, NULL, 'D', 'Percepção da empatia como fator de autoconhecimento.'),
  (2017, 30, NULL, 'E', 'Impossibilidade de vivenciar experiências de pertencimento.'),
  (2017, 31, NULL, 'A', 'Nos Jogos Olímpicos, uma vez que reúnem diversos países na disputa de diferentes modalidades esportivas.'),
  (2017, 31, NULL, 'B', 'Nas competições de esportes individuais, uma vez que o sucesso de um indivíduo incentiva a participação dos demais.'),
  (2017, 31, NULL, 'C', 'Nos campeonatos oficiais de futebol, regionais e nacionais, por se tratar de uma modalidade esportiva muito popular no país.'),
  (2017, 31, NULL, 'D', 'Nas competições promovidas pelas federações e confederações, cujo objetivo é a formação e a descoberta de talentos.'),
  (2017, 31, NULL, 'E', 'Nas modalidades esportivas adaptadas, cujo objetivo é o maior engajamento dos cidadãos.'),
  (2017, 32, NULL, 'A', 'Criticar satiricamente o comportamento de pessoas públicas.'),
  (2017, 32, NULL, 'B', 'Denunciar a escassez de recursos públicos nas prefeituras do interior.'),
  (2017, 32, NULL, 'C', 'Censurar a falta de domínio da língua padrão em eventos sociais.'),
  (2017, 32, NULL, 'D', 'Despertar a preocupação da plateia com a expectativa de vida dos cidadãos.'),
  (2017, 32, NULL, 'E', 'Questionar o apoio irrestrito de agentes públicos aos gestores governamentais.'),
  (2017, 33, NULL, 'A', 'O emprego do verbo haver, em vez de ter, em “há 20 anos atrás foi humilhado”.'),
  (2017, 33, NULL, 'B', 'A descrição dos fatos com verbos no presente do indicativo, como “retorna” e “descobre”.'),
  (2017, 33, NULL, 'C', 'A repetição do emprego da conjunção “mas” para contrapor ideias.'),
  (2017, 33, NULL, 'D', 'A finalização do texto com a frase de efeito "Será que ele conseguirá acertar as coisas?".'),
  (2017, 33, NULL, 'E', 'O uso do pronome de terceira pessoa “ele” ao longo do texto para fazer referência ao protagonista "João/Zero".'),
  (2017, 34, NULL, 'A', 'As crianças frequentarem a escola regularmente.'),
  (2017, 34, NULL, 'B', 'A formação leitora começar na infância.'),
  (2017, 34, NULL, 'C', 'A alfabetização acontecer na idade certa.'),
  (2017, 34, NULL, 'D', 'A literatura ter o seu mercado consumidor ampliado.'),
  (2017, 34, NULL, 'E', 'As escolas desenvolverem campanhas a favor da leitura.'),
  (2017, 35, NULL, 'A', 'Prescrição de comportamentos, como em: “[...] largue tudo de repente sob os olhares a sua volta [...]”.'),
  (2017, 35, NULL, 'B', 'Apresentação de contraposição, como em: “Mas não exagere na medida e suba sem demora ao quarto [...]”.'),
  (2017, 35, NULL, 'C', 'Explicitação do interlocutor, como em: “[...] (espécie da qual você, milenarmente cansado, talvez se sinta um tanto excluído) [...]”.'),
  (2017, 35, NULL, 'D', 'Descrição do espaço, como em: “Nesta sala atulhada de mesas, máquinas e papéis, onde invejáveis escreventes dividiram entre si o bom-senso do mundo [...]”.'),
  (2017, 35, NULL, 'E', 'Construção de comparações, como em: “[...] libertando aí os pés das meias e dos sapatos, tirando a roupa do corpo como se retirasse a importância das coisas [...]”.'),
  (2017, 36, NULL, 'A', 'Simplificação de formas da paisagem brasileira.'),
  (2017, 36, NULL, 'B', 'Valorização de símbolos do processo de urbanização.'),
  (2017, 36, NULL, 'C', 'Fusão de elementos da cultura brasileira com a arte europeia.'),
  (2017, 36, NULL, 'D', 'Alusão aos símbolos cívicos presentes na bandeira nacional'),
  (2017, 36, NULL, 'E', 'Composição simétrica de elementos relativos à miscigenação racial.'),
  (2017, 37, NULL, 'A', 'Participação do público na interação lúdica com a obra.'),
  (2017, 37, NULL, 'B', 'Distribuição de obstáculos no espaço da exposição.'),
  (2017, 37, NULL, 'C', 'Representação simbólica de objetos oníricos.'),
  (2017, 37, NULL, 'D', 'Interpretação subjetiva da lei da gravidade'),
  (2017, 37, NULL, 'E', 'Valorização de técnicas de artesanato.'),
  (2017, 38, NULL, 'A', 'Localização dos eventos de fala no tempo ficcional'),
  (2017, 38, NULL, 'B', 'Composição da verossimilhança do ambiente retratado.'),
  (2017, 38, NULL, 'C', 'Restrição do papel do narrador à observação das cenas relatadas.'),
  (2017, 38, NULL, 'D', 'Construção mística das personagens femininas pelo autor do texto.'),
  (2017, 38, NULL, 'E', 'Caracterização das preferências linguísticas da personagem masculina.'),
  (2017, 39, NULL, 'A', 'Detentora de grande prestígio social.'),
  (2017, 39, NULL, 'B', 'Específica da modalidade oral da língua.'),
  (2017, 39, NULL, 'C', 'Previsível para o contexto social da narrativa.'),
  (2017, 39, NULL, 'D', 'Constituída de construções sintáticas complexas.'),
  (2017, 39, NULL, 'E', 'Valorizadora do conteúdo em detrimento da forma.'),
  (2017, 40, NULL, 'A', 'Predomínio dos estigmas de classe e de raça sobre a intimidade da convivência.'),
  (2017, 40, NULL, 'B', 'Discurso da manutenção de uma ética doméstica contra a subversão dos valores.'),
  (2017, 40, NULL, 'C', 'Desejo de superação do passado de escassez em prol do presente de abastança.'),
  (2017, 40, NULL, 'D', 'Sentimento de insubordinação à autoridade representada pela matriarca da família.'),
  (2017, 40, NULL, 'E', 'Rancor com a ingratidão e a hipocrisia geradas pelas mudanças nas regras da casa.'),
  (2017, 41, NULL, 'A', 'Justificar os prejuízos ao meio ambiente, ao vincular a empresa à difusão da cultura.'),
  (2017, 41, NULL, 'B', 'Incentivar a leitura de obras literárias, ao referir-se a títulos consagrados do acervo mundial.'),
  (2017, 41, NULL, 'C', 'Seduzir o consumidor, ao relacionar o anunciante às histórias clássicas da literatura universal.'),
  (2017, 41, NULL, 'D', 'Promover uma reflexão sobre a preservação ambiental ao aliar o desmatamento aos clássicos da literatura.'),
  (2017, 41, NULL, 'E', 'Construir uma imagem positiva do anunciante, ao associar a exploração alegadamente sustentável à produção de livros.'),
  (2017, 42, NULL, 'A', 'Retrata a ausência de opções de lazer para a população de baixa renda, por falta de espaço adequado.'),
  (2017, 42, NULL, 'B', 'Ressalta a irrelevância das opções de lazer para diferentes classes sociais, que o acessam à sua maneira.'),
  (2017, 42, NULL, 'C', 'Expressa o desinteresse das classes sociais menos favorecidas economicamente pelas atividades de lazer.'),
  (2017, 42, NULL, 'D', 'Implica condições desiguais de acesso ao lazer, pela falta de infraestrutura e investimentos em equipamentos.'),
  (2017, 42, NULL, 'E', 'Aponta para o predomínio do lazer contemplativo, nas classes favorecidas economicamente; e do prático, nas menos favorecidas.'),
  (2017, 43, NULL, 'A', 'Na influência da expressão abstrata.'),
  (2017, 43, NULL, 'B', 'Na representação de lendas nacionais.'),
  (2017, 43, NULL, 'C', 'Na inspiração das composições musicais.'),
  (2017, 43, NULL, 'D', 'Nos traços marcados pela xilogravura nordestina.'),
  (2017, 43, NULL, 'E', 'Nos usos característicos de grafismos dos skates.'),
  (2017, 44, NULL, 'A', 'Revela uma incompatibilidade entre o sistema de pontuação convencional e a produção do gênero romance.'),
  (2017, 44, NULL, 'B', 'Provoca uma leitura equivocada das frases interrogativas e prejudica a verossimilhança.'),
  (2017, 44, NULL, 'C', 'Singulariza o estilo do autor e auxilia na representação do ambiente caótico.'),
  (2017, 44, NULL, 'D', 'Representa uma exceção às regras do sistema de pontuação canônica.'),
  (2017, 44, NULL, 'E', 'Colabora para a construção da identidade do narrador pouco escolarizado.'),
  (2017, 45, NULL, 'A', 'Dissolução das tonalidades e dos contornos, revelando uma produção rápida.'),
  (2017, 45, NULL, 'B', 'Exploração insólita de elementos do cotidiano, dialogando com os ready-mades.'),
  (2017, 45, NULL, 'C', 'Repetição exaustiva de elementos visuais, levando à simplificação máxima da composição.'),
  (2017, 45, NULL, 'D', 'Incorporação das transformações tecnológicas, valorizando o dinamismo da vida moderna.'),
  (2017, 45, NULL, 'E', 'Geometrização das formas, diluindo os detalhes sem se preocupar com a fidelidade ao real.'),
  (2017, 46, NULL, 'A', 'Isolamento geográfico do Saara ocidental.'),
  (2017, 46, NULL, 'B', 'Exploração intensiva de recursos naturais.'),
  (2017, 46, NULL, 'C', 'Posição relativa nas redes de circulação.'),
  (2017, 46, NULL, 'D', 'Tráfico transatlântico de mão de obra servil.'),
  (2017, 46, NULL, 'E', 'Competição econômica dos reinos da região.'),
  (2017, 47, NULL, 'A', 'Ataque feito pelos japoneses à base militar americana de Pearl Harbor.'),
  (2017, 47, NULL, 'B', 'Desencadeamento da Guerra Fria e de novas rivalidades entre nações.'),
  (2017, 47, NULL, 'C', 'Morte de milhões de soldados nos combates da Segunda Guerra Mundial.'),
  (2017, 47, NULL, 'D', 'Execução de judeus e eslavos presos em guetos e campos de concentração nazistas.'),
  (2017, 47, NULL, 'E', 'Lançamento de bombas atômicas em Hiroshima e Nagasaki pelas forças norte-americanas.'),
  (2017, 48, NULL, 'A', 'Fundamentação científica de viés positivista.'),
  (2017, 48, NULL, 'B', 'Convenção social de orientação normativa.'),
  (2017, 48, NULL, 'C', 'Transgressão comportamental religiosa.'),
  (2017, 48, NULL, 'D', 'Racionalidade de caráter pragmático.'),
  (2017, 48, NULL, 'E', 'Inclinação de natureza passional.'),
  (2017, 49, NULL, 'A', 'Modernização da educação escolar.'),
  (2017, 49, NULL, 'B', 'Atualização da disciplina moral cristã.'),
  (2017, 49, NULL, 'C', 'Divulgação de costumes aristocráticos.'),
  (2017, 49, NULL, 'D', 'Socialização do conhecimento científico.'),
  (2017, 49, NULL, 'E', 'Universalização do princípio da igualdade civil.'),
  (2017, 50, NULL, 'A', 'Etnia e miscigenação racial.'),
  (2017, 50, NULL, 'B', 'Sociedade e igualdade jurídica.'),
  (2017, 50, NULL, 'C', 'Espaço e sobrevivência cultural.'),
  (2017, 50, NULL, 'D', 'Progresso e educação ambiental.'),
  (2017, 50, NULL, 'E', 'Bem-estar e modernização econômica.'),
  (2017, 51, NULL, 'A', 'Ambiguidade do trabalho doméstico exercido pela ama de leite, desenvolvendo uma relação de proximidade e subordinação em relação aos senhores.'),
  (2017, 51, NULL, 'B', 'Integração dos escravos aos valores das classes médias, cultivando a família como pilar da sociedade imperial.'),
  (2017, 51, NULL, 'C', 'Melhoria das condições de vida dos escravos observada pela roupa luxuosa, associando o trabalho doméstico a privilégios para os cativos.'),
  (2017, 51, NULL, 'D', 'Esfera da vida privada, centralizando a figura feminina para afirmar o trabalho da mulher na educação letrada dos infantes.'),
  (2017, 51, NULL, 'E', 'Distinção étnica entre senhores e escravos, demarcando a convivência entre estratos sociais como meio para superar a mestiçagem.'),
  (2017, 52, NULL, 'A', 'Expansão vertical.'),
  (2017, 52, NULL, 'B', 'Polarização nacional.'),
  (2017, 52, NULL, 'C', 'Emancipação municipal.'),
  (2017, 52, NULL, 'D', 'Segregação socioespacial.'),
  (2017, 52, NULL, 'E', 'Desregulamentação comercial.'),
  (2017, 53, NULL, 'A', 'Promover a livre circulação de trabalhadores.'),
  (2017, 53, NULL, 'B', 'Fomentar a competitividade no mercado externo.'),
  (2017, 53, NULL, 'C', 'Restringir investimentos de empresas multinacionais.'),
  (2017, 53, NULL, 'D', 'Adotar medidas cambiais para subsidiar o setor agrícola.'),
  (2017, 53, NULL, 'E', 'Reduzir a fiscalização alfandegária para incentivar o consumo.'),
  (2017, 54, NULL, 'A', 'Erosão laminar.'),
  (2017, 54, NULL, 'B', 'Intemperismo físico.'),
  (2017, 54, NULL, 'C', 'Enchente nas cidades.'),
  (2017, 54, NULL, 'D', 'Compactação do solo.'),
  (2017, 54, NULL, 'E', 'Recarga dos aquíferos.'),
  (2017, 55, NULL, 'A', 'Elevação da acidez.'),
  (2017, 55, NULL, 'B', 'Ampliação da salinidade.'),
  (2017, 55, NULL, 'C', 'Formação de voçorocas.'),
  (2017, 55, NULL, 'D', 'Remoção da camada superior.'),
  (2017, 55, NULL, 'E', 'Intensificação do escoamento superficial.'),
  (2017, 56, NULL, 'A', 'Isenção de impostos de transportes.'),
  (2017, 56, NULL, 'B', 'Construção de terminais atracadouros.'),
  (2017, 56, NULL, 'C', 'Diversificação dos parceiros comerciais.'),
  (2017, 56, NULL, 'D', 'Contratação de trabalhadores portuários.'),
  (2017, 56, NULL, 'E', 'Intensificação do policiamento das rodovias.'),
  (2017, 57, NULL, 'A', 'Saturação do setor secundário.'),
  (2017, 57, NULL, 'B', 'Ampliação dos direitos laborais.'),
  (2017, 57, NULL, 'C', 'Bipolarização do poder geopolítico.'),
  (2017, 57, NULL, 'D', 'Consolidação do domínio tecnológico.'),
  (2017, 57, NULL, 'E', 'Primarização das exportações globais.'),
  (2017, 58, NULL, 'A', 'Defesa do patriotismo e rejeição ao hibridismo.'),
  (2017, 58, NULL, 'B', 'Universalização de direitos e respeito à diversidade.'),
  (2017, 58, NULL, 'C', 'Segregação do território e estímulo ao autogoverno.'),
  (2017, 58, NULL, 'D', 'Políticas de compensação e homogeneização do idioma.'),
  (2017, 58, NULL, 'E', 'Padronização da cultura e repressão aos particularismos.'),
  (2017, 59, NULL, 'A', 'Cidade do Cabo (África do Sul), marcado pela reduzida amplitude térmica anual.'),
  (2017, 59, NULL, 'B', 'Sydney (Austrália), caracterizado por precipitações abundantes no decorrer do ano.'),
  (2017, 59, NULL, 'C', 'Mumbai (índia), definido pelas chuvas monçônicas torrenciais.'),
  (2017, 59, NULL, 'D', 'Barcelona (Espanha), afetado por massas de ar seco.'),
  (2017, 59, NULL, 'E', 'Moscou (Rússia), influenciado pela localização geográfica em alta latitude.'),
  (2017, 60, NULL, 'A', 'Incremento da indústria e atuação no mercado financeiro.'),
  (2017, 60, NULL, 'B', 'Criação de programas assistencialistas e controle de preços.'),
  (2017, 60, NULL, 'C', 'Elevação da renda média e arrecadação de impostos.'),
  (2017, 60, NULL, 'D', 'Garantia da cidadania e ascensão econômica.'),
  (2017, 60, NULL, 'E', 'Ajuste de políticas econômicas e incentivos fiscais.'),
  (2017, 61, NULL, 'A', 'Poder de suas bases militares espalhadas ao redor do mundo.'),
  (2017, 61, NULL, 'B', 'Alinhamento geopolítico da Rússia em relação aos EUA.'),
  (2017, 61, NULL, 'C', 'Política de expansionismo territorial exercida sobre Cuba.'),
  (2017, 61, NULL, 'D', 'Aliança estratégica com países produtores de petróleo, como Kuwait e Irã.'),
  (2017, 61, NULL, 'E', 'Incorporação da China à Organização do Tratado do Atlântico Norte (Otan).'),
  (2017, 62, NULL, 'A', 'Flexibilizar as regras do mercado financeiro.'),
  (2017, 62, NULL, 'B', 'Fortalecer o sistema de tributação regressiva.'),
  (2017, 62, NULL, 'C', 'Introduzir os dispositivos de contenção creditícia.'),
  (2017, 62, NULL, 'D', 'Racionalizar os custos da automação industrial mediante negociação sindical.'),
  (2017, 62, NULL, 'E', 'Recompor os mecanismos de acumulação econômica por meio da intervenção estatal.'),
  (2017, 63, NULL, 'A', 'Tradição é uma força incontornável.'),
  (2017, 63, NULL, 'B', 'A arte é expressão da memória coletiva.'),
  (2017, 63, NULL, 'C', 'A modernidade é a superação decisiva da história.'),
  (2017, 63, NULL, 'D', 'A realidade cultural é determinada economicamente.'),
  (2017, 63, NULL, 'E', 'A memória é um elemento crucial da identidade cultural.'),
  (2017, 64, NULL, 'A', 'A relação entre liberdade e autonomia do Liberalismo.'),
  (2017, 64, NULL, 'B', 'A independência entre poder e moral do Racionalismo.'),
  (2017, 64, NULL, 'C', 'A convenção entre cidadãos e soberano do Absolutismo.'),
  (2017, 64, NULL, 'D', 'A dialética entre indivíduo e governo autocrata do Idealismo.'),
  (2017, 64, NULL, 'E', 'A contraposição entre bondade e condições selvagem do Naturalismo.'),
  (2017, 65, NULL, 'A', 'Número, que fundamenta a criação dos deuses.'),
  (2017, 65, NULL, 'B', 'Devir, que simboliza o constante movimento dos objetos.'),
  (2017, 65, NULL, 'C', 'Água, que expressa a causa material da origem do universo.'),
  (2017, 65, NULL, 'D', 'Imobilidade, que sustenta a existência do ser atemporal.'),
  (2017, 65, NULL, 'E', 'Átomo, que explica o surgimento dos entes.'),
  (2017, 66, NULL, 'A', 'Contemplação da tradição mítica.'),
  (2017, 66, NULL, 'B', 'Sustentação do método dialético.'),
  (2017, 66, NULL, 'C', 'Relativização do saber verdadeiro.'),
  (2017, 66, NULL, 'D', 'Valorização da argumentação retórica.'),
  (2017, 66, NULL, 'E', 'Investigação dos fundamentos da natureza.'),
  (2017, 67, NULL, 'A', 'Adoção de eleições para a alta magistratura.'),
  (2017, 67, NULL, 'B', 'Diminuição das tensões entre os entes federativos.'),
  (2017, 67, NULL, 'C', 'Suspensão do princípio geral dos freios e contrapesos.'),
  (2017, 67, NULL, 'D', 'Judicialização de questões próprias da esfera legislativa.'),
  (2017, 67, NULL, 'E', 'Profissionalização do quadro de funcionários da Justiça.'),
  (2017, 68, NULL, 'A', 'Tropófila e clima tropical.'),
  (2017, 68, NULL, 'B', 'Xerófila e clima semiárido.'),
  (2017, 68, NULL, 'C', 'Hidrófila e clima equatorial.'),
  (2017, 68, NULL, 'D', 'Aciculifoliada e clima subtropical.'),
  (2017, 68, NULL, 'E', 'Semidecídua e clima tropical úmido.'),
  (2017, 69, NULL, 'A', 'Sedes de empresas petroquímicas.'),
  (2017, 69, NULL, 'B', 'Zonas de importação de derivados'),
  (2017, 69, NULL, 'C', 'Polos de desenvolvimento tecnológico.'),
  (2017, 69, NULL, 'D', 'Áreas de aglomerações de mão de obra'),
  (2017, 69, NULL, 'E', 'Espaços com infraestrutura de circulação'),
  (2017, 70, NULL, 'A', 'Crescimento do trabalho escravo.'),
  (2017, 70, NULL, 'B', 'Desenvolvimento da Vida urbana.'),
  (2017, 70, NULL, 'C', 'Padronização dos impostos locais.'),
  (2017, 70, NULL, 'D', 'Uniformização do processo produtivo.'),
  (2017, 70, NULL, 'E', 'Desconcentração da estrutura fundiária.'),
  (2017, 71, NULL, 'A', 'Reduzido espaço relativo inundado.'),
  (2017, 71, NULL, 'B', 'Acentuado desnível do relevo local.'),
  (2017, 71, NULL, 'C', 'Elevado índice de urbanização regional.'),
  (2017, 71, NULL, 'D', 'Presença dos grandes parques industriais.'),
  (2017, 71, NULL, 'E', 'Proximidade de fronteiras internacionais estratégicas.'),
  (2017, 72, NULL, 'A', 'Inversão térmica.'),
  (2017, 72, NULL, 'B', 'Poluição atmosférica.'),
  (2017, 72, NULL, 'C', 'Eutrofização da água.'),
  (2017, 72, NULL, 'D', 'Contaminação dos solos.'),
  (2017, 72, NULL, 'E', 'Desertificação de ecossistemas.'),
  (2017, 73, NULL, 'A', 'Descapitalização do setor primário.'),
  (2017, 73, NULL, 'B', 'Ampliação da economia informal.'),
  (2017, 73, NULL, 'C', 'Tributação da área residencial citadina.'),
  (2017, 73, NULL, 'D', 'Desconcentração da atividade industrial.'),
  (2017, 73, NULL, 'E', 'Saturação de empregabilidade do setor terciário.'),
  (2017, 74, NULL, 'A', 'Leis que combatem à violência doméstica.'),
  (2017, 74, NULL, 'B', 'Cotas de gêneros nas candidaturas partidárias.'),
  (2017, 74, NULL, 'C', 'Programas de mobilização política nas escolas.'),
  (2017, 74, NULL, 'D', 'Propaganda de incentivo ao voto consciente.'),
  (2017, 74, NULL, 'E', 'Apoio financeiro às lideranças femininas.'),
  (2017, 75, NULL, 'A', 'Delimitação institucional das fronteiras territoriais.'),
  (2017, 75, NULL, 'B', 'Aumento da qualidade de vida da população local.'),
  (2017, 75, NULL, 'C', 'Implementação do tratado de paz com os israelenses.'),
  (2017, 75, NULL, 'D', 'Apoio da comunidade internacional à demanda nacional.'),
  (2017, 75, NULL, 'E', 'Equiparação da condição política com a dos demais países.'),
  (2017, 76, NULL, 'A', 'Laços de solidariedade familiar.'),
  (2017, 76, NULL, 'B', 'Estratégias de resistência cultural.'),
  (2017, 76, NULL, 'C', 'Mecanismos de hierarquização tribal.'),
  (2017, 76, NULL, 'D', 'Instrumentos de dominação religiosa.'),
  (2017, 76, NULL, 'E', 'Limites da concessão de alforria.'),
  (2017, 77, NULL, 'A', 'Uniformidade do gradiente de pressão atmosférica.'),
  (2017, 77, NULL, 'B', 'Aquecimento diferencial da superfície.'),
  (2017, 77, NULL, 'C', 'Quedas acentuadas de médias térmicas.'),
  (2017, 77, NULL, 'D', 'Mudanças na umidade relativa do ar.'),
  (2017, 77, NULL, 'E', 'Variações altimétricas acentuadas.'),
  (2017, 78, NULL, 'A', 'Conquistar o apoio popular na legitimação do novo governo.'),
  (2017, 78, NULL, 'B', 'Ampliar o envolvimento das multidões nas decisões políticas.'),
  (2017, 78, NULL, 'C', 'Aumentar a oferta de informações públicas para a sociedade civil.'),
  (2017, 78, NULL, 'D', 'Estender a participação democrática dos meios de comunicação no Brasil.'),
  (2017, 78, NULL, 'E', 'Alargar o entendimento da população sobre as intenções do novo governo.'),
  (2017, 79, NULL, 'A', 'Discussão de preceitos formais estabeleceu a democracia.'),
  (2017, 79, NULL, 'B', 'Invenção de códigos jurídicos desarticulou as aristocracias.'),
  (2017, 79, NULL, 'C', 'Formulação de regulamentos oficiais instituiu as sociedades.'),
  (2017, 79, NULL, 'D', 'Definição de princípios morais encerrou os conflitos de interesses.'),
  (2017, 79, NULL, 'E', 'Criação de normas coletivas diminuiu as desigualdades de tratamento.'),
  (2017, 80, NULL, 'A', 'Reforma agrária.'),
  (2017, 80, NULL, 'B', 'Expansão mercantil.'),
  (2017, 80, NULL, 'C', 'Concentração fundiária.'),
  (2017, 80, NULL, 'D', 'Desruralização da elite.'),
  (2017, 80, NULL, 'E', 'Mecanização da produção.'),
  (2017, 81, NULL, 'A', 'Reclamar a participação das agremiações partidárias.'),
  (2017, 81, NULL, 'B', 'Apoiar a permanência da ditadura estadonovista.'),
  (2017, 81, NULL, 'C', 'Demandar a confirmação dos direitos trabalhistas.'),
  (2017, 81, NULL, 'D', 'Reivindicar a transição constitucional sob influência do governante.'),
  (2017, 81, NULL, 'E', 'Resgatar a representatividade dos sindicatos sob controle social.'),
  (2017, 82, NULL, 'A', 'Redenção cristã e cultura cívica.'),
  (2017, 82, NULL, 'B', 'Veneração aos santos e radicalismo militar.'),
  (2017, 82, NULL, 'C', 'Apologia aos protestantes e culto ufanista.'),
  (2017, 82, NULL, 'D', 'Tradição messiânica e tendência regionalista.'),
  (2017, 82, NULL, 'E', 'Representação eclesiástica e dogmatismo ideológico.'),
  (2017, 83, NULL, 'A', 'Luta de classes é estimulada pelo livre mercado.'),
  (2017, 83, NULL, 'B', 'Poder oligárquico é limitado pela ação do Exército.'),
  (2017, 83, NULL, 'C', 'Doutrina cristã é beneficiada pelo atraso do interior.'),
  (2017, 83, NULL, 'D', 'Espaço político é dominado pelo interesse empresarial.'),
  (2017, 83, NULL, 'E', 'Manipulação ideológica é favorecida pela privação material.'),
  (2017, 84, NULL, 'A', 'Participação direta periódica do cidadão.'),
  (2017, 84, NULL, 'B', 'Debate livre e racional entre cidadãos e Estado.'),
  (2017, 84, NULL, 'C', 'Interlocução entre os poderes governamentais.'),
  (2017, 84, NULL, 'D', 'Eleição de lideranças políticas com mandatos temporários.'),
  (2017, 84, NULL, 'E', 'Controle do poder político por cidadãos mais esclarecidos.'),
  (2017, 85, NULL, 'A', 'Assegura que a ação seja aceita por todos a partir da livre discussão participativa.'),
  (2017, 85, NULL, 'B', 'Garante que os efeitos das ações não destruam a possibilidade da vida futura na terra.'),
  (2017, 85, NULL, 'C', 'Opõe-se ao princípio de que toda ação do homem possa valer como norma universal.'),
  (2017, 85, NULL, 'D', 'Materializa-se no entendimento de que os fins da ação humana podem justificar os meios.'),
  (2017, 85, NULL, 'E', 'Permite que a ação individual produza a mais ampla felicidade para as pessoas envolvidas.'),
  (2017, 86, NULL, 'A', 'Áreas vulcânicas, onde o material magmático se eleva, formando cordilheiras.'),
  (2017, 86, NULL, 'B', 'Faixas costeiras, onde o assoalho oceânico recebe sedimentos, provocando tsunamis.'),
  (2017, 86, NULL, 'C', 'Estreitas faixas de intensidade sísmica, no contato das placas tectônicas, próximas a dobramentos modernos.'),
  (2017, 86, NULL, 'D', 'Escudos cristalinos, onde as rochas são submetidas aos processos de intemperismo, com alterações bruscas de temperatura.'),
  (2017, 86, NULL, 'E', 'Áreas de bacias sedimentares antigas, localizadas no centro das placas tectônicas, em regiões conhecidas como pontos quentes.'),
  (2017, 87, NULL, 'A', 'Altitude, que forma barreiras naturais.'),
  (2017, 87, NULL, 'B', 'Vegetação, que afeta a incidência solar.'),
  (2017, 87, NULL, 'C', 'Massas de ar, que provocam precipitações.'),
  (2017, 87, NULL, 'D', 'Correntes marítimas, que atuam na troca de calor.'),
  (2017, 87, NULL, 'E', 'Continentalidade, que influencia na amplitude da temperatura.'),
  (2017, 88, NULL, 'A', 'O bem dos indivíduos consiste em cada um perseguir seus interesses.'),
  (2017, 88, NULL, 'B', 'O sumo bem é dado pela fé de que os deuses são os portadores da verdade.'),
  (2017, 88, NULL, 'C', 'A política é a ciência que precede todas as demais na organização da cidade.'),
  (2017, 88, NULL, 'D', 'A educação visa formar a consciência de cada pessoa para agir corretamente.'),
  (2017, 88, NULL, 'E', 'A democracia protege as atividades políticas necessárias para o bem comum.'),
  (2017, 89, NULL, 'A', 'Atuação dos consumidores como fiscalizadores da produção.'),
  (2017, 89, NULL, 'B', 'Exigência de consumidores conscientes de seus direitos.'),
  (2017, 89, NULL, 'C', 'Relação direta entre fabricantes e consumidores.'),
  (2017, 89, NULL, 'D', 'Individualização das mensagens publicitárias.'),
  (2017, 89, NULL, 'E', 'Manutenção das preferências de consumo.'),
  (2017, 90, NULL, 'A', 'Valorização de uma representação tradicional da mulher.'),
  (2017, 90, NULL, 'B', 'Descaracterização de referências do folclore nordestino.'),
  (2017, 90, NULL, 'C', 'Fusão de elementos brasileiros à moda da Europa.'),
  (2017, 90, NULL, 'D', 'Massificação do consumo de uma arte local.'),
  (2017, 90, NULL, 'E', 'Criação de uma estética de resistência.'),
  (2017, 91, NULL, 'A', 'O grupo que se contaminou somente com atrazina.'),
  (2017, 91, NULL, 'B', 'O grupo que se contaminou somente com diazinon.'),
  (2017, 91, NULL, 'C', 'Os grupos que se contaminaram com atrazina e malation.'),
  (2017, 91, NULL, 'D', 'Os grupos que se contaminaram com diazinon e malation.'),
  (2017, 91, NULL, 'E', 'Nenhum dos grupos contaminados com atrazina, diazinon e malation.'),
  (2017, 92, NULL, 'A', 'Ativando o sistema imunológico do hospedeiro.'),
  (2017, 92, NULL, 'B', 'Interferindo na cascata bioquímica da inflamação.'),
  (2017, 92, NULL, 'C', 'Removendo as toxinas sintetizadas pelas bactérias'),
  (2017, 92, NULL, 'D', 'Combatendo as células hospedeiras das bactérias.'),
  (2017, 92, NULL, 'E', 'Danificando estruturas específicas da célula bacteriana.'),
  (2017, 93, NULL, 'A', '0,5 x 100'),
  (2017, 93, NULL, 'B', '2,0 x 100'),
  (2017, 93, NULL, 'C', '2,5 x 105'),
  (2017, 93, NULL, 'D', '5,0 x 105'),
  (2017, 93, NULL, 'E', '2,0 x 106'),
  (2017, 94, NULL, 'A', 'Utilização de água.'),
  (2017, 94, NULL, 'B', 'Absorção de fótons.'),
  (2017, 94, NULL, 'C', 'Formação de gás oxigênio.'),
  (2017, 94, NULL, 'D', 'Proliferação dos cloroplastos.'),
  (2017, 94, NULL, 'E', 'Captação de dióxido de carbono.'),
  (2017, 95, NULL, 'A', 'Vapor de água.'),
  (2017, 95, NULL, 'B', 'Oxigênio molecular.'),
  (2017, 95, NULL, 'C', 'Hipoclorito de sódio.'),
  (2017, 95, NULL, 'D', 'Hidrogênio molecular.'),
  (2017, 95, NULL, 'E', 'Cloreto de hidrogênio.'),
  (2017, 96, NULL, 'A', 'Nitratação.'),
  (2017, 96, NULL, 'B', 'Nitrosação.'),
  (2017, 96, NULL, 'C', 'Amonificação.'),
  (2017, 96, NULL, 'D', 'Desnitrificação.'),
  (2017, 96, NULL, 'E', 'Fixação biológica do N2.'),
  (2017, 97, NULL, 'A', 'Reação do gás de cozinha com o sal, volatilizando gás cloro.'),
  (2017, 97, NULL, 'B', 'Emissão de fótons pelo sódio, excitado por causa da chama.'),
  (2017, 97, NULL, 'C', 'Produção de derivado amarelo, pela reação com o carboidrato.'),
  (2017, 97, NULL, 'D', 'Reação do gás de cozinha com a água, formando gás hidrogênio.'),
  (2017, 97, NULL, 'E', 'Excitação das moléculas de proteínas, com formação de luz amarela.'),
  (2017, 98, NULL, 'A', 'Tipos de células.'),
  (2017, 98, NULL, 'B', 'Aspectos ecológicos.'),
  (2017, 98, NULL, 'C', 'Relações filogenéticas.'),
  (2017, 98, NULL, 'D', 'Propriedades fisiológicas.'),
  (2017, 98, NULL, 'E', 'Características morfológicas.'),
  (2017, 99, NULL, 'A', '1'),
  (2017, 99, NULL, 'B', '2'),
  (2017, 99, NULL, 'C', '3'),
  (2017, 99, NULL, 'D', '4'),
  (2017, 99, NULL, 'E', '5'),
  (2017, 100, NULL, 'A', 'Filariose.'),
  (2017, 100, NULL, 'B', 'Hemofilia.'),
  (2017, 100, NULL, 'C', 'Aterosclerose.'),
  (2017, 100, NULL, 'D', 'Doença de Chagas.'),
  (2017, 100, NULL, 'E', 'Síndrome da imunodeficiência adquirida.'),
  (2017, 101, NULL, 'A', 'Haleto metálico.'),
  (2017, 101, NULL, 'B', 'Tungstênio.'),
  (2017, 101, NULL, 'C', 'Mercúrio.'),
  (2017, 101, NULL, 'D', 'Xênon.'),
  (2017, 101, NULL, 'E', 'LED'),
  (2017, 102, NULL, 'A', 'Ligações iônicas.'),
  (2017, 102, NULL, 'B', 'Interações dipolo-dipolo.'),
  (2017, 102, NULL, 'C', 'Interações dipolo-dipolo induzido.'),
  (2017, 102, NULL, 'D', 'Interações íon-dipolo.'),
  (2017, 102, NULL, 'E', 'Ligações covalentes.'),
  (2017, 103, NULL, 'A', '6'),
  (2017, 103, NULL, 'B', '18'),
  (2017, 103, NULL, 'C', '60'),
  (2017, 103, NULL, 'D', '90'),
  (2017, 103, NULL, 'E', '100'),
  (2017, 104, NULL, 'A', '450.'),
  (2017, 104, NULL, 'B', '1 433.'),
  (2017, 104, NULL, 'C', '11 460.'),
  (2017, 104, NULL, 'D', '17 190.'),
  (2017, 104, NULL, 'E', '27 000.'),
  (2017, 105, NULL, 'A', 'Planta mista de geração de energia realiza eletrólise para enviar energia à rede de distribuição elétrica.'),
  (2017, 105, NULL, 'B', 'Hidrogênio produzido e armazenado é utilizado na combustão com o biogás para gerar calor e eletricidade.'),
  (2017, 105, NULL, 'C', 'Conjunto de turbinas continua girando com a mesma velocidade, por inércia, mantendo a eficiência anterior.'),
  (2017, 105, NULL, 'D', 'Combustão da mistura biogás-hidrogênio gera diretamente energia elétrica adicional para a manutenção da estação.'),
  (2017, 105, NULL, 'E', 'Planta mista de geração de energia é capaz de utilizar todo o calor fornecido na combustão para a geração de eletricidade.'),
  (2017, 106, NULL, 'A', 'Volatilização das substâncias de interesse.'),
  (2017, 106, NULL, 'B', 'Polimerização dos óleos catalisada pela radiação solar.'),
  (2017, 106, NULL, 'C', 'Solubilização das substâncias de interesse pelo orvalho.'),
  (2017, 106, NULL, 'D', 'Oxidação do óleo pelo oxigênio produzido na fotossíntese.'),
  (2017, 106, NULL, 'E', 'Liberação das moléculas de óleo durante o processo de fotossíntese.'),
  (2017, 107, NULL, 'A', '400'),
  (2017, 107, NULL, 'B', '700'),
  (2017, 107, NULL, 'C', '1100'),
  (2017, 107, NULL, 'D', '900'),
  (2017, 107, NULL, 'E', '500'),
  (2017, 108, NULL, 'A', '![Alternativa A](/midia/enem/2017/q108/24461a0d-95e8-462d-a82d-22ac13dff808.webp)'),
  (2017, 108, NULL, 'B', '![Alternativa B](/midia/enem/2017/q108/7d2c21e5-6f18-45ed-83c0-f21311f084a2.webp)'),
  (2017, 108, NULL, 'C', '![Alternativa C](/midia/enem/2017/q108/11f3a959-f625-48d7-9f8c-b9b76d20cded.webp)'),
  (2017, 108, NULL, 'D', '![Alternativa D](/midia/enem/2017/q108/b34b792f-d948-477c-b7db-7fdd8749a507.webp)'),
  (2017, 108, NULL, 'E', '![Alternativa E](/midia/enem/2017/q108/36bdb8ae-b187-4ae8-bc1d-21c475dc645b.webp)'),
  (2017, 109, NULL, 'A', 'Percurso da migração.'),
  (2017, 109, NULL, 'B', 'Longevidade dos indivíduos.'),
  (2017, 109, NULL, 'C', 'Disponibilidade de alimentos.'),
  (2017, 109, NULL, 'D', 'Período de migração da espécie.'),
  (2017, 109, NULL, 'E', 'Número de espécies de peixes no local.'),
  (2017, 110, NULL, 'A', '20 V'),
  (2017, 110, NULL, 'B', '40 V'),
  (2017, 110, NULL, 'C', '60 V'),
  (2017, 110, NULL, 'D', '120 V'),
  (2017, 110, NULL, 'E', '185 V'),
  (2017, 111, NULL, 'A', 'São animais herbívoros.'),
  (2017, 111, NULL, 'B', 'São animais detritívoros.'),
  (2017, 111, NULL, 'C', 'São animais de grande porte.'),
  (2017, 111, NULL, 'D', 'Digerem o alimento lentamente'),
  (2017, 111, NULL, 'E', 'Estão no topo da cadeia alimentar'),
  (2017, 112, NULL, 'A', '3200'),
  (2017, 112, NULL, 'B', '1600'),
  (2017, 112, NULL, 'C', '800'),
  (2017, 112, NULL, 'D', '640'),
  (2017, 112, NULL, 'E', '400'),
  (2017, 113, NULL, 'A', 'Destilado 1.'),
  (2017, 113, NULL, 'B', 'Destilado 2.'),
  (2017, 113, NULL, 'C', 'Resíduo 2.'),
  (2017, 113, NULL, 'D', 'Resíduo 3.'),
  (2017, 113, NULL, 'E', 'Resíduo 4.'),
  (2017, 114, NULL, 'A', 'Éter.'),
  (2017, 114, NULL, 'B', 'Éster.'),
  (2017, 114, NULL, 'C', 'Álcool.'),
  (2017, 114, NULL, 'D', 'Cetona.'),
  (2017, 114, NULL, 'E', 'Ácido carboxílico'),
  (2017, 115, NULL, 'A', 'Das diferentes densidades.'),
  (2017, 115, NULL, 'B', 'Dos diferentes raios de rotação.'),
  (2017, 115, NULL, 'C', 'Das diferentes velocidades angulares.'),
  (2017, 115, NULL, 'D', 'Das diferentes quantidades de cada substância.'),
  (2017, 115, NULL, 'E', 'Da diferente coesão molecular de cada substância.'),
  (2017, 116, NULL, 'A', 'Movimentam-se livremente no plano da bicamada lipídica.'),
  (2017, 116, NULL, 'B', 'Permanecem confinadas em determinadas regiões da bicamada.'),
  (2017, 116, NULL, 'C', 'Auxiliam o deslocamento dos fosfolipídios da membrana plasmática.'),
  (2017, 116, NULL, 'D', 'São mobilizadas em razão da inserção de anticorpos'),
  (2017, 116, NULL, 'E', 'São bloqueadas pelos anticorpos.'),
  (2017, 117, NULL, 'A', 'Dominância incompleta do alelo mutante em relação ao alelo normal.'),
  (2017, 117, NULL, 'B', 'Falha na separação dos cromossomos X no momento da separação dos dois embriões.'),
  (2017, 117, NULL, 'C', 'Recombinação cromossômica em uma divisão celular embrionária anterior à separação dos dois embriões.'),
  (2017, 117, NULL, 'D', 'Inativação aleatória de um dos cromossomos X em fase posterior à divisão que resulta nos dois embriões.'),
  (2017, 117, NULL, 'E', 'Origem paterna do cromossomo portador do alelo mutante em uma das gêmeas e origem materna na outra.'),
  (2017, 118, NULL, 'A', 'Impermeabilização.'),
  (2017, 118, NULL, 'B', 'Diminuição da temperatura.'),
  (2017, 118, NULL, 'C', 'Acumulação de matéria orgânica.'),
  (2017, 118, NULL, 'D', 'Alteração do pH.'),
  (2017, 118, NULL, 'E', 'Salinização.'),
  (2017, 119, NULL, 'A', 'Solução de Na2CO3 para formar um sal de lapachol.'),
  (2017, 119, NULL, 'B', 'Solução-tampão ácido acético/acetato de sódio (pH = 4,5).'),
  (2017, 119, NULL, 'C', 'Solução de NaCI a fim de aumentar a força iônica do meio.'),
  (2017, 119, NULL, 'D', 'Solução de Na2SO4 para formar um par iônico com lapachol.'),
  (2017, 119, NULL, 'E', 'Solução de HCI a fim de extraí-lo por meio de reação ácido-base.'),
  (2017, 120, NULL, 'A', 'Mesmo sentido e mesma intensidade.'),
  (2017, 120, NULL, 'B', 'Sentidos opostos e mesma intensidade.'),
  (2017, 120, NULL, 'C', 'Sentidos opostos e maior intensidade da pressão osmótica.'),
  (2017, 120, NULL, 'D', 'Mesmo sentido e maior intensidade da pressão osmótica.'),
  (2017, 120, NULL, 'E', 'Sentidos opostos e maior intensidade da pressão mecânica.'),
  (2017, 121, NULL, 'A', '![Alternativa A](/midia/enem/2017/q121/86a80a3b-6080-46e4-99c8-64b4eb832c77.webp)'),
  (2017, 121, NULL, 'B', '![Alternativa B](/midia/enem/2017/q121/4c1e5d4d-b2e8-4266-9afc-b5dac98cbef3.webp)'),
  (2017, 121, NULL, 'C', '![Alternativa C](/midia/enem/2017/q121/d93462f7-9b7f-4e55-b51c-2f9947a093a7.webp)'),
  (2017, 121, NULL, 'D', '![Alternativa D](/midia/enem/2017/q121/4a41471d-247d-41ec-86a5-c0f04324dda7.webp)'),
  (2017, 121, NULL, 'E', '![Alternativa E](/midia/enem/2017/q121/6f8788ab-6f51-4ae4-93b6-bc0a3d0ecf42.webp)'),
  (2017, 122, NULL, 'A', '293'),
  (2017, 122, NULL, 'B', '345'),
  (2017, 122, NULL, 'C', '414'),
  (2017, 122, NULL, 'D', '690'),
  (2017, 122, NULL, 'E', '828'),
  (2017, 123, NULL, 'A', 'Organismo das plantas vizinhas'),
  (2017, 123, NULL, 'B', 'Solo através de suas longas raízes.'),
  (2017, 123, NULL, 'C', 'Chuva acumulada entre suas folhas.'),
  (2017, 123, NULL, 'D', 'Seiva bruta das plantas hospedeiras.'),
  (2017, 123, NULL, 'E', 'Comunidade que vive em seu interior.'),
  (2017, 124, NULL, 'A', '-14'),
  (2017, 124, NULL, 'B', '-17'),
  (2017, 124, NULL, 'C', '-50'),
  (2017, 124, NULL, 'D', '-64'),
  (2017, 124, NULL, 'E', '-100'),
  (2017, 125, NULL, 'A', '![Alternativa A](/midia/enem/2017/q125/4cf7ed2b-5dd0-4ee4-a842-aca98c5ac7bb.webp)'),
  (2017, 125, NULL, 'B', '![Alternativa B](/midia/enem/2017/q125/c9c1114a-0c2f-49ad-be9f-c5123b8e582d.webp)'),
  (2017, 125, NULL, 'C', '![Alternativa C](/midia/enem/2017/q125/56c6d4eb-6ae6-4b2d-bca7-a465b55787df.webp)'),
  (2017, 125, NULL, 'D', '![Alternativa D](/midia/enem/2017/q125/79db4b1a-8421-4150-b28e-06eda705aa85.webp)'),
  (2017, 125, NULL, 'E', '![Alternativa E](/midia/enem/2017/q125/65370191-7b6c-4fd2-a6e7-d947cad08c97.webp)'),
  (2017, 126, NULL, 'A', 'Densidade.'),
  (2017, 126, NULL, 'B', 'Condutância.'),
  (2017, 126, NULL, 'C', 'Eletronegatividade.'),
  (2017, 126, NULL, 'D', 'Estabilidade nuclear.'),
  (2017, 126, NULL, 'E', 'Temperatura de ebulição.'),
  (2017, 127, NULL, 'A', '1/3.'),
  (2017, 127, NULL, 'B', '1/5.'),
  (2017, 127, NULL, 'C', '3/5.'),
  (2017, 127, NULL, 'D', '3/8.'),
  (2017, 127, NULL, 'E', '5/8.'),
  (2017, 128, NULL, 'A', 'Comprometer a capacidade de visão em cores.'),
  (2017, 128, NULL, 'B', 'Impedir a projeção dos raios luminosos na retina.'),
  (2017, 128, NULL, 'C', 'Provocar a formação de imagens invertidas na retina.'),
  (2017, 128, NULL, 'D', 'Causar dificuldade de visualização de objetos próximos.'),
  (2017, 128, NULL, 'E', 'Acarretar a perda da capacidade de alterar o diâmetro da pupila.'),
  (2017, 129, NULL, 'A', 'Praticamente nula.'),
  (2017, 129, NULL, 'B', 'Aproximadamente igual.'),
  (2017, 129, NULL, 'C', 'Milhares de vezes maior.'),
  (2017, 129, NULL, 'D', 'Da ordem de 10 vezes maior.'),
  (2017, 129, NULL, 'E', 'Da ordem de 10 vezes menor.'),
  (2017, 130, NULL, 'A', 'Licopeno.'),
  (2017, 130, NULL, 'B', 'Α-caroteno.'),
  (2017, 130, NULL, 'C', 'Γ-caroteno.'),
  (2017, 130, NULL, 'D', 'Capsorubina.'),
  (2017, 130, NULL, 'E', 'Α-criptoxantina.'),
  (2017, 131, NULL, 'A', '2,90 m.'),
  (2017, 131, NULL, 'B', '14,0 m.'),
  (2017, 131, NULL, 'C', '14,5 m.'),
  (2017, 131, NULL, 'D', '15,0 m.'),
  (2017, 131, NULL, 'E', '17,4 m.'),
  (2017, 132, NULL, 'A', 'O sal adicionado diminui a concentração de solutos em seu interior.'),
  (2017, 132, NULL, 'B', 'O sal adicionado desorganiza e destrói suas membranas plasmáticas.'),
  (2017, 132, NULL, 'C', 'A adição de sal altera as propriedades de suas membranas plasmáticas.'),
  (2017, 132, NULL, 'D', 'Os íons Na+ e CI- provenientes da dissociação do sal entram livremente nelas.'),
  (2017, 132, NULL, 'E', 'A grande concentração de sal no meio extracelular provoca a saída de água de dentro delas.'),
  (2017, 133, NULL, 'A', 'Número de espiras.'),
  (2017, 133, NULL, 'B', 'Frequência de giro.'),
  (2017, 133, NULL, 'C', 'Intensidade do campo magnético.'),
  (2017, 133, NULL, 'D', 'Área das espiras.'),
  (2017, 133, NULL, 'E', 'Diâmetro do fio.'),
  (2017, 134, NULL, 'A', 'Benzaldeído e propanona.'),
  (2017, 134, NULL, 'B', 'Propanal e benzaldeído.'),
  (2017, 134, NULL, 'C', '2-fenil-etanal e metanal.'),
  (2017, 134, NULL, 'D', 'Benzeno e propanona.'),
  (2017, 134, NULL, 'E', 'Benzaldeído e etanal.'),
  (2017, 135, NULL, 'A', 'Vacina.'),
  (2017, 135, NULL, 'B', 'Biópsia.'),
  (2017, 135, NULL, 'C', 'Hemodiálise.'),
  (2017, 135, NULL, 'D', 'Quimioterapia.'),
  (2017, 135, NULL, 'E', 'Transfusão de sangue.'),
  (2017, 136, NULL, 'A', '![Alternativa A](/midia/enem/2017/q136/095d9fee-b0a3-4486-a6f7-5905be8a8aee.webp)'),
  (2017, 136, NULL, 'B', '![Alternativa B](/midia/enem/2017/q136/9b318931-f44c-47f6-bde1-7629aaf7b6e2.webp)'),
  (2017, 136, NULL, 'C', '![Alternativa C](/midia/enem/2017/q136/2a676854-c439-49bc-8187-107963dc04ef.webp)'),
  (2017, 136, NULL, 'D', '![Alternativa D](/midia/enem/2017/q136/0338bf3c-70fc-4cb5-b6d5-28ee0508731e.webp)'),
  (2017, 136, NULL, 'E', '![Alternativa E](/midia/enem/2017/q136/07869d30-eb4d-4450-a76a-ea0654e459f8.webp)'),
  (2017, 137, NULL, 'A', '12'),
  (2017, 137, NULL, 'B', '14'),
  (2017, 137, NULL, 'C', '15'),
  (2017, 137, NULL, 'D', '16'),
  (2017, 137, NULL, 'E', '17'),
  (2017, 138, NULL, 'A', '33%'),
  (2017, 138, NULL, 'B', '50%'),
  (2017, 138, NULL, 'C', '57%'),
  (2017, 138, NULL, 'D', '70%'),
  (2017, 138, NULL, 'E', '86%'),
  (2017, 139, NULL, 'A', '4.'),
  (2017, 139, NULL, 'B', '3.'),
  (2017, 139, NULL, 'C', '2.'),
  (2017, 139, NULL, 'D', '1.'),
  (2017, 139, NULL, 'E', '0.'),
  (2017, 140, NULL, 'A', '192.'),
  (2017, 140, NULL, 'B', '300.'),
  (2017, 140, NULL, 'C', '304.'),
  (2017, 140, NULL, 'D', '320.'),
  (2017, 140, NULL, 'E', '400.'),
  (2017, 141, NULL, 'A', '1,20.'),
  (2017, 141, NULL, 'B', '0,90.'),
  (2017, 141, NULL, 'C', '0,60.'),
  (2017, 141, NULL, 'D', '0,40.'),
  (2017, 141, NULL, 'E', '0,30'),
  (2017, 142, NULL, 'A', '1.'),
  (2017, 142, NULL, 'B', '2.'),
  (2017, 142, NULL, 'C', '3.'),
  (2017, 142, NULL, 'D', '4.'),
  (2017, 142, NULL, 'E', '5.'),
  (2017, 143, NULL, 'A', 'C6,4'),
  (2017, 143, NULL, 'B', 'C9,3'),
  (2017, 143, NULL, 'C', 'C10,4'),
  (2017, 143, NULL, 'D', '64'),
  (2017, 143, NULL, 'E', '46'),
  (2017, 144, NULL, 'A', '11,25.'),
  (2017, 144, NULL, 'B', '27,00.'),
  (2017, 144, NULL, 'C', '28,80.'),
  (2017, 144, NULL, 'D', '32,25.'),
  (2017, 144, NULL, 'E', '49,50.'),
  (2017, 145, NULL, 'A', 'P1.'),
  (2017, 145, NULL, 'B', 'P2.'),
  (2017, 145, NULL, 'C', 'P3.'),
  (2017, 145, NULL, 'D', 'P4.'),
  (2017, 145, NULL, 'E', 'P5.'),
  (2017, 146, NULL, 'A', '5.'),
  (2017, 146, NULL, 'B', '10.'),
  (2017, 146, NULL, 'C', '15.'),
  (2017, 146, NULL, 'D', '20.'),
  (2017, 146, NULL, 'E', '25.'),
  (2017, 147, NULL, 'A', '18.'),
  (2017, 147, NULL, 'B', '20.'),
  (2017, 147, NULL, 'C', '24.'),
  (2017, 147, NULL, 'D', '36.'),
  (2017, 147, NULL, 'E', '40.'),
  (2017, 148, NULL, 'A', 'Tetraedro.'),
  (2017, 148, NULL, 'B', 'Pirâmide retangular.'),
  (2017, 148, NULL, 'C', 'Tronco de pirâmide retangular.'),
  (2017, 148, NULL, 'D', 'Prisma quadrangular reto.'),
  (2017, 148, NULL, 'E', 'Prisma triangular reto.'),
  (2017, 149, NULL, 'A', 'P.'),
  (2017, 149, NULL, 'B', 'Q.'),
  (2017, 149, NULL, 'C', 'R.'),
  (2017, 149, NULL, 'D', 'S.'),
  (2017, 149, NULL, 'E', 'T.'),
  (2017, 150, NULL, 'A', '90° no sentido horário.'),
  (2017, 150, NULL, 'B', '135° no sentido horário.'),
  (2017, 150, NULL, 'C', '180° no sentido anti-horário.'),
  (2017, 150, NULL, 'D', '270° no sentido anti-horário'),
  (2017, 150, NULL, 'E', '315° no sentido horário.'),
  (2017, 151, NULL, 'A', '7,00.'),
  (2017, 151, NULL, 'B', '7,38.'),
  (2017, 151, NULL, 'C', '7,50.'),
  (2017, 151, NULL, 'D', '8,25.'),
  (2017, 151, NULL, 'E', '9,00.'),
  (2017, 152, NULL, 'A', '![Alternativa A](/midia/enem/2017/q152/f4cd2fd5-8ffc-4cb7-91ae-2c3bd3f73900.webp)'),
  (2017, 152, NULL, 'B', '![Alternativa B](/midia/enem/2017/q152/da408f74-0165-4374-94f7-4efc3ba68756.webp)'),
  (2017, 152, NULL, 'C', '![Alternativa C](/midia/enem/2017/q152/73c9ec1b-6c30-4e0e-8c6a-baf78b10dbb8.webp)'),
  (2017, 152, NULL, 'D', '![Alternativa D](/midia/enem/2017/q152/29e329de-44fe-4da6-8f85-d63e8b31cadd.webp)'),
  (2017, 152, NULL, 'E', '![Alternativa E](/midia/enem/2017/q152/f4376ddd-f5cb-46ff-b7d6-f95ac887e91c.webp)'),
  (2017, 153, NULL, 'A', '2,82.'),
  (2017, 153, NULL, 'B', '3,52.'),
  (2017, 153, NULL, 'C', '3,70.'),
  (2017, 153, NULL, 'D', '4,02.'),
  (2017, 153, NULL, 'E', '4,20.'),
  (2017, 154, NULL, 'A', '1.'),
  (2017, 154, NULL, 'B', '2.'),
  (2017, 154, NULL, 'C', '3.'),
  (2017, 154, NULL, 'D', '4.'),
  (2017, 154, NULL, 'E', '5.'),
  (2017, 155, NULL, 'A', 'Apenas o aluno Y'),
  (2017, 155, NULL, 'B', 'Apenas o aluno Z'),
  (2017, 155, NULL, 'C', 'Apenas os alunos x e y'),
  (2017, 155, NULL, 'D', 'Apenas os alunos x e z'),
  (2017, 155, NULL, 'E', 'Os alunos x, y, z'),
  (2017, 156, NULL, 'A', 'I'),
  (2017, 156, NULL, 'B', 'II'),
  (2017, 156, NULL, 'C', 'III'),
  (2017, 156, NULL, 'D', 'IV'),
  (2017, 156, NULL, 'E', 'V'),
  (2017, 157, NULL, 'A', '3,099.'),
  (2017, 157, NULL, 'B', '3,970.'),
  (2017, 157, NULL, 'C', '4,025.'),
  (2017, 157, NULL, 'D', '4,080.'),
  (2017, 157, NULL, 'E', '4,100.'),
  (2017, 158, NULL, 'A', '100'),
  (2017, 158, NULL, 'B', '400'),
  (2017, 158, NULL, 'C', '1600'),
  (2017, 158, NULL, 'D', '6250'),
  (2017, 158, NULL, 'E', '10000'),
  (2017, 159, NULL, 'A', 'I'),
  (2017, 159, NULL, 'B', 'II'),
  (2017, 159, NULL, 'C', 'III'),
  (2017, 159, NULL, 'D', 'IV'),
  (2017, 159, NULL, 'E', 'V'),
  (2017, 160, NULL, 'A', '15'),
  (2017, 160, NULL, 'B', '30'),
  (2017, 160, NULL, 'C', '108'),
  (2017, 160, NULL, 'D', '360'),
  (2017, 160, NULL, 'E', '972'),
  (2017, 161, NULL, 'A', '1 e 49'),
  (2017, 161, NULL, 'B', '1 e 99'),
  (2017, 161, NULL, 'C', '10 e 10'),
  (2017, 161, NULL, 'D', '25 E 25'),
  (2017, 161, NULL, 'E', '50 E 50'),
  (2017, 162, NULL, 'A', 'Semirreta oblíqua.'),
  (2017, 162, NULL, 'B', 'Semirreta horizontal.'),
  (2017, 162, NULL, 'C', 'Ramo de parábola.'),
  (2017, 162, NULL, 'D', 'Arco de circunferência.'),
  (2017, 162, NULL, 'E', 'Ramo de hipérbole.'),
  (2017, 163, NULL, 'A', '2,25'),
  (2017, 163, NULL, 'B', '3,90'),
  (2017, 163, NULL, 'C', '4,35'),
  (2017, 163, NULL, 'D', '4,40'),
  (2017, 163, NULL, 'E', '4,45'),
  (2017, 164, NULL, 'A', '5/4'),
  (2017, 164, NULL, 'B', '1/4'),
  (2017, 164, NULL, 'C', '4/3'),
  (2017, 164, NULL, 'D', '4/1'),
  (2017, 164, NULL, 'E', '3/4'),
  (2017, 165, NULL, 'A', '0.'),
  (2017, 165, NULL, 'B', '1/2.'),
  (2017, 165, NULL, 'C', '1/5.'),
  (2017, 165, NULL, 'D', '2/15.'),
  (2017, 165, NULL, 'E', '8/35.'),
  (2017, 166, NULL, 'A', 'P(t) = 99 + 21cos(3πt)'),
  (2017, 166, NULL, 'B', 'P(t) = 78 + 42cos(3πt)'),
  (2017, 166, NULL, 'C', 'P(t) = 99 + 21cos(2πt)'),
  (2017, 166, NULL, 'D', 'P(t) = 99 + 21cos(t)'),
  (2017, 166, NULL, 'E', 'P(t) = 78 + 42cos(t)'),
  (2017, 167, NULL, 'A', '5 - √91/2'),
  (2017, 167, NULL, 'B', '10 - √91'),
  (2017, 167, NULL, 'C', '1'),
  (2017, 167, NULL, 'D', '4'),
  (2017, 167, NULL, 'E', '5'),
  (2017, 168, NULL, 'A', '16/3'),
  (2017, 168, NULL, 'B', '31/5'),
  (2017, 168, NULL, 'C', '25/4'),
  (2017, 168, NULL, 'D', '25/3'),
  (2017, 168, NULL, 'E', '75/2'),
  (2017, 169, NULL, 'A', 'X.'),
  (2017, 169, NULL, 'B', 'Y.'),
  (2017, 169, NULL, 'C', 'Z.'),
  (2017, 169, NULL, 'D', 'W.'),
  (2017, 169, NULL, 'E', 'U.'),
  (2017, 170, NULL, 'A', '5 °C'),
  (2017, 170, NULL, 'B', '7 °C'),
  (2017, 170, NULL, 'C', '13 °C'),
  (2017, 170, NULL, 'D', '15 °C'),
  (2017, 170, NULL, 'E', '19 °C'),
  (2017, 171, NULL, 'A', '12, 24 e 36.'),
  (2017, 171, NULL, 'B', '6, 12 e 18.'),
  (2017, 171, NULL, 'C', '2, 4 e 6.'),
  (2017, 171, NULL, 'D', '300, 1200 e 2700.'),
  (2017, 171, NULL, 'E', '600, 2400 e 5400.'),
  (2017, 172, NULL, 'A', '1.'),
  (2017, 172, NULL, 'B', '2.'),
  (2017, 172, NULL, 'C', '4.'),
  (2017, 172, NULL, 'D', '5.'),
  (2017, 172, NULL, 'E', '6.'),
  (2017, 173, NULL, 'A', '20/0,075'),
  (2017, 173, NULL, 'B', '20/0,75'),
  (2017, 173, NULL, 'C', '20/7,5'),
  (2017, 173, NULL, 'D', '20 x 0,075'),
  (2017, 173, NULL, 'E', '20 x 0,75'),
  (2017, 174, NULL, 'A', '8,1%'),
  (2017, 174, NULL, 'B', '8,0%'),
  (2017, 174, NULL, 'C', '7,9%'),
  (2017, 174, NULL, 'D', '7,7%'),
  (2017, 174, NULL, 'E', '7,6%'),
  (2017, 175, NULL, 'A', '![Alternativa A](/midia/enem/2017/q175/76855355-588b-40de-adfa-78c67373b3cd.webp)'),
  (2017, 175, NULL, 'B', '![Alternativa B](/midia/enem/2017/q175/f0b54cb7-a0b0-4661-a2e2-afda4b8d2135.webp)'),
  (2017, 175, NULL, 'C', '![Alternativa C](/midia/enem/2017/q175/b7396163-6b89-41cf-b08b-473d800ef585.webp)'),
  (2017, 175, NULL, 'D', '![Alternativa D](/midia/enem/2017/q175/486162c7-f43b-49a2-9476-dddf8af7bdf4.webp)'),
  (2017, 175, NULL, 'E', '![Alternativa E](/midia/enem/2017/q175/744d3069-d18a-4930-9697-45171bee53b2.webp)'),
  (2017, 176, NULL, 'A', '231.'),
  (2017, 176, NULL, 'B', '431.'),
  (2017, 176, NULL, 'C', '472.'),
  (2017, 176, NULL, 'D', '523.'),
  (2017, 176, NULL, 'E', '672.'),
  (2017, 177, NULL, 'A', 'I.'),
  (2017, 177, NULL, 'B', 'II.'),
  (2017, 177, NULL, 'C', 'III.'),
  (2017, 177, NULL, 'D', 'IV.'),
  (2017, 177, NULL, 'E', 'V.'),
  (2017, 178, NULL, 'A', '64'),
  (2017, 178, NULL, 'B', '56'),
  (2017, 178, NULL, 'C', '49'),
  (2017, 178, NULL, 'D', '36'),
  (2017, 178, NULL, 'E', '28'),
  (2017, 179, NULL, 'A', '0,075'),
  (2017, 179, NULL, 'B', '0,150'),
  (2017, 179, NULL, 'C', '0,325'),
  (2017, 179, NULL, 'D', '0,600'),
  (2017, 179, NULL, 'E', '0,800'),
  (2017, 180, NULL, 'A', '19 h 30 min e 20 h 10 min.'),
  (2017, 180, NULL, 'B', '19 h 20 min e 19 h 30 min.'),
  (2017, 180, NULL, 'C', '19 h 10 min e 19 h 20 min.'),
  (2017, 180, NULL, 'D', '19 h e 19 h 10 min.'),
  (2017, 180, NULL, 'E', '18 h 40 min e 19 h.')
) AS v(ano, numero, lingua, letra, texto)
JOIN questao q ON q.ano = v.ano AND q.numero = v.numero AND q.lingua_estrangeira IS NOT DISTINCT FROM v.lingua
ON CONFLICT DO NOTHING;

-- Conferência: a migration falha (e é desfeita) se alguma linha não encontrou suas chaves.
DO $$
DECLARE
  total_questoes integer := (SELECT COUNT(*) FROM questao WHERE ano = 2017);
  total_alternativas integer := (SELECT COUNT(*) FROM alternativa al JOIN questao q ON q.id = al.questao_id WHERE q.ano = 2017);
BEGIN
  IF total_questoes <> 180 OR total_alternativas <> 900 THEN
    RAISE EXCEPTION 'Carga do ENEM 2017 incompleta: % questões e % alternativas (esperado: 180 e 900)',
      total_questoes, total_alternativas;
  END IF;
END $$;
