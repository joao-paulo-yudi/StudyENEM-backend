-- =============================================================================
-- estudenem · Banco de questões do ENEM 2019 (1ª aplicação, caderno AZUL)
--
-- Gerado automaticamente por backend/tools/enem-import/importar_enem.py.
-- NÃO EDITE MANUALMENTE: altere o importador e gere o arquivo novamente.
-- Executado pela migration CargaEnem2019 (Estudenem.Infrastructure/Persistence/Migrations).
--
-- Fontes:
--   INEP, Microdados do ENEM 2019 (ITENS_PROVA_2019.csv): gabarito oficial, habilidade,
--     parâmetros da TRI e itens desconsiderados.
--   API pública enem.dev: enunciados, alternativas e imagens das questões 6 a 97, 99, 101 a 127 e 129 a 180; 1 a 5 de espanhol.
--   INEP, caderno azul (transcrição em tools/enem-import/transcricoes): questões 98, 100 e 128.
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
  ('CH', 'Filosofia', 'Ética e política'),
  ('CH', 'Sociologia', 'Trabalho e sociedade'),
  ('CH', 'Sociologia', 'Cidadania, Estado e direitos'),
  ('CH', 'Sociologia', 'Tecnologia, mídia e sociedade'),
  ('CN', 'Física', 'Mecânica: movimento e forças'),
  ('CN', 'Física', 'Energia, trabalho e potência'),
  ('CN', 'Física', 'Eletricidade e magnetismo'),
  ('CN', 'Física', 'Ondas, óptica e radiação'),
  ('CN', 'Física', 'Calor e termodinâmica'),
  ('CN', 'Química', 'Modelos atômicos e tabela periódica'),
  ('CN', 'Química', 'Transformações e reações químicas'),
  ('CN', 'Química', 'Materiais, ligações e propriedades'),
  ('CN', 'Química', 'Soluções, ácidos, bases e sais'),
  ('CN', 'Química', 'Oxirredução, eletroquímica e termoquímica'),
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
  ('MT', 'Matemática', 'Sequências e progressões'),
  ('MT', 'Matemática', 'Grandezas, medidas e escalas'),
  ('MT', 'Matemática', 'Geometria plana'),
  ('MT', 'Matemática', 'Geometria espacial'),
  ('MT', 'Matemática', 'Funções'),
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
  ('LC', 2019, 499.9781, 108.0869, 3000, 0.0285, 0.051),
  ('CH', 2019, 501.4886, 112.3102, 3000, 0.0293, 0.0504),
  ('CN', 2019, 501.1448, 113.1038, 3000, 0.0286, 0.0532)
) AS v(area, ano, intercepto, inclinacao, participantes, rmse, erro_maximo)
JOIN area a ON a.sigla = v.area
ON CONFLICT DO NOTHING;

-- Questões (180)
INSERT INTO questao (area_id, disciplina_id, conteudo_id, habilidade_id, ano, numero, dia, lingua_estrangeira,
                     codigo_item_inep, enunciado, gabarito, tri_a, tri_b, tri_c, motivo_exclusao_tri, metodo_classificacao)
SELECT a.id, d.id, c.id, h.id, v.ano, v.numero, v.dia, v.lingua,
       v.codigo_item, v.enunciado, v.gabarito, v.tri_a, v.tri_b, v.tri_c, v.motivo, v.metodo
