-- =============================================================================
-- estudenem · Banco de questões do ENEM 2023 (1ª aplicação, caderno AZUL)
--
-- Gerado automaticamente por backend/tools/enem-import/importar_enem.py.
-- NÃO EDITE MANUALMENTE: altere o importador e gere o arquivo novamente.
-- Executado pela migration CargaEnem2023 (Estudenem.Infrastructure/Persistence/Migrations).
--
-- Fontes:
--   INEP, Microdados do ENEM 2023 (ITENS_PROVA_2023.csv): gabarito oficial, habilidade,
--     parâmetros da TRI e itens desconsiderados.
--   API pública enem.dev: enunciados, alternativas e imagens das questões 6 a 33, 35 a 43, 45 a 55, 57 a 64, 66 a 128, 130 a 173 e 175 a 180; 2 a 5 de espanhol.
--   maritaca-ai/enem (Hugging Face, licença Apache-2.0): questões 34, 44, 56, 65, 129 e 174; 1 a 5 de inglês.
--   INEP, caderno azul (transcrição em tools/enem-import/transcricoes): questão 1 de espanhol.
--   INEP, cadernos de prova do caderno azul: conferência e correção das alternativas.
--   INEP, Matriz de Referência do ENEM: habilidades e objetos de conhecimento.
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

-- Disciplinas (15)
INSERT INTO disciplina (area_id, nome)
SELECT a.id, v.nome
FROM (VALUES
  ('LC', 'Língua Portuguesa'),
  ('LC', 'Literatura'),
  ('LC', 'Inglês'),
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
  ('LC', 'Inglês', 'Interpretação de texto em língua inglesa'),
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
  ('CH', 'Filosofia', 'Filosofia moderna e contemporânea'),
  ('CH', 'Filosofia', 'Ética e política'),
  ('CH', 'Sociologia', 'Cultura, identidade e movimentos sociais'),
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
  ('CN', 'Química', 'Estequiometria e grandezas químicas'),
  ('CN', 'Química', 'Materiais, ligações e propriedades'),
  ('CN', 'Química', 'Soluções, ácidos, bases e sais'),
  ('CN', 'Química', 'Cinética e equilíbrio químico'),
  ('CN', 'Química', 'Química orgânica'),
  ('CN', 'Química', 'Química ambiental e energia'),
  ('CN', 'Biologia', 'Citologia e bioquímica'),
  ('CN', 'Biologia', 'Genética e biotecnologia'),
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
  ('LC', 2023, 499.9781, 108.0866, 3000, 0.0292, 0.0508),
  ('CH', 2023, 501.4895, 112.3104, 3000, 0.0292, 0.0512),
  ('CN', 2023, 501.1441, 113.1027, 3000, 0.0288, 0.0505),
  ('MT', 2023, 500.0205, 129.6459, 3000, 0.0292, 0.0503)
) AS v(area, ano, intercepto, inclinacao, participantes, rmse, erro_maximo)
JOIN area a ON a.sigla = v.area
ON CONFLICT DO NOTHING;

-- Questões (185)
INSERT INTO questao (area_id, disciplina_id, conteudo_id, habilidade_id, ano, numero, dia, lingua_estrangeira,
                     codigo_item_inep, enunciado, gabarito, tri_a, tri_b, tri_c, motivo_exclusao_tri, metodo_classificacao)
SELECT a.id, d.id, c.id, h.id, v.ano, v.numero, v.dia, v.lingua,
       v.codigo_item, v.enunciado, v.gabarito, v.tri_a, v.tri_b, v.tri_c, v.motivo, v.metodo
FROM (VALUES
  -- Questão 1 (espanhol) · LC · Espanhol · Interpretação de texto em língua espanhola · H6
  (2023, 1, 1, 'espanhol', 'LC', 'Espanhol', 'Interpretação de texto em língua espanhola', 6, 140765, '**TEXTO I**

*¿QUÉ ME PASA?:*

¿PorQUÉ ME CUESTA TANTO ESTUDIAR?  
¿pORQUÉ ME CUESTA TANTO CONCENTRARME?  
¿PoRQUÉ......  
¿pORQUÉ......  
......  
¿PORQUé NO CONSIGO APRENDER COMO LOS DEMÁS?

![Cartaz do filme Taare Zameen Par (Como estrellas en la tierra): um adulto e um menino se olham, sorrindo, frente a frente; entre eles, desenhos infantis de um disco voador e de pequenas figuras.](/midia/enem/2023/q001-espanhol/q001-espanhol-cartaz.webp)

Disponível em: www.otrasvoceseneducacion.org. Acesso em: 8 nov. 2022.

**TEXTO II**

Ishaan Awashi es un niño de 8 años cuyo mundo está plagado de maravillas que nadie más parece apreciar: colores, peces, perros y cometas, que simplemente no son importantes en la vida de los adultos, que parecen más interesados en cosas como los deberes, las notas o la limpieza. E Ishaan parece no poder hacer nada bien en clase. Cuando los problemas que ocasiona superan a sus padres, es internado en un colegio para que le disciplinen. Las cosas no mejoran en el nuevo colegio, donde Ishaan tiene además que aceptar estar lejos de sus padres. Hasta que un día, el nuevo profesor de arte, Ram Shankar Nikumbh, entra en escena, se interesa por el pequeño Ishaan y todo cambia.

Disponível em: https://elfinalde.com. Acesso em: 26 out. 2021 (adaptado).

O filme *Como estrellas en la tierra* aborda o tema da dislexia. Relacionando o cartaz do filme com a sinopse, constata-se que o(a)', 'A', 3.17668, 0.44857, 0.18727, NULL, 'habilidade'),
  -- Questão 1 (ingles) · LC · Inglês · Interpretação de texto em língua inglesa · H6
  (2023, 1, 1, 'ingles', 'LC', 'Inglês', 'Interpretação de texto em língua inglesa', 6, 140743, '![Descrição do cartaz: Foto de parte de um lixão, com a frase “Food for thought” escrita entre sacos de lixo e restos de alimentos. Abaixo da foto, o texto: “The average American tosses 300 pounds of food each year, making food the number one contributor to America’s landfills. Eat your leftlovers and keep your perishables in the fridge – the Earth is counting on it”.](/midia/enem/2023/q001-ingles/fileoutpart6.webp)


Esse cartaz de campanha sugere que', 'B', 2.79003, 0.21669, 0.49995, NULL, 'habilidade'),
  -- Questão 2 (espanhol) · LC · Espanhol · Interpretação de texto em língua espanhola · H7
  (2023, 2, 1, 'espanhol', 'LC', 'Espanhol', 'Interpretação de texto em língua espanhola', 7, 141707, 'Me niego rotundamente
A negar mi voz,
Mi sangre y mi piel.
Y me niego rotundamente
A dejar de ser yo,
A dejar de sentirme bien
Cuando miro mi rostro en el es
Con mi boca
Rotundamente grande
Y mi nariz
Rotundamente hermosa,
Y mis dientes
Rotundamente blancos,
Y mi piel valientemente negra.
Y me niego categóricamente
A dejar de hablar
Mi lengua, mi acento y mi historia
Y me niego absolutamente
A ser parte de los que callan,
De los que temen,
De los que lloran
Porque me acepto
Rotundamente libre,
Rotundamente negra,
Rotundamente hermosa.
CAMPELL BARR, S. Disponível em:
https.negracubanateniaqueser.com
Acesso em 25 out. 2021.
Para enfatizar caracteristicas e atitudes que reforçam a identidade da mulher negra, o poema da escritora costarriquenha apresenta:', 'A', 1.24572, 1.98521, 0.17301, NULL, 'habilidade'),
  -- Questão 2 (ingles) · LC · Inglês · Interpretação de texto em língua inglesa · H5
  (2023, 2, 1, 'ingles', 'LC', 'Inglês', 'Interpretação de texto em língua inglesa', 5, 140595, 'No man is an island,
Entire of itself;
Every man is a piece of the continent,
A part of the main.
[...]
Any man’s death diminishes me,
Because I am involved in mankind.
Nesse poema, a expressão “No man is an island”ressalta o(a)', 'B', 2.11783, 1.27877, 0.12469, NULL, 'habilidade'),
  -- Questão 3 (espanhol) · LC · Espanhol · Interpretação de texto em língua espanhola · H8
  (2023, 3, 1, 'espanhol', 'LC', 'Espanhol', 'Interpretação de texto em língua espanhola', 8, 141715, '**“Caramelos” en sus suelos**

Las tierras de España, tu vista enamoran;

sus gentes; te amistan; ¿“cocinas”?, ¡“te molan”!

¿El plato común?, ¡pues «tortilla/patatas»!;

en bares, figones, o tascas, ¡las «tapas»!;

“sabor nacional”, ¡el «gazpacho», sus «vinos»,

«sangría», y «jamón» de sabrosos cochinos!

(Cual “sellos”, te grabas sus «Típicos Platos»;

¡sabrás por dó pasas, por sólo tu olfato!,

¡si en cada lugar, un sabor peculiar,

“al paso” cautiva tu buen paladar!).

¡Son más que “recetas”!, será “alegoría”!,

¡será “identidad”! (¡hay “reserva” en su «Guía»!);

son platos allende un “timón conductor”,

¡son mar, ríos, sierras!, ¡son valles, son flor!,

¡y aportan “Conventos” a gastronomia,

sus «dulces»! (sabor “celestial”, ¡de ambrosia!).

QUIROZ Y LÓPEZ M. Disponível em: https://pt.calameo.com. Acesso em: 25 out. 2021.

Nesse poema, o eu poético enaltece a', 'E', 2.65505, 0.51608, 0.18619, NULL, 'habilidade'),
  -- Questão 3 (ingles) · LC · Inglês · Interpretação de texto em língua inglesa · H8
  (2023, 3, 1, 'ingles', 'LC', 'Inglês', 'Interpretação de texto em língua inglesa', 8, 140736, '## Things We Carry on the Sea
We carry tears in our eyes: good-bye father, good-bye mother
We carry soil in small bags: may home never fade in our hearts
We carry carnage of mining, droughts, floods, genocides
We carry dust of our families and neighbors incinerated in mushroom clouds
We carry our islands sinking under the sea
We carry our hands, feet, bones, hearts and best minds for a new life
We carry diplomas: medicine, engineer, nurse, education, math, poetry, even if they mean nothing to the other shore
We carry railroads, plantations, laundromats, bodegas, taco trucks, farms, factories, nursing homes, hospitals, schools, temples... built on [our ancestors’ backs
We carry old homes along the spine, new dreams in our chestsWe carry yesterday, today and tomorrowWe’re orphans of the wars forced upon us
We’re refugees of the sea rising from industrial wastes And we carry our mother tongues
[...]
As we drift... in our rubber boats... from shore... to shore... to shore...
Ao retratar a trajetória de refugiados, o poema recorre à imagem de viagem marítima para destacar o(a)', 'D', 2.40685, 0.91466, 0.10159, NULL, 'habilidade'),
  -- Questão 4 (espanhol) · LC · Espanhol · Interpretação de texto em língua espanhola · H5
  (2023, 4, 1, 'espanhol', 'LC', 'Espanhol', 'Interpretação de texto em língua espanhola', 5, 140649, 'Manipular es sembrar en la conciencia y en la mente de la gente ideas, actitudes, conceptos y aspiraciones -incluso falsas, inmorales y deshonestas- que sirvan a los objetivos -ocultos o abiertos- de sus manipuladores.

Manipular es una de las primeras cosas que aprendemos en la vida. A muy temprana edad, los bebes descubren el poder del llanto, el berrinche, los pataleos, la risa o alguna “gracia” como recursos para demandar atención, exigir comida, pedir ayuda o simplemente mantener ocupada a la gente. Nuestras actitudes de adultos reflejan lo mucho o poco que algunos maduraron, procesaron y rebasaron ese periodo.

Para que exista un manipulador, debe haber una base de ciudadanos indefensos, dóciles, desinformados. El manipulador es celoso, a veces casi paranoico; no admite cuestionamientos ni quiere que nadie ocupe su espacio, sabe que su vigencia depende de presencia controladora. Todos los días, hay que marcar la línea de discurso, incidir en el debate. El ridículo vale la pena si con ello se logra una cortina de humo.

Disponível em: www.forbes.com.mx. Acesso em: 7 out. 2021 (adaptado).

Nesse texto, a expressão “cortina de humo” revela que o manipulador', 'B', 2.23798, 0.86091, 0.18548, NULL, 'habilidade'),
  -- Questão 4 (ingles) · LC · Inglês · Interpretação de texto em língua inglesa · H8
  (2023, 4, 1, 'ingles', 'LC', 'Inglês', 'Interpretação de texto em língua inglesa', 8, 140785, '(fragmento)
Spanglish
Tato Laviera
pues estoy creando Spanglish
bi-cultural systems
scientific lexicographical
inter-textual integrations
two expressions
existentially wired
two dominant languages
continentally abrazándose
in colloquial combate
imperio spanglish emerges
sobre territorio bi-lingual
las novelas mexicanas
mixing with radiorocknroll
immigrant/migrant
nasal mispronouncements
hip-hop, street salsa, spanish pop
standard english classroom
with computer technicalitie
spanglish is literally perfect
Nesse poema de Tato Laviera, o eu lírico destaca uma', 'A', 2.4787, 0.39216, 0.33723, NULL, 'habilidade'),
  -- Questão 5 (espanhol) · LC · Espanhol · Interpretação de texto em língua espanhola · H6
  (2023, 5, 1, 'espanhol', 'LC', 'Espanhol', 'Interpretação de texto em língua espanhola', 6, 15035, '**Que quede claro**

Cómo es posible que se cierren

tantas bocas, tantos ojos,

tantas puertas, muchas mentes ante un

acto xenofóbico sin precedentes.

Presidentes, ministros, cancilleres,

autoridades, responsables.

¿Quién pagará el daño causado a familiares?

Por un loco del estrada sin modales. \[…\]

Se alejó de aquel lugar donde su color era

mucho más que su color, era su raza.

Persiguiendo un sueño que desapareció,

que se fusionó y terminó en una pesadilla. \[…\]

Déjame que te cuente esta historia

que sucedió en el metro de Barcelona,

cuando aquella mañana la injusticia

y xenofobia se juntaron de la mano,

protagonizando una de las más feas escenas de racismo.

En aquel vagón viajaba un ángel de color diferente,

en su camino se interpuso aquel inconsciente,

que aún sabiendo lo que hacía,

seguía hablando con su gente.

Le dio al ángel dos patadas en su cara,

se rió de ella sin cambiar la mirada.

Y aún anda suelto, aún anda suelto…

ORISHAS. In: **Cosita buena**. Delaware: Suerte Publishing LCC, 2008 (fragmento).

A letra da canção Que quede claro, da banda cubana Orishas, revela o(a)', 'A', 1.77757, -0.01459, 0.17756, NULL, 'habilidade'),
  -- Questão 5 (ingles) · LC · Inglês · Interpretação de texto em língua inglesa · H7
  (2023, 5, 1, 'ingles', 'LC', 'Inglês', 'Interpretação de texto em língua inglesa', 7, 140732, '![Descrição do cartum: Em um escritório, dois homens circulam segurando papéis e pastas, outros conversam em pares, e um está trabalhando em um computador. Todos têm as mesmas feições e características físicas e usam ternos, gravatas e sapatos iguais. Abaixo da imagem, o texto: “Oh, you’ll love working here. Nobody treats you any differently just because of your age, race, or gender”.](/midia/enem/2023/q005-ingles/fileoutpart7.webp)


Ao retratar o ambiente de trabalho em um escritório, esse cartum tem por objetivo', 'B', 2.91867, 0.12363, 0.19992, NULL, 'habilidade'),
  -- Questão 6 · LC · Educação Física · Práticas corporais e cultura corporal · H9
  (2023, 6, 1, NULL, 'LC', 'Educação Física', 'Práticas corporais e cultura corporal', 9, 141233, 'A sessão do Comitê Olímpico Internacional (COI) aprovou uma mudança histórica e inédita no lema olímpico, criado em 1894 pelo Barão Pierre de Coubertin para expressar os valores e a excelência do esporte. Mais de 120 anos depois, o lema tem sua primeira alteração para ressaltar a solidariedade e incluir a palavra “juntos” mais rápido, mais alto, mais forte – juntos. A mudança foi aprovada por unanimidade pelos membros do COI e celebrada pelo presidente da entidade.
Disponível em: https://ge.globo.com Acesso em: 10 nov. 2021 (adaptado)
De acordo com o texto, a alteração do lema olímpico teve como objetivo a', 'D', 1.74151, 0.50452, 0.15417, NULL, 'habilidade'),
  -- Questão 7 · LC · Literatura · Texto literário e contexto de produção · H17
  (2023, 7, 1, NULL, 'LC', 'Literatura', 'Texto literário e contexto de produção', 17, 140884, '**Mais iluminada que outras**

Tenho dois seios, estas duas coxas, duas mãos que me são muito úteis, olhos escuros, estas duas sobrancelhas que preencho com maquiagem comprada por dezenove e noventa e orelhas que não aceitam bijuterias. Este corpo é um corpo faminto, dentado, cruel, capaz e violento. Movo os braços e multidões correm desesperadas. Caminho no escuro com o rosto para baixo, pois cada parte isolada de mim tem sua própria vida e não quero domá-las. Animal da caatinga. Forte demais. Engolidora de espadas e espinhos. Dizem e eu ouvi, mas depois também li, que o estado do Ceará aboliu a escravidão quatro anos antes do restante do país. Todos aqueles corpos que eram trazidos com  
seus dedos contados, seus calcanhares prontos e seus umbigos em fogo, todos eles foram interrompidos no porto. Um homem – dizem e eu ouvi e depois também li — liderou o levante. E todos esses corpos foram buscar outros incômodos. Foram ser incomodados.

ARRAES. J. Redemoinho em dia quente. São Paulo: Alfaguara, 2019.

Nesse texto, os recursos expressivos usados pela narradora', 'A', 1.35926, 1.14954, 0.23381, NULL, 'habilidade'),
  -- Questão 8 · LC · Língua Portuguesa · Variação linguística e norma-padrão · H27
  (2023, 8, 1, NULL, 'LC', 'Língua Portuguesa', 'Variação linguística e norma-padrão', 27, 141443, '**De quem é esta língua?**

Uma pequena editora brasileira, a Urutau, acaba de lançar em Lisboa uma “antologia antirracista de poetas estrangeiros em Portugal”, com o título Volta para a tua terra.

O livro denuncia as diversas formas de racismo a que os imigrantes estão sujeitos. Alguns dos poetas brasileiros antologiados queixam-se do desdém com que um grande número de portugueses acolhe o português brasileiro. É uma queixa frequente.

“Aqui em Portugal eles dizem / — eles dizem – / que nosso português é errado, que nós não falamos português”, escreve a poetisa paulista Maria Giulia Pinheiro, para concluir: “Se a sua linguagem, a lusitana, / ainda conserva a palavra da opressão / ela não é a mais bonita do mundo./ Ela é uma das mais violentas”.

AGUALUSA, J. E. Disponível em: https.iloglobo.globo.com Acesso em: 22 nov. 2021 (adaptado).

O texto de Agualusa tematiza o preconceito em relação ao português brasileiro. Com base no trecho citado pelo autor, infere-se que esse preconceito se deve', 'C', 2.20477, 0.52119, 0.1393, NULL, 'habilidade'),
  -- Questão 9 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H30
  (2023, 9, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 30, 88031, 'Na Idade Média, as notícias se propagavam com surpreendente eficácia. Segundo uma emérita professora de Sorbonne, um cavalo era capaz de percorrer 30 quilômetros por dia, mas o tempo podia se acelerar dependendo do interesse da notícia. As ordens mendicantes tinham um papel importante na disseminação de informações, assim como os jograis, os peregrinos e os vagabundos, porque todos eles percorriam grandes distâncias. As cidades também tinham correios organizados e selos para lacrar mensagens e tentar certificar a veracidade das correspondências. Graças a tudo isso, a circulação de boatos era intensa e politicamente relevante. Um exemplo clássico de _fake news_ da era medieval é a história do rei que desaparece na batalha e reaparece muito depois, idoso e transformado.

Disponível em: www.elpais.com.br. Acesso em: 18 jun. 2018 (adaptado)

A propagação sistemática de informações é um fenômeno recorrente na história e no desenvolvimento das sociedades. No texto, a eficácia dessa propagação está diretamente relacionada ao (à)', 'E', 1.73107, 1.60103, 0.19199, NULL, 'habilidade'),
  -- Questão 10 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H29
  (2023, 10, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 29, 111887, 'Se a interferência de contas falsas em discussões políticas nas redes sociais já representava um perigo para os sistemas democráticos, sua sofisticação e maior semelhança com pessoas reais têm agravado o problema pelo mundo.

O perigo cresceu porque a tecnologia e os métodos evoluíram dos robôs, os “bots” — softwares com tarefas on-line automatizadas —, para os “ciborgues” ou “trolls”, contas controladas diretamente por humanos com ajuda de um pouco de automação.

Mas pesquisadores começam agora a observar outros padrões de comportamento: quando mensagens não são programadas, sua publicação se concentra só em horários de trabalho, já que é controlada por pessoas cuja profissão é exatamente essa, administrar um perfil falso durante o dia.

Outra pista: a pobreza vocabular das mensagens publicadas por esses perfis. Um funcionário de uma empresa que supostamente produzia e vendia perfis falsos explica que às vezes “faltava criatividade” para criar mensagens distintas controlando tantos perfis falsos ao mesmo tempo.

GRAGNANI, J. Disponível em: www.bbc.com. Acesso em: 16 dez. 2017.

De acordo com o texto, a análise de características da linguagem empregada por perfis automatizados contribui para o(a)', 'E', 3.04416, 0.33951, 0.1833, NULL, 'habilidade'),
  -- Questão 11 · LC · Língua Portuguesa · Texto argumentativo e intencionalidade · H23
  (2023, 11, 1, NULL, 'LC', 'Língua Portuguesa', 'Texto argumentativo e intencionalidade', 23, 118301, 'Maio foi colorido de amarelo, e o foi porque mundialmente amarelo é a cor convencionada para as advertências. No trânsito, essas advertências têm sido fatais. A estimativa, caso nada seja feito, é a de que se atinjam assustadoras 2,4 milhões de mortes no trânsito em 2030 em todo o mundo.  
A pressa constante, o sentimento de invencibilidade, a certeza de invulnerabilidade, a necessidade de poder, a falta de civilidade, a certeza de impunidade, a ausência de solidariedade, a inexistência de compaixão e o desrespeito por si próprio são circunstâncias reais que, não raro, concorrem para o comportamento violento no trânsito.  
O Maio Amarelo, que preconiza a atenção pela vida, é uma das iniciativas nesse sentido. E é precisamente a atenção pela vida que está esquecida. Essa atenção, por certo, requer menos pressa, mais civilidade, limites assegurados, consciência de vulnerabilidade, solidariedade, compaixão e respeito por si e pelo outro. Reafirmar e praticar esses princípios e valores talvez seja um caminho mais seguro e menos violento, que garanta a vida e não celebre a morte.

Disponível em: http://portaldotransito.com.br. Acesso em: 11 dez. 2018 (adaptado).

Considerando os procedimentos argumentativos utilizados, infere-se que o objetivo desse texto é', 'D', 0.95292, -0.47764, 0.00564, NULL, 'habilidade'),
  -- Questão 12 · LC · Literatura · Texto literário e contexto de produção · H15
  (2023, 12, 1, NULL, 'LC', 'Literatura', 'Texto literário e contexto de produção', 15, 141776, 'Ainda daquela vez pude constatar a bizarrice dos costumes que constituíam as leis mais ou menos constantes do seu mundo: ao me aproximar, verifiquei que o Sr. Timóteo, gordo e suado, trajava um vestido de franjas e lantejoulas que pertencera a sua mãe. O corpete descia-lhe excessivamente justo na cintura, e aqui e ali rebentava através da costura um pouco da carne aprisionada, esgarçando a fazenda e tornando o prazer de vestir-se daquele modo uma autêntica espécie de suplício. Movia-se ele com lentidão, meneando todas as suas franjas e abanando-se vigorosamente com um desses leques de madeira de sândalo, o que o envolvia numa enjoativa onda de perfume. Não sei direito o que colocara sobre a cabeça, assemelhava-se mais a um turbante ou a um chapéu sem abas de onde saiam vigorosas mechas de cabelos alourados. Como era costume seu também, trazia o rosto pintado — e para isto, bem como para suas vestimentas, apoderara-se de todo o guarda-roupa deixado por sua mãe, também em sua época famosa pela extravagância com que se vestia — o que sem dúvida fazia sobressair-lhe o nariz enorme, tão característico da família Meneses.

CARDOSO, L. Crónica da casa assassinada. São Paulo: Circulo do Livro, s.d.

Pela voz de uma empregada da casa, a descrição de um dos membros da família exemplifica a renovação da ficção urbana nos anos 1950, aqui observada na', 'C', 1.22341, 0.82185, 0.06897, NULL, 'habilidade'),
  -- Questão 13 · LC · Literatura · Texto literário e contexto de produção · H16
  (2023, 13, 1, NULL, 'LC', 'Literatura', 'Texto literário e contexto de produção', 16, 140949, 'Girassol da madrugada  
Teu dedo curioso me segue lento no rosto  
Os sulcos, as sombras machucadas por onde a  
\[vida passou.  
Que silêncio, prenda minha… Que desvio triunfal  
\[da verdade,  
Que círculos vagarosos na lagoa em que uma asa  
\[gratuita roçou..

Tive quatro amores eternos…  
O primeiro era moça donzela,  
O segundo… eclipse, boi que fala, cataclisma,  
O terceiro era a rica senhora,  
O quarto és tu… E eu afinal me repousei dos  
\[meus cuidados

ANDRADE, M. Poesias completas. Rio de Janeiro: Nova Fronteira, 2013 (fragmento).

Perante o outro, o eu lírico revela, na força das memórias evocadas, a', 'C', 1.43175, 0.80537, 0.12273, NULL, 'habilidade'),
  -- Questão 14 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H29
  (2023, 14, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 29, 140899, '**Dão Lalalão**  
Do povoado do Ão, ou dos sítios perto, alguém precisava urgente de querer vir por escutar a novela do rádio. Ouvia-a, aprendia-a, guardava na ideia, e, retornado ao Ão, no dia seguinte, a repetia a outros.

Assim estavam jantando, vinham os do povoado receber a nova parte da novela do rádio. Ouvir já tinham ouvido tudo, de uma vez, fugia da regra: falhara ali no Ão, na véspera, o caminhão de um comprador de galinhas e ovos, seo Abrãozinho Buristém, que carregava um rádio pequeno, de pilhas, armara um fio no arame da cerca… Mas queriam escutar outra vez, por confirmação. — “A estória é estável de boa, mal que acompridada: taca e não rende…” — explicava o Zuz ao Dalberto.

Soropita começou a recontar o capitulo da novela. Sem trabalho, se recordava das palavras, até com clareza — disso se admirava. Contava com prazer de demorar, encher a sala com o poder de outros altos personagens. Tomar a atenção de todos, pudesse contar aquilo noite adiante. Era preciso trazer luz, nem uns enxergavam mais os outros; quando alguém ria, ria de muito longe. O capitulo da novela estava terminando.

ROSA, J. G. **Noites do sertão (Corpo de baile)**. São Paulo: Global, 2021.

Nesse trecho do conto, o gosto dos moradores do povoado por ouvir a novela de rádio recontada por Soropita deve-se ao(à)', 'D', 1.22127, 1.21426, 0.22043, NULL, 'habilidade'),
  -- Questão 15 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H30
  (2023, 15, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 30, 118195, 'As cinzas do Museu Nacional, no Rio de Janeiro, consumido pelas chamas no mês de setembro de 2018, são mais do que restos de fósseis, cerâmicas e espécimes raros. O museu abrigava, entre mais de 20 milhões de peças, os esqueletos com as respostas para perguntas que ainda não haviam sido respondidas — ou sequer feitas — por pesquisadores brasileiros. E o incêndio pode ter calado para sempre palavras e cantos indígenas ancestrais, de línguas que não existem mais no mundo.

O acervo do local continha gravações de conversas, cantos e rituais de dezenas de sociedades indígenas, muitas feitas durante a década de 1960 com antigos gravadores de rolo e que ainda não haviam sido digitalizadas. Alguns dos registros abordavam línguas já extintas, sem falantes originais ainda vivos. “A esperança é que outras instituições tenham registros dessas línguas”, diz a linguista Marilia Facó Soares. A pesquisadora, que trabalha com os índios Tikuna, o maior grupo da Amazônia brasileira, crê ter perdido parte de seu material. “Terei que fazer novas viagens de campo para recompor meus arquivos. Mas obviamente não dá para recuperar a fala de nativos já falecidos, geralmente os mais idosos”, lamenta.

Disponível em: https://brasil.elpais.com. Acesso em: 10 dez. 2018 (adaptado).

A perda dos registros linguísticos no incêndio do Museu Nacional tem impacto potencializado, uma vez que', 'B', 1.67063, -0.06011, 0.08734, NULL, 'habilidade'),
  -- Questão 16 · LC · Língua Portuguesa · Variação linguística e norma-padrão · H26
  (2023, 16, 1, NULL, 'LC', 'Língua Portuguesa', 'Variação linguística e norma-padrão', 26, 140918, 'Mandioca, macaxeira, aipim e castelinha são nomes diferentes da mesma planta. Semáforo, sinaleiro e farol também significam a mesma coisa. O que muda é só o hábito cultural de cada região. A mesma coisa acontece com a Língua Brasileira de Sinais (Libras). Embora ela seja a comunicação oficial da comunidade surda no Brasil, existem sinais que variam em relação à região, à idade e até ao gênero de quem se comunica. A cor verde, por exemplo, possui sinais diferentes no Rio de Janeiro, Paraná e São Paulo. São os regionalismos na língua de sinais.
Essas variações são um dos temas da disciplina Linguística na língua de sinais, oferecida pela Universidade Estadual Paulista (Unesp) ao longo do segundo semestre. “Muitas pessoas pensam que a língua de sinais é universal, o que não é verdade”, explica a professora e chefe do Departamento de Linguística, Literatura e Letras Clássicas da Unesp. “Mesmo dentro de um mesmo país, ela sofre variação em relação à localização geográfica, à faixa etária e até ao gênero dos usuários” completa a especialista.
Os surdos podem criar sinais diferentes para identificar lugares, objetos e conceitos. Em São Paulo, o sinal de “cerveja” é feito com um giro do punho como uma meia- volta. Em Minas, a bebida é citada quando os dedos in- dicador e médio batem no lado do rosto. Também ocorrem mudanças históricas. Um sinal pode sofrer alterações decorrentes dos costumes da geração que o utiliza.
Disponível em: www.educacao.sp.gov.br. Acesso em 1 nov. 2021 (adaptado)
Nesse texto, a Língua Brasileira de Sinais (Libras)', 'A', 2.96562, 0.57507, 0.16642, NULL, 'habilidade'),
  -- Questão 17 · LC · Língua Portuguesa · Variação linguística e norma-padrão · H27
  (2023, 17, 1, NULL, 'LC', 'Língua Portuguesa', 'Variação linguística e norma-padrão', 27, 120115, 'Como é bom reencontrar os leitores da _Revista da Cultura_ por meio de uma publicação com outro visual, conteúdo de qualidade e interesses ampliados! _\]cultura\[_, este nome simples, e eu diria mesmo familiar, nasce entre dois colchetes voltados para fora. E não é por acaso: são sinais abertos, receptivos, propícios à circulação de ideias. O DNA da publicação se mantém o mesmo, afinal, por longos anos montamos nossas edições com assuntos saídos das estantes de uma grande livraria — e assim continuará sendo. Literatura, sociologia, filosofia, artes… nunca será difícil montar a pauta da revista porque os livros nos ensinam que monotonia é só para quem não lê.

HERZ, P. J _**\]cultura\[**_, n. 1, jun. 2018 (adaptado).

O uso não padrão dos colchetes para nomear a revista atribui-lhes uma nova função e está correlacionado ao(à)', 'D', 3.23823, 0.59679, 0.20038, NULL, 'habilidade'),
  -- Questão 18 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H28
  (2023, 18, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 28, 140905, '**TEXTO I**

**Alegria, alegria**  
O sol nas bancas de revista  
Me enche de alegria e preguiça  
Quem lê tanta noticia  
Eu vou  
Por entre fotos e nomes  
Os olhos cheios de cores  
O peito cheio de amores vãos  
Eu vou  
Por que não, por que não?

VELOSO, C. **Alegria, alegria**. Rio de Janeiro: Polygram, 1990 (fragmento)

**ТЕХТО II**

**Anjos tronchos**  
Uns anjos tronchos do Vale do Silício  
Desses que vivem no escuro em plena luz  
Disseram vai ser virtuoso no vício  
Das telas dos azuis mais do que azuis

Agora a minha história é um denso algoritmo  
Que vende venda a vendedores reais  
Neurônios meus ganharam novo outro ritmo  
E mais, e mais, e mais, e mais, e mais

VELOSO, C. **Meu coco**. Rio de Janeiro: Sony, 2021 (fragmento)

Embora oriundas de momentos históricos diferentes essas letras de canção têm em comum a', 'B', 2.28551, 2.41311, 0.221, NULL, 'habilidade'),
  -- Questão 19 · LC · Língua Portuguesa · Texto argumentativo e intencionalidade · H23
  (2023, 19, 1, NULL, 'LC', 'Língua Portuguesa', 'Texto argumentativo e intencionalidade', 23, 141474, '“São tantas formas de matar um preto
Que para alguns sua morte é justificada
Devia tá fazendo coisa errada
Se não era bandido, um dia ia ser
Por ser PRETO sua morte é defendida
O PRETO sempre merece morrer”.
A estrofe acima é do poeta e educador social Baticum Proletário, que atua na periferia de Fortaleza, no Ceará, preparando jovens — em quase sua totalidade negros – para enfrentar as dificuldades impostas pelo racismo estrutural no país.
É a partir da arte que Baticum consegue envolver a juventude em um projeto de fortalecimento dessa população ao promover batalhas de rimas, slams e saraus com temáticas que discutem os problemas sociais. Não por acaso, o tema mais explorado nas rimas, versos e prosas é a violência. De acordo com o mais recente Atlas da violência, em 2019, os negros representaram 77% das vítimas de homicídios, quase 30 assassinatos por 100 mil habitantes, a maioria deles jovens.
O Atlas revela ainda que um negro tem quase 2,7 vezes mais chance de ser morto do que um branco, o que justifica o movimento de resistência crescente no Brasil.
MENDONÇA. F. Disponível em: www.cartacapital.com.br. Acesso em: 22 nov. 2021 (adaptado).
O uso de citação e de dados estatísticos nesse texto tem o objetivo de', 'D', 1.63551, 0.00891, 0.2048, NULL, 'habilidade'),
  -- Questão 20 · LC · Língua Portuguesa · Texto argumentativo e intencionalidade · H24
  (2023, 20, 1, NULL, 'LC', 'Língua Portuguesa', 'Texto argumentativo e intencionalidade', 24, 140869, 'No princípio era o verbo. A frase que abre o primeiro capítulo do Evangelho de João e remete à criação do mundo, assim como também faz o Gênesis, é a mais famosa da Bíblia. A ideia de que o mundo é criado pela palavra, porém, é tão estruturante que está presente em outras religiões, para muito além das fundadas no cristianismo. Como humanos, a linguagem é o mundo que habitamos. Basta tentar imaginar um mundo em que não podemos usar palavras para dizer de nós e dos outros para compreender o que isso significa. Ou um mundo em que aquilo que você diz não é entendido pelo outro, e o que o outro diz não é entendido por você.
O que acontece então quando a palavra é destruída e, com ela, a linguagem?
Durante séculos, em diferentes sociedades e línguas, é importante lembrar, a linguagem serviu — e ainda serve — para manter privilégios de grupos de poder e deixar todos os outros de fora. Quem entende linguagem de advogados, juízes e promotores, linguagem de médicos, linguagem de burocratas, linguagem de cientistas? A maior parte da população foi submetida à violência de proposital mente ser impedida de compreender a linguagem daqueles que determinam seus destinos.
Se o princípio é o verbo, o fim pode ser o silenciamento. Mesmo que ele seja cheio de gritos entre aqueles que já não têm linguagem comum para compreender uns aos outros.
BRUM, E. Disponível em: https://brasil.elpais.com. Acesso em: 5 nov. 2021.
Nesse texto, a estratégia usada para convencer o leitor de que uma grande parcela da população não compreende a linguagem daqueles que detêm o poder foi', 'E', 1.15309, 1.88931, 0.22049, NULL, 'habilidade'),
  -- Questão 21 · LC · Língua Portuguesa · Variação linguística e norma-padrão · H25
  (2023, 21, 1, NULL, 'LC', 'Língua Portuguesa', 'Variação linguística e norma-padrão', 25, 140942, 'Um grupo de pesquisadores da Universidade Federal do Ceará desenvolveu um dicionário para traduzir sintomas de doenças da linguagem popular para os termos médicos. Defruço, chanha e piloura, por exemplo, podem ser termos conhecidos para muitos, mas, durante uma consulta médica, o desconhecimento pode significar um diagnóstico errado.
“Isso é um registro histórico e pode ser muito útil para estudos dessas comunidades, na abordagem médica delas. É de certa forma pioneiro no Brasil e, sem dúvida, um instrumento de trabalho importante, porque a comunicação é fundamental na relação médico-paciente”, avalia o reitor da instituição.
Disponível em: https://gl.globo.com. Acesso em: 1 nov. 2021 (adaptado).
Ao registrarem usos regionais de termos da área médica, Pesquisadores', 'D', 2.53674, 0.2806, 0.1843, NULL, 'habilidade'),
  -- Questão 22 · LC · Língua Portuguesa · Gêneros textuais e funções da linguagem · H20
  (2023, 22, 1, NULL, 'LC', 'Língua Portuguesa', 'Gêneros textuais e funções da linguagem', 20, 140847, 'Alguém muito recentemente cortara o mato, que na época das chuvas crescia e rodeava a casa da mãe de Ponciá Vicêncio e de Luandi. Havia também vestígios de que a terra fora revolvida, como se ali fosse plantar uma pequena roça. Luandi sorriu. A mãe devia estar bastante forte, pois ainda labutava a terra. Cantou alto uma cantiga que aprendera com o pai, quando eles trabalhavam na terra dos brancos. Era uma canção que os negros mais velhos ensinavam aos mais novos. Eles diziam ser uma cantiga de voltar, que os homens, lá na África, entoavam sempre, quando estavam regressando da pesca, da caça ou de algum lugar. O pai de Luandi, no dia em que queria agradar à mulher, costumava entoar aquela cantiga ao se aproximar de casa. Luandi não entendia as palavras do canto; sabia, porém, que era uma língua que alguns negros falavam ainda, principalmente os velhos. Era uma cantiga alegre. Luandi, além de cantar, acompanhava o ritmo batendo com as palmas das mãos em um atabaque imaginário. Estava de regresso à terra. Voltava em casa. Chegava cantando, dançando a doce e vitoriosa cantiga de regressar.

EVARISTO, C. **Ponciá Vicêncio**. Rio de Janeiro: Pallas, 2018.

A leitura do texto permite reconhecer a “cantiga de voltar” como patrimônio linguístico que', 'C', 3.15133, 0.25141, 0.1738, NULL, 'habilidade'),
  -- Questão 23 · LC · Língua Portuguesa · Texto argumentativo e intencionalidade · H22
  (2023, 23, 1, NULL, 'LC', 'Língua Portuguesa', 'Texto argumentativo e intencionalidade', 22, 140987, 'TEXTO I  
Zapeei os canais, como há dezenas de anos faço, e pá: parei num que exibia um episódio daquela velha família do futuro, Os Jetsons.  
Nesse episódio em particular, a Jane Jetson, esposa do George, tratava de dirigir aquele veículo voador deles. Meu queixo foi caindo à medida que as piadinhas machistas sobre mulheres dirigirem foram se acumulando.  
Impressionante! Que futuro careta aqueles roteiristas imaginavam! Seriam incapazes de projetar algo melhor, e não apenas em termos de tecnologias, robôs e carros voadores? Será que nossa máxima visão de futuro só atinge as coisas, e jamais as pessoas? Como a Jane, uma mulher de 33 anos no desenho, poderia ser o que foram as minhas bisavós?  
O futuro, naquele desenho, se esqueceu de ser melhor nas relações entre as pessoas. Aliás… tão parecido com a vida.  
Fiquei de cara, como dizemos aqui, ou como dizíamos na minha adolescência, pobre adolescência, aprendendo, sem querer e sem muita defesa, um futuro tão besta quanto o passado.

RIBEIRO, A. E. Disponível em: www.rascunho.com.br. Acesso em: 21 out. 2021 (adaptado).

TEXTO II  
Masculino e feminino são campos escorregadios que só se definem por oposição, sempre incompleta, um do outro. São formações imaginárias que buscam produzir uma diferença radical e complementar onde só existem, de fato, mínimas diferenças. O resto é questão de estilo. Até pelo menos a segunda metade do século 19, o divisor de águas era claro: os homens ocupavam o espaço público. As mulheres tratavam da vida privada. Privada de quê? De visibilidade, diria Hannah Arendt. De visibilidade pública. Do que as mulheres estiveram privadas até o século 20 foi de presença pública manifesta não em imagem, mas em palavra. A palavra feminina, reservada ao espaço doméstico, não produzia diferença na vida social.

KHEL, M. R. Disponível em: https://alias.estadao.com.br. Acesso em: 19 out. 2021 (adaptado).

A representação da mulher apresentada no Texto I pode ser explicada pelo Texto II no que diz respeito à(às)', 'C', 1.84344, 1.65132, 0.12303, NULL, 'habilidade'),
  -- Questão 24 · LC · Língua Portuguesa · Texto argumentativo e intencionalidade · H21
  (2023, 24, 1, NULL, 'LC', 'Língua Portuguesa', 'Texto argumentativo e intencionalidade', 21, 140857, '![](/midia/enem/2023/q024/78918e1a-00e2-4972-b8f7-9cc17a935ec2.webp)

Esse anúncio publicitário, veiculado durante o contexto da pandemia de covid-19, tem por finalidade', 'E', 1.2615, -0.59214, 0.01135, NULL, 'habilidade'),
  -- Questão 25 · LC · Literatura · Texto literário e contexto de produção · H16
  (2023, 25, 1, NULL, 'LC', 'Literatura', 'Texto literário e contexto de produção', 16, 140880, 'Passado muito tempo, resolvi tentar falar, porque estava sozinha me embrenhando na mesma vereda que Donana costumava entrar. Ainda recordo da palavra que escolhi: arado. Me deleitava vendo meu pai conduzindo o arado velho da fazenda carregado pelo boi, rasgando a terra para depois lançar grãos de arroz em torrões marrons e vermelhos revolvidos. Gostava do som redondo fácil e ruidoso que tinha ao ser enunciado. “Vou trabalhar no arado.” “Vou arar a terra.” “Seria bom ter um arado novo, esse arado tá troncho e velho.” O som que deixou minha boca era uma aberração, uma desordem, como se no lugar do pedaço perdido da língua tivesse um ovo quente. Era um arado torto, deformado, que penetrava a terra de tal forma a deixá-la infértil, destruída, dilacerada.

VIEIRA JR.. I. **Torto arado**. São Paulo: Todavia, 2019.

Com a perda de parte da língua na infância, a narradora tenta voltar a falar. Essa tentativa revela uma experiência que', 'B', 2.11251, 0.83411, 0.21824, NULL, 'habilidade'),
  -- Questão 26 · LC · Literatura · Texto literário e contexto de produção · H17
  (2023, 26, 1, NULL, 'LC', 'Literatura', 'Texto literário e contexto de produção', 17, 140959, '**A escravidão**

Esses meninos que aí andam jogando peteca não viram nunca um escravo… Quando crescerem, saberão que já houve no Brasil uma raça triste, votada à escravidão e ao desespero; e verão nos museus a coleção hedionda dos troncos, dos vira-mundos e dos bacalhaus; e terão notícias dos trágicos horrores de uma época maldita: filhos arrancados ao seio das mães, virgens violadas em pranto, homens assados lentamente em fornos de cal, mulheres nuas recebendo na sua mísera nudez desvalida o duplo ultraje das chicotadas e dos olhares do feitor bestial. \[…\] Mas a sua indignação nunca poderá ser tão grande como a daqueles que nasceram e cresceram em pleno horror, no meio desse horrível drama de sangue e lodo, sentindo dentro do ouvido e da alma, numa arrastada e contínua melopeia, o longo gemer da raça mártir — orquestração satânica de todos os soluços, de todas as impressões, de todos os lamentos que a tortura e a injustiça podem arrancar a gargantas humanas.

BILAC, O. Disponível em: www.escritas.org. Acesso em: 29 out. 2021

Publicado em 1902, o texto de Olavo Bilac enfatiza as mazelas da escravidão no Brasil ao', 'C', 3.54204, 2.45238, 0.11597, NULL, 'habilidade'),
  -- Questão 27 · LC · Língua Portuguesa · Gêneros textuais e funções da linguagem · H18
  (2023, 27, 1, NULL, 'LC', 'Língua Portuguesa', 'Gêneros textuais e funções da linguagem', 18, 141814, 'E assim as coisas continuaram acontecendo entre os dois, em quase sustos, um grande por acaso com cacoetes de gestos definitivos. Com o Nunca Mais se oferecendo o tempo todo, bastaria dizer foi um prazer ter te conhecido, bastaria não trocar telefones nem e-mails e enterrar a casualidade com a cal da sabedoria – nada poderia ser definitivo, os encontros duravam duas horas ou duas décadas ou duas vezes isso, mas em algum momento necessariamente seria o fim. De todos os grandes amores, De todos os pequenos. De todas as juras, das promessas, de todos os na-alegria-e-na-tristeza. De todos os não amores, os desamores, os casamentos para sempre, os rancores para sempre, de todas as paralelas que só se viabilizam na abstração da geometria, de todas as pequenas paixões e de todas as grandes paixões, de tudo que para na antessala da paixão, de todos os vínculos não experimentados, de todos.
LISBOA, A. Rahushisha. Rio de Janeiro Objetiva 2014.
O recurso que promove a progressão textual, contribuindo para a construção da ideia de que as relações amorosas têm um enredo comum, é a', 'A', 1.22374, 0.19619, 0.20612, NULL, 'habilidade'),
  -- Questão 28 · LC · Língua Portuguesa · Gêneros textuais e funções da linguagem · H19
  (2023, 28, 1, NULL, 'LC', 'Língua Portuguesa', 'Gêneros textuais e funções da linguagem', 19, 141448, 'A garganta é a gruta que guarda o som
A garganta está entre a mente e o coração
Vem coisa de cima, vem coisa de baixo e de 
[repente um nó (e o que eu quero dizer?)
Às vezes, acontece um negócio esquisito
Quando eu quero falar eu grito, quando eu quero
[gritar eu falo, o resultado
Calo.
ESTRELA D’ALVA, R. Disponível em: https://claudia.abril.com.br. Acesso em: 23 nov. 2021 (fragmento).
A função emotiva presente no poema cumpre o propósito do eu lírico de', 'C', 0.99432, -0.13224, 0.02226, NULL, 'habilidade'),
  -- Questão 29 · LC · Literatura · Texto literário e contexto de produção · H15
  (2023, 29, 1, NULL, 'LC', 'Literatura', 'Texto literário e contexto de produção', 15, 140944, 'Era um gato preto, como convinha a um cultor das boas letras, que já lera Poe traduzido por Baudelaire. Preto e gordo. E lerdo. Tão gordo e lerdo que a certa altura observei que ia perdendo inteiramente as qualidades características da raça, que são em suma o ódio de morte aos ratos. Já nem os afugentava! Os ratos de Ouro Preto são também dignos e solenes — não ria — tradicionalistas… descendentes de outros ratos que naqueles mesmos casarões presenciaram acontecimentos importantes da nossa história… No sobrado do desembargador Tomás Antônio Gonzaga, imagine o senhor uma reunião dos sonhadores inconfidentes, com os antepassados daqueles ratos a passearem pelo sótão ou mesmo pelo assoalho por entre as pernas dos homens absortos na esperança da independência nacional! E depois, os ancestres daqueles roedores que eu via agora deslizar sutilmente no meu quarto podiam ter subido pelo poste da ignomínia colonial, onde estava exposta a cabeça do Tiradentes! E quando as órbitas se descarnaram ignominiosamente, podiam até ter penetrado no recesso daquele crânio onde verdadeiramente ardera a literatura, com a simplicidade do heroísmo, a febre nacionalista…

ALPHONSUS, J. **Contos e novelas**. Rio de Janeiro: Imago; Brasília: INL, 1976.

Descrevendo seu gato, o narrador remete ao contexto e a protagonistas da Inconfidência para criar um efeito desconcertante centrado no', 'E', 1.74817, 1.91976, 0.19926, NULL, 'habilidade'),
  -- Questão 30 · LC · Literatura · Texto literário e contexto de produção · H15
  (2023, 30, 1, NULL, 'LC', 'Literatura', 'Texto literário e contexto de produção', 15, 140885, 'Enquanto estivemos entretidos com os urubus outras coisas andaram acontecendo na cidade. A Companhia baixou novas proibições, umas inteiramente bobocas, só pelo prazer de proibir (ninguém podia cuspir pra cima, nem carregar água em jacá, nem tapar o sol com peneira, como se todo mundo estivesse abusando dessas esquisitices); mas outras bem irritantes, como a de pular muro pra cortar caminho, tática que quase todo mundo que não sofria de reumatismo vinha adotando ultimamente, principalmente os meninos. E não confiando na proibição só, nem na força dos castigos, que eram rigorosos, a Companhia ainda mandou fincar cacos de garrafa nos muros. Achei isso um exagero, e comentei o assunto com mamãe. Meu pai ouviu lá do quarto e veio explicar. Disse que em épocas normais bastava uma coisa ou outra; mas agora a Companhia não podia admitir nenhuma brecha em suas ordens; se alguém desobedecesse à proibição podia se cortar nos cacos; se alguém conseguisse pular um muro quebrando era apanhado pela proibição, nhoc – e fez o gesto de quem torce o pescoço de um frango.
VEIGA, J. J. Sombras de reis barbudos. Rio de Janeiro: Civilização Brasileira, 1978.
Sob a perspectiva do menino que narra, os fatos ficcionais oferecem um esboço do momento político vigente na década de 1970, aqui representado pelo', 'A', 3.32492, 0.4163, 0.18782, NULL, 'habilidade'),
  -- Questão 31 · LC · Literatura · Texto literário e contexto de produção · H16
  (2023, 31, 1, NULL, 'LC', 'Literatura', 'Texto literário e contexto de produção', 16, 140858, '**Migalhas**

Entre a toalha branca e um bule de café

seria inapropriado dizer

eu não te amo mais.

Era necessário algo mais solene,

um jardim japonês para as perdas pensadas,

um noturno de tempestade para arrebentar de dor,

uma praia de pedras para chorar em silêncio,

uma cama alta para o incenso da despedida,

uma janela dando para o abismo.

No entanto você abaixa os olhos

e recolhe lentamente as migalhas de pão

sobre a mesa posta para dois.

MARQUES, A. M. **A vida submarina**. São Paulo: Cia. das Letras, 2021.

Nesse poema, a representação do sentimento amoroso recupera a tradição lírica, mas se ajusta à visão contemporânea ao', 'C', 2.59213, 1.19798, 0.23009, NULL, 'habilidade'),
  -- Questão 32 · LC · Artes · Produção e recepção de textos artísticos · H14
  (2023, 32, 1, NULL, 'LC', 'Artes', 'Produção e recepção de textos artísticos', 14, 141229, 'O sol começa a descer por trás da vegetação da Ilha da Restinga, na outra margem do rio Paraíba, colorindo o céu de amarelo, laranja e lilás. Então se ouvem as primeiras notas do Bolero, do compositor francês Maurice Ravel, executadas pelo saxofonista Jurandy. É assim o pôr do sol da praia do Jacaré, em Cabedelo (Grande João Pessoa). Depois do Bolero, Jurandy toca Asa branca, de Luiz Gonzaga, e Meu sublime torrão, de Genival Macedo, espécie de hino não oficial da Paraíba.
PINHEIRO, A. Sol se põe embaiado pelo Bolero de Ravel. Disponível em: http://tools.folha.com.br. Acesso em: 16 set. 20212 (adaptado).
A interpretação musical de Jurandy do Sax, codinome de José Jurandy Félix, apresenta caracterizado pela', 'A', 2.6904, 1.08302, 0.17386, NULL, 'habilidade'),
  -- Questão 33 · LC · Artes · Produção e recepção de textos artísticos · H13
  (2023, 33, 1, NULL, 'LC', 'Artes', 'Produção e recepção de textos artísticos', 13, 141239, '**Texto I**

![](/midia/enem/2023/q033/d3f9dfc2-3337-498f-8dcd-67a7f5909bbb.webp)

SEGALL, L. Eternos caminhantes. Óleo sobre tela, 138 x 184 cm. Museu Lasar Segall. IbramMinc. São Paulo, 1919.

**Texto II**

Em 1933, a obra Eternos caminhantes ingressou em uma das primeiras edições das exposições de Arte Degenerada, promovida por membros do partido nazista alemão. Nos anos seguintes, ela voltaria a ser exibida na mostra denominada Exposição da Vergonha, promovida por pequenos grupos abastados. Em 1937, essa obra foi confiscada pelo Ministério da Propaganda daquele país, na grande ação nacional-socialista contra a “Arte Degenerada”.

SCHWARTZ, J. Perseguição à Arte Moderna em tempos de amarra São Paulo: Museu Lasar Segall, 2018 (adaptado)

Quase cinquenta obras de Lasar Segall foram confiscadas pelo regime totalitário alemão na primeira metade do século XX, entre elas a obra Eternos caminhantes, considerada degenerada por', 'A', 1.72594, 1.66934, 0.27058, NULL, 'habilidade'),
  -- Questão 34 · LC · Artes · Produção e recepção de textos artísticos · H14
  (2023, 34, 1, NULL, 'LC', 'Artes', 'Produção e recepção de textos artísticos', 14, 120648, '## TEXTO 1
Logo no início de Gira, um grupo de sete bailarinas ocupa o centro da cena. Mãos cruzadas sobre a lateral esquerda do quadril, olhos fechados, troncos que pendulam sobre si mesmos em vaguíssimas órbitas, tudo nelas sugere o transe. Está estabelecido o caráter volátil do que se passará no palco dali para frente. Mas engana-se quem pensa que vai assistir a uma representação mimética dos cultos afro-brasileiros.
## TEXTO 2
![Descrição da fotografia: Um grupo de bailarinos, homens e mulheres, que preenchem todo o espaço de um palco com fundo escuro. Todos têm o dorso aparentemente nu e vestem saia de tecido leve e de cor clara. Com os braços em diferentes inclinações, os bailarinos perfazem movimentos de giro variados.](/midia/enem/2023/q034/fileoutpart11.webp)


No diálogo que estabelece com religiões afro-brasileiras, sintetizado na descrição e na imagem do espetáculo, a dança exprime uma', 'C', 1.82581, 1.45066, 0.12254, NULL, 'habilidade'),
  -- Questão 35 · LC · Educação Física · Práticas corporais e cultura corporal · H11
  (2023, 35, 1, NULL, 'LC', 'Educação Física', 'Práticas corporais e cultura corporal', 11, 141243, 'A indústria do esporte eletrônico é um mercado que está crescendo em um ritmo mais rápido do que a economia mundial. Sua popularidade cresceu muito e no Brasil não é diferente. De acordo com os dados de uma pesquisa, mais de 64% dos brasileiros que jogam videogame já ouviram falar de esporte eletrônico. No entanto, o que chama a atenção é o crescimento superior a 10% do público praticante comparado ao ano anterior, que subiu de 44,7% para 55,4%. Trata-se de um percentual expressivo, já que o Brasil está no top 3 dentre os países que têm maior número de espectadores de esporte eletrônico do mundo. Comparado ao ano anterior, em 2020, o Brasil teve um marco de crescimento de 20% na audiência. Mundo afora, a árdua dedicação de grandes gamers contribuiu para o reconhecimento do Comitê Olímpico Internacional, aliado a outras cinco federações esportivas e suas desenvolvedoras de jogos, que direcionaram um olhar mais atento ao assunto, permitindo dar o primeiro passo para concretizar, pela primeira vez na história dos jogos eletrônicos, um evento olímpico oficial.

Disponível em: https://chicoterra.com. Acesso em: 15 nov. 2021 (adaptado).

O contexto em que o esporte eletrônico é apresentado no texto demonstra o(a)', 'A', 2.00614, -0.27647, 0.09754, NULL, 'habilidade'),
  -- Questão 36 · LC · Artes · Produção e recepção de textos artísticos · H12
  (2023, 36, 1, NULL, 'LC', 'Artes', 'Produção e recepção de textos artísticos', 12, 141260, 'Marabaixo é uma expressão artistico-cultural formada nas tradições e na identificação cultural entre as comunidades negras do Amapá. O nome remonta às mortes de escravizados em navios negreiros que eram jogados na água. Em sua homenagem, hinos de lamento eram cantados mar abaixo, mar acima. Posteriormente, o Marabaixo se integrou à vivência das comunidades negras em um ciclo de danças, cantorias com tambores e festas religiosas, recebendo, em 2018, o título de Patrimônio Cultural do Brasil.

Disponível em: http://portal.iphan.gov.br. Acesso em: 15 nov. 2021 (adaptado).

A manifestação do Marabaixo se constituiu em expressão de arte e cultura, exercendo função de', 'A', 1.74835, 0.77042, 0.16206, NULL, 'habilidade'),
  -- Questão 37 · LC · Artes · Produção e recepção de textos artísticos · H12
  (2023, 37, 1, NULL, 'LC', 'Artes', 'Produção e recepção de textos artísticos', 12, 141201, 'O uso das redes sociais como forma de ampliar universos foi uma descoberta recente para o artista Wolney Fernandes, que começou a criar quando o ambiente em Goiás era mais árido em relação às artes visuais. “Hoje, ser diferente é uma potência e quem sabe o que quer com a própria arte encontra espaço”, diz. As colagens artísticas do goiano aparecem em capas de obras literárias pelo Brasil e exterior.

Disponível em: https://opopular.com.br. Acesso em: 15 nov. 2021 (adaptado).

O artista goiano Wolney Fernandes busca expor seu trabalho por meio de plataformas virtuais com o objetivo de', 'C', 1.33139, 1.23174, 0.22153, NULL, 'habilidade'),
  -- Questão 38 · LC · Artes · Produção e recepção de textos artísticos · H13
  (2023, 38, 1, NULL, 'LC', 'Artes', 'Produção e recepção de textos artísticos', 13, 141214, 'O mais antigo grupo de rap indígena do país, Brô MCs, surgiu em 2009, na aldeia Jaguapiru, em Dourados, Mato Grosso do Sul. Os integrantes conheceram o rap pelo rádio, ouvindo um programa que apresentava cantores e grupos brasileiros desse gênero musical. O Brô MCs conseguiu influenciar outros a fazerem rap e a lutarem pelas causas indígenas. Um dos nomes do movimento, Kunumi MC, é um jovem de 16 anos, da aldeia Krukutu, em São Paulo.
O adolescente enxerga o rap como uma cultura da defesa e começou a fazer rimas quando percebeu que a poesia, pela qual sempre se interessou, podia virar música.
Nas letras que cria, inspiradas tanto pelo rap quanto pelos ritmos indígenas, tenta incluir sempre assuntos aos quais acha importante dar voz, principalmente, a questão da demarcação de terras.
Disponível em: www.correiobraziliense.com.br. Acesso em: 13 nov. 2021 (adaptado).
O movimento rap dos povos originários do Brasil revela o(a)', 'A', 2.36405, 0.00914, 0.19662, NULL, 'habilidade'),
  -- Questão 39 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H4
  (2023, 39, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 4, 97007, 'A petição on-line criada por um cidadão paulista surtiu efeito: casado há três anos com seu companheiro, ele pedia a alteração da definição de “casamento” no tradicional dicionário _Michaelis_ em português. Na definição anterior, casamento aparecia como “união legítima entre homem e mulher” e “união legal entre homem e mulher, para constituir família”.

O novo verbete não traz em nenhum momento as palavras homem ou mulher — agora a definição de casamento se refere a “pessoas”.

Para o diretor de comunicação do site onde a petição foi publicada, a iniciativa mostra a “eficiência da mobilização”. “Em dois dias, mudou-se uma definição que permanecia a mesma há décadas”, afirma. E conclui: “A plataforma serve para todos os tipos de causas, para as mudanças que importam para as pessoas.”.

SENRA, R. Disponível em: www.bbc.com. Acesso em: 29 out. 2015.

A notícia trata da mudança ocorrida em um dicionário da língua portuguesa. Segundo o texto, essa mudança foi impulsionada pela', 'C', 1.9592, 0.91289, 0.16231, NULL, 'habilidade'),
  -- Questão 40 · LC · Educação Física · Práticas corporais e cultura corporal · H11
  (2023, 40, 1, NULL, 'LC', 'Educação Física', 'Práticas corporais e cultura corporal', 11, 141212, 'A neozelandesa Laurel Hubbard fez história nos Jogos Olimpicos. Apesar de ter ficado de fora da disputa por medalhas, a levantadora de peso deixou sua marca na edição de Tóquio por ser a primeira mulher abertamente transgênero a participar de uma competição olímpica. No início da carreira, na década de 1990, a neozelandesa participava de disputas na categoria masculina. Em 2001, aos 23 anos, ela se afastou da atividade. “A pressão de tentar me encaixar em um mundo que talvez não tenha sido feito para pessoas como eu se tornou um fardo muito grande para suportar.” Em 2012, Laurel começou sua transição de gênero por meio de terapias hormonais e, em 2013, declarou abertamente ser uma mulher trans. Para o Comitê Olímpico Internacional, a participação de mulheres trans nos Jogos é permitida caso o nível de testosterona, hormônio que aumenta a massa muscular, esteja abaixo de 10 nanomols por litro por pelo menos 12 meses.

Disponivel em: https://revistagalileu.globo.com Acesso em: 18 nov. 2021 (adaptado).

No texto, os limites do potencial inclusivo do esporte são dados pela', 'B', 1.8902, 0.53683, 0.20416, NULL, 'habilidade'),
  -- Questão 41 · LC · Educação Física · Práticas corporais e cultura corporal · H10
  (2023, 41, 1, NULL, 'LC', 'Educação Física', 'Práticas corporais e cultura corporal', 10, 141204, '“Ganhei 25 medalhas em mundiais, sete em Jogos Olímpicos, e sou uma sobrevivente de abuso sexual.” Foi assim que Simone Biles se apresentou ao comitê do Senado norte-americano que investiga as supostas falhas do FBI no caso Larry Nassar. Biles e outras três atletas, vítimas dos abusos do ex-médico da equipe de ginástica feminina dos EUA, exigiram que os agentes da investigação sejam processados por falta de ação prévia contra Nassar, agora preso. Biles esclareceu que culpa Larry Nassar e “todo o sistema que o permitiu e o perpetrou”, acusando a Federação de Ginástica e o Comitê Olímpico dos Estados Unidos de saberem “muito antes” que ela havia sofrido abusos. A melhor ginasta do mundo é um ícone. Nos Jogos Olímpicos de Tóquio, uma lesão psicológica a impediu de competir como previa. No entanto, ela chegou ao topo como uma líder no trabalho de acabar com o preconceito com os problemas de saúde mental. “Não quero que nenhum outro atleta olímpico sofra o horror que eu e outras centenas suportamos e continuamos suportando até hoje”, afirmou.

Disponível em https://brasil.elpais.com Acesso em 31 out 2021 (adaptado).

O fato relatado na notícia chama a atenção acerca da necessidade de reflexão sobre a relação entre o esporte e', 'B', 1.81453, -0.08926, 0.19896, NULL, 'habilidade'),
  -- Questão 42 · LC · Educação Física · Práticas corporais e cultura corporal · H10
  (2023, 42, 1, NULL, 'LC', 'Educação Física', 'Práticas corporais e cultura corporal', 10, 141802, 'O acesso às Práticas Corporais/Atividades Físicas (PC/AF) é desigual no Brasil, à semelhança de outros indicadores sociais e de saúde. Em geral, PC/AF prazerosas, diversificadas, mais afeitas ao período de lazer estão concentradas nas populações mais abastadas. As atividades físicas de deslocamento, trajetos a pé ou de bicicleta para estudar ou trabalhar, por exemplo, são mais frequentes na classe social menos favorecida. Aqui, há uma relação inversa e perversa entre variáveis socioeconômicas de acesso às PC/AF. As maiores prevalências de inatividade física foram em mulheres, pessoas com 60 anos ou mais, negros, pessoas com autoavaliação de saúde ruim ou muito ruim, com renda familiar de até quatro salários mínimos por pessoa, pessoas que desconhecem programas públicos de PC/A e residentes em áreas sem locais públicos para a prática.

KNUTH, A. G.; ANTUNES, P. C. **Saúde e Sociedade**, n. 2, 2021 (adaptado).

O fator central que impacta a realização de práticas corporais/atividades fisicas no tempo de lazer no Brasil é a', 'E', 2.59779, -0.03089, 0.21017, NULL, 'habilidade'),
  -- Questão 43 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H1
  (2023, 43, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 1, 16384, 'Mestre e companheiro, disse eu que nos íamos despedir. Mas disse mal. A morte não extingue: transforma; não aniquila; renova; não divorcia: aproxima. Um dia supuseste “morta e separada” a consorte dos teus sonhos e das tuas agonias, que te soubera “pôr um undo inteiro no recanto” do teu ninho; e, todavia, nunca ela te esteve mais presente, no íntimo de ti mesmo e na expressão do teu canto, no fundo do teu ser e na face de tuas ações. Esses catorze versos inimitáveis, em que o enlevo dos teus discípulos resume o valor de toda uma literatura, eram a aliança de ouro do teu segundo noivado, um anel de outras núpcias, para a vida nova do teu renascimento e da tua glorificação, com a sócia sem nódoa dos teus anos e de mocidade e madureza, da florescência e frutificação de tua alma. Para os eleitos do mundo das ideias a miséria está em decadência, e não na morte. A nobreza de uma nos preserva das ruínas de outra. Quando eles atravessavam essa passagem do invisível, que os conduz à região da verdade sem mescla, então é que entramos a sentir o começo do seu reino, o reino dos mortos sobre os vivos.
BARBOSA, R. O adeus da Academia a Machado de Assis. Rio de Janeiro: Agir, 1962.
Esse é um trecho do discurso de Rui Barbosa na Academia Brasileira de Letras em homenagem a Machado de Assis por ocasião de sua morte. Uma das características desse discurso de homenagem é a presença de', 'A', 1.35809, 0.9065, 0.15984, NULL, 'habilidade'),
  -- Questão 44 · LC · Língua Portuguesa · Texto argumentativo e intencionalidade · H22
  (2023, 44, 1, NULL, 'LC', 'Língua Portuguesa', 'Texto argumentativo e intencionalidade', 22, 40390, '![Descrição da campanha publicitária: Foto de uma mulher, com semblante satisfeito, amamentando seu bebê. Sob o título Por que é tão importante amamentar?, o seguinte texto: “O bebê recebe os anticorpos da mãe para proteção contra diversas doenças, como diarreia e infecções, principalmente respiratórias. Diminui o risco de asma, diabetes e obesidade em crianças. É um ótimo exercício para o desenvolvimento da face do bebê e para o crescimento de dentes fortes e bonitos. Desenvolve a fala e uma boa respiração”.](/midia/enem/2023/q044/fileoutpart9.webp)


Essa campanha publicitária do Ministério da Saúde visa', 'A', 2.71986, -1.03297, 0.01557, NULL, 'habilidade'),
  -- Questão 45 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H3
  (2023, 45, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 3, 140920, 'Carta aberta à população brasileira
Prezados Cidadãos e Cidadãs, O envelhecimento populacional é um fenômeno mundial. Infelizmente, nosso país ainda não está preparado para atender às demandas dessa população.
Este é o retrato da saúde pública no Brasil, que, apesar dos indiscutíveis avanços, apresenta um cenário de deficiências e falta de integração em todos os níveis de atenção à saúde: primária (atendimento deficiente nas unidades de saúde da atenção básica), secundária (carência de centros de referência com atendimento por especialistas) e terciária (atendimento hospitalar com abordagem ao idoso centrada na doença), ou seja, não há, na prática, uma rede de atenção à saúde do idoso.
Diante desse cenário, a Sociedade Brasileira de Geriatria e Gerontologia (SBGG) vem a público manifestar suas preocupações com o presente e o futuro dos idosos no Brasil. É preciso garantir a saúde como direito universal.
Esperamos que tanto nossos atuais quanto os futuros governantes e legisladores reflitam sobre a necessidade de investir na saúde e na qualidade de vida associada ao envelhecimento.
Dignidade à saúde do idoso!
Rio de Janeiro, 15 de setembro de 2014.
Disponível em: www.sbgg.org.br. Acesso em: 20 out. 2021 (adaptado).
O objetivo desse texto é', 'E', 1.41999, 0.67926, 0.21271, NULL, 'habilidade'),
  -- Questão 46 · CH · Geografia · Espaço agrário, indústria e economia · H6
  (2023, 46, 1, NULL, 'CH', 'Geografia', 'Espaço agrário, indústria e economia', 6, 140612, '![](/midia/enem/2023/q046/4eac436b-15be-438c-8219-f2043ab21946.webp)

Fotografia da avó bordada
SCARELI. G. A máquina de costura e os fios da memória Revista Brasileira de Pesquisa (Auto) Biográfica, n. 18 maio-ago, 2021
A definição de Sertão descrita no bordado associa esse recorte espacial a', 'C', 1.82461, 0.19307, 0.25114, NULL, 'palavras-chave'),
  -- Questão 47 · CH · História · Brasil Império · H9
  (2023, 47, 1, NULL, 'CH', 'História', 'Brasil Império', 9, 125687, 'Felizes tempos eram esses! As moças iam à missa de madrugada. De dia ninguém as via e se alguma, em dia de festa, queria passear com a avó ou a tia, havia de ir de cadeirinhas. Bem razão têm os nossos velhos de chorar por esses tempos, em que as filhas não sabiam escrever, e por isso não mandavam nem recebiam bilhetinhos.
 
Novo correio de Modas, 1853, apud DONEGÁ, A. L.
Publicar ficção em meado do século XIX,: um estudo de revistas femininas editadas pelos irmãos Laemmert. Campinas, unicamp, 2013 (adaptado)
Na perspectiva do autor,  as tradições e os costumes sociofamiliares sofreram alterações no século XIX, decorrentes de quais fatores?', 'D', 2.40144, 0.606, 0.21265, NULL, 'palavras-chave'),
  -- Questão 48 · CH · Geografia · Espaço agrário, indústria e economia · H17
  (2023, 48, 1, NULL, 'CH', 'Geografia', 'Espaço agrário, indústria e economia', 17, 140453, 'No Cerrado, o conhecimento local está sendo cada vez mais subordinado à lógica do agronegócio. De um lado, o capital impõe os conhecimentos biotecnológicos, como mecanismo de universalização de práticas agrícolas e de novas tecnologias, e de outro, o modelo capitalista subordina homens e mulheres à lógica do mercado. Assim, as águas, as sementes, os minerais, as terras (bens comuns) tornam-se propriedade privada. Além do mais, há outros fatores negativos, como a mecanização pesada, a “pragatização” dos seres humanos e não humanos, a violência simbólica, a superexploração, as chuvas de veneno e a violência contra a pessoa.
CALAÇA, M.; SILVA, E. B.; JESUS, J. N. Territorialização do agronegócio e subordinação
do campesinato no Cerrado, Élisée, Rev. Geo. ÚEG, n. 1, jan.-jun. 2021 (adaptado).
Os elementos descritos no texto, a respeito da territorialização da produção, demonstram que há um:', 'A', 3.06915, 0.94872, 0.17725, NULL, 'palavras-chave'),
  -- Questão 49 · CH · Geografia · Espaço urbano e população · H8
  (2023, 49, 1, NULL, 'CH', 'Geografia', 'Espaço urbano e população', 8, 140581, 'TEXTO I
Com uma população de 25 milhões de habitantes (cerca de 60% de minorias muçulmanas, principalmente da etnia Uigur), Xinjiang é uma região estratégica para a China. Faz fronteira com oito países, é uma artéria crucial do megaprojeto de infraestrutura chinês Cinturão e Rota e tem as maiores reservas nacionais de carvão e gás natural.
(NINIO, M. Disponível em: https: oglobo.globo.com. Acesso em: 5 out. 2021 adaptado)
TEXTO II
Dentre as províncias da Região Oeste, Xinjiang se destaca ao receber mais de 1,7 milhão de migrantes entre 2000 e 2010. O principal motivo desse fluxo migratório é que o governo fornece subsídios à população visando aumentar a proporção de chineses da etnia Han em relação à população local de etnias turca e muçulmana.
ALVES. F.: TOYOSHIMA. S. Disparidade socioeconômica e fluxo migratório chinês: interpretação de eventos contemporâneos segundo os clássicos do desenvolvimento. Revista de Economia Contemporânea. n 1. jan. abr. 2017 (adaptado)
A política demográfica para a província mencionada nos textos é parte da seguinte ação estratégica do governo chinês:', 'E', 2.88883, 0.67105, 0.18912, NULL, 'palavras-chave'),
  -- Questão 50 · CH · História · Povos indígenas, africanos e diversidade cultural · H5
  (2023, 50, 1, NULL, 'CH', 'História', 'Povos indígenas, africanos e diversidade cultural', 5, 141106, 'Superar a história da escravidão como principal marca da trajetória do negro no país tem sido uma tônica daqueles que se dedicam a pesquisar as heranças de origem afro à cultura brasileira. A esse esforço de reconstrução da própria história do país, alia-se agora a criação da plataforma digital Ancestralidades. “A história do negro no Brasil vai continuar sendo contada, e cada passo que a gente dá para trás é um passo que a gente avança”, diz Márcio Black, idealizador da plataforma, sobre o estudo de figuras ainda encobertas pela perspectiva histórica imposta pelos colonizadores da América.
FIORATI, G. Projeto joga luz sobre negros e revê perspectiva histórica Disponivel em: www1.folha.uol.com.br. Acesso em: 10 nov. 2021 (adaptado)
Em relação ao conhecimento sobre a formação cultural brasileira, iniciativas como a descrita no texto favorecem o(a)', 'E', 3.29734, 1.19128, 0.15604, NULL, 'palavras-chave'),
  -- Questão 51 · CH · História · Idade Moderna e Contemporânea · H1
  (2023, 51, 1, NULL, 'CH', 'História', 'Idade Moderna e Contemporânea', 1, 63635, 'Escrito durante a Primeira Guerra Mundial, o seguinte trecho faz parte da carta enviada pelo secretário do exterior britânico, Sir Arthur James Balfour, ao banqueiro Lord Rotschild, presidente da Liga Sionista, em 2 de novembro de 1917, a carta ficou conhecida como Declaração Balfour:
“O governo de Sua Majestade vê com aprovação o estabelecimento na Palestina de um lar nacional para o povo judeu, e fará todos os esforços para facilitar tal objetivo. Nada será feito que possa prejudicar os direitos civis e religiosos das comunidades não judaicas na Palestina.”
GATTAZ, A. A Guerra da Palestina. São Paulo: Usina do Livro, 2002 (adaptado).
A análise do resultado do processo em questão revela que o governo inglês foi incapaz de garantir seu objetivo de', 'C', 0.71667, 1.29861, 0.03594, NULL, 'palavras-chave'),
  -- Questão 52 · CH · Filosofia · Ética e política · H23
  (2023, 52, 1, NULL, 'CH', 'Filosofia', 'Ética e política', 23, 140194, 'TEXTO I
Como presença consciente no mundo não posso escapar à responsabilidade ética no meu mover-me no mundo. Se sou puro produto da determinação genética ou cultural ou de classe, sou irresponsável pelo que faço no meu mover-me no mundo e, se careço de responsabilidade, não posso falar em ética.
FREIRE, P. Pedagogia da autonomia: saberes necessários à prática educativa. São Paulo: Paz e Terra, 1996
ТЕХТО II
Paulo Freire construiu uma pedagogia da esperança. Na sua concepção, a história não é algo pronto e acabado. As estruturas de opressão e as desigualdades, apesar de serem naturalizadas, são sócio e historicamente construídas. Daí a importância de os educandos tomarem consciência da sua realidade para, assim, transformá-la.
DEMARCHI, J. L. Paulo Freire. Disponivel em: https://diplomatique.org.br. Acesso em: 6 out. 2021 (adaptado).
Com base no conceito de ética pedagógica presente nos textos, os educandos tornam-se responsáveis pela', 'A', 1.5807, 1.18538, 0.13863, NULL, 'palavras-chave'),
  -- Questão 53 · CH · Geografia · Geografia física e questões ambientais · H26
  (2023, 53, 1, NULL, 'CH', 'Geografia', 'Geografia física e questões ambientais', 26, 141131, 'A cordilheira do Himalaia tem mais de 50 milhões de anos., sendo classificada como a maior cordilheira do planeta. Originário da língua sânscrito, comum na região, seu nome quer dizer “morada da neve”. É possível encontrar nessa cordilheira as quinze maiores montanhas do mundo. Ao todo, existem mais de cem picos, que contam com altitudes bem maiores que 7 000 m. O Everest, considerado o ponto mais alto da Terra, tem nada menos que 8 848 m de altitude, e continua crescendo, aproximadamente, 0,8 mm a cada ano.

Disponível em: https://meioambiente.culturamix.com. Acesso em: 12 nov. 2021 (adaptado).

Qual dinâmica natural é responsável pelo fenômeno apresentado?', 'B', 2.78931, 0.82081, 0.25733, NULL, 'palavras-chave'),
  -- Questão 54 · CH · Filosofia · Filosofia moderna e contemporânea · H1
  (2023, 54, 1, NULL, 'CH', 'Filosofia', 'Filosofia moderna e contemporânea', 1, 141136, 'Eu poderia concluir que a raiva é um pensamento, que estar com raiva é pensar que alguém é detestável, e que esse pensamento, como todos os outros — assim como Descartes o mostrou —, não poderia residir em nenhum fragmento de matéria. A raiva seria, portanto, espírito. Porém, quando me volto para minha própria experiência da raiva, devo confessar que ela não estava fora do meu corpo, mas inexplicavelmente nele.
MERLEAU-PONTY, M. Quinta conversa: o homem visto de fora. São Paulo: Martins Fontes, 1948 (adaptado).
No que se refere ao problema do corpo, a filosofia cartesiana apresenta-se como contraponto ao entendimento expresso no texto por', 'A', 1.22125, 2.63782, 0.30445, NULL, 'palavras-chave'),
  -- Questão 55 · CH · Sociologia · Trabalho e sociedade · H21
  (2023, 55, 1, NULL, 'CH', 'Sociologia', 'Trabalho e sociedade', 21, 48754, 'A diversão é o prolongamento do trabalho sob o capitalismo tardio. Ela é procurada por quem quer escapar ao processo de trabalho mecanizado para se pôr de novo em condições de enfrentá-lo. Mas, ao mesmo tempo, a mecanização atingiu um tal poderio sobre a pessoa em seu lazer e sobre a sua felicidade, ela determina tão profundamente a fabricação das mercadorias destinadas à diversão que essa pessoa não pode mais perceber outra coisa senão as cópias que reproduzem o próprio processo de trabalho…
ADORNO, T; HORKHEIMER, M. Dialética do esclarecimento. Rio de Janeiro: Zahar 1997.
No texto, o tempo livre é concebido como', 'A', 2.43245, 0.67281, 0.278, NULL, 'palavras-chave'),
  -- Questão 56 · CH · Filosofia · Ética e política · H24
  (2023, 56, 1, NULL, 'CH', 'Filosofia', 'Ética e política', 24, 141388, '![Descrição da charge: A charge, da artista Laerte, apresenta três quadrinhos de uma mulher sentada no chão segurando uma lâmpada mágica do Gênio. No primeiro quadrinho, a mulher pede para a lâmpada: “Eu queria poder.”. No segundo quadrinho, a lâmpada questiona: “Força? Visão de raio X? Telecinese? Telepatia?”. No terceiro quadrinho, a mulher responde: “Poder político.”.](/midia/enem/2023/q056/fileoutpart22.webp)


A charge ilustra um anseio presente na sociedade contemporânea, que se caracteriza pela', 'C', 1.83018, 0.5613, 0.10742, NULL, 'palavras-chave'),
  -- Questão 57 · CH · Sociologia · Cidadania, Estado e direitos · H23
  (2023, 57, 1, NULL, 'CH', 'Sociologia', 'Cidadania, Estado e direitos', 23, 125719, 'Quem se mete pelo caminho do pedido de perdão deve estar pronto a escutar uma palavra de recusa. Entrar na atmosfera do perdão é aceitar medir-se com a possibilidade sempre aberta do imperdoável. Perdão pedido não é perdão a que se tem direito [devido]. É com o preço destas reservas que a grandeza do perdão se manifesta.
RICOEUR, P. O perdão pode curar. Disponível em: www.lusosofia.net. Acesso em: 14 out 2019.
A reflexão sobre o perdão apresentada no texto encontra fundamento na(s)', 'E', 2.53325, 0.6643, 0.17011, NULL, 'habilidade'),
  -- Questão 58 · CH · Geografia · Espaço urbano e população · H2
  (2023, 58, 1, NULL, 'CH', 'Geografia', 'Espaço urbano e população', 2, 140376, 'A Cavalgada de Sant’Ana é uma expressão da devoção dos vaqueiros à padroeira de Caicó (RN). Nas décadas de 1950 a 1970, esse evento, então denominado Cavalaria, era celebrado pelas pessoas que residiam na zona rural do município de Caicó. Essas pessoas usavam os animais (jegues, mulas e cavalos) como único meio de transporte, sobretudo para se dirigirem à cidade nos dias de feiras, trazendo seus produtos para comercializarem. Estando em Caicó no período da Festa de Sant’Ana, esses agricultores se organizavam em cavalgada até o pátio da Catedral de Sant’Ana para louvar a santa e receber bênção para seus animais. Por volta da década de 1970, com a chegada do automóvel à zona rural do município, essa expressão cultural foi extinta. O meio de transporte utilizando os animais passou a ser substituído por carros, sobretudo caminhonetes e caminhões, que transportavam os camponeses para a cidade em dias de feiras e festas. Desde 2002, um grupo de caicoenses retomou essa expressão cultural e, em conjunto com a associação dos vaqueiros, realiza no primeiro domingo da Festa a Cavalgada de Sant’Ana. O evento, além de contar com a participação dos cavaleiros que residem nas zonas rurais, atrai também pessoas que residem em Caicó, cidades vizinhas e amantes das vaquejadas.

FESTA DE SANT’ANA. Disponivel em: http://portal.iphan.gov.br Acesso em: 12 out. 2021 (adaptado).

As mudanças culturais mencionadas no texto caracterizam-se pela presenca de', 'A', 2.8641, 0.24521, 0.19053, NULL, 'palavras-chave'),
  -- Questão 59 · CH · História · Brasil Colônia · H3
  (2023, 59, 1, NULL, 'CH', 'História', 'Brasil Colônia', 3, 48747, 'Do século XVI em diante, pelo menos nas classes mais altas, o garfo passou a ser usado como utensílio para comer, chegando através da Itália primeiramente à França e, em seguida, à Inglaterra e à Alemanha, depois de ter servido, durante algum tempo, apenas para retirar alimentos sólidos da travessa. Henrique III introduziu-o na França, trazendo-o provavelmente de Veneza. Seus cortesãos não foram pouco ridicularizados por essa maneira “afetada” de comer e, no princípio, não eram muito hábeis no uso do utensílio: pelo menos se dizia que metade da comida cala do garfo no caminho do prato à boca. Em data tão recente como o século XVII, o garfo era ainda basicamente artigo de luxo, geralmente feito de prata ou ouro.

ELIAS. N. **O processo civilizador**: uma história dos costumes. Rio de Janeiro: Zahar, 1994.

O processo social relatado indica a formação de uma etiqueta que tem como principio a', 'A', 1.70103, 0.11476, 0.11185, NULL, 'palavras-chave'),
  -- Questão 60 · CH · Sociologia · Cidadania, Estado e direitos · H22
  (2023, 60, 1, NULL, 'CH', 'Sociologia', 'Cidadania, Estado e direitos', 22, 141049, 'Negar o pedido por dinheiro indispensável para necessidades pessoais ou comprar bens usando o nome da pessoa sem o consentimento dela. Ameaçar o corte de recursos dependendo de atitudes pessoais, esconder documentos ou trocar senhas do banco sem avisar. Ou, ainda, proibir a pessoa de trabalhar ou destruir seus pertences. As histórias são comuns, mas às vezes não são reconhecidas como abuso. Mas é uma das cinco formas de conduta contra a mulher previstas na Lei Maria da Penha.

LEWGOY. J. **Conduta quase invisível destrói a vida de mulheres**. Disponível em: https://valorinveste.globo.com. Acesso em: 23 out. 2021 (adaptado).

O texto apresenta tipos de conduta sujeitos a punição, conforme previsto na Lei Maria da Penha, porque consistem em formas de', 'D', 1.40431, 0.08591, 0.21032, NULL, 'palavras-chave'),
  -- Questão 61 · CH · Geografia · Espaço agrário, indústria e economia · H16
  (2023, 61, 1, NULL, 'CH', 'Geografia', 'Espaço agrário, indústria e economia', 16, 140440, 'Por trás da “mágica” do Google Assistant de sua capacidade de interpretar 26 idiomas está uma enorme equipe de linguistas distribuídos globalmente, trabalhando como subcontratados, que devem rotular tediosamente os dados de treinamento para que funcione. Eles ganham baixos salários e são rotineiramente forçados a trabalhar horas extras não remuneradas. A inteligência artificial não funciona como um pozinho mágico. Ela funciona por meio de trabalhadores que treinam algoritmos incansavelmente até que eles automatizem seus próprios trabalhos.

**A Inteligência Artificial (IA) da economia freelancer está vindo atrás de você**. Disponível em: https://mittechreview.com.br. Acesso em: 6 out. 2021 (adaptado).

O texto critica a mudança tecnológica em razão da seguinte consequência:', 'E', 2.59177, -0.2033, 0.17587, NULL, 'palavras-chave'),
  -- Questão 62 · CH · Geografia · Geografia física e questões ambientais · H7
  (2023, 62, 1, NULL, 'CH', 'Geografia', 'Geografia física e questões ambientais', 7, 141118, 'Enormes alto-falantes sul-coreanos instalados na fronteira com o Norte costumavam transmitir desde canções em estilo K-pop (como é chamado o pop sul-coreano) até boletins climáticos e noticiário crítico ao vizinho comunista. O Norte costuma praticar atividade semelhante, transmitindo por seus alto-falantes discursos críticos a Seul e aliados. Durante os anos 1980, o governo sul-coreano construiu um mastro de 97 metros de altura para hastear sua bandeira no povoado de Daesong-dong, na fronteira com o Norte. O Norte respondeu com a construção de um mastro ainda mais alto (160 m) na cidade fronteiriça de Gijung-dong. “Essas demonstrações são uma válvula de escape competitiva e importante entre os dois lados, fora de um possível conflito militar”, diz o analista Ankit Panda.

TAN, Y. **Disputa de mastros e alto-falantes com K-pop:** as pequenas picuinhas do conflito entre as Coreias. Disponível em: www.bbc.com. Acesso em: 7 nov. 2021 (adaptado).

Os atos de competição citados têm suas origens históricas vinculadas a um contexto de', 'C', 2.58516, 0.39346, 0.17772, NULL, 'palavras-chave'),
  -- Questão 63 · CH · Geografia · Espaço agrário, indústria e economia · H11
  (2023, 63, 1, NULL, 'CH', 'Geografia', 'Espaço agrário, indústria e economia', 11, 141363, 'Seda, madeiras aromáticas e têxteis, obras de arte, lã, cristais e muitas, muitas peças de porcelana chegaram ao Brasil ao longo dos séculos XVII e XVIII. A opulência proporcionada pelo ouro fez com que esses itens fossem ainda mais presentes em cidades mineiras como Ouro Preto, Mariana e Sabará. Esses objetos inspiraram a criação das chinesices, termo que designa um tipo de arte que evoca motivos chineses, presentes em várias igrejas barrocas de Minas Gerais. No Brasil, é bem provável que a inspiração para as pinturas nas igrejas barrocas com pássaros, elefantes, tigres, mandarins e pagodes tenha sido tirada de gravuras, tecidos, móveis e, principalmente, das porcelanas chinesas que circulavam livremente em uma sociedade enriquecida pelo comércio do ouro e pedras preciosas.

MARIUZZO, P. **Estudos interdisciplinares ampliam conhecimento sobre chinesice no barroco mineiro**. Disponível em: http://cienciaecultura.bvs.br. Acesso em: 23 nov. 2021 (adaptado).

O desenvolvimento do processo artístico descrito no texto foi possível pelo(a)', 'B', 3.81637, 0.70936, 0.15459, NULL, 'palavras-chave'),
  -- Questão 64 · CH · História · Povos indígenas, africanos e diversidade cultural · H27
  (2023, 64, 1, NULL, 'CH', 'História', 'Povos indígenas, africanos e diversidade cultural', 27, 141113, '**Txai Suruí, liderança da Juventude Indígena, profere seu discurso na abertura da COP-26**

“O clima está esquentando, os animais estão desaparecendo, os rios estão morrendo e nossas plantações não florescem como no passado. A Terra está falando: ela nos diz que não temos mais tempo.”

VICK, M. **Quais são as conquistas do movimento indígena na COP-26**. Disponível em: www.nexojornal.com.br. Acesso em: 10 nov. 2021 (adaptado).

O discurso da líder indígena explicita um problema global relacionado ao(à)', 'D', 1.20452, 0.31781, 0.22687, NULL, 'palavras-chave'),
  -- Questão 65 · CH · Sociologia · Cultura, identidade e movimentos sociais · H13
  (2023, 65, 1, NULL, 'CH', 'Sociologia', 'Cultura, identidade e movimentos sociais', 13, 141104, '![Descrição da fotografia: Museu de Arte de São Paulo (Masp) com imponente fachada de linhas retas no estilo arquitetônico modernista; em frente ao museu, há pessoas caminhando na calçada.](/midia/enem/2023/q065/fileoutpart18.webp)


Nas reportagens publicadas sobre a inauguração do Museu de Arte de São Paulo, em 1947, quando ele ainda ocupava um edifício na rua Sete de Abril, Lina Bo Bardi não foi mencionada nenhuma vez. A arquiteta era responsável pelo projeto do museu que mudaria para sempre a posição de São Paulo no circuito mundial das artes. Mas não houve nenhum registro disso. O louvor se concentrou em seu marido e parceiro profissional, o respeitado crítico de arte Pietro Maria Bardi. Passados 75 anos, a mulher então ignorada recebeu um Leão de Ouro póstumo, a maior homenagem da Bienal de Arquitetura de Veneza, e tem agora sua história contada em duas biografias de peso, que procuram destrinchar uma carreira marcada pela ousadia e pela contradição.
As transformações pelas quais passaram as sociedades ocidentais, e que possibilitaram o reconhecimento recente do trabalho da arquiteta mencionada no texto, foram resultado das mobilizações sociais pela', 'A', 3.50089, 0.56073, 0.15911, NULL, 'palavras-chave'),
  -- Questão 66 · CH · Geografia · Espaço urbano e população · H15
  (2023, 66, 1, NULL, 'CH', 'Geografia', 'Espaço urbano e população', 15, 140166, '**ТЕХТО I**

Como é horrível ver um filho comer e perguntar: “Tem mais?” Esta palavra “tem mais” fica oscilando dentro do cérebro de uma mãe que olha as panela e não tem mais.

JESUS, C. M. Quarto de despejo: diário de uma favelada. São Paulo: Ática. 2014.

**ТЕХТО ІІ**

A experiência de ver os filhos com fome na década de 1950, descrita por Carolina, é vivida no Brasil de 2021 por uma moradora de Petrolândia, em Pernambuco. “Eu trabalhava de ajudante de cabeleireira, mas a moça que tinha o salão fechou. Eu vinha me sustentando com o auxílio que tinha, mas agora eu não fui contemplada. Às vezes as pessoas me ajudam com alimentos para os meus filhos. De vez em quando, eu acho algum bico para fazer, mas é muito raro. Tem dias que não tenho nem o leite da minha bebê.”

CARRANÇA, T. “Até o feijão nos esqueceu”: o livro de 1960 que poderia ter sido escritonas favelas de 2021.

Disponível em: www.bbc.com. Acesso em: 6 out. 2021 (adaptado).

Considerando a realidade brasileira, os textos se aproximam ao apresentarem uma reflexão sobre o(a)', 'A', 2.42214, -0.62019, 0.09595, NULL, 'palavras-chave'),
  -- Questão 67 · CH · História · Brasil Colônia · H30
  (2023, 67, 1, NULL, 'CH', 'História', 'Brasil Colônia', 30, 140499, 'No sul da Bahia, desde o século XVIII, tem-se registros de um tipo de sistema agroflorestal. Até hoje, esse sistema é característica marcante da paisagem da região, conhecido como cabruca, que consiste no cultivo do cacau à sombra do dossel da floresta nativa. Esse sistema de cultivo do cacau (graças à tolerância da espécie à sombra) é considerado amigável para a vida silvestre, pois apresenta superioridade em termos de conservação da biodiversidade quando comparado com outras plantações tropicais (monoculturas de dendê, seringa ou café), agricultura ou pastagens.
SOLLBERG, I.; SCHIAVETTI, A. MORAES M. E. B. Manejo agrícola no Refúgio de Vida Silvestre de Una: agroflorestas como uma perspectiva de conservação. Revista Árvore. n. 2, 2014 (adaptado)
A prática produtiva apresentada é um exemplo de', 'B', 1.53812, 0.12887, 0.18969, NULL, 'palavras-chave'),
  -- Questão 68 · CH · Geografia · Geografia física e questões ambientais · H26
  (2023, 68, 1, NULL, 'CH', 'Geografia', 'Geografia física e questões ambientais', 26, 118063, 'O masseiro, a mulher, e quatro filhos, dormindo numa tapera de quatro paredes de caixão, coberta de zinco. A água do mangue, na maré cheia, ia dentro de casa. Os maruins de noite encalombavam o corpo dos meninos. O mangue tinha ocasião que fedia, e os urubus faziam ponto por ali atrás dos petiscos. Perto da rua lavavam couro de boi, pele de bode para o curtume de um espanhol. Morria peixe envenenado e quando a maré secava os urubus enchiam o papo, ciscavam a lama, passeando banzeiros pelas biqueiras dos mocambos no Recife.
RÊGO. J. L. O moleque Ricardo. Rio de Janeiro. J. Olympio, 1966 (adaptado).
A aglomeração urbana representada no texto resulta em', 'C', 2.59313, 0.08088, 0.14645, NULL, 'palavras-chave'),
  -- Questão 69 · CH · História · Idade Moderna e Contemporânea · H12
  (2023, 69, 1, NULL, 'CH', 'História', 'Idade Moderna e Contemporânea', 12, 140674, 'Elas foram as pioneiras dos direitos das mulheres no Afeganistão. Defensoras ferrenhas da lei, buscaram justiça para os mais marginalizados. Mas, agora, mais de 220 juízas afegãs estão escondidas por medo de retaliação sob o regime do Talibã. Uma delas condenou centenas de homens por violência contra as mulheres, incluindo estupro, assassinato e tortura. Mas poucos dias depois que o Talibã assumiu o controle de sua cidade e milhares de criminosos condenados foram libertados da prisão, as ameaças de morte começaram. O país sempre foi considerado um dos lugares mais difíceis e perigosos do mundo para as mulheres. De acordo com estudos de organizações não governamentais, cerca de 87% das mulheres e meninas serão vítimas de abuso durante a vida.

Disponível em: https://g1.globo.com. Acesso em: 12 out. 2021 (adaptado).

O texto evidencia situação representativa de', 'D', 1.18697, 0.2661, 0.22138, NULL, 'habilidade'),
  -- Questão 70 · CH · Sociologia · Tecnologia, mídia e sociedade · H15
  (2023, 70, 1, NULL, 'CH', 'Sociologia', 'Tecnologia, mídia e sociedade', 15, 95744, 'No cemitério, a sociedade religiosa encarregada do funeral, aterrorizada, apressou a cerimônia de tal forma que a mãe de Herzog perdeu o momento em que o caixão do filho começou a ser coberto pela terra. Quatro jornalistas que estavam presos no DOI chegaram para assistir ao sepultamento. Um se afastara, chorando. Dizia: Eles matam, eles matam! Não pergunte nada. Não podemos dizer nada. Eles matam mesmo. Falava-se baixo. Ouviram-se dois curtos discursos. O primeiro, da atriz Ruth Escobar: Até quando vamos suportar tanta violência? Até quando vamos continuar enterrando nossos mortos em silêncio? No segundo, Audálio Dantas recitou o Navio negreiro, de Castro Alves: _Senhor Deus dos desgraçados / Dizei-me Vós, Senhor Deus / Se é mentira, se é verdade, / Tanto horror perante os céus._

GASPARI, E. A ditadura encurralada. São Paulo: Cia. das Letras, 2004.

O acontecimento descrito no texto, ocorrido em meados dos anos 1970, atesta a seguinte característica do regime político-institucional vigente:', 'C', 2.88236, 0.7685, 0.1722, NULL, 'palavras-chave'),
  -- Questão 71 · CH · Geografia · Espaço agrário, indústria e economia · H19
  (2023, 71, 1, NULL, 'CH', 'Geografia', 'Espaço agrário, indústria e economia', 19, 140819, 'Alternativas logísticas estão servindo de instrumentos que ativam os mercados especuladores de terras nas diferentes regiões da Amazônia e constituem em indicadores utilizados por diferentes atores para defender ou denunciar o avanço da cultura da soja na região e, com ela, a retomada do desmatamento. É evidente que o crescimento do desmatamento tem a ver também com a expansão da soja, porém atribuir a ela o fator principal parece não totalmente correto. Parto da compreensão central de que a lógica que gera o desmatamento está articulada pelo tripé grileiros, madeireiros e pecuaristas.

OLIVEIRA, A. U. A Amazônia e a nova geografia da produção da soja. **Terra Livre**, n. 26, jan.-jun. 2006 (adaptado).

Na visão do autor, o problema central da situação descrita é desencadeado pela', 'A', 0.93259, 1.90011, 0.09391, NULL, 'palavras-chave'),
  -- Questão 72 · CH · Geografia · Espaço urbano e população · H20
  (2023, 72, 1, NULL, 'CH', 'Geografia', 'Espaço urbano e população', 20, 141046, '**TEXTO I**

Por hora, apenas os mais abastados poderão sonhar em viajar ao espaço, seja por um foguete ou por um avião híbrido, mas toda a população global poderá sentir os efeitos dessas viagens e avanços tecnológicos. Para uma aventura dessas, as empresas tiveram que criar novas tecnologias, materiais e softwares, o que podem, em algum momento, voltar para a sociedade. A câmera fotográfica, hoje comum no mundo, antes foi uma invenção para ser usada em telescópios e o titânio, usado até na medicina, foi desenvolvido para a construção de foguetes.

ORLANDO, G. **Corrida espacial dos bilionários pode trazer vantagens para todos**. Disponível em: https://noticias.r7.com/. Acesso em: 5 nov. 2021 (adaptado).

**TEXTO II**

![](/midia/enem/2023/q072/19b09a90-8898-4d03-b11a-eedae69b1e1d.webp)

CAZO. Disponível em: www.humorpolitico.com.br. Acesso em: 5 nov. 2021.

Os textos apresentam perspectivas da nova corrida espacial que revelam, respectivamente:', 'B', 1.10013, 0.36112, 0.3516, NULL, 'palavras-chave'),
  -- Questão 73 · CH · Geografia · Geografia física e questões ambientais · H29
  (2023, 73, 1, NULL, 'CH', 'Geografia', 'Geografia física e questões ambientais', 29, 140657, 'Os séculos XV e XVI, quando se vão desmoronando as estruturas socioeconômicas da Idade Média perante os novos imperativos da Época moderna, constituem um momento-chave na história florestal de toda a Europa Ocidental. Abre-se, genericamente, um longo período de “crise florestal”, que se manifesta com acuidade nos países onde mais se desenvolvem as atividades industriais e comerciais. As necessidades em produtos lenhosos aumentam drasticamente com o crescimento do consumo nos mercados urbanos e nas regiões onde progridem a metalurgia e a construção naval, além da sua utilização na vida quotidiana de toda a população.

DEVY-VARETA, N. Para uma geografia histórica da floresta portuguesa. **Revista da Faculdade de Letras – Geografia,** n. 1, 1986 (adaptado).

Qual acontecimento do período contribuiu diretamente para o agravamento da situação descrita?', 'A', 1.46885, 0.7104, 0.193, NULL, 'palavras-chave'),
  -- Questão 74 · CH · História · Povos indígenas, africanos e diversidade cultural · H9
  (2023, 74, 1, NULL, 'CH', 'História', 'Povos indígenas, africanos e diversidade cultural', 9, 140214, 'Tahuantinsuyu — nome do Império Inca em quéchua — era dividido em quatro partes ou suyus: Chinchaysuyu (noroeste do Peru e Equador), Antisuyu (parte amazônica do império), Collasuyu (atual Bolívia) e Condesuyu (costa do Oceano Pacífico) e tinha Cuzco, no atual Peru, como sua capital imperial. Oficialmente, todas as etnias dominadas pelos incas deveriam adotar a língua quéchua, adorar o Sapa Inca e o Sol e pagar taxas em forma de horas de trabalhos periódicos. No entanto, pode-se dizer que o Império Inca era como um mosaico cultural em que vários e diferentes grupos étnicos adoravam o Sapa Inca e o Sol mas, simultaneamente, continuavam a adorar seus deuses locais e também a falar em suas línguas nativas.

MARTINS, C. **Os incas e os tahuantinsuyu**: apresentação. Disponível em: http://antigo.anphlac.org. Acesso em: 6 out. 2021 (adaptado).

Ao comparar, no texto, a vertente da dominação territorial com os aspectos culturais, os incas tinham uma postura', 'D', 1.22847, 0.57309, 0.22441, NULL, 'palavras-chave'),
  -- Questão 75 · CH · Geografia · Geopolítica e cartografia · H10
  (2023, 75, 1, NULL, 'CH', 'Geografia', 'Geopolítica e cartografia', 10, 141383, 'A torcida do Fluminense inicia um movimento para mudar a letra de uma das músicas mais populares das arquibancadas tricolores. Grupos pedem a remoção do termo “mulambo imundo”, em uma provocação direta ao Flamengo. Mulambo é um termo que surgiu em Angola, na época da escravatura, e eles eram chamados de mulambos pelos senhores de engenho, os patrões das fazendas.

Disponível em: https://oglobo.globo.com. Acesso em: 23 nov. 2021.

Qual mudança no comportamento social a proposta reportada no texto reflete?', 'C', 1.74142, -0.55783, 0.01877, NULL, 'habilidade'),
  -- Questão 76 · CH · Geografia · Espaço urbano e população · H6
  (2023, 76, 1, NULL, 'CH', 'Geografia', 'Espaço urbano e população', 6, 140534, '![](/midia/enem/2023/q076/4b3eb253-249e-4bc3-bb08-5d48b44c53c1.webp)

Disponível em: www.insper.edu.br. Acesso em: 27 set. 2021 (adaptado).

Qual fator foi determinante para a mudança do indicador apresentado no gráfico?', 'D', 2.79594, 0.44013, 0.15523, NULL, 'palavras-chave'),
  -- Questão 77 · CH · Geografia · Espaço urbano e população · H8
  (2023, 77, 1, NULL, 'CH', 'Geografia', 'Espaço urbano e população', 8, 140543, 'Havia já muito tempo que a Europa desfrutava os benefícios da vacina e arrancava à morte milhares de inocentes, condenados a serem vítimas do terrível flagelo das bexigas, e o governo de Portugal nunca se lembrara de transmitir ao Brasil a mais útil das descobertas humanas, quando aliás nenhum país mais do que ele carecia deste salutar invento ou se atendesse às vantagens da população ou ao perdimento de imensas somas na mortandade contínua de escravos, que este flagelo devorava. O certo é que mais ocupado de seu ouro que de seus habitantes, Portugal, como em outros muitos casos, esperou que o Brasil por seu próprio impulso remediasse a este mal.
PEREIRA, J. C. 12 jan. 1828 apud LOPES, M. B.; POLITO, R. Para uma história da vacina no Brasil: um manuscrito inédito de Norberto e Macedo. História, Ciências, Saúde – Manguinhos, n. 2, abr. -jun. 2007 (adaptado).
Escrito em 1828, o texto expressa a seguinte ideia de origem iluminista:', 'E', 0.81816, 1.56049, 0.23382, NULL, 'palavras-chave'),
  -- Questão 78 · CH · Geografia · Espaço agrário, indústria e economia · H27
  (2023, 78, 1, NULL, 'CH', 'Geografia', 'Espaço agrário, indústria e economia', 27, 140430, 'Os movimentos da agricultura urbana no Rio de Janeiro vêm crescendo nos últimos vinte anos, tanto por meio de reproduções de modelos de vida antigos, vinculados ao resgate dos próprios costumes, como — e cada vez mais — são revelados hábitos inventivos nos quais moradores urbanos de diferentes classes sociais, sem nenhuma referência anterior com o campo, passam a se dedicar a essas atividades. Ao possibilitar o acesso ao plantio e, consequentemente, à alimentação, permite-se uma nova relação com o que se come, reduzindo o percurso da cadeia produtiva e aproximando produtores de consumidores, pois ambos se confundem nas experiências de agricultura urbana.

PORTILHO, M.; RODRIGUES, C. G. O.; FERNANDEZ, A. C. F. Cultivando relações no arranjo local da Penha: a mobilização de mulheres a partir das práticas de agricultura urbana na favela. Cidades, Comunidades e Territórios, n. 42, jun. 2021.

A prática agrícola destacada no texto apresenta como vantagem no espaço urbano a', 'A', 3.07524, 1.19358, 0.14876, NULL, 'palavras-chave'),
  -- Questão 79 · CH · Filosofia · Filosofia moderna e contemporânea · H11
  (2023, 79, 1, NULL, 'CH', 'Filosofia', 'Filosofia moderna e contemporânea', 11, 140592, '**TEXTO I**

Gerineldo dorme porque já está conformado com o seu mundo. Porque já sabe tudo o que lhe pode acontecer após haver submetido todos os objetos que o rodeiam a um minucioso inventário de possibilidades. Seu apartamento, mais que um apartamento, é uma teoria de sorte e de azar. Melhor que ninguém, Gerineldo conhece o coeficiente da dilatação de suas janelas e mantém marcado no termômetro, com uma linha vermelha, o ponto em que se quebrarão os vidros, despedaçados em estilhaços de morte. Sabe que os arquitetos e os engenheiros já previram tudo, menos o que nunca já aconteceu.

MARQUEZ, G. G. O pessimista. In: Textos do Caribe. Rio de Janeiro: Record, 1981.

**ТЕХТО II**

A situação é o sujeito inteiro (ele não é nada a não ser a sua situação) e é também a coisa inteira (nunca há mais nada senão as coisas). É o sujeito a elucidar as coisas pela sua própria superação, se assim quisermos; ou são as coisas a reenviar ao sujeito a imagem dele. É a total facticidade, a contingência absoluta do mundo, do meu nascimento, do meu lugar, do meu passado, dos meus redores — e é a minha liberdade sem limites que faz com que haja para mim uma facticidade.

SARTRE, J.-P. O ser e o nada: ensaio de ontologia fenomenológica. Petrópolis: Vozes, 1997 (adaptado).

A postura determinista adotada pelo personagem Gerineldo contrasta com a ideia existencialista contida no pensamento filosófico de Sartre porque', 'B', 1.80595, 1.97568, 0.17809, NULL, 'palavras-chave'),
  -- Questão 80 · CH · Sociologia · Trabalho e sociedade · H22
  (2023, 80, 1, NULL, 'CH', 'Sociologia', 'Trabalho e sociedade', 22, 28657, 'O Golpe Militar de 1964 foi implacável no combate ao que restava das Ligas Camponesas, generalizadas na década anterior. No entanto, em relação aos sindicatos, sua atitude foi ambígua. Por meio de acordos com os Estados Unidos, foram concebidos centros sindicais e cursos de liderança com base em princípios conservadores e ministrados por membros da Igreja Católica.

DEL PRIORE, M.; VENÂNCIO, R. Uma história da vida rural no Brasil. Rio de Janeiro: Ediouro, 2006 (adaptado).

Os sindicatos rurais foram tratados da forma descrita no texto porque o governo pretendia utiliza-los para', 'A', 1.04981, 1.40616, 0.22588, NULL, 'palavras-chave'),
  -- Questão 81 · CH · Geografia · Espaço agrário, indústria e economia · H12
  (2023, 81, 1, NULL, 'CH', 'Geografia', 'Espaço agrário, indústria e economia', 12, 141350, 'A economia das ilegalidades se reestruturou com o desenvolvimento da sociedade capitalista. A ilegalidade dos bens foi separada da ilegalidade dos direitos. Divisão que corresponde a uma oposição de classes, pois, de um lado, a ilegalidade mais acessível às classes populares será a dos bens — transferência violenta das propriedades; de outro, à burguesia, então, se reservará a ilegalidade dos direitos: a possibilidade de desviar seus próprios regulamentos e suas próprias leis; e essa grande redistribuição das ilegalidades se traduzirá até por uma especialização dos circuitos judiciários; para as ilegalidades de bens — para o roubo — os tribunais ordinários e os castigos; para as ilegalidades de direitos — fraudes, evasões fiscais, operações comerciais irregulares — jurisdições especiais com transações, acomodações, multas atenuadas etc.
 FOUCAULT, M. Vigiar e punir: nascimento da prisão. Petropolis: Vozes, 1987 
O texto apresenta uma relação de cálculo politico-econômico que caracteriza o poder punitivo por meio da • gestão das ilicitudes pelo sistema judicial. aplicação das sanções pelo modelo equânime. supressão dos crimes pela penalização severa. regulamentação dos privilégios pela justiça social. repartição de vantagens pela hierarquização cultural', 'A', 1.97882, 2.37904, 0.24518, NULL, 'palavras-chave'),
  -- Questão 82 · CH · Geografia · Espaço urbano e população · H16
  (2023, 82, 1, NULL, 'CH', 'Geografia', 'Espaço urbano e população', 16, 125684, 'Os vapores cruzavam os mares transportando pessoas, mercadorias e ideias, e ainda carregavam a mala postal, repleta de mensagens. Múltiplas histórias escritas atravessavam o oceano buscando por notícias de filhos e pais, irmãos, maridos e esposas, noivos e noivas. As missivas traziam boas e más novas, comunicavam alegremente nascimentos e casamentos, também doenças e mortes; enviavam declarações de amor e fidelidade, fotos de família; encaminhavam conselhos de velhos, pedidos de ajuda e de dinheiro; expediam cartas bancárias e de chamada. Essa literatura epistolar possibilitava a transmissão e reconstrução das tradições. Os deslocamentos tornaram-se um dos mais potentes produtores de escritura ao longo da história.

TRUZZI, O.; MATOS, I. Saudades: sensibilidades no epistolário de e/imigrantes  
portuqueses (Portugal-Brasil 1890-1930). Rev. Bras. Hist., n. 70, jul.-dez. 2015.

Conforme o texto, as correspondências trocadas entre imigrantes no Brasil com os seus países de procedência constituíam um dispositivo tecnológico que possibilitava o(a)', 'B', 3.5628, 0.50483, 0.22204, NULL, 'palavras-chave'),
  -- Questão 83 · CH · Geografia · Geografia física e questões ambientais · H28
  (2023, 83, 1, NULL, 'CH', 'Geografia', 'Geografia física e questões ambientais', 28, 140815, 'Diversos são os fatores causadores da degradação do solo, atuando de forma direta ou indireta, mas quase sempre a grande maioria das terras degradadas inicia esse processo com o desmatamento, que pode ser seguido por diversas formas de ocupação desordenada, como: corte de taludes para a construção de casas, rodovias e ferrovias, agricultura, com uso da queimada, vários tipos de mineração, irrigação excessiva, crescimento desordenado das cidades, superpastoreio, uso do solo para diversos tipos de despejos industriais e domésticos, sem tratamento da área que recebe esses despejos; enfim, de uma forma ou de outra, os solos tornam-se degradados, sendo muitas vezes difícil, ou quase impossível, a sua recuperação.

GUERRA, A. T. Degradação dos solos: conceitos e temas. In: GUERRA, A. T.; JORGE, M. C. O. (Org.). **Degradação dos solos no Brasil**. Rio de Janeiro: Difel, 2018.

A partir da ocupação desordenada exporta no texto, o que impede a recuperação do recurso natural destacado é a', 'C', 1.15078, 0.24134, 0.01092, NULL, 'palavras-chave'),
  -- Questão 84 · CH · História · Brasil República · H3
  (2023, 84, 1, NULL, 'CH', 'História', 'Brasil República', 3, 141123, 'A partir da década de 1930, começam a ser discutidos no Brasil os princípios de racionalização do trabalho. As preocupações com a cozinha e o trabalho doméstico foram introduzidas com a medicina sanitária e a oferta de gás e eletricidade para uso doméstico no início do século XX. A organização da cozinha visava atingir uma simplificação das tarefas, com a economia de movimentos, e o barateamento dos equipamentos, a partir da produção em grande escala. A padronização e racionalização da habitação e seus componentes visava uma radical transformação da casa, em especial da cozinha, e apoiava-se tanto no desenvolvimento de novos equipamentos quanto nos estudos de racionalização do trabalho doméstico. A principal preocupação era o desenvolvimento de um novo tipo de habitação, que deveria induzir um novo comportamento social.

SILVA, J. L. M. Transformações no espaço doméstico: o fogão a gás e a cozinha paulistana, 1870-1930. Anais do Museu Paulista, n. 2. jul-dez 2007 (adaptado).

No contexto descrito, as mudanças mencionadas proporcionavam às mulheres o(a)', 'D', 0.76651, 1.69321, 0.09277, NULL, 'palavras-chave'),
  -- Questão 85 · CH · Geografia · Geopolítica e cartografia · H14
  (2023, 85, 1, NULL, 'CH', 'Geografia', 'Geopolítica e cartografia', 14, 140476, 'Produtores rurais europeus são antigos opositores de um grande acordo com o Mercosul. Na visão deles, existe um nítido risco de concorrência desleal, pois, na Europa, é preciso seguir regras mais rígidas de produção, o que encarece o processo. Assim, eles não conseguiriam competir com os preços, por exemplo, da carne brasileira e teriam seus negócios ameaçados. Por outro lado, o setor industrial europeu se mobiliza a favor do acordo, uma vez que as reduções de tarifas no comércio internacional dariam maior acesso ao mercado sul-americano. Um exemplo é o setor automotivo europeu, que prevê maior participação e concorrência nos países do Mercosul caso o acordo siga em frente.

ROUBICEK, M. Como o risco ambiental afeta o acordo entre Mercosul e União Europeia.  
Disponível em: www.nexojornal.com.br. Acesso em: 25 out. 2021.

No contexto do acordo citado, os dois grupos econômicos europeus defendem, respectivamente, a', 'D', 2.98259, 1.04358, 0.22825, NULL, 'palavras-chave'),
  -- Questão 86 · CH · História · Idade Moderna e Contemporânea · H25
  (2023, 86, 1, NULL, 'CH', 'História', 'Idade Moderna e Contemporânea', 25, 141022, 'Durante a Revolução Francesa, um certo padre Niollant escondeu-se no pequeno castelo de L’Escarbas. Pagou amplamente a hospitalidade do velho fidalgo ocupando-se da educação de sua filha, Anaïs. A presença da mãe em nada modificou essa educação masculina dada a uma jovem criatura já muito inclinada à independência em virtude da vida no campo. O padre transmitiu à aluna sua intrepidez de opiniões e sua facilidade de julgamento, sem pensar que essas qualidades, tão necessárias num homem, se tornam defeitos numa mulher destinada aos humildes afazeres de mãe de família. Embora o padre recomendasse continuamente à aluna ser tanto mais graciosa e modesta quanto seu saber era mais extenso, a senhorita de Nègrepelisse ficou com excelente opinião de si mesma.

BALZAC. H. Ilusões perdidas. São Paulo: Penguin Classics:  
Cia. das Letras, 2011 (adaptado).

O comportamento desenvolvido pela personagem evidencia uma postura de', 'E', 3.83368, 0.79149, 0.11063, NULL, 'palavras-chave'),
  -- Questão 87 · CH · Geografia · Geografia física e questões ambientais · H7
  (2023, 87, 1, NULL, 'CH', 'Geografia', 'Geografia física e questões ambientais', 7, 140468, '**TEXTO I**

Oriunda da Romênia, Genny Gleizer aportou no Brasil em 1932. Assim como milhares de judeus do Leste Europeu, sua vinda para o Brasil ocorreu em um momento de ascensão do antissemitismo na Europa que tornava precárias suas vidas. O Brasil se colocava como uma possibilidade na busca por condições de sobrevivência e desenvolvimento.

ANTÃO, A. C. C. B. Gênero, imigração e política: o caso da judia comunista Genny Gleizer no Governo Vargas (1932-1935). Rio de Janeiro: Casa de Oswaldo Cruz, 2017 (adaptado).

**ТЕХТО II**

A presença judaica no Brasil foi criando aos poucos certas desconfianças que se refletiram em órgãos da imprensa e em círculos intelectuais e políticos. Em parte, essa imagem negativa adviria da onda nacionalista surgida no final dos anos 1910, que concebia imigrantes como concorrentes dos trabalhadores brasileiros, ou como seres improdutivos, exploradores da mão de obra e da riqueza autóctone. Além disso, as elites políticas da época acreditavam que os estrangeiros eram portadores das doutrinas anarquista e comunista, estranhas à “indole do povo brasileiro”. Esses “indesejáveis” seriam um mal externo que corromperia a nação.

MAIO, M. C.: CALAÇA, C. E. Um balanço da bibliografia sobre o antissemitismo  
no Brasil. In: GRINBERG, K. (Org.). Os judeus no Brasil. Rio de Janeiro: Civilização Brasileira, 2005 (adaptado).

Conforme descrito nos textos, o tratamento dispensado aos grupos mencionados se fundamentava em', 'B', 3.81176, 0.7442, 0.24129, NULL, 'palavras-chave'),
  -- Questão 88 · CH · Geografia · Espaço agrário, indústria e economia · H18
  (2023, 88, 1, NULL, 'CH', 'Geografia', 'Espaço agrário, indústria e economia', 18, 141051, 'Concorrer e competir não são a mesma coisa. A concorrência pode até ser saudável sempre que a batalha entre agentes, para melhor empreender uma tarefa e obter melhores resultados finais, exige o respeito a certas regras de convivência preestabelecidas ou não. Já a competitividade se funda na invenção de novas armas de luta, num exercício em que a única regra é a conquista da melhor posição. A competitividade é uma espécie de guerra em que tudo vale e, desse modo, sua prática provoca um afrouxamento dos valores morais e um convite ao exercício de violência.

SANTOS, M. **Por uma outra globalização**: do pensamento único à consciência universal. Rio de Janeiro: Record, 2006.

De acordo com a diferenciação feita pelo autor, que prática econômica é considerada moralmente condenável?', 'A', 1.90228, 1.5999, 0.16847, NULL, 'palavras-chave'),
  -- Questão 89 · CH · Geografia · Geografia física e questões ambientais · H30
  (2023, 89, 1, NULL, 'CH', 'Geografia', 'Geografia física e questões ambientais', 30, 141142, '![](/midia/enem/2023/q089/9bf9cf75-4df7-495a-8f99-bb6bac2abe2e.webp)

Qual medida é capaz de minimizar as mudanças apresentadas nas simulações?', 'D', 3.20901, -0.05645, 0.29486, NULL, 'palavras-chave'),
  -- Questão 90 · CH · História · Antiguidade e Idade Média · H4
  (2023, 90, 1, NULL, 'CH', 'História', 'Antiguidade e Idade Média', 4, 140571, 'Não tinha outra filosofia. Nem eu. Não digo que a Universidade me não tivesse ensinado alguma; mas eu decorei-lhe só as fórmulas, o vocabulário, o esqueleto. Tratei-a como tratei o latim; embolsei três versos de Virgílio, dois de Horácio, uma dúzia de locuções morais e políticas, para as despesas da conversação. Tratei-os como tratei a história e a jurisprudência. Colhi de todas as cousas a fraseologia, a casca, a ornamentação.
ASSIS, M. Memórias póstumas do Brás Cubas. Belo Horizonte: Autêntica. 1999.
A descrição crítica do personagem de Machado de Assis assemelha-se às características dos sofistas, contestados pelos filósofos gregos da Antiguidade, porque se mostra alinhada à', 'B', 2.01758, 1.4703, 0.23595, NULL, 'palavras-chave'),
  -- Questão 91 · CN · Biologia · Botânica e diversidade dos seres vivos · H4
  (2023, 91, 2, NULL, 'CN', 'Biologia', 'Botânica e diversidade dos seres vivos', 4, 84422, 'O número de abelhas encontra-se em declínio em várias regiões do mundo, inclusive no Brasil, sendo que vários fatores contribuem para o colapso de suas colmeias. Nos Estados Unidos, bombas de sementes de espécies vegetais nativas têm sido utilizadas para combater o desaparecimento desses insetos. Elas são pequenas bolinhas recheadas com sementes, adubo e argila. Quando são arremessadas e ficam expostas ao sol e à chuva, germinam até mesmo em solo pouco fértil.

DARAYA, V. Disponível em: http://planetasustentavel.abril.com.br.  
Acesso em: 2 fev. 2015 (adaptado).

Esse método contribui para a preservação das abelhas porque', 'D', 1.25458, 0.14732, 0.00556, NULL, 'palavras-chave'),
  -- Questão 92 · CN · Química · Materiais, ligações e propriedades · H3
  (2023, 92, 2, NULL, 'CN', 'Química', 'Materiais, ligações e propriedades', 3, 83378, 'Os mais antigos cozinhavam o feijão na panela de ferro a fim de acabar com a palidez de seus filhos. Alguns chegavam até a colocar um prego enferrujado nesse cozimento para liberar o ferro contido nele. Sabe-se que esse elemento pode ser encontrado na sua forma metálica ou iônica, sendo essencial para a manutenção da vida humana.

As estratégias citadas eram utilizadas com o objetivo de', 'B', 1.92829, -1.14947, 0.20133, NULL, 'palavras-chave'),
  -- Questão 93 · CN · Química · Química ambiental e energia · H12
  (2023, 93, 2, NULL, 'CN', 'Química', 'Química ambiental e energia', 12, 117887, 'A utilização de tecnologia nuclear é um tema bastante controverso, por causa do risco de acidentes graves, como aqueles ocorridos em Chernobyl (1986), em Goiânia (1987) e em Fukushima (2011). Apesar de muitas desvantagens, como a geração de resíduos tóxicos, a descontaminação ambiental dispendiosa em caso de acidentes e a utilização em armas nucleares, a geração de energia nuclear apresenta vantagens em comparação a outras fontes de energia.
A geração dessa energia tem como característica:', 'E', 2.73097, 0.32923, 0.13662, NULL, 'palavras-chave'),
  -- Questão 94 · CN · Química · Materiais, ligações e propriedades · H7
  (2023, 94, 2, NULL, 'CN', 'Química', 'Materiais, ligações e propriedades', 7, 66330, 'Em uma indústria, o controle da dureza da água é importante quando ela é utilizada em caldeiras, uma vez que sais pouco solúveis, formados a partir de sulfatos e carbonatos, podem acumular-se no interior das tubulações, causando obstruções. Para avaliar a água utilizada nessa indústria, foram realizados testes de qualidade que consideraram os seauintes parâmetros:

![](/midia/enem/2023/q094/429989c0-d615-4e19-a5e6-838e81a6039c.webp)

Qual teste deve ser considerado para controlar a formação desse tipo de obstrução de tubulações?', 'A', 1.0858, 2.67412, 0.10118, NULL, 'habilidade'),
  -- Questão 95 · CN · Biologia · Fisiologia humana e animal · H28
  (2023, 95, 2, NULL, 'CN', 'Biologia', 'Fisiologia humana e animal', 28, 48492, 'As aves apresentam dois tipos de músculos em seus corpos: vermelhos e brancos. Aves migratórias como garças, gansos e patos selvagens têm os músculos vermelhos bem desenvolvidos, com ampla rede de vasos sanguíneos.
Nas viagens por grandes distâncias, tais músculos são fundamentais, pois favorecem o(a)', 'B', 1.03631, 2.13278, 0.24911, NULL, 'palavras-chave'),
  -- Questão 96 · CN · Química · Estequiometria e grandezas químicas · H26
  (2023, 96, 2, NULL, 'CN', 'Química', 'Estequiometria e grandezas químicas', 26, 63155, 'Existe no comércio um produto antimofo constituído por uma embalagem com tampa perfurada contendo cloreto de cálcio anidro, CaCI,. Uma vez aberto o lacre, essa substância absorve a umidade ambiente, transformando-se em cloreto de cálcio di-hidratado, CaCI, 2H,0. Considere a massa molar da água igual a 18 g mol-1, e a massa molar do cloreto de cálcio anidro igual a 111 g mol-1.
Na hidratação da substância presente no antimofo, o ganho percentual, em massa, é mais próximo de', 'D', 3.97972, 1.34607, 0.24211, NULL, 'palavras-chave'),
  -- Questão 97 · CN · Química · Soluções, ácidos, bases e sais · H3
  (2023, 97, 2, NULL, 'CN', 'Química', 'Soluções, ácidos, bases e sais', 3, 84041, 'Um garoto comprou vários abacates na feira, mas descobriu que eles não estavam maduros o suficiente para serem consumidos. Sua mãe recomendou que ele colocasse os abacates em um recipiente fechado, pois isso aceleraria seu amadurecimento. Com certa dúvida, o garoto realizou esta experiência: colocou alguns abacates no recipiente e deixou os demais em uma fruteira aberta. Surpreendendo-se, ele percebeu que os frutos que estavam no recipiente fechado amadureceram mais rapidamente.
A aceleração desse processo é causada por', 'A', 3.68114, 1.27129, 0.1, NULL, 'palavras-chave'),
  -- Questão 98 · CN · Biologia · Citologia e bioquímica · H28
  (2023, 98, 2, NULL, 'CN', 'Biologia', 'Citologia e bioquímica', 28, 86347, 'Há muito tempo são conhecidas espécies de lesmas-do-mar com uma capacidade impar: guardar parte da maquinaria das células das algas que consomem — os cloroplastos — e mantê-los funcionais dentro das suas próprias células, obtendo assim parte do seu alimento. Investigadores portugueses descobriram que essas lesmas-do-mar podem ser mais eficientes nesse processo do que as próprias algas que consomem.

Disponível em: www.cienciahoje.pt. Acesso em: 10 fev. 2015 (adaptado).

Essa adaptação confere a esse organismo a capacidade de obter primariamente', 'B', 3.97355, 1.19295, 0.12256, NULL, 'palavras-chave'),
  -- Questão 99 · CN · Biologia · Saúde e doenças · H30
  (2023, 99, 2, NULL, 'CN', 'Biologia', 'Saúde e doenças', 30, 89769, 'A leishmaniose visceral é uma zoonose causada por um protozoário do gênero Leishmania que é encontrado em diversos tecidos. Ela é transmitida ao homem de forma indireta, por vetores do ambiente doméstico. O cão é considerado um importante hospedeiro desse protozoário, podendo ou não apresentar os sintomas da doença, como perda de peso, anemia, ferimentos na pele, diarreia, conjuntivite e insuficiência renal. Em uma região que sofre com alta incidência dessa doença, uma campanha do centro de zoonoses buscou verificar a presença desse protozoário nos cães para tentar controlar a doença.', 'D', 2.21757, 2.35841, 0.11592, NULL, 'palavras-chave'),
  -- Questão 100 · CN · Física · Mecânica: movimento e forças · H20
  (2023, 100, 2, NULL, 'CN', 'Física', 'Mecânica: movimento e forças', 20, 111665, 'Um professor lança uma esfera verticalmente para cima, a qual retorna, depois de alguns segundos, ao ponto de lançamento. Em seguida, lista em um quadro todas as possibilidades para as grandezas cinemáticas.

![](/midia/enem/2023/q100/92848aa5-da82-4c66-9945-7051120a42c9.webp)

Ele solicita aos alunos que analisem as grandezas cinemáticas no instante em que a esfera atinge a altura máxima, escolhendo uma combinação para os módulos e sentidos da velocidade e da aceleração. A escolha que corresponde à combinação correta é', 'C', 3.83841, 1.04691, 0.14482, NULL, 'palavras-chave'),
  -- Questão 101 · CN · Biologia · Fisiologia humana e animal · H14
  (2023, 101, 2, NULL, 'CN', 'Biologia', 'Fisiologia humana e animal', 14, 117711, 'Muitas mulheres sofrem com desconfortos nos dias que antecedem a menstruação, a chamada tensão pré-menstrual. Entre outros sintomas, podem ocorrer alterações de humor. Atualmente, acredita-se que os sintomas são resultado da queda na concentração do neurotransmissor serotonina, que, por sua vez, está relacionado com a diminuição na produção dos hormônios ovarianos estrógeno e progesterona, observada nessa fase do ciclo feminino.
DIMMOCK, P. W. et al. Efficacy of Selective Serotonin-Reuptake Inhibitors in Premenstrual Syndrome: a Systematic Review. The Lancet, n. 9 236, 2000 (adaptado).
A redução da produção desses hormônios nessa fase está relacionada com o(a)', 'A', 2.18942, 2.20856, 0.13524, NULL, 'palavras-chave'),
  -- Questão 102 · CN · Química · Soluções, ácidos, bases e sais · H24
  (2023, 102, 2, NULL, 'CN', 'Química', 'Soluções, ácidos, bases e sais', 24, 48641, 'As cetonas fazem parte de famílias olfativas encontradas em muitos alimentos. A molécula de hexan-3-ona é um exemplo desses compostos voláteis responsáveis pelo aroma, podendo ser obtida por processos energéticos realizados em meio ácido, na presença de oxidantes como o permanganato de potássio. Para se produzir esse composto volátil em laboratório, deve-se oxidar a molécula de', 'C', 3.37503, 1.55583, 0.25041, NULL, 'palavras-chave'),
  -- Questão 103 · CN · Biologia · Botânica e diversidade dos seres vivos · H16
  (2023, 103, 2, NULL, 'CN', 'Biologia', 'Botânica e diversidade dos seres vivos', 16, 82754, 'Durante a evolução das plantas, ocorreu uma transição do ambiente aquático para o ambiente terrestre graças ao surgimento de algumas estruturas que as tornaram independentes da água. Esse fato permitiu maior dispersão desse grupo de seres vivos, sendo possível observá-los em diferentes ambientes na atualidade.
Qual estrutura possibilitou a independência da água para a fecundação dos seres vivos citados acima?', 'D', 1.76985, 1.97126, 0.14344, NULL, 'palavras-chave'),
  -- Questão 104 · CN · Química · Cinética e equilíbrio químico · H25
  (2023, 104, 2, NULL, 'CN', 'Química', 'Cinética e equilíbrio químico', 25, 60978, 'O vidro contendo alumínio em sua composição é um excelente material para acondicionar medicamentos e suplementos, porque pode ser esterilizado por aquecimento. No entanto, quando o medicamento ou suplemento contém substâncias que se ligam fortemente ao íon desse metal, a dissolução do alumínio é promovida em função do deslocamento do equilíbrio químico estabelecido entre a espécie imobilizada no vidro e a espécie em solução. Por essa razão, recomenda-se que suplementos de nutrição de recém-nascidos contendo gluconato de cálcio sejam acondicionados em embalagens plásticas, e não nesse tipo de vidro.

**Atualização da recomendação da Sociedade Portuguesa de Neonatologia.**  
Disponível em: www.spneonatologia.pt. Acesso em: 22 out. 2021 (adaptado).

Caso esse suplemento seja acondicionado em embalagem desse tipo de vidro, o risco de contaminação por alumínio será maior se o(a)', 'B', 1.85476, 1.5224, 0.17445, NULL, 'palavras-chave'),
  -- Questão 105 · CN · Biologia · Botânica e diversidade dos seres vivos · H8
  (2023, 105, 2, NULL, 'CN', 'Biologia', 'Botânica e diversidade dos seres vivos', 8, 87721, 'Barbatimão é o nome popular de uma árvore cuja casca e utilizada para fins medicinais. Essa casca é constituída principalmente de dois tecidos vegetais: periderme e floema. A extração da casca tem levado à morte muitos indivíduos dessa espécie, quando o corte retira um anel completo ao longo da circunferência do tronco. Aqueles que têm parte da casca retirada sem completar essa circunferência podem sobreviver.

A morte desses indivíduos, decorrente da retirada do anel completo da casca, é provocada pela interrupção da', 'E', 2.1809, 1.01182, 0.20267, NULL, 'palavras-chave'),
  -- Questão 106 · CN · Biologia · Genética e biotecnologia · H11
  (2023, 106, 2, NULL, 'CN', 'Biologia', 'Genética e biotecnologia', 11, 141723, 'A tecnologia de vacinas de RNA mensageiro (RNAm) é investigada há anos. Avanços científicos em genética molecular permitiram desenvolver uma vacina para controle da pandemia da covid-19 causada pelo vírus de RNA SARS-CoV-2. A vacina de RNAm tem sequências de genes do vírus. Entretanto, por ser muito instável, o RNAm deve ser recoberto por uma capa de lipídios que evita sua degradação e favorece sua ação. Dessa forma, o RNAm desempenhará sua função especifica atuando no mesmo compartimento celular de sempre.

Disponível em: https://sbim.org.br. Acesso em: 29 nov. 2021 (adaptado).

A imunização produzida por esse tipo de vacina é alcançada por meio da', 'C', 2.6872, 0.69491, 0.15317, NULL, 'palavras-chave'),
  -- Questão 107 · CN · Biologia · Citologia e bioquímica · H29
  (2023, 107, 2, NULL, 'CN', 'Biologia', 'Citologia e bioquímica', 29, 12018, 'Na fertilização in vitro, espermatozoides são adicionados aos gametas femininos retirados de uma mulher. Após o período de incubação, a fecundação é favorecida pela ação de enzimas. Em um procedimento realizado, observou-se que nenhum dos gametas femininos foi fertilizado e, posteriormente, verificou-se que havia sido adicionado, equivocadamente, um coquetel de inibidores das enzimas do acrossomo, no lugar de um dos nutrientes constituintes do meio de cultura.

O coquetel de inibidores impediu o(a)', 'D', 1.82986, 1.82071, 0.19864, NULL, 'palavras-chave'),
  -- Questão 108 · CN · Física · Eletricidade e magnetismo · H6
  (2023, 108, 2, NULL, 'CN', 'Física', 'Eletricidade e magnetismo', 6, 117823, 'O fogão por indução funciona a partir do surgimento de uma corrente elétrica induzida no fundo da panela, com consequente transformação de energia elétrica em calor por efeito Joule. A principal vantagem desses fogões é a eficiência energética, que é substancialmente maior que a dos fogões convencionais.
A corrente elétrica mencionada é induzida por', 'D', 3.78075, 1.77929, 0.05731, NULL, 'palavras-chave'),
  -- Questão 109 · CN · Física · Mecânica: movimento e forças · H7
  (2023, 109, 2, NULL, 'CN', 'Física', 'Mecânica: movimento e forças', 7, 83552, 'Uma academia decide trocar gradualmente seus aparelhos de musculação. Agora, os frequentadores que utilizam os aparelhos do tipo 1 podem também utilizar os aparelhos do tipo 2, representados na figura, para elevar cargas correspondentes às massas M1 e M2 com velocidade constante. A fim de que o exercício seja realizado com a mesma força F, os usuários devem ser orientados a respeito da relação entre as cargas nos dois tipos de aparelhos, já que as polias fixas apenas mudam a direção das forças, enquanto a polia móvel divide as forças.

Em ambos os aparelhos, considere as cordas inextensíveis, as massas das polias e das cordas desprezíveis e que não há dissipação de energia.

![](/midia/enem/2023/q109/e083688b-cc00-4c8b-9de6-01f07a7a6a5c.webp)

Para essa academia, qual deve ser a razão M2/M1 informada aos usuários?', 'D', 2.40735, 1.62185, 0.13073, NULL, 'palavras-chave'),
  -- Questão 110 · CN · Química · Estequiometria e grandezas químicas · H17
  (2023, 110, 2, NULL, 'CN', 'Química', 'Estequiometria e grandezas químicas', 17, 78578, 'Um assistente de laboratório precisou descartar sete frascos contendo solução de nitrato de mercúrio(l) que não foram utilizados em uma aula prática. Cada frasco continha 5,25 g de Hg2(NO3)2 dissolvidos em água. Temendo a toxidez do mercúrio e sabendo que o Hg2Cl2 tem solubilidade muito baixa, o assistente optou por retirar o mercúrio da solução por precipitação com cloreto de sódio (NaCl), conforme a equação química:

![](/midia/enem/2023/q110/9874e4c1-d246-4697-8798-52f1577c2542.webp)

Na dúvida sobre a massa de NaCl a ser utilizada, o assistente aumentou gradativamente a quantidade adicionada em cada frasco, como apresentado no quadro.

![](/midia/enem/2023/q110/f0ce2b28-d6bf-456a-945d-64bc0518a241.webp)

O produto obtido em cada experimento foi filtrado, secado e teve sua massa aferida. O assistente organizou os resultados na forma de um gráfico que correlaciona a massa de NaCl adicionada com a massa de Hg2Cl2 obtida em cada frasco. A massa molar do Hg2(NO3)2 é 525 g mol\-1, a do NaCl é 58 g mol\-1 e a do Hg2Cl2 é 472 g mol\-1.

Qual foi o gráfico obtido pelo assistente de laboratório?', 'B', 3.20349, 1.99265, 0.20277, NULL, 'palavras-chave'),
  -- Questão 111 · CN · Física · Ondas, óptica e radiação · H1
  (2023, 111, 2, NULL, 'CN', 'Física', 'Ondas, óptica e radiação', 1, 54162, '![](/midia/enem/2023/q111/9ae85aec-1b17-4ee7-afd9-e9cf17101aca.webp)

SOUSA. M. Disponível em: www.monica.com.br. Acesso em: 2 out. 2012 (adaptado)

Na tirinha de Mauricio de Sousa, os personagens Cebolinha e Cascão fazem uma brincadeira utilizando duas latas e um barbante. Ao perceberem que o som pode ser transmitido através do barbante, resolvem alterar o comprimento do barbante para ficar cada vez mais extenso. As demais condições permaneceram inalteradas durante a brincadeira.
Na prática, à medida que se aumenta o comprimento do barbante, ocorre a redução de qual característica da onda sonora?', 'C', 0.82835, 2.06704, 0.0603, NULL, 'palavras-chave'),
  -- Questão 112 · CN · Física · Ondas, óptica e radiação · H1
  (2023, 112, 2, NULL, 'CN', 'Física', 'Ondas, óptica e radiação', 1, 111466, 'Informações digitais — dados — são gravadas em discos ópticos, como CD e DVD, na forma de cavidades microscópicas. A gravação e a leitura óptica dessas informações são realizadas por um laser (fonte de luz monocromática). Quanto menores as dimensões dessas cavidades, mais dados são armazenados na mesma área do disco. O fator limitante para a leitura de dados é o espalhamento da luz pelo efeito de difração, fenômeno que ocorre quando a luz atravessa um obstáculo com dimensões da ordem de seu comprimento de onda. Essa limitação motivou o desenvolvimento de lasers com emissão em menores comprimentos de onda, possibilitando armazenar e ler dados em cavidades cada vez menores.
Em qual região espectral se situa o comprimento de onda do laser que otimiza o armazenamento e a leitura de dados em discos de uma mesma área?', 'A', 3.38485, 2.02004, 0.18168, NULL, 'palavras-chave'),
  -- Questão 113 · CN · Física · Energia, trabalho e potência · H23
  (2023, 113, 2, NULL, 'CN', 'Física', 'Energia, trabalho e potência', 23, 82446, 'O bluetooth é uma tecnologia de comunicação sem fio, de curto alcance, presente em diferentes dispositivos eletrônicos de consumo. Ela permite que aparelhos eletrônicos diferentes se conectem e troquem dados entre si. No padrão bluetooth, denominado de Classe 2, as antenas transmitem sinais de potência igual a 2,4 mW e possibilitam conectar dois dispositivos distanciados até 10 m. Considere que essas antenas se comportam como fontes puntiformes que emitem ondas eletromagnéticas esféricas e que a intensidade do sinal é calculada pela potência por unidade de área. Considere 3 como valor aproximado para π. 
Para que o sinal de bluetooth seja detectado pelas antenas, o valor mínimo de sua intensidade, em W/m²?, e mais próximo de', 'A', 2.66863, 2.35839, 0.05501, NULL, 'palavras-chave'),
  -- Questão 114 · CN · Física · Mecânica: movimento e forças · H17
  (2023, 114, 2, NULL, 'CN', 'Física', 'Mecânica: movimento e forças', 17, 97149, 'Uma equipe de segurança do transporte de uma empresa avalia o comportamento das tensões que aparecem em duas cordas, 1 e 2, usadas para prender uma carga de massa M = 200 kg na carroceria, conforme a ilustração. Quando o caminhão parte do repouso, sua aceleração é constante e igual a 3 m/s2 e, quando ele é freado bruscamente, sua frenagem é constante e igual a 5 m/s2. Em ambas as situações, a carga encontra-se na iminência de movimento, e o sentido do movimento do caminhão está indicado na figura. O coeficiente de atrito estático entre a caixa e c assoalho da carroceria é igual a 0,2. Considere a aceleração da gravidade igual a 10 m/s2, as tensões iniciais nas cordas iguais a zero e as duas cordas ideais.

![](/midia/enem/2023/q114/e245e16d-8a95-4b2e-ab33-6dd299ff9474.webp)

Nas situações de aceleração e frenagem do caminhão, as tensões nas cordas 1 e 2, em newton, serão', 'A', 0.99037, 1.55817, 0.20321, NULL, 'palavras-chave'),
  -- Questão 115 · CN · Biologia · Botânica e diversidade dos seres vivos · H10
  (2023, 115, 2, NULL, 'CN', 'Biologia', 'Botânica e diversidade dos seres vivos', 10, 117866, 'A biorremediação designa tratamentos que usam organismos para reduzir a quantidade de substâncias tóxicas no ambiente ou degradá-las em substâncias não tóxicas ou de menor toxicidade. Uma planta aquática, o aguapé, tem sido utilizada para a biorremediação de ambientes contaminados por metais tóxicos. Sabe-se que esses poluentes serão captados para dentro do corpo do vegetal.
Dentro do corpo do vegetal, esses contaminantes serão', 'B', 2.33748, 1.77344, 0.10811, NULL, 'palavras-chave'),
  -- Questão 116 · CN · Biologia · Ecologia e meio ambiente · H9
  (2023, 116, 2, NULL, 'CN', 'Biologia', 'Ecologia e meio ambiente', 9, 60037, 'O ciclo do nitrogênio é composto por várias etapas, conforme a figura, sendo cada uma desempenhada por um grupo específico de microrganismos.

![](/midia/enem/2023/q116/aab4b4fe-505c-4eda-a772-42a363f6ba8a.webp)

Se o grupo dos microrganismos decompositores fosse exterminado, qual etapa não ocorreria?', 'B', 3.05374, 1.81691, 0.33738, NULL, 'palavras-chave'),
  -- Questão 117 · CN · Física · Ondas, óptica e radiação · H22
  (2023, 117, 2, NULL, 'CN', 'Física', 'Ondas, óptica e radiação', 22, 82333, 'Os raios cósmicos são fontes de radiação ionizante potencialmente perigosas para o organismo humano. Para quantificar a dose de radiação recebida, utiliza-se o sievert (Sv), definido como a unidade de energia recebida por unidade de massa. A exposição à radiação proveniente de raios cósmicos aumenta com a altitude, o que pode representar um problema para as tripulações de aeronaves. Recentemente, foram realizadas medições acuradas das doses de radiação ionizante para voos entre Rio de Janeiro e Roma.
Os resultados têm indicado que a dose média de radiação recebida na fase de cruzeiro (que geralmente representa 80% do tempo total de voo) desse trecho intercontinental é 2 μSv/h. As normas internacionais da aviação civil limitam em 1 000 horas por ano o tempo de trabalho para as tripulações que atuem em voos intercontinentais. Considere que a dose de radiação ionizante para uma radiografia torácica é estimada em 0,2 mSv.
RUAS, A. C. O tripulante de aeronaves e a radiação ionizante. São Paulo: Edição do Autor, 2019 (adaptado).
 
A quantas radiografias torácicas corresponde a dose de radiação ionizante à qual um tripulante que atue no trecho Rio de Janeiro−Roma é exposto ao longo de um ano?', 'A', 2.71433, 1.9822, 0.05932, NULL, 'habilidade'),
  -- Questão 118 · CN · Química · Química orgânica · H18
  (2023, 118, 2, NULL, 'CN', 'Química', 'Química orgânica', 18, 60689, 'A gasolina é uma mistura de hidrocarbonetos de cadeias saturadas contendo de 8 a 12 átomos de carbono. Além disso, a gasolina de alto desempenho deve conter elevados teores de hidrocarbonetos de cadeias ramificadas, de forma a resistir à compressão e entrar em ignição apenas quando a vela aciona uma centelha elétrica no motor. No quadro, estão apresentados compostos que podem ser utilizados como combustíveis.

![](/midia/enem/2023/q118/5d656ef9-cabd-499e-bd98-51993ccb6c1c.webp)

Entre esses compostos, aquele que conferirá maior desempenho como combustível é o', 'C', 3.51837, 1.46881, 0.26943, NULL, 'palavras-chave'),
  -- Questão 119 · CN · Química · Química ambiental e energia · H21
  (2023, 119, 2, NULL, 'CN', 'Química', 'Química ambiental e energia', 21, 88557, 'De acordo com a Constituição Federal, é competencia dos municípios o gerenciamento dos serviços de limpeza e coleta dos resíduos urbanos (lixo). No entanto, há relatos de que parte desse lixo acaba sendo incinerado, liberando substâncias tóxicas para o ambiente e causando acidentes por explosões, principalmente quando ocorre a incineração de frascos de aerossóis (por exemplo: desodorantes, inseticidas e repelentes). A temperatura elevada provoca a vaporização de todo o conteúdo dentro desse tipo de frasco, aumentando a pressão em seu interior até culminar na explosão da embalagem.

ZVEIBIL, V. Z. et al. **Cartilha de limpeza urbana**. Disponível em: www.lbam.org.br. Acesso em: 6 jul. 2015 (adaptado).

Suponha um frasco metálico de um aerossol de capacidade igual a 100 mL, contendo 0,1 mol de produtos gasosos à temperatura de 650 °C, no momento da explosão.

![](/midia/enem/2023/q119/47913cea-fd78-4f5d-af82-f3494e353a85.webp)

A pressão, em atm, dentro do frasco, no momento da explosão, é mais próxima de', 'C', 2.6042, 1.59379, 0.26321, NULL, 'palavras-chave'),
  -- Questão 120 · CN · Física · Eletricidade e magnetismo · H5
  (2023, 120, 2, NULL, 'CN', 'Física', 'Eletricidade e magnetismo', 5, 47231, 'O circuito com três lâmpadas incandescentes idênticas, representado na figura, consiste em uma associação mista de resistores. Cada lâmpada (L1, L2, e L3) é associada, em paralelo, a um resistor de resistência R, formando um conjunto. Esses conjuntos são associados em série, tendo todas as lâmpadas o mesmo brilho quando ligadas à fonte de energia. Após vários dias em uso, apenas a lâmpada L2 queima, enquanto as demais permanecem acesas.

![](/midia/enem/2023/q120/80ceec42-52be-4ea5-8cf1-c75004d0f166.webp)

Em relação à situação em que todas as lâmpadas funcionam, após a queima de L2, os brilhos das lâmpadas serão', 'C', 5.9367, 2.33396, 0.11437, NULL, 'palavras-chave'),
  -- Questão 121 · CN · Química · Modelos atômicos e tabela periódica · H4
  (2023, 121, 2, NULL, 'CN', 'Química', 'Modelos atômicos e tabela periódica', 4, 47317, 'Os solos amazônicos, ricos em silicato, não são apropriados para o cultivo por serem incapazes de reter nutrientes. Contudo, descobertas arqueológicas têm demonstrado que os antigos habitantes da Amazônia dominavam a técnica de preparo de um insumo agrícola natural, denominado terra preta. Esse insumo era constituído principalmente de uma espécie de biocarvão (biochar) obtido da queima de matéria orgânica, como troncos de árvores, pedaços de ossos e esterco, capaz de manter um solo fértil por anos.

Admite-se que o efeito do biocarvão na fertilização do solo estava, em parte, relacionado à presença de grupos orgânicos do tipo carboxilato em sua superfície, carregados negativamente (—COO–). Esses grupos atraem íons positivos necessários como nutrientes, tais quais os provenientes do potássio (K), do cálcio (Ca) e do magnésio (Mg), além de micronutrientes, como zinco (Zn) e ferro (Fe). Essa ligação no solo fertilizado é predominantemente iônica, conforme ilustra a figura, em que M\* representa os cátions metálicos. De acordo com a escala de Pauling, a eletronegatividade do elemento oxigênio é igual a 3,44

![](/midia/enem/2023/q121/7814f78a-9417-4651-bec1-eb30fe7fd046.webp)

O quadro apresenta os valores de eletronegatividade desses cinco elementos metálicos.

![](/midia/enem/2023/q121/1913a73f-35d7-4367-a68e-949fa743bf7c.webp)

MICHALOVIC, M. Ancient Soil Chemists of the Amazon. **ChemMatters**, fev. 2009 (adaptado).

O cátion que resultará em uma interação de maior caráter iônico com o ânion carboxilato será aquele proveniente do elemento', 'A', 2.53442, 1.21479, 0.15339, NULL, 'palavras-chave'),
  -- Questão 122 · CN · Física · Calor e termodinâmica · H6
  (2023, 122, 2, NULL, 'CN', 'Física', 'Calor e termodinâmica', 6, 97767, 'Em uma indústria alimentícia, para produção de doce de leite, utiliza-se um tacho de parede oca com uma entrada para vapor de água a 120 °C e uma saída para água líquida em equilíbrio com o vapor a 100 °C. Ao passar pela parte oca do tacho, o vapor de água transforma-se em líquido, liberando energia. A parede transfere essa energia para o interior do tacho, resultando na evaporação de água e consequente concentração do produto.
No processo de concentração do produto, é utilizada energia proveniente', 'D', 1.78472, 1.98863, 0.10818, NULL, 'palavras-chave'),
  -- Questão 123 · CN · Química · Química orgânica · H24
  (2023, 123, 2, NULL, 'CN', 'Química', 'Química orgânica', 24, 54804, 'Entre os medicamentos mais comuns consumidos para o alívio da dor está o ibuprofeno, um composto quiral com ação anti-inflamatória e efeito analgésico, que é comercializado como fármaco opticamente puro, ou seja, sem a mistura com outro isômero óptico. A fórmula estrutural plana do ibuprofeno é:

![](/midia/enem/2023/q123/045ed5ac-600f-4d71-bc55-63a2f2804c13.webp)

Além do ibuprofeno, destacam-se também os princípios ativos a seguir, presentes em outros medicamentos para o alívio da dor:

![](/midia/enem/2023/q123/5b164bb7-d865-44cf-820a-1dc266d8effe.webp)

O princípio ativo que apresenta o mesmo tipo de isomeria espacial que o ibuprofeno é o(a)', 'E', 3.7763, 1.61245, 0.10238, NULL, 'palavras-chave'),
  -- Questão 124 · CN · Física · Mecânica: movimento e forças · H20
  (2023, 124, 2, NULL, 'CN', 'Física', 'Mecânica: movimento e forças', 20, 66259, 'Uma concessionária é responsável por um trecho de 480 quilômetros de uma rodovia. Nesse trecho, foram construídas 10 praças de pedágio, onde funcionários recebem os pagamentos nas cabines de cobrança. Também existe o serviço automático, em que os veículos providos de um dispositivo passam por uma cancela, que se abre automaticamente, evitando filas e diminuindo o tempo de viagem. Segundo a concessionária, o tempo médio para efetuar a passagem em uma cabine é de 3 minutos, e as velocidades máximas permitidas na rodovia são 100 km/h, para veículos leves, e 80 km/h, para veículos de grande porte.
Considere um carro e um caminhão viajando, ambos com velocidades constantes e iguais às máximas permitidas, e que somente o caminhão tenha o serviço automático de cobrança. Comparado ao caminhão, quantos minutos a menos o carro leva para percorrer toda a rodovia?', 'B', 2.34079, 1.00185, 0.23885, NULL, 'palavras-chave'),
  -- Questão 125 · CN · Biologia · Genética e biotecnologia · H13
  (2023, 125, 2, NULL, 'CN', 'Biologia', 'Genética e biotecnologia', 13, 64023, '**Pais com síndrome de Down**

A síndrome de Down é uma alteração genética associada à trissomia do cromossomo 21, ou seja, o indivíduo possui três cromossomos 21 e não um par, como é normal. Isso ocorre pela união de um gameta contendo um cromossomo 21 com um gameta possuidor de dois cromossomos 21. Embora, normalmente, as mulheres com a síndrome sejam estéreis, em 2008, no interior de São Paulo, uma delas deu à luz uma menina sem a síndrome de Down

MORENO, T. **Três anos após dar à luz, mãe portadora de síndrome de Down revela detalhes de seu dia a dia**. Disponível em: www.band.uol.com.br. Acesso em: 31 out. 2013 (adaptado).

Sabendo disso, um jovem casal, ambos com essa síndrome, procura um médico especialista para aconselhamento genético porque querem ter um bebê.
O médico informa ao casal que, com relação ao cromossomo 21, os zigotos formados serão', 'E', 1.81427, 1.4199, 0.25187, NULL, 'palavras-chave'),
  -- Questão 126 · CN · Química · Transformações e reações químicas · H2
  (2023, 126, 2, NULL, 'CN', 'Química', 'Transformações e reações químicas', 2, 87989, 'Para que uma molécula dê origem a um medicamento de administração oral, além de apresentar atividade farmacológica, deve ser capaz de atingir o local de ação. Para tanto, essa molécula não deve se degradar no estômago (onde o meio é fortemente ácido e há várias enzimas que reagem mediante catálise ácida), deve ser capaz de atravessar as membranas celulares e ser solúvel no plasma sanguíneo (sistema aquoso). Para os fármacos cujas estruturas são formadas por cadeias carbônicas longas contendo pelo menos um grupamento amino, um recurso tecnológico empregado é sua conversão no cloridrato correspondente. Essa conversão é representada, de forma genérica, pela equação química:

![](/midia/enem/2023/q126/b0c226d9-5944-4f6d-8b81-0fa0f9f7d511.webp)

O aumento da eficiência de circulação do fármaco no sangue, promovido por essa conversão, deve-se ao incremento de seu(sua)', 'C', 2.32351, 1.21005, 0.10449, NULL, 'palavras-chave'),
  -- Questão 127 · CN · Biologia · Citologia e bioquímica · H15
  (2023, 127, 2, NULL, 'CN', 'Biologia', 'Citologia e bioquímica', 15, 97813, '**Toxicidade do cianeto**

A produção de ATP depende do gradiente de prótons gerado pela cadeia respiratória. Nessas reações, os elétrons  
provenientes da oxidação do NADH em NAD+ percorrem a cadeia até chegarem à citocromo c oxidase reduzindo o  
Fe3+ a Fe2+. O oxigênio atua como aceptor final desses elétrons formando água. O cianeto é uma espécie química  
altamente tóxica que tem grande afinidade pelo Fe3+. Quando células são expostas ao cianeto, ele se liga ao sítio de  
Fe3+ da citocromo c oxidase, impedindo a sua conversão em Fe2+ e bloqueando a cadeia respiratória.

![](/midia/enem/2023/q127/97828514-9c7c-491c-9146-e4d8bf25778a.webp)

ALBERTS, B. et al. **Biologia molecular da célula**. Porto Alegre: Artmed, 2010 (adaptado).

Esse bloqueio aumenta a concentração celular de', 'C', 3.04923, 2.24438, 0.15941, NULL, 'palavras-chave'),
  -- Questão 128 · CN · Física · Ondas, óptica e radiação · H2
  (2023, 128, 2, NULL, 'CN', 'Física', 'Ondas, óptica e radiação', 2, 40724, 'É comum em viagens de avião sermos solicitados a desligar aparelhos cujo funcionamento envolva a emissão ou a recepção de ondas eletromagnéticas, como celulares. A justificativa dada para esse procedimento é, entre outras coisas, a necessidade de eliminar fontes de sinais eletromagnéticos que possam interferir nas comunicações, via rádio, dos pilotos com a torre de controle.

Essa interferência poderá ocorrer somente se as ondas emitidas pelo celular e as recebidas pelo rádio do avião', 'C', 1.87231, -0.45616, 0.19791, NULL, 'palavras-chave'),
  -- Questão 129 · CN · Química · Transformações e reações químicas · H10
  (2023, 129, 2, NULL, 'CN', 'Química', 'Transformações e reações químicas', 10, 60332, '## Terpenos com atividade inseticida: uma alternativa para o controle químico de insetos
O Aldrin é um inseticida agrícola organoclorado sintético de baixa polaridade, cuja estrutura molecular simétrica, de fórmula C12H8Cl6, está ilustrada na figura.Introduzido na agricultura a partir da década de 1950, esse composto apresenta alta persistência no meio ambiente e acumulação nos organismos, sendo danoso para a saúde.
![Descrição da ilustração: Estrutura química da molécula de Aldrin. Essa ilustração não foi descrita, pois suas informações não foram solicitadas para a resolução da questão.](/midia/enem/2023/q129/fileoutpart15.webp)


Um pesquisador coletou fluidos biológicos de indivíduos de uma população contaminada por esse inseticida agrícola. Ele analisou amostras de saliva, sangue, lágrima, urina e leite quanto à presença dessa substância.
Em qual dos fluidos o pesquisador provavelmente encontrou a maior concentração dessa substância?', 'E', 3.39558, 1.60649, 0.08851, NULL, 'palavras-chave'),
  -- Questão 130 · CN · Química · Materiais, ligações e propriedades · H12
  (2023, 130, 2, NULL, 'CN', 'Química', 'Materiais, ligações e propriedades', 12, 126604, 'Uma cafeteria adotou copos fabricados a partir de uma composição de 50% de plástico reciclado não biodegradável e 50% de casca de café. O copo é reutilizável e retornável, pois o material, semelhante a uma cerâmica, suporta a lavagem. Embora ele seja comercializado por um preço considerado alto quando comparado ao de um copo de plástico descartável, essa cafeteria possibilita aos clientes retornarem o copo sujo e levarem o café quente servido em outro copo já limpo e higienizado. O material desse copo oferece também o conforto de não esquentar na parte externa.

**Cafeteria adota copo reutilizável feito com casca de café.** Disponível em: www.gazetadopovo.com.br. Acesso em: 5 dez. 2019 (adaptado).

Quais duas vantagens esse copo apresenta em comparação ao copo descartável?', 'D', 3.09202, 0.32873, 0.1577, NULL, 'palavras-chave'),
  -- Questão 131 · CN · Química · Soluções, ácidos, bases e sais · H18
  (2023, 131, 2, NULL, 'CN', 'Química', 'Soluções, ácidos, bases e sais', 18, 117631, 'O consumo exagerado de refrigerantes é preocupante, pois contribui para o aumento de casos de obesidade e diabetes. Considere dois refrigerantes enlatados, um comum e um diet, e que ambos possuam a mesma quantidade de aditivos, exceto pela presença de açúcar. O refrigerante comum contém basicamente água carbonatada e grande quantidade de açúcar; já o refrigerante diet tem água carbonatada e adoçantes, cujas massas são muito pequenas.

CAVAGIS, A. D. M.; PEREIRA, E. A.; OLIVEIRA, L. C. Um método simples para avaliar o teor de sacarose e CO2 em refrigerantes. **Química Nova na Escola**, n. 3, ago. 2014 (adaptado).

Entre as duas versões apresentadas, o refrigerante comum possui', 'A', 1.50761, 0.49481, 0.17371, NULL, 'palavras-chave'),
  -- Questão 132 · CN · Física · Calor e termodinâmica · H21
  (2023, 132, 2, NULL, 'CN', 'Física', 'Calor e termodinâmica', 21, 83558, 'O manual de um automóvel alerta sobre os cuidados em relação à pressão do ar no interior dos pneus. Recomenda-se que a pressão seja verificada com os pneus frios (à temperatura ambiente). Um motorista, desatento a essa informação, realizou uma viagem longa sobre o asfalto quente e, em seguida, verificou que a pressão![](/midia/enem/2023/q132/99a53ed4-bbd2-4aa0-9301-ee4cd640a4b6.webp) no interior dos pneus não era a recomendada pelo fabricante. Na ocasião, a temperatura dos pneus era ![](/midia/enem/2023/q132/2367c9cb-2c1a-4b79-b582-86fc01088ff8.webp). Após um longo período em repouso, os pneus do carro atingiram a temperatura ambiente T. Durante o resfriamento, não há alteração no volume dos pneus e na quantidade de ar no seu interior. Considere o ar dos pneus um gás perfeito (também denominado gás ideal).

Durante o processo de resfriamento, os valores de pressão em relação à temperatura (P x T) são representados pelo gráfico:', 'E', 1.52403, 0.95966, 0.15221, NULL, 'palavras-chave'),
  -- Questão 133 · CN · Química · Química orgânica · H27
  (2023, 133, 2, NULL, 'CN', 'Química', 'Química orgânica', 27, 43890, 'O descarte de detergentes comuns nos esgotos domésticos ocasiona a formação de uma camada de espuma que impede a entrada de oxigênio na água. Os microrganismos que vivem nessas águas não são capazes de quebrar moléculas ramificadas, ocorrendo assim um desequilíbrio ambiental nos rios. A fórmula a seguir representa a estrutura química de um tensoativo presente na composição de um detergente não biodegradável.

![](/midia/enem/2023/q133/51c8e3c3-3a3f-4aec-ac94-b1ee4037a55f.webp)

**Tensoativo não biodegradável**

Qual modificação química na estrutura desse tensoativo o tornaria um detergente biodegradável?', 'E', 3.63689, 1.43988, 0.1836, NULL, 'palavras-chave'),
  -- Questão 134 · CN · Biologia · Citologia e bioquímica · H29
  (2023, 134, 2, NULL, 'CN', 'Biologia', 'Citologia e bioquímica', 29, 85436, '**Avaliação de substâncias genotóxicas**

O ensaio de micronúcleos é um teste de avaliação de genotoxicidade que associa a presença de micronúcleos (pequenos núcleos que aparecem próximo aos núcleos das células) com lesões genéticas. Os micronúcleos são fragmentos de DNA encapsulados, provenientes do fuso mitótico durante a divisão celular.

DIAS, V. M. **Micronúcleos em células tumorais**: biologia e implicações  
para a tumorigênese. Dissertação de Mestrado. USP, 2006 (adaptado).

Os micronúcleos se originam dos(as)', 'E', 1.56816, 1.75342, 0.18632, NULL, 'palavras-chave'),
  -- Questão 135 · CN · Física · Ondas, óptica e radiação · H19
  (2023, 135, 2, NULL, 'CN', 'Física', 'Ondas, óptica e radiação', 19, 26042, 'O petróleo é uma matéria-prima muito valiosa e métodos geofísicos são úteis na sua prospecção. É possível identificar a composição de materiais estratificados medindo-se a velocidade de propagação do som (onda mecânica) através deles. Considere que uma camada de 450 m de um líquido se encontra presa no subsolo entre duas camadas rochosas, conforme o esquema. Um pulso acústico (que gera uma vibração mecânica) é emitido a partir da superfície do solo, onde são posteriormente recebidas duas vibrações refletidas (ecos). A primeira corresponde à reflexão do pulso na interface superior do líquido com a camada rochosa. A segunda vibração deve-se à reflexão do pulso na interface inferior. O tempo entre a emissão do pulso e a chegada do primeiro eco é de 0,5 s. O segundo eco chega 1,1 s após a emissão do pulso

![](/midia/enem/2023/q135/11f4c343-9f23-4f60-a61f-10d4dbc2eb6c.webp)

A velocidade do som na camada líquida, em metro por segundo, é', 'D', 3.9865, 1.63479, 0.19026, NULL, 'palavras-chave'),
  -- Questão 136 · MT · Matemática · Geometria espacial · H8
  (2023, 136, 2, NULL, 'MT', 'Matemática', 'Geometria espacial', 8, 48324, 'Um artista plástico esculpe uma escultura a partir de um bloco de madeira de lei, em etapas. Inicialmente, esculpe um cone reto com 36 cm de altura e diâmetro da base medindo 18 cm. Em seguida, remove desse cone um cone menor, cujo diâmetro da base mede 6 cm, obtendo, assim, um tronco de cone, conforme ilustrado na figura.

![](/midia/enem/2023/q136/565c2d5a-96a0-4468-9bb1-2710707a40fd.webp)

Em seguida, perfura esse tronco de cone, removendo um cilindro reto, de diâmetro 6 cm, cujo eixo de simetria é o mesmo do cone original. Dessa forma, ao final, a escultura tem a forma de um tronco de cone com uma perfuração cilíndrica de base a base.  
O tipo de madeira utilizada para produzir essa escultura tem massa igual a 0,6 g por centímetro cúbico de volume. Utilize 3 como aproximação para π.

Qual é a massa, em grama, dessa escultura?', 'B', 2.09451, 2.44818, 0.25838, NULL, 'palavras-chave'),
  -- Questão 137 · MT · Matemática · Estatística · H27
  (2023, 137, 2, NULL, 'MT', 'Matemática', 'Estatística', 27, 31650, 'Os 100 funcionários de uma empresa estão distribuídos em dois setores: Produção e Administração.

Os funcionários de um mesmo setor recebem salários com valores iguais. O quadro apresenta a quantidade de funcionários por setor e seus respectivos salários.

![](/midia/enem/2023/q137/fc161c5c-10e9-46d8-a75d-09c59b21d5a4.webp)

A média dos salários dos 100 funcionários dessa empresa, em real, é', 'C', 3.33563, 1.08025, 0.20912, NULL, 'habilidade'),
  -- Questão 138 · MT · Matemática · Probabilidade · H30
  (2023, 138, 2, NULL, 'MT', 'Matemática', 'Probabilidade', 30, 141582, 'Visando atrair mais clientes, o gerente de uma loja anunciou uma promoção em que cada cliente que realizar uma compra pode ganhar um voucher para ser usado em sua próxima compra. Para ganhar seu voucher, o cliente precisa retirar, ao acaso, uma bolinha de dentro de cada uma das duas urnas A e B disponibilizadas pelo gerente, nas quais há apenas bolinhas pretas e brancas. Atualmente, a probabilidade de se escolher, ao acaso, uma bolinha preta na urna A é igual a 20% e a probabilidade de se escolher uma bolinha preta na urna B é 25%. Ganha o voucher o cliente que retirar duas bolinhas pretas, uma de cada urna.

Com o passar dos dias, o gerente percebeu que, para a promoção ser viável aos negócios, era preciso alterar a probabilidade de acerto do cliente sem alterar a regra da promoção. Para isso, resolveu alterar a quantidade de bolinhas brancas na urna B de forma que a probabilidade de um cliente ganhar o voucher passasse a ser menor ou igual a 1%. Sabe-se que a urna B tem 4 bolinhas pretas e que, em ambas as urnas, todas as bolinhas têm a mesma probabilidade de serem retiradas.

Qual é o número mínimo de bolinhas brancas que o gerente deve adicionar à urna B?', 'C', 1.46956, 2.91942, 0.24283, NULL, 'palavras-chave'),
  -- Questão 139 · MT · Matemática · Leitura de gráficos e tabelas · H24
  (2023, 139, 2, NULL, 'MT', 'Matemática', 'Leitura de gráficos e tabelas', 24, 141567, 'O gerente de uma fábrica pretende comparar a evolução das vendas de dois produtos similares (I e II). Para isso, passou a verificar o número de unidades vendidas de cada um desses produtos em cada mês. Os resultados dessa verificação, para os meses de abril a junho, são apresentados na tabela.

![](/midia/enem/2023/q139/abba5cb1-da9d-4899-bda7-97099ca51147.webp)

O gerente estava decidido a cessar a produção do produto II no mês seguinte àquele em que as vendas do produto I superassem as do produto II.  
Suponha que a variação na quantidade de unidades vendidas dos produtos I e II se manteve, mês a mês, como no período representado na tabela.

Em qual mês o produto II parou de ser produzido?', 'D', 1.18793, 1.75696, 0.15183, NULL, 'habilidade'),
  -- Questão 140 · MT · Matemática · Estatística · H27
  (2023, 140, 2, NULL, 'MT', 'Matemática', 'Estatística', 27, 98278, 'Uma empresa de transporte faz regularmente um levantamento do número de viagens realizadas durante o dia por todos os 160 motoristas cadastrados em seu aplicativo. Em um certo dia, foi gerado um relatório, por meio de um gráfico de barras, no qual se relacionaram a quantidade de motoristas com a quantidade de viagens realizadas até aquele instante do dia.

![](/midia/enem/2023/q140/846c1155-c9f0-48ad-a862-f9bf883c3935.webp)

Comparando os valores da média, da mediana e da moda da distribuição das quantidades de viagens realizadas pelos motoristas cadastrados nessa empresa, obtém-se', 'E', 1.71891, 2.19574, 0.08744, NULL, 'habilidade'),
  -- Questão 141 · MT · Matemática · Probabilidade · H28
  (2023, 141, 2, NULL, 'MT', 'Matemática', 'Probabilidade', 28, 14994, 'Qual a probabilidade de o vencedor do sorteio ser um estudante do terceiro ano?', 'E', 2.70307, 1.3682, 0.16099, NULL, 'palavras-chave'),
  -- Questão 142 · MT · Matemática · Grandezas, medidas e escalas · H14
  (2023, 142, 2, NULL, 'MT', 'Matemática', 'Grandezas, medidas e escalas', 14, 117634, 'Qual é a quantidade mínima de água, em litro, que cada morador, em média, deverá economizar por dia, de modo que o reservatório não fique sem água nos próximos 10 dias?', 'A', 3.29744, 2.42208, 0.14073, NULL, 'habilidade'),
  -- Questão 143 · MT · Matemática · Porcentagem e matemática financeira · H5
  (2023, 143, 2, NULL, 'MT', 'Matemática', 'Porcentagem e matemática financeira', 5, 111446, 'Em janeiro do ano passado, a direção de uma fábrica abriu uma creche para os filhos de seus funcionários, com 10 salas, cada uma com capacidade para atender 10 crianças a cada ano. As vagas são sorteadas entre os filhos dos funcionários inscritos, enquanto os não contemplados pelo sorteio formam uma lista de espera. No ano passado, a lista de espera teve 400 nomes e, neste ano, esse número cresceu 10%. A direção da fábrica realizou uma pesquisa e constatou que a lista de espera para o próximo ano terá a mesma quantidade de nomes da lista de espera deste ano. Decidiu, então, construir, ao longo desse ano, novas salas para a creche, também com capacidade de atendimento para 10 crianças cada, de modo que o número de nomes na lista de espera no próximo ano seja 25% menor que o deste ano.

O número mínimo de salas que deverão ser construídas é', 'B', 2.09757, 1.52611, 0.10674, NULL, 'palavras-chave'),
  -- Questão 144 · MT · Matemática · Grandezas, medidas e escalas · H12
  (2023, 144, 2, NULL, 'MT', 'Matemática', 'Grandezas, medidas e escalas', 12, 39385, 'A foto mostra a construção de uma cisterna destinada ao armazenamento de água. Uma cisterna como essa, na forma de cilindro circular reto com 3 m² de área da base, foi abastecida por um curso-d’água com vazão constante. O seu proprietário registrou a altura do nível da água no interior da cisterna durante o abastecimento em diferentes momentos de um mesmo dia, conforme o quadro.

![](/midia/enem/2023/q144/c606403f-fd10-4c02-8e46-736fece94b85.webp)

![](/midia/enem/2023/q144/2107cabc-64d0-4a1f-9eab-fa7dce0e9ac2.webp)

Disponível em: www.paraibamix.com. Acesso em: 3 dez. 2012.

Qual foi a vazão, em metro cúbico por hora, do curso-d’água que abasteceu a cisterna?', 'C', 2.28918, 2.23364, 0.23391, NULL, 'habilidade'),
  -- Questão 145 · MT · Matemática · Geometria plana · H9
  (2023, 145, 2, NULL, 'MT', 'Matemática', 'Geometria plana', 9, 125929, 'Num certo momento de um jogo digital, a tela apresenta a imagem representada na figura. O ponto Q1 representa a posição de um jogador que está com a bola, os pontos Q2, Q3, Q4 , Q5 e Q6  
também indicam posições de jogadores da mesma equipe, e os pontos A e B indicam os dois pés da trave mais próxima deles. No momento da partida retratado, o jogador Q1 tem a posse da bola, que será passada para um dos outros jogadores das posições Qn, n ∈ {2, 3, 4, 5, 6}, cujo ângulo AQnB tenha a mesma medida do ângulo AQ1 B.

![](/midia/enem/2023/q145/f338280e-33fe-4896-b296-cfb94ca78430.webp)

Qual é o jogador que receberá a bola?', 'B', 1.58702, 2.1908, 0.24232, NULL, 'habilidade'),
  -- Questão 146 · MT · Matemática · Aritmética e conjuntos numéricos · H4
  (2023, 146, 2, NULL, 'MT', 'Matemática', 'Aritmética e conjuntos numéricos', 4, 14410, '![](/midia/enem/2023/q146/74e0c851-b2af-410d-9f19-3348dd8f883a.webp)

Considere que os números colocados nos vértices do triângulo estejam em progressão aritmética de razão igual a 2.
Nas condições propostas, quais as possíveis soluções para as somas dos números que formam os lados do triângulo?', 'E', 2.38237, 1.88674, 0.10321, NULL, 'habilidade'),
  -- Questão 147 · MT · Matemática · Razão, proporção e regra de três · H16
  (2023, 147, 2, NULL, 'MT', 'Matemática', 'Razão, proporção e regra de três', 16, 16795, 'Alguns estudos comprovam que os carboidratos fornecem energia ao corpo, preservam as proteínas estruturais dos músculos durante a prática de atividade física e ainda dão força para o cérebro coordenar os movimentos, o que de fato tem impacto positivo no desenvolvimento do praticante. O ideal é consumir 1 grama de carboidrato para cada minuto de caminhada.
CIRINO, C. Boa pergunta: consumir carboidratos antes dos exercícios melhora o desempenho do atleta? Revista Saúde! É Vital, n. 330, nov. 2010 (adaptado).
Um casal realizará diariamente 30 minutos de caminhada, ingerindo, antes dessa atividade, a quantidade ideal de carboidratos recomendada. Para ter o consumo ideal apenas por meio do consumo de pão de fôrma integral, o casal planeja garantir o suprimento de pães para um período de 30 dias ininterruptos. Sabe-se que cada pacote desse pão vem com 18 fatias, e que cada uma delas tem 15 gramas de carboidratos.
A quantidade mínima de pacotes de pão de fôrma necessários para prover o suprimento a esse casal é', 'D', 1.05676, 1.98507, 0.08392, NULL, 'habilidade'),
  -- Questão 148 · MT · Matemática · Geometria plana · H9
  (2023, 148, 2, NULL, 'MT', 'Matemática', 'Geometria plana', 9, 141566, 'O mastro de uma bandeira foi instalado perpendicularmente ao solo em uma região plana. Devido aos fortes ventos, três cabos de aço, de mesmo comprimento, serão instalados para dar sustentação ao mastro. Cada cabo de aço ficará perfeitamente esticado, com uma extremidade num ponto P do mastro, a uma altura h do solo, e a outra extremidade, num ponto no chão, como mostra a figura.

![](/midia/enem/2023/q148/c6c6b6c4-3fba-4a68-99c6-014bb190c456.webp)

Os cabos de aço formam um ângulo a com o plano do chão. Por medida de segurança, há apenas três opções de instalação:
• opção I: h = 11 m e a = 30°
• opção II: h = 12 m e a = 45°
• opção III: h = 18 m e a = 60°
A opção a ser escolhida é aquela em que a medida dos cabos seja a menor possível.
Qual será a medida, em metro, de cada um dos cabos a serem instalados?', 'C', 2.25456, 2.26979, 0.24366, NULL, 'habilidade'),
  -- Questão 149 · MT · Matemática · Grandezas, medidas e escalas · H11
  (2023, 149, 2, NULL, 'MT', 'Matemática', 'Grandezas, medidas e escalas', 11, 125884, 'Um controlador de voo dispõe de um instrumento que descreve a altitude de uma aeronave em voo, em função da distância em solo. Essa distância em solo é a medida na horizontal entre o ponto de origem do voo até o ponto que representa a projeção ortogonal da posição da aeronave, em voo, no solo. Essas duas grandezas são dadas numa mesma unidade de medida.

A tela do instrumento representa proporcionalmente as dimensões reais das distâncias associadas ao voo. A figura apresenta a tela do instrumento depois de concluída a viagem de um avião, sendo a medida do lado de cada quadradinho da malha igual a 1 cm.

![](/midia/enem/2023/q149/a88a534d-3ee0-4b70-aba7-1b3e7c46b5f3.webp)

Essa tela apresenta os dados de um voo cuja maior altitude alcançada foi de 5 km.
A escala em que essa tela representa as medidas reais é', 'E', 3.44278, 1.55674, 0.09149, NULL, 'habilidade'),
  -- Questão 150 · MT · Matemática · Funções · H19
  (2023, 150, 2, NULL, 'MT', 'Matemática', 'Funções', 19, 117706, 'Dirigir após ingerir bebidas alcoólicas é uma atitude extremamente perigosa, uma vez que, a partir da primeira dose, a pessoa já começa a ter perda de sensibilidade de movimentos e de reflexos. Apesar de a eliminação e absorção do álcool depender de cada pessoa e de como o organismo consegue metabolizar a substância, ao final da primeira hora após a ingestão, a concentração de álcool (C) no sangue corresponde a aproximadamente 90% da quantidade (q) de álcool ingerida, e a eliminação total dessa concentração pode demorar até 12 horas.

Disponível em: http://g1.globo.com. Acesso em: 1 dez. 2018 (adaptado).

Nessas condições, ao final da primeira hora após a ingestão da quantidade q de álcool, a concentração C dessa substância no sangue é expressa algebricamente por', 'A', 2.26306, 1.45121, 0.23837, NULL, 'habilidade'),
  -- Questão 151 · MT · Matemática · Funções · H20
  (2023, 151, 2, NULL, 'MT', 'Matemática', 'Funções', 20, 141570, 'Um investidor iniciante observou o gráfico que apresenta a evolução dos valores de duas criptomoedas A e B em relação ao tempo.

![](/midia/enem/2023/q151/276495a3-e5f2-4e4c-83b0-3473512a5274.webp)

Durante horas consecutivas, esses valores foram observados em nove instantes, representados por horas exatas.

Em quantos desses instantes a criptomoeda A estava mais valorizada do que a criptomoeda B?', 'B', 1.79257, 0.86167, 0.17314, NULL, 'habilidade'),
  -- Questão 152 · MT · Matemática · Funções · H22
  (2023, 152, 2, NULL, 'MT', 'Matemática', 'Funções', 22, 86783, 'A exposição a alguns níveis sonoros pode causar lesões auditivas. Por isso, em uma indústria, são adotadas medidas preventivas de acordo com a máquina que o funcionário opera e o nível _N_ de intensidade do som, medido em decibel (dB), a que o operário é exposto, sendo ![](/midia/enem/2023/q152/30b0ee85-ac44-4eca-a7c9-54bd70f9c069.webp), _I_ a intensidade do som e ![](/midia/enem/2023/q152/40f43a4f-f8da-44a9-a02c-f20ba89a48ce.webp).

Disponível em: www.sofisica.com.br. Acesso em: 8 jul. 2015 (adaptado).

Quando o som é considerado baixo, ou seja, _N_ = 48 dB ou menos, deve ser utilizada a medida preventiva I. No caso de o som ser moderado, quando _N_ está no intervalo (48 dB, 55 dB), deve ser utilizada a medida preventiva II. Quando o som é moderado alto, que equivale a _N_ no intervalo (55 dB, 80 dB), a medida preventiva a ser usada é a III. Se _N_ estiver no intervalo (80 dB, 115 dB), quando o som é considerado alto, deve ser utilizada a medida preventiva IV. E se o som é considerado muito alto, com _N_ maior que 115 dB, deve-se utilizar a medida preventiva V.  
Uma nova máquina, com ![](/midia/enem/2023/q152/13f26008-1dcf-404f-b3cf-aae104a036c1.webp), foi adquirida e será classificada de acordo com o nível de ruído que produz.  
Considere 0,3 como aproximação para ![](/midia/enem/2023/q152/717fdd2f-5eef-48c9-9211-8f62bdb2639c.webp).

O funcionário que operará a nova máquina deverá adotar a medida preventiva', 'B', 3.58609, 3.00088, 0.19242, NULL, 'habilidade'),
  -- Questão 153 · MT · Matemática · Razão, proporção e regra de três · H17
  (2023, 153, 2, NULL, 'MT', 'Matemática', 'Razão, proporção e regra de três', 17, 125935, 'Um supermercado conta com cinco caixas disponíveis para pagamento. Foram instaladas telas que apresentam o tempo médio gasto por cada caixa para iniciar e finalizar o atendimento de cada cliente, e o número de pessoas presentes na fila de cada caixa em tempo real. Um cliente, na hora de passar sua compra, sabendo que cada um dos cinco caixas iniciará um novo atendimento naquele momento, pretende gastar o menor tempo possível de espera na fila. Ele observa que as telas apresentavam as informações a seguir.  
• Caixa I: atendimento 12 minutos, 5 pessoas na fila.  
• Caixa II: atendimento 6 minutos, 9 pessoas na fila.  
• Caixa III: atendimento 5 minutos, 6 pessoas na fila.  
• Caixa IV: atendimento 15 minutos, 2 pessoas na fila.  
• Caixa V: atendimento 9 minutos, 3 pessoas na fila.

Para alcançar seu objetivo, o cliente deverá escolher o caixa', 'E', 1.13247, 0.13877, 0.19155, NULL, 'habilidade'),
  -- Questão 154 · MT · Matemática · Geometria plana · H7
  (2023, 154, 2, NULL, 'MT', 'Matemática', 'Geometria plana', 7, 126028, 'As figuras pintadas no quadro da sala de estar de uma residência representam as silhuetas de parte das torres de um castelo e, ao fundo, a de uma lua cheia. A lua foi pintada na forma de um círculo, e o telhado da torre mais alta, na forma de triângulo equilátero, foi pintado sobrepondo parte da lua. O centro da lua coincide com um dos vértices do telhado da torre mais alta.

![](/midia/enem/2023/q154/d39268bf-82aa-4063-8bcf-dfdafa4a3aa8.webp)

Nesse quadro, a parte da lua escondida atrás da torre mais alta do castelo pode ser representada por um', 'B', 2.33037, 1.91643, 0.0839, NULL, 'habilidade'),
  -- Questão 155 · MT · Matemática · Geometria plana · H12
  (2023, 155, 2, NULL, 'MT', 'Matemática', 'Geometria plana', 12, 13725, 'Na planta baixa de um clube, a piscina é representada por um quadrado cuja área real mede 400 m². Ao redor dessa piscina, será construída uma calçada, de largura constante igual a 5 m.

![](/midia/enem/2023/q155/05746583-c107-4dd6-8a3b-7e7d0da99377.webp)

Qual é a medida da área, em metro quadrado, ocupada pela calçada?', 'D', 3.5851, 1.4869, 0.21903, NULL, 'palavras-chave'),
  -- Questão 156 · MT · Matemática · Funções · H20
  (2023, 156, 2, NULL, 'MT', 'Matemática', 'Funções', 20, 141513, 'Uma pessoa caminha por 30 minutos e utiliza um aplicativo instalado em seu celular para monitorar a variação da intensidade do sinal de internet recebido pelo aparelho durante o deslocamento. Chegando ao seu destino, o aplicativo forneceu este gráfico:

![](/midia/enem/2023/q156/e9e0b793-5535-48e6-87c6-5516e6d7c8cd.webp)

Por quantos minutos, durante essa caminhada, o celular dessa pessoa ficou sem receber sinal de internet?', 'A', 1.72676, 0.3783, 0.17229, NULL, 'habilidade'),
  -- Questão 157 · MT · Matemática · Estatística · H25
  (2023, 157, 2, NULL, 'MT', 'Matemática', 'Estatística', 25, 32176, 'Um professor, para promover a aprendizagem dos estudantes em estatística, propôs uma atividade. O objetivo era verificar o percentual de estudantes com massa corporal abaixo da média e altura acima da média de um grupo de estudantes. Para isso, usando uma balança e uma fita métrica, avaliou uma amostra de dez estudantes, anotando as medidas observadas. O gráfico apresenta a massa corporal, em quilograma, e a altura, em metro, obtidas na atividade

![](/midia/enem/2023/q157/13cfbc97-0034-4904-9100-ff5ca3f6504e.webp)

Após a coleta dos dados, os estudantes calcularam a média dos valores obtidos, referentes à massa corporal e à altura, obtendo, respectivamente, 80 kg e 1,65 m.

Qual é o percentual de estudantes dessa amostra com massa corporal abaixo da média e altura acima da média?', 'B', 2.26313, 1.23798, 0.16267, NULL, 'palavras-chave'),
  -- Questão 158 · MT · Matemática · Porcentagem e matemática financeira · H5
  (2023, 158, 2, NULL, 'MT', 'Matemática', 'Porcentagem e matemática financeira', 5, 117633, 'Um pescador tem um custo fixo diário de R$ 900,00 com combustível, iscas, manutenção de seu barco e outras pequenas despesas. Ele vende cada quilograma de peixe por R$ 5,00. Sua meta é obter um lucro mínimo de R$ 800,00 por dia. Sozinho, ele consegue, ao final de um dia de trabalho, pescar 180 kg de peixe, o que é suficiente apenas para cobrir o custo fixo diário. Portanto, precisa contratar ajudantes, pagando para cada um R$ 250,00 por dia de trabalho. Além desse valor, 4%dareceita obtida pela venda de peixe é repartida igualmente entre os ajudantes. Considerando o tamanho de seu barco, ele pode contratar até 5 ajudantes. Ele sabe que com um ajudante a pesca diária é de 300 kg e que, a partir do segundo ajudante contratado, aumenta-se em 100 kg a quantidade de peixe pescada por ajudante em um dia de trabalho.

A quantidade mínima de ajudantes que esse pescador precisa contratar para conseguir o lucro diário pretendido é', 'D', 1.37105, 2.55621, 0.17151, NULL, 'palavras-chave'),
  -- Questão 159 · MT · Matemática · Funções · H23
  (2023, 159, 2, NULL, 'MT', 'Matemática', 'Funções', 23, 125977, 'Um agricultor é informado sobre um método de proteção para sua lavoura que consiste em inserir larvas específicas, de rápida reprodução. A reprodução dessas larvas faz com que sua população multiplique-se por 10 a cada 3 dias e, para evitar eventuais desequilíbrios, é possível cessar essa reprodução aplicando-se um produto X. O agricultor decide iniciar esse método com 100 larvas e dispõe de 5 litros do produto X, cuja aplicação recomendada é de exatamente 1 litro para cada população de 200 000 larvas. A quantidade total do produto X de que ele dispõe deverá ser aplicada de uma única vez.

Quantos dias após iniciado esse método o agricultor deverá aplicar o produto X?', 'D', 2.04085, 1.27709, 0.27067, NULL, 'habilidade'),
  -- Questão 160 · MT · Matemática · Probabilidade · H29
  (2023, 160, 2, NULL, 'MT', 'Matemática', 'Probabilidade', 29, 141540, 'Ao realizar o cadastro em um aplicativo de investimentos, foi solicitado ao usuário que criasse uma senha, sendo permitido o uso somente dos seguintes caracteres:

• algarismos de 0 a 9;

• 26 letras minúsculas do alfabeto;

• 26 letras maiúsculas do alfabeto;

• 6 caracteres especiais !, @, #, $, \*, &.

Três tipos de estruturas para senha foram apresentadas ao usuário:

• tipo I: formada por quaisquer quatro caracteres distintos, escolhidos dentre os permitidos;

• tipo II: formada por cinco caracteres distintos, iniciando por três letras, seguidas por um algarismo e, ao final, um caractere especial;

• tipo III: formada por seis caracteres distintos, iniciando por duas letras, seguidas por dois algarismos e, ao final, dois caracteres especiais.

Considere ![](/midia/enem/2023/q160/a2d565c2-f39f-4b43-b261-087e349850fe.webp) as probabilidades de se descobrirem ao acaso, na primeira tentativa, as senhas dos tipos I, II e III, respectivamente.

Nessas condições, o tipo de senha que apresenta a menor probabilidade de ser descoberta ao acaso, na primeira tentativa, é o', 'A', 2.11162, 2.38012, 0.17296, NULL, 'palavras-chave'),
  -- Questão 161 · MT · Matemática · Porcentagem e matemática financeira · H17
  (2023, 161, 2, NULL, 'MT', 'Matemática', 'Porcentagem e matemática financeira', 17, 86360, 'Uma loja vende seus produtos de duas formas: à vista ou financiado em três parcelas mensais iguais. Para definir o valor dessas parcelas nas vendas financiadas, a loja aumenta em 20% o valor do produto à vista e divide esse novo valor por 3. A primeira parcela deve ser paga no ato da compra, e as duas últimas, em 30 e 60 dias após a compra.

Um cliente da loja decidiu comprar, de forma financiada, um produto cujo valor à vista é R$ 1 500,00.

Utilize 5,29 como aproximação para 28.

A taxa mensal de juros compostos praticada nesse financiamento é de', 'D', NULL, NULL, NULL, 'Parâmetros não convergiram na calibração: item desconsiderado pelo INEP no cálculo da nota', 'palavras-chave'),
  -- Questão 162 · MT · Matemática · Funções · H19
  (2023, 162, 2, NULL, 'MT', 'Matemática', 'Funções', 19, 27119, 'Para concretar a laje de sua residência, uma pessoa contratou uma construtora. Tal empresa informa que o preço _y_ do concreto bombeado é composto de duas partes: uma fixa, chamada de taxa de bombeamento, e uma variável, que depende do volume _x_ de concreto utilizado. Sabe-se que a taxa de bombeamento custa R$ 500,00 e que o metro cúbico do concreto bombeado é de R$ 250,00.

A expressão que representa o preço y em função do volume x, em metro cúbico, é', 'D', 2.99818, 0.86032, 0.22079, NULL, 'habilidade'),
  -- Questão 163 · MT · Matemática · Geometria espacial · H6
  (2023, 163, 2, NULL, 'MT', 'Matemática', 'Geometria espacial', 6, 125902, 'Uma empresa de segurança domiciliar oferece o serviço de patrulha noturna, no qual vigilantes em motocicletas fazem o monitoramento periódico de residências. A empresa conta com uma base, de onde acompanha o trajeto realizado pelos vigilantes durante as patrulhas e orienta o deslocamento de equipes de reforço quando necessário. Numa patrulha rotineira, sem ocorrências, um vigilante conduziu sua motocicleta a uma velocidade constante durante todo o itinerário estabelecido, levando 30 minutos para conclusão. De acordo com os registros do GPS alocado na motocicleta, a distância da posição do vigilante à base, ao longo do tempo de realização do trajeto, é descrita pelo gráfico.

![](/midia/enem/2023/q163/ff0caefb-56e7-4c17-bae7-b65b91037e9c.webp)

A vista superior da trajetória realizada pelo vigilante durante a patrulha registrada no gráfico é descrita pela representação', 'A', 2.40824, 2.57722, 0.04513, NULL, 'palavras-chave'),
  -- Questão 164 · MT · Matemática · Leitura de gráficos e tabelas · H26
  (2023, 164, 2, NULL, 'MT', 'Matemática', 'Leitura de gráficos e tabelas', 26, 14887, 'O gráfico expõe alguns números da gripe A-H1N1. Entre as categorias que estão em processo de imunização, uma já está completamente imunizada, a dos trabalhadores da saúde.

![](/midia/enem/2023/q164/194cf28a-b40d-493d-b106-8f71aee57f51.webp)

Época, 26 abr. 2010 (adaptado).

De acordo com o gráfico, entre as demais categorias, a que está mais exposta ao vírus da gripe A-H1N1 é a categoria de', NULL, NULL, NULL, NULL, 'Item anulado pedagogicamente pelo INEP', 'habilidade'),
  -- Questão 165 · MT · Matemática · Geometria plana · H8
  (2023, 165, 2, NULL, 'MT', 'Matemática', 'Geometria plana', 8, 28932, 'A figura representa uma escada com três degraus, construída em concreto maciço, com suas medidas especificadas.

![](/midia/enem/2023/q165/bf369224-eb93-4bba-98c4-ff7d1e17df36.webp)

Nessa escada, pisos e espelhos têm formato retangular, e as paredes laterais têm formato de um polígono cujos lados adjacentes são perpendiculares. Pisos, espelhos e paredes laterais serão revestidos em cerâmica.

A área a ser revestida em cerâmica, em metro quadrado, mede', 'E', 2.39434, 1.98395, 0.11508, NULL, 'habilidade'),
  -- Questão 166 · MT · Matemática · Leitura de gráficos e tabelas · H26
  (2023, 166, 2, NULL, 'MT', 'Matemática', 'Leitura de gráficos e tabelas', 26, 81946, 'Uma pessoa pratica quatro atividades físicas — caminhar, correr, andar de bicicleta e jogar futebol — como parte de seu programa de emagrecimento. Essas atividades são praticadas semanalmente de acordo com o quadro, que apresenta o número de horas diárias por atividade.

![](/midia/enem/2023/q166/80863c14-e426-4ae6-9ff0-03f5b3c71160.webp)

Ela deseja comemorar seu aniversário e escolhe o dia da semana em que o gasto calórico com as atividades físicas  praticadas for o maior. Para tanto, considera que os valores dos gastos calóricos das atividades por hora (cal/h) são os seguintes:

![](/midia/enem/2023/q166/e3d70b62-2929-4694-ba58-cf45c0ac1374.webp)

O dia da semana em que será comemorado o aniversário é', 'C', 1.52639, 1.16539, 0.05545, NULL, 'habilidade'),
  -- Questão 167 · MT · Matemática · Porcentagem e matemática financeira · H18
  (2023, 167, 2, NULL, 'MT', 'Matemática', 'Porcentagem e matemática financeira', 18, 27330, 'A cada bimestre, a diretora de uma escola compra uma quantidade de folhas de papel ofício proporcional ao número de alunos matriculados. No bimestre passado, ela comprou 6 000 folhas para serem utilizadas pelos 1 200 alunos matriculados. Neste bimestre, alguns alunos cancelaram suas matrículas e a escola tem, agora, 1 150 alunos. A diretora só pode gastar R$ 220,00 nessa compra, e sabe que o fornecedor da escola vende as folhas de papel ofício em embalagens de 100 unidades a R$ 4,00 a embalagem. Assim, será preciso convencer o fornecedor a dar um desconto à escola, de modo que seja possível comprar a quantidade total de papel ofício necessária para o bimestre.

O desconto necessário no preço final da compra, em porcentagem, pertence ao intervalo', 'A', 1.94836, 1.9392, 0.17138, NULL, 'palavras-chave'),
  -- Questão 168 · MT · Matemática · Probabilidade · H28
  (2023, 168, 2, NULL, 'MT', 'Matemática', 'Probabilidade', 28, 24523, 'Em um colégio público, a admissão no primeiro ano se dá por sorteio. Neste ano há 55 candidatos, cujas inscrições são numeradas de 01 a 55. O sorteio de cada número de inscrição será realizado em etapas, utilizando-se duas urnas. Da primeira urna será sorteada uma bola, dentre bolas numeradas de 0 a 9, que representará o algarismo das unidades do número de inscrição a ser sorteado e, em seguida, da segunda urna, será sorteada uma bola para representar o algarismo das dezenas desse número. Depois do primeiro sorteio, e antes de se sortear o algarismo das dezenas, as bolas que estarão presentes na segunda urna serão apenas aquelas cujos números formam, com o algarismo já sorteado, um número de 01 a 55.

As probabilidades de os candidatos de inscrição número 50 e 02 serem sorteados são, respectivamente,', 'A', 2.68656, 2.50464, 0.12713, NULL, 'palavras-chave'),
  -- Questão 169 · MT · Matemática · Aritmética e conjuntos numéricos · H2
  (2023, 169, 2, NULL, 'MT', 'Matemática', 'Aritmética e conjuntos numéricos', 2, 81743, 'O esquema mostra como a intensidade luminosa decresce com o aumento da profundidade em um rio, sendo ![](/midia/enem/2023/q169/76239f15-d46d-4067-bb38-bb40ca2f87c0.webp) a intensidade na sua superfície.

![](/midia/enem/2023/q169/3af229c8-e385-4ca2-891a-22bdf6b2d593.webp)

Considere que a intensidade luminosa diminui, a cada metro acrescido na profundidade, segundo o mesmo padrão do esquema.

A intensidade luminosa correspondente à profundidade de 6 m é igual a', 'D', 1.72431, 0.7783, 0.18886, NULL, 'habilidade'),
  -- Questão 170 · MT · Matemática · Funções · H22
  (2023, 170, 2, NULL, 'MT', 'Matemática', 'Funções', 22, 37441, 'Analisando as vendas de uma empresa, o gerente concluiu que o montante diário arrecadado, em milhar de real, poderia ser calculado pela expressão ![](/midia/enem/2023/q170/369b24e4-258e-4faf-b7df-0c2e3da3c22a.webp) , em que os valores de x representam os dias do mês, variando de 1 a 30.

Um dos fatores para avaliar o desempenho mensal da empresa é verificar qual é o menor montante diário ![](/midia/enem/2023/q170/b158b079-eaf5-4f8c-84b1-99db8076a950.webp) arrecadado ao longo do mês e classificar o desempenho conforme as categorias apresentadas a seguir, em que as quantidades estão expressas em milhar de real.

![](/midia/enem/2023/q170/e7404490-a2b4-46e1-b1e6-3a8c828050fe.webp)

No caso analisado, qual seria a classificação do desempenho da empresa?', 'D', 3.01304, 2.67185, 0.08455, NULL, 'habilidade'),
  -- Questão 171 · MT · Matemática · Aritmética e conjuntos numéricos · H3
  (2023, 171, 2, NULL, 'MT', 'Matemática', 'Aritmética e conjuntos numéricos', 3, 84857, 'O calendário maia apresenta duas contagens simultâneas de anos, o chamado ano Tzolkim, composto por 260 dias e que determinava o calendário religioso, e o ano Haab, composto por 365 dias e que determinava o calendário agrícola. Um historiador encontrou evidências de que gerações de uma mesma família governaram certa comunidade maia pelo período de 20 ciclos, sendo cada ciclo formado por 52 anos Haab.

Disponível em: www.suapesquisa.com. Acesso em: 20 ago. 2014.

De acordo com as informações fornecidas, durante quantos anos Tzolkim aquela comunidade maia foi governada por tal família?', 'C', 2.39559, 1.53865, 0.11866, NULL, 'habilidade'),
  -- Questão 172 · MT · Matemática · Geometria plana · H13
  (2023, 172, 2, NULL, 'MT', 'Matemática', 'Geometria plana', 13, 125888, 'Sejam _a_, _b_ e _c_ as medidas dos lados de um triângulo retângulo, tendo a como medida da hipotenusa. Esses valores _a_, _b_ e _c_ são, respectivamente, os diâmetros dos círculos _C1_ , _C2_ e _C3_, como apresentados na figura.

![](/midia/enem/2023/q172/dcdd2743-6ad6-44e8-94ae-d2adec3a3400.webp)

Observe que essa construção assegura, pelo teorema de Pitágoras, que área (C1) = área (C2) + área (C3).

Um professor de matemática era conhecedor dessa construção e, confraternizando com dois amigos em uma pizzaria onde são vendidas pizzas somente em formato de círculo, lançou um desafio: mesmo sem usar um instrumento de medição, poderia afirmar com certeza se a área do círculo correspondente à pizza que ele pedisse era maior, igual ou menor do que a soma das áreas das pizzas dos dois amigos. Assim, foram pedidas três pizzas. O professor as dividiu ao meio e formou um triângulo com os diâmetros das pizzas, conforme indicado na figura.

![](/midia/enem/2023/q172/8bd02f79-d5fb-4b8d-9321-c57434be3374.webp)

A partir da medida do ângulo a, o professor afirmou que a área de sua pizza é maior do que a soma das áreas das outras duas pizzas.

A área da pizza do professor de matemática é maior do que a soma das áreas das outras duas pizzas, pois', 'C', 2.2107, 2.37234, 0.31768, NULL, 'palavras-chave'),
  -- Questão 173 · MT · Matemática · Grandezas, medidas e escalas · H10
  (2023, 173, 2, NULL, 'MT', 'Matemática', 'Grandezas, medidas e escalas', 10, 125933, 'Entre maratonistas, um parâmetro utilizado é o de economia de corrida (EC). O valor desse parâmetro é calculado pela razão entre o consumo de oxigênio, em mililitro (mL) por minuto (min), e a massa, em quilograma (kg), do atleta correndo a uma velocidade constante.

Disponível em: www.treinamentoonline.com.br. Acesso em: 23 out. 2019 (adaptado).

Um maratonista, visando melhorar sua performance, auxiliado por um médico, mensura o seu consumo de oxigênio por minuto a velocidade constante. Com base nesse consumo e na massa do atleta, o médico calcula o EC do atleta.
A unidade de medida da grandeza descrita pelo parâmetro EC é', 'B', 2.60187, 2.11188, 0.26394, NULL, 'habilidade'),
  -- Questão 174 · MT · Matemática · Geometria plana · H6
  (2023, 174, 2, NULL, 'MT', 'Matemática', 'Geometria plana', 6, 126039, 'Uma pessoa comprou um ingresso para o cinema em cuja entrada está afixado um mapa com a representação bidimensional do posicionamento das poltronas, conforme a figura. Essa pessoa, após consultar o mapa, começou a subir uma das escadas e parou na posição indicada pela estrela, direcionada para o norte. Ela conferiu seu bilhete e observou que, para encontrar sua poltrona, deveria partir do ponto onde estava, continuar subindo a escada na direção norte por mais quatro fileiras e olhar à sua direita, e sua poltrona será a terceira.
![Descrição do mapa: Mapa de uma sala de cinema. No mapa, há um rosa dos ventos que indica o oeste à esquerda, o norte para cima, o leste à direita e o sul para baixo. À frente das poltronas está localizada a tela; as poltronas estão posicionadas em colunas, numeradas de 1 a 12 e em fileiras nomeadas de A a J. As colunas das poltronas estão posicionadas, da esquerda para a direita, da seguinte maneira: 1, 2 e 3; escada; 4, 5, 6, 7, 8 e 9; escada; 10, 11 e 12. As fileiras estão nomeadas, de baixo para cima, da seguinte maneira: A, B, C, D, E, F, G, H, I e J. A entrada está localizada à esquerda da tela e a estrela está localizada na escada que se encontra entre as colunas 3 e 4 na altura da fileira E.](/midia/enem/2023/q174/fileoutpart42.webp)


Nesse cinema, as poltronas são identificadas por uma letra, que indica a fileira, e um número, que fornece a posição da poltrona na fileira, respectivamente.
A poltrona dessa pessoa é a identificada por', 'E', 1.55327, -0.28917, 0.18185, NULL, 'habilidade'),
  -- Questão 175 · MT · Matemática · Funções · H21
  (2023, 175, 2, NULL, 'MT', 'Matemática', 'Funções', 21, 85504, 'O metrô de um município oferece dois tipos de tíquetes com colorações diferentes, azul e vermelha, sendo vendidos em cartelas, cada qual com nove tíquetes da mesma cor e mesmo valor unitário. Duas cartelas de tíquetes azuis e uma cartela de tíquetes vermelhos são vendidas por R$ 32,40. Sabe-se que o preço de um tíquete azul menos o preço de um tíquete vermelho é igual ao preço de um tíquete vermelho mais cinco centavos.

Qual o preço, em real, de uma cartela de tíquetes vermelhos?', 'B', 2.21375, 1.82985, 0.15414, NULL, 'habilidade'),
  -- Questão 176 · MT · Matemática · Aritmética e conjuntos numéricos · H2
  (2023, 176, 2, NULL, 'MT', 'Matemática', 'Aritmética e conjuntos numéricos', 2, 81742, 'Os números figurados pentagonais provavelmente foram introduzidos pelos pitagóricos por volta do século V a.C. As figuras ilustram como obter os seis primeiros deles, sendo os demais obtidos seguindo o mesmo padrão geométrico.

![](/midia/enem/2023/q176/d21e916b-a5fc-441e-b782-d2d4aca3522b.webp)

O oitavo número pentagonal é', 'E', 1.63418, 1.34475, 0.13956, NULL, 'habilidade'),
  -- Questão 177 · MT · Matemática · Razão, proporção e regra de três · H15
  (2023, 177, 2, NULL, 'MT', 'Matemática', 'Razão, proporção e regra de três', 15, 14389, 'A figura ilustra uma roda-gigante no exato instante em que a cadeira onde se encontra a pessoa P está no ponto mais alto dessa roda-gigante.

![](/midia/enem/2023/q177/27c49bd5-ad8c-450c-9f56-970b9ca9c53c.webp)

Com o passar do tempo, à medida que a roda-gigante gira, com velocidade angular constante e no sentido horário, a altura da cadeira onde se encontra a pessoa P, em relação ao solo, vai se alterando.

O gráfico que melhor representa a variação dessa altura, em função do tempo, contado a partir do instante em que a cadeira da pessoa P se encontra na posição mais alta da roda-gigante, é', 'A', 0.96035, 1.52433, 0.14823, NULL, 'habilidade'),
  -- Questão 178 · MT · Matemática · Razão, proporção e regra de três · H15
  (2023, 178, 2, NULL, 'MT', 'Matemática', 'Razão, proporção e regra de três', 15, 111754, 'Estudantes trabalhando com robótica criaram uma “torneira inteligente” que automatiza sua abertura e seu fechamento durante a limpeza das mãos. A tecnologia funciona da seguinte forma: ao se colocarem as mãos sob a torneira, ela libera água durante 3 segundos para que a pessoa possa molhá-las. Em seguida, interrompe o fornecimento de água por 5 segundos, enquanto a pessoa ensaboa suas mãos, e finaliza o ciclo liberando água para o enxágue por mais 3 segundos. Considere o tempo (_t_), em segundo, contado a partir do instante em que se inicia o ciclo. A vazão de água nessa torneira é constante.

Um esboço de gráfico que descreve o volume de água acumulado, em litro, liberado por essa torneira durante um ciclo de lavagem das mãos, em função do tempo (t), em segundo, é', 'B', 2.95569, 2.84307, 0.24511, NULL, 'habilidade'),
  -- Questão 179 · MT · Matemática · Aritmética e conjuntos numéricos · H1
  (2023, 179, 2, NULL, 'MT', 'Matemática', 'Aritmética e conjuntos numéricos', 1, 14366, 'As características culturais variam de povo para povo. Há notícias de um povo que possuía formas de contar diferentes das nossas, como indicado no quadrinho a seguir.

![](/midia/enem/2023/q179/d2b83dd3-33ef-40d6-944a-b98d17f6411b.webp)

Segundo o padrão de contagem indicado na figura, as representações dos numerais cinco e sete, nessa cultura, devem ser, respectivamente,', 'C', 1.52531, 0.63295, 0.18496, NULL, 'habilidade'),
  -- Questão 180 · MT · Matemática · Estatística · H30
  (2023, 180, 2, NULL, 'MT', 'Matemática', 'Estatística', 30, 125969, 'Um tipo de semente necessita de bastante água nos dois primeiros meses após o plantio. Um produtor pretende estabelecer o melhor momento para o plantio desse tipo de semente, nos meses de outubro a março. Após consultar a previsão do índice mensal de precipitação de chuva (ImPC) da região onde ocorrerá o plantio, para o período chuvoso de 2020-2021, ele obteve os seguintes dados:  
• outubro/2020: ImPC = 250 mm;  
• novembro/2020: ImPC = 150 mm;  
• dezembro/2020: ImPC = 200 mm;  
• janeiro/2021: ImPC = 450 mm;  
• fevereiro/2021: ImPC = 100 mm;  
• março/2021: ImPC = 200 mm.

Com base nessas previsões, ele precisa escolher dois meses consecutivos em que a média mensal de precipitação seja a maior possível.

No início de qual desses meses o produtor deverá plantar esse tipo de semente?', 'C', 1.78452, 0.74313, 0.18879, NULL, 'habilidade')
) AS v(ano, numero, dia, lingua, area, disciplina, conteudo, habilidade,
       codigo_item, enunciado, gabarito, tri_a, tri_b, tri_c, motivo, metodo)
JOIN area a ON a.sigla = v.area
JOIN disciplina d ON d.area_id = a.id AND d.nome = v.disciplina
JOIN conteudo c ON c.disciplina_id = d.id AND c.nome = v.conteudo
JOIN habilidade h ON h.area_id = a.id AND h.codigo = v.habilidade
ON CONFLICT DO NOTHING;

-- Alternativas (925)
INSERT INTO alternativa (questao_id, letra, texto)
SELECT q.id, v.letra, v.texto
FROM (VALUES
  (2023, 1, 'espanhol', 'A', 'olhar diferenciado para com o outro gera mudanças.'),
  (2023, 1, 'espanhol', 'B', 'estudante com dislexia apresenta um tom questionador.'),
  (2023, 1, 'espanhol', 'C', 'abordagem para lidar com a dislexia é pautada na disciplina.'),
  (2023, 1, 'espanhol', 'D', 'contato com os pais prejudica o acompanhamento da dislexia.'),
  (2023, 1, 'espanhol', 'E', 'mudança de interesses ocorre na transição da infância para a vida adulta.'),
  (2023, 1, 'ingles', 'A', 'os lixões precisam de ampliação.'),
  (2023, 1, 'ingles', 'B', 'o desperdício degrada o ambiente.'),
  (2023, 1, 'ingles', 'C', 'os mercados doam alimentos perecíveis.'),
  (2023, 1, 'ingles', 'D', 'a desnutrição compromete o raciocínio.'),
  (2023, 1, 'ingles', 'E', 'as residências carecem de refrigeradores.'),
  (2023, 2, 'espanhol', 'A', 'Advérbios como "rotundamente" e "categóricamente".'),
  (2023, 2, 'espanhol', 'B', 'Verbos reflexivos como "me niego" e "me acepto".'),
  (2023, 2, 'espanhol', 'C', 'Adjetivos como "grande" e "hermosa".'),
  (2023, 2, 'espanhol', 'D', 'Substantivos como "sangre" e "piel".'),
  (2023, 2, 'espanhol', 'E', 'Adjetivos possessivos como "mi" e "mis".'),
  (2023, 2, 'ingles', 'A', 'medo da morte.'),
  (2023, 2, 'ingles', 'B', 'ideia de conexão.'),
  (2023, 2, 'ingles', 'C', 'conceito de solidão.'),
  (2023, 2, 'ingles', 'D', 'risco de devastação.'),
  (2023, 2, 'ingles', 'E', 'necessidade de empatia.'),
  (2023, 3, 'espanhol', 'A', 'Característica amistosa do povo espanhol.'),
  (2023, 3, 'espanhol', 'B', 'Beleza das paisagens naturais da Espanha.'),
  (2023, 3, 'espanhol', 'C', 'Variedade de pratos na gastronomia espanhola.'),
  (2023, 3, 'espanhol', 'D', 'Relação entre os sentidos do paladar e do olfato na gastronomia.'),
  (2023, 3, 'espanhol', 'E', 'Gastronomia como representação da identidade cultural de um povo.'),
  (2023, 3, 'ingles', 'A', 'risco de choques culturais.'),
  (2023, 3, 'ingles', 'B', 'impacto do ensino de história.'),
  (2023, 3, 'ingles', 'C', 'importância da luta ambiental.'),
  (2023, 3, 'ingles', 'D', 'existência de experiências plurais.'),
  (2023, 3, 'ingles', 'E', 'necessidade de capacitação profissional.'),
  (2023, 4, 'espanhol', 'A', 'Amadurece tardiamente.'),
  (2023, 4, 'espanhol', 'B', 'Busca mascarar a verdade.'),
  (2023, 4, 'espanhol', 'C', 'Rejeita questionamentos alheios.'),
  (2023, 4, 'espanhol', 'D', 'Aproxima-se de pessoas indefesas.'),
  (2023, 4, 'espanhol', 'E', 'Faz-se presente de forma controladora.'),
  (2023, 4, 'ingles', 'A', 'convergência linguístico-cultural.'),
  (2023, 4, 'ingles', 'B', 'característica histórico-cultural.'),
  (2023, 4, 'ingles', 'C', 'tendência estilístico-literária.'),
  (2023, 4, 'ingles', 'D', 'discriminação cultural.'),
  (2023, 4, 'ingles', 'E', 'censura musical.'),
  (2023, 5, 'espanhol', 'A', 'Indignação diante do desrespeito à diversidade.'),
  (2023, 5, 'espanhol', 'B', 'Violência característica das grandes metrópoles.'),
  (2023, 5, 'espanhol', 'C', 'Preconceito da sociedade com relação ao misticismo.'),
  (2023, 5, 'espanhol', 'D', 'Descuido da população com os sonhos dos imigrantes.'),
  (2023, 5, 'espanhol', 'E', 'Falta de segurança existente no transporte público urbano.'),
  (2023, 5, 'ingles', 'A', 'criticar um padrão de vestimenta.'),
  (2023, 5, 'ingles', 'B', 'destacar a falta de diversidade.'),
  (2023, 5, 'ingles', 'C', 'indicar um modo de interação.'),
  (2023, 5, 'ingles', 'D', 'elogiar um modelo de organização.'),
  (2023, 5, 'ingles', 'E', 'salientar o espírito de cooperação.'),
  (2023, 6, NULL, 'A', 'Unificação do lema anterior ao atual.'),
  (2023, 6, NULL, 'B', 'Aproximação entre o lema olímpico e o COI.'),
  (2023, 6, NULL, 'C', 'Junção do lema olímpico com os princípios esportivos.'),
  (2023, 6, NULL, 'D', 'Associação entre o lema olímpico e a cooperatividade.'),
  (2023, 6, NULL, 'E', 'Vinculação entre o lema olímpico e os eventos atléticos.'),
  (2023, 7, NULL, 'A', 'Revelam as marcas da violência de raça e de gênero na construção da identidade.'),
  (2023, 7, NULL, 'B', 'Questionam o pioneirismo do estado do Ceará no enfrentamento à escravidão.'),
  (2023, 7, NULL, 'C', 'Reproduzem padrões estéticos em busca da valorização da autoestima feminina.'),
  (2023, 7, NULL, 'D', 'Sugerem uma atmosfera onírica alinhada ao desejo de resgate da espiritualidade.'),
  (2023, 7, NULL, 'E', 'Mimetizam, na paisagem, os corpos transformados pela violência da escravidão.'),
  (2023, 8, NULL, 'A', 'À dificuldade de consolidação da literatura brasileira em outros países.'),
  (2023, 8, NULL, 'B', 'Aos diferentes graus de instrução formal entre os falantes de língua portuguesa.'),
  (2023, 8, NULL, 'C', 'À existência de uma língua ideal que alguns falantes lusitanos creem ser a falada em Portugal.'),
  (2023, 8, NULL, 'D', 'Ao intercâmbio cultural que ocorre entre os povos dos diferentes países de língua portuguesa.'),
  (2023, 8, NULL, 'E', 'À distância territorial entre os falantes do português que vivem em Portugal e no Brasil.'),
  (2023, 9, NULL, 'A', 'Velocidade de circulação das notícias.'),
  (2023, 9, NULL, 'B', 'Nível de letramento da população marginalizada.'),
  (2023, 9, NULL, 'C', 'Poder de censura por parte dos serviços públicos.'),
  (2023, 9, NULL, 'D', 'Legitimidade da voz dos representantes da nobreza.'),
  (2023, 9, NULL, 'E', 'Diversidade dos meios disponíveis em uma época histórica.'),
  (2023, 10, NULL, 'A', 'Controle da atuação dos profissionais de TI.'),
  (2023, 10, NULL, 'B', 'Desenvolvimento de tecnologias como os "trolls".'),
  (2023, 10, NULL, 'C', 'Flexibilização dos turnos de trabalho dos controladores.'),
  (2023, 10, NULL, 'D', 'Necessidade de regulamentação do funcionamento dos "bots"'),
  (2023, 10, NULL, 'E', 'Identificação de padrões de disseminação de informações inverídicas.'),
  (2023, 11, NULL, 'A', 'Enumerar as causas determinantes da violência no trânsito.'),
  (2023, 11, NULL, 'B', 'Contextualizar a campanha de advertência no cenário mundial.'),
  (2023, 11, NULL, 'C', 'Divulgar dados numéricos alarmantes sobre acidentes de trânsito.'),
  (2023, 11, NULL, 'D', 'Sensibilizar o público para a importância de uma direção responsável.'),
  (2023, 11, NULL, 'E', 'Restringir os problemas da violência no trânsito a aspectos emocionais.'),
  (2023, 12, NULL, 'A', 'Opção por termos e expressões de sentido ambíguo.'),
  (2023, 12, NULL, 'B', 'Crítica social inspirada pelo convívio com os patrões.'),
  (2023, 12, NULL, 'C', 'Descrição impressionista do fetiche do personagem.'),
  (2023, 12, NULL, 'D', 'Presença de um foco narrativo de caráter impreciso.'),
  (2023, 12, NULL, 'E', 'Ambiência de mistério das relações entre familiares.'),
  (2023, 13, NULL, 'A', 'Vergonha das marcas provocadas pela passagem do tempo.'),
  (2023, 13, NULL, 'B', 'Indecisão em face das possibilidades afetivas do presente.'),
  (2023, 13, NULL, 'C', 'Serenidade sedimentada pela entrega pacifica ao desejo.'),
  (2023, 13, NULL, 'D', 'Frustração causada pela vontade de retorno ao passado.'),
  (2023, 13, NULL, 'E', 'Disponibilidade para a exploração do prazer efêmero.'),
  (2023, 14, NULL, 'A', 'Qualidade do som do rádio.'),
  (2023, 14, NULL, 'B', 'Estabilidade do enredo contado.'),
  (2023, 14, NULL, 'C', 'Ineditismo do capítulo da novela.'),
  (2023, 14, NULL, 'D', 'Jeito singular de falar aos ouvintes.'),
  (2023, 14, NULL, 'E', 'Dificuldade de compreensão da história.'),
  (2023, 15, NULL, 'A', 'Exige a retomada das pesquisas por especialistas de diferentes áreas.'),
  (2023, 15, NULL, 'B', 'Representa danos irreparáveis à memória e à identidade nacionais.'),
  (2023, 15, NULL, 'C', 'Impossibilita o surgimento de novas pesquisas na área.'),
  (2023, 15, NULL, 'D', 'Resulta na extinção da cultura de povos originários.'),
  (2023, 15, NULL, 'E', 'Inviabiliza o estudo da língua do povo Tikuna.'),
  (2023, 16, NULL, 'A', 'Passa por fenômenos de variação linguística como qualquer outra língua.'),
  (2023, 16, NULL, 'B', 'Apresenta variações regionais, assumindo novo sentido para algumas palavras.'),
  (2023, 16, NULL, 'C', 'Sofre mudança estrutural motivada pelo uso de sinais diferentes para algumas palavras.'),
  (2023, 16, NULL, 'D', 'Diferencia-se em todo o Brasil, desenvolvendo cada região a sua própria língua de sinais.'),
  (2023, 16, NULL, 'E', 'É ininteligível para parte dos usuários em razão das mudanças de sinais motivadas geograficamente.'),
  (2023, 17, NULL, 'A', 'Perfil de público-alvo, constituído por leitores exigentes e especializados em leitura acadêmica.'),
  (2023, 17, NULL, 'B', 'Propósito do editor, chamando a atenção para o rigor normativo nos textos da revista.'),
  (2023, 17, NULL, 'C', 'Exclusividade na seleção temática, direcionada para a área das ciências humanas.'),
  (2023, 17, NULL, 'D', 'Identidade da revista, voltada para a recepção e a promoção de ideias circulantes em livros.'),
  (2023, 17, NULL, 'E', 'Padrão editorial dos artigos, organizados em torno de uma proposta de design inovador.'),
  (2023, 18, NULL, 'A', 'Referência às cores como elemento de crítica a hábitos contemporâneos.'),
  (2023, 18, NULL, 'B', 'Percepção da profusão de informações gerada pela tecnologia.'),
  (2023, 18, NULL, 'C', 'Contraposição entre os vícios e as virtudes da vida moderna.'),
  (2023, 18, NULL, 'D', 'Busca constante pela liberdade de expressão individual.'),
  (2023, 18, NULL, 'E', 'Crítica à finalidade comercial das notícias.'),
  (2023, 19, NULL, 'A', 'Ressaltar a importância da poesia para denunciar a morte de negros, que cresce a cada dia.'),
  (2023, 19, NULL, 'B', 'Destacar o crescimento exponencial da temática do preconceito na produção literária no Brasil.'),
  (2023, 19, NULL, 'C', 'Demonstrar o incremento no quantitativo de expressões artísticas na discussão de problemas sociais.'),
  (2023, 19, NULL, 'D', 'Evidenciar argumentos que reforçam a ideia de que os negros são vítimas em potencial da violência.'),
  (2023, 19, NULL, 'E', 'Salientar o aumento da participação de jovens nos movimentos de resistência na área da cultura.'),
  (2023, 20, NULL, 'A', 'Revelar a origem religiosa da linguagem.'),
  (2023, 20, NULL, 'B', 'Questionar o temor sobre o futuro da linguagem.'),
  (2023, 20, NULL, 'C', 'Descrever a relação entre sociedade e linguagem.'),
  (2023, 20, NULL, 'D', 'Apresentar as consequências do esfacelamento da linguagem.'),
  (2023, 20, NULL, 'E', 'Criticar o obstáculo promovido pelos usos especializa- dos da linguagem.'),
  (2023, 21, NULL, 'A', 'Apontaram erros motivados pelo desconhecimento da variedade linguística local.'),
  (2023, 21, NULL, 'B', 'Explicaram problemas provocados pela incapacidade de comunicação.'),
  (2023, 21, NULL, 'C', 'Descobriram novos sintomas de doenças existentes na comunidade.'),
  (2023, 21, NULL, 'D', 'Propiciaram melhor compreensão dos sintomas dos pacientes.'),
  (2023, 21, NULL, 'E', 'Divulgaram um novo rol de doenças características da localidade.'),
  (2023, 22, NULL, 'A', 'Representa a memória de uma língua africana extinta.'),
  (2023, 22, NULL, 'B', 'Exalta a rotina executada por jovens afrodescendentes.'),
  (2023, 22, NULL, 'C', 'Preserva a ancestralidade africana por meio da tradição oral.'),
  (2023, 22, NULL, 'D', 'Resgata a musicalidade africana por meio de palavras inteligíveis'),
  (2023, 22, NULL, 'E', 'Remonta à tristeza dos negros mais velhos com saudade da África.'),
  (2023, 23, NULL, 'A', 'Censura a formas de expressão femininas.'),
  (2023, 23, NULL, 'B', 'Ausência da figura feminina na vida pública.'),
  (2023, 23, NULL, 'C', 'Construções imaginárias cristalizadas na sociedade.'),
  (2023, 23, NULL, 'D', 'Limitações inerentes às figuras femininas e masculinas.'),
  (2023, 23, NULL, 'E', 'Dificuldade na atribuição de papéis masculinos e femininos.'),
  (2023, 24, NULL, 'A', 'Divulgar o canal telefônico de atendimento a casos de violência contra a mulher.'),
  (2023, 24, NULL, 'B', 'Informar sobre a atuação de uma entidade defensora da mulher vítima de violência.'),
  (2023, 24, NULL, 'C', 'Evidenciar o trabalho da Defensoria Pública em relação ao problema do abuso contra a mulher.'),
  (2023, 24, NULL, 'D', 'Alertar a sociedade sobre o aumento da violência contra a mulher em decorrência do coronavírus.'),
  (2023, 24, NULL, 'E', 'Incentivar o público feminino a denunciar crimes de violência contra a mulher durante o período de isolamento'),
  (2023, 25, NULL, 'A', 'Reflete o olhar do pai sobre as etapas do plantio.'),
  (2023, 25, NULL, 'B', 'Metaforiza a linguagem como ferramenta de lavoura.'),
  (2023, 25, NULL, 'C', 'Explicita, na busca pela palavra, o medo da solidão.'),
  (2023, 25, NULL, 'D', 'Confirma a frustração da narradora com relação à terra.'),
  (2023, 25, NULL, 'E', 'Sugere, na ausência da linguagem, a estagnação do tempo.'),
  (2023, 26, NULL, 'A', 'Descrever de modo impessoal as consequências da exploração racial sobre as gerações futuras.'),
  (2023, 26, NULL, 'B', 'Contrapor a infância privilegiada das crianças da época à infância violentada das crianças escravizadas.'),
  (2023, 26, NULL, 'C', 'Antecipar o futuro apagamento das marcas da escravidão no contexto social.'),
  (2023, 26, NULL, 'D', 'Criticar a atenuação da violência contra os povos escravizados nas memórias retratadas pelos museus.'),
  (2023, 26, NULL, 'E', 'Imaginar a reação de indiferença de seus contemporâneos com os escravizados libertos.'),
  (2023, 27, NULL, 'A', 'Repetição do pronome indefinido "todos".'),
  (2023, 27, NULL, 'B', 'Utilização do travessão na marcação do aposto.'),
  (2023, 27, NULL, 'C', 'Retomada do antecedente pelo pronome "isso".'),
  (2023, 27, NULL, 'D', 'Contraposição de ideias marcada pela conjunção mas.'),
  (2023, 27, NULL, 'E', 'Substantivação de expressões pela anteposição do artigo.'),
  (2023, 28, NULL, 'A', 'Revelar as desilusões amorosas.'),
  (2023, 28, NULL, 'B', 'Refletir sobre a censura à sua voz'),
  (2023, 28, NULL, 'C', 'Expressar a dificuldade de comunicação.'),
  (2023, 28, NULL, 'D', 'Ressaltar a existência de pressões externas.'),
  (2023, 28, NULL, 'E', 'Manifestar as dores do processo de criação.'),
  (2023, 29, NULL, 'A', 'Desenho imaginativo do casario colonial de Ouro Preto.'),
  (2023, 29, NULL, 'B', 'Efeito de apagamento de limites entre ficção e realidade.'),
  (2023, 29, NULL, 'C', 'Vínculo estabelecido entre animais urbanos e literatura.'),
  (2023, 29, NULL, 'D', 'Questionamento sutil quanto à sanidade dos inconfidentes.'),
  (2023, 29, NULL, 'E', 'Contraste entre austeridade pomposa e imagem repugnante.'),
  (2023, 30, NULL, 'A', 'Culto ao medo, infiltrado em situações do cotidiano.'),
  (2023, 30, NULL, 'B', 'Sentimento de dúvida quanto à veracidade das informações.'),
  (2023, 30, NULL, 'C', 'Ambiente de sonho, delineado por imagens perturbadoras.'),
  (2023, 30, NULL, 'D', 'Incentivo ao desenvolvimento econômico com a iniciativa privada.'),
  (2023, 30, NULL, 'E', 'Espaço urbano marcado por uma política de isolamento das crianças.'),
  (2023, 31, NULL, 'A', 'Invocar o interlocutor para uma tomada de posição.'),
  (2023, 31, NULL, 'B', 'Questionar a validade do envolvimento romântico.'),
  (2023, 31, NULL, 'C', 'Diluir em banalidade a comoção de um amor frustrado.'),
  (2023, 31, NULL, 'D', 'Transformar em paz as emoções conflituosas do casal.'),
  (2023, 31, NULL, 'E', 'Condicionar a existência da paixão a espaços idealizados.'),
  (2023, 32, NULL, 'A', 'Inter-relação de referenciais estéticos aparentemente distanciados.'),
  (2023, 32, NULL, 'B', 'Valorização de músicas que revelam mensagens de serenidade.'),
  (2023, 32, NULL, 'C', 'Consagração do repertório erudito como cultura dominante.'),
  (2023, 32, NULL, 'D', 'Iniciativa de estímulo à vocação turística da cidade.'),
  (2023, 32, NULL, 'E', 'Divisão hierárquica entre gêneros e estilos musicais.'),
  (2023, 33, NULL, 'A', 'Representar uma estética tida como inconveniente para o ideário político vigente.'),
  (2023, 33, NULL, 'B', 'Manifestar um posicionamento político-cultural concebido por grupos de oposição.'),
  (2023, 33, NULL, 'C', 'Expressar a cultura artística por meio da representação parcial do corpo humano.'),
  (2023, 33, NULL, 'D', 'Apresentar uma composição que antecipa o imaginário artístico germânico.'),
  (2023, 33, NULL, 'E', 'Estimular discussões sobre o papel da arte na construção coletiva de cultura.'),
  (2023, 34, NULL, 'A', 'crítica aos movimentos padronizados do balé clássico.'),
  (2023, 34, NULL, 'B', 'representação contemporânea de rituais ancestrais extintos.'),
  (2023, 34, NULL, 'C', 'reelaboração estética erudita de práticas religiosas populares.'),
  (2023, 34, NULL, 'D', 'releitura irônica da atmosfera mística presente no culto a entidades.'),
  (2023, 34, NULL, 'E', 'oposição entre o resgate de tradições e a efemeridade da vida humana.'),
  (2023, 35, NULL, 'A', 'Condição favorável à expansão dessa modalidade.'),
  (2023, 35, NULL, 'B', 'Promoção dessa prática por jogadores profissionais.'),
  (2023, 35, NULL, 'C', 'Impulsionamento de um processo de marketing.'),
  (2023, 35, NULL, 'D', 'Favorecimento de fabricantes dos jogos.'),
  (2023, 35, NULL, 'E', 'Modificação da audiência televisiva.'),
  (2023, 36, NULL, 'A', 'Ressignificar episódios dramáticos em novas práticas culturais.'),
  (2023, 36, NULL, 'B', 'Adaptar coreografias como imitação dos movimentos do mar.'),
  (2023, 36, NULL, 'C', 'Lembrar dos mortos no passado escravista como forma de lamento.'),
  (2023, 36, NULL, 'D', 'Perpetuar uma narrativa de apagamento dos fatos históricos traumáticos.'),
  (2023, 36, NULL, 'E', 'Ritualizar a passagem de atos fúnebres nas produções coletivas com espírito festivo.'),
  (2023, 37, NULL, 'A', 'Dar suporte à técnica de colagem em Artes Visuais, contornando dificuldades práticas.'),
  (2023, 37, NULL, 'B', 'Aproximar-se da estética visual própria da editoração de obras artísticas, como capas de livros.'),
  (2023, 37, NULL, 'C', 'Oferecer uma vitrine internacional para sua produção artística, a fim de dar mais visibilidade a suas obras.'),
  (2023, 37, NULL, 'D', 'Enfatizar o caráter original e inovador de suas criações artísticas, diferenciando-se das artes tradicionais.'),
  (2023, 37, NULL, 'E', 'Trazer um sentido tecnológico às suas colagens, uma vez que as imagens artísticas são recorrentes nas redes sociais.'),
  (2023, 38, NULL, 'A', 'Fusão de manifestações artísticas urbanas contemporâneas com a cultura indígena.'),
  (2023, 38, NULL, 'B', 'Contraposição das temáticas socioambientais indigenas as questões urbanas.'),
  (2023, 38, NULL, 'C', 'Rejeição da indústria radiofônica às músicas indígenas.'),
  (2023, 38, NULL, 'D', 'Distanciamento da realidade social indígena.'),
  (2023, 38, NULL, 'E', 'Estímulo ao estudo da poesia indígena.'),
  (2023, 39, NULL, 'A', 'Inclusão de informações no verbete.'),
  (2023, 39, NULL, 'B', 'Relevância social da instituição casamento.'),
  (2023, 39, NULL, 'C', 'Utilização pública da petição pelos cidadãos.'),
  (2023, 39, NULL, 'D', 'Rapidez na disseminação digital do verbete.'),
  (2023, 39, NULL, 'E', 'Divulgação de plataformas para a criação de petição'),
  (2023, 40, NULL, 'A', 'Dificuldade de conseguir bons resultados esportivos.'),
  (2023, 40, NULL, 'B', 'Dependência de características biológicas padronizadas.'),
  (2023, 40, NULL, 'C', 'Inexistência de uma categoria para pessoas transgênero'),
  (2023, 40, NULL, 'D', 'Necessidade de afastamento temporário das competições'),
  (2023, 40, NULL, 'E', 'Impossibilidade de uso controlado de substâncias exógenas.'),
  (2023, 41, NULL, 'A', 'O desempenho atlético internacional.'),
  (2023, 41, NULL, 'B', 'A dimensão emocional dos atletas.'),
  (2023, 41, NULL, 'C', 'Os comitês olímpicos nacionais.'),
  (2023, 41, NULL, 'D', 'As instituições de inteligência.'),
  (2023, 41, NULL, 'E', 'As federações esportivas.'),
  (2023, 42, NULL, 'A', 'Diferença entre homens e mulheres.'),
  (2023, 42, NULL, 'B', 'Inexistência de políticas públicas.'),
  (2023, 42, NULL, 'C', 'Diversidade de faixa etária.'),
  (2023, 42, NULL, 'D', 'Variação de condição étnica.'),
  (2023, 42, NULL, 'E', 'Desigualdade entre classes sociais.'),
  (2023, 43, NULL, 'A', 'Metáforas relacionadas à trajetória pessoal e criadora do homenageado.'),
  (2023, 43, NULL, 'B', 'Recursos fonológicos empregados para a valorização do ritmo do texto.'),
  (2023, 43, NULL, 'C', 'Frases curtas e diretas no relato da vida e da morte do homenageado.'),
  (2023, 43, NULL, 'D', 'Contraposição de ideias presentes na obra do homenageado.'),
  (2023, 43, NULL, 'E', 'Seleção vocabular representativa do sentimento de nostalgia.'),
  (2023, 44, NULL, 'A', 'divulgar um conjunto de benefícios proporcionados pela amamentação.'),
  (2023, 44, NULL, 'B', 'apresentar tratamentos para infecções respiratórias em bebês.'),
  (2023, 44, NULL, 'C', 'defender o direito das mulheres de amamentar em público.'),
  (2023, 44, NULL, 'D', 'orientar sobre os exercícios para uma boa amamentação.'),
  (2023, 44, NULL, 'E', 'informar sobre o aumento de anticorpos nas mães.'),
  (2023, 45, NULL, 'A', 'Sensibilizar o idoso a respeito dos cuidados com a saúde.'),
  (2023, 45, NULL, 'B', 'Alertar os governantes sobre os cuidados requeridos pelo idoso.'),
  (2023, 45, NULL, 'C', 'Divulgar o trabalho da Sociedade Brasileira de Geriatria e Gerontologia.'),
  (2023, 45, NULL, 'D', 'Informar o setor público sobre o retrocesso da legislação destinada à população idosa.'),
  (2023, 45, NULL, 'E', 'Chamar a atenção da população sobre a qualidade dos serviços de saúde pública para o idoso.'),
  (2023, 46, NULL, 'A', 'Percursos e roteiros turísticos.'),
  (2023, 46, NULL, 'B', 'Trajetos e movimentos holísticos.'),
  (2023, 46, NULL, 'C', 'Vivências e itinerários socioafetivos.'),
  (2023, 46, NULL, 'D', 'Fronteiras e demarcações territoriais.'),
  (2023, 46, NULL, 'E', 'Profissões e interesses econômicos.'),
  (2023, 47, NULL, 'A', 'Hábitos de leitura e mobilidade regional.'),
  (2023, 47, NULL, 'B', 'Circulação de impressos e trânsito religioso.'),
  (2023, 47, NULL, 'C', 'Valorização da lingua e imigração estrangeira.'),
  (2023, 47, NULL, 'D', 'Práticas de letramento e transformação cultural.'),
  (2023, 47, NULL, 'E', 'Flexibilização do ensino e reformismo pedagógico.'),
  (2023, 48, NULL, 'A', 'Cerco aos camponeses, inviabilizando a manutenção das condições para a vida.'),
  (2023, 48, NULL, 'B', 'Descaso aos latifundiários, impactando a plantação de alimentos para a exportação.'),
  (2023, 48, NULL, 'C', 'Desprezo ao assalariado, afetando o engajamento dos sindicatos para o trabalhador.'),
  (2023, 48, NULL, 'D', 'Desrespeito aos governantes, comprometendo a criação de empregos para o lavrador.'),
  (2023, 48, NULL, 'E', 'Assédio ao empresariado, dificultando o investimento de maquinários para a produção.'),
  (2023, 49, NULL, 'A', 'Promover a ocupação rural.'),
  (2023, 49, NULL, 'B', 'Favorecer a liberdade religiosa.'),
  (2023, 49, NULL, 'C', 'Descentralizar a gestão pública.'),
  (2023, 49, NULL, 'D', 'Incentivar a pluralidade cultural.'),
  (2023, 49, NULL, 'E', 'Assegurar a integridade territorial.'),
  (2023, 50, NULL, 'A', 'Recuperação do tradicionalismo.'),
  (2023, 50, NULL, 'B', 'Estímulo ao antropocentrismo.'),
  (2023, 50, NULL, 'C', 'Reforço do etnocentrismo.'),
  (2023, 50, NULL, 'D', 'Resgate do teocentrismo.'),
  (2023, 50, NULL, 'E', 'Crítica ao eurocentrismo.'),
  (2023, 51, NULL, 'A', 'Promover o bem-estar social.'),
  (2023, 51, NULL, 'B', 'Negociar o apoio muçulmano.'),
  (2023, 51, NULL, 'C', 'Mediar os conflitos territoriais.'),
  (2023, 51, NULL, 'D', 'Estimular a cooperação regional.'),
  (2023, 51, NULL, 'E', 'Combater os governos autocráticos.'),
  (2023, 52, NULL, 'A', 'Participação sociopolítica.'),
  (2023, 52, NULL, 'B', 'Definição estético-cultural.'),
  (2023, 52, NULL, 'C', 'Competição econômica local.'),
  (2023, 52, NULL, 'D', 'Manutenção do sistema escolar.'),
  (2023, 52, NULL, 'E', 'Capacitação de mobilidade individual.'),
  (2023, 53, NULL, 'A', 'Derrame de lava vulcânica.'),
  (2023, 53, NULL, 'B', 'Encontro de placas tectônicas.'),
  (2023, 53, NULL, 'C', 'Ação do intemperismo químico.'),
  (2023, 53, NULL, 'D', 'Sedimentação de erosão eólica.'),
  (2023, 53, NULL, 'E', 'Derretimento de geleiras glaciais.'),
  (2023, 54, NULL, 'A', 'Apresentar uma visão dualista.'),
  (2023, 54, NULL, 'B', 'Confirmar uma tese naturalista.'),
  (2023, 54, NULL, 'C', 'Demonstrar uma premissa realista.'),
  (2023, 54, NULL, 'D', 'Sustentar um argumento idealista.'),
  (2023, 54, NULL, 'E', 'Defender uma posição intencionalista.'),
  (2023, 55, NULL, 'A', 'Consumo de produtos culturais elaborados no mesmo sistema produtivo do capitalismo.'),
  (2023, 55, NULL, 'B', 'Forma de realizar as diversas potencialidades da natureza humana.'),
  (2023, 55, NULL, 'C', 'Alternativa para equilibrar tensões psicológicas do dia a dia.'),
  (2023, 55, NULL, 'D', 'Promoção da satisfação de necessidades artificiais.'),
  (2023, 55, NULL, 'E', 'Mecanismo de organização do ócio e do prazer.'),
  (2023, 56, NULL, 'A', 'situação de revolta individual.'),
  (2023, 56, NULL, 'B', 'satisfação de desejos pessoais.'),
  (2023, 56, NULL, 'C', 'participação em ações decisórias.'),
  (2023, 56, NULL, 'D', 'permanência em passividade social.'),
  (2023, 56, NULL, 'E', 'conivência em interesses partidários.'),
  (2023, 57, NULL, 'A', 'Rejeição particular amparada pelo desejo de poder.'),
  (2023, 57, NULL, 'B', 'Decisão subjetiva determinada pela vontade divina.'),
  (2023, 57, NULL, 'C', 'Liberdade mitigada pela predestinação do espírito.'),
  (2023, 57, NULL, 'D', 'Escolhas humanas definidas pelo conhecimento empírico.'),
  (2023, 57, NULL, 'E', 'Relações interpessoais mediadas pela autonomia dos indivíduos.'),
  (2023, 58, NULL, 'A', 'Elementos tradicionais e modernos em torno de uma crença religiosa.'),
  (2023, 58, NULL, 'B', 'Argumentos teológicos e históricos em consequência de uma ordem papal.'),
  (2023, 58, NULL, 'C', 'Fundamentos estéticos e etnográficos em função de uma cerimônia clerical.'),
  (2023, 58, NULL, 'D', 'Práticas corporais e esportivas em decorrência de uma imposição eclesiástica.'),
  (2023, 58, NULL, 'E', 'Discursos filosóficos e antropológicos em resultado de uma determinação paroquial.'),
  (2023, 59, NULL, 'A', 'Distinção das classes sociais.'),
  (2023, 59, NULL, 'B', 'Valorização de habitos de higiene.'),
  (2023, 59, NULL, 'C', 'Exaltação da cultura mediterrânea.'),
  (2023, 59, NULL, 'D', 'Consagração de tradições medievais.'),
  (2023, 59, NULL, 'E', 'Disseminação de produtos manufaturados.'),
  (2023, 60, NULL, 'A', 'Ação difamatória.'),
  (2023, 60, NULL, 'B', 'Desvio comportamental.'),
  (2023, 60, NULL, 'C', 'Expressão preconceituosa.'),
  (2023, 60, NULL, 'D', 'Violência patrimonial.'),
  (2023, 60, NULL, 'E', 'Desentendimento matrimonial.'),
  (2023, 61, NULL, 'A', 'Diversificação da função.'),
  (2023, 61, NULL, 'B', 'Mobilidade da população.'),
  (2023, 61, NULL, 'C', 'Autonomia do empregado.'),
  (2023, 61, NULL, 'D', 'Concentração da produção.'),
  (2023, 61, NULL, 'E', 'Invisibilidade do profissional.'),
  (2023, 62, NULL, 'A', 'Domínio cultural-identitário de atores sociais.'),
  (2023, 62, NULL, 'B', 'Disputas étnico-raciais de povos tradicionais.'),
  (2023, 62, NULL, 'C', 'Divergências político-ideológicas de agentes estatais.'),
  (2023, 62, NULL, 'D', 'Imposição econômico-financeira de empresas privadas'),
  (2023, 62, NULL, 'E', 'Protestos ecológico-sustentáveis de entidades ambientais'),
  (2023, 63, NULL, 'A', 'Representação arquitetônica.'),
  (2023, 63, NULL, 'B', 'Intercâmbio transcontinental.'),
  (2023, 63, NULL, 'C', 'Dependência econômica.'),
  (2023, 63, NULL, 'D', 'Intervenção estatal.'),
  (2023, 63, NULL, 'E', 'Padrão estético.'),
  (2023, 64, NULL, 'A', 'Manejo tradicional.'),
  (2023, 64, NULL, 'B', 'Reciclagem residual.'),
  (2023, 64, NULL, 'C', 'Consumo consciente.'),
  (2023, 64, NULL, 'D', 'Exploração predatória.'),
  (2023, 64, NULL, 'E', 'Reaproveitamento energético.'),
  (2023, 65, NULL, 'A', 'equidade de gênero.'),
  (2023, 65, NULL, 'B', 'liberdade de expressão.'),
  (2023, 65, NULL, 'C', 'admissibilidade de voto.'),
  (2023, 65, NULL, 'D', 'igualdade de oportunidade.'),
  (2023, 65, NULL, 'E', 'reciprocidade de tratamento.'),
  (2023, 66, NULL, 'A', 'Recorrência da miséria.'),
  (2023, 66, NULL, 'B', 'Planejamento da saúde.'),
  (2023, 66, NULL, 'C', 'Superação da escassez.'),
  (2023, 66, NULL, 'D', 'Constância da economia.'),
  (2023, 66, NULL, 'E', 'Romantização da carência.'),
  (2023, 67, NULL, 'A', 'Difusão comercial de lavouras temporárias.'),
  (2023, 67, NULL, 'B', 'Utilização sustentável dos recursos naturais.'),
  (2023, 67, NULL, 'C', 'Ampliação tecnológica da pecuária intensiva.'),
  (2023, 67, NULL, 'D', 'Padronização alimentar dos povos tradicionais.'),
  (2023, 67, NULL, 'E', 'Modernização logística de plantios convencionais.'),
  (2023, 68, NULL, 'A', 'Conservação do meio rural.'),
  (2023, 68, NULL, 'B', 'Crescimento da vegetação ciliar.'),
  (2023, 68, NULL, 'C', 'Interferência do espaço geográfico.'),
  (2023, 68, NULL, 'D', 'Equilíbrio do ambiente das cidades.'),
  (2023, 68, NULL, 'E', 'Controle da proliferação dos animais.'),
  (2023, 69, NULL, 'A', 'Afronta às estruturas sociais.'),
  (2023, 69, NULL, 'B', 'Desprezo aos valores religiosos.'),
  (2023, 69, NULL, 'C', 'Transgressão às normas morais.'),
  (2023, 69, NULL, 'D', 'Desrespeito à dignidade humana.'),
  (2023, 69, NULL, 'E', 'Oposição aos princípios hierárquicos.'),
  (2023, 70, NULL, 'A', 'Incorporação da estética popular para justificar o ideal de integração nacional.'),
  (2023, 70, NULL, 'B', 'Afirmação da estratégia psicossocial para favorecer o objetivo de propaganda cívica.'),
  (2023, 70, NULL, 'C', 'Institucionalização de mecanismos repressivos para eliminar os focos de resistência.'),
  (2023, 70, NULL, 'D', 'Adoção de cerimoniais públicos para controlar as manifestações de grupos opositores.'),
  (2023, 70, NULL, 'E', 'Estatização de meios de comunicação para selecionar a divulgação de atos governamentais.'),
  (2023, 71, NULL, 'A', 'Apropriação de áreas devolutas.'),
  (2023, 71, NULL, 'B', 'Sonegação de impostos federais.'),
  (2023, 71, NULL, 'C', 'Incorporação de exportação ilegal.'),
  (2023, 71, NULL, 'D', 'Desoneração de setores produtivos.'),
  (2023, 71, NULL, 'E', 'Flexibilização de legislação ambiental.'),
  (2023, 72, NULL, 'A', 'Dependência e progresso.'),
  (2023, 72, NULL, 'B', 'Expectativa e desconfiança.'),
  (2023, 72, NULL, 'C', 'Angústia e adaptação.'),
  (2023, 72, NULL, 'D', 'Pioneirismo e retrocesso.'),
  (2023, 72, NULL, 'E', 'Receio e civilidade.'),
  (2023, 73, NULL, 'A', 'O processo de expansão marítima.'),
  (2023, 73, NULL, 'B', 'A eclosão do renascimento cultural.'),
  (2023, 73, NULL, 'C', 'A concretização da centralização política.'),
  (2023, 73, NULL, 'D', 'O movimento de reformas religiosas.'),
  (2023, 73, NULL, 'E', 'A manutenção do sistema feudal.'),
  (2023, 74, NULL, 'A', 'Aceitável no que alude aos direitos humanos.'),
  (2023, 74, NULL, 'B', 'Admissível no que remete às crenças coloniais.'),
  (2023, 74, NULL, 'C', 'Tolerável no que se refere aos regimes tributários.'),
  (2023, 74, NULL, 'D', 'Flexível no que diz respeito aos costumes religiosos.'),
  (2023, 74, NULL, 'E', 'Compreensível no que concerne às normas laborais.'),
  (2023, 75, NULL, 'A', 'Rejeição de costumes elitistas.'),
  (2023, 75, NULL, 'B', 'Repulsão de condutas misóginas.'),
  (2023, 75, NULL, 'C', 'Condenação do preconceito racial.'),
  (2023, 75, NULL, 'D', 'Criminalização de práticas homofóbicas'),
  (2023, 75, NULL, 'E', 'Contestação do comportamento machista.'),
  (2023, 76, NULL, 'A', 'Flexibilização legal da prática de aborto.'),
  (2023, 76, NULL, 'B', 'Envelhecimento da população brasileira.'),
  (2023, 76, NULL, 'C', 'Crescimento dos casos de gravidez precoce.'),
  (2023, 76, NULL, 'D', 'Participação feminina no mercado de trabalho.'),
  (2023, 76, NULL, 'E', 'Diminuição dos benefícios na licença-maternidade.'),
  (2023, 77, NULL, 'A', 'As leis observáveis regem o mundo material.'),
  (2023, 77, NULL, 'B', 'O monarca racional promove a sociedade justa.'),
  (2023, 77, NULL, 'C', 'O direito natural justifica a liberdade dos homens.'),
  (2023, 77, NULL, 'D', 'A produção da terra garante a riqueza das nações.'),
  (2023, 77, NULL, 'E', 'A responsabilidade dos governantes assegura a saúde dos povos.'),
  (2023, 78, NULL, 'A', 'Ocupação de lugares ociosos.'),
  (2023, 78, NULL, 'B', 'Densificação da área central.'),
  (2023, 78, NULL, 'C', 'Valorização do mercado externo.'),
  (2023, 78, NULL, 'D', 'Priorização de insumos químicos.'),
  (2023, 78, NULL, 'E', 'Mecanização de técnicas de cultivo.'),
  (2023, 79, NULL, 'A', 'Evidencia a manifestação do inconsciente.'),
  (2023, 79, NULL, 'B', 'Nega a possibilidade de transcendência.'),
  (2023, 79, NULL, 'C', 'Contraria o conhecimento difuso.'),
  (2023, 79, NULL, 'D', 'Sustenta a fugacidade da vida.'),
  (2023, 79, NULL, 'E', 'Refuta a evolução biológica.'),
  (2023, 80, NULL, 'A', 'Controlar as tensões políticas.'),
  (2023, 80, NULL, 'B', 'Limitar a legislação trabalhista.'),
  (2023, 80, NULL, 'C', 'Divulgar o programa populista.'),
  (2023, 80, NULL, 'D', 'Regularizar a propriedade da terra.'),
  (2023, 80, NULL, 'E', 'Estimular a oferta de mão de obra.'),
  (2023, 81, NULL, 'A', 'Gestão das ilicitudes pelo sistema judicial.'),
  (2023, 81, NULL, 'B', 'Aplicação das sanções pelo modelo equânime.'),
  (2023, 81, NULL, 'C', 'Supressão dos crimes pela penalização severa.'),
  (2023, 81, NULL, 'D', 'Regulamentação dos privilégios pela justiça social.'),
  (2023, 81, NULL, 'E', 'Repartição de vantagens pela hierarquização cultural.'),
  (2023, 82, NULL, 'A', 'Disputa ideológica entre a comunidade de estrangeiros e a de nativos.'),
  (2023, 82, NULL, 'B', 'Circularidade cultural entre a sociedade de partida e a de acolhimento.'),
  (2023, 82, NULL, 'C', 'Controle doutrinário das narrativas do cotidiano de origem e de destino..'),
  (2023, 82, NULL, 'D', 'Fiscalização política dos fluxos de populações do Novo e do Velho Mundo.'),
  (2023, 82, NULL, 'E', 'Monitoramento social dos grupos de trabalhadores da cidade e do campo.'),
  (2023, 83, NULL, 'A', 'Elevação da biomassa.'),
  (2023, 83, NULL, 'B', 'Redução da salinização.'),
  (2023, 83, NULL, 'C', 'Diminuição da fertilidade.'),
  (2023, 83, NULL, 'D', 'Ampliação da microfauna.'),
  (2023, 83, NULL, 'E', 'Decomposição do substrato.'),
  (2023, 84, NULL, 'A', 'Controle do orçamento familiar.'),
  (2023, 84, NULL, 'B', 'Libertação das tradições religiosas.'),
  (2023, 84, NULL, 'C', 'Exercício da representatividade política.'),
  (2023, 84, NULL, 'D', 'Ampliação dos momentos de socialização.'),
  (2023, 84, NULL, 'E', 'Afastamento das atividades especializadas.'),
  (2023, 85, NULL, 'A', 'Restrição dos fluxos migratórios e a maior atuação de sindicatos.'),
  (2023, 85, NULL, 'B', 'Ampliação das leis trabalhistas e a plena importação de manufaturados.'),
  (2023, 85, NULL, 'C', 'Proteção das florestas nacionais e a ampla transferência de tecnologias.'),
  (2023, 85, NULL, 'D', 'Manutenção das barreiras fitossanitárias e a livre circulação de mercadorias.'),
  (2023, 85, NULL, 'E', 'Remoção dos entraves alfandegários e a melhor remuneração de empregados.'),
  (2023, 86, NULL, 'A', 'Abandono de laços afetivos.'),
  (2023, 86, NULL, 'B', 'Negação da ideia de subjetividade.'),
  (2023, 86, NULL, 'C', 'Aceitação da hierarquia de gênero.'),
  (2023, 86, NULL, 'D', 'Consolidação da estratificação social.'),
  (2023, 86, NULL, 'E', 'Ruptura de valores institucionalizados.'),
  (2023, 87, NULL, 'A', 'Preceitos teológicos e religiosos.'),
  (2023, 87, NULL, 'B', 'Aspectos socioeconômicos e ideológicos.'),
  (2023, 87, NULL, 'C', 'Regulamentações territoriais e alfandegárias.'),
  (2023, 87, NULL, 'D', 'Orientações constitucionais e estatutárias.'),
  (2023, 87, NULL, 'E', 'Decretos legislativos e internacionais.'),
  (2023, 88, NULL, 'A', 'Adoção do dumping comercial.'),
  (2023, 88, NULL, 'B', 'Fusão da função administrativa.'),
  (2023, 88, NULL, 'C', 'Criação de holding empresarial.'),
  (2023, 88, NULL, 'D', 'Limitação do mercado monopolista.'),
  (2023, 88, NULL, 'E', 'Modernização da produção industrial.'),
  (2023, 89, NULL, 'A', 'Expandir o transporte marítimo.'),
  (2023, 89, NULL, 'B', 'Incentivar os fluxos migratórios.'),
  (2023, 89, NULL, 'C', 'Monitorar as atividades vulcânicas.'),
  (2023, 89, NULL, 'D', 'Controlar as emissões de carbono.'),
  (2023, 89, NULL, 'E', 'Priorizar a utilização de termoelétricas.'),
  (2023, 90, NULL, 'A', 'Elaboração conceitual de entendimentos.'),
  (2023, 90, NULL, 'B', 'Utilização persuasiva do discurso.'),
  (2023, 90, NULL, 'C', 'Narração alegórica dos rapsodos.'),
  (2023, 90, NULL, 'D', 'Investigação empírica da physis.'),
  (2023, 90, NULL, 'E', 'Expressão pictográfica da pólis.'),
  (2023, 91, NULL, 'A', 'Reduz sua predação'),
  (2023, 91, NULL, 'B', 'Reduz o uso de pesticidas.'),
  (2023, 91, NULL, 'C', 'Reduz a competição por abrigo.'),
  (2023, 91, NULL, 'D', 'Aumenta a oferta de alimento'),
  (2023, 91, NULL, 'E', 'Aumenta os locais de reprodução'),
  (2023, 92, NULL, 'A', 'Tratar a diarreia.'),
  (2023, 92, NULL, 'B', 'Prevenir a anemia.'),
  (2023, 92, NULL, 'C', 'Evitar as verminoses.'),
  (2023, 92, NULL, 'D', 'Remediar o raquitismo'),
  (2023, 92, NULL, 'E', 'Combater a febre amarela.'),
  (2023, 93, NULL, 'A', 'Formar resíduos facilmente recicláveis.'),
  (2023, 93, NULL, 'B', 'Promover o aumento do desmatamento.'),
  (2023, 93, NULL, 'C', 'Contribuir para a produção de chuva ácida.'),
  (2023, 93, NULL, 'D', 'Emitir gases tóxicos que são lançados no ambiente.'),
  (2023, 93, NULL, 'E', 'Produzir calor sem o consumo de combustíveis fósseis.'),
  (2023, 94, NULL, 'A', '1'),
  (2023, 94, NULL, 'B', '2'),
  (2023, 94, NULL, 'C', '3'),
  (2023, 94, NULL, 'D', '4'),
  (2023, 94, NULL, 'E', '5'),
  (2023, 95, NULL, 'A', 'Execução de manobras.'),
  (2023, 95, NULL, 'B', 'Metabolismo corpóreo elevado.'),
  (2023, 95, NULL, 'C', 'Manutenção da aerodinâmica.'),
  (2023, 95, NULL, 'D', 'Deslocamento a grandes velocidades.'),
  (2023, 95, NULL, 'E', 'Capacidade de voo em grandes altitudes.'),
  (2023, 96, NULL, 'A', '14%'),
  (2023, 96, NULL, 'B', '16%'),
  (2023, 96, NULL, 'C', '24%'),
  (2023, 96, NULL, 'D', '32%'),
  (2023, 96, NULL, 'E', '75%'),
  (2023, 97, NULL, 'A', 'Acúmulo de gás etileno.'),
  (2023, 97, NULL, 'B', 'Redução da umidade do ar.'),
  (2023, 97, NULL, 'C', 'Aumento da concentração de CO2.'),
  (2023, 97, NULL, 'D', 'Diminuição da intensidade luminosa.'),
  (2023, 97, NULL, 'E', 'Isolamento do contato com O2 atmosférico.'),
  (2023, 98, NULL, 'A', 'Ácidos nucleicos.'),
  (2023, 98, NULL, 'B', 'Carboidratos.'),
  (2023, 98, NULL, 'C', 'Proteínas.'),
  (2023, 98, NULL, 'D', 'Vitaminas.'),
  (2023, 98, NULL, 'E', 'Lipídios.'),
  (2023, 99, NULL, 'A', 'Urina.'),
  (2023, 99, NULL, 'B', 'Saliva.'),
  (2023, 99, NULL, 'C', 'Fezes.'),
  (2023, 99, NULL, 'D', 'Sangue.'),
  (2023, 99, NULL, 'E', 'Secreção ocular.'),
  (2023, 100, NULL, 'A', 'v = 0 e a ≠ 0 para cima.'),
  (2023, 100, NULL, 'B', 'v ≠ 0 para cima e a = 0.'),
  (2023, 100, NULL, 'C', 'v = 0 e a ≠ 0 para baixo.'),
  (2023, 100, NULL, 'D', 'v ≠ 0 para cima e a ≠ 0 para cima.'),
  (2023, 100, NULL, 'E', 'v ≠ 0 para baixo e a ≠ 0 para baixo.'),
  (2023, 101, NULL, 'A', 'Regressão do corpo lúteo ovariano.'),
  (2023, 101, NULL, 'B', 'Diminuição na produção de ocitocina.'),
  (2023, 101, NULL, 'C', 'Liberação do gameta feminino na ovulação.'),
  (2023, 101, NULL, 'D', 'Aumento nos níveis dos hormônios LH e FSH.'),
  (2023, 101, NULL, 'E', 'Elevação nos níveis sorológicos de adrenalina.'),
  (2023, 102, NULL, 'A', 'Hexanal.'),
  (2023, 102, NULL, 'B', 'Hexan-1-ol.'),
  (2023, 102, NULL, 'C', 'Hexan-3-ol.'),
  (2023, 102, NULL, 'D', 'Hex-1-en-1-ol.'),
  (2023, 102, NULL, 'E', 'Ácido hexanoico.'),
  (2023, 103, NULL, 'A', 'Fruto.'),
  (2023, 103, NULL, 'B', 'Esporo.'),
  (2023, 103, NULL, 'C', 'Semente.'),
  (2023, 103, NULL, 'D', 'Tubo polínico.'),
  (2023, 103, NULL, 'E', 'Vaso condutor.'),
  (2023, 104, NULL, 'A', 'Vidro do frasco for translúcido.'),
  (2023, 104, NULL, 'B', 'Concentração de gluconato de cálcio for alta.'),
  (2023, 104, NULL, 'C', 'Frasco de vidro apresentar uma maior espessura.'),
  (2023, 104, NULL, 'D', 'Vidro for previamente esterilizado em altas temperaturas.'),
  (2023, 104, NULL, 'E', 'Reação do alumínio com gluconato de cálcio for endotérmica.'),
  (2023, 105, NULL, 'A', 'Fotossíntese.'),
  (2023, 105, NULL, 'B', 'Transpiração.'),
  (2023, 105, NULL, 'C', 'Troca de gases.'),
  (2023, 105, NULL, 'D', 'Formação de brotos.'),
  (2023, 105, NULL, 'E', 'Nutrição das raízes.'),
  (2023, 106, NULL, 'A', 'Estimulação de leucócitos induzida pela capa lipídica contendo RNAm.'),
  (2023, 106, NULL, 'B', 'Atuação do RNAm como sequestrador do vírus para o meio extracelular.'),
  (2023, 106, NULL, 'C', 'Tradução do RNAm em proteína viral, desencadeando a resposta antigênica.'),
  (2023, 106, NULL, 'D', 'Competição entre o RNAm vacinal e o RNA viral pelos sítios dos ribossomos.'),
  (2023, 106, NULL, 'E', 'Incorporação do RNAm viral ao genoma do hospedeiro. gerando novo fenótipo.'),
  (2023, 107, NULL, 'A', 'Formação do pronúcleo masculino.'),
  (2023, 107, NULL, 'B', 'Início da divisão mitótica do zigoto.'),
  (2023, 107, NULL, 'C', 'Término da segunda divisão meiótica do ovócito.'),
  (2023, 107, NULL, 'D', 'Passagem do espermatozoide pela corona radiata e zona pelúcida.'),
  (2023, 107, NULL, 'E', 'Fusão das membranas plasmáticas do ovócito e do espermatozoide.'),
  (2023, 108, NULL, 'A', 'Radiação.'),
  (2023, 108, NULL, 'B', 'Condução.'),
  (2023, 108, NULL, 'C', 'Campo elétrico variável.'),
  (2023, 108, NULL, 'D', 'Campo magnético variável.'),
  (2023, 108, NULL, 'E', 'Ressonância eletromagnética.'),
  (2023, 109, NULL, 'A', '1/4'),
  (2023, 109, NULL, 'B', '1/2'),
  (2023, 109, NULL, 'C', '1'),
  (2023, 109, NULL, 'D', '2'),
  (2023, 109, NULL, 'E', '4'),
  (2023, 110, NULL, 'A', '![Alternativa A](/midia/enem/2023/q110/99a5e7f5-0a09-4d57-b9e8-363cbe34924d.webp)'),
  (2023, 110, NULL, 'B', '![Alternativa B](/midia/enem/2023/q110/23a075d7-b302-4605-accc-f200e9ce2bc2.webp)'),
  (2023, 110, NULL, 'C', '![Alternativa C](/midia/enem/2023/q110/b8bb098b-e8e0-4dae-b576-ca32f3e68aa5.webp)'),
  (2023, 110, NULL, 'D', '![Alternativa D](/midia/enem/2023/q110/42caae88-c341-45b5-ba72-92c8c605bb60.webp)'),
  (2023, 110, NULL, 'E', '![Alternativa E](/midia/enem/2023/q110/8366e6b5-7909-4fdd-9106-4cef546cb54b.webp)'),
  (2023, 111, NULL, 'A', 'Altura.'),
  (2023, 111, NULL, 'B', 'Período.'),
  (2023, 111, NULL, 'C', 'Amplitude.'),
  (2023, 111, NULL, 'D', 'Velocidade.'),
  (2023, 111, NULL, 'E', 'Comprimento de onda.'),
  (2023, 112, NULL, 'A', 'Violeta.'),
  (2023, 112, NULL, 'B', 'Azul.'),
  (2023, 112, NULL, 'C', 'Verde.'),
  (2023, 112, NULL, 'D', 'Vermelho.'),
  (2023, 112, NULL, 'E', 'Infravermelho.'),
  (2023, 113, NULL, 'A', '![Alternativa A](/midia/enem/2023/q113/8d968451-63ce-4bb6-9fc1-2a9997a962bf.webp)'),
  (2023, 113, NULL, 'B', '![Alternativa B](/midia/enem/2023/q113/7c34bc21-998f-433e-8687-e08b95f9b871.webp)'),
  (2023, 113, NULL, 'C', '![Alternativa C](/midia/enem/2023/q113/7286e182-5f71-4bbd-a08e-95b6b020028b.webp)'),
  (2023, 113, NULL, 'D', '![Alternativa D](/midia/enem/2023/q113/335c851b-35c6-4c99-8bd1-50cada05ce2e.webp)'),
  (2023, 113, NULL, 'E', '![Alternativa E](/midia/enem/2023/q113/efe618e1-ecf9-47c4-81eb-00060a2954e0.webp)'),
  (2023, 114, NULL, 'A', 'Aceleração: T1 = 0 e T2 = 200; frenagem: T1 = 600 e T2 = 0.'),
  (2023, 114, NULL, 'B', 'Aceleração: T1 = 0 e T2 = 200; frenagem: T1 = 1 400 e T2 = 0.'),
  (2023, 114, NULL, 'C', 'Aceleração: T1 = 0 e T2 = 600; frenagem: T1 = 600 e T2 = 0.'),
  (2023, 114, NULL, 'D', 'Aceleração: T1 = 560 e T2 = 0; frenagem: T1 = 0 e T2 = 960.'),
  (2023, 114, NULL, 'E', 'Aceleração: T1 = 640 e T2 = 0; frenagem: T1 = 0 e T2 = 1 040.'),
  (2023, 115, NULL, 'A', 'Digeridos por enzimas.'),
  (2023, 115, NULL, 'B', 'Acumulados nos tecidos.'),
  (2023, 115, NULL, 'C', 'Eliminados pelos estômatos.'),
  (2023, 115, NULL, 'D', 'Metabolizados por glândulas.'),
  (2023, 115, NULL, 'E', 'Utilizados como fonte energética.'),
  (2023, 116, NULL, 'A', '1'),
  (2023, 116, NULL, 'B', '2'),
  (2023, 116, NULL, 'C', '3'),
  (2023, 116, NULL, 'D', '4'),
  (2023, 116, NULL, 'E', '5'),
  (2023, 117, NULL, 'A', '8'),
  (2023, 117, NULL, 'B', '10'),
  (2023, 117, NULL, 'C', '80'),
  (2023, 117, NULL, 'D', '100'),
  (2023, 117, NULL, 'E', '1000'),
  (2023, 118, NULL, 'A', 'I.'),
  (2023, 118, NULL, 'B', 'II.'),
  (2023, 118, NULL, 'C', 'III.'),
  (2023, 118, NULL, 'D', 'IV.'),
  (2023, 118, NULL, 'E', 'V.'),
  (2023, 119, NULL, 'A', '756.'),
  (2023, 119, NULL, 'B', '533.'),
  (2023, 119, NULL, 'C', '76.'),
  (2023, 119, NULL, 'D', '53.'),
  (2023, 119, NULL, 'E', '13.'),
  (2023, 120, NULL, 'A', 'Os mesmos.'),
  (2023, 120, NULL, 'B', 'Mais intensos.'),
  (2023, 120, NULL, 'C', 'Menos intensos.'),
  (2023, 120, NULL, 'D', 'Menos intenso para L1 e o mesmo para L3.'),
  (2023, 120, NULL, 'E', 'Mais intenso para L1 e menos intenso para L3.'),
  (2023, 121, NULL, 'A', 'Potássio.'),
  (2023, 121, NULL, 'B', 'Cálcio.'),
  (2023, 121, NULL, 'C', 'Magnésio.'),
  (2023, 121, NULL, 'D', 'Zinco.'),
  (2023, 121, NULL, 'E', 'Ferro.'),
  (2023, 122, NULL, 'A', 'Somente do calor latente de vaporização.'),
  (2023, 122, NULL, 'B', 'Somente do calor latente de condensação.'),
  (2023, 122, NULL, 'C', 'Do calor sensível e do calor latente de vaporização.'),
  (2023, 122, NULL, 'D', 'Do calor sensível e do calor latente de condensação.'),
  (2023, 122, NULL, 'E', 'Do calor latente de condensação e do calor latente de vaporização.'),
  (2023, 123, NULL, 'A', 'Fenacetina.'),
  (2023, 123, NULL, 'B', 'Paracetamol.'),
  (2023, 123, NULL, 'C', 'Dipirona sódica.'),
  (2023, 123, NULL, 'D', 'Diclofenaco sódico.'),
  (2023, 123, NULL, 'E', 'Butilbrometo de escopolamina.'),
  (2023, 124, NULL, 'A', '30'),
  (2023, 124, NULL, 'B', '42'),
  (2023, 124, NULL, 'C', '72'),
  (2023, 124, NULL, 'D', '288'),
  (2023, 124, NULL, 'E', '360'),
  (2023, 125, NULL, 'A', 'Todos normais.'),
  (2023, 125, NULL, 'B', 'Todos tetrassômicos.'),
  (2023, 125, NULL, 'C', 'Apenas normais ou tetrassômicos'),
  (2023, 125, NULL, 'D', 'Apenas trissômicos ou tetrassômicos'),
  (2023, 125, NULL, 'E', 'Normais, trissômicos ou tetrassômicos.'),
  (2023, 126, NULL, 'A', 'Basicidade.'),
  (2023, 126, NULL, 'B', 'Lipofilicidade.'),
  (2023, 126, NULL, 'C', 'Caráter iônico.'),
  (2023, 126, NULL, 'D', 'Cadeia carbônica.'),
  (2023, 126, NULL, 'E', 'Estado de oxidação.'),
  (2023, 127, NULL, 'A', 'ATP.'),
  (2023, 127, NULL, 'B', 'Água.'),
  (2023, 127, NULL, 'C', 'NADH.'),
  (2023, 127, NULL, 'D', 'Dióxido de carbono.'),
  (2023, 127, NULL, 'E', 'Citocromo c oxidase.'),
  (2023, 128, NULL, 'A', 'Forem ambas audíveis.'),
  (2023, 128, NULL, 'B', 'Tiverem a mesma potência.'),
  (2023, 128, NULL, 'C', 'Tiverem a mesma frequência.'),
  (2023, 128, NULL, 'D', 'Tiverem a mesma intensidade.'),
  (2023, 128, NULL, 'E', 'Propagarem-se com velocidades diferentes.'),
  (2023, 129, NULL, 'A', 'Saliva, por consequência da atividade de enzimas.'),
  (2023, 129, NULL, 'B', 'Sangue, em função das hemácias e leucócitos.'),
  (2023, 129, NULL, 'C', 'Lágrima, em razão da concentração de sais.'),
  (2023, 129, NULL, 'D', 'Urina, pela presença de moléculas de ureia.'),
  (2023, 129, NULL, 'E', 'Leite, por causa do alto teor de gorduras.'),
  (2023, 130, NULL, 'A', 'Ter a durabilidade de uma cerâmica e ser totalmente biodegradável.'),
  (2023, 130, NULL, 'B', 'Ser tão durável quanto uma cerâmica e ter alta condutividade térmica.'),
  (2023, 130, NULL, 'C', 'Ser um mau condutor térmico e aumentar o resíduo biodegradável na natureza.'),
  (2023, 130, NULL, 'D', 'Ter baixa condutividade térmica e reduzir o resíduo não biodegradável na natureza.'),
  (2023, 130, NULL, 'E', 'Ter alta condutividade térmica e possibilitar a degradação do material no meio ambiente.'),
  (2023, 131, NULL, 'A', 'Maior densidade.'),
  (2023, 131, NULL, 'B', 'Menor viscosidade.'),
  (2023, 131, NULL, 'C', 'Maior volume de gás dissolvido.'),
  (2023, 131, NULL, 'D', 'Menor massa de solutos dissolvidos.'),
  (2023, 131, NULL, 'E', 'Maior temperatura de congelamento.'),
  (2023, 132, NULL, 'A', '![Alternativa A](/midia/enem/2023/q132/q132-a.webp)'),
  (2023, 132, NULL, 'B', '![Alternativa B](/midia/enem/2023/q132/q132-b.webp)'),
  (2023, 132, NULL, 'C', '![Alternativa C](/midia/enem/2023/q132/q132-c.webp)'),
  (2023, 132, NULL, 'D', '![Alternativa D](/midia/enem/2023/q132/q132-d.webp)'),
  (2023, 132, NULL, 'E', '![Alternativa E](/midia/enem/2023/q132/q132-e.webp)'),
  (2023, 133, NULL, 'A', 'Retirar a parte polar da molécula.'),
  (2023, 133, NULL, 'B', 'Eliminar as insaturações do anel aromático.'),
  (2023, 133, NULL, 'C', 'Trocar o grupo aniônico por um grupo neutro.'),
  (2023, 133, NULL, 'D', 'Alterar o grupo aniônico por um grupo catiônico.'),
  (2023, 133, NULL, 'E', 'Modificar a cadeia carbônica para cadeia normal.'),
  (2023, 134, NULL, 'A', 'Nucléolos.'),
  (2023, 134, NULL, 'B', 'Lisossomos.'),
  (2023, 134, NULL, 'C', 'Ribossomos'),
  (2023, 134, NULL, 'D', 'Mitocôndrias'),
  (2023, 134, NULL, 'E', 'Cromossomos'),
  (2023, 135, NULL, 'A', '270.'),
  (2023, 135, NULL, 'B', '540.'),
  (2023, 135, NULL, 'C', '818.'),
  (2023, 135, NULL, 'D', '1 500.'),
  (2023, 135, NULL, 'E', '1 800.'),
  (2023, 136, NULL, 'A', '1.198,8'),
  (2023, 136, NULL, 'B', '1.296,0'),
  (2023, 136, NULL, 'C', '1.360,8'),
  (2023, 136, NULL, 'D', '4.665,6'),
  (2023, 136, NULL, 'E', '4.860,0'),
  (2023, 137, NULL, 'A', '2.000,00.'),
  (2023, 137, NULL, 'B', '2.500,00.'),
  (2023, 137, NULL, 'C', '3.250,00.'),
  (2023, 137, NULL, 'D', '4.500,00.'),
  (2023, 137, NULL, 'E', '9.000,00.'),
  (2023, 138, NULL, 'A', '20'),
  (2023, 138, NULL, 'B', '60'),
  (2023, 138, NULL, 'C', '64'),
  (2023, 138, NULL, 'D', '68'),
  (2023, 138, NULL, 'E', '80'),
  (2023, 139, NULL, 'A', 'Junho.'),
  (2023, 139, NULL, 'B', 'Julho.'),
  (2023, 139, NULL, 'C', 'Agosto.'),
  (2023, 139, NULL, 'D', 'Setembro.'),
  (2023, 139, NULL, 'E', 'Outubro.'),
  (2023, 140, NULL, 'A', 'Mediana = média < moda.'),
  (2023, 140, NULL, 'B', 'Mediana = moda < média.'),
  (2023, 140, NULL, 'C', 'Mediana < média < moda.'),
  (2023, 140, NULL, 'D', 'Moda < média < mediana.'),
  (2023, 140, NULL, 'E', 'Moda < mediana < média.'),
  (2023, 141, NULL, 'A', '![Alternativa A](/midia/enem/2023/q141/e698edb1-adc0-416b-9370-c20a7e878259.webp)'),
  (2023, 141, NULL, 'B', '![Alternativa B](/midia/enem/2023/q141/b5f5bdf5-2251-4326-9877-ce9c2d831600.webp)'),
  (2023, 141, NULL, 'C', '![Alternativa C](/midia/enem/2023/q141/d241fadb-6516-4ca8-aa9b-e72fff314881.webp)'),
  (2023, 141, NULL, 'D', '![Alternativa D](/midia/enem/2023/q141/1dcce683-4ef7-4862-b554-3e3c66de54c3.webp)'),
  (2023, 141, NULL, 'E', '![Alternativa E](/midia/enem/2023/q141/7b4de18d-92ca-488f-8419-ec95d852a135.webp)'),
  (2023, 142, NULL, 'A', '50'),
  (2023, 142, NULL, 'B', '60'),
  (2023, 142, NULL, 'C', '80'),
  (2023, 142, NULL, 'D', '140'),
  (2023, 142, NULL, 'E', '150'),
  (2023, 143, NULL, 'A', '10'),
  (2023, 143, NULL, 'B', '11'),
  (2023, 143, NULL, 'C', '13'),
  (2023, 143, NULL, 'D', '30'),
  (2023, 143, NULL, 'E', '33'),
  (2023, 144, NULL, 'A', '0,3'),
  (2023, 144, NULL, 'B', '0,5'),
  (2023, 144, NULL, 'C', '0,9'),
  (2023, 144, NULL, 'D', '1,8'),
  (2023, 144, NULL, 'E', '2,7'),
  (2023, 145, NULL, 'A', '![Alternativa A](/midia/enem/2023/q145/b794885b-0519-4e72-87e0-93de02461252.webp)'),
  (2023, 145, NULL, 'B', '![Alternativa B](/midia/enem/2023/q145/57b5461f-1924-4599-9914-4b148b722d7c.webp)'),
  (2023, 145, NULL, 'C', '![Alternativa C](/midia/enem/2023/q145/d7e46a12-9912-4fad-8d9d-225859b42312.webp)'),
  (2023, 145, NULL, 'D', '![Alternativa D](/midia/enem/2023/q145/7a03bf64-9ae1-4137-924d-e1c6110fd1a3.webp)'),
  (2023, 145, NULL, 'E', '![Alternativa E](/midia/enem/2023/q145/5be53460-7a9a-4138-8d62-ac01b26993d6.webp)'),
  (2023, 146, NULL, 'A', 'Há somente uma solução possível, e as somas em cada lado do triângulo são iguais a 7.'),
  (2023, 146, NULL, 'B', 'Há somente uma solução possível, e as somas em cada lado do triângulo são iguais a 9.'),
  (2023, 146, NULL, 'C', 'Há somente duas soluções possíveis, uma em que as somas em cada lado do triângulo são iguais a 7 e outra em que as somas são iguais a 9.'),
  (2023, 146, NULL, 'D', 'Há somente duas soluções possíveis, uma em que as somas em cada lado do triângulo são iguais a 9 e outra em que as somas são iguais a 12.'),
  (2023, 146, NULL, 'E', 'Há somente duas soluções possíveis, uma em que as somas em cada lado do triângulo são iguais a 10 e outra em que as somas são iguais a 11.'),
  (2023, 147, NULL, 'A', '1'),
  (2023, 147, NULL, 'B', '4'),
  (2023, 147, NULL, 'C', '6'),
  (2023, 147, NULL, 'D', '7'),
  (2023, 147, NULL, 'E', '8'),
  (2023, 148, NULL, 'A', '![Alternativa A](/midia/enem/2023/q148/5caf269a-1856-41a0-8c13-b8ad7c53b935.webp)'),
  (2023, 148, NULL, 'B', '![Alternativa B](/midia/enem/2023/q148/43a6cfb3-4059-4789-b8cc-5c60dc86d06c.webp)'),
  (2023, 148, NULL, 'C', '![Alternativa C](/midia/enem/2023/q148/16d931ae-49d5-4a30-9acf-8c5ad6e8eabb.webp)'),
  (2023, 148, NULL, 'D', '![Alternativa D](/midia/enem/2023/q148/5de1f078-227d-45d8-9c32-d593632fbd05.webp)'),
  (2023, 148, NULL, 'E', '![Alternativa E](/midia/enem/2023/q148/a642bb31-dc04-4195-beb4-3a3dfbade22c.webp)'),
  (2023, 149, NULL, 'A', '1 : 5.'),
  (2023, 149, NULL, 'B', '1 : 11.'),
  (2023, 149, NULL, 'C', '1 : 55.'),
  (2023, 149, NULL, 'D', '1 : 5000.'),
  (2023, 149, NULL, 'E', '1 : 500 000.'),
  (2023, 150, NULL, 'A', 'C = 0,9q'),
  (2023, 150, NULL, 'B', 'C = 0,1q'),
  (2023, 150, NULL, 'C', 'C = 1 − 0,1q'),
  (2023, 150, NULL, 'D', 'C = 1 − 0,9q'),
  (2023, 150, NULL, 'E', 'C = q − 10'),
  (2023, 151, NULL, 'A', '3'),
  (2023, 151, NULL, 'B', '4'),
  (2023, 151, NULL, 'C', '6'),
  (2023, 151, NULL, 'D', '7'),
  (2023, 151, NULL, 'E', '9'),
  (2023, 152, NULL, 'A', 'I.'),
  (2023, 152, NULL, 'B', 'II.'),
  (2023, 152, NULL, 'C', 'III.'),
  (2023, 152, NULL, 'D', 'IV.'),
  (2023, 152, NULL, 'E', 'V.'),
  (2023, 153, NULL, 'A', 'I.'),
  (2023, 153, NULL, 'B', 'II.'),
  (2023, 153, NULL, 'C', 'III.'),
  (2023, 153, NULL, 'D', 'IV.'),
  (2023, 153, NULL, 'E', 'V.'),
  (2023, 154, NULL, 'A', 'Cone.'),
  (2023, 154, NULL, 'B', 'Setor circular.'),
  (2023, 154, NULL, 'C', 'Segmento circular.'),
  (2023, 154, NULL, 'D', 'Triângulo isósceles.'),
  (2023, 154, NULL, 'E', 'Arco de circunferência.'),
  (2023, 155, NULL, 'A', '1.000'),
  (2023, 155, NULL, 'B', '900'),
  (2023, 155, NULL, 'C', '600'),
  (2023, 155, NULL, 'D', '500'),
  (2023, 155, NULL, 'E', '400'),
  (2023, 156, NULL, 'A', '6'),
  (2023, 156, NULL, 'B', '8'),
  (2023, 156, NULL, 'C', '10'),
  (2023, 156, NULL, 'D', '14'),
  (2023, 156, NULL, 'E', '24'),
  (2023, 157, NULL, 'A', '10'),
  (2023, 157, NULL, 'B', '20'),
  (2023, 157, NULL, 'C', '30'),
  (2023, 157, NULL, 'D', '50'),
  (2023, 157, NULL, 'E', '70'),
  (2023, 158, NULL, 'A', '1'),
  (2023, 158, NULL, 'B', '2'),
  (2023, 158, NULL, 'C', '3'),
  (2023, 158, NULL, 'D', '4'),
  (2023, 158, NULL, 'E', '5'),
  (2023, 159, NULL, 'A', '2'),
  (2023, 159, NULL, 'B', '4'),
  (2023, 159, NULL, 'C', '6'),
  (2023, 159, NULL, 'D', '12'),
  (2023, 159, NULL, 'E', '18'),
  (2023, 160, NULL, 'A', 'Tipo I, pois p1 < p2 < p3.'),
  (2023, 160, NULL, 'B', 'Tipo I, pois tem menor quantidade de caracteres.'),
  (2023, 160, NULL, 'C', 'Tipo II, pois tem maior quantidade de letras.'),
  (2023, 160, NULL, 'D', 'Tipo III, pois p3 < p2 < p1'),
  (2023, 160, NULL, 'E', 'Tipo III, pois tem maior quantidade de caracteres.'),
  (2023, 161, NULL, 'A', '6,7%'),
  (2023, 161, NULL, 'B', '10%'),
  (2023, 161, NULL, 'C', '20%'),
  (2023, 161, NULL, 'D', '21,5%'),
  (2023, 161, NULL, 'E', '23,3%'),
  (2023, 162, NULL, 'A', 'Y = 250x'),
  (2023, 162, NULL, 'B', 'Y = 500x'),
  (2023, 162, NULL, 'C', 'Y = 750x'),
  (2023, 162, NULL, 'D', 'Y = 250x + 500'),
  (2023, 162, NULL, 'E', 'Y = 500x + 250'),
  (2023, 163, NULL, 'A', '![Alternativa A](/midia/enem/2023/q163/71c51165-c400-4d10-bb4b-c03ed19ff5ad.webp)'),
  (2023, 163, NULL, 'B', '![Alternativa B](/midia/enem/2023/q163/e04c3016-712a-4e6b-a9e5-be3505a57d41.webp)'),
  (2023, 163, NULL, 'C', '![Alternativa C](/midia/enem/2023/q163/1706f84a-c72a-48c1-982b-708ed91bcc8a.webp)'),
  (2023, 163, NULL, 'D', '![Alternativa D](/midia/enem/2023/q163/d49e3db4-31ee-4123-9a19-599e0b473503.webp)'),
  (2023, 163, NULL, 'E', '![Alternativa E](/midia/enem/2023/q163/7f6e3bbf-ef4c-4a6f-9fdb-407513158e78.webp)'),
  (2023, 164, NULL, 'A', 'Indígenas.'),
  (2023, 164, NULL, 'B', 'Gestantes.'),
  (2023, 164, NULL, 'C', 'Doentes crônicos.'),
  (2023, 164, NULL, 'D', 'Adultos entre 20 e 29 anos.'),
  (2023, 164, NULL, 'E', 'Crianças de 6 meses a 2 anos.'),
  (2023, 165, NULL, 'A', '1,20.'),
  (2023, 165, NULL, 'B', '1,35.'),
  (2023, 165, NULL, 'C', '1,65.'),
  (2023, 165, NULL, 'D', '1,80.'),
  (2023, 165, NULL, 'E', '1,95.'),
  (2023, 166, NULL, 'A', 'Segunda-feira.'),
  (2023, 166, NULL, 'B', 'Terça-feira.'),
  (2023, 166, NULL, 'C', 'Quarta-feira.'),
  (2023, 166, NULL, 'D', 'Quinta-feira.'),
  (2023, 166, NULL, 'E', 'Sexta-feira.'),
  (2023, 167, NULL, 'A', '(5,0 ; 5,5).'),
  (2023, 167, NULL, 'B', '(8,0 ; 8,5).'),
  (2023, 167, NULL, 'C', '(11,5 ; 12,5).'),
  (2023, 167, NULL, 'D', '(19,5 ; 20,5).'),
  (2023, 167, NULL, 'E', '(3,5 ; 4,0).'),
  (2023, 168, NULL, 'A', '![Alternativa A](/midia/enem/2023/q168/a5689a77-7cbd-4f5f-b548-eef2a3fee87f.webp)'),
  (2023, 168, NULL, 'B', '![Alternativa B](/midia/enem/2023/q168/67248715-8948-439d-9770-a652c76ac110.webp)'),
  (2023, 168, NULL, 'C', '![Alternativa C](/midia/enem/2023/q168/4d9a67e0-9136-42e4-855e-c72b0b876d28.webp)'),
  (2023, 168, NULL, 'D', '![Alternativa D](/midia/enem/2023/q168/24184847-9c76-40d3-9c78-44a35f0600e8.webp)'),
  (2023, 168, NULL, 'E', '![Alternativa E](/midia/enem/2023/q168/adeb932f-030f-4190-9b20-33a4a5f968f5.webp)'),
  (2023, 169, NULL, 'A', '![Alternativa A](/midia/enem/2023/q169/0ad62fa9-ccdd-40b7-95e6-024319a5c9bc.webp)'),
  (2023, 169, NULL, 'B', '![Alternativa B](/midia/enem/2023/q169/74afb699-867b-4b47-8fa9-9c0fddd6db14.webp)'),
  (2023, 169, NULL, 'C', '![Alternativa C](/midia/enem/2023/q169/23fe5ab4-dc1d-4693-8a62-c17abdd5c5cb.webp)'),
  (2023, 169, NULL, 'D', '![Alternativa D](/midia/enem/2023/q169/9394f679-b291-4e10-9384-b1f2c2dba975.webp)'),
  (2023, 169, NULL, 'E', '![Alternativa E](/midia/enem/2023/q169/5037e73b-aa7f-43fd-baa8-4f70d9f0f498.webp)'),
  (2023, 170, NULL, 'A', 'Ótimo.'),
  (2023, 170, NULL, 'B', 'Bom.'),
  (2023, 170, NULL, 'C', 'Normal.'),
  (2023, 170, NULL, 'D', 'Ruim.'),
  (2023, 170, NULL, 'E', 'Péssimo.'),
  (2023, 171, NULL, 'A', '741'),
  (2023, 171, NULL, 'B', '1 040'),
  (2023, 171, NULL, 'C', '1 460'),
  (2023, 171, NULL, 'D', '2 100'),
  (2023, 171, NULL, 'E', '5 200'),
  (2023, 172, NULL, 'A', '0° < α < 90°'),
  (2023, 172, NULL, 'B', 'α = 90°'),
  (2023, 172, NULL, 'C', '90° < α < 180°'),
  (2023, 172, NULL, 'D', 'α = 180°'),
  (2023, 172, NULL, 'E', '180° < α < 360°'),
  (2023, 173, NULL, 'A', '![Alternativa A](/midia/enem/2023/q173/58763f45-39e0-4355-b932-75233adbdf21.webp)'),
  (2023, 173, NULL, 'B', '![Alternativa B](/midia/enem/2023/q173/81adc538-3ad2-4ced-9a2f-9a7f5f247c20.webp)'),
  (2023, 173, NULL, 'C', '![Alternativa C](/midia/enem/2023/q173/5d5d774d-009d-44a6-a774-55719c5547bf.webp)'),
  (2023, 173, NULL, 'D', '![Alternativa D](/midia/enem/2023/q173/3464da35-f15a-4506-b75a-168a26ff4664.webp)'),
  (2023, 173, NULL, 'E', '![Alternativa E](/midia/enem/2023/q173/146d0f23-94de-4fd7-ae01-2d31285103d3.webp)'),
  (2023, 174, NULL, 'A', 'A6.'),
  (2023, 174, NULL, 'B', 'H1.'),
  (2023, 174, NULL, 'C', 'H6.'),
  (2023, 174, NULL, 'D', 'I1.'),
  (2023, 174, NULL, 'E', 'I6.'),
  (2023, 175, NULL, 'A', '4,68'),
  (2023, 175, NULL, 'B', '6,30'),
  (2023, 175, NULL, 'C', '9,30'),
  (2023, 175, NULL, 'D', '10,50'),
  (2023, 175, NULL, 'E', '10,65'),
  (2023, 176, NULL, 'A', '59'),
  (2023, 176, NULL, 'B', '83'),
  (2023, 176, NULL, 'C', '86'),
  (2023, 176, NULL, 'D', '89'),
  (2023, 176, NULL, 'E', '92'),
  (2023, 177, NULL, 'A', '![Alternativa A](/midia/enem/2023/q177/3837d9d0-2ff6-49d7-affa-9bb60aacb00a.webp)'),
  (2023, 177, NULL, 'B', '![Alternativa B](/midia/enem/2023/q177/262c33a1-0c7b-494c-9bd4-92d308154b59.webp)'),
  (2023, 177, NULL, 'C', '![Alternativa C](/midia/enem/2023/q177/b9b5c23e-3ae9-4f92-9500-a1bda3ed5638.webp)'),
  (2023, 177, NULL, 'D', '![Alternativa D](/midia/enem/2023/q177/03cd2618-be50-4803-b159-da8033fdeb8d.webp)'),
  (2023, 177, NULL, 'E', '![Alternativa E](/midia/enem/2023/q177/0624eace-e934-40dc-895c-a505c0c9f183.webp)'),
  (2023, 178, NULL, 'A', '![Alternativa A](/midia/enem/2023/q178/ad5cc202-0c4f-44fb-aa1a-ec86c2f86da4.webp)'),
  (2023, 178, NULL, 'B', '![Alternativa B](/midia/enem/2023/q178/c3b0946f-0e59-4928-858d-3f0a8887fb80.webp)'),
  (2023, 178, NULL, 'C', '![Alternativa C](/midia/enem/2023/q178/f9e8ae9f-c9d6-4b83-9376-55b5ecba8a38.webp)'),
  (2023, 178, NULL, 'D', '![Alternativa D](/midia/enem/2023/q178/46326c50-0f0b-42cf-a1d5-65299d39a4fd.webp)'),
  (2023, 178, NULL, 'E', '![Alternativa E](/midia/enem/2023/q178/7ebc0f53-95db-497b-bc23-30cf64649c3a.webp)'),
  (2023, 179, NULL, 'A', 'Okosa urapum urapum urapum e okosa okosa urapum urapum urapum.'),
  (2023, 179, NULL, 'B', 'Okosa okosa urapum e okosa okosa okosa okosa urapum.'),
  (2023, 179, NULL, 'C', 'Okosa okosa urapum e okosa okosa okosa urapum.'),
  (2023, 179, NULL, 'D', 'Okosa urapum urapum e okosa urapum okosa urapum urapum.'),
  (2023, 179, NULL, 'E', 'Okosa okosa urapum e okosa okosa okosa okosa.'),
  (2023, 180, NULL, 'A', 'Outubro.'),
  (2023, 180, NULL, 'B', 'Novembro.'),
  (2023, 180, NULL, 'C', 'Dezembro.'),
  (2023, 180, NULL, 'D', 'Janeiro.'),
  (2023, 180, NULL, 'E', 'Fevereiro.')
) AS v(ano, numero, lingua, letra, texto)
JOIN questao q ON q.ano = v.ano AND q.numero = v.numero AND q.lingua_estrangeira IS NOT DISTINCT FROM v.lingua
ON CONFLICT DO NOTHING;

-- Conferência: a migration falha (e é desfeita) se alguma linha não encontrou suas chaves.
DO $$
DECLARE
  total_questoes integer := (SELECT COUNT(*) FROM questao WHERE ano = 2023);
  total_alternativas integer := (SELECT COUNT(*) FROM alternativa al JOIN questao q ON q.id = al.questao_id WHERE q.ano = 2023);
BEGIN
  IF total_questoes <> 185 OR total_alternativas <> 925 THEN
    RAISE EXCEPTION 'Carga do ENEM 2023 incompleta: % questões e % alternativas (esperado: 185 e 925)',
      total_questoes, total_alternativas;
  END IF;
END $$;