FROM (VALUES
  -- Questão 1 (espanhol) · LC · Espanhol · Interpretação de texto em língua espanhola · H8
  (2019, 1, 1, 'espanhol', 'LC', 'Espanhol', 'Interpretação de texto em língua espanhola', 8, 96705, '**Adelfos**

Yo soy como las gentes que a mi tierra vinieron — soy de la raza mora, vieja amiga del sol —, que todo lo ganaron y todo lo perdieron. Tengo el alma de nardo del árabe español.

**MACHADO, M.** Disponível em: www.poetasandaluces.com. Acesso em: 22 out. 2015 (fragmento).

Nessa estrofe, o poeta e dramaturgo espanhol Manuel Machado reflete acerca', 'A', 3.62651, 0.79268, 0.1043, NULL, 'habilidade'),
  -- Questão 2 (espanhol) · LC · Espanhol · Interpretação de texto em língua espanhola · H5
  (2019, 2, 1, 'espanhol', 'LC', 'Espanhol', 'Interpretação de texto em língua espanhola', 5, 118222, '**Millennials: Así es la generación que ya no recuerda**  
**cómo era el mundo sin Internet**

Algunos los llaman generación Y, otros “Millennials”, generación del milenio o incluso “Echo Boomers”.  
Nacieron y crecieron en una era de rápido desarrollo de las nuevas tecnologías, y casi no recuerdan cómo era el mundo sin Internet.  
Son idealistas, impacientes y están bien preparados académicamente. Muchos de ellos han tenido oportunidad de viajar por el mundo a una edad temprana,  
de estudiar en las mejores universidades y de trabajar en empresas multinacionales y extranjeras.  
La generación Y se compone de este tipo de personas que quieren todo a la vez. No están dispuestos a soportar un trabajo poco interesante y rutinario, no quieren dejar las cosas buenas para luego. Lo que sí quieren es dejar su huella en la historia, vivir una vida interesante, formar parte de algo grande, crecer y desarrollarse, cambiar el mundo que les rodea, y no solo ganar dinero.

Disponível em: https://actualidad.rt.com. Acesso em: 4 dez. 2018.

O texto aponta características e interesses da “Geração Y”. Nele, a expressão dejar su huella refere-se a um dos desejos dessa geração, que é o de', 'B', 4.32465, 0.4917, 0.2523, NULL, 'habilidade'),
  -- Questão 3 (espanhol) · LC · Espanhol · Interpretação de texto em língua espanhola · H7
  (2019, 3, 1, 'espanhol', 'LC', 'Espanhol', 'Interpretação de texto em língua espanhola', 7, 39016, '**Que hay de cierto en la fábula de la cigarra y la hormiga**

Cuenta una conocida fábula que, tras pasar todo un verano cantando y ociosa, una cigarra se encontró sin alimento y decidió pedir a su vecina, la hormiga algo que llevarse a la boca. Esta le ofreció granos de arroz acompañados de una moraleja: más vale prevenir que lamentar. ¿Merecen su fama de previsoras y afanosas las hormigas? Sin duda. Las hormigas cortadoras de hojas (Atta cephalotes), por ejemplo, son consideradas las primeras agricultoras del planeta, dedicadas a cortar, acarrear e integrar hojas en el jardín de hongos del que se alimentan. Otro dato curioso es que se ha comprobado que, prácticamente en todas las especies de hormigas, las más ancianas asumen trabajos de mayor riesgo. De acuerdo con Dawid Moron de la Universidad de Jagiellonian (Polonia), esto se debe a que es mejor para la colonia sacrificar una vida que está cerca de su fin que a un individuo joven.

En cuanto a las cigarras, no se les puede acusar de perezosas. Lo que sí es cierto es que los machos pasan el verano “cantando” — un sonido que producen con unas membranas llamadas timbales — y encaramados a un árbol, de cuya savia se alimentan.

**Disponível em:** www.muyinteresante.es.  
Acesso em: 31 out. 2012 (adaptado).

A fábula é um gênero de ampla divulgação frequentemente revisitado com diversos objetivos. No texto, a fábula A cigarra e a formiga é retomada para', 'C', 3.76151, 0.92828, 0.14061, NULL, 'habilidade'),
  -- Questão 4 (espanhol) · LC · Espanhol · Interpretação de texto em língua espanhola · H8
  (2019, 4, 1, 'espanhol', 'LC', 'Espanhol', 'Interpretação de texto em língua espanhola', 8, 118167, '**Empanada  
**

Overa en bayo claro,

vaquilla echada,

eres del vino tinto la camarada.

\[…\]

Vienes llena de pino,

cebolla y carne,

con pasas, huevo duro,

y aliño de hambre.

Con el primer mordisco

por una oreja,

se abre tu boca ardiente

como sorpresa.

Te la lleno de pebre

quedas picante

si te beso muy fuerte,

no me reclames.

Busco, loco, en tu vientre,

delicia oscura,

la traición exquisita

de tu aceituna.

\[…\]

Y repite el ataque

por andanadas:

Nadie queda con hambre

si hay empanadas.

**ANTRIX, J.** Disponível em: http://versado-en-la-cocina.blogspot.com.  
Acesso em: 8 dez. 2018 (fragmento).

A gastronomia é uma das formas de expressão cultural de um povo. Nesse poema, ao personificar as empanadas, o escritor chileno Antrix', 'A', 2.4633, 0.48099, 0.09893, NULL, 'habilidade'),
  -- Questão 5 (espanhol) · LC · Espanhol · Interpretação de texto em língua espanhola · H6
  (2019, 5, 1, 'espanhol', 'LC', 'Espanhol', 'Interpretação de texto em língua espanhola', 6, 48558, '**El Hombre Electrónico**

¿Cuántas veces has cambiado de móvil? ¿Cuántos ordenadores has tenido ya? ¿Tienes cámara digital, IPOD, Nintendo Wii y televisión de pantalla de plasma? Ordenadores, teléfonos móviles, GPS, walkmans, televisiones, lavadoras, tostadores, aspiradores y un larguísimo etcétera. Todos usamos aparatos eléctricos que tarde o temprano se convertirán en residuos. El Hombre Electrónico mide 7 metros de altura y pesa 3,3 toneladas. Es una escultura hecha con la cantidad de residuos eléctricos y electrónicos que un ciudadano medio (en el Reino Unido) tirará a la basura a lo largo de su vida, si se sigue consumiendo este tipo de productos al ritmo actual. El Hombre Electrónico ha sido diseñado por el escultor Paul Bomini con objetivo de aumentar la conciencia de los ciudadanos a la hora de consumir aparatos eléctricos. Esta campaña parte de la base de que todos compramos aparatos electrónicos como herramientas de trabajo u ocio, pero haciéndonos unas cuantas preguntas podemos inducir cambios en nuestro comportamiento que beneficiarán al medio ambiente, otras personas y a nosotros mismos: ¿Tienes algún aparato eléctrico o electrónico que no necesitas? ¿Podrías ser más responsable a la hora de comprar un nuevo producto electrónico? ¿Podrías reciclar o reparar estos productos una vez que se han quedado obsoletos o se han roto? ¿Intentas ahorrar energia en tu vida diaria?

**Disponível em:** www.verdecito.es. Acesso em: 20 fev. 2009 (adaptado).

Considerando a necessidade de assumir uma conduta mais responsável com o meio ambiente, Paul Bomini criou a escultura O homem eletrônico para', 'D', 2.74411, 0.68157, 0.13769, NULL, 'habilidade'),
  -- Questão 6 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H3
  (2019, 6, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 3, 86563, '![](/midia/enem/2019/q006/cec1fc23-8701-42af-93d4-d1ca5aef4495.webp)

**Disponível em:** http://palavrastempoder.org. Acesso em: 20 abr. 2015

Pela análise do conteúdo, constata-se que essa campanha publicitária tem como função social', 'B', 0.92314, 1.22467, 0.09006, NULL, 'habilidade'),
  -- Questão 7 · LC · Língua Portuguesa · Texto argumentativo e intencionalidade · H24
  (2019, 7, 1, NULL, 'LC', 'Língua Portuguesa', 'Texto argumentativo e intencionalidade', 24, 118161, 'Um amor desse  
Era 24 horas lado a lado  
Um radar na pele, aquele sentimento alucinado  
Coração batia acelerado  
Bastava um olhar pra eu entender  
Que era hora de me entregar pra você  
Palavras não faziam falta mais  
Ah, só de lembrar do seu perfume  
Que arrepio, que calafrio  
Que o meu corpo sente  
Nem que eu queira, eu te apago da minha mente  
Ah, esse amor  
Deixou marcas no meu corpo  
Ah, esse amor  
Só de pensar, eu grito, eu quase morro

**AZEVEDO, N.; LEÃO, W.; QUADROS, R.** _Coração pede socorro_.  
Rio de Janeiro: Som Livre, 2018 (fragmento).

Essa letra de canção foi composta especialmente para uma campanha de combate à violência contra as mulheres, buscando conscientizá-las acerca do limite entre relacionamento amoroso e relacionamento abusivo. Para tanto, a estratégia empregada na letra é a', 'C', 1.77698, 0.04697, 0.05812, NULL, 'habilidade'),
  -- Questão 8 · LC · Língua Portuguesa · Texto argumentativo e intencionalidade · H23
  (2019, 8, 1, NULL, 'LC', 'Língua Portuguesa', 'Texto argumentativo e intencionalidade', 23, 118147, 'Meu caro Sherlock Holmes, algo horrível aconteceu às três da manhã no Jardim Lauriston. Nosso homem que estava na vigia viu uma luz às duas da manhã saindo de uma casa vazia. Quando se aproximou, encontrou a porta aberta e, na sala da frente, o corpo de um cavalheiro bem vestido. Os cartões que estavam em seu bolso tinham o nome de Enoch J. Drebber, Cleveland, Ohio, EUA. Não houve assalto e nosso homem não conseguiu encontrar algo que indicasse como ele morreu. Não havia marcas de sangue, nem feridas nele. Não sabemos como ele entrou na casa vazia. Na verdade, todo assunto é um quebra-cabeça sem fim. Se puder vir até a casa seria ótimo, se não, eu lhe conto os detalhes e gostaria muito de saber sua opinião. Atenciosamente, Tobias Gregson.

**DOYLE, A. C.** _Um estudo em vermelho_. Cotia: Pé de Letra, 2017

Considerando o objetivo da carta de Tobias Gregson, a sequência de enunciados negativos presente nesse texto tem a função de', 'B', 1.41373, -0.17071, 0.01187, NULL, 'habilidade'),
  -- Questão 9 · LC · Educação Física · Práticas corporais e cultura corporal · H9
  (2019, 9, 1, NULL, 'LC', 'Educação Física', 'Práticas corporais e cultura corporal', 9, 118118, '**Mídias: aliadas ou inimigas da educação física escolar?**

No caso do esporte, a mediação efetuada pela câmera de TV construiu uma nova modalidade de consumo: o esporte telespetáculo, realidade textual relativamente autônoma face à prática “real” do esporte, construída pela codificação e mediação dos eventos esportivos efetuados pelo enquadramento, edição das imagens e comentários, interpretando para o espectador o que ele está vendo. Esse fenômeno tende a valorizar a forma em relação ao conteúdo, e para tal faz uso privilegiado da linguagem audiovisual com ênfase na imagem cujas possibilidades são levadas cada vez mais adiante, em decorrência dos avanços tecnológicos. Por outro lado, a narração esportiva propõe uma concepção hegemônica de esporte: esporte é esforço máximo, busca da vitória, dinheiro… O preço que se paga por sua espetacularização é a fragmentação do fenômeno esportivo. A experiência global do ser-atleta é modificada: a sociabilização no confronto e a ludicidade não são vivências privilegiadas no enfoque das mídias, mas as eventuais manifestações de violência, em partidas de futebol, por exemplo, são exibidas e reexibidas em todo o mundo.

**BETTI, M**. _Motriz_, n. 2, jul.-dez. 2001 (adaptado).

A reflexão trazida pelo texto, que aborda o esporte telespetáculo, está fundamentada na', 'A', 3.00154, 0.66248, 0.15753, NULL, 'habilidade'),
  -- Questão 10 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H2
  (2019, 10, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 2, 118215, '![](/midia/enem/2019/q010/ae918ab7-0af8-4aba-a19e-2ea912322846.webp)

Essa campanha se destaca pela maneira como utiliza a linguagem para conscientizar a sociedade da necessidade de se acabar com o bullying. Tal estratégia está centrada no(a)', 'A', 3.60176, 0.95343, 0.15078, NULL, 'habilidade'),
  -- Questão 11 · LC · Educação Física · Práticas corporais e cultura corporal · H11
  (2019, 11, 1, NULL, 'LC', 'Educação Física', 'Práticas corporais e cultura corporal', 11, 118207, '**Esporte e cultura: análise acerca da esportivização de práticas corporais nos jogos indígenas**

Nos Jogos dos Povos Indígenas, observa-se que as práticas corporais realizadas envolvem elementos tradicionais (como as pinturas e adornos corporais) e modernos (como a regulamentação, a fiscalização e a padronização). O arco e flecha e a lança, por exemplo, são instrumentos tradicionalmente utilizados para a caça e a defesa da comunidade na aldeia. Na ocasião do evento, esses artefatos foram produzidos pela própria etnia, porém sua estruturação como “modalidade esportiva” promoveu uma semelhança entre as técnicas apresentadas, com o sentido único da competição.

**ALMEIDA, A. J. M.**; **SUASSUNA, D. M. F. A**. _Pensar a prática_, n. 1, jan.-abr. 2010 (adaptado)

A relação entre os elementos tradicionais e modernos nos Jogos dos Povos Indígenas desencadeou a', 'D', 1.28486, 0.98541, 0.11899, NULL, 'habilidade'),
  -- Questão 12 · LC · Língua Portuguesa · Texto argumentativo e intencionalidade · H23
  (2019, 12, 1, NULL, 'LC', 'Língua Portuguesa', 'Texto argumentativo e intencionalidade', 23, 118170, '![](/midia/enem/2019/q012/cbc6cd51-59ad-446d-823e-2bd9c979d5a1.webp)

**TEXTO II**

**Quadrinista surda faz sucesso na CCXP com narrativas silenciosas**

A área de artistas independentes da Comic Con Experience (CCXP) deste ano é a maior da história do evento geek, são mais de 450 quadrinistas e ilustradores no Artists’ Alley.

E a diversidade vai além do estilo das HQ. Em uma das mesas na fila F, senta a quadrinista com deficiência auditiva Ju Loyola, com suas histórias que classifica como “narrativas silenciosas”. São histórias que podem ser compreendidas por crianças e adultos, e pessoas de qualquer nacionalidade, pelo simples motivo de não terem uma única palavra.

A artista não escreve roteiros convencionais para suas obras. Sua experiência de ter que entender a comunicação pelo que vê faz com que ela se identifique muito mais com o que observa do que com o que as pessoas dizem.

E basta folhear suas obras que fica claro que elas não são histórias em quadrinhos que perderam as palavras, mas sim que ganharam uma nova perspectiva.

**Disponível em:** https://catracalivre.com.br. Acesso em: 8 dez. 2018 (adaptado).

O Texto I exemplifica a obra de uma artista surda, que promove uma experiência de leitura inovadora, divulgada no Texto II. Independentemente de seus objetivos, ambos os textos', 'D', 1.60663, 0.41552, 0.00227, NULL, 'habilidade'),
  -- Questão 13 · LC · Literatura · Texto literário e contexto de produção · H15
  (2019, 13, 1, NULL, 'LC', 'Literatura', 'Texto literário e contexto de produção', 15, 90165, 'HELOÍSA: Faz versos?

PINOTE: Sendo preciso… Quadrinhas… Acrósticos… Sonetos… Reclames.

HELOÍSA: Futuristas?

PINOTE: Não senhora! Eu já fui futurista. Cheguei a acreditar na independência… Mas foi uma tragédia! Começaram a me tratar de maluco. A me olhar de esguelha. A não me receber mais. As crianças choravam em casa. Tenho três filhos. No jornal também não pagavam, devido à crise. Precisei viver de bicos. Ah! Reneguei tudo. Arranjei aquele instrumento (Mostra a faca) e fiquei passadista.

**ANDRADE, O.** _O rei da vela_. São Paulo: Globo, 2003.

O fragmento da peça teatral de Oswald de Andrade ironiza a reação da sociedade brasileira dos anos 1930 diante de determinada vanguarda europeia. Nessa visão, atribui-se ao público leitor uma postura', 'B', 3.81799, 0.97593, 0.19228, NULL, 'habilidade'),
  -- Questão 14 · LC · Literatura · Texto literário e contexto de produção · H16
  (2019, 14, 1, NULL, 'LC', 'Literatura', 'Texto literário e contexto de produção', 16, 118232, 'A viagem
Que coisas devo levar
nesta viagem em que partes?
As cartas de navegação só servem
a quem fica.
Com que mapas desvendar
um continente
que falta?
Estrangeira do teu corpo
tão comum
quantas línguas aprender
para calar-me?
Também quem fica
procura
um oriente.
Também
a quem fica
cabe uma paisagem nova
e a travessia insone do desconhecido
e a alegria difícil da descoberta.
O que levas do que fica,
o que, do que levas, retiro?
MARQUES, A. M. In: SANT’ANNA, A (Org.).
Rua Aribau. Porto Alegre: Tag, 2018
 

A viagem e a ausência remetem a um repertório poético tradicional. No poema, a voz lírica dialoga com essa tradição, repercutindo a', 'E', 0.78671, 1.66055, 0.07838, NULL, 'habilidade'),
  -- Questão 15 · LC · Língua Portuguesa · Gêneros textuais e funções da linguagem · H19
  (2019, 15, 1, NULL, 'LC', 'Língua Portuguesa', 'Gêneros textuais e funções da linguagem', 19, 118174, 'O Instituto de Arte de Chicago disponibilizou para visualização on-line, compartilhamento ou download (sob licença Creative Commons), 44 mil imagens de obras de arte em altíssíma resolução, além de livros, estudos e pesquisas sobre a história da arte.
Para o historiador da arte, Bendor Grosvenor, o sucesso das coleções on-line de acesso aberto, além de democratizar a arte, vem ajudando a formar um novo público museológico. Grosvenor acredita que quanto mais pessoas forem expostas à arte on-line, mais visitas pessoais acontecerão aos museus.
A coleção está disponível em seis categorias: paisagens urbanas, impressionismo, essenciais, arte africana, moda e animais. Também é possível pesquisar pelo nome da obra, estilo, autor ou período. Para navegar pela imagem em alta definição, basta clicar sobre ela e utilizar a ferramenta de zoom. Para fazer o download, disponível para obras de domínio público, é preciso utilizar a seta localizada do lado inferior direito da imagem.
Disponível em: www.revistabula.com. Acesso em: 5 dez. 2018 (adaptado).
 
A função da linguagem que predomina nesse texto se caracteriza por', 'C', 3.99087, 0.86875, 0.1868, NULL, 'habilidade'),
  -- Questão 16 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H1
  (2019, 16, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 1, 76167, 'Ed Mort só vai Mort.
Ed Mort. Detetive particular. Está na plaqueta. Tenho um escritório numa galeria de Copacabana entre um fliperama e uma loja de carimbos. Dá só para o essencial, um telefone mudo e um cinzeiro. Mas insisto numa mesa e numa cadeira. Apesar do protesto das baratas. Elas não vencerão. Comprei um jogo de máscaras. No meu trabalho o disfarce é essencial. Para escapar dos credores. Outro dia entrei na sala e vi a cara do King Kong andando pelo chão. As baratas estavam roubando as máscaras. Espisoteei meia dúzia. As outras atacaram a mesa. Consegui salvar a minha Bic e o jornal. O jornal era novo, tinha só uma semana. Mas elas levaram a agenda. Saí ganhando. A agenda estava em branco. Meu último caso fora com a funcionária do Erótica, a primeira ótica da cidade com balconista topless. Acabara mal. Mort. Ed Mort. Está na plaqueta.
VERISSIMO, L. F. Ed Mort: todas as histórias. Porto Alegre: L&PM, 1997 (adaptado).
 
Nessa crônica, o efeito de humor é basicamente construído por uma', 'D', 1.82086, 0.2283, 0.00715, NULL, 'habilidade'),
  -- Questão 17 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H30
  (2019, 17, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 30, 68624, '**Os tipos cheios de si**

O difícil é encontrar quem nunca cruzou com (ou se passou por) um desses on-line.

![](/midia/enem/2019/q017/e0118f53-9f2d-472e-b5ff-8fe239c78125.webp)

Disponível em: http://epoca.globo.com. Acesso em: 20 mar. 2014.

De acordo com esse infográfico, as redes sociais estimulam diferentes comportamentos dos usuários que revelam', 'A', 1.7516, -0.24965, 0.17322, NULL, 'habilidade'),
  -- Questão 18 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H28
  (2019, 18, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 28, 96525, 'O que é software livre
Software livre é qualquer programa de computador construído de forma colaborativa, via internet, por uma comunidade internacional de desenvolvedores indepen – dentes. São centenas de milhares de hackers, que negam sua associação com os “violadores de segurança”. Esses desenvolvedores de software se recusam a reconhecer o significado pejorativo do termo e continuam usando a palavra hacker para indicar “alguém que ama programar e que gosta de ser hábil e engenhoso”. Além disso, esses programas são entregues à comunidade com o código fonte aberto e disponível, permitindo que a ideia original possa ser aperfeiçoada e devolvida novamente à comunidade. Nos programas convencionais, o código de programação é secreto e de propriedade da empresa que o desenvolveu, sendo quase impossível decifrar a programação.
O que está em jogo é o controle da inovação tecnológica. Software livre é uma questão de liberdade de expressão e não apenas uma relação econômica. Hoje existem milhares de programas alternativos construídos dessa forma e uma comunidade de usuários com milhões de membros no mundo.
BRANCO, M. Software livre e desenvolvimento social e econômico. In: CASTELLS, M.; CARDOSO, G. (Org). A sociedade em rede: do conhecimento à ação política. Lisboa: Imprensa Nacional, 2005 (adaptado).
 
A criação de softwares livres contribui para a produção do conhecimento na sociedade porque', 'A', 3.89027, 0.76252, 0.11963, NULL, 'habilidade'),
  -- Questão 19 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H28
  (2019, 19, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 28, 89317, 'Expostos na web desde a gravidez
Mais da metade das mães e um terço dos pais ouvidos em uma pesquisa sobre compartilhamento paterno em mídias sociais discutem nas redes sociais sobre a educação dos filhos. Muitos são pais e mães de primeira viagem, frutos da geração Y (que nasceu junto com a internet) e usam esses canais para saberem que não estão sozinhos na empreitada de educar uma criança. Há, contudo, um risco no modo como as pessoas estão compartilhando essas experiências. É a chamada exposição parental exagerada, alertam os pesquisadores.
De acordo com os especialistas no assunto, se você compartilha uma foto ou video do seu filho pequeno fazendo algo ridículo, por achar engraçadinho, quando a criança tiver seus 11, 12 anos, pode se sentir constrangida. A autoconsciência vem com a idade.
A exibição da privacidade dos filhos começa a assumir uma característica de linha do tempo e eles não participaram da aprovação ou recusa quanto à veiculação desses conteúdos. Assim, quando a criança cresce, sua privacidade pode já estar violada.
OTONI, A. C. O Globo, 31 mar. 2015 (adaptado).
Sobre o compartilhamento parental excessivo em mídias sociais, o texto destaca como impacto o(a)', 'E', 3.23142, -0.1884, 0.16189, NULL, 'habilidade'),
  -- Questão 20 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H30
  (2019, 20, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 30, 86496, 'O projeto DataViva consiste na oferta de dados oficiais sobre exportações, atividades econômicas, localidades e ocupações profissionais de todo o Brasil. Num primeiro momento, o DataViva construiu uma ferramenta que permitia a análise da economia mineira embasada por essa perspectiva metodológica complexa e diversa. No entanto, diante das possibilidades oferecidas pelas bases de dados trabalhadas, a plataforma evoluiu para um sistema mais completo. De maneira interativa e didática, o usuário é guiado por meio das diversas formas de navegação dos aplicativos. Além de informações sobre os produtos exportados, bem como acerca do volume das exportações em cada um dos estados e municípios do País, em poucos cliques, o interessado pode conhecer melhor o perfil da população, o tipo de atividade desenvolvida, as ocupações formais e a média salarial por categoria.
MANTOVANI. C. A. Guardião de informações. Minas faz Ciência. n. 58. jun.-jul.-ago 2014 (adaptado).
Entre as novas possibilidades promovidas pelo desenvolvimento de novas tecnologias, o texto destaca a', 'C', 2.30147, 0.21937, 0.08452, NULL, 'habilidade'),
  -- Questão 21 · LC · Literatura · Texto literário e contexto de produção · H17
  (2019, 21, 1, NULL, 'LC', 'Literatura', 'Texto literário e contexto de produção', 17, 118256, 'Menina
A máquina de costura avançava decidida sobre o pano, Que bonita que a mãe era, com os alfinetes na boca. Gostava de olhá-la calada, estudando seus gestos, enquanto recortava retalhos de pano com a tesoura. Interrompia às vezes seu trabalho, era quando a mãe precisava da tesoura. Admirava o jeito decidido da mãe ao cortar pano, não hesitava nunca, nem errava. A mãe sabia tanto! Tita chamava-a de ( ) como quem diz ( ). Tentava não pensar as palavras, mas sabia que na mesma hora da tentativa tinha-as pensado. Oh, tudo era tão difícil. A mãe saberia o que ela queria perguntar-lhe intensamente agora quase com fome depressa depressa antes de morrer, tanto que não se conteve e — Mamãe, o que é desquitada? — atirou rápida com uma voz sem timbre. Tudo ficou suspenso, se alguém gritasse o mundo acabava ou Deus aparecia — sentia Ana Lúcia. Era muito forte aquele instante, forte demais para uma menina, a mãe parada com a tesoura no ar, tudo sem solução podendo desabar a qualquer pensamento, a máquina avançando desgo – vernada sobre o vestido de seda brilhante espalhando luz luz luz.
ÂNGELO. I. Menina. In: A face horrível. São Paulo: Lazuli, 2017.
 
Escrita na década de 1960, a narrativa põe em evidência uma dramaticidade centrada na', 'D', 1.92141, 1.54986, 0.12387, NULL, 'habilidade'),
  -- Questão 22 · LC · Literatura · Texto literário e contexto de produção · H16
  (2019, 22, 1, NULL, 'LC', 'Literatura', 'Texto literário e contexto de produção', 16, 118306, '**Uma ouriça**

Se o de longe esboça lhe chegar perto,

se fecha (convexo integral de esfera),

se eriça (bélica e multiespinhenta):

e, esfera e espinho, se ouriça à espera.

Mas não passiva (como ouriço na loca);

nem só defensiva (como se eriça o gato);

sim agressiva (como jamais o ouriço),

do agressivo capaz de bote, de salto

(não do salto para trás, como o gato):

daquele capaz de salto para o assalto.

Se o de longe lhe chega em (de longe),

de esfera aos espinhos, ela se desouriça.

Reconverte: o metal hermético e armado

na carne de antes (côncava e propícia),

e as molas felinas (para o assalto),

nas molas em espiral (para o abraço).

**MELO NETO, J. C.** _A educação pela pedra_. Rio de Janeiro:  
Nova Fronteira, 1997.

Com apuro formal, o poema tece um conjunto semântico que metaforiza a atitude feminina de', 'A', 2.85223, 1.042, 0.12609, NULL, 'habilidade'),
  -- Questão 23 · LC · Língua Portuguesa · Texto argumentativo e intencionalidade · H21
  (2019, 23, 1, NULL, 'LC', 'Língua Portuguesa', 'Texto argumentativo e intencionalidade', 21, 118264, '![](/midia/enem/2019/q023/8bf66e27-d571-42d2-8e89-6c219f136985.webp)

Nesse cartaz, o uso da imagem do calçado aliada ao texto verbal tem o objetivo de', 'E', 1.88081, 0.20842, 0.03365, NULL, 'habilidade'),
  -- Questão 24 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H1
  (2019, 24, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 1, 89550, '**Blues da piedade**

Vamos pedir piedade  
Senhor, piedade  
Pra essa gente careta e covarde  
Vamos pedir piedade  
Senhor, piedade  
Lhes dê grandeza e um pouco de coragem

**CAZUZA.** _Cazuza: o poeta não morreu_. Rio de Janeiro:  
Universal Music, 2000 (fragmento).

Todo gênero apresenta elementos constitutivos que condicionam seu uso em sociedade. A letra de canção identifica-se com o gênero ladainha, essencialmente, pela utilização da sequência textual', 'C', 3.10874, 0.76811, 0.16616, NULL, 'habilidade'),
  -- Questão 25 · LC · Artes · Produção e recepção de textos artísticos · H14
  (2019, 25, 1, NULL, 'LC', 'Artes', 'Produção e recepção de textos artísticos', 14, 14169, 'Com o enredo que homenageou o centenário do Rei do Baião, Luiz Gonzaga, a Unidos da Tijuca foi coroada no Carnaval 2012.  
A penúltima escola a entrar na Sapucaí, na segunda noite de desfiles, mergulhou no universo do cantor e compositor brasileiro e trouxe a cultura nordestina com criatividade para a Avenida, com o enredo _O dia em que toda a realeza desembarcou na Avenida para coroar o Rei Luiz do Sertão_.

Disponível em: www.cultura.rj.gov.br.  
Acesso em: 15 maio 2012 (adaptado).

A notícia relata um evento cultural que marca a', 'B', 3.00635, 1.13504, 0.10103, NULL, 'habilidade'),
  -- Questão 26 · LC · Língua Portuguesa · Texto argumentativo e intencionalidade · H22
  (2019, 26, 1, NULL, 'LC', 'Língua Portuguesa', 'Texto argumentativo e intencionalidade', 22, 118235, '**TEXTO I**

O Estatuto do Idoso completou 15 anos em 2018 e 56 no primeiro semestre o Disque 100 recebeu 16 mil denúncias de violacão de direitos dos idosos em todo o País.

Para especialistas da área, o aumento no número de denúncias pode ser consequência do encorajamento dos mais velhos na busca pelos direitos. Mas também pode refletir uma onda crescente de violência na sociedade e dentro das próprias famílias.

Políticas públicas mais eficazes no atendimento ao idoso são o mínimo que um país deve estabelecer. O Brasil está ficando para trás e é preciso levar em consideração que o País envelhece (tendência mundial) sem estar preparado para arcar com os desafios, como criar uma rede de proteção, preparar os serviços de saúde pública e dar suporte às famílias que precisam cuidar de seus idosos dependentes,

Disponível em: www.folhadelondrina.com.br. Acesso em: 9 dez. 2018 (adaptado).

**TEXTO II**

![](/midia/enem/2019/q026/80aa97e4-a160-4160-9ac9-ebd2e754e774.webp)

Disponível em: www.brasil.gov.br. Acesso em: 9 dez. 2018.

Na comparação entre os textos, conclui-se que as regras do Estatuto do Idoso', 'E', 1.44895, 1.42761, 0.14063, NULL, 'habilidade'),
  -- Questão 27 · LC · Educação Física · Práticas corporais e cultura corporal · H10
  (2019, 27, 1, NULL, 'LC', 'Educação Física', 'Práticas corporais e cultura corporal', 10, 118117, 'Educação para a saúde mediante programas de educação física escolar
A educação para a saúde deverá ser alcançada mediante interação de ações que possam envolver o próprio homem mediante suas atitudes frente às exigências ambientais representadas pelos hábitos alimentares, estado de estresse, opções de lazer, atividade física, agressões climáticas etc. Dessa forma, parece evidente que o estado de ser saudável não é algo estático. Pelo contrário, torna-se necessário adquirí-lo e construílo de forma indivi dua lizada constantemente ao longo de toda a vida, apontando para o fato de que saúde é educável e, portanto, deve ser tratada não apenas com base em referenciais de natureza biológica e higienista, mas sobretudo em um contexto didático-pedagógico.
GUEDES, D. P. Motriz, n. 1, 1999.
A educação para a saúde pressupõe a adoção de comportamentos com base na interação de fatores relacionados à', 'C', 2.52418, 0.19306, 0.22915, NULL, 'habilidade'),
  -- Questão 28 · LC · Literatura · Texto literário e contexto de produção · H16
  (2019, 28, 1, NULL, 'LC', 'Literatura', 'Texto literário e contexto de produção', 16, 118278, 'Os subúrbios do Rio de Janeiro foram a primeira coisa a aparecer no mundo, antes mesmo dos vulcões e dos cachalotes, antes de Portugal invadir, antes do  
Getúlio Vargas mandar construir casas populares. O bairro do Queím, onde nasci e cresci, é um deles. Aconchegado entre o Engenho Novo e Andaraí, foi feito daquela argila primordial, que se aglutinou em diversos formatos: cães soltos, moscas e morros, uma estação de trem, amendoeiras e barracos e sobrados, botecos e arsenais de guerra, armarinhos e bancas de jogo do bicho e um terreno enorme reservado para o cemitério. Mas tudo ainda estava vazio: faltava gente.  
Não demorou. As ruas juntaram tanta poeira que o homem não teve escolha a não ser passar a existir, para varrê-las. À tardinha, sentar na varanda das casas e reclamar da pobreza, falar mal dos outros e olhar para as calçadas encardidas de sol, os ônibus da volta do trabalho sujando tudo de novo.

**HERINGER, V.** _O amor dos homens avulsos_.  
São Paulo: Cia. das Letras, 2016.

Traçando a gênese simbólica de sua cidade, o narrador imprime ao texto um sentido estético fundamentado na', 'B', 2.48291, 1.15452, 0.08973, NULL, 'habilidade'),
  -- Questão 29 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H30
  (2019, 29, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 30, 59976, 'A rede é, antes de tudo, um instrumento de comunicação entre pessoas, um laço virtual em que as comunidades auxiliam seus membros a aprender o que querem saber. Os dados não representam senão a matéria-prima de um processo intelectual e social vivo, altamente elaborado. Enfim, toda inteligência coletiva do mundo jamais dispensará a inteligência pessoal, o esforço individual e o tempo necessário para aprender, pesquisar, avaliar e integrar-se a diversas comunidades, sejam elas virtuais ou não. A rede jamais pensará em seu lugar, fique tranquilo.

**LÉVY, P.** _A máquina universo: criação, cognição e cultura_  
_informática._ Porto Alegre: Artmed, 1998.

No contexto das novas tecnologias de informação e comunicação, a circulação de saberes depende da', 'C', 3.49523, 0.62543, 0.17905, NULL, 'habilidade'),
  -- Questão 30 · LC · Língua Portuguesa · Gêneros textuais e funções da linguagem · H20
  (2019, 30, 1, NULL, 'LC', 'Língua Portuguesa', 'Gêneros textuais e funções da linguagem', 20, 23833, '**TEXTO I**

**Estratos**

Na passagem de uma língua para outra, algo sempre permanece, mesmo que não haja ninguém para se lembrar desse algo. Pois um idioma retém em si mais memórias que os seus falantes e, como uma chapa mineral marcada por camadas de uma história mais antiga do que aquela dos seres viventes, inevitavelmente carrega em si a impressão das eras pelas quais passou. Se as “línguas são arquivos da história”, elas carecem de livros de registro e catálagos. Aquilo que contêm pode apenas ser consultado em parte, fornecendo ao pesquisador menos os elementos de uma biografia do que um estudo geológico de uma sedimentação realizada em um período sem começo ou sem fim definido.

**HELLER-ROAZEN, D**. _Ecolalias: sobre o esquecimento das línguas_. Campinas: Unicamp, 2010.

**TEXTO II**

Na reflexão gramatical dos séculos XVI e XVII, a influência árabe aparece pontualmente, e se reveste sobretudo de item bélico fundamental na atribuição de rudeza aos idiomas português e castelhano por seus respectivos detratores. Parecer com o árabe, assim, é uma acusação de dessemelhança com o latim.

**SOUZA, M. P**. _Linguística histórica_. Campinas: Unicamp, 2006.

Relacionando-se as ideias dos textos a respeito da história e memória das línguas, quanto à formação da língua portuguesa, constata-se que', 'C', 3.34117, 0.44968, 0.20117, NULL, 'habilidade'),
  -- Questão 31 · LC · Artes · Produção e recepção de textos artísticos · H12
  (2019, 31, 1, NULL, 'LC', 'Artes', 'Produção e recepção de textos artísticos', 12, 81992, '![](/midia/enem/2019/q031/a6382a77-122a-4202-8123-9f9e5e2b8cc1.webp)

Na obra Cabeça de touro, o material descartado torna-se objeto de arte por meio da', 'D', 3.58061, 0.76482, 0.09494, NULL, 'habilidade'),
  -- Questão 32 · LC · Língua Portuguesa · Texto argumentativo e intencionalidade · H24
  (2019, 32, 1, NULL, 'LC', 'Língua Portuguesa', 'Texto argumentativo e intencionalidade', 24, 32261, '**Emagrecer sem exercício?**

_Hormônio aumenta a esperança de perder gordura sem sair do sofá. A solução viria em cápsulas._

     O sonho dos sedentários ganhou novo aliado. Um estudo publicado na revista científica Nature, em janeiro, sugere que é possivel modificar a gordura corporal sem fazer exercício. Pesquisadores do Dana-Farber Cancer Institute e da Escola de Medicina de Harvard, nos EUA, isolaram em laboratório a irisina, hormônio naturalmente produzido pelas células musculares durante os exercícios aeróbicos, como caminhada, corrida ou pedalada. A substância foi aplicada em ratos e agiu como se eles tivessem se exercitado, inclusive com efeito protetor contra o diabetes.

     O segredo foi a conversão de gordura branca – aquela que estoca energia inerte e estraga nossa silhueta – em marrom. Mais comum em bebês, e praticamente inexistente em adultos, esse tipo de gordura serve para nos aquecer. E, nesse processo, gasta uma energia tremenda. Como efeito colateral, afinaria nossa silhueta.

     A expectativa é que, se o hormônio funcionar da mesma forma em humanos, surja em breve um novo medicamento para emagrecer. Mas ele estaria longe de substituir por completo os benefícios da atividade física. “Possivelmente existem muitos outros hormônios musculares liberados durante o exercício e ainda não descobertos”, diz o fisiologista Paul Coen, professor assistente da Universidade de Pittsburgh, nos EUA. A irisina não fortalece os músculos, por exemplo. E para ficar com aquele tríceps de fazer inveja só o levantamento de controle remoto não daria conta.

LIMA, F. **Galileu.** São Paulo, n. 248, mar. 2012

Para convencer o leitor de que o exercício físico é importante, o autor usa a estratégia de divulgar que', 'E', 4.49928, 0.23211, 0.20659, NULL, 'habilidade'),
  -- Questão 33 · LC · Literatura · Texto literário e contexto de produção · H15
  (2019, 33, 1, NULL, 'LC', 'Literatura', 'Texto literário e contexto de produção', 15, 118260, 'Inverno! Inverno! Inverno!

     Tristes nevoeiros, frios negrumes da longa treva boreal, descampados de gelo cujo limite escapa-nos sempre, desesperadamente, para lá do horizonte, perpétua solidão inóspita, onde apenas se ouve a voz do vento que passa uivando como uma legião de lobos, através da cidade de catedrais e túmulos de cristal na planície, fantasmas que a miragem povoam e animam, tudo isto: decepções, obscuridade, solidão, desespero e a hora invisível que passa como o vento, tudo isto é o frio inverno da vida.

     Há no espírito o luto profundo daquele céu de bruma dos lugares onde a natureza dorme por meses, à espera do sol avaro que não vem.

POMPEIA, R. **Canções sem metro.** Campinas: Unicamp, 2013

Reconhecido pela linguagem impressionista, Raul Pompeia desenvolveu-a na prosa poética, em que se observa', 'E', NULL, NULL, NULL, 'Parâmetros não convergiram na calibração: item desconsiderado pelo INEP no cálculo da nota', 'habilidade'),
  -- Questão 34 · LC · Língua Portuguesa · Variação linguística e norma-padrão · H26
  (2019, 34, 1, NULL, 'LC', 'Língua Portuguesa', 'Variação linguística e norma-padrão', 26, 118134, 'Antes de Roma ser fundada, as colinas de Alba eram ocupadas por tribos latinas, que dividiam o ano de acordo com seus deuses. Os romanos adaptaram essa estrutura. No principio dessa civilização o ano tinha dez meses e começava por Martius (atual março). Os outros dois teriam sido acrescentados por Numa Pompílio o segundo rei de Roma.

     Até Júlio César reformar o calendário local, os meses eram lunares, mas as festas em homenagem aos deuses permaneciam designadas pelas estações O descompasso de dez dias por ano fazia com que, em todos os triênios, um décimo terceiro mês, o Intercalaris, tivesse que ser enxertado. Com a ajuda de matemáticos do Egito emprestados por Cleópatra, Júlio César acabou com a bagunça ao estabelecer o seguinte calendário solar: Januarius, Februarius, Martius, Aprilis, Maius, Junius, Quinctilis, Sextilis, September, October, November e December. Quase igual ao nosso, com as diferenças de que Quinctilis e Sextilis deram origem aos meses de julho e agosto.

**Disponível em:** https://aventurasnahistoria.uol.com.br. _Acesso em: 8 dez. 2018._

Considerando as informações no texto e aspectos históricos da formação da lingua, a atual escrita dos meses do ano em português', 'A', 3.34867, 1.04002, 0.20217, NULL, 'habilidade'),
  -- Questão 35 · LC · Educação Física · Práticas corporais e cultura corporal · H10
  (2019, 35, 1, NULL, 'LC', 'Educação Física', 'Práticas corporais e cultura corporal', 10, 89874, 'No Brasil, a disseminação de uma expectativa de corpo com base na estética da magreza é bastante grande e apresenta uma enorme repercussão, especialmente, se considerada do ponto de vista da realização pessoal. Em pesquisa feita na cidade de São Paulo, aparecem os percentuais de 90% entre as mulheres pesquisadas que se dizem preocupadas com seu peso corporal, sendo que 95% se sentem insatisfeitas com “seu próprio corpo”.
SILVA, A. M. Corpo, ciência e mercado: reflexões acerca da
gestação de um novo arquétipo da felicidade. Campinas: Autores
Associados; Florianópolis: UFSC, 2001

A preocupação excessiva com o “peso” corporal pode provocar o desenvolvimento de distúrbios associados diretamente à imagem do corpo, tais como', 'A', 2.50294, -0.16837, 0.05346, NULL, 'habilidade'),
  -- Questão 36 · LC · Artes · Produção e recepção de textos artísticos · H14
  (2019, 36, 1, NULL, 'LC', 'Artes', 'Produção e recepção de textos artísticos', 14, 86932, '![](/midia/enem/2019/q036/b46b0b84-b50b-4f98-9ffa-c8645aeb7edb.webp)

Fotografia de Jackson Pollock pintando em seu ateliê, realizada por Hans Namuth em 1951.

**CHIPP, H. Teorias da arte moderna. São Paulo: Martins Fontes, 1988.**

![](/midia/enem/2019/q036/2e0c5232-c632-498f-8a46-14fb86344f56.webp)

**MUNIZ, V. Action Photo (segundo Hans Namuth em Pictures in Chocolate). Impressão fotográfica. The Museum of Modern Art, Nova Iorque, 1977.**

**_NEVES, A_. História da Arte 4. Vitória: Ufes – Nead, 2011.**

Utilizando chocolate derretido como matéria-prima, essa obra de Vick Muniz reproduz a célebre fotografia do processo de criação de Jackson Pollock. A originalidade dessa releitura reside na', 'A', 0.6609, 0.48081, 0.02482, NULL, 'habilidade'),
  -- Questão 37 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H28
  (2019, 37, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 28, 24785, 'Na semana passada, os alunos do colégio do meu filho se mobilizaram, através do Twitter, para não comprarem na cantina da escola naquele dia, pois acharam o preço do pão de queijo abusivo São adolescentes. Quase senhores das novas tecnologias, transitam nas redes sociais, varrem o mundo através dos teclados dos celulares, iPads e se organizam para fazer um movimento pacífico de não comprar lanches por um dia. Foi parar na TV e em muitas páginas da internet.
 
GOMES, A. A revolução silenciosa e o Impacto na sociedade das
redes sociais. Disponível em: www. hsm.com.br.
Acesso em: 31 jul. 2012
 
O texto aborda a temática das tecnologias da informação e comunicação, especificamente o uso de redes sociais. Muito se debate acerca dos benefícios e malefícios do uso desses recursos e, nesse sentido, o texto', 'D', 4.0897, -0.15593, 0.18836, NULL, 'habilidade'),
  -- Questão 38 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H29
  (2019, 38, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 29, 118028, '“O computador, dando prioridade à busca pela própria felicidade, parou de trabalhar para os humanos”. E assim que termina o conto O dia em que um computador escreveu um conto, escrito por uma inteligência artificial com a ajuda de cientistas humanos.
Os cientistas selecionaram palavras e frases que seriam usadas na narrativa, e definiram um roteiro geral da história, que serviria como guia para a inteligência artificial. A partir daí, o computador criou o texto combinando as frases e seguindo as diretrizes que os cientistas impuseram. Os juízes não sabem quais textos são escritos por humanos e quais são feitos por computadores, o que mostra que o conto estava bem escrito. O dia só não passou para as próximas etapas porque, de acordo com os juízes, os personagens não foram muito bem descritos, embora o texto estivesse estruturalmente impecável.
A ideia dos cientistas é continuar desenvolvendo a criatividade da IA para que ela se pareça cada vez mais com a humana. Simular esse tipo de resposta é difícil, porque o computador precisa ter, primeiro, um banco de dados vasto vinculado a uma programação específica para cada tipo de projeto – escrita, pintura, música, desenho e por aí vai.
DANGELO, H. Disponível em: https: /isuper.abril.com.br. Acesso em: 5 dez. 2018
 
O êxito e as limitações da tecnologia utilizada na composição do conto evidencia a', 'D', 2.78473, 1.21063, 0.13942, NULL, 'habilidade'),
  -- Questão 39 · LC · Literatura · Texto literário e contexto de produção · H17
  (2019, 39, 1, NULL, 'LC', 'Literatura', 'Texto literário e contexto de produção', 17, 118246, 'Essa lua enlutada, esse desassossego
A convulsão de dentro, ilharga
Dentro da solidão, corpo morrendo
Tudo isso te devo.
E eram tão vastas
As coisas planejadas, navios,
Muralhas de marfim, palavras largas
Consentimento sempre.
E seria dezembro.
Um cavalo de jade sob as águas
Dupla transparência, fio suspenso
Todas essas coisas na ponta dos teus dedos
E tudo se desfez no pórtico do tempo Em lívido silêncio.
Umas manhãs de vidro
Vento, a alma esvaziada, um sol que não vejo
Também isso te devo.
HILST, H. Júbilo, memória, noviciado da paixão. São Paulo: Cia. Das Letras, 2018.
 
No poema, o eu lírico faz um inventário de estados passados espelhados no presente. Nesse processo, aflora o', 'B', 0.98835, 2.9006, 0.22558, NULL, 'habilidade'),
  -- Questão 40 · LC · Artes · Produção e recepção de textos artísticos · H13
  (2019, 40, 1, NULL, 'LC', 'Artes', 'Produção e recepção de textos artísticos', 13, 77356, '1\. Nós queremos cantar o amor ao perigo, o hábito da energia e da temeridade.

2\. A coragem, a audácia, a rebelião serão elementos essenciais de nossa poesia.

3\. A literatura exaltou até hoje a imobilidade pensativa, o êxtase, o sono. Nós queremos exaltar o movimento agressivo, a insônia febril, o passo de corrida, o salto mortal, o bofetão e o soco.

4\. Nós afirmamos que a magnificência do mundo enriqueceu-se de uma beleza nova: a beleza da velocidade. Um automóvel de corrida com seu cofre enfeitado com tubos grossos, semelhantes a serpentes de hálito explosivo… um automóvel rugidor, que parece correr sobre a metralha, é mais bonito que a Vitória de Samotrácia.

5\. Nós queremos entoar hinos ao homem que segura o volante, cuja haste ideal atravessa a Terra, lançada também numa corrida sobre o circuito da sua órbita.

6\. É preciso que o poeta prodigalize com ardor, fausto e munificiência, para aumentar o entusiástico fervor dos elementos primordiais.

**MARINETTI, F. T**. Manifesto futurista. In: TELES, G. M. Vanguardas europeias e Modernismo brasileiro. Petrópolis: Vozes, 1985.

O documento de Marinetti, de 1909, propõe os referenciais estéticos do Futurismo, que valorizam a', 'B', 3.62272, 0.75063, 0.23761, NULL, 'habilidade'),
  -- Questão 41 · LC · Literatura · Texto literário e contexto de produção · H16
  (2019, 41, 1, NULL, 'LC', 'Literatura', 'Texto literário e contexto de produção', 16, 118276, 'Ela nasceu lesma, vivia no meio das lesmas, mas não estava satisfeita com sua condição. Não passamos de criaturas desprezadas, queixava-se. Só somos conhecidas por nossa lentidão. O rastro que deixaresmos na História será tão desprezível quanto a gosma que marca nossa passagem pelos pavimentos.

    A esta frustração correspondia um sonho: a lesma queria ser como aquele parente distante, o escargot. O simples nome já a deixava fascinada: um termo francês, elegante, sofisticado, um termo que as pessoas pronunciavam com respeito e até com admiração. Mas, lembravam as outras lesmas, os escargots são comidos, enquanto nós pelo menos temos chance de sobreviver. Este argumento não convencia a insatisfeita lesma, ao contrário: preferiria exatamente terminar sua vida desta maneira, numa mesa de toalha adamascada, entre talheres de prata e cálices de cristal. Assim como o mar é o único túmulo digno de um almirante batavo, respondia, a travessa de porcelana é a única lápide digna dos meus sonhos.

**SCLIAR, M**. _Sonho de lesma_. In: **ABREU, C. F**. et al. _A prosa do mundo_**.** São Paulo: Global, 2009.

Incorporando o devaneio da personagem, o narrador compõe uma alegoria que representa o anseio de', 'C', 2.59876, 0.75076, 0.13733, NULL, 'habilidade'),
  -- Questão 42 · LC · Língua Portuguesa · Gêneros textuais e funções da linguagem · H18
  (2019, 42, 1, NULL, 'LC', 'Língua Portuguesa', 'Gêneros textuais e funções da linguagem', 18, 118299, '**A ciência do Homem-Aranha**

    Muitos dos superpoderes do querido Homem-Aranha de fato se assemelham às habilidades biológicas das aranhas e são objeto de estudo para produção de novos materiais.

    O “sentido-aranha” adquirido por Peter Parker funciona quase como um sexto sentido, uma espécie de habilidade premonitória e, por isso, soa como um mero elemento ficcional. No entanto, as aranhas realmente têm um sentido mais aguçado. Na verdade, elas têm um dos sistemas sensoriais mais impressionais da natureza.

    Os pelos sensoriais das aranhas, que estão espalhados por todo o corpo, funcionam como uma forma muito boa de perceber o mundo e captar informações do ambiente. Em muitas espécies, esse tato por meio dos pelos tem papel mais importante que a própria visão, uma vez que muitas aranhas conseguem prender e atacar suas presas na completa escuridão. E por que os pelos humanos não são tão eficientes como órgãos sensoriais como os das aranhas? Primeiro, porque um ser humano tem em média 60 fios de pelo em cada cm2 do corpo, enquanto algumas espécies de aranha podem chegar a ter 40 mil pelos por cm2, segundo, porque cada pelo das aranhas possui até 3 nervos para fazer a comunicação entre a sensação percebida e o cérebro, enquanto nós, seres humanos, temos apenas 1 nervo por pelo.

**Disponível em:** http://cienciahoje.org.br. Acesso em; 11 dez. 2018. (adaptado).

Como estratégia de progressão do texto, o autor simula uma interlocução com o público leitor ao recorrer à', 'D', 3.76828, 1.13537, 0.08402, NULL, 'habilidade'),
  -- Questão 43 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H4
  (2019, 43, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 4, 118165, '![](/midia/enem/2019/q043/32c136c9-fe3c-4652-8d26-e17dabba619e.webp)

O texto tem o formato de uma carta de jogo e apresenta dados a respeito de Marcelo Gleiser, premiado pesquisador brasileiro da atualidade. Essa apresentação subverte um gênero textual ao', 'C', 2.57957, 0.47485, 0.17883, NULL, 'habilidade'),
  -- Questão 44 · LC · Língua Portuguesa · Variação linguística e norma-padrão · H27
  (2019, 44, 1, NULL, 'LC', 'Língua Portuguesa', 'Variação linguística e norma-padrão', 27, 118103, 'Toca a sirene na fábrica,

e o apito como um chicote

bate na manhã nascente

e bate na tua cama

no sono da madrugada.

Ternuras da áspera lona

pelo corpo adolescente.

É o trabalho que te chama.

Às pressas tomas o banho,

tomas teu café com pão,

tomas teu lugar no bote

no cais do Capibaribe.

Deixas chorando na esteira

teu filho de mãe solteira.

Levas ao lado a marmita,

contendo a mesma ração

do meio de todo o dia,

a carne-seca e o feijão.

De tudo quanto ele pede

dás só bom-dia ao patrão,

e recomeças a luta

na engrenagem da fiação.

MOTA, M. **Canto ao meio**. Rio de Janeiro: Civilização Brasileira, 1964.

Nesse texto, a mobilização do uso padrão das formas verbais e pronominais', 'E', 2.38734, 2.25308, 0.15051, NULL, 'habilidade'),
  -- Questão 45 · LC · Língua Portuguesa · Variação linguística e norma-padrão · H25
  (2019, 45, 1, NULL, 'LC', 'Língua Portuguesa', 'Variação linguística e norma-padrão', 25, 118192, 'Irerê, meu passarinho do sertão do Cariri,

Irerê, meu companheiro,

Cadê viola? Cadê meu bem? Cadê Maria?

Ai triste sorte a do violeiro cantadô!

Ah! Sem a viola em que cantava o seu amô,

Ah! Seu assobio é tua flauta de irerê:

Que tua flauta do sertão quando assobia,

Ah! A gente sofre sem querê!

Ah! Teu canto chega lá no fundo do sertão,

Ah! Como uma brisa amolecendo o coração,

Ah! Ah!

Irerê, solta teu canto!

Canta mais! Canta mais!

Prá alembrá o Cariri!

**VILLA-LOBOS, H**. _Bachianas Brasileiras n. 5 para soprano e oito violoncelos_ (1938-1945). Disponível em: http://euterpe.blog.br. Acesso em: 23 abr. 2019.

Nesses verbos, há uma exaltação ao sertão do Cariri em uma ambientação linguisticamente apoiada no(a)', 'B', 3.36624, 2.31528, 0.19736, NULL, 'habilidade'),
  -- Questão 46 · CH · Geografia · Geografia física e questões ambientais · H27
  (2019, 46, 1, NULL, 'CH', 'Geografia', 'Geografia física e questões ambientais', 27, 111894, 'A pegada ecológica gigante que estamos a deixar no planeta está a transformá-to de tal forma que os especialistas consideram que já entramos numa nova época geológica, o Antropoceno. E muitos defendem que, se não travarmos a crise ambiental, mais rapidamente transformaremos a Terra em Vênus do que iremos a Marte. A expressão “Antropoceno” é atribuída ao químico e prêmio Nobel Paul Crutzen, que a propôs durante uma conferência em 2000, ao mesmo tempo que anunciou o fim do Holoceno – a época geológica em que os seres humanos se encontram há cerca de 12 mil anos, segundo a União Internacional das Ciências Geológicas (UICG), a entidade que define as unidades de tempo geológicas.

SILVA, R. D. **Antropoceno: e se formos os últimos seres vivos a alterar a Terra?** Disponível em: www.publico.pt. Acesso em: 5 dez. 2017 (adaptado).

A concepção apresentada considera a existência de uma nova época geológica concebida a partir da capacidade de influência humana nos processos', 'B', 2.21881, 1.10809, 0.13721, NULL, 'palavras-chave'),
  -- Questão 47 · CH · Geografia · Geografia física e questões ambientais · H28
  (2019, 47, 1, NULL, 'CH', 'Geografia', 'Geografia física e questões ambientais', 28, 118054, '![](/midia/enem/2019/q047/92a03628-ed52-419e-afee-32b9753b9fd0.webp)

Disponível em: www.ibge.gov.br.

Acesso em: 11 dez. 2018 (adaptado).

A geração de imagens por meio da tecnologia ilustrada depende da variação do(a):', 'A', 2.07127, 1.3472, 0.07736, NULL, 'habilidade'),
  -- Questão 48 · CH · História · Brasil Império · H29
  (2019, 48, 1, NULL, 'CH', 'História', 'Brasil Império', 29, 118067, 'Dizem que Humboldt, naturalista do século XIX, maravilhado pela geografia, flora e fauna da região sulamericana, via seus habitantes como se fossem mendigos sentados sobre um saco de ouro, referindo-se a suas incomensuráveis riquezas naturais não exploradas. De alguma maneira, o cientista ratificou nosso papel de exportadores de natureza no que seria o mundo depois da colonização ibérica: enxergou-nos como territórios condenados a aproveitar os recursos naturais existentes.

**ACOSTA, A.** _Bem viver: uma oportunidade para imaginar outros mundos._ São Paulo: Elefante, 2016 (adaptado).

A relação entre ser humano e natureza ressaltada no texto refletia a permanência da seguinte corrente filosófica:', 'C', NULL, NULL, NULL, 'Parâmetros não convergiram na calibração: item desconsiderado pelo INEP no cálculo da nota', 'palavras-chave'),
  -- Questão 49 · CH · Geografia · Geografia física e questões ambientais · H30
  (2019, 49, 1, NULL, 'CH', 'Geografia', 'Geografia física e questões ambientais', 30, 66498, 'O Instituto Brasileiro do Meio Ambiente e dos Recursos Naturais Renováveis (Ibama) está investigando o extermínio de abelhas por intoxicação por agrotóxicos em colmeias de São Paulo e Minas Gerais. Os estudos com inseticidas do tipo neonicotinoides devem estar concluídos no primeiro semestre de 2015. Trata-se de um problema de escala mundial, presente, inclusive, em países do chamado primeiro mundo, e que traz, como consequência, grave ameaça aos seres vivos do planeta, inclusive ao homem.

IBAMA. Polinizadores em risco de extinção são ameaça  
à vida do ser humano. Disponível em: www.mma.gov.br.  
Acesso em: 10 mar. 2014.

Qual solução para o problema apresentado garante a produtividade da agricultura moderna?', 'C', 1.31749, 0.44063, 0.18259, NULL, 'palavras-chave'),
  -- Questão 50 · CH · Geografia · Espaço urbano e população · H23
  (2019, 50, 1, NULL, 'CH', 'Geografia', 'Espaço urbano e população', 23, 86751, 'A hospitalidade pura consiste em acolher aquele que chega antes de lhe impor condições, antes de saber e indagar o que quer que seja, ainda que seja um nome ou um “documento” de identidade. Mas ela também supõe que se dirija a ele, de maneira singular, chamando-o portanto e reconhecendo-lhe um nome próprio: “Como você se chama?” A hospitalidade consiste em fazer tudo para se dirigir ao outro, em lhe conceder, até mesmo perguntar seu nome, evitando que essa pergunta se torne uma “condição”, um inquérito policial, um fichamento ou um simples controle das fronteiras. Uma arte e uma poética, mas também toda uma política dependem disso, toda uma ética se decide aí.
DERRIDA, J. Papel-máquina. São Paulo: Estação Liberdade, 2004 (adaptado).
 
Associado ao contexto migratório contemporâneo, o conceito de hospitalidade proposto pelo autor impõe a necessidade de', 'C', 3.45284, 1.65017, 0.09484, NULL, 'palavras-chave'),
  -- Questão 51 · CH · História · Idade Moderna e Contemporânea · H12
  (2019, 51, 1, NULL, 'CH', 'História', 'Idade Moderna e Contemporânea', 12, 83820, 'Em sentido geral e fundamental, Direito é a técnica da coexistência humana, isto é, a técnica voltada a tornar possível a coexistência dos homens. Como técnica, o Direito se concretiza em um conjunto de regras (que, nesse caso, são leis ou normais); e tais regras têm por objeto o comportamento intersubjetivo, isto é, o comportamento recíproco dos homens entre si.
ABBAGNANO, N. Dicionário de Filosofia. São Paulo: Martins Fontes, 2007.
 
O sentido geral e fundamental do Direito, conforme foi destacado, refere-se à', 'B', 2.24266, 0.19945, 0.14787, NULL, 'habilidade'),
  -- Questão 52 · CH · História · Povos indígenas, africanos e diversidade cultural · H16
  (2019, 52, 1, NULL, 'CH', 'História', 'Povos indígenas, africanos e diversidade cultural', 16, 77940, 'O processamento da mandioca era uma atividade já realizada pelos nativos que viviam no Brasil antes da chegada de portugueses e africanos. Entretanto, ao longo do processo de colonização portuguesa, a produção da farinha foi aperfeiçoada e ampliada, tornando-se lugar comum em todo o território da colônia portuguesa na América. Com a consolidação do comércio atlântico em suas diferentes conexões, a farinha atravessou os mares e chegou aos mercados africanos.
BEZERRA, N. R. Escravidão, farinha e tráfico atlântico: um novo olhar sobre as relações entre o Rio de Janeiro e Benguela (1790-1830). Disponível em: www.bn.br. Acesso em: 20 ago. 2014 (adaptado)

Considerando a formação do espaço atlântico, esse produto exemplifica historicamente a', 'A', 1.69265, -0.16281, 0.19993, NULL, 'palavras-chave'),
  -- Questão 53 · CH · Geografia · Geopolítica e cartografia · H9
  (2019, 53, 1, NULL, 'CH', 'Geografia', 'Geopolítica e cartografia', 9, 118034, 'Brasil, Alemanha, Japão e Índia pedem reforma do Conselho de Segurança
     Os representantes do G4 (Brasil, Alemanha, Índia e Japão) reiteraram, em setembro de 2018, a defesa pela ampliação do Conselho de Segurança da Organização das Nações Unidas (ONU) durante reunião em Nova York (Estados Unidos). Em declaração conjunta, de dez itens, os chanceleres destacaram que o órgão, no formato em que está, com apenas cinco membros permanentes e dez rotativos, não reflete o século 21. “A reforma do Conselho de Segurança é essencial para enfrentar os desafios complexos de hoje. Como aspirantes a novos membros permanentes de um conselho reformado, os ministros reiteraram seu compromisso de trabalhar para fortalecer o funcionamento da ONU e da ordem multilateral global, bem como seu apoio às respectivas candidaturas”, afirma a declaração conjunta.
Disponível em: http://agenciabrasil.ebc.com.br. Acesso em: 7 dez. 2018 (adaptado).
 
Os países mencionados no texto justificam sua pretensão com base na seguinte característica comum:', 'B', 2.89911, 0.93429, 0.16213, NULL, 'palavras-chave'),
  -- Questão 54 · CH · História · Brasil Império · H15
  (2019, 54, 1, NULL, 'CH', 'História', 'Brasil Império', 15, 84888, 'Dificilmente passa-se uma noite sem que algum sitiante tenha seu celeiro ou sua pilha de cereais destruídos pelo fogo. Vários trabalhadores não diretamente envolvidos nos ataques pareciam apoiá-los, como se vê neste depoimento ao The Times: “deixa queimar, pena que não foi a casa”; “podemos nos aquecer agora”; “nós só queríamos algumas batatas; há um fogo ótimo para cozinhá-las”.

**HOBSBAWM, E.**; RUDÉ, G. Capitão Swing. Rio de Janeiro: Francisco Alves, 1982 (adaptado).

A revolta descrita no texto, ocorrida na Inglaterra no século XIX, foi uma reação ao seguinte processo socioespacial:', 'B', 2.3107, 1.45829, 0.17477, NULL, 'palavras-chave'),
  -- Questão 55 · CH · História · Brasil Império · H15
  (2019, 55, 1, NULL, 'CH', 'História', 'Brasil Império', 15, 88233, 'Entre os combatentes estava a mais famosa heroína da Independência. Nascida em Feira de Santana, filha de lavradores pobres, Maria Quitéria de Jesus tinha trinta anos quando a Bahia começou a pegar em armas contra os portugueses. Apesar da proibição de mulheres nos batalhões de voluntários, decidiu se alistar às escondidas. Cortou os cabelos, amarrou os seios, vestiu-se de homem e incorporou-se às fileiras brasileiras com o nome de Soldado Medeiros.

GOMES, L. **1822**. Rio de Janeiro: Nova Fronteira, 2010.

No processo de Independência do Brasil, o caso mencionado é emblemático porque evidencia a', 'A', 1.39689, 1.31818, 0.11442, NULL, 'palavras-chave'),
  -- Questão 56 · CH · Geografia · Espaço agrário, indústria e economia · H17
  (2019, 56, 1, NULL, 'CH', 'Geografia', 'Espaço agrário, indústria e economia', 17, 86934, 'A reestruturação global da indústria, condicionada pelas estratégias de gestão global da cadeia de valor dos grandes grupos transnacionais, promoveu um forte deslocamento do processo produtivo, até mesmo de plantas industriais inteiras, e redirecionou os fluxos de produção e de investimento. Entretanto, o aumento da participação dos países em desenvolvimento no produto global deu-se de forma bastante assimétrica quando se compara o dinamismo dos países do leste asiático com o dos demais países, sobretudo os latino-americanos, no período 1980-2000.

SARTI, F.; HIRATUKA, C. **Indústria mundial: mudanças e tendências recentes**. Campinas: Unicamp, n. 186, dez. 2010.

A dinâmica de transformação da geografia das indústrias descrita expõe a complementaridade entre dispersão espacial e', 'D', 0.61655, 1.00168, 0.04145, NULL, 'palavras-chave'),
  -- Questão 57 · CH · Geografia · Geografia física e questões ambientais · H6
  (2019, 57, 1, NULL, 'CH', 'Geografia', 'Geografia física e questões ambientais', 6, 118158, '![](/midia/enem/2019/q057/01e91aee-fbc7-4703-8454-c17c702d8064.webp)

SALGADO-LABOURIAL, M.L., História ecológica da Terra. São Paulo: Edgard Blucher, 1994 (adaptado).

No Hemisfério Sul, a sequência latitudinal dos desertos representada na imagem sofre uma interrupção no Brasil devido à seguinte razão:', 'C', 2.22546, 0.46653, 0.15939, NULL, 'palavras-chave'),
  -- Questão 58 · CH · Filosofia · Filosofia antiga e medieval · H23
  (2019, 58, 1, NULL, 'CH', 'Filosofia', 'Filosofia antiga e medieval', 23, 88306, 'De fato, não é porque o homem pode usar a vontade livre para pecar que se deve supor que Deus a concedeu para isso. Há, portanto, uma razão pela qual Deus deu ao homem esta característica, pois sem ela não poderia viver e agir corretamente. Pode-se compreender, então, que ela foi concedida ao homem para esse fim, considerando-se que se um homem a usar para pecar, recairão sobre ele as punições divinas. Ora, isso seria injusto se a vontade livre tivesse sido dada ao homem não apenas para agir corretamente, mas também para pecar. Na verdade, por que deveria ser punido aquele que usasse da sua vontade para o fim para o qual ela lhe foi dada?

AGOSTINHO. O livre-arbítrio. In: MARCONDES, D. **Textos básicos de ética**. Rio de Janeiro: Jorge Zahar, 2008.

Nesse texto, o filósofo cristão Agostinho de Hipona sustenta que a punição divina tem como fundamento o(a)', 'B', 1.78628, 1.34891, 0.18079, NULL, 'palavras-chave'),
  -- Questão 59 · CH · Geografia · Geografia física e questões ambientais · H6
  (2019, 59, 1, NULL, 'CH', 'Geografia', 'Geografia física e questões ambientais', 6, 118033, '![](/midia/enem/2019/q059/6b33d355-b477-4f47-be06-98e65ef4abe8.webp)

A divisão política do mundo como apresentada na imagem seria possível caso o planeta fosse marcado pela estabilidade do(a)', 'C', 3.33353, 0.6595, 0.32563, NULL, 'palavras-chave'),
  -- Questão 60 · CH · História · Antiguidade e Idade Média · H11
  (2019, 60, 1, NULL, 'CH', 'História', 'Antiguidade e Idade Média', 11, 84769, 'A cidade medieval é, antes de mais uma sociedade da abundância, concentrada num pequeno espaço em meio a vastas regiões pouco povoadas. Em seguida, é um lugar de produção e de trocas, onde se articulam o artesanato e o comércio, sustentados por uma economia monetária. É também centro de um sistema de valores particular, do qual emerge a prática laboriosa e criativa do trabalho, o gosto pelo negócio e pelo dinheiro, a inclinação para o luxo, o senso da beleza. E ainda um sistema de orga – nização de um espaço fechado com muralhas, onde se penetra por portas e se caminha por ruas e praças e que é guarnecido por torres.

LE GOFF, J.; SCHMITT, J.-C. **Dicionário temático do Ocidente Medieval**. Bauru: Edusc, 2006.

No texto, o espaço descrito se caracteriza pela associação entre a ampliação das atividades urbanas e a', 'E', 2.20133, 1.01836, 0.12996, NULL, 'palavras-chave'),
  -- Questão 61 · CH · Geografia · Geografia física e questões ambientais · H26
  (2019, 61, 1, NULL, 'CH', 'Geografia', 'Geografia física e questões ambientais', 26, 118022, '**TEXTO I**

Ouve o barulho do rio, meu filho  
Deixa esse som te embalar  
As folhas que caem no rio, meu filho  
Terminam nas águas do mar  
Quando amanhã por acaso faltar  
Uma alegria no seu coração  
Lembra do som dessas águas de lá  
Faz desse rio a sua oração.

**MONTE, M. et al. O rio. In: Infinito particular. Rio de Janeiro: Sony: Universal Music, 2006 (fragmento).**

**TEXTO II**

O atrativo ecoturístico não é somente o banho de cachoeira, sentar e caminhar pela praia, cavalgar, mas conhecer a biodiversidade, às vezes supostamente em extinção. Observar baleias, nadar com o golfinho, tocar em corais, sair ao encontro de dezenas de jacarés em seu hábitat natural são símbolos que fascinam um ecoturista. A natureza é transformada em espetáculo diferente da vida urbana moderna.

**SANTANA, P. V. Ecoturismo: uma indústria sem chaminé? São Paulo: Labur Edições, 2008.**

São identificadas nos textos, respectivamente, as seguintes posturas em relação à natureza:', 'E', 3.17381, 0.77149, 0.09188, NULL, 'palavras-chave'),
  -- Questão 62 · CH · História · Povos indígenas, africanos e diversidade cultural · H11
  (2019, 62, 1, NULL, 'CH', 'História', 'Povos indígenas, africanos e diversidade cultural', 11, 111844, 'A maior parte das agressões e manifestações discriminatórias contra as religiões de matrizes africanas ocorrem em locais públicos (57%). É na rua, na via pública, que tiveram lugar mais de 2/3 das agressões, geralmente em locais próximos às casas de culto dessas religiões. O transporte público também é apontado como um local em que os adeptos das religiões de matrizes africanas são discriminados, geralmente quando se encontram paramentados por conta dos preceitos religiosos.

**REGO, L. F.; FONSECA, D. P. R.; GIACOMINI, S. M. Cartografia social de terreiros no Rio de Janeiro. Rio de Janeiro: PUC-Rio, 2014.**

As práticas descritas no texto são incompatíveis com a dinâmica de uma sociedade laica e democrática porque:', 'E', 2.33881, 0.22143, 0.04965, NULL, 'palavras-chave'),
  -- Questão 63 · CH · História · Brasil Colônia · H14
  (2019, 63, 1, NULL, 'CH', 'História', 'Brasil Colônia', 14, 33960, '**TEXTO I**

A centralização econômica, o protecionismo e a expansão ultramarina engrandeceram o Estado, embora beneficias sem a burguesia incipiente.

**ANDERSON, P. In: DEYON, P. O mercantilismo. Lisboa: Gradiva, 1989 (adaptado).**

**TEXTO II**

As interferências da legislação e das práticas exclusivistas restringem a operação benéfica da lei natural na esfera das relações econômicas.

**SMITH, A. A riqueza das Nações. São Paulo: Abril Cultural, 1983 (adaptado).**

Entre os séculos XVI e XIX, diferentes concepções sobre as relações entre Estado e economia foram formuladas. Tais concepções, associadas a cada um dos textos, confrontam-se, respectivamente, na oposição entre as práticas de:', 'B', 3.73216, 1.13742, 0.16303, NULL, 'palavras-chave'),
  -- Questão 64 · CH · História · Idade Moderna e Contemporânea · H11
  (2019, 64, 1, NULL, 'CH', 'História', 'Idade Moderna e Contemporânea', 11, 78903, 'A lenda diz que, em um belo dia ensolarado, Newton estava relaxando sob uma macieira. Pássaros gorjeavam em suas orelhas. Havia uma brisa gentil. Ele cochilou por alguns minutos. De repente, uma maçã caiu sobre a sua cabeça e ele acordou com um susto. Olhou para cima. “Com certeza um pássaro ou um esquilo derrubou a maçã da árvore”, supôs. Mas não havia pássaros ou esquilos na árvore por perto. Ele, então, pensou: “Apenas alguns minutos antes, a maçã estava pendurada na árvore. Nenhuma força externa fez ela cair. Deve haver alguma força subjacente que causa a queda das coisas para a terra”.

**SILVA, C. C.; MARTINS, R A. Estudos de história e filosofia das ciências. São Paulo: Livraria da Física, 2006 (adaptado).**

Em contraponto a uma interpretação idealizada, o texto aponta para a seguinte dimensão fundamental da ciência moderna:', 'C', 1.5682, -0.25115, 0.00814, NULL, 'habilidade'),
  -- Questão 65 · CH · Filosofia · Filosofia moderna e contemporânea · H1
  (2019, 65, 1, NULL, 'CH', 'Filosofia', 'Filosofia moderna e contemporânea', 1, 97975, 'Para Maquiavel, quando um homem decide dizer a verdade pondo em risco a própria integridade física, tal resolução diz respeito apenas a sua pessoa. Mas se esse mesmo homem é um chefe de Estado, os critérios pessoais não são mais adequados para decidir sobre ações cujas consequências se tornam tão amplas, já que o prejuízo não será apenas individual, mas coletivo. Nesse caso, conforme as circunstâncias e os fins a serem atingidos, pode-se decidir que o melhor para o bem comum seja mentir.

**ARANHA, M. L. Maquiavel: a lógica da força. São Paulo: Moderna, 2006 (adaptado).**

O texto aponta uma inovação na teoria política na época moderna expressa na distinção entre:', 'A', 1.45676, 1.3618, 0.21595, NULL, 'palavras-chave'),
  -- Questão 66 · CH · Sociologia · Cidadania, Estado e direitos · H22
  (2019, 66, 1, NULL, 'CH', 'Sociologia', 'Cidadania, Estado e direitos', 22, 118108, 'A criação do Sistema Único de Saúde (SUS) como uma política para todos constitui-se uma das mais importantes conquistas da sociedade brasileira no século XX. O SUS deve ser valorizado e defendido como um marco para a cidadania e o avanço civilizatório. A democracia envolve um modelo de Estado no qual políticas protegem os cidadãos e reduzem as desigualdades. O SUS é uma diretriz que fortalece a cidadania e contribui para assegurar o exercício de direitos, o pluralismo político e o bem-estar como valores de uma sociedade fraterna, pluralista e sem preconceitos, conforme prevê a Constituição Federal de 1988.

**RIZZOTO, M. L. F. et at. Justiça social, democracia com direitos sociais e saúde: a luta do Cebes. Revista Saúde em Debate, n. 116, jan.-mar. 2018 (adaptado).**

Segundo o texto, duas características da concepção da política pública analisada são:', 'C', 2.80224, 0.44492, 0.21353, NULL, 'palavras-chave'),
  -- Questão 67 · CH · Filosofia · Filosofia moderna e contemporânea · H1
  (2019, 67, 1, NULL, 'CH', 'Filosofia', 'Filosofia moderna e contemporânea', 1, 66219, '**TEXTO I**

Considero apropriado deter-me algum tempo na contemplação deste Deus todo perfeito, ponderar totalmente à vontade seus maravilhosos atributos, considerar, admirar e adorar a incomparável beleza dessa imensa luz.

**DESCARTES, R. Meditações. São Paulo: Abril Cultural, 1980.**

**TEXTO II**

Qual será a forma mais razoável de entender como é o mundo? Existirá alguma boa razão para acreditar que o mundo foi criado por uma divindade todo-poderosa? Não podemos dizer que a crença em Deus é “apenas” uma questão de fé.

**RACHELS, J. Problemas da filosofia. Lisboa: Gradiva, 2009.**

Os textos abordam um questionamento da construção da modernidade que defende um modelo:', 'A', 1.471, 1.73902, 0.23765, NULL, 'palavras-chave'),
  -- Questão 68 · CH · Geografia · Geopolítica e cartografia · H10
  (2019, 68, 1, NULL, 'CH', 'Geografia', 'Geopolítica e cartografia', 10, 111877, 'A comunidade de Mumbuca, em Minas Gerais, tem uma organização coletiva de tal forma expressiva que coopera para o abastecimento de mantimentos da cidade do Jequitinhonha, o que pode ser atestado pela feira aos sábados. Em Campinho da Independência, no Rio de Janeiro, o artesanato local encanta os frequentadores do litoral sul do estado, além do restaurante quilombola que atende aos turistas.

**ALMEIDA, A. W. B. (Org.). Cadernos de debates nova cartografia social: Territórios quilombolas e conflitos. Manaus: Projeto Nova Cartografia Social da Amazônia; UEA Edições, 2010 (adaptado).**

No texto, as estratégias territoriais dos grupos de remanescentes de quilombo visam garantir:', 'C', 2.54319, 0.68737, 0.16087, NULL, 'palavras-chave'),
  -- Questão 69 · CH · Geografia · Espaço agrário, indústria e economia · H19
  (2019, 69, 1, NULL, 'CH', 'Geografia', 'Espaço agrário, indústria e economia', 19, 88194, 'Localizado a 160 km da cidade de Porto Velho (capital do estado de Rondônia), nos limites da Reserva Extrativista Jaci-Paraná e Terra Indígena Karipunas, o povoado de União Bandeirantes surgiu em 2000 a partir de movimentos de camponeses, madeireiros, pecuaristas e grileiros que, à revelia do ordenamento territorial e diante da passividade governamental, demarcaram e invadiram terras na área rural fundando a vila. Atualmente, constitui-se na região de maior produção agrícola e leiteira do município de Porto Velho, fornecendo, inclusive, alimentos para a Hidrelétrica de Jirau.

**SILVA, R. G. C. Amazônia globalizada – o exemplo de Rondônia. Confins, n. 23, 2015 (adaptado).**

A dinâmica de ocupação territorial descrita foi decorrente da:', 'E', 1.35668, 1.69195, 0.10234, NULL, 'palavras-chave'),
  -- Questão 70 · CH · Sociologia · Tecnologia, mídia e sociedade · H21
  (2019, 70, 1, NULL, 'CH', 'Sociologia', 'Tecnologia, mídia e sociedade', 21, 118125, 'Em nenhuma outra época, o corpo magro adquiriu um sentido de corpo ideal e esteve tão em evidência como nos dias atuais: esse corpo, nu ou vestido, exposto em diversas revistas femininas e masculinas, está na moda: é capa de revistas, matérias de jornais, manchetes publicitárias, e se transformou em um sonho de consumo para milhares de pessoas. Partindo dessa concepção, o gordo passa a ter um corpo visivelmente sem comedimento, sem saúde, um corpo estigmatizado pelo desvio, o desvio pelo excesso. Entretanto, como afirma a escritora Marylin Wann, é perfeitamente possível ser gordo e saudável. Frequentemente os gordos adoecem não por causa da gordura, mas sim pelo estresse, pela opressão a que são submetidos.

**VASCONCELOS, N. A.; SUDO, I.; SUDO, N. Um peso na alma: o corpo gordo e a mídia. Revista Mal-Estar e Subjetividade, n. 1, mar. 2004 (adaptado).**

No texto, o tratamento predominante na mídia sobre a relação entre saúde e corpo recebe a seguinte crítica:', 'E', 1.14176, 0.61713, 0.00161, NULL, 'palavras-chave'),
  -- Questão 71 · CH · Sociologia · Trabalho e sociedade · H20
  (2019, 71, 1, NULL, 'CH', 'Sociologia', 'Trabalho e sociedade', 20, 87057, 'No sistema capitalista, as muitas manifestações de crise criam condições que forçam a algum tipo de racionalização. Em geral, essas crises periódicas têm o efeito de expandir a capacidade produtiva e de renovar as condições de acumulação. Podemos conceber cada crise como uma mudança do processo de acumulação para um nível novo e superior.

**HARVEY, D. A produção capitalista do espaço. São Paulo: Annablume, 2005 (adaptado).**

A condição para a inclusão dos trabalhadores no novo processo produtivo descrito no texto é a', 'D', 1.22262, 0.2453, 0.17471, NULL, 'palavras-chave'),
  -- Questão 72 · CH · Sociologia · Cidadania, Estado e direitos · H24
  (2019, 72, 1, NULL, 'CH', 'Sociologia', 'Cidadania, Estado e direitos', 24, 85139, 'Art. 90. As nomeações dos deputados e senadores para a Assembleia Geral, e dos membros dos Conselhos Gerais das províncias, serão feitas por eleições, elegendo a massa dos cidadãos ativos em assembleias paroquiais, os eleitores de província, e estes, os representantes da nação e província.

Art. 92. São excluídos de votar nas assembleias paroquiais:

**I**. Os menores de vinte e cinco anos, nos quais se não compreendem os casados, os oficiais militares, que forem maiores de vinte e um anos, os bacharéis formados e os clérigos de ordens sacras.

**II**. Os filhos de famílias, que estiverem na companhia de seus pais, salvo se servirem a ofícios públicos.

**III**. Os criados de servir, em cuja classe não entram os guarda-livros, e primeiros caixeiros das casas de comércio, os criados da Casa Imperial, que não forem de galão branco, e os administradores das fazendas rurais e fábricas.

**IV**. Os religiosos e quaisquer que vivam em comunidade claustral.

**V**. Os que não tiverem de renda líquida anual cem mil réis por bens de raiz, indústria, comércio, ou emprego.

**BRASIL. Constituição de 1824. Disponível em: [www.planalto.gov.br](http://www.planalto.gov.br/). Acesso em: 4 abr. 2015 (adaptado).**

De acordo com os artigos do dispositivo legal apresentado, o sistema eleitoral instituído no início do Império é marcado pelo(a):', 'B', 2.89534, 0.60872, 0.22906, NULL, 'palavras-chave'),
  -- Questão 73 · CH · História · Antiguidade e Idade Média · H3
  (2019, 73, 1, NULL, 'CH', 'História', 'Antiguidade e Idade Média', 3, 88308, 'O cristianismo incorporou antigas práticas relativas ao fogo para criar uma festa sincrética. A igreja retomou a distância de seis meses entre os nascimentos de Jesus Cristo e João Batista e instituiu a data de comemoração a este último de tal maneira que as festas do solstício de verão europeu com suas tradicionais fogueiras se tornaram “fogueiras de São João”. A festa do fogo e da luz no entanto não foi imediatamente associada a São João Batista. Na Baixa Idade Média, algumas práticas tradicionais da festa (como banhos, danças e cantos) foram perseguidas por monges e bispos. A partir do Concílio de Trento (1545-1563), a Igreja resolveu adotar celebrações em torno do fogo e associá-las à doutrina cristã.

**CHIANCA, L. Devoção e diversão: expressões contemporâneas de festas e santos católicos. Revista Anthropológicas, n. 18, 2007 (adaptado).**

Com o objetivo de se fortalecer, a instituição mencionada no texto adotou as práticas descritas, que consistem em:', 'C', 1.40104, 1.15692, 0.09673, NULL, 'palavras-chave'),
  -- Questão 74 · CH · Filosofia · Ética e política · H3
  (2019, 74, 1, NULL, 'CH', 'Filosofia', 'Ética e política', 3, 87709, 'Penso que não há um sujeito soberano, fundador, uma forma universal de sujeito que poderíamos encontrar em todos os lugares. Penso, pelo contrário, que o sujeito se constitui através das práticas de sujeição ou, de maneira mais autônoma, através de práticas de liberação, de liberdade, como na Antiguidade – a partir, obviamente, de um certo número de regras, de estilos, que podemos encontrar no meio cultural.

**FOUCAULT, M. Ditos e escritos V: ética, sexualidade, política. Rio de Janeiro: Forense Universitária, 2004.**

O texto aponta que a subjetivação se efetiva numa dimensão:', 'C', 2.06585, 1.48052, 0.17341, NULL, 'palavras-chave'),
  -- Questão 75 · CH · Geografia · Geografia física e questões ambientais · H27
  (2019, 75, 1, NULL, 'CH', 'Geografia', 'Geografia física e questões ambientais', 27, 112135, '**TEXTO I**

Os segredos da natureza se revelam mais sob a tortura dos experimentos do que no seu curso natural.

**BACON, F. Novum Organum, 1620. In: HADOT, P. O véu de Ísis: ensaio sobre a história da ideia de natureza. São Paulo: Loyola, 2006.**

**TEXTO II**

O ser humano, totalmente desintegrado do todo, não percebe mais as relações de equilíbrio da natureza. Age de forma totalmente desarmônica sobre o ambiente, causando grandes desequilíbrios ambientais.

**GUIMARÃES, M. A dimensão ambiental na educação. Campinas: Papirus, 1995.**

Os textos indicam uma relação da sociedade diante da natureza caracterizada pela:', 'A', 2.05925, 0.34452, 0.21848, NULL, 'palavras-chave'),
  -- Questão 76 · CH · Sociologia · Cidadania, Estado e direitos · H23
  (2019, 76, 1, NULL, 'CH', 'Sociologia', 'Cidadania, Estado e direitos', 23, 81689, 'Essa atmosfera de loucura e irrealidade, criada pela aparente ausência de propósitos, é a verdadeira cortina de ferro que esconde dos olhos do mundo todas as formas de campos de concentração. Vistos de fora, os campos e o que neles acontece só podem ser descritos com imagens extraterrenas, como se a vida fosse neles separada das finalidades deste mundo. Mais que o arame farpado, é a irrealidade dos detentos que ele confina que provoca uma crueldade tão incrível que termina levando à aceitação do extermínio como solução perfeitamente normal.

**ARENDT, H. Origens do totalitarismo. São Paulo: Cia. das Letras, 1989 (adaptado).**

A partir da análise da autora, no encontro das temporalidades históricas, evidencia-se uma crítica à naturalização do(a):', 'D', 2.34674, 1.87883, 0.11625, NULL, 'habilidade'),
  -- Questão 77 · CH · História · Povos indígenas, africanos e diversidade cultural · H5
  (2019, 77, 1, NULL, 'CH', 'História', 'Povos indígenas, africanos e diversidade cultural', 5, 118029, '![](/midia/enem/2019/q077/8a228abe-5656-40e1-94bf-8be1b85e8ab2.webp)

Fala-se aqui de uma arte criada nas ruas e para as ruas, marcadas antes de tudo pela vida cotidiana, seus conflitos e suas possibilidades, que poderiam envolver técnicas, agentes e temas que não fossem encontrados nas instituições mais tradicionais e formais.

**VALVERDE, R. R. H. F. Os limites da inversão: a heterotopia do Beco do Batman. Boletim Goiano de Geografia (Online). Goiânia, v. 37, n. 2, maio/ago. 2017 (adaptado).**

A manifestação artística expressa na imagem e apresentada no texto integra um movimento contemporâneo de:', 'B', 2.63717, 1.07054, 0.22582, NULL, 'habilidade'),
  -- Questão 78 · CH · Filosofia · Filosofia moderna e contemporânea · H4
  (2019, 78, 1, NULL, 'CH', 'Filosofia', 'Filosofia moderna e contemporânea', 4, 118024, '**TEXTO I  
**

Duas coisas enchem o ânimo de admiração e veneração sempre crescentes: o céu estrelado sobre mim e a lei moral em mim.

**KANT, I. Crítica da razão prática. Lisboa: Edições 70, s/d (adaptado).**

**TEXTO II**

Duas coisas admiro: a dura lei cobrindo-me e o estrelado céu dentro de mim.

**FONTELA, O. Kant (relido). In: Poesia completa. São Paulo: Hedra, 2015.**

A releitura realizada pela poeta inverte as seguintes ideias centrais do pensamento kantiano:', 'E', 2.44871, 1.81367, 0.12029, NULL, 'palavras-chave'),
  -- Questão 79 · CH · Sociologia · Cidadania, Estado e direitos · H24
  (2019, 79, 1, NULL, 'CH', 'Sociologia', 'Cidadania, Estado e direitos', 24, 97013, 'A soberania dos cidadãos dotados de plenos direitos era imprescindível para a existência da cidade-estado. Segundo os regimes políticos, a proporção desses cidadãos em relação à população total dos homens livres podia variar muito, sendo bastante pequena nas aristocracias e oligarquias e maior nas democracias.

**CARDOSO, C. F. A cidade-estado clássica. São Paulo: Ática, 1985.**

Nas cidades-estado da Antiguidade Clássica, a proporção de cidadãos descrita no texto é explicada pela adoção do seguinte critério para a participação política:', 'A', 0.73411, 1.20733, 0.01008, NULL, 'palavras-chave'),
  -- Questão 80 · CH · História · Brasil República · H15
  (2019, 80, 1, NULL, 'CH', 'História', 'Brasil República', 15, 11601, 'A Revolta da Vacina (1904) mostrou claramente o aspecto defensivo, desorganizado, fragmentado da ação popular. Não se negava o Estado, não se reivindicava participação nas decisões políticas; defendiam-se valores e direitos considerados acima da intervenção do Estado.

**CARVALHO, J. M. Os bestializados: o Rio de Janeiro e a República que não foi. São Paulo: Cia. das Letras, 1987 (adaptado).**

A mobilização analisada representou um alerta, na medida em que a ação popular questionava:', 'D', 1.20499, 0.975, 0.146, NULL, 'palavras-chave'),
  -- Questão 81 · CH · História · Brasil Colônia · H18
  (2019, 81, 1, NULL, 'CH', 'História', 'Brasil Colônia', 18, 89147, 'A partir da segunda metade do século XVII, o número de escravos recém-chegados cresce no Rio e se estabiliza na Bahia. Nenhum lugar servia tão bem à recepção de escravos quanto o Rio de Janeiro.

**FRANÇA, R. O tamanho real da escravidão. O Globo, 5 abr. 2015 (adaptado).**

Na matéria, o jornalista informa uma mudança na dinâmica do tráfico atlântico que está relacionada à seguinte atividade:', 'B', 3.04427, 1.36609, 0.23176, NULL, 'palavras-chave'),
  -- Questão 82 · CH · Geografia · Espaço urbano e população · H2
  (2019, 82, 1, NULL, 'CH', 'Geografia', 'Espaço urbano e população', 2, 84811, 'Tratava-se agora de construir: e construir um ritmo novo. Para tanto, era necessário convocar todas as forças vivas da Nação, todos os homens que, com vontade de trabalhar e confiança no futuro, pudessem erguer, num tempo novo, um novo Tempo. E, à grande convocação que conclamava o povo para a gigantesca tarefa, começaram a chegar de todos os cantos da imensa pátria os trabalhadores: os homens simples e quietos, com pés de raiz, rostos de couro e mãos de pedra, e que, no calcanho, em carro de boi, em lombo de burro, em paus-de-arara, por todas as formas possíveis e imagináveis, em sua mudez cheia de esperança, muitas vezes deixando para trás mulheres e filhos a aguardar suas promessas de melhores dias; foram chegando de tantos povoados, tantas cidades cujos nomes pareciam cantar saudades aos seus ouvidos, dentro dos antigos ritmos da imensa pátria… Terra de sol, Terra de luz… Brasil! Brasil! Brasil!

**MORAES, V.; JOBIM, A. C. Brasília, sinfonia da alvorada. III – A chegada dos candangos. Disponível em: www.viniciusdemoraes.com.br. Acesso em: 14 ago. 2012 (adaptado).**

No texto, a narrativa produzida sobre a construção de Brasília articula os elementos políticos e socioeconômicos indicados, respectivamente, em:', 'A', 2.78428, 0.48121, 0.18255, NULL, 'palavras-chave'),
  -- Questão 83 · CH · Geografia · Espaço agrário, indústria e economia · H20
  (2019, 83, 1, NULL, 'CH', 'Geografia', 'Espaço agrário, indústria e economia', 20, 96447, 'Saudado por centenas de militantes de movimentos sociais de 40 países, o Papa Francisco encerrou no dia 09/07/2018 o 2.º Encontro Mundial dos Movimentos Populares, em Santa Cruz de La Sierra, na Bolívia. Segundo ele, “a globalização da esperança, que nasce dos povos e cresce entre os pobres, deve substituir esta globalização da exclusão e da indiferença”.

**Disponível em: [http://cartamaior.com.br](http://cartamaior.com.br/). Acesso em: 15 jul. 2015 (adaptado).**

No texto há uma crítica ao seguinte aspecto do mundo globalizado:', 'D', 3.56414, 0.51626, 0.13663, NULL, 'palavras-chave'),
  -- Questão 84 · CH · Sociologia · Cidadania, Estado e direitos · H7
  (2019, 84, 1, NULL, 'CH', 'Sociologia', 'Cidadania, Estado e direitos', 7, 96302, 'A Declaração Universal dos Direitos Humanos, adotada e proclamada pela Assembleia Geral da ONU na Resolução 217-A, de 10 de dezembro de 1948, foi um acontecimento histórico de grande relevância. Ao afirmar, pela primeira vez em escala planetária, o papel dos direitos humanos na convivência coletiva, pode ser considerada um evento inaugural de uma nova concepção de vida internacional.

**LAFER, C. Declaração Universal dos Direitos Humanos (1948). In: MAGNOLI, D. (Org.) História da paz. São Paulo: Contexto, 2008.**

A declaração citada no texto introduziu uma nova concepção nas relações internacionais ao possibilitar a', 'B', 1.13705, 0.24894, 0.00655, NULL, 'palavras-chave'),
  -- Questão 85 · CH · História · Povos indígenas, africanos e diversidade cultural · H5
  (2019, 85, 1, NULL, 'CH', 'História', 'Povos indígenas, africanos e diversidade cultural', 5, 111820, '![](/midia/enem/2019/q085/fb718e6d-3e97-4d5a-9d80-0ffecdd14d2c.webp)

“Nossa cultura não cabe nos seus museus”.

**TOLENTINO, A. B. Patrimônio cultural e discursos museológicos. Midas, n. 6, 2016.**

Produzida no Chile, no final da década de 1970, a imagem expressa um conflito entre culturas e sua presença em museus decorrente da:', 'B', 1.43499, 2.25728, 0.06711, NULL, 'palavras-chave'),
  -- Questão 86 · CH · História · Brasil Colônia · H7
  (2019, 86, 1, NULL, 'CH', 'História', 'Brasil Colônia', 7, 96596, 'A ocasião fez o ladrão: Francis Drake travava sua guerra de pirataria contra a Espanha papista quando roubou as tropas de mulas que levavam o ouro do Peru para o Panamá. Graças à cumplicidade da rainha Elizabeth I, ele reincide e saqueia as costas do Chile e do Peru antes de regressar pelo Oceano Pacífico, e depois pelo Índico. Ora, em Ternate ele oferece sua proteção a um sultão revoltado com os portugueses; assim nasce o primeiro entreposto inglês ultramarino.

**FERRO, M. História das colonizações. Das colonizações às independências. Séculos XIII a XX. São Paulo: Cia. das Letras, 1996.**

A tática adotada pela Inglaterra do século XVI, conforme citada no texto, foi o meio encontrado para:', 'B', 1.69675, 2.03032, 0.19839, NULL, 'palavras-chave'),
  -- Questão 87 · CH · Sociologia · Trabalho e sociedade · H25
  (2019, 87, 1, NULL, 'CH', 'Sociologia', 'Trabalho e sociedade', 25, 84147, 'O Ministério do Trabalho e Emprego (MTE) realizou 248 ações fiscais e resgatou um total de 1590 trabalhadores da situação análoga à de escravo, em 2014, em todo o país. A análise do enfrentamento do trabalho em condições análogas às de escravo materializa a efetivação de parcerias inéditas no trato da questão, podendo ser referenciadas ações fiscais realizadas com o Ministério da Defesa, Exército Brasileiro, Instituto Brasileiro do Meio Ambiente e dos Recursos Naturais Renováveis (Ibama) e Instituto Chico Mendes de Conservação da Biodiversidade (ICMBio).

**Disponível em: [http://portal.mte.gov.br](http://portal.mte.gov.br/). Acesso em: 4 fev. 2015 (adaptado).**

A estratégia defendida no texto para reduzir o problema social apontado consiste em:', 'A', 2.067, 0.32546, 0.20034, NULL, 'palavras-chave'),
  -- Questão 88 · CH · Geografia · Espaço urbano e população · H8
  (2019, 88, 1, NULL, 'CH', 'Geografia', 'Espaço urbano e população', 8, 95648, 'O bônus demográfico é caracterizado pelo período em que, por causa da redução do número de filhos por mulher, a estrutura populacional fica favorável ao crescimento econômico. Isso acontece porque há proporcionalmente menos crianças na população, e o percentual de idosos ainda não é alto.

**GOIS, A. O Globo, 5 abr. 2015 (adaptado).**

A ação estatal que contribui para o aproveitamento do bônus demográfico é o estímulo à:', 'C', 2.21046, 1.12907, 0.18621, NULL, 'palavras-chave'),
  -- Questão 89 · CH · Geografia · Espaço urbano e população · H26
  (2019, 89, 1, NULL, 'CH', 'Geografia', 'Espaço urbano e população', 26, 118038, '**Os moradores de Utqiagvik passaram dois meses quase totalmente na escuridão**

Os habitantes desta pequena cidade no Alasca – o estado dos Estados Unidos mais ao norte – já estão acostumados a longas noites sem ver a luz do dia. Em 18 de novembro de 2018, seus pouco mais de 4 mil habitantes viram o último pôr do sol do ano. A oportunidade seguinte para ver a luz do dia ocorreu no dia 23 de janeiro de 2019, às 13h04 min (horário local).

**Disponível em: [www.bbc.com](http://www.bbc.com/). Acesso em: 16 maio 2019 (adaptado).**

O fenômeno descrito está relacionado ao fato de a cidade citada ter uma posição geográfica condicionada pela:', 'D', 3.49023, 1.02573, 0.18725, NULL, 'palavras-chave'),
  -- Questão 90 · CH · Geografia · Espaço urbano e população · H27
  (2019, 90, 1, NULL, 'CH', 'Geografia', 'Espaço urbano e população', 27, 76955, 'A fome não é um problema técnico, pois ela não se deve à falta de alimentos, isso porque a fome convive hoje com as condições materiais para resolvê-la.

**PORTO-GONÇALVES, C. W. Geografia da riqueza, fome e meio ambiente. In: OLIVEIRA, A. U.; MARQUES, M. I. M. (Org.).O campo no século XXI: território de vida, de luta e de construção da justiça social. São Paulo: Casa Amarela; Paz e Terra, 2004 (adaptado).**

O texto demonstra que o problema alimentar apresentado tem uma dimensão política por estar associado ao(à):', 'B', NULL, NULL, NULL, 'Parâmetros não convergiram na calibração: item desconsiderado pelo INEP no cálculo da nota', 'palavras-chave'),
  -- Questão 91 · CN · Química · Soluções, ácidos, bases e sais · H27
  (2019, 91, 2, NULL, 'CN', 'Química', 'Soluções, ácidos, bases e sais', 27, 82364, 'Para realizar o desentupimento de tubulações de esgotos residenciais, é utilizada uma mistura sólida comercial que contém hidróxido de sódio (NaOH) e outra espécie química pulverizada. Quando é adicionada água a essa mistura, ocorre uma reação que libera gás hidrogênio e energia na forma de calor, aumentando a eficiência do processo de desentupimento. Considere os potenciais padrão de redução (E0) da água e de outras espécies em meio básico, expresso no quadro.

![](/midia/enem/2019/q091/370c4e55-9b9c-49c0-be8f-fd4d6ee6a40d.webp)

Qual é a outra espécie que está presente na composição da mistura sólida comercial para aumentar sua eficiência?', 'A', 2.43167, 1.13773, 0.22233, NULL, 'palavras-chave'),
  -- Questão 92 · CN · Física · Eletricidade e magnetismo · H23
  (2019, 92, 2, NULL, 'CN', 'Física', 'Eletricidade e magnetismo', 23, 117836, 'As redes de alta tensão para transmissão de energia elétrica geram campo magnético variável o suficiente para induzir corrente elétrica no arame das cercas. Tanto os animais quanto os funcionários das propriedades rurais ou das concessionárias de energia devem ter muito cuidado ao se aproximarem de uma cerca quando esta estiver próxima a uma rede de alta tensão, pois, se tocarem no arame da cerca, poderão sofrer choque elétrico.

Para minimizar este tipo de problema, deve-se:', 'A', 1.87838, 1.45214, 0.07496, NULL, 'palavras-chave'),
  -- Questão 93 · CN · Biologia · Saúde e doenças · H30
  (2019, 93, 2, NULL, 'CN', 'Biologia', 'Saúde e doenças', 30, 29776, 'A esquistossomose (barriga-d’água) caracteriza-se pela inflamação do fígado e do baço causada pelo verme Schistosoma mansoni (esquistossomo). O contágio ocorre depois que larvas do verme são liberadas na água pelo caramujo do gênero Biomphalaria, seu hospedeiro intermediário, e penetram na pela humana. Após o diagnóstico, o tratamento tradicional utiliza medicamentos por via oral para matar o parasita dentro do corpo. Uma nova estratégia terapêutica baseia-se na utilização de uma vacina, feita a partir de uma proteína extraída do verme, que induz o organismo humano a produzir anticorpos para combater e prevenir a doença.

**Instituto Oswaldo Cruz/Fundação Oswaldo Cruz (IOC/Fiocruz)**. _Fiocruz anuncia nova fase de vacina para esquistossomose_.  
**Disponível em:** http://agencia.fiocruz.br. Acesso em: 3 maio 2019 (adaptado).

Uma vantagem da vacina em relação ao tratamento tradicional é que ela poderá', 'E', 2.80865, 0.58402, 0.21207, NULL, 'palavras-chave'),
  -- Questão 94 · CN · Física · Calor e termodinâmica · H3
  (2019, 94, 2, NULL, 'CN', 'Física', 'Calor e termodinâmica', 3, 117999, 'Em 1962, um _jingle_ (vinheta musical) criado por Heitor Carillo fez tanto sucesso que extrapolou as fronteiras do rádio e chegou à televisão ilustrado por um desenho animado. Nele, uma pessoa respondia ao fantasma que batia em sua porta, personificando o “frio”, que não o deixaria entrar, pois não abriria a porta e compraria lãs e cobertores para aquecer sua casa. Apesar de memorável, tal comercial televisivo continha incorreções a respeito de conceitos físicos relativos à calorimetria.

DUARTE, M. **Jingle é a alma do negócio: livro revela os bastidores das músicas de propagandas.** Disponível em: https://guiadoscuriosos.uol.com.br. Acesso em: 24 abr. 2019 adaptado).

Para solucionar essas incorreções, deve-se associar à porta e aos cobertores, respectivamente, as funções de:', 'C', 3.76618, 0.41535, 0.10709, NULL, 'palavras-chave'),
  -- Questão 95 · CN · Química · Oxirredução, eletroquímica e termoquímica · H9
  (2019, 95, 2, NULL, 'CN', 'Química', 'Oxirredução, eletroquímica e termoquímica', 9, 117746, 'Glicólise é um processo que ocorre nas células, convertendo glicose em piruvato. Durante a prática de exercícios físicos que demandam grande quantidade de esforço, a glicose é completamente oxidada na presença de O2. Entretanto, em alguns casos, as células musculares podem sofrer um déficit de O2 e a glicose ser convertida em duas moléculas de ácido lático. As equações termoquí micas para a combustão dá glicose e do ácido lático são, respectivamente, mostradas a seguir:

![](/midia/enem/2019/q095/a5f7a986-8041-4c8b-b522-7d5a67648fbd.webp)

O processo anaeróbico é menos vantajoso energeticamente porque', 'A', 1.2139, 2.21432, 0.09924, NULL, 'palavras-chave'),
  -- Questão 96 · CN · Biologia · Ecologia e meio ambiente · H4
  (2019, 96, 2, NULL, 'CN', 'Biologia', 'Ecologia e meio ambiente', 4, 86521, 'No quadro estão apresentadas informações sobre duas estratégias de sobrevivência que podem ser adotadas por algumas espécies de seres vivos.

![](/midia/enem/2019/q096/0de2fce4-9bf1-49da-93ee-c5433ded2f95.webp)

Na recuperação de uma área desmatada deveriam ser reintroduzidas primeiramente as espécies que adotam qual estratégia?', 'C', 1.71979, 0.25498, 0.14498, NULL, 'palavras-chave'),
  -- Questão 97 · CN · Biologia · Botânica e diversidade dos seres vivos · H28
  (2019, 97, 2, NULL, 'CN', 'Biologia', 'Botânica e diversidade dos seres vivos', 28, 31718, 'As cutias, pequenos roedores das zonas tropicais, transportam pela boca as sementes que caem das árvores, mas, em vez de comê-las, enterram-nas em outro lugar. Esse procedimento lhes permite salvar a maioria de suas sementes enterradas para as épocas mais secas, quando não há frutos maduros disponíveis. Cientistas descobriram que as cutias roubam as sementes enterradas por outra, e esse comportamento de “ladroagem” faz com que uma mesma semente possa ser enterrada dezenas de vezes.

**Disponível em:** http://chc.cienciahoje.uol.com.br. Acesso em: 30 jul. 2012.

Essa “ladroagem” está associada à relação de', 'D', 1.90483, 0.48421, 0.21286, NULL, 'palavras-chave'),
  -- Questão 98 · CN · Física · Ondas, óptica e radiação · H22
  (2019, 98, 2, NULL, 'CN', 'Física', 'Ondas, óptica e radiação', 22, 89150, 'Os olhos humanos normalmente têm três tipos de cones responsáveis pela percepção das cores: um tipo para tons vermelhos, um para tons azuis e outro para tons verdes. As diversas cores que enxergamos são o resultado da percepção das cores básicas, como indica a figura.

![Diagrama com três círculos sobrepostos, Vermelho, Verde e Azul. A sobreposição de Vermelho e Verde é Amarelo; de Verde e Azul, Ciano; de Vermelho e Azul, Magenta; e a dos três, no centro, Branco.](/midia/enem/2019/q098/q098-cores.webp)

A protanopia é um tipo de daltonismo em que há diminuição ou ausência de receptores da cor vermelha. Considere um teste com dois voluntários: uma pessoa com visão normal e outra com caso severo de protanopia. Nesse teste, eles devem escrever a cor dos cartões que lhes são mostrados. São utilizadas as cores indicadas na figura.

Para qual cartão os dois voluntários identificarão a mesma cor?', 'E', 3.482, 0.29664, 0.15617, NULL, 'habilidade'),
  -- Questão 99 · CN · Química · Química ambiental e energia · H27
  (2019, 99, 2, NULL, 'CN', 'Química', 'Química ambiental e energia', 27, 117988, 'A cada safra, a quantidade de café beneficiado é igual à quantidade de resíduos gerados pelo seu beneficiamento. O resíduo pode ser utilizado como fertilizante, pois contém cerca de 6,5% de pectina (um polissacarídeo), aproximadamente 25% de açúcares fermentáveis (frutose, sacarose e galactose), bem como resíduos de alcaloides (compostos aminados) que não foram extraídos no processo.

LIMA, L. K. S. et. al. Utilização de resíduo oriundo da torrefação do café na agricultura em substituição à adubação convencional. **ACSA – Agropecuária Científica no Semi-Árido**, v. 10, n. 1, jan.-mar., 2014 (adaptado).

Esse resíduo contribui para a fertilidade do solo, pois', 'A', 3.11909, 0.80483, 0.08561, NULL, 'palavras-chave'),
  -- Questão 100 · CN · Biologia · Botânica e diversidade dos seres vivos · H29
  (2019, 100, 2, NULL, 'CN', 'Biologia', 'Botânica e diversidade dos seres vivos', 29, 7529, 'Um alimento orgânico deve apresentar em sua embalagem o selo de uma instituição certificadora, garantindo ao consumidor que, além de ser um alimento isento de agrotóxicos, também é produzido com técnicas planejadas e controladas. A técnica de produção desses alimentos causa menor impacto aos recursos naturais, contribuindo para melhorar a qualidade de vida das pessoas.

Nesse sistema de produção de alimentos vegetais, o controle de insetos é manejado por meio do(a)', 'D', 2.26543, 0.62256, 0.1662, NULL, 'palavras-chave'),
  -- Questão 101 · CN · Biologia · Citologia e bioquímica · H11
  (2019, 101, 2, NULL, 'CN', 'Biologia', 'Citologia e bioquímica', 11, 88853, 'A eritropoetina (EPO) é um hormônio endógeno secretado pelos rins que influencia a maturação dos eritrócitos. Suas formas recombinantes, sintetizadas em laboratório, têm sido usadas por alguns atletas em esportes de resistência na busca por melhores resultados. No entanto, a administração da EPO recombinante no esporte foi proibida pelo Comitê Olímpico Internacional e seu uso considerado _doping_.

MARTELLI, A. Eritropoetina: síntese e liberação fisiológica e o uso de sua forma recombinante no esporte. **Perspectivas Online**: biológicas & saúde, v. 10, n. 3, 2013 (adaptado).

Uma influência que esse doping poderá exercer na melhoria da capacidade física desses atletas está relacionada ao transporte de', 'C', 2.39212, 0.70901, 0.165, NULL, 'palavras-chave'),
  -- Questão 102 · CN · Física · Calor e termodinâmica · H7
  (2019, 102, 2, NULL, 'CN', 'Física', 'Calor e termodinâmica', 7, 117883, 'O objetivo de recipientes isolantes térmicos é minimizar as trocas de calor com o ambiente externo. Essa troca de calor é proporcional à condutividade térmica k e à área interna das faces do recipiente, bem como à diferença de temperatura entre o ambiente externo e o interior do recipiente, além de ser inversamente proporcional à espessura das faces.

A fim de avaliar a qualidade de dois recipientes **A** (40 cm x 40 cm x 40 cm) e **B** (60 cm x 40 cm x 40 cm) de faces de mesma espessura, uma estudante compara suas condutividades térmicas k**A** e k**B**. Para isso suspende, dentro de cada recipiente, blocos idênticos de gelo a 0°C, de modo que suas superfícies estejam em contato apenas com o ar. Após um intervalo de tempo, ela abre os recipientes enquanto ambos ainda contêm um pouco de gelo e verifica que a massa de gelo que se fundiu no recipiente **B** foi o dobro da que se fundiu no recipiente **A**.

A razão kA/kB é mais próxima de', 'B', 0.38139, 3.36471, 0.06869, NULL, 'palavras-chave'),
  -- Questão 103 · CN · Química · Soluções, ácidos, bases e sais · H19
  (2019, 103, 2, NULL, 'CN', 'Química', 'Soluções, ácidos, bases e sais', 19, 82490, 'Estudos mostram o desenvolvimento de biochips utilizados para auxiliar o diagnóstico de diabetes melito, doença evidenciada pelo excesso de glicose no organismo. O teste é simples e consiste em duas reações sequenciais na superfície do biochip, entre a amostra de soro sanguíneo do paciente, enzimas específicas e reagente (iodeto de potássio, KI), conforme mostrado na imagem.

![](/midia/enem/2019/q103/cc84e5e8-fb10-4b2e-86c9-f8ba99e46709.webp)

  Após a adição de soro sanguíneo, o fluxo desloca-se espontaneamente da esquerda para a direita (ii) promovendo reações sequenciais, conforme as equações 1 e 2. Na primeira, há conversão de glicose do sangue em ácido glucônico, gerando peróxido de hidrogênio:

![](/midia/enem/2019/q103/bb8d09e7-3c0d-4835-a4b4-92726af93cfc.webp)

O tipo de reação que ocorre na superfície do biochip, nas duas reações do processo, é', 'C', 1.75058, 1.02204, 0.23374, NULL, 'palavras-chave'),
  -- Questão 104 · CN · Biologia · Saúde e doenças · H12
  (2019, 104, 2, NULL, 'CN', 'Biologia', 'Saúde e doenças', 12, 111624, 'Algumas toneladas de medicamentos para uso humano e veterinário são produzidas por ano. Os fármacos são desenvolvidos para serem estáveis, mantendo suas propriedades químicas de forma a atender a um propósito terapêutico. Após o consumo de fármacos, parte de sua dosagem é excretada de forma inalterada, persistindo no meio ambiente. Em todo o mundo, antibióticos, hormônios, anestésicos, anti-inflamatórios, entre outros, são detectados em concentrações preocupantes no esgoto doméstico, em águas superficiais e de subsolo. Dessa forma, a ocorrância de fármacos residuais no meio ambiente pode apresentar efeitos adversos em organismos aquáticos e terrestres.

BILA, D. M.; DEZOTTI, M. Fármacos no meio ambiente. **Química Nova**, v. 26, n. 4, ago. 2003 (adaptado).

Qual ação minimiza a permanência desses contaminantes nos recursos hídricos?', 'D', 1.03081, -0.00312, 0.01163, NULL, 'palavras-chave'),
  -- Questão 105 · CN · Química · Modelos atômicos e tabela periódica · H22
  (2019, 105, 2, NULL, 'CN', 'Química', 'Modelos atômicos e tabela periódica', 22, 82236, 'Um teste de laboratório permite identificar alguns cátions metálicos ao introduzir uma pequena quantidade do material de interesse em uma chama de bico de Bunsen para, em seguida, observar a cor da luz emitida.

A cor observada é proveniente da emissão de radiação eletromagnética ao ocorrer a', 'D', 2.77263, 1.28601, 0.13618, NULL, 'palavras-chave'),
  -- Questão 106 · CN · Física · Mecânica: movimento e forças · H17
  (2019, 106, 2, NULL, 'CN', 'Física', 'Mecânica: movimento e forças', 17, 83441, '_Slackline_ é um esporte no qual o atleta deve se equilibrar e executar manobras estando sobre uma fita esticada. Para a prática do esporte, as duas extremidades da fita são fixadas de forma que ela fique a alguns centímetros do solo. Quando uma atleta de massa igual a 80 kg está exata mente no meio da fita, essa se desloca verticalmente, formando um ângulo de 10º com a horizontal, como es que matizado na figura. Sabe-se que a aceleração da gravidade é igual a 10 m s–2, cos (10º) = 0,98 e sen(10º) = 0,17.

![](/midia/enem/2019/q106/f357180a-5b02-4f26-ac32-c5c1c46c49bb.webp)

Qual é a força que a fita exerce em cada uma das árvores por causa da presença da atleta?', 'D', 4.60881, 1.94111, 0.12462, NULL, 'palavras-chave'),
  -- Questão 107 · CN · Biologia · Fisiologia humana e animal · H14
  (2019, 107, 2, NULL, 'CN', 'Biologia', 'Fisiologia humana e animal', 14, 19223, 'Na piscicultura, costumam-se usar larvas de _Artemia_ (crustáceo) para alimentar larvas de peixes. Ovos de _Artemia_ são colocados em garrafas com água salgada e, sob condições ótimas de temperatura, luz e oxigênio, eles eclodem, liberando suas larvas, também conhecidas como náuplios. Para recolher os náuplios, coloca-se uma lâmpada branca fluorescente na boca da garrafa e estes começam a subir em direção ao gargalo.

Esse comportamento das artêmias é chamado de', 'B', 2.06769, -0.11974, 0.19742, NULL, 'habilidade'),
  -- Questão 108 · CN · Química · Modelos atômicos e tabela periódica · H24
  (2019, 108, 2, NULL, 'CN', 'Química', 'Modelos atômicos e tabela periódica', 24, 78504, 'Por terem camada de valência completa, alta energia de ionização e afinidade eletrônica praticamente nula, considerou-se por muito tempo que os gases nobres não formariam compostos químicos. Porém, em 1962, foi realizada com sucesso a reação entre o xenônio (camada de valência 5s25p6) e o hexafluoreto de platina e, desde então, mais compostos novos de gases nobres vêm sendo sintetizados. Tais compostos demonstram que não se pode aceitar acriticamente a regra do octeto, na qual se considera que, numa ligação química, os átomos tendem a adquirir estabilidade assumindo a configuração eletrônica de gás nobre. Dentre os compostos conhecidos, um dos mais estáveis é o difluoreto de xenônio, no qual dois átomos do halogênio flúor (camada de valência 2s22p5) se ligam covalentemente ao átomo de gás nobre para ficarem com oito elétrons de valência.

Ao se escrever a fórmula de Lewis do composto de xenônio citado, quantos elétrons na camada de valência haverá no átomo do gás nobre?', 'C', 3.20779, 1.67408, 0.16383, NULL, 'palavras-chave'),
  -- Questão 109 · CN · Física · Mecânica: movimento e forças · H20
  (2019, 109, 2, NULL, 'CN', 'Física', 'Mecânica: movimento e forças', 20, 7629, 'Na madrugada de 11 de março de 1978, partes de um foguete soviético reentraram na atmosfera acima da cidade do Rio de Janeiro e caíram no Oceano Atlântico. Foi um belo espetáculo, os inúmeros fragmentos entrando em ignição devido ao atrito com a atmosfera brilharam intensamente, enquanto “cortavam o céu”. Mas se a reentrada tivesse acontecido alguns minutos depois, teríamos uma tragédia, pois a queda seria na área urbana do Rio de Janeiro e não no oceano.

![](/midia/enem/2019/q109/5d498d28-3127-485c-996e-67b04ab7be50.webp)

De acordo com os fatos relatados, a velocidade angular do foguete em relação à Terra no ponto de reentrada era', 'B', 0.75316, 1.83643, 0.10672, NULL, 'palavras-chave'),
  -- Questão 110 · CN · Biologia · Genética e biotecnologia · H13
  (2019, 110, 2, NULL, 'CN', 'Biologia', 'Genética e biotecnologia', 13, 14273, 'Com base nos experimentos de plantas de Mendel, foram estabelecidos três princípios básicos, que são conhecidos como leis da uniformidade, segregação e distribuição independente. A lei da distribuição independente refere-se ao fato de que os membros de pares diferentes de genes segregam-se independentemente, uns dos outros, para a prole.

TURNPENNY, P. D. **Genética médica**. Rio de Janeiro: ELsevier, 2009 (adaptado).

Hoje, sabe-se que isso nem sempre é verdade. Por quê?', 'D', 3.90297, 2.19782, 0.05798, NULL, 'palavras-chave'),
  -- Questão 111 · CN · Física · Mecânica: movimento e forças · H20
  (2019, 111, 2, NULL, 'CN', 'Física', 'Mecânica: movimento e forças', 20, 97169, 'Em qualquer obra de construção civil é fundamental a utilização de equipamentos de proteção individual, tal como capacetes. Por exemplo, a queda livre de um tijolo de massa 2,5kg de uma altura de 5m, cujo impacto contra um capacete pode durar até 0,5s, resulta em uma força impulsiva média maior do que o peso do tijolo. Suponha que a aceleração gravitacional seja 10 m s–2 e que o efeito de resistência do ar seja desprezível.

A força impulsiva média gerada por esse impacto equivale ao peso de quantos tijolos iguais?', 'A', 5.93339, 1.98881, 0.13188, NULL, 'palavras-chave'),
  -- Questão 112 · CN · Química · Química orgânica · H23
  (2019, 112, 2, NULL, 'CN', 'Química', 'Química orgânica', 23, 49600, 'Os hidrocarbonetos são moléculas orgânicas com uma série de aplicações industriais. Por exemplo, eles estão presentes em grande quantidade nas diversas frações do petróleo e normalmente são separados por destilação fracionada, com base em suas temperaturas de ebulição. O quadro apresenta as principais frações obtidas na destilação do petróleo em diferentes faixas de temperaturas.

![](/midia/enem/2019/q112/ecd7cf64-31bd-4565-9589-443027a3f75b.webp)

Na fração 4, a separação dos compostos ocorre em temperaturas mais elevadas porque', 'D', 1.14904, 2.36402, 0.1148, NULL, 'palavras-chave'),
  -- Questão 113 · CN · Física · Mecânica: movimento e forças · H21
  (2019, 113, 2, NULL, 'CN', 'Física', 'Mecânica: movimento e forças', 21, 96556, 'O espectrômetro de massa de tempo de voo é um dispositivo utilizado para medir a massa de íons. Nele, um íon de carga elétrica q é lançado em uma região de campo magnético constante B, descrevendo uma trajetória helicoidal, conforme a figura. Essa trajetória é formada pela composição de um movimento circular uniforme no plano yz e uma translação ao longo do eixo x. A vantagem desse dispositivo é que a velocidade angular do movimento helicoidal do íon é independente de sua velocidade inicial. O dispositivo então mede o tempo t de voo para N voltas do íon. Logo, com base nos valores q, B, N e t, pode-se determinar a massa do íon.

![](/midia/enem/2019/q113/988df221-f38a-45ba-89fb-5d2bf6c64827.webp)

A massa do íon medida por esse dispositivo será', 'A', 1.66258, 1.3767, 0.17468, NULL, 'palavras-chave'),
  -- Questão 114 · CN · Biologia · Saúde e doenças · H8
  (2019, 114, 2, NULL, 'CN', 'Biologia', 'Saúde e doenças', 8, 39290, 'Na família Retroviridae encontram-se diversos vírus que infectam aves e mamíferos, sendo caracterizada pela produção de DNA a partir de uma molécula de RNA. Alguns retrovírus infectam exclusivamente humanos, não necessitando de outros hospedeiros, reservatórios ou vetores biológicos. As infecções ocasionadas por esses vírus vêm causando mortes e grandes prejuízos ao desenvolvimento social e econômico. Nesse contexto, pesquisadores têm produzido medicamentos que contribuem para o tratamento dessas doenças.

Que avanços tecnológicos têm contribuído para o tratamento dessas infecções virais?', 'E', 2.00073, 0.8684, 0.16452, NULL, 'palavras-chave'),
  -- Questão 115 · CN · Química · Materiais, ligações e propriedades · H26
  (2019, 115, 2, NULL, 'CN', 'Química', 'Materiais, ligações e propriedades', 26, 89298, 'O concreto utilizado na construção civil é um material formado por cimento misturado a areia, a brita e a água.

A areia é normalmente extraída de leitos de rios e a brita, oriunda da fragmentação de rochas. Impactos ambientais gerados no uso do concreto estão associados à extração de recursos minerais e ao descarte indiscriminado desse material. Na tentativa de reverter esse quadro, foi proposta a utilização de concreto reciclado moído em substituição ao particulado rochoso graúdo na fabricação de novo concreto, obtendo um material com as mesmas propriedades que o anterior.

O benefício ambiental gerado nessa proposta é a redução do(a):', 'A', 1.02022, 0.29761, 0.0167, NULL, 'palavras-chave'),
  -- Questão 116 · CN · Biologia · Citologia e bioquímica · H15
  (2019, 116, 2, NULL, 'CN', 'Biologia', 'Citologia e bioquímica', 15, 55328, 'A fluidez da membrana celular é caracterizada pela capacidade de movimento das moléculas componentes dessa estrutura. Os seres vivos mantêm essa propriedade de duas formas: controlando a temperatura e/ou alterando a composição lipídica da membrana. Neste último aspecto, o tamanho e o grau de insaturação das caudas hidrocarbônicas dos fosfolipídios, conforme representados na figura, influenciam significativamente a fluidez. Isso porque quanto maior for a magnitude das interações entre os fosfolipídios, menor será a fluidez da membrana.

![](/midia/enem/2019/q116/5a999021-a208-4ea8-a24b-dc0b566cb336.webp)

Qual das bicamadas lipídicas apresentadas possui maior fluidez?', 'B', 0.54974, 0.97948, 0.05877, NULL, 'palavras-chave'),
  -- Questão 117 · CN · Física · Calor e termodinâmica · H21
  (2019, 117, 2, NULL, 'CN', 'Física', 'Calor e termodinâmica', 21, 89515, 'Em uma aula experimental de calorimetria, uma professora queimou 2,5 g de castanha-de-caju crua para aquecer 350 g de água, em um recipiente apropriado para diminuir as perdas de calor. Com base na leitura da tabela nutricional a seguir e da medida da temperatura da água, após a queima total do combustível, ela concluiu que 50% da energia disponível foi aproveitada. O calor específico da água é 1 cal g−1 °C−1, e sua temperatura inicial era de 20 °C.

![](/midia/enem/2019/q117/38ccfab9-fd06-4288-b638-47045b097fa8.webp)

Qual foi a temperatura da água, em grau Celsius, medida ao final do experimento?', 'C', 3.14647, 1.67856, 0.32644, NULL, 'palavras-chave'),
  -- Questão 118 · CN · Química · Materiais, ligações e propriedades · H25
  (2019, 118, 2, NULL, 'CN', 'Química', 'Materiais, ligações e propriedades', 25, 117868, 'Grupos de pesquisa em todo o mundo vêm buscando soluções inovadoras, visando à produção de dispositivos para a geração de energia elétrica. Dentre eles, pode-se destacar as baterias de zinco-ar, que combinam o oxigênio atmosférico e o metal zinco em um eletrólito aquoso de caráter alcalino. O esquema de funcionamento da bateria zinco-ar está apresentado na figura.

![](/midia/enem/2019/q118/eaf08f30-2189-4cb7-8b6c-2ecbc7e1d9d8.webp)

No funcionamento da bateria, a espécie química formada no ânodo é:', 'E', 0.05808, 8.96186, 0.22071, NULL, 'palavras-chave'),
  -- Questão 119 · CN · Física · Eletricidade e magnetismo · H6
  (2019, 119, 2, NULL, 'CN', 'Física', 'Eletricidade e magnetismo', 6, 117890, 'Dois amigos se encontram em um posto de gasolina para calibrar os pneus de suas bicicletas. Uma das bicicletas é de corrida (bicicleta **A**) e a outra, de passeio (bicicleta **B**). Os pneus de ambas as bicicletas têm as mesmas características, exceto que a largura dos pneus de **A** é menor que a largura dos pneus de **B**. Ao calibrarem os pneus das bicicletas **A** e **B**, respectivamente com pressões de calibração p**A** e p**B**, os amigos observam que o pneu da bicicleta **A** deforma, sob mesmos esforços, muito menos que o pneu da bicicleta **B**. Pode-se considerar que as massas de ar comprimido no pneu da bicicleta **A**, m**A**, e no pneu da bicicleta **B**, m**B**, são diretamente proporcionais aos seus volumes.

Comparando as pressões e massas de ar comprimido nos pneus das bicicletas, temos:', 'B', 1.85268, 0.99689, 0.12401, NULL, 'habilidade'),
  -- Questão 120 · CN · Química · Modelos atômicos e tabela periódica · H18
  (2019, 120, 2, NULL, 'CN', 'Química', 'Modelos atômicos e tabela periódica', 18, 54381, 'A utilização de corantes na indústria de alimentos é bastante difundida e a escolha por corantes naturais vem sendo mais explorada por diversas razões. A seguir são mostradas três estruturas de corantes naturais.

![](/midia/enem/2019/q120/49763061-1751-455a-9126-53c2a7c968dd.webp)

A propriedade comum às estruturas que confere cor a esses compostos é a presença de', 'A', 3.20714, 2.14905, 0.08067, NULL, 'palavras-chave'),
  -- Questão 121 · CN · Física · Energia, trabalho e potência · H6
  (2019, 121, 2, NULL, 'CN', 'Física', 'Energia, trabalho e potência', 6, 117979, 'Numa feira de ciências, um estudante utilizará o disco de Maxwell (ioiô) para demonstrar o princípio da conservação da energia. A apresentação consistirá em duas etapas.

Etapa 1 – a explicação de que, à medida que o disco desce, parte de sua energia potencial gravitacional é transformada em energia cinética de translação e energia cinética de rotação;

Etapa 2 – o cálculo da energia cinética de rotação do disco no ponto mais baixo de sua trajetória, supondo o sistema conservativo.

Ao preparar a segunda etapa, ele considera a aceleração da gravidade igual a 10 ms–2 e a velocidade linear do centro de massa do disco desprezível em comparação com a velocidade angular. Em seguida, mede a altura do topo do disco em relação ao chão no ponto mais baixo de sua trajetória, obtendo da altura da haste do brinquedo. As especificações de tamanho do brinquedo, isto é, de comprimento ( C ), largura (L) e altura (A), assim como da massa de seu disco de metal, foram encontradas pelo estudante no recorte de manual ilustrado a seguir.

![](/midia/enem/2019/q121/f45d3a71-7bfd-4721-9c1b-9acce7be5740.webp)

O resultado do cálculo da etapa 2, em joule, é:', 'B', 1.19339, 2.04675, 0.26041, NULL, 'palavras-chave'),
  -- Questão 122 · CN · Química · Transformações e reações químicas · H18
  (2019, 122, 2, NULL, 'CN', 'Química', 'Transformações e reações químicas', 18, 83609, 'O odor que permanece nas mãos após o contato com alho pode ser eliminado pela utilização de um “sabonete de aço inoxidável”, constituído de aço inox (74%), cromo e níquel. A principal vantagem desse “sabonete” é que ele não se desgasta com o uso. Considere que a principal substância responsável pelo odor de alho é a alicina (estrutura I) e que, para que o odor seja eliminado, ela seja transformada na estrutura II.

![](/midia/enem/2019/q122/d57fcd33-51c0-4d68-867c-486af8e201d1.webp)

Na conversão de I em II, o “sabonete” atuará como um:', 'E', NULL, NULL, NULL, 'Parâmetros não convergiram na calibração: item desconsiderado pelo INEP no cálculo da nota', 'palavras-chave'),
  -- Questão 123 · CN · Biologia · Ecologia e meio ambiente · H10
  (2019, 123, 2, NULL, 'CN', 'Biologia', 'Ecologia e meio ambiente', 10, 60311, 'A poluição radioativa compreende mais de 200 nuclídeos, sendo que, do ponto de vista de impacto ambiental, destacam-se o césio-137 e o estrôncio-90. A maior contribuição de radionuclídeos antropogênicos no meio marinho ocorreu durante as décadas de 1950 e 1960, como resultado dos testes nucleares realizados na atmosfera. O estrôncio-90 pode se acumular nos organismos vivos e em cadeias alimentares e, em razão de sua semelhança química, pode participar no equilíbrio com carbonato e substituir cálcio em diversos processos biológicos.

**FIGUEIRA, R. C. L.; CUNHA, I. I. L. A contaminação dos oceanos por radionuclídeos antropogênicos. Química Nova, n. 21, 1998 (adaptado).**

Ao entrar numa cadeia alimentar da qual o homem faz parte, em qual tecido do organismo humano o estrôncio 90 será acumulado predominantemente?', 'E', 2.79351, 0.15609, 0.14102, NULL, 'palavras-chave'),
  -- Questão 124 · CN · Química · Soluções, ácidos, bases e sais · H8
  (2019, 124, 2, NULL, 'CN', 'Química', 'Soluções, ácidos, bases e sais', 8, 81478, 'Uma das técnicas de reciclagem química do polímero PET \[poli(tereftalato de etileno)\] gera o tereftalato de metila e o etanodiol, conforme o esquema de reação, e ocorre por meio de uma reação de transesterificação.

![](/midia/enem/2019/q124/24b5f137-a249-4cc7-aad5-0cfb8b5c94f9.webp)

O composto A, representado no esquema de reação, é o:', 'B', 2.37739, 1.59193, 0.20921, NULL, 'palavras-chave'),
  -- Questão 125 · CN · Biologia · Evolução · H16
  (2019, 125, 2, NULL, 'CN', 'Biologia', 'Evolução', 16, 83526, 'Durante sua evolução, as plantas apresentaram grande diversidade de características, as quais permitiram sua sobrevivência em diferentes ambientes. Na imagem, cinco dessas características estão indicadas por números.

![](/midia/enem/2019/q125/b5c83454-33b7-446f-968d-3992812178ee.webp)

A aquisição evolutiva que permitiu a conquista definitiva do ambiente terrestre pelas plantas está indicada pelo número:', 'C', 1.62997, 1.70518, 0.1628, NULL, 'palavras-chave'),
  -- Questão 126 · CN · Física · Eletricidade e magnetismo · H5
  (2019, 126, 2, NULL, 'CN', 'Física', 'Eletricidade e magnetismo', 5, 111601, 'Uma casa tem um cabo elétrico mal dimensionado, de resistência igual a 10, que a conecta à rede elétrica de 120V. Nessa casa, cinco lâmpadas, de resistência igual a 200, estão conectadas ao mesmo circuito que uma televisão de resistência igual a 50, conforme ilustrado no esquema. A televisão funciona apenas com tensão entre 90V e 130V.

![](/midia/enem/2019/q126/cd4b4ead-40f5-4d46-9f98-a30a4849cd5e.webp)

O número máximo de lâmpadas que podem ser ligadas sem que a televisão pare de funcionar é:', 'B', 7.09582, 2.42384, 0.23686, NULL, 'palavras-chave'),
  -- Questão 127 · CN · Biologia · Citologia e bioquímica · H9
  (2019, 127, 2, NULL, 'CN', 'Biologia', 'Citologia e bioquímica', 9, 111545, 'O 2,4-dinitrofenol (DNP) é conhecido como desacoplador da cadeia de elétrons na mitocôndria e apresenta um efeito emagrecedor. Contudo, por ser perigoso e pela ocorrência de casos letais, seu uso como medicamento é proibido em diversos países, inclusive no Brasil. Na mitocôndria, essa substância captura, no espaço intermembranas, prótons (H+) provenientes da atividade das proteínas da cadeia respiratória, retornando-os à matriz mitocondrial. Assim, esses prótons não passam pelo transporte enzimático, na membrana interna.

**GRUNDLINGH, J. et. al. 2,4-Dinitrophenol (DNP): a Weight Loss Agent with Significant Acute Toxicity and Risk of Death. Journal of Medical Toxicology, v. 7, 2011 (adaptado).**

O efeito emagrecedor desse composto está relacionado ao(à):', 'E', 0.54124, 3.79854, 0.17374, NULL, 'palavras-chave'),
  -- Questão 128 · CN · Química · Modelos atômicos e tabela periódica · H17
  (2019, 128, 2, NULL, 'CN', 'Química', 'Modelos atômicos e tabela periódica', 17, 19407, 'Em 1808, Dalton publicou o seu famoso livro intitulado ***Um novo sistema de filosofia química*** (do original *A New System of Chemical Philosophy*), no qual continha os cinco postulados que serviam como alicerce da primeira teoria atômica da matéria fundamentada no método científico. Esses postulados são numerados a seguir:

1. A matéria é constituída de átomos indivisíveis.

2. Todos os átomos de um dado elemento químico são idênticos em massa e em todas as outras propriedades.

3. Diferentes elementos químicos têm diferentes tipos de átomos; em particular, seus átomos têm diferentes massas.

4. Os átomos são indestrutíveis e nas reações químicas mantêm suas identidades.

5. Átomos de elementos combinam com átomos de outros elementos em proporções de números inteiros pequenos para formar compostos.

Após o modelo de Dalton, outros modelos baseados em outros dados experimentais evidenciaram, entre outras coisas, a natureza elétrica da matéria, a composição e organização do átomo e a quantização da energia no modelo atômico.

OXTOBY, D. W.; GILLIS, H. P.; BUTLER, L. J. **Principles of Modern Chemistry**. Boston: Cengage Learning, 2012 (adaptado).

Com base no modelo atual que descreve o átomo, qual dos postulados de Dalton ainda é considerado correto?', 'E', 2.32962, 1.67314, 0.14993, NULL, 'palavras-chave'),
  -- Questão 129 · CN · Química · Soluções, ácidos, bases e sais · H7
  (2019, 129, 2, NULL, 'CN', 'Química', 'Soluções, ácidos, bases e sais', 7, 89772, 'Um dos parâmetros de controle de qualidade de polpas de frutas destinadas ao consumo como bebida é a acidez total expressa em ácido cítrico, que corresponde à massa dessa substância em 100 gramas de polpa de fruta. O ácido cítrico é uma molécula orgânica que apresenta três hidrogênios ionizáveis (ácido triprótico) e massa molar 192 g mol^{-1 }​−1​​. O quadro indica o valor mínimo desse parâmetro de qualidade para polpas comerciais de algumas frutas.

A acidez total expressa em ácido cítrico de uma amostra comercial de polpa de fruta foi determinada. No procedimento, adicionou-se água destilada a 2,2 g da amostra e, após a solubilização do ácido cítrico, o sólido remanescente foi filtrado. A solução obtida foi titulada com solução de hidróxido de sódio 0,01 mol L–1, em que se consumiram 24 mL da solução básica (titulante).

**BRASIL. Ministério da Agricultura e do Abastecimento. Instrução normativa n. 1, de 7 de janeiro de 2000. Disponível em: [www.agricultura.gov.br](http://www.agricultura.gov.br/). Acesso em: 9 maio 2019 (adaptado).**

![](/midia/enem/2019/q129/fb68419e-94f4-4764-b522-2f6e20300d02.webp)

Entre as listadas, a amostra analisada pode ser de qual polpa de fruta?', 'C', 0.67587, 1.59601, 0.02169, NULL, 'palavras-chave'),
  -- Questão 130 · CN · Química · Soluções, ácidos, bases e sais · H3
  (2019, 130, 2, NULL, 'CN', 'Química', 'Soluções, ácidos, bases e sais', 3, 24104, 'Uma cozinheira colocou sal a mais no feijão que estava cozinhando. Para solucionar o problema, ela acrescentou batatas cruas e sem tempero dentro da panela. Quando terminou de cozinhá-lo, as batatas estavam salgadas, porque absorveram parte do caldo com excesso de sal. Finalmente, ela adicionou água para completar o caldo do feijão.

O sal foi absorvido pelas batatas por:', 'E', 3.41094, 1.15715, 0.16829, NULL, 'palavras-chave'),
  -- Questão 131 · CN · Física · Mecânica: movimento e forças · H2
  (2019, 131, 2, NULL, 'CN', 'Física', 'Mecânica: movimento e forças', 2, 111705, 'A agricultura de precisão reúne técnicas agrícolas que consideram particularidades locais do solo ou lavoura a fim de otimizar o uso de recursos. Uma das formas de adquirir informações sobre essas particularidades é a fotografia aérea de baixa altitude realizada por um veículo aéreo não tripulado (vant). Na fase de aquisição é importante determinar o nível de sobreposição entre as fotografias. A figura ilustra como uma sequência de imagens é coletada por um vant e como são formadas as sobreposições frontais.

O operador do vant recebe uma encomenda na qual as imagens devem ter uma sobreposição frontal de 20% em um terreno plano. Para realizar a aquisição das imagens, seleciona uma altitude H fixa de voo de 1 000 m, a uma velocidade constante de 50 m s–1. A abertura da câmera fotográfica do vant é de 90º. Considere tg (45°) = 1.

**Natural Resources Canada. Concepts of Aerial Photography. Disponível em: [www.nrcan.gc.ca](http://www.nrcan.gc.ca/). Acesso em: 26 abr. 2019 (adaptado).**

![](/midia/enem/2019/q131/a2265fd0-0e5f-4119-baf0-00d89418d62c.webp)

Com que intervalo de tempo o operador deve adquirir duas imagens consecutivas?', 'B', 1.78669, 1.78124, 0.20473, NULL, 'palavras-chave'),
  -- Questão 132 · CN · Física · Ondas, óptica e radiação · H1
  (2019, 132, 2, NULL, 'CN', 'Física', 'Ondas, óptica e radiação', 1, 117875, 'A maioria das pessoas fica com a visão embaçada ao abrir os olhos debaixo d’água. Mas há uma exceção: o povo moken, que habita a costa da Tailândia. Essa característica se deve principalmente à adaptabilidade do olho e à plasticidade do cérebro, o que significa que você também, com algum treinamento, poderia enxergar relativamente bem debaixo d’água. Estudos mostraram que as pupilas de olhos de indivíduos moken sofrem redução significativa debaixo d’água, o que faz com que os raios luminosos incidam quase paralelamente ao eixo óptico da pupila.

**GISLÉN, A. et al. Visual Training Improves Underwater Vision in Children. Vision Research, n. 46, 2006 (adaptado).**

A acuidade visual associada à redução das pupilas é fisicamente explicada pela diminuição', 'D', 1.78539, 1.58564, 0.13602, NULL, 'palavras-chave'),
  -- Questão 133 · CN · Biologia · Citologia e bioquímica · H2
  (2019, 133, 2, NULL, 'CN', 'Biologia', 'Citologia e bioquímica', 2, 117642, 'O “The Kidney Project” é um projeto realizado por cientistas que pretendem desenvolver um rim biônico que executará a maioria das funções biológicas do órgão. O rim biônico possuirá duas partes que incorporam recentes avanços de nanotecnologia, filtração de membrana e biologia celular. Esse projeto significará uma grande melhoria na qualidade de vida para aquelas pessoas que dependem da hemodiálise para sobrevivência.

**Disponível em: [https://pharm.ucsf.edu](https://pharm.ucsf.edu/). Acesso em: 26 abr. 2019 (adaptado).**

O dispositivo criado promoverá diretamente a', 'A', 1.92967, 1.07472, 0.22014, NULL, 'palavras-chave'),
  -- Questão 134 · CN · Química · Transformações e reações químicas · H24
  (2019, 134, 2, NULL, 'CN', 'Química', 'Transformações e reações químicas', 24, 85548, 'Um experimento simples, que pode ser realizado com materiais encontrados em casa, é realizado da seguinte forma: adiciona-se um volume de etanol em um copo de vidro e, em seguida, uma folha de papel. Com o passar do tempo, observa-se um comportamento peculiar: o etanol se desloca sobre a superfície do papel, superando a gravidade que o atrai no sentido oposto, como mostra a imagem. Para parte dos estudantes, isso ocorre por causa da absorção do líquido pelo papel.

![](/midia/enem/2019/q134/daffa203-f0b6-42ad-aab7-0441961a2ed3.webp)

Do ponto de vista científico, o que explica o movimento do líquido é a', 'D', 2.96175, 0.58267, 0.11175, NULL, 'palavras-chave'),
  -- Questão 135 · CN · Física · Ondas, óptica e radiação · H1
  (2019, 135, 2, NULL, 'CN', 'Física', 'Ondas, óptica e radiação', 1, 84568, 'Quando se considera a extrema velocidade com que a luz se espalha por todos os lados e que, quando vêm de diferentes lugares, mesmo totalmente opostos, os raios luminosos se atravessam uns aos outros sem se atrapalharem, compreende-se que, quando vemos um objeto luminoso, isso não poderia ocorrer pelo transporte de uma matéria que venha do objeto até nós, como uma flecha ou bala atravessa o ar; pois certamente isso repugna bastante a essas duas propriedades da luz, principalmente a última.

**HUYGENS, C. in: MARTINS, R. A. Tratado sobre a luz, de Cristian Huygens. Caderno de História e Filosofia da Ciência, supl. 4, 1986.**

O texto contesta que concepção acerca do comportamento da luz?', 'C', 2.42831, 1.66707, 0.29842, NULL, 'palavras-chave'),
  -- Questão 136 · MT · Matemática · Geometria plana · H6
  (2019, 136, 2, NULL, 'MT', 'Matemática', 'Geometria plana', 6, 117635, 'Um grupo de países criou uma instituição responsável por organizar o Programa Internacional de Nivelamento de Estudos (PINE) com o objetivo de melhorar os índices mundiais de educação. Em sua sede foi construída uma escultura suspensa, com a logomarca oficial do programa, em três dimensões, que é formada por suas iniciais, conforme mostrada na figura.

![](/midia/enem/2019/q136/9375a019-d7c2-4cdc-8207-889ec77d0bc2.webp)

Essa escultura está suspensa por cabos de aço, de maneira que o espaçamento entre letras adjacentes é o mesmo, todas têm igual espessura e ficam dispostas em posição ortogonal ao solo, como ilustrado a seguir.

![](/midia/enem/2019/q136/42ff3b17-ad26-4814-9e64-2eca3a162056.webp)

Ao meio-dia, com o sol a pino, as letras que formam essa escultura projetam ortogonalmente suas sombras sobre o solo.

A sombra projetada no solo é', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 137 · MT · Matemática · Funções · H21
  (2019, 137, 2, NULL, 'MT', 'Matemática', 'Funções', 21, 9779, 'A _Hydrangea macrophyila_ é uma planta com flor azul ou cor-de-rosa, dependendo do pH do solo no qual está plantada. Em solo ácido (ou seja, com pH < 7) a flor é azul, enquanto que em solo alcalino (ou seja, com pH > 7) a flor é rosa. Considere que a _Hydrangea_ cor-de-rosa mais valorizada comercialmente numa determinada região seja aquela produzida em solo com pH inferior a 8.

Sabe-se que pH = – log10x, em que x é a concentração de íon hidrogênio (H+).

Para produzir a Hydrangea cor-de-rosa de maior valor comercial, deve-se preparar o solo de modo que x assuma', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 138 · MT · Matemática · Porcentagem e matemática financeira · H5
  (2019, 138, 2, NULL, 'MT', 'Matemática', 'Porcentagem e matemática financeira', 5, 111608, 'Uma pessoa, que perdeu um objeto pessoal quando visitou uma cidade, pretende divulgar nos meios de comunicação informações a respeito da perda desse objeto e de seu contato para eventual devolução. No entanto, ela lembra que, de acordo com o Art. 1 234 do Código Civil, poderá ter que pagar pelas despesas do transporte desse objeto até sua cidade e poderá ter que recompensar a pessoa que lhe restituir o objeto em, pelo menos, 5% do valor do objeto.

Ela sabe que o custo com transporte será de um quinto do valor atual do objeto e, como ela tem muito interesse em reavê-lo, pretende ofertar o maior percentual possível de recompensa, desde que o gasto total com as despesas não ultrapasse o valor atual do objeto.

Nessas condições, o percentual sobre o valor do objeto, dado como recompensa, que ela deverá ofertar é igual a', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 139 · MT · Matemática · Razão, proporção e regra de três · H15
  (2019, 139, 2, NULL, 'MT', 'Matemática', 'Razão, proporção e regra de três', 15, 111696, 'Uma empresa presta serviço de abastecimento de água em uma cidade. O valor mensal a pagar por esse serviço é determinado pela aplicação de tarifas, por faixas de consumo de água, sendo obtido pela adição dos valores correspondentes a cada faixa.

**•** Faixa 1: para consumo de até 6 m², valor fixo de R$12,00;

**•** Faixa 2: para consumo superior a 6 m³ e até 10 m³, tarifa de R$ 3,00 por metro cúbico ao que exceder a 6m³;

**•** Faixa 3: para consumo superior a 10 m³, tarifa de R$ 6,00 por metro cúbico ao que exceder a 10 m³. Sabe-se que nessa cidade o consumo máximo de água por residência é de 15 m² por mês.

O gráfico que melhor descreve o valor P, em real, a ser pago por mês, em função do volume V de água consumido, em metro cúbico, é', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 140 · MT · Matemática · Aritmética e conjuntos numéricos · H1
  (2019, 140, 2, NULL, 'MT', 'Matemática', 'Aritmética e conjuntos numéricos', 1, 63187, 'A gripe é uma infecção respiratória aguda de curtaduração causada pelo vírus influenza. Ao entrar no nosso organismo pelo nariz, esse vírus multiplica-se, disseminando-se para a garganta e demais partes das vias respiratórias, incluindo os pulmões. O vírus influenza é uma partícula esférica que tem um diâmetro interno de 0,00011 mm.

_Disponível em: www.gripenet.pt._

_Acesso em: 2 nov. 2013 (adaptado)._

Em notação científica, o diâmetro interno do vírus influenza, em mm, é', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 141 · MT · Matemática · Razão, proporção e regra de três · H17
  (2019, 141, 2, NULL, 'MT', 'Matemática', 'Razão, proporção e regra de três', 17, 117612, 'Em um jogo on-line, cada jogador procura subir de nível e aumentar sua experiência, que são dois parâmetros importantes no jogo, dos quais dependem as forças de defesa e de ataque do participante. A força de defesa de cada jogador é diretamente proporcional ao seu nível e ao quadrado de sua experiência, enquanto sua força de ataque é diretamente proporcional à sua experiência e ao quadrado do seu nível. Nenhum jogador sabe o nível ou a experiência dos demais. Os jogadores iniciam o jogo no nível 1 com experiência 1 e possuem força de ataque 2 e de defesa 1. Nesse jogo, cada participante se movimenta em uma cidade em busca de tesouros para aumentar sua experiência. Quando dois deles se encontram, um deles pode desafiar o outro para um confronto, sendo o desafiante considerado o atacante. Compara-se então a força de ataque do desafiante com a força de defesa do desafiado e vence o confronto ao confronto aquele cuja força for maior. O vencedor do desafio aumenta seu nível em uma unidade. Caso haja empate no confronto, ambos os jogadores aumentam seus níveis em uma unidade.

Durante um jogo, o jogador J1 de nível 4 e experiência 5, irá atacar o jogador J2, de nível 2 e experiência 6.

O jogador J1, venceu esse confronto porque a diferença entre sua força de ataque e a força de defesa de seu oponente era', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 142 · MT · Matemática · Geometria plana · H9
  (2019, 142, 2, NULL, 'MT', 'Matemática', 'Geometria plana', 9, 63808, 'Em um condomínio, uma área pavimentada, que tem a forma de um círculo com diâmetro medindo 6m, é cercado por grama. A administração do condomínio deseja ampliar essa área, mantendo seu formato circular, e aumentando, em 8m, o diâmetro dessa região, mantendo o revestimento da parte já existente. O condomínio dispõe, em estoque, de material suficiente para pavimentar mais 100 m² de área.

O síndico do condomínio irá avaliar se esse material disponível será suficiente para pavimentar a região a ser ampliada.

Utilize 3 como aproximação para π.

A conclusão correta a que o síndico deverá chegar, considerando a nova área a ser pavimentada, é a de que o material disponível em estoque:', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 143 · MT · Matemática · Funções · H20
  (2019, 143, 2, NULL, 'MT', 'Matemática', 'Funções', 20, 54448, 'Os exercícios físicos são recomendados para o bom funcionamento do organismo, pois aceleram o metabolismo e, em consequência, elevam o consumo de calorias. No gráfico, estão registrados os valores calóricos, em kcal, gastos em cinco diferentes atividades físicas, em função do tempo dedicado às atividades, contado em minuto.

![](/midia/enem/2019/q143/ef507c14-34a0-479e-a532-193bf38c48ba.webp)

Qual dessas atividades físicas proporciona o maior consumo de quilocalorias por minuto?', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 144 · MT · Matemática · Aritmética e conjuntos numéricos · H1
  (2019, 144, 2, NULL, 'MT', 'Matemática', 'Aritmética e conjuntos numéricos', 1, 86432, 'Um professor aplica, durante os cinco dias úteis de uma semana, testes com quatro questões de múltipla escolha a cinco alunos. Os resultados foram representados na matriz.

Nessa matriz os elementos das linhas de 1 a 5 representam as quantidades de questões acertadas pelos alunos Ana, Bruno, Carlos, Denis e Érica, respectivamente, enquanto que as colunas de 1 a 5 indicam os dias da semana, de segunda-feira a sexta-feira, respectivamente, em que os testes foram aplicados.

![](/midia/enem/2019/q144/258eca74-8b97-4a70-8abd-c6fb7b964db4.webp)

O teste que apresentou maior quantidade de acertos foi o aplicado na', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 145 · MT · Matemática · Grandezas, medidas e escalas · H14
  (2019, 145, 2, NULL, 'MT', 'Matemática', 'Grandezas, medidas e escalas', 14, 23065, 'Um ciclista quer montar um sistema de marchas usando dois discos dentados na parte traseira de sua bicicleta, chamados catracas. A coroa é o disco dentado que é movimentado pelos pedais da bicicleta, sendo que a corrente transmite esse movimento às catracas, que ficam posicionadas na roda traseira da bicicleta.

As diferentes marchas ficam definidas pelos diferentes diâmetros das catracas, que são medidos conforme indicação na figura.

![](/midia/enem/2019/q145/a77a3c83-584a-4cb5-b194-9c6f84d84c26.webp)

O ciclista já dispõe de uma catraca com 7 cm de diâmetro e pretende incluir uma segunda catraca, de modo que, à medida em que a corrente passe por ela, a bicicleta avance 50% a mais do que avançaria se a corrente passasse pela primeira catraca, a cada volta completa dos pedais.

O valor mais próximo da medida do diâmetro da segunda catraca, em centímetro e com uma casa decimal, é', 'C', NULL, NULL, NULL, 'Parâmetros não convergiram na calibração: item desconsiderado pelo INEP no cálculo da nota', 'habilidade'),
  -- Questão 146 · MT · Matemática · Porcentagem e matemática financeira · H26
  (2019, 146, 2, NULL, 'MT', 'Matemática', 'Porcentagem e matemática financeira', 26, 117798, 'O serviço de meteorologia de uma cidade emite relatórios diários com a previsão do tempo. De posse dessas informações, a prefeitura emite três tipos de alertas para a população:

• Alerta cinza: deverá ser emitido sempre que a previsão do tempo estimar que a temperatura será

inferior a 10 °C, e a umidade relativa do ar for inferior a 40%;

• Alerta laranja: deverá ser emitido sempre que a previsão do tempo estimar que a temperatura deve

variar entre 35 °C e 40 °C, e a umidade relativa do ar deve ficar abaixo de 30%;

• Alerta vermelho: deverá ser emitido sempre que a previsão do tempo estimar que a temperatura será superior a 40 ºC, e a umidade relativa do ar for inferior a 25%.

Um resumo da previsão do tempo nessa cidade, para um período de 15 dias, foi apresentado no gráfico.

Decorridos os 15 dias de validade desse relatório, um funcionário percebeu que, no período a que se refere o gráfico, foram emitidos os seguintes alertas:

• Dia 1: alerta cinza;

• Dia 12: alerta laranja;

• Dia 13: alerta vermelho.

Em qual(is) desses dias o(s) aviso(s) foi(ram) emitido(s) corretamente?', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 147 · MT · Matemática · Geometria plana · H12
  (2019, 147, 2, NULL, 'MT', 'Matemática', 'Geometria plana', 12, 30740, 'Uma administração municipal encomendou a pintura de dez placas de sinalização para colocar em seu patio de estacionamento.

O profissional contratado para o serviço inicial pintará o fundo de dez placas e cobrará um valor de acordo com a área total dessas placas. O formato de cada placa é um círculo de diâmetro d = 40 cm, que tangencia lados de um retângulo, sendo que o comprimento total da placa é h = 60 cm, conforme lustrado na figura. Use 3,14 como aproximação para π.

![](/midia/enem/2019/q147/c3302516-c198-425d-8d43-43cc3b344a8c.webp)

Qual é a soma das medidas das áreas, em centímetros quadrados, das dez placas?', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 148 · MT · Matemática · Geometria espacial · H12
  (2019, 148, 2, NULL, 'MT', 'Matemática', 'Geometria espacial', 12, 30436, 'O rótulo da embalagem de um cosmético informa que a dissolução de seu conteúdo, de acordo com suas especificações, rende 2,7 litros desse produto pronto para o uso. Uma pessoa será submetida a um tratamento estético em que deverá tomar um banho de imersão com esse produto numa banheira com capacidade de 0,3 m³.

Para evitar o transbordamento, essa banheira será preenchida em 80% de sua capacidade.

Para esse banho, o número mínimo de embalagens desse cosmético é', 'C', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 149 · MT · Matemática · Leitura de gráficos e tabelas · H24
  (2019, 149, 2, NULL, 'MT', 'Matemática', 'Leitura de gráficos e tabelas', 24, 117725, 'O _slogan_ “Se beber não dirija”, muito utilizado em campanhas publicitárias no Brasil, chama a atenção para o grave problema da ingestão de bebida alcoólica por motoristas e suas consequências para o trânsito. A gravidade desse problema pode ser percebida observando como o assunto é tratado pelo Código de Trânsito Brasileiro. Em 2013, a quantidade máxima de álcool permitida no sangue do condutor de um veículo, que já era pequena, foi reduzida, e o valor da multa para motoristas alcoolizados foi aumentado. Em consequência dessas mudanças, observou-se queda no número de acidentes registrados em uma suposta rodovia nos anos que se seguiram às mudanças implantadas em 2013, conforme dados no quadro.

![](/midia/enem/2019/q149/a18bc8fd-0b53-499d-a163-89abcc439a57.webp)

Suponha que a tendência de redução no número de acidentes nessa rodovia para os anos subsequentes seja igual à redução absoluta observada de 2014 para 2015.

Com base na situação apresentada, o número de acidentes esperados nessa rodovia em 2018 foi de', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 150 · MT · Matemática · Funções · H23
  (2019, 150, 2, NULL, 'MT', 'Matemática', 'Funções', 23, 84409, 'Uma pessoa se interessou em adquirir um produto anunciado em uma loja. Negociou com o gerente e conseguiu comprá-lo a uma taxa de juros compostos de 1% ao mês.  
O primeiro pagamento será um mês após a aquisição do produto, e no valor de R$ 202,00. O segundo pagamento será efetuado um mês após o primeiro, e terá o valor de R$ 204,02.  
Para concretizar a compra, o gerente emitirá uma nota fiscal com o valor do produto à vista negociado com o cliente, correspondendo ao financiamento aprovado.

O valor à vista, em real, que deverá constar na nota fiscal é de', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 151 · MT · Matemática · Razão, proporção e regra de três · H16
  (2019, 151, 2, NULL, 'MT', 'Matemática', 'Razão, proporção e regra de três', 16, 28434, 'Três sócios resolveram fundar uma fábrica. O investimento inicial foi de R$ 1 000 000,00. E, independentemente do valor que cada um investiu nesse primeiro momento, resolveram considerar que cada um deles contribuiu com um terço do investimento inicial.

Algum tempo depois, um quarto sócio entrou para a sociedade, e os quatro, juntos, investiram mais R$ 800 000,00 na fábrica. Cada um deles contribuiu com um quarto desse valor. Quando venderam a fábrica, nenhum outro investimento havia sido feito. Os sócios decidiram então dividir o montante de R$ 1 800 000,00 obtido com a venda, de modo proporcional à quantia total investida por cada sócio.

Quais os valores mais próximos, em porcentagens, correspondentes às parcelas financeiras que cada um dos més sócios iniciais e o quarto sócio, respectivamente, receberam?', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 152 · MT · Matemática · Razão, proporção e regra de três · H16
  (2019, 152, 2, NULL, 'MT', 'Matemática', 'Razão, proporção e regra de três', 16, 117607, 'Para contratar três máquinas que farão o reparo de vias rurais de um município, a prefeitura elaborou um edital que, entre outras cláusulas, previa:

• Cada empresa interessada só pode cadastrar uma única máquina para concorrer ao edital;

• O total de recursos destinados para contratar o conjunto das três máquinas é de R$ 31 000,00;

• O valor a ser pago a cada empresa será inversamente proporcional à idade de uso da máquina cadastrada pela empresa para o presente edital.

As três empresas vencedoras do edital cadastraram máquinas com 2, 3 e 5 anos de idade de uso.

Quanto receberá a empresa que cadastrou a máquina com maior idade de uso?', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 153 · MT · Matemática · Porcentagem e matemática financeira · H3
  (2019, 153, 2, NULL, 'MT', 'Matemática', 'Porcentagem e matemática financeira', 3, 30570, 'Segundo o Instituto Brasileiro de Geografia e Estatística (IBGE), o rendimento médio mensal dos trabalhadores brasileiros, no ano 2000, era de R$ 1.250,00. Já o Censo 2010 mostrou que, em 2010, esse valor teve um aumento de 7,2% em relação a 2000. Esse mesmo instituto projeta que, em 2020, o rendimento médio mensal dos trabalhadores brasileiros poderá ser 10% maior do que foi em 2010.

_IBGE. Censo 2010_. **Disponível em:** www.ibge.gov.br. Acesso em: 13 ago. 2012 (adaptado).

Supondo que as projeções do IBGE se realizem, o rendimento médio mensal dos brasileiros em 2020 será de', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 154 · MT · Matemática · Funções · H21
  (2019, 154, 2, NULL, 'MT', 'Matemática', 'Funções', 21, 84374, 'Charles Richter e Beno Gutenberg desenvolveram a escala Richter, que mede a magnitude de um terremoto.  
Essa escala pode variar de 0 a 10, com possibilidades de valores maiores.

O quadro mostra a escala de magnitude local (Ms) de um terremoto que é utilizada para descrevê-lo.

![](/midia/enem/2019/q154/1532ad8f-b399-4a11-8717-06b7620d0082.webp)

Para se calcular a magnitude local, usa-se a fórmula Ms = 3,30 + log(A.f), em que A representa a amplitude máxima da onda registrada por um sismógrafo em micrômetro (um) e f representa a frequência da onda, em hertz (Hz).

Ocorreu um terremoto com amplitude máxima de 2 000 μm e frequência de 0,2 Hz.

**Disponivel em:** http://cejarj.cecierj.edu.br. Acesso em: 1 fev. 2015 (adaptado).

Utilize 0,3 como aproximação para log 2. De acordo com os dados fornecidos, o terremoto ocorrido pode ser descrito como', 'C', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 155 · MT · Matemática · Sequências e progressões · H2
  (2019, 155, 2, NULL, 'MT', 'Matemática', 'Sequências e progressões', 2, 83754, 'Após o Fórum Nacional Contra a Pirataria (FNCP) incluir a linha de autopeças em campanha veiculada

contra a falsificação, as agências fiscalizadoras divulgaram que os cinco principais produtos de autopeças falsificados são: rolamento, pastilha de freio, caixa de direção, catalisador e amortecedor.

**Disponível em:** www.oficinabrasil.com.br. Acesso em: 25 ago. 2014 (adaptado).

Após uma grande apreensão, as peças falsas foram cadastradas utilizando-se a codificação

1: rolamento, 2: pastilha de freio, 3: caixa de direção, 4: catalisador e 5: amortecedor.

Ao final obteve-se a sequência; 5, 4, 3, 2, 1, 2, 3, 4, 5, 4, 3, 2, 1, 2, 3, 4, 5, 4, 3, 2, 1, 2, 3, 4,… que apresenta um padrão de formação que consiste na repetição de um bloco de números.

Essa sequência descreve a ordem em que os produtos apreendidos foram cadastrados.

O 2.015º. item cadastrado foi um(a)', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 156 · MT · Matemática · Aritmética e conjuntos numéricos · H3
  (2019, 156, 2, NULL, 'MT', 'Matemática', 'Aritmética e conjuntos numéricos', 3, 39708, 'Durante suas férias, oito amigos, dos quais dois são canhotos, decidem realizar um torneio de vôlei de praia.

Eles precisam formar quatro duplas para a realização do torneio. Nenhuma dupla pode ser formada por dois jogadores canhotos.

De quantas maneiras diferentes podem ser formadas essas quatro duplas?', 'C', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 157 · MT · Matemática · Geometria plana · H7
  (2019, 157, 2, NULL, 'MT', 'Matemática', 'Geometria plana', 7, 117950, 'As luminárias para um laboratório de matemática serão fabricadas em forma de sólidos geométricos.  
Uma delas terá a forma de um tetraedro truncado. Esse sólido é gerado a partir de secções paralelas a cada uma das faces de um tetraedro regular. Para essa luminária, as secções serão feitas de maneira que, em cada corte, um terço das arestas seccionadas serão removidas. Uma dessas secções está indicada na figura.

![](/midia/enem/2019/q157/e0eaf50b-03c5-42bc-832c-97f1431e7887.webp)

Essa luminária terá por faces', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 158 · MT · Matemática · Geometria espacial · H11
  (2019, 158, 2, NULL, 'MT', 'Matemática', 'Geometria espacial', 11, 117845, 'Comum em lançamentos de empreendimentos imobiliários, as maquetes de condomínios funcionam como uma ótima ferramenta de marketing para as construtoras, pois, além de encantar clientes, auxiliam de maneira significativa os corretores na negociação e venda de imóveis.

Um condomínio está sendo lançado em um novo bairro de uma cidade. Na maquete projetada pela construtora, em escala de 1 : 200, existe um reservatório de água com capacidade de 45 cm³.

Quando todas as famílias estiverem residindo no condomínio, a estimativa é que, por dia, sejam consumidos 30.000 litros de água.

Em uma eventual falta de água, o reservatório cheio será suficiente para abastecer o condomínio por quantos dias?', 'C', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 159 · MT · Matemática · Probabilidade · H30
  (2019, 159, 2, NULL, 'MT', 'Matemática', 'Probabilidade', 30, 117726, 'O dono de um restaurante situado às margens de uma rodovia percebeu que, ao colocar uma placa de propaganda de seu restaurante ao longo da rodovia, as vendas aumentaram. Pesquisou junto aos seus clientes e concluiu que a probabilidade de um motorista perceber uma placa de anúncio é 1/2.

Com isso, após autorização do órgão competente, decidiu instalar novas placas com anúncios de seu restaurante ao longo dessa rodovia, de maneira que a probabilidade de um motorista perceber pelo menos uma das placas instaladas fosse superior a 99/100.

A quantidade mínima de novas placas de propaganda a serem instaladas é', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 160 · MT · Matemática · Estatística · H28
  (2019, 160, 2, NULL, 'MT', 'Matemática', 'Estatística', 28, 8368, 'O preparador físico de um time de basquete dispõe de um plantel de 20 jogadores, com média de altura igual a 1,80 m.  
No último treino antes da estreia em um campeonato, um dos jogadores desfalcou o time em razão de uma séria contusão, forçando o técnico a contratar outro jogador para recompor o grupo.

Se o novo jogador é 0,20 m mais baixo que o anterior, qual é a média de altura, em metro, do novo grupo?', 'C', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 161 · MT · Matemática · Estatística · H27
  (2019, 161, 2, NULL, 'MT', 'Matemática', 'Estatística', 27, 13303, 'Em uma fábrica de refrigerantes, é necessário que se faça periodicamente o controle no processo de engarrafamento para evitar que sejam envasadas garrafas fora da especificação do volume escrito no rótulo.

Diariamente, durante 60 dias, foram anotadas as quantidades de garrafas fora dessas especificações. O resultado está apresentado no quadro.

![](/midia/enem/2019/q161/c315e1f9-d185-4689-9452-7113ed739e0e.webp)

A média diária de garrafas fora das especificações no período considerado é', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 162 · MT · Matemática · Grandezas, medidas e escalas · H10
  (2019, 162, 2, NULL, 'MT', 'Matemática', 'Grandezas, medidas e escalas', 10, 14324, 'O Sistema Métrico Decimal é o mais utilizado atualmente para medir comprimentos e distâncias. Em algumas atividades, porém, é possível observar a utilização de diferentes unidades de medida.  
Um exemplo disso pode ser observado no quadro.

![](/midia/enem/2019/q162/7c72d0de-cba7-453f-8334-dc9e95644073.webp)

Assim, um pé, em polegada, equivale a', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 163 · MT · Matemática · Aritmética e conjuntos numéricos · H4
  (2019, 163, 2, NULL, 'MT', 'Matemática', 'Aritmética e conjuntos numéricos', 4, 18002, 'O Índice de Desenvolvimento Humano (IDH) é uma medida usada para classificar os países pelo seu grau de desenvolvimento.  
Para seu cálculo, são levados em consideração a expectativa de vida ao nascer, tempo de escolaridade e renda per capita, entre outros.

O menor valor deste índice é zero e o maior é um. Cinco países foram avaliados e obtiveram os seguintes índices de desenvolvimento humano: o primeiro país recebeu um valor X, o segundo ![](/midia/enem/2019/q163/5bbf1fd4-c033-4134-8879-76ee2327342c.webp)​​​, o terceiro ​​​​![](/midia/enem/2019/q163/a47ac92d-ef25-4d00-a920-4e6be1bddae8.webp), o quarto X² e o último X³. Nenhum desses países zerou ou atingiu o índice máximo.

Qual desses países obteve o maior IDH?', 'C', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 164 · MT · Matemática · Geometria espacial · H13
  (2019, 164, 2, NULL, 'MT', 'Matemática', 'Geometria espacial', 13, 42803, 'Um mestre de obras deseja fazer uma laje com espessura de 5 cm utilizando concreto usinado, conforme as dimensões do projeto dadas na figura. O concreto para fazer a laje será fornecido por uma usina que utiliza caminhões com capacidades máximas de 2m³, 5m³ e 10m³ de concreto.

![](/midia/enem/2019/q164/ed128607-487b-4154-8a1b-3cc1bcc02a35.webp)

Qual a menor quantidade de caminhões, utilizando suas capacidades máximas, que o mestre de obras deverá pedir à usina de concreto para fazer a laje?', 'C', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 165 · MT · Matemática · Funções · H19
  (2019, 165, 2, NULL, 'MT', 'Matemática', 'Funções', 19, 117743, 'O álcool é um depressor do sistema nervoso central e age diretamente em diversos órgãos. A concentração de álcool no sangue pode ser entendida como a razão entre a quantidade _**q**_ de álcool ingerido, medida em grama, e o volume de sangue, em litro, presente no organismo do indivíduo. Em geral, considera-se que esse volume corresponda ao valor numérico dado por 8% da massa corporal **_m_** desse indivíduo, medida em quilograma. De acordo com a Associação Médica Americana, uma concentração alcoólica superior a 0,4 grama por litro de sangue é capaz de trazer prejuízos à saúde do indivíduo.

_Disponível em: http://cisa.org.br._ _Acesso em: 1 dez. 2018 (adaptado)._

A expressão relacionando q e m que representa a concentração alcoólica prejudicial à saúde do indivíduo, de acordo com a Associação Médica Americana, é', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 166 · MT · Matemática · Geometria plana · H8
  (2019, 166, 2, NULL, 'MT', 'Matemática', 'Geometria plana', 8, 10360, 'Construir figuras de diversos tipos, apenas dobrando e cortando papel, sem cola e sem tesoura, é a arte do _origami_ (_ori_ = dobrar; _kami_ = papel), que tem um significado altamente simbólico no Japão.

A base do _origami_ é o conhecimento do mundo por base do tato. Uma jovem resolveu construir um cisne usando técnica do _origami_, utilizando uma folha de papel de 18 cm por 12 cm.

Assim, começou por dobrar a folha conforme a figura.

![](/midia/enem/2019/q166/3133b67a-fdb3-4ce8-8371-67b7a04d89e4.webp)

Após essa primeira dobradura, a medida do segmento AE é', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 167 · MT · Matemática · Estatística · H29
  (2019, 167, 2, NULL, 'MT', 'Matemática', 'Estatística', 29, 31184, 'Os alunos de uma turma escolar foram divididos em dois grupos. Um grupo jogaria basquete, enquanto o outro jogaria futebol.

Sabe-se que o grupo de basquete é formado pelos alunos mais altos da classe e tem uma pessoa a mais do que o grupo de futebol.

A tabela seguinte apresenta informações sobre as alturas dos alunos da turma.

Os alunos P, J, F e M medem, respectivamente, 1,65m, 1,66m, 1,67m e 1,68m, e as suas alturas não são iguais a de nenhum outro colega da sala.

![](/midia/enem/2019/q167/8df2118f-dc0e-4a87-9163-13821fa2e168.webp)

Segundo essas informações, argumenta-se que os alunos P, J, F e M jogaram, respectivamente,', 'C', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 168 · MT · Matemática · Funções · H19
  (2019, 168, 2, NULL, 'MT', 'Matemática', 'Funções', 19, 8401, 'Uma empresa tem diversos funcionários. Um deles é o gerente, que recebe R$ 1000,00 por semana.  
Os outros funcionários são diaristas. Cada um trabalha 2 dias por semana, recebendo R$ 80,00 por dia trabalhado.

Chamando de X a quantidade total de funcionários da empresa, a quantia Y, em reais, que esta empresa gasta semanalmente para pagar seus funcionários é expressa por', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 169 · MT · Matemática · Geometria plana · H9
  (2019, 169, 2, NULL, 'MT', 'Matemática', 'Geometria plana', 9, 117818, 'Um aplicativo de relacionamentos funciona da seguinte forma: o usuário cria um perfil com foto e informações pessoais, indica as características dos usuários com quem deseja estabelecer contato e determina um raio de abrangência a partir da sua localização. O aplicativo identifica as pessoas que se encaixam no perfil desejado e que estão a uma distância do usuário menor ou igual ao raio de abrangência. Caso dois usuários tenham perfis compatíveis e estejam numa região de abrangência comum a ambos, o aplicativo promove o contato entre os usuários, o que é chamado de _match_.

O usuário P define um raio de abrangência com medida de 3 km e busca ampliar a possibilidade de obter um _match_ se deslocando para a região central da cidade, que concentra um maior número de usuários. O gráfico ilustra alguns bares que o usuário P costuma frequentar para ativar o aplicativo, indicados por I, II, III, IV e V.

Sabe-se que os usuários Q, R e S, cujas posições estão descritas pelo gráfico, são compatíveis com o usuário P, e que estes definiram raios de abrangência respectivamente iguais a 3 km, 2 km e 5 km.

![](/midia/enem/2019/q169/ff47c4f5-3e9b-42b5-adf5-40b08eb93a07.webp)

Com base no gráfico e nas afirmações anteriores, em qual bar o usuário P teria a possibilidade de um match com os usuários R, R e S, simultaneamente?', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 170 · MT · Matemática · Grandezas, medidas e escalas · H14
  (2019, 170, 2, NULL, 'MT', 'Matemática', 'Grandezas, medidas e escalas', 14, 117783, 'A bula de um antibiótico infantil, fabricado na forma de xarope, recomenda que sejam ministrados, diariamente, no máximo 500 mg desse medicamento para cada quilograma de massa do paciente. Um pediatra prescreveu a dosagem máxima desse antibiótico para ser ministrada diariamente a uma criança de 20 kg pelo período de 5 dias.

Esse medicamento pode ser comprado em frascos de 10 mL, 50 mL, 100 mL, 250 mL e 500 mL. Os pais dessa criança decidiram comprar a quantidade exata de medicamento que precisará ser ministrada no tratamento, evitando a sobra de medicamento.

Considere que 1 g desse medicamento ocupe um volume de 1 cm³.

A capacidade do frasco, em mililitro, que esses pais deverão comprar é', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 171 · MT · Matemática · Aritmética e conjuntos numéricos · H2
  (2019, 171, 2, NULL, 'MT', 'Matemática', 'Aritmética e conjuntos numéricos', 2, 83792, 'Uma empresa confecciona e comercializa um brinquedo formado por uma locomotiva, pintada na cor preta, mais 12 vagões de iguais formato e tamanho, numerados de 1 a 12. Dos 12 vagões, 4 são pintados na cor vermelha, 3 na cor azul, 3 na cor verde e 2 na cor amarela. O trem é montado utilizando-se uma locomotiva e 12 vagões, ordenados crescentemente segundo suas  numerações, conforme ilustrado na figura.

![](/midia/enem/2019/q171/c821eb9f-30e3-4fe1-84e7-8522a706223d.webp)

De acordo com as possíveis variações nas colorações dos vagões, a quantidade de trens que podem ser montados, expressa por meio de combinações, é dada por', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 172 · MT · Matemática · Leitura de gráficos e tabelas · H25
  (2019, 172, 2, NULL, 'MT', 'Matemática', 'Leitura de gráficos e tabelas', 25, 8442, 'O gráfico a seguir mostra a evolução mensal das vendas de certo produto de julho a novembro de 2011.

![](/midia/enem/2019/q172/4edb5f3b-3acb-4c8a-8f39-bdd23d843061.webp)

Sabe-se que o mês de julho foi o pior momento da empresa em 2011 e que o número de unidades vendidas desse produto em dezembro de 2011 foi igual à média aritmética do número de unidades vendidas nos meses de julho a novembro do mesmo ano.

O gerente de vendas disse, em uma reunião da diretoria, que, se essa redução no número de unidades vendidas de novembro para dezembro de 2011 se mantivesse constante nos meses subsequentes, as vendas só voltariam a ficar piores que julho de 2011 apenas no final de 2012.

O diretor financeiro rebateu imediatamente esse argumento mostrando que, mantida a tendência, isso aconteceria já em', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 173 · MT · Matemática · Estatística · H28
  (2019, 173, 2, NULL, 'MT', 'Matemática', 'Estatística', 28, 89634, 'Em um determinado ano, os computadores da receita federal de um país identificaram como inconsistentes 20% das declarações de imposto de renda que lhe foram encaminhadas.  
Uma declaração é classificada como inconsistente quando apresenta algum tipo de erro ou conflito nas informações prestadas. Essas declarações consideradas inconsistentes foram analisadas pelos auditores, que constataram que 25% delas eram fraudulentas.

Constatou-se, ainda, que, dentre as declarações que não apresentaram inconsistências, 6,25% eram fraudulentas.

Qual é a probabilidade de, nesse ano, a declaração de um contribuinte ser considerada inconsistente, dado que ela era fraudulenta?', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 174 · MT · Matemática · Leitura de gráficos e tabelas · H26
  (2019, 174, 2, NULL, 'MT', 'Matemática', 'Leitura de gráficos e tabelas', 26, 78445, 'A taxa de urbanização de um município é dada pela razão entre a população urbana e a população total do município (isto é, a soma das populações rural e urbana).

Os gráficos apresentam, respectivamente, a população urbana e a população rural de cinco municípios (I, II, III, IV, V) de uma mesma região estadual. Em reunião entre o governo do estado e os prefeitos desses municípios, ficou acordado que o município com maior taxa de urbanização receberá um investimento extra em infraestrutura.

![](/midia/enem/2019/q174/0daf8f71-8278-440e-bd88-2dbf13acb2e0.webp)

Segundo o acordo, qual município receberá o investimento extra?', 'C', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 175 · MT · Matemática · Geometria espacial · H8
  (2019, 175, 2, NULL, 'MT', 'Matemática', 'Geometria espacial', 8, 17642, 'Uma construtora pretende conectar um reservatório central (Rc) em formato de um cilindro, com raio interno igual a 2 m e altura interna igual a 3,30 m, a quatro reservatórios cilíndricos auxiliares (R1, R2, R3 e R4), os quais possuem raios internos e alturas internas medindo 1,5 m.

![](/midia/enem/2019/q175/6eeec785-2f50-4d22-b6da-0a4570b9f881.webp)

As ligações entre o reservatório central e os auxiliares são feitas por canos cilíndricos com 0,10 m de diâmetro interno e 20 m de comprimento, conectados próximos às bases de cada reservatório.  
Na conexão de cada um desses canos com o reservatório central ha registros que liberam ou interrompem o fluxo de água.

No momento em que o reservatório central está cheio e os auxiliares estão vazios, abrem-se os quatro registros e, após algum tempo, as alturas das colunas de água nos reservatórios se igualam, assim que cessa o fluxo de água entre eles, pelo princípio dos vasos comunicantes.

A medida, em metro, das alturas das colunas de água nos reservatórios auxiliares, após cessar o fluxo de água entre eles, é', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 176 · MT · Matemática · Porcentagem e matemática financeira · H18
  (2019, 176, 2, NULL, 'MT', 'Matemática', 'Porcentagem e matemática financeira', 18, 117767, 'Para construir uma piscina, cuja área total da superfície interna é igual a 40 m², uma construtora apresentou o seguinte orçamento:

• R$ 10 000,00 pela elaboração do projeto;

• R$ 40 000,00 pelos custos fixos;

• R$ 2 500,00 por metro quadrado para construção da área interna da piscina.

Após a apresentação do orçamento, essa empresa decidiu reduzir o valor de elaboração do projeto em 50%, mas recalculou o valor do metro quadrado para a construção da área interna da piscina, concluindo haver a necessidade de aumentá-lo em 25%. Além disso, a construtora pretende dar um desconto nos custos fixos, de maneira que o novo valor do orçamento seja reduzido em 10% em relação ao total inicial.

O percentual de desconto que a construtora deverá conceder nos custos fixos é de', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'palavras-chave'),
  -- Questão 177 · MT · Matemática · Funções · H21
  (2019, 177, 2, NULL, 'MT', 'Matemática', 'Funções', 21, 83955, 'Um grupo de engenheiros está projetando um motor cujo esquema de deslocamento vertical do pistão dentro da câmara de combustão esta representado na figura.

descreve como varia a altura h, medida em centímetro, da parte superior do pistão dentro da câmara de combustão, em função do tempo t, medido em segundo. Nas figuras estão indicadas as alturas do pistão em dois instantes distintos.

O valor do parâmetro β, que é dado por um número inteiro positivo, está relacionado com a velocidade de deslocamento do pistão. Para que o motor tenha uma boa potência, é necessário e suficiente que, em menos de 4 segundos após o início do funcionamento (instante t = 0), a altura da base do pistão alcance por três vezes o valor de 6 cm.

Para os cálculos, utilize 3 como aproximação para π.

![](/midia/enem/2019/q177/000e6ab5-5267-4411-a21d-3c05d89f2832.webp)

O menor valor inteiro a ser atribuído ao parâmetro β, de forma que o motor a ser construído tenha boa potência, é', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 178 · MT · Matemática · Leitura de gráficos e tabelas · H25
  (2019, 178, 2, NULL, 'MT', 'Matemática', 'Leitura de gráficos e tabelas', 25, 111593, 'Um comerciante, que vende somente pastel, refrigerante em lata e caldo de cana em copos, fez um levantamento das vendas realizadas durante a semana. O resultado desse levantamento está apresentado no gráfico.

![](/midia/enem/2019/q178/91a4ab56-2851-496f-9121-d38813d52781.webp)

Ele estima que venderá, em cada dia da próxima semana, uma quantidade de refrigerante em lata igual à soma das quantidades de refrigerante em lata e caldo de cana em copos vendidas no respectivo dia da ultima semana.

Quanto aos pastéis, estima vender, a cada dia da próxima semana, uma quantidade igual à quantidade de refrigerante em lata que prevê vender em tal dia. Já para o número de caldo de cana em copos, estima que as vendas diárias serão iguais às da ultima semana.

Segundo essas estimativas, a quantidade a mais de pastéis que esse comerciante deve vender na próxima semana é', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 179 · MT · Matemática · Funções · H20
  (2019, 179, 2, NULL, 'MT', 'Matemática', 'Funções', 20, 111518, 'Nos seis cômodos de uma casa há sensores de presença posicionados de forma que a luz de cada cômodo acende assim que uma pessoa nele adentra, e apaga assim que a pessoa se retira desse cômodo. Suponha que o acendimento e o desligamento sejam instantâneos.

O morador dessa casa visitou alguns desses cômodos, ficando exatamente um minuto em cada um deles. O gráfico descreve o consumo acumulado de energia, em watt x minuto, em função do tempo t, em minuto, das lâmpadas de LED dessa casa, enquanto a figura apresenta a planta baixa da casa, na qual os cômodos estão numerados de 1 a 6, com as potências das respectivas lâmpadas indicadas.

![](/midia/enem/2019/q179/3c23edf9-5531-4ae5-b328-9b0a6b31fdc1.webp)

A sequência de deslocamento pelos cômodos, conforme o consumo de energia apresentado no gráfico, é', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 180 · MT · Matemática · Aritmética e conjuntos numéricos · H4
  (2019, 180, 2, NULL, 'MT', 'Matemática', 'Aritmética e conjuntos numéricos', 4, 83994, 'Um casal planejou uma viagem e definiu como teto para o gasto diário um valor de até R$ 1 000,00. Antes de decidir o destino da viagem, fizeram uma pesquisa sobre a taxa de câmbio vigente para as moedas de cinco países que desejavam visitar e também sobre as estimativas de gasto diário em cada um, com o objetivo de escolher o destino que apresentasse o menor custo diário em real.

O quadro mostra os resultados obtidos com a pesquisa realizada.

![](/midia/enem/2019/q180/8813c78d-9c4b-4850-bbd4-f5591bd28537.webp)

Nessas condições, qual será o destino escolhido para a viagem?', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade')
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
  (2019, 1, 'espanhol', 'A', 'De sua formação identitária plural.'),
  (2019, 1, 'espanhol', 'B', 'Da condição nômade de seus antepassados.'),
  (2019, 1, 'espanhol', 'C', 'Da perda sofrida com o processo de migração.'),
  (2019, 1, 'espanhol', 'D', 'Da dívida do povo espanhol para com o povo árabe.'),
  (2019, 1, 'espanhol', 'E', 'De sua identificação com os elementos da natureza.'),
  (2019, 2, 'espanhol', 'A', 'Conhecer diferentes lugares.'),
  (2019, 2, 'espanhol', 'B', 'Fazer a diferença no mundo.'),
  (2019, 2, 'espanhol', 'C', 'Aproveitar todas as oportunidades.'),
  (2019, 2, 'espanhol', 'D', 'Obter uma formação acadêmica de excelência.'),
  (2019, 2, 'espanhol', 'E', 'Conquistar boas colocações no mundo do trabalho.'),
  (2019, 3, 'espanhol', 'A', 'Apresentar ao leitor um ensinamento moral.'),
  (2019, 3, 'espanhol', 'B', 'Reforçar o estereótipo associado às cigarras.'),
  (2019, 3, 'espanhol', 'C', 'Descrever o comportamento dos insetos na natureza.'),
  (2019, 3, 'espanhol', 'D', 'Expor a superioridade das formigas em relação às cigarras.'),
  (2019, 3, 'espanhol', 'E', 'Descrever a relação social entre formigas e cigarras na natureza.'),
  (2019, 4, 'espanhol', 'A', 'Enaltece esse prato da culinária hispânica.'),
  (2019, 4, 'espanhol', 'B', 'Descreve algumas etapas de preparação dessa receita.'),
  (2019, 4, 'espanhol', 'C', 'Destaca a importância do vinho na alimentação hispânica.'),
  (2019, 4, 'espanhol', 'D', 'Resgata o papel histórico desse alimento em tempos de fome.'),
  (2019, 4, 'espanhol', 'E', 'Evidencia a relevância de alguns condimentos na cozinha hispânica.'),
  (2019, 5, 'espanhol', 'A', 'Incentivar inovações em reciclagem para a construção de máquinas.'),
  (2019, 5, 'espanhol', 'B', 'Propor a criação de objetos a partir de aparelhos descartados.'),
  (2019, 5, 'espanhol', 'C', 'Divulgar o lançamento de produtos eletrônicos sustentáveis.'),
  (2019, 5, 'espanhol', 'D', 'D problematizar o descarte inconsequente de equipamentos.'),
  (2019, 5, 'espanhol', 'E', 'Alertar sobre as escolhas tecnológicas da população.'),
  (2019, 6, NULL, 'A', 'Propagar a imagem positiva do Ministério Público.'),
  (2019, 6, NULL, 'B', 'Conscientizar a população que direitos implicam deveres.'),
  (2019, 6, NULL, 'C', 'Coibir violações de direitos humanos nos meios de comunicação.'),
  (2019, 6, NULL, 'D', 'Divulgar políticas sociais que combatem a intolerância e o preconceito.'),
  (2019, 6, NULL, 'E', 'Instruir as pessoas sobre a forma correta de expressão nas redes sociais.'),
  (2019, 7, NULL, 'A', 'Revelação da submissão da mulher à situação de violência, que muitas vezes a leva à morte.'),
  (2019, 7, NULL, 'B', 'Ênfase na necessidade de se ouvirem os apelos da mulher agredida, que continuamente pede socorro.'),
  (2019, 7, NULL, 'C', 'Exploração de situação de duplo sentido, que mostra que atos de dominação e violência não configuram amor.'),
  (2019, 7, NULL, 'D', 'Divulgação da importância de denunciar a violência doméstica, que atinge um grande número de mulheres no país.'),
  (2019, 7, NULL, 'E', 'Naturalização de situações opressivas, que fazem parte da vida de mulheres que vivem em uma sociedade patriarcal.'),
  (2019, 8, NULL, 'A', 'Restringir a investigação, deixando-a sob a responsabilidade do autor da carta.'),
  (2019, 8, NULL, 'B', 'Refutar possíveis causas da morte do cavalheiro, auxiliando na investigação.'),
  (2019, 8, NULL, 'C', 'Identificar o local da cena do crime, localizando-o no Jardim Lauriston.'),
  (2019, 8, NULL, 'D', 'Introduzir o destinatário da carta, caracterizando sua personalidade.'),
  (2019, 8, NULL, 'E', 'Apresentar o vigia, incluindo-o entre os suspeitos do assassinato.'),
  (2019, 9, NULL, 'A', 'Distorção da experiência do ser-atleta para os espectadores.'),
  (2019, 9, NULL, 'B', 'Interpretação dos espectadores sobre o conteúdo transmitido.'),
  (2019, 9, NULL, 'C', 'Utilização de equipamentos audiovisuais de última geração.'),
  (2019, 9, NULL, 'D', 'Valorização de uma visão ampliada do esporte.'),
  (2019, 9, NULL, 'E', 'Equiparação entre a forma e o conteúdo.'),
  (2019, 10, NULL, 'A', 'Chamamento de diferentes atores sociais pelo uso recorrente de estruturas injuntivas.'),
  (2019, 10, NULL, 'B', 'Variedade linguística caracterizadora do português europeu.'),
  (2019, 10, NULL, 'C', 'Restrição a um grupo específico de vítimas ao apresentar marcas gráficas de identificação de gênero como “o(a)”.'),
  (2019, 10, NULL, 'D', 'Combinação do significado de palavras escritas em línguas inglesa e portuguesa.'),
  (2019, 10, NULL, 'E', 'Enunciado de cunho esperançoso “passe à história” no título do cartaz.'),
  (2019, 11, NULL, 'A', 'Padronização de pinturas e adornos corporais.'),
  (2019, 11, NULL, 'B', 'Sobreposição de elementos tradicionais sobre os modernos.'),
  (2019, 11, NULL, 'C', 'Individuação das técnicas apresentadas em diferentes modalidades.'),
  (2019, 11, NULL, 'D', 'Legitimação das práticas corporais indígenas como modalidade esportiva.'),
  (2019, 11, NULL, 'E', 'Preservação dos significados próprios das práticas corporais em cada cultura.'),
  (2019, 12, NULL, 'A', 'Incentivam a produção de roteiros compostos por imagens.'),
  (2019, 12, NULL, 'B', 'Colaboram para a valorização de enredos românticos.'),
  (2019, 12, NULL, 'C', 'Revelam o sucesso de um evento de cartunistas.'),
  (2019, 12, NULL, 'D', 'Contribuem com o processo de acessibilidade.'),
  (2019, 12, NULL, 'E', 'Questionam o padrão tradicional das HQ.'),
  (2019, 13, NULL, 'A', 'Preconceituosa, ao evitar formas poéticas simplificadas.'),
  (2019, 13, NULL, 'B', 'Conservadora, ao optar por modelos consagrados.'),
  (2019, 13, NULL, 'C', 'Preciosista, ao preferir modelos literários eruditos.'),
  (2019, 13, NULL, 'D', 'Nacionalista, ao negar modelos estrangeiros.'),
  (2019, 13, NULL, 'E', 'Eclética, ao aceitar diversos estilos poéticos.'),
  (2019, 14, NULL, 'A', 'Saudade como experiência de apatia.'),
  (2019, 14, NULL, 'B', 'Presença da fragmentação da identidade.'),
  (2019, 14, NULL, 'C', 'Negação do desejo como expressão de culpa.'),
  (2019, 14, NULL, 'D', 'Persistência da memória na valorização do passado.'),
  (2019, 14, NULL, 'E', 'Revelação de rumos projetada pela vivência da solidão.'),
  (2019, 15, NULL, 'A', 'Evidenciar a subjetividade da reportagem com base na fala do historiador de arte.'),
  (2019, 15, NULL, 'B', 'Convencer o leitor a fazer o acesso on-line, levando-o a conhecer as obras de arte.'),
  (2019, 15, NULL, 'C', 'Informar sobre o acesso às imagens por meio da descrição do modo como acessá-las.'),
  (2019, 15, NULL, 'D', 'Estabelecer interlocução com o leitor, orientando-o a fazer o download das obras de arte.'),
  (2019, 15, NULL, 'E', 'Enaltecer a arte, buscando popularizá-la por meio da possibilidade de visualização on-line.'),
  (2019, 16, NULL, 'A', 'Segmentação de enunciados baseada na descrição dos hábitos do personagem.'),
  (2019, 16, NULL, 'B', 'Ordenação dos constituintes oracionais na qual se destaca o núcleo verbal.'),
  (2019, 16, NULL, 'C', 'Estrutura composicional caracterizada pelo arranjo singular dos períodos.'),
  (2019, 16, NULL, 'D', 'Sequenciação narrativa na qual se articulam eventos absurdos.'),
  (2019, 16, NULL, 'E', 'Seleção lexical na qual predominam informações redundantes.'),
  (2019, 17, NULL, 'A', 'Exposição exagerada dos indivíduos.'),
  (2019, 17, NULL, 'B', 'Comicidade ingênua dos usuários.'),
  (2019, 17, NULL, 'C', 'Engajamento social das pessoas.'),
  (2019, 17, NULL, 'D', 'Disfarce do sujeito por meio de avatares.'),
  (2019, 17, NULL, 'E', 'Autocrítica dos internautas.'),
  (2019, 18, NULL, 'A', 'Democratiza o acesso a produtos construídos coletivamente.'),
  (2019, 18, NULL, 'B', 'Complexifica os sistemas operacionais disponíveis no mercado.'),
  (2019, 18, NULL, 'C', 'Qualifica um maior número de pessoas para o uso de tecnologias.'),
  (2019, 18, NULL, 'D', 'Possibilita a coleta de dados confidenciais para seus desenvolvedores.'),
  (2019, 18, NULL, 'E', 'Insere profissionalmente os hackers na área de inovação tecnológica.'),
  (2019, 19, NULL, 'A', 'Interferência das novas tecnologias na comunicação entre pais e filhos.'),
  (2019, 19, NULL, 'B', 'Desatenção dos pais em relação ao comportamento dos filhos na internet.'),
  (2019, 19, NULL, 'C', 'Distanciamento na relação entre pais e filhos é provocado pelo uso das redes sociais.'),
  (2019, 19, NULL, 'D', 'Fortalecimento das redes de relações decorrente da troca de experiências entre as famílias.'),
  (2019, 19, NULL, 'E', 'Desrespeito à intimidade das crianças cujas imagens têm sido divulgadas nas redes sociais.'),
  (2019, 20, NULL, 'A', 'Auditoria das ações de governo.'),
  (2019, 20, NULL, 'B', 'Publicidade das entidades públicas.'),
  (2019, 20, NULL, 'C', 'Obtenção de informações estratégicas.'),
  (2019, 20, NULL, 'D', 'Disponibilidade de ambientes coletivos.'),
  (2019, 20, NULL, 'E', 'Comunicação entre órgãos administrativos.'),
  (2019, 21, NULL, 'A', 'Insinuação da lacuna familiar gerada pela ausência da figura paterna.'),
  (2019, 21, NULL, 'B', 'Associação entre a angústia da menina e a reação intempestiva da mãe.'),
  (2019, 21, NULL, 'C', 'Relação conflituosa entre o trabalho doméstico e a emancipação feminina.'),
  (2019, 21, NULL, 'D', 'Representação de estigmas sociais modulados pela perspectiva da criança.'),
  (2019, 21, NULL, 'E', 'Expressão de dúvidas existenciais intensificadas pela percepção do abandono.'),
  (2019, 22, NULL, 'A', 'Tenacidade transformada em brandura.'),
  (2019, 22, NULL, 'B', 'Obstinação traduzida em isolamento.'),
  (2019, 22, NULL, 'C', 'Inércia provocada pelo desejo platônico.'),
  (2019, 22, NULL, 'D', 'Irreverência cultivada de forma cautelosa.'),
  (2019, 22, NULL, 'E', 'Desconfiança consumada pela intolerância.'),
  (2019, 23, NULL, 'A', 'Criticar as difíceis condições de vida dos refugiados.'),
  (2019, 23, NULL, 'B', 'Revelar a longa trajetória percorrida pelos refugiados.'),
  (2019, 23, NULL, 'C', 'Incentivar a campanha de doações para os refugiados.'),
  (2019, 23, NULL, 'D', 'Denunciar a situação de carência vivida pelos refugiados.'),
  (2019, 23, NULL, 'E', 'Simbolizar a necessidade de adesão à causa dos refugiados.'),
  (2019, 24, NULL, 'A', 'Expositiva, por discorrer sobre um dado tema.'),
  (2019, 24, NULL, 'B', 'Narrativa, por apresentar uma cadeia de ações.'),
  (2019, 24, NULL, 'C', 'Injuntiva, por chamar o interlocutor à participação.'),
  (2019, 24, NULL, 'D', 'Descritiva, por enumerar características de um personagem.'),
  (2019, 24, NULL, 'E', 'Argumentativa, por incitar o leitor a uma tomada de atitude.'),
  (2019, 25, NULL, 'A', 'Primazia do samba sobre a música nordestina.'),
  (2019, 25, NULL, 'B', 'Inter-relação entre dois gêneros musicais brasileiros.'),
  (2019, 25, NULL, 'C', 'Valorização das origens oligárquicas da cultura nordestina.'),
  (2019, 25, NULL, 'D', 'Proposta de resgate de antigos gêneros musicais brasileiros.'),
  (2019, 25, NULL, 'E', 'Criatividade em compor um samba-enredo em homenagem a uma pessoa.'),
  (2019, 26, NULL, 'A', 'Apresentam vantagens em relação às de outros países.'),
  (2019, 26, NULL, 'B', 'São ignoradas pelas famílias responsáveis por idosos.'),
  (2019, 26, NULL, 'C', 'Alteram a qualidade de vida das pessoas com mais de 60 anos.'),
  (2019, 26, NULL, 'D', 'Precisam ser revistas em razão do envelhecimento da população.'),
  (2019, 26, NULL, 'E', 'Contrastam com as condições de vida proporcionadas pelo País.'),
  (2019, 27, NULL, 'A', 'A adesão a programas de lazer.'),
  (2019, 27, NULL, 'B', 'Opção por dietas balanceadas.'),
  (2019, 27, NULL, 'C', 'Constituição de hábitos saudáveis.'),
  (2019, 27, NULL, 'D', 'Evasão de ambientes estressores.'),
  (2019, 27, NULL, 'E', 'Realização de atividades físicas regulares.'),
  (2019, 28, NULL, 'A', 'Excentricidade dos bairros cariocas de sua infância.'),
  (2019, 28, NULL, 'B', 'Perspectiva caricata da paisagem de traços deteriorados.'),
  (2019, 28, NULL, 'C', 'Importância dos fatos relacionados à história dos subúrbios.'),
  (2019, 28, NULL, 'D', 'Diversidade dos tipos humanos identificados por seus hábitos.'),
  (2019, 28, NULL, 'E', 'Experiência do cotidiano marcado pelas necessidades e urgências.'),
  (2019, 29, NULL, 'A', 'Otimização do tempo.'),
  (2019, 29, NULL, 'B', 'Confiabilidade dos sites.'),
  (2019, 29, NULL, 'C', 'Contribuição dos usuários.'),
  (2019, 29, NULL, 'D', 'Quantidade de informação.'),
  (2019, 29, NULL, 'E', 'Colaboração de intelectuais.'),
  (2019, 30, NULL, 'A', 'A presença de elementos de outras línguas no português foi historicamente avaliada como um índice de riqueza.'),
  (2019, 30, NULL, 'B', 'B o estudioso da língua pode identificar com precisão os elementos deixados por outras línguas na transformação da língua portuguesa.'),
  (2019, 30, NULL, 'C', 'O português é o resultado da influência de outras línguas no passado e carrega marcas delas em suas múltiplas camadas.'),
  (2019, 30, NULL, 'D', 'O árabe e o latim estão na formação escolar e na memória dos falantes brasileiros.'),
  (2019, 30, NULL, 'E', 'A influência de outras línguas no português ocorreu de maneira uniforme ao longo da história.'),
  (2019, 31, NULL, 'A', 'Reciclagem da matéria-prima original.'),
  (2019, 31, NULL, 'B', 'Complexidade da combinação de formas abstratas.'),
  (2019, 31, NULL, 'C', 'Perenidade dos elementos que constituem a escultura.'),
  (2019, 31, NULL, 'D', 'Mudança da funcionalidade pela integração dos objetos.'),
  (2019, 31, NULL, 'E', 'Fragmentação da imagem no uso de elementos diversificados.'),
  (2019, 32, NULL, 'A', 'A falta de exercício físico não emagrece e desenvolve doenças.'),
  (2019, 32, NULL, 'B', 'Se trata de uma forma de transformar a gordura branca em marrom e de emagrecer.'),
  (2019, 32, NULL, 'C', 'A irisina é um hormônio que apenas é produzido com o exercício físico.'),
  (2019, 32, NULL, 'D', 'O exercício é uma forma de afinar a silhueta por eliminar a gordura branca.'),
  (2019, 32, NULL, 'E', 'Se produzem outros hormônios e há outros benefícios com o exercício.'),
  (2019, 33, NULL, 'A', 'Imprecisão no sentido dos vocábulos.'),
  (2019, 33, NULL, 'B', 'Dramaticidade como elemento expressivo.'),
  (2019, 33, NULL, 'C', 'Subjetividade em oposição à verossimilhança.'),
  (2019, 33, NULL, 'D', 'Valorização da imagem com efeito persuasivo.'),
  (2019, 33, NULL, 'E', 'Plasticidade verbal vinculada à cadência melódica.'),
  (2019, 34, NULL, 'A', 'Reflete a origem latina de nossa língua.'),
  (2019, 34, NULL, 'B', 'Decorre de uma língua falada no Egito antigo'),
  (2019, 34, NULL, 'C', 'Tem como base um calendário criado por Cleópatra.'),
  (2019, 34, NULL, 'D', 'D segue a reformulação da norma da língua proposta por Júlio César.'),
  (2019, 34, NULL, 'E', 'Resulta da padronização do calendário antes da fundação de Roma.'),
  (2019, 35, NULL, 'A', 'Anorexia e bulimia.'),
  (2019, 35, NULL, 'B', 'Ortorexia e vigorexia.'),
  (2019, 35, NULL, 'C', 'Ansiedade e depressão.'),
  (2019, 35, NULL, 'D', 'Sobrepeso e fobia social.'),
  (2019, 35, NULL, 'E', 'Sedentarismo e obesidade.'),
  (2019, 36, NULL, 'A', 'Apropriação parodística das técnicas e materiais utilizados.'),
  (2019, 36, NULL, 'B', 'Reflexão acerca dos sistemas de circulação da arte.'),
  (2019, 36, NULL, 'C', 'Simplificação dos traços da composição pictórica.'),
  (2019, 36, NULL, 'D', 'Contraposição de linguagens artísticas distintas.'),
  (2019, 36, NULL, 'E', 'Crítica ao advento do abstracionismo.'),
  (2019, 37, NULL, 'A', 'Aborda a discriminação que as redes sociais sofrem de outros meios de comunicação.'),
  (2019, 37, NULL, 'B', 'Mostra que as reivindicações feitas nas redes sociais não têm impacto fora da internet.'),
  (2019, 37, NULL, 'C', 'Expõe a possibilidade de as redes sociais favorecem comportamentos e manifestações violentos dos adolescentes que nela se relacionam.'),
  (2019, 37, NULL, 'D', 'Trata as redes sociais como modo de agregar e empoderar grupos de pessoas, que se unem em prol de causas próprias ou de mudanças sociais.'),
  (2019, 37, NULL, 'E', 'Evidencia que as redes sociais são usadas inadequadamente pelos adolescentes, que, imaturos, não utilizam a ferramenta como forma de mudança social.'),
  (2019, 38, NULL, 'A', 'Indistinção entre personagens produzidos por máquinas e seres humanos.'),
  (2019, 38, NULL, 'B', 'Necessidade de reformulação da base de dados elaborada por cientistas.'),
  (2019, 38, NULL, 'C', 'Autonomia de programas computacionais no desenvolvimento ficcional.'),
  (2019, 38, NULL, 'D', 'Diferença entre a estrutura e a criatividade da linguagem humana.'),
  (2019, 38, NULL, 'E', 'Qualidade artística de textos produzidos por computadores.'),
  (2019, 39, NULL, 'A', 'Cuidado em apagar da memória os restos do amor.'),
  (2019, 39, NULL, 'B', 'Amadurecimento revestido de ironia e desapego.'),
  (2019, 39, NULL, 'C', 'Mosaico de alegrias formado seletivamente.'),
  (2019, 39, NULL, 'D', 'Desejo reprimido convertido em delírio.'),
  (2019, 39, NULL, 'E', 'Arrependimento dos erros cometidos.'),
  (2019, 40, NULL, 'A', 'Composição estática.'),
  (2019, 40, NULL, 'B', 'Inovação tecnológica.'),
  (2019, 40, NULL, 'C', 'Suspensão do tempo.'),
  (2019, 40, NULL, 'D', 'Retomada do helenismo.'),
  (2019, 40, NULL, 'E', 'Manutenção das tradições.'),
  (2019, 41, NULL, 'A', 'Rejeitar metas de superação de desafios.'),
  (2019, 41, NULL, 'B', 'Restaurar o estado de felicidade pregressa.'),
  (2019, 41, NULL, 'C', 'Materializar expectativas de natureza utópica.'),
  (2019, 41, NULL, 'D', 'Rivalizar com indivíduos de condição privilegiada.'),
  (2019, 41, NULL, 'E', 'Valorizar as experiências hedonistas do presente.'),
  (2019, 42, NULL, 'A', 'Revelação do “sentido-aranha” adquirido pelo super-herói como um sexto sentido.'),
  (2019, 42, NULL, 'B', 'Caracterização do afeto do público pelo super-herói marcado pela palavra “querido”.'),
  (2019, 42, NULL, 'C', 'Comparação entre os poderes do super-herói e as habilidades biológicas das aranhas.'),
  (2019, 42, NULL, 'D', 'Pergunta retórica na introdução das causas da eficiência do sistema sensorial das aranhas.'),
  (2019, 42, NULL, 'E', 'Comprovação das diferenças entre a constituição física do homem e da aranha por meio de dados numéricos.'),
  (2019, 43, NULL, 'A', 'Vincular áreas distintas do conhecimento.'),
  (2019, 43, NULL, 'B', 'Evidenciar a formação acadêmica do pesquisador.'),
  (2019, 43, NULL, 'C', 'Relacionar o universo lúdico a informações biográficas.'),
  (2019, 43, NULL, 'D', 'Especificar as contribuições mais conhecidas do pesquisador.'),
  (2019, 43, NULL, 'E', 'Destacar o nome do pesquisador e sua imagem no início do texto.'),
  (2019, 44, NULL, 'A', 'Ajuda a localizar o enredo num ambiente estático.'),
  (2019, 44, NULL, 'B', 'Auxilia na caracterização física do personagem principal.'),
  (2019, 44, NULL, 'C', 'Acrescenta informações modificadoras às ações dos personagens.'),
  (2019, 44, NULL, 'D', 'Alterna os tempos da narrativa, fazendo progredir as ideias do texto.'),
  (2019, 44, NULL, 'E', 'Está a serviço do projeto poético, auxiliando na distinção dos referentes.'),
  (2019, 45, NULL, 'A', 'Uso recorrente de pronomes.'),
  (2019, 45, NULL, 'B', 'Variedade popular da língua portuguesa.'),
  (2019, 45, NULL, 'C', 'Referência ao conjunto da fauna nordestina.'),
  (2019, 45, NULL, 'D', 'Exploração de instrumentos musicais eruditos.'),
  (2019, 45, NULL, 'E', 'Predomínio de regionalismos lexicais nordestinos.'),
  (2019, 46, NULL, 'A', 'Eruptivos.'),
  (2019, 46, NULL, 'B', 'Exógenos.'),
  (2019, 46, NULL, 'C', 'Tectônicos.'),
  (2019, 46, NULL, 'D', 'Magmáticos.'),
  (2019, 46, NULL, 'E', 'Metamórficos.'),
  (2019, 47, NULL, 'A', 'Albedo dos corpos físicos.'),
  (2019, 47, NULL, 'B', 'Profundidade do lençol freático.'),
  (2019, 47, NULL, 'C', 'Campo de magnetismo terrestre.'),
  (2019, 47, NULL, 'D', 'Qualidade dos recursos minerais.'),
  (2019, 47, NULL, 'E', 'Movimento de translação planetária.'),
  (2019, 48, NULL, 'A', 'Relativismo cognitivo.'),
  (2019, 48, NULL, 'B', 'Materialismo dialético.'),
  (2019, 48, NULL, 'C', 'Racionalismo cartesiano.'),
  (2019, 48, NULL, 'D', 'Pluralismo epistemológico.'),
  (2019, 48, NULL, 'E', 'Existencialismo fenomenológico.'),
  (2019, 49, NULL, 'A', 'Preservação da área de mata ciliar.'),
  (2019, 49, NULL, 'B', 'Adoção da prática de adubação química.'),
  (2019, 49, NULL, 'C', 'Utilização da técnica de controle biológico.'),
  (2019, 49, NULL, 'D', 'Ampliação do modelo de monocultura tropical.'),
  (2019, 49, NULL, 'E', 'Intensificação da drenagem do solo de várzea.'),
  (2019, 50, NULL, 'A', 'Anulação da diferença.'),
  (2019, 50, NULL, 'B', 'Cristalização da biografia.'),
  (2019, 50, NULL, 'C', 'Incorporação da alteridade.'),
  (2019, 50, NULL, 'D', 'Supressão da comunicação.'),
  (2019, 50, NULL, 'E', 'Verificação da proveniência.'),
  (2019, 51, NULL, 'A', 'Aplicação de códigos legais.'),
  (2019, 51, NULL, 'B', 'Regulação do convívio social.'),
  (2019, 51, NULL, 'C', 'Legitimação de decisões políticas.'),
  (2019, 51, NULL, 'D', 'Mediação de conflitos econômicos.'),
  (2019, 51, NULL, 'E', 'Representação da autoridade constituída.'),
  (2019, 52, NULL, 'A', 'Difusão de hábitos alimentares.'),
  (2019, 52, NULL, 'B', 'Disseminação de rituais festivos.'),
  (2019, 52, NULL, 'C', 'Ampliação dos saberes autóctones.'),
  (2019, 52, NULL, 'D', 'Apropriação de costumes guerreiros.'),
  (2019, 52, NULL, 'E', 'Diversificação de oferendas religiosas.'),
  (2019, 53, NULL, 'A', 'Extensividade de área territorial.'),
  (2019, 53, NULL, 'B', 'Protagonismo em escala regional.'),
  (2019, 53, NULL, 'C', 'Investimento em tecnologia militar.'),
  (2019, 53, NULL, 'D', 'Desenvolvimento de energia nuclear.'),
  (2019, 53, NULL, 'E', 'Disponibilidade de recursos minerais.'),
  (2019, 54, NULL, 'A', 'Restrição da propriedade privada.'),
  (2019, 54, NULL, 'B', 'Expropriação das terras comunais.'),
  (2019, 54, NULL, 'C', 'Imposição da estatização fundiária.'),
  (2019, 54, NULL, 'D', 'Redução da produção monocultora.'),
  (2019, 54, NULL, 'E', 'Proibição das atividades artesanais.'),
  (2019, 55, NULL, 'A', 'Rigidez hierárquica da estrutura social.'),
  (2019, 55, NULL, 'B', 'Inserção feminina nos ofícios militares.'),
  (2019, 55, NULL, 'C', 'Adesão pública dos imigrantes portugueses.'),
  (2019, 55, NULL, 'D', 'Flexibilidade administrativa do governo imperial.'),
  (2019, 55, NULL, 'E', 'Receptividade metropolitana aos ideais emancipatórios.'),
  (2019, 56, NULL, 'A', 'Autonomia tecnológica.'),
  (2019, 56, NULL, 'B', 'Crises de abastecimento.'),
  (2019, 56, NULL, 'C', 'Descentralização política.'),
  (2019, 56, NULL, 'D', 'Concentração econômica.'),
  (2019, 56, NULL, 'E', 'Compartilhamento de lucros.'),
  (2019, 57, NULL, 'A', 'Existência de superfícies de intensa refletividade.'),
  (2019, 57, NULL, 'B', 'Preponderância de altas pressões atmosféricas.'),
  (2019, 57, NULL, 'C', 'Influência de umidade das áreas florestais.'),
  (2019, 57, NULL, 'D', 'Predomínio de correntes marinhas frias.'),
  (2019, 57, NULL, 'E', 'Ausência de massas de ar continentais.'),
  (2019, 58, NULL, 'A', 'Desvio da postura celibatária.'),
  (2019, 58, NULL, 'B', 'Insuficiência da autonomia moral.'),
  (2019, 58, NULL, 'C', 'Afastamento das ações de desapego.'),
  (2019, 58, NULL, 'D', 'Distanciamento das práticas de sacrifício.'),
  (2019, 58, NULL, 'E', 'Violação dos preceitos do Velho Testamento.'),
  (2019, 59, NULL, 'A', 'Ciclo hidrológico.'),
  (2019, 59, NULL, 'B', 'Processo erosivo.'),
  (2019, 59, NULL, 'C', 'Estrutura geológica.'),
  (2019, 59, NULL, 'D', 'Índice pluviométrico.'),
  (2019, 59, NULL, 'E', 'Pressão atmosférica.'),
  (2019, 60, NULL, 'A', 'Emancipação do poder hegemônico da realeza.'),
  (2019, 60, NULL, 'B', 'Aceitação das práticas usurárias dos religiosos.'),
  (2019, 60, NULL, 'C', 'Independência da produção alimentar dos campos.'),
  (2019, 60, NULL, 'D', 'Superação do ordenamento corporativo dos ofícios.'),
  (2019, 60, NULL, 'E', 'Permanência dos elementos arquitetônicos de proteção.'),
  (2019, 61, NULL, 'A', 'Exploração e romantização.'),
  (2019, 61, NULL, 'B', 'Sacralização e profanação.'),
  (2019, 61, NULL, 'C', 'Preservação e degradação.'),
  (2019, 61, NULL, 'D', 'Segregação e democratização.'),
  (2019, 61, NULL, 'E', 'Idealização e mercantilização.'),
  (2019, 62, NULL, 'A', 'Asseguram as expressões multiculturais.'),
  (2019, 62, NULL, 'B', 'Promovem a diversidade de etnias.'),
  (2019, 62, NULL, 'C', 'Falseiam os dogmas teológicos.'),
  (2019, 62, NULL, 'D', 'Estimulam os rituais sincréticos.'),
  (2019, 62, NULL, 'E', 'Restringem a liberdade de credo.'),
  (2019, 63, NULL, 'A', 'Valorização do pacto colonial — combate à livre-iniciativa.'),
  (2019, 63, NULL, 'B', 'Defesa dos monopólios régios — apoio à livre concorrência.'),
  (2019, 63, NULL, 'C', 'Formação do sistema metropolitano — crítica à livre navegação.'),
  (2019, 63, NULL, 'D', 'Abandono da acumulação metalista — estímulo ao livre-comércio.'),
  (2019, 63, NULL, 'E', 'Eliminação das tarifas alfandegárias — incentivo ao livre-cambismo.'),
  (2019, 64, NULL, 'A', 'Falsificação de teses.'),
  (2019, 64, NULL, 'B', 'Negação da observação.'),
  (2019, 64, NULL, 'C', 'Proposição de hipóteses.'),
  (2019, 64, NULL, 'D', 'Contemplação da natureza.'),
  (2019, 64, NULL, 'E', 'Universalização de conclusões.'),
  (2019, 65, NULL, 'A', 'Idealidade e efetividade da moral.'),
  (2019, 65, NULL, 'B', 'Nulidade e preservabilidade da liberdade.'),
  (2019, 65, NULL, 'C', 'Ilegalidade e legitimidade do governante.'),
  (2019, 65, NULL, 'D', 'Verificabilidade e possibilidade da verdade.'),
  (2019, 65, NULL, 'E', 'Objetividade e subjetividade do conhecimento.'),
  (2019, 66, NULL, 'A', 'Paternalismo e filantropia.'),
  (2019, 66, NULL, 'B', 'Liberalismo e meritocracia.'),
  (2019, 66, NULL, 'C', 'Universalismo e igualitarismo.'),
  (2019, 66, NULL, 'D', 'Nacionalismo e individualismo.'),
  (2019, 66, NULL, 'E', 'Revolucionarismo e coparticipação.'),
  (2019, 67, NULL, 'A', 'Centrado na razão humana.'),
  (2019, 67, NULL, 'B', 'Baseado na explicação mitológica.'),
  (2019, 67, NULL, 'C', 'Fundamentado na ordenação imanentista.'),
  (2019, 67, NULL, 'D', 'Focado na legitimação contratualista.'),
  (2019, 67, NULL, 'E', 'Configurado na percepção etnocêntrica.'),
  (2019, 68, NULL, 'A', 'Perdão de dívidas fiscais.'),
  (2019, 68, NULL, 'B', 'Reserva de mercado local.'),
  (2019, 68, NULL, 'C', 'Inserção econômica regional.'),
  (2019, 68, NULL, 'D', 'Protecionismo comercial tarifário.'),
  (2019, 68, NULL, 'E', 'Benefícios assistenciais públicos.'),
  (2019, 69, NULL, 'A', 'Mecanização do processo produtivo.'),
  (2019, 69, NULL, 'B', 'Adoção da colonização dirigida.'),
  (2019, 69, NULL, 'C', 'Realização de reforma agrária.'),
  (2019, 69, NULL, 'D', 'Ampliação de franjas urbanas.'),
  (2019, 69, NULL, 'E', 'Expansão de frentes pioneiras.'),
  (2019, 70, NULL, 'A', 'Difusão das estéticas antigas.'),
  (2019, 70, NULL, 'B', 'Exaltação das crendices populares.'),
  (2019, 70, NULL, 'C', 'Propagação das conclusões científicas.'),
  (2019, 70, NULL, 'D', 'Reiteração dos discursos hegemônicos.'),
  (2019, 70, NULL, 'E', 'Contestação dos estereótipos consolidados.'),
  (2019, 71, NULL, 'A', 'Associação sindical.'),
  (2019, 71, NULL, 'B', 'Participação eleitoral.'),
  (2019, 71, NULL, 'C', 'Migração internacional.'),
  (2019, 71, NULL, 'D', 'Qualificação profissional.'),
  (2019, 71, NULL, 'E', 'Regulamentação funcional.'),
  (2019, 72, NULL, 'A', 'Representação popular e sigilo individual.'),
  (2019, 72, NULL, 'B', 'Voto indireto e perfil censitário.'),
  (2019, 72, NULL, 'C', 'Liberdade pública e abertura política.'),
  (2019, 72, NULL, 'D', 'Ética partidária e supervisão estatal.'),
  (2019, 72, NULL, 'E', 'Caráter liberal e sistema parlamentar.'),
  (2019, 73, NULL, 'A', 'Promoção de atos ecumênicos.'),
  (2019, 73, NULL, 'B', 'Fomento de orientação bíblicas.'),
  (2019, 73, NULL, 'C', 'Apropriação de cerimônias seculares.'),
  (2019, 73, NULL, 'D', 'Retomada de ensinamentos apostólicos.'),
  (2019, 73, NULL, 'E', 'Ressignificação de rituais fundamentalistas.'),
  (2019, 74, NULL, 'A', 'Legal, pautada em preceitos jurídicos.'),
  (2019, 74, NULL, 'B', 'Racional, baseada em pressupostos lógicos.'),
  (2019, 74, NULL, 'C', 'Contingencial, processada em interações sociais.'),
  (2019, 74, NULL, 'D', 'Transcendental, efetivada em princípios religiosos.'),
  (2019, 74, NULL, 'E', 'Essencial, fundamentada em parâmetros substancialistas.'),
  (2019, 75, NULL, 'A', 'Objetificação do espaço físico.'),
  (2019, 75, NULL, 'B', 'Retomada do modelo criacionista.'),
  (2019, 75, NULL, 'C', 'Recuperação do legado ancestral.'),
  (2019, 75, NULL, 'D', 'Infalibilidade do método científico.'),
  (2019, 75, NULL, 'E', 'Formação da cosmovisão holística.'),
  (2019, 76, NULL, 'A', 'Ideário nacional, que legitima as desigualdades sociais.'),
  (2019, 76, NULL, 'B', 'Alienação ideológica, que justifica as ações individuais.'),
  (2019, 76, NULL, 'C', 'Cosmologia religiosa, que sustenta as tradições hierárquicas.'),
  (2019, 76, NULL, 'D', 'Segregação humana, que fundamenta os projetos biopolíticos.'),
  (2019, 76, NULL, 'E', 'Enquadramento cultural, que favorece os comportamentos punitivos.'),
  (2019, 77, NULL, 'A', 'Regulação das relações sociais.'),
  (2019, 77, NULL, 'B', 'Apropriação dos espaços públicos.'),
  (2019, 77, NULL, 'C', 'Padronização das culturas urbanas.'),
  (2019, 77, NULL, 'D', 'Valorização dos formalismos estéticos.'),
  (2019, 77, NULL, 'E', 'Revitalização dos patrimônios históricos.'),
  (2019, 78, NULL, 'A', 'Possibilidade da liberdade e obrigação da ação.'),
  (2019, 78, NULL, 'B', 'Aprioridade do juízo e importância da natureza.'),
  (2019, 78, NULL, 'C', 'Necessidade da boa vontade e crítica da metafísica.'),
  (2019, 78, NULL, 'D', 'Prescindibilidade do empírico e autoridade da razão.'),
  (2019, 78, NULL, 'E', 'Interioridade da norma e fenomenalidade do mundo.'),
  (2019, 79, NULL, 'A', 'Controle da terra.'),
  (2019, 79, NULL, 'B', 'Liberdade de culto.'),
  (2019, 79, NULL, 'C', 'Igualdade de gênero.'),
  (2019, 79, NULL, 'D', 'Exclusão dos militares.'),
  (2019, 79, NULL, 'E', 'Exigência da alfabetização.'),
  (2019, 80, NULL, 'A', 'A alta de preços.'),
  (2019, 80, NULL, 'B', 'A política clientelista.'),
  (2019, 80, NULL, 'C', 'As reformas urbanas.'),
  (2019, 80, NULL, 'D', 'O arbítrio governamental.'),
  (2019, 80, NULL, 'E', 'As práticas eleitorais.'),
  (2019, 81, NULL, 'A', 'Coleta de drogas do sertão.'),
  (2019, 81, NULL, 'B', 'Extração de metais preciosos.'),
  (2019, 81, NULL, 'C', 'Adoção da pecuária extensiva.'),
  (2019, 81, NULL, 'D', 'Retirada de madeira do litoral.'),
  (2019, 81, NULL, 'E', 'Exploração da lavoura de tabaco.'),
  (2019, 82, NULL, 'A', 'Apelo simbólico e migração inter-regional.'),
  (2019, 82, NULL, 'B', 'Organização sindical e expansão do capital.'),
  (2019, 82, NULL, 'C', 'Segurança territorial e estabilidade financeira.'),
  (2019, 82, NULL, 'D', 'Consenso partidário e modernização rodoviária.'),
  (2019, 82, NULL, 'E', 'Perspectiva democrática e eficácia dos transportes.'),
  (2019, 83, NULL, 'A', 'Liberdade política.'),
  (2019, 83, NULL, 'B', 'Mobilidade humana.'),
  (2019, 83, NULL, 'C', 'Conectividade cultural.'),
  (2019, 83, NULL, 'D', 'Disparidade econômica.'),
  (2019, 83, NULL, 'E', 'Complementaridade comercial.'),
  (2019, 84, NULL, 'A', 'Superação da soberania estatal.'),
  (2019, 84, NULL, 'B', 'Defesa dos grupos vulneráveis.'),
  (2019, 84, NULL, 'C', 'Redução da truculência belicista.'),
  (2019, 84, NULL, 'D', 'Impunidade dos atos criminosos.'),
  (2019, 84, NULL, 'E', 'Inibição dos choques civilizacionais.'),
  (2019, 85, NULL, 'A', 'Valorização do mercado das obras de arte.'),
  (2019, 85, NULL, 'B', 'Definição dos critérios de criação de acervos.'),
  (2019, 85, NULL, 'C', 'Ampliação da rede de instituições de memória.'),
  (2019, 85, NULL, 'D', 'Burocratização do acesso dos espaços expositivos.'),
  (2019, 85, NULL, 'E', 'Fragmentação dos territórios das comunidades representadas.'),
  (2019, 86, NULL, 'A', 'Restabelecer o crescimento da economia mercantil.'),
  (2019, 86, NULL, 'B', 'Conquistar as riquezas dos territórios americanos.'),
  (2019, 86, NULL, 'C', 'Legalizar a ocupação de possessões ibéricas.'),
  (2019, 86, NULL, 'D', 'Ganhar a adesão das potências europeias.'),
  (2019, 86, NULL, 'E', 'Fortalecer as rotas do comércio marítimo.'),
  (2019, 87, NULL, 'A', 'Articular os órgãos públicos.'),
  (2019, 87, NULL, 'B', 'Pressionar o Poder Legislativo.'),
  (2019, 87, NULL, 'C', 'Ampliar a emissão das multas.'),
  (2019, 87, NULL, 'D', 'Limitar a autonomia das empresas.'),
  (2019, 87, NULL, 'E', 'Financiar as pesquisas acadêmicas.'),
  (2019, 88, NULL, 'A', 'Atração de imigrantes.'),
  (2019, 88, NULL, 'B', 'Elevação da carga tributária.'),
  (2019, 88, NULL, 'C', 'Qualificação da mão de obra.'),
  (2019, 88, NULL, 'D', 'Admissão de exilados políticos.'),
  (2019, 88, NULL, 'E', 'Concessão de aposentadorias.'),
  (2019, 89, NULL, 'A', 'Continentalidade.'),
  (2019, 89, NULL, 'B', 'Maritimidade.'),
  (2019, 89, NULL, 'C', 'Longitude.'),
  (2019, 89, NULL, 'D', 'Latitude.'),
  (2019, 89, NULL, 'E', 'Altitude.'),
  (2019, 90, NULL, 'A', 'Escala de produtividade regional.'),
  (2019, 90, NULL, 'B', 'Padrão de distribuição de renda.'),
  (2019, 90, NULL, 'C', 'Dificuldade de armazenamento de grãos.'),
  (2019, 90, NULL, 'D', 'Crescimento da população mundial.'),
  (2019, 90, NULL, 'E', 'Custo de escoamento dos produtos.'),
  (2019, 91, NULL, 'A', 'Al'),
  (2019, 91, NULL, 'B', 'Co'),
  (2019, 91, NULL, 'C', 'Cu(OH)2'),
  (2019, 91, NULL, 'D', 'Fe(OH)2'),
  (2019, 91, NULL, 'E', 'Pb'),
  (2019, 92, NULL, 'A', 'Fazer o aterramento dos arames da cerca.'),
  (2019, 92, NULL, 'B', 'Acrescentar fusível de segurança na cerca.'),
  (2019, 92, NULL, 'C', 'Realizar o aterramento da rede de alta tensão.'),
  (2019, 92, NULL, 'D', 'Instalar fusível de segurança na rede de alta tensão.'),
  (2019, 92, NULL, 'E', 'Utilizar fios encapados com isolante na rede de alta tensão.'),
  (2019, 93, NULL, 'A', 'Impedir a penetração do parasita pela pele.'),
  (2019, 93, NULL, 'B', 'Eliminar o caramujo para que não haja contágio.'),
  (2019, 93, NULL, 'C', 'Impedir o acesso do esquistossomo especificamente para o fígado.'),
  (2019, 93, NULL, 'D', 'Eliminar o esquistossomo antes que ocorra contato com o organismo.'),
  (2019, 93, NULL, 'E', 'Eliminar o esquistossomo dentro do organismo antes da manifestação de sintomas.'),
  (2019, 94, NULL, 'A', 'Aquecer a casa e os corpos.'),
  (2019, 94, NULL, 'B', 'Evitar a entrada do frio na casa e nos corpos.'),
  (2019, 94, NULL, 'C', 'Minimizar a perda de calor pela casa e pelos corpos.'),
  (2019, 94, NULL, 'D', 'Diminuir a entrada do frio na casa e aquecer os corpos.'),
  (2019, 94, NULL, 'E', 'Aquecer a casa e reduzir a perda de calor pelos corpos.'),
  (2019, 95, NULL, 'A', 'Libera 112 kJ por mol de glicose.'),
  (2019, 95, NULL, 'B', 'Libera 467 kJ por mol de glicose.'),
  (2019, 95, NULL, 'C', 'Libera 2 688 kJ por mol de glicose.'),
  (2019, 95, NULL, 'D', 'Absorve 1 344 kJ por mol de glicose.'),
  (2019, 95, NULL, 'E', 'Absorve 2 800 kJ por mol de glicose.'),
  (2019, 96, NULL, 'A', 'Estratégia 1, pois essas espécies produzem descendentes pequenos, o que diminui a competição com outras espécies.'),
  (2019, 96, NULL, 'B', 'Estratégia 2, pois essas espécies têm uma longa duração da vida, o que favorece a produção de muitos descendentes.'),
  (2019, 96, NULL, 'C', 'Estratégia 1, pois essas espécies apresentam um elevado potencial biótico, o que facilita a rápida recolonização da área desmatada.'),
  (2019, 96, NULL, 'D', 'Estratégia 2, pois essas espécies estão adaptadas a hábitats mais estáveis, o que corresponde ao ambiente de uma área desmatada.'),
  (2019, 96, NULL, 'E', 'Estratégia 2, pois essas espécies apresentam um tamanho populacional constante, o que propicia uma recolonização mais estável da área desmatada.'),
  (2019, 97, NULL, 'A', 'Sinfilia.'),
  (2019, 97, NULL, 'B', 'Predatismo.'),
  (2019, 97, NULL, 'C', 'Parasitismo.'),
  (2019, 97, NULL, 'D', 'Competição.'),
  (2019, 97, NULL, 'E', 'Comensalismo.'),
  (2019, 98, NULL, 'A', 'Vermelho.'),
  (2019, 98, NULL, 'B', 'Magenta.'),
  (2019, 98, NULL, 'C', 'Amarelo.'),
  (2019, 98, NULL, 'D', 'Branco.'),
  (2019, 98, NULL, 'E', 'Azul.'),
  (2019, 99, NULL, 'A', 'Possibilita a reciclagem de carbono e nitrogênio.'),
  (2019, 99, NULL, 'B', 'Promove o deslocamento do alumínio, que é tóxico.'),
  (2019, 99, NULL, 'C', 'Melhora a compactação do solo por causa da presença de pectina.'),
  (2019, 99, NULL, 'D', 'D eleva o pH do solo em função da degradação dos componentes do resíduo.'),
  (2019, 99, NULL, 'E', 'Apresenta efeitos inibidores de crescimento para a maioria das espécies vegetais pela cafeína.'),
  (2019, 100, NULL, 'A', 'prática de adubação verde.'),
  (2019, 100, NULL, 'B', 'emprego da compostagem.'),
  (2019, 100, NULL, 'C', 'controle da irrigação do solo.'),
  (2019, 100, NULL, 'D', 'utilização de predadores naturais.'),
  (2019, 100, NULL, 'E', 'uso de sementes inoculadas com *Rhizobium*.'),
  (2019, 101, NULL, 'A', 'Lipídios, para aumento do gasto calórico.'),
  (2019, 101, NULL, 'B', 'ATP, para aumento da síntese hormonal.'),
  (2019, 101, NULL, 'C', 'Oxigênio, para aumento da produção de ATP.'),
  (2019, 101, NULL, 'D', 'D proteínas, para aumento da massa muscular.'),
  (2019, 101, NULL, 'E', 'Vitamina C, para aumento da integridade dos vasos sanguíneos.'),
  (2019, 102, NULL, 'A', '0,50.'),
  (2019, 102, NULL, 'B', '0,67.'),
  (2019, 102, NULL, 'C', '0,75.'),
  (2019, 102, NULL, 'D', '1,33.'),
  (2019, 102, NULL, 'E', '2,00.'),
  (2019, 103, NULL, 'A', 'Análise.'),
  (2019, 103, NULL, 'B', 'Síntese.'),
  (2019, 103, NULL, 'C', 'Oxirredução.'),
  (2019, 103, NULL, 'D', 'Complexação.'),
  (2019, 103, NULL, 'E', 'Ácido-base.'),
  (2019, 104, NULL, 'A', 'Utilização de esterco como fertilizante na agricultura.'),
  (2019, 104, NULL, 'B', 'Ampliação das redes de coleta de esgoto na zona urbana.'),
  (2019, 104, NULL, 'C', 'Descarte dos medicamentos fora do prazo de validade em lixões.'),
  (2019, 104, NULL, 'D', 'Desenvolvimento de novos processos nas estações de tratamento de efluentes.'),
  (2019, 104, NULL, 'E', 'Reúso dos lodos provenientes das estações de tratamento de esgoto na agricultura.'),
  (2019, 105, NULL, 'A', 'Mudança da fase sólida para a fase líquida do elemento metálico.'),
  (2019, 105, NULL, 'B', 'Combustão dos cátions metálicos provocada pelas moléculas de oxigênio da atmosfera.'),
  (2019, 105, NULL, 'C', 'Diminuição da energia cinética dos elétrons em uma mesma órbita na eletrosfera atômica.'),
  (2019, 105, NULL, 'D', 'Transição eletrônica de um nível mais externo para outro mais interno na eletrosfera atômica.'),
  (2019, 105, NULL, 'E', 'Promoção dos elétrons que se encontram no estado fundamental de energia para níveis mais energéticos.'),
  (2019, 106, NULL, 'A', '4,0 × 10² N'),
  (2019, 106, NULL, 'B', '4,1 × 10² N'),
  (2019, 106, NULL, 'C', '8,0 × 10² N'),
  (2019, 106, NULL, 'D', '2,4 × 10³ N'),
  (2019, 106, NULL, 'E', '4,7 × 10³ N'),
  (2019, 107, NULL, 'A', 'Geotropismo positivo.'),
  (2019, 107, NULL, 'B', 'Fototropismo positivo.'),
  (2019, 107, NULL, 'C', 'Hidrotropismo negativo.'),
  (2019, 107, NULL, 'D', 'Termotropismo negativo.'),
  (2019, 107, NULL, 'E', 'Quimiotropismo negativo.'),
  (2019, 108, NULL, 'A', '6'),
  (2019, 108, NULL, 'B', '8'),
  (2019, 108, NULL, 'C', '10'),
  (2019, 108, NULL, 'D', '12'),
  (2019, 108, NULL, 'E', '14'),
  (2019, 109, NULL, 'A', 'Igual à da Terra e no mesmo sentido.'),
  (2019, 109, NULL, 'B', 'Superior à da Terra e no mesmo sentido.'),
  (2019, 109, NULL, 'C', 'Inferior à da Terra e no sentido oposto.'),
  (2019, 109, NULL, 'D', 'Igual à da Terra e no sentido oposto.'),
  (2019, 109, NULL, 'E', 'Superior à da Terra e no sentido oposto.'),
  (2019, 110, NULL, 'A', 'A distribuição depende do caráter de dominância ou recessividade do gene.'),
  (2019, 110, NULL, 'B', 'Os organismos nem sempre herdam cada um dos genes de cada um dos genitores.'),
  (2019, 110, NULL, 'C', 'As alterações cromossômicas podem levar a falhas na segregação durante a meiose.'),
  (2019, 110, NULL, 'D', 'Os genes localizados fisicamente próximos no mesmo cromossomo tendem a ser herdados juntos.'),
  (2019, 110, NULL, 'E', 'O cromossomo que contém dois determinados genes pode não sofrer a disjunção na primeira fase da meiose.'),
  (2019, 111, NULL, 'A', '2'),
  (2019, 111, NULL, 'B', '5'),
  (2019, 111, NULL, 'C', '10'),
  (2019, 111, NULL, 'D', '20'),
  (2019, 111, NULL, 'E', '50'),
  (2019, 112, NULL, 'A', 'Suas densidades são maiores.'),
  (2019, 112, NULL, 'B', 'O número de ramificações é maior.'),
  (2019, 112, NULL, 'C', 'Sua solubilidade no petróleo é maior.'),
  (2019, 112, NULL, 'D', 'As forças intermoleculares são mais intensas.'),
  (2019, 112, NULL, 'E', 'A cadeia carbônica é mais difícil de ser quebrada.'),
  (2019, 113, NULL, 'A', '![Alternativa A](/midia/enem/2019/q113/90260e82-408f-4f7d-9429-1bced3630c1b.webp)'),
  (2019, 113, NULL, 'B', '![Alternativa B](/midia/enem/2019/q113/c2f00b60-beef-40fb-8ce6-14ac89ccb2c5.webp)'),
  (2019, 113, NULL, 'C', '![Alternativa C](/midia/enem/2019/q113/2e09d165-05b0-4d34-874a-b4432b320dd3.webp)'),
  (2019, 113, NULL, 'D', '![Alternativa D](/midia/enem/2019/q113/499d8917-c7d3-46e5-b807-096495515377.webp)'),
  (2019, 113, NULL, 'E', '![Alternativa E](/midia/enem/2019/q113/cbf0771b-53f9-45cd-a27c-d92e7bf5a0fe.webp)'),
  (2019, 114, NULL, 'A', 'Melhoria dos métodos de controle dos vetores desses vírus.'),
  (2019, 114, NULL, 'B', 'Fabricação de soros mutagênicos para combate desses vírus.'),
  (2019, 114, NULL, 'C', 'Investimento da indústria em equipamentos de proteção individual.'),
  (2019, 114, NULL, 'D', 'Produção de vacinas que evitam a infecção das células hospedeiras.'),
  (2019, 114, NULL, 'E', 'Desenvolvimento de antirretrovirais que dificultam a reprodução desses vírus.'),
  (2019, 115, NULL, 'A', 'Extração da brita.'),
  (2019, 115, NULL, 'B', 'Extração da areia.'),
  (2019, 115, NULL, 'C', 'Consumo de água.'),
  (2019, 115, NULL, 'D', 'Consumo de concreto.'),
  (2019, 115, NULL, 'E', 'Fabricação de cimento.'),
  (2019, 116, NULL, 'A', 'I'),
  (2019, 116, NULL, 'B', 'II'),
  (2019, 116, NULL, 'C', 'III'),
  (2019, 116, NULL, 'D', 'IV'),
  (2019, 116, NULL, 'E', 'V'),
  (2019, 117, NULL, 'A', '25'),
  (2019, 117, NULL, 'B', '27'),
  (2019, 117, NULL, 'C', '45'),
  (2019, 117, NULL, 'D', '50'),
  (2019, 117, NULL, 'E', '70'),
  (2019, 118, NULL, 'A', 'H2 (g).'),
  (2019, 118, NULL, 'B', 'O2 (g).'),
  (2019, 118, NULL, 'C', 'H2O (l).'),
  (2019, 118, NULL, 'D', 'OH− (aq).'),
  (2019, 118, NULL, 'E', 'Zn(OH)4 2− (aq).'),
  (2019, 119, NULL, 'A', 'PA < pB e mA < mB'),
  (2019, 119, NULL, 'B', 'PA > pB e mA < mB'),
  (2019, 119, NULL, 'C', 'PA > pB e mA = mB'),
  (2019, 119, NULL, 'D', 'PA < pB e mA = mB'),
  (2019, 119, NULL, 'E', 'PA > pB e mA > mB'),
  (2019, 120, NULL, 'A', 'Cadeia conjugada.'),
  (2019, 120, NULL, 'B', 'Cadeia ramificada.'),
  (2019, 120, NULL, 'C', 'Átomos de carbonos terciários.'),
  (2019, 120, NULL, 'D', 'Ligações duplas de configuração cis.'),
  (2019, 120, NULL, 'E', 'Átomos de carbonos de hibridação sp³.'),
  (2019, 121, NULL, 'A', '4,10 x 10^{ -2}​−2​​'),
  (2019, 121, NULL, 'B', '8,20 x 10^{-2 }​−2​​'),
  (2019, 121, NULL, 'C', '1,23 x 10^{ -1}​−1​​'),
  (2019, 121, NULL, 'D', '8,20 x 10^{4 }​4​​'),
  (2019, 121, NULL, 'E', '1,23 x 10^{ 5}​5​​'),
  (2019, 122, NULL, 'A', 'Ácido.'),
  (2019, 122, NULL, 'B', 'Redutor.'),
  (2019, 122, NULL, 'C', 'Eletrólito.'),
  (2019, 122, NULL, 'D', 'Tensoativo.'),
  (2019, 122, NULL, 'E', 'Catalisador.'),
  (2019, 123, NULL, 'A', 'Cartilaginoso.'),
  (2019, 123, NULL, 'B', 'Sanguíneo.'),
  (2019, 123, NULL, 'C', 'Muscular.'),
  (2019, 123, NULL, 'D', 'Nervoso.'),
  (2019, 123, NULL, 'E', 'Ósseo.'),
  (2019, 124, NULL, 'A', 'Metano.'),
  (2019, 124, NULL, 'B', 'Metanol.'),
  (2019, 124, NULL, 'C', 'Éter metílico.'),
  (2019, 124, NULL, 'D', 'Ácido etanoico.'),
  (2019, 124, NULL, 'E', 'Ácido etanoico.'),
  (2019, 125, NULL, 'A', '1'),
  (2019, 125, NULL, 'B', '2'),
  (2019, 125, NULL, 'C', '3'),
  (2019, 125, NULL, 'D', '4'),
  (2019, 125, NULL, 'E', '5'),
  (2019, 126, NULL, 'A', '1'),
  (2019, 126, NULL, 'B', '2'),
  (2019, 126, NULL, 'C', '3'),
  (2019, 126, NULL, 'D', '4'),
  (2019, 126, NULL, 'E', '5'),
  (2019, 127, NULL, 'A', 'Obstrução da cadeia respiratória, resultando em maior consumo celular de ácidos graxos.'),
  (2019, 127, NULL, 'B', 'Bloqueio das reações do ciclo de Krebs, resultando em maior gasto celular de energia.'),
  (2019, 127, NULL, 'C', 'Diminuição da produção de acetil CoA, resultando em maior gasto celular de piruvato.'),
  (2019, 127, NULL, 'D', 'Inibição da glicólise de ATP, resultando em maior gasto celular de nutrientes.'),
  (2019, 127, NULL, 'E', 'Redução da produção de ATP, resultando em maior gasto celular de nutrientes.'),
  (2019, 128, NULL, 'A', '1'),
  (2019, 128, NULL, 'B', '2'),
  (2019, 128, NULL, 'C', '3'),
  (2019, 128, NULL, 'D', '4'),
  (2019, 128, NULL, 'E', '5'),
  (2019, 129, NULL, 'A', 'Apenas caju.'),
  (2019, 129, NULL, 'B', 'Apenas maracujá.'),
  (2019, 129, NULL, 'C', 'Caju ou graviola.'),
  (2019, 129, NULL, 'D', 'Acerola ou cupuaçu.'),
  (2019, 129, NULL, 'E', 'Cupuaçu ou graviola.'),
  (2019, 130, NULL, 'A', 'Osmose, por envolver apenas o transporte do solvente.'),
  (2019, 130, NULL, 'B', 'Fagocitose, porque o sal transportado é uma substância sólida.'),
  (2019, 130, NULL, 'C', 'Exocitose, uma vez que o sal foi transportado da água para a batata.'),
  (2019, 130, NULL, 'D', 'Pinocitose, porque o sal estava diluído na água quando foi transportado.'),
  (2019, 130, NULL, 'E', 'Difusão, porque o transporte ocorreu a favor do gradiente de concentração.'),
  (2019, 131, NULL, 'A', '40 segundos'),
  (2019, 131, NULL, 'B', '32 segundos'),
  (2019, 131, NULL, 'C', '28 segundos'),
  (2019, 131, NULL, 'D', '16 segundos'),
  (2019, 131, NULL, 'E', '8 segundos'),
  (2019, 132, NULL, 'A', 'Da intensidade luminosa incidente na retina.'),
  (2019, 132, NULL, 'B', 'Da difração dos feixes luminosos que atravessam a pupila.'),
  (2019, 132, NULL, 'C', 'Da intensidade dos feixes luminosos em uma direção por polarização.'),
  (2019, 132, NULL, 'D', 'Do desvio dos feixes luminosos refratados no interior do olho.'),
  (2019, 132, NULL, 'E', 'Das reflexões dos feixes luminosos no interior do olho.'),
  (2019, 133, NULL, 'A', 'Remoção de ureia.'),
  (2019, 133, NULL, 'B', 'Excreção de lipídios.'),
  (2019, 133, NULL, 'C', 'Síntese de vasopressina.'),
  (2019, 133, NULL, 'D', 'Transformação de amônia.'),
  (2019, 133, NULL, 'E', 'Fabricação de aldosterona.'),
  (2019, 134, NULL, 'A', 'Evaporação do líquido.'),
  (2019, 134, NULL, 'B', 'Diferença de densidades.'),
  (2019, 134, NULL, 'C', 'Reação química com o papel.'),
  (2019, 134, NULL, 'D', 'Capilaridade nos poros do papel.'),
  (2019, 134, NULL, 'E', 'Resistência ao escoamento do líquido.'),
  (2019, 135, NULL, 'A', 'O entendimento de que a luz precisa de um meio de propagação, difundido pelos defensores da existência do éter.'),
  (2019, 135, NULL, 'B', 'O modelo ondulatório para a luz, o qual considera a possibilidade de interferência entre feixes luminosos.'),
  (2019, 135, NULL, 'C', 'O modelo corpuscular defendido por Newton, que descreve a luz como um feixe de partículas.'),
  (2019, 135, NULL, 'D', 'A crença na velocidade infinita da luz, defendida pela maioria dos filósofos gregos.'),
  (2019, 135, NULL, 'E', 'A ideia defendida pelos gregos de que a luz era produzida pelos olhos.'),
  (2019, 136, NULL, 'A', '![Alternativa A](/midia/enem/2019/q136/71677fa0-eb8a-43db-be5b-498a3aaea496.webp)'),
  (2019, 136, NULL, 'B', '![Alternativa B](/midia/enem/2019/q136/e19c648c-acee-4a4b-8f51-31c5551f40a8.webp)'),
  (2019, 136, NULL, 'C', '![Alternativa C](/midia/enem/2019/q136/1611bf86-7b6f-4bfa-9cf0-01668feece5a.webp)'),
  (2019, 136, NULL, 'D', '![Alternativa D](/midia/enem/2019/q136/3547286b-a306-4e5a-ad4e-f6f157cc4b70.webp)'),
  (2019, 136, NULL, 'E', '![Alternativa E](/midia/enem/2019/q136/f977a763-5a7d-4e53-a44e-90c12026ba73.webp)'),
  (2019, 137, NULL, 'A', 'Qualquer valor acima de 10^{-8}10​−8    	​​.'),
  (2019, 137, NULL, 'B', 'Qualquer valor positivo inferior a 10^{-7}10​−7​​.'),
  (2019, 137, NULL, 'C', 'Valores maiores que 7 e menores que 8.'),
  (2019, 137, NULL, 'D', 'Valores maiores que 70 e menores que 80.'),
  (2019, 137, NULL, 'E', 'Valores maiores que 10^{-8}10​−8​​ e menores que 10^{-7}10​−7​​.'),
  (2019, 138, NULL, 'A', '20%'),
  (2019, 138, NULL, 'B', '25%'),
  (2019, 138, NULL, 'C', '40%'),
  (2019, 138, NULL, 'D', '60%'),
  (2019, 138, NULL, 'E', '80%'),
  (2019, 139, NULL, 'A', '![Alternativa A](/midia/enem/2019/q139/de1f40fe-ace0-453b-8b47-506e0bbd1e76.webp)'),
  (2019, 139, NULL, 'B', '![Alternativa B](/midia/enem/2019/q139/498952c5-4133-4895-a958-a5bb5a11da9b.webp)'),
  (2019, 139, NULL, 'C', '![Alternativa C](/midia/enem/2019/q139/2b93a78d-1ed0-42e1-ba89-342c53c8aed2.webp)'),
  (2019, 139, NULL, 'D', '![Alternativa D](/midia/enem/2019/q139/fd969b0c-70d7-4e15-b7c7-ebb4b413b6fe.webp)'),
  (2019, 139, NULL, 'E', '![Alternativa E](/midia/enem/2019/q139/8ebb5528-ddb8-4a6a-b8e7-c15a497c088c.webp)'),
  (2019, 140, NULL, 'A', '1,1x10​−1​​'),
  (2019, 140, NULL, 'B', '1,1x10​−2​​'),
  (2019, 140, NULL, 'C', '1,1x10​−3​​'),
  (2019, 140, NULL, 'D', '1,1x10​−4​​'),
  (2019, 140, NULL, 'E', '1,1x10​−5​​'),
  (2019, 141, NULL, 'A', '112.'),
  (2019, 141, NULL, 'B', '88.'),
  (2019, 141, NULL, 'C', '60.'),
  (2019, 141, NULL, 'D', '28.'),
  (2019, 141, NULL, 'E', '24.'),
  (2019, 142, NULL, 'A', 'Será suficiente, pois a área da nova região a ser pavimentada mede 21 m².'),
  (2019, 142, NULL, 'B', 'Será suficiente, pois a área da nova região a ser pavimentada mede 24 m².'),
  (2019, 142, NULL, 'C', 'Será suficiente, pois a área da nova região a ser pavimentada mede 48 m².'),
  (2019, 142, NULL, 'D', 'Não será suficiente, pois a área da nova região a ser pavimentada mede 108 m².'),
  (2019, 142, NULL, 'E', 'Não será suficiente, pois a área da nova região a ser pavimentada mede 120 m².'),
  (2019, 143, NULL, 'A', 'I'),
  (2019, 143, NULL, 'B', 'II'),
  (2019, 143, NULL, 'C', 'III'),
  (2019, 143, NULL, 'D', 'IV'),
  (2019, 143, NULL, 'E', 'V'),
  (2019, 144, NULL, 'A', 'Segunda-feira.'),
  (2019, 144, NULL, 'B', 'Terça-feira.'),
  (2019, 144, NULL, 'C', 'Quarta-feira.'),
  (2019, 144, NULL, 'D', 'Quinta-feira.'),
  (2019, 144, NULL, 'E', 'Sexta-feira.'),
  (2019, 145, NULL, 'A', '2,3.'),
  (2019, 145, NULL, 'B', '3,5.'),
  (2019, 145, NULL, 'C', '4,7.'),
  (2019, 145, NULL, 'D', '5,3.'),
  (2019, 145, NULL, 'E', '10,5.'),
  (2019, 146, NULL, 'A', '1.'),
  (2019, 146, NULL, 'B', '12.'),
  (2019, 146, NULL, 'C', '1 e 12.'),
  (2019, 146, NULL, 'D', '1 e 13.'),
  (2019, 146, NULL, 'E', '1, 12 e 13.'),
  (2019, 147, NULL, 'A', '16 628'),
  (2019, 147, NULL, 'B', '22 280'),
  (2019, 147, NULL, 'C', '28 560'),
  (2019, 147, NULL, 'D', '41 120'),
  (2019, 147, NULL, 'E', '66 240'),
  (2019, 148, NULL, 'A', '9.'),
  (2019, 148, NULL, 'B', '12.'),
  (2019, 148, NULL, 'C', '89.'),
  (2019, 148, NULL, 'D', '112.'),
  (2019, 148, NULL, 'E', '134.'),
  (2019, 149, NULL, 'A', '150'),
  (2019, 149, NULL, 'B', '450'),
  (2019, 149, NULL, 'C', '550'),
  (2019, 149, NULL, 'D', '700'),
  (2019, 149, NULL, 'E', '800'),
  (2019, 150, NULL, 'A', '398,02'),
  (2019, 150, NULL, 'B', '400,00'),
  (2019, 150, NULL, 'C', '401,94'),
  (2019, 150, NULL, 'D', '404,00'),
  (2019, 150, NULL, 'E', '406,02'),
  (2019, 151, NULL, 'A', '29,60 e 11,11.'),
  (2019, 151, NULL, 'B', '28,70 e 13,89.'),
  (2019, 151, NULL, 'C', '25,00 e 25,00.'),
  (2019, 151, NULL, 'D', '18,52 e 11,11.'),
  (2019, 151, NULL, 'E', '12,96 e 13,89.'),
  (2019, 152, NULL, 'A', 'R$ 3.100,00'),
  (2019, 152, NULL, 'B', 'R$ 6.000,00'),
  (2019, 152, NULL, 'C', 'R$ 6.200,00'),
  (2019, 152, NULL, 'D', 'R$ 15.000,00'),
  (2019, 152, NULL, 'E', 'R$ 15.500,00'),
  (2019, 153, NULL, 'A', 'R$ 1.340,00.'),
  (2019, 153, NULL, 'B', 'R$ 1.349,00'),
  (2019, 153, NULL, 'C', 'R$ 1.375,00'),
  (2019, 153, NULL, 'D', 'R$ 1.465,00'),
  (2019, 153, NULL, 'E', 'R$ 1.474,00.'),
  (2019, 154, NULL, 'A', 'Pequeno.'),
  (2019, 154, NULL, 'B', 'Ligeiro.'),
  (2019, 154, NULL, 'C', 'Moderado.'),
  (2019, 154, NULL, 'D', 'Grande.'),
  (2019, 154, NULL, 'E', 'Extremo.'),
  (2019, 155, NULL, 'A', 'Rolamento.'),
  (2019, 155, NULL, 'B', 'Catalisador.'),
  (2019, 155, NULL, 'C', 'Amortecedor.'),
  (2019, 155, NULL, 'D', 'Pastilha de freio.'),
  (2019, 155, NULL, 'E', 'Caixa de direção.'),
  (2019, 156, NULL, 'A', '69'),
  (2019, 156, NULL, 'B', '70'),
  (2019, 156, NULL, 'C', '90'),
  (2019, 156, NULL, 'D', '104'),
  (2019, 156, NULL, 'E', '105'),
  (2019, 157, NULL, 'A', '4 hexágonos regulares e 4 triângulos equiláteros.'),
  (2019, 157, NULL, 'B', '2 hexágonos regulares e 4 triângulos equiláteros.'),
  (2019, 157, NULL, 'C', '4 quadriláteros e 4 triângulos isósceles.'),
  (2019, 157, NULL, 'D', '3 quadriláteros e 4 triângulos isósceles.'),
  (2019, 157, NULL, 'E', '3 hexágonos regulares e 4 triângulos equiláteros.'),
  (2019, 158, NULL, 'A', '30'),
  (2019, 158, NULL, 'B', '15'),
  (2019, 158, NULL, 'C', '12'),
  (2019, 158, NULL, 'D', '6'),
  (2019, 158, NULL, 'E', '3'),
  (2019, 159, NULL, 'A', '99'),
  (2019, 159, NULL, 'B', '51'),
  (2019, 159, NULL, 'C', '50'),
  (2019, 159, NULL, 'D', '6'),
  (2019, 159, NULL, 'E', '1'),
  (2019, 160, NULL, 'A', '1,60.'),
  (2019, 160, NULL, 'B', '1,78.'),
  (2019, 160, NULL, 'C', '1,79.'),
  (2019, 160, NULL, 'D', '1,81.'),
  (2019, 160, NULL, 'E', '1,82.'),
  (2019, 161, NULL, 'A', '0,1'),
  (2019, 161, NULL, 'B', '0,2'),
  (2019, 161, NULL, 'C', '1,5'),
  (2019, 161, NULL, 'D', '2,0'),
  (2019, 161, NULL, 'E', '3,0'),
  (2019, 162, NULL, 'A', '0,1200.'),
  (2019, 162, NULL, 'B', '0,3048.'),
  (2019, 162, NULL, 'C', '1,0800.'),
  (2019, 162, NULL, 'D', '12,0000.'),
  (2019, 162, NULL, 'E', '36,0000.'),
  (2019, 163, NULL, 'A', 'O primeiro.'),
  (2019, 163, NULL, 'B', 'O segundo.'),
  (2019, 163, NULL, 'C', 'O terceiro.'),
  (2019, 163, NULL, 'D', 'O quarto.'),
  (2019, 163, NULL, 'E', 'O quinto.'),
  (2019, 164, NULL, 'A', 'Dez caminhões com capacidade máxima de 10 m³.'),
  (2019, 164, NULL, 'B', 'Cinco caminhões com capacidade máxima de 10 m³.'),
  (2019, 164, NULL, 'C', 'Um caminhão com capacidade máxima de 5 m³.'),
  (2019, 164, NULL, 'D', 'Dez caminhões com capacidade máxima de 2 m³.'),
  (2019, 164, NULL, 'E', 'Um caminhão com capacidade máxima de 2 m³.'),
  (2019, 165, NULL, 'A', '![Alternativa A](/midia/enem/2019/q165/ba0a23a6-915a-4461-8310-3aca3741ad1d.webp)'),
  (2019, 165, NULL, 'B', '![Alternativa B](/midia/enem/2019/q165/b0a0c5d2-4770-40fc-822a-d7d826a2132b.webp)'),
  (2019, 165, NULL, 'C', '![Alternativa C](/midia/enem/2019/q165/440296e3-1711-46e2-a640-4151c45ceee2.webp)'),
  (2019, 165, NULL, 'D', '![Alternativa D](/midia/enem/2019/q165/df0a84a8-428b-4d06-9346-b6a1c34f12c1.webp)'),
  (2019, 165, NULL, 'E', '![Alternativa E](/midia/enem/2019/q165/1a1d1fc2-bbc4-4442-a821-86875297945d.webp)'),
  (2019, 166, NULL, 'A', '2√22 ​cm'),
  (2019, 166, NULL, 'B', '6√3 ​cm'),
  (2019, 166, NULL, 'C', '12cm.'),
  (2019, 166, NULL, 'D', '6√​5​​ cm'),
  (2019, 166, NULL, 'E', '12√​2 ​cm'),
  (2019, 167, NULL, 'A', 'Basquete, basquete, basquete, basquete.'),
  (2019, 167, NULL, 'B', 'Futebol, basquete, basquete, basquete.'),
  (2019, 167, NULL, 'C', 'Futebol, futebol, basquete, basquete.'),
  (2019, 167, NULL, 'D', 'Futebol, futebol, futebol, basquete.'),
  (2019, 167, NULL, 'E', 'Futebol, futebol, futebol, futebol.'),
  (2019, 168, NULL, 'A', 'Y = 80X + 920.'),
  (2019, 168, NULL, 'B', 'Y = 80X + 1000.'),
  (2019, 168, NULL, 'C', 'Y = 80X + 1080.'),
  (2019, 168, NULL, 'D', 'Y = 160X + 840.'),
  (2019, 168, NULL, 'E', 'Y = 160X + 1000.'),
  (2019, 169, NULL, 'A', 'I.'),
  (2019, 169, NULL, 'B', 'II.'),
  (2019, 169, NULL, 'C', 'III.'),
  (2019, 169, NULL, 'D', 'IV.'),
  (2019, 169, NULL, 'E', 'V.'),
  (2019, 170, NULL, 'A', '10'),
  (2019, 170, NULL, 'B', '50'),
  (2019, 170, NULL, 'C', '100'),
  (2019, 170, NULL, 'D', '250'),
  (2019, 170, NULL, 'E', '500'),
  (2019, 171, NULL, 'A', 'C412 x C312 x C312 x C212'),
  (2019, 171, NULL, 'B', 'C412 + C38 + C35 + C22'),
  (2019, 171, NULL, 'C', 'C412 x 2 x C38 x C25'),
  (2019, 171, NULL, 'D', 'C412 + 2 + C312 + C312'),
  (2019, 171, NULL, 'E', 'C412 x C38 x C35 x C22'),
  (2019, 172, NULL, 'A', 'Janeiro.'),
  (2019, 172, NULL, 'B', 'Fevereiro.'),
  (2019, 172, NULL, 'C', 'Março.'),
  (2019, 172, NULL, 'D', 'Abril.'),
  (2019, 172, NULL, 'E', 'Maio.'),
  (2019, 173, NULL, 'A', '0,0500'),
  (2019, 173, NULL, 'B', '0,1000'),
  (2019, 173, NULL, 'C', '0,1125'),
  (2019, 173, NULL, 'D', '0,3125'),
  (2019, 173, NULL, 'E', '0,5000'),
  (2019, 174, NULL, 'A', 'I.'),
  (2019, 174, NULL, 'B', 'II.'),
  (2019, 174, NULL, 'C', 'III.'),
  (2019, 174, NULL, 'D', 'IV.'),
  (2019, 174, NULL, 'E', 'V.'),
  (2019, 175, NULL, 'A', '1,44.'),
  (2019, 175, NULL, 'B', '1,16'),
  (2019, 175, NULL, 'C', '1,10.'),
  (2019, 175, NULL, 'D', '1,00.'),
  (2019, 175, NULL, 'E', '0,95.'),
  (2019, 176, NULL, 'A', '23,3%.'),
  (2019, 176, NULL, 'B', '25,0%.'),
  (2019, 176, NULL, 'C', '50,0%.'),
  (2019, 176, NULL, 'D', '87,5%.'),
  (2019, 176, NULL, 'E', '100,0%.'),
  (2019, 177, NULL, 'A', '1.'),
  (2019, 177, NULL, 'B', '2.'),
  (2019, 177, NULL, 'C', '4.'),
  (2019, 177, NULL, 'D', '5.'),
  (2019, 177, NULL, 'E', '8.'),
  (2019, 178, NULL, 'A', '20.'),
  (2019, 178, NULL, 'B', '27.'),
  (2019, 178, NULL, 'C', '44.'),
  (2019, 178, NULL, 'D', '55.'),
  (2019, 178, NULL, 'E', '71.'),
  (2019, 179, NULL, 'A', '1 → 4 → 5 → 4 → 1 → 6 → 1 → 4'),
  (2019, 179, NULL, 'B', '1 → 2 → 3 → 1 → 4 → 1 → 4 → 4'),
  (2019, 179, NULL, 'C', '1 → 4 → 5 → 4 → 1 → 6 → 1 → 2 → 3'),
  (2019, 179, NULL, 'D', '1 → 2 → 3 → 5 → 4 → 1 → 6 → 1 → 4'),
  (2019, 179, NULL, 'E', '1 → 4 → 2 → 3 → 5 → 1 → 6 → 1 → 4'),
  (2019, 180, NULL, 'A', 'Austrália.'),
  (2019, 180, NULL, 'B', 'Canadá.'),
  (2019, 180, NULL, 'C', 'EUA.'),
  (2019, 180, NULL, 'D', 'França.'),
  (2019, 180, NULL, 'E', 'Reino Unido.')
) AS v(ano, numero, lingua, letra, texto)
JOIN questao q ON q.ano = v.ano AND q.numero = v.numero AND q.lingua_estrangeira IS NOT DISTINCT FROM v.lingua
ON CONFLICT DO NOTHING;

-- Conferência: a migration falha (e é desfeita) se alguma linha não encontrou suas chaves.
DO $$
DECLARE
  total_questoes integer := (SELECT COUNT(*) FROM questao WHERE ano = 2019);
  total_alternativas integer := (SELECT COUNT(*) FROM alternativa al JOIN questao q ON q.id = al.questao_id WHERE q.ano = 2019);
BEGIN
  IF total_questoes <> 180 OR total_alternativas <> 900 THEN
    RAISE EXCEPTION 'Carga do ENEM 2019 incompleta: % questões e % alternativas (esperado: 180 e 900)',
      total_questoes, total_alternativas;
  END IF;
END $$;
