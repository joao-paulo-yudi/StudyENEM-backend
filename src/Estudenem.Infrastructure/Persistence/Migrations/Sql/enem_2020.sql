-- =============================================================================
-- estudenem · Banco de questões do ENEM 2020 (1ª aplicação, caderno AZUL)
--
-- Gerado automaticamente por backend/tools/enem-import/importar_enem.py.
-- NÃO EDITE MANUALMENTE: altere o importador e gere o arquivo novamente.
-- Executado pela migration CargaEnem2020 (Estudenem.Infrastructure/Persistence/Migrations).
--
-- Fontes:
--   INEP, Microdados do ENEM 2020 (ITENS_PROVA_2020.csv): gabarito oficial, habilidade,
--     parâmetros da TRI e itens desconsiderados.
--   API pública enem.dev: enunciados, alternativas e imagens das questões 6 a 143, 145 a 167, 169 a 178 e 180; 1 a 5 de espanhol.
--   INEP, caderno azul (transcrição em tools/enem-import/transcricoes): questões 144, 168 e 179.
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
  ('CH', 'Sociologia', 'Cultura, identidade e movimentos sociais'),
  ('CH', 'Sociologia', 'Trabalho e sociedade'),
  ('CH', 'Sociologia', 'Cidadania, Estado e direitos'),
  ('CH', 'Sociologia', 'Tecnologia, mídia e sociedade'),
  ('CN', 'Física', 'Mecânica: movimento e forças'),
  ('CN', 'Física', 'Eletricidade e magnetismo'),
  ('CN', 'Física', 'Ondas, óptica e radiação'),
  ('CN', 'Física', 'Calor e termodinâmica'),
  ('CN', 'Química', 'Modelos atômicos e tabela periódica'),
  ('CN', 'Química', 'Transformações e reações químicas'),
  ('CN', 'Química', 'Estequiometria e grandezas químicas'),
  ('CN', 'Química', 'Materiais, ligações e propriedades'),
  ('CN', 'Química', 'Soluções, ácidos, bases e sais'),
  ('CN', 'Química', 'Radioatividade'),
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
  ('MT', 'Matemática', 'Análise combinatória'),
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
  ('CH', 2020, 501.4889, 112.3099, 3000, 0.0288, 0.0501),
  ('CN', 2020, 501.1445, 113.1023, 3000, 0.0292, 0.0506),
  ('MT', 2020, 500.02, 129.646, 3000, 0.0287, 0.0501)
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
  (2020, 1, 1, 'espanhol', 'LC', 'Espanhol', 'Interpretação de texto em língua espanhola', 7, 23296, '**Pablo Pueblo**

Regresa un hombre en silencio  
De su trabajo cansado  
Su paso no lleva prisa  
Su sombra nunca lo alcanza

Lo espera el barrio de siempre  
Con el farol en la esquina  
Con la basura allá en frente  
Y el ruido de la cantina

Pablo Pueblo  
llega hasta el zaguán oscuro  
Y vuelve a ver las paredes  
Con las viejas papeletas  
Que prometían futuros  
en lides politiqueras  
Y en su cara se dibuja  
la decepción de la espera.

**BLADES. R.** DisponíveI em: http://rubenblades.com. _Acesso em: 26 jun. 2012 (fragmento)_

Rubén Blades é um compositor panamenho de canções socialmente engajadas. O título Pablo Pueblo, associado ao conteúdo da letra da canção, revela uma crítica social ao', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 2 (espanhol) · LC · Espanhol · Interpretação de texto em língua espanhola · H7
  (2020, 2, 1, 'espanhol', 'LC', 'Espanhol', 'Interpretação de texto em língua espanhola', 7, 54896, '**Los propietarios de la libertad**

Las palabras cumplen ciclos; las actitudes también. Sin embargo, cuando las palabras designan actitudes, los ciclos se vuelven más complejos. Cuando el hoy tan denostado Sartre puso la palabra compromiso sobre el tapete y hasta Mac Leish publicó un libro sobre la responsabilidad de los intelectuales, estas dos palabras, compromiso y responsabilidad, designaban actitudes que, sin ser gemelas, eran bastante afines. Salvo contadas excepciones, los intelectuales de entonces los hicieron suyas y, equivocados o no, dijeron sin eufemismos por  
qué empeño se la jugaban.

Los intelectuales latinoamericanos tambiéncomprendieron dónde estaba esta vez el enemigo. Sólo entonces empezó la mala prensa. Los grandes pontífices de la propaganda subrayaron una y otra vez la palabra libertad y denostaron el compromiso. Libertad no era librarse de Batista o de Somoza, sino mantener la prensa libre. Libertad es la emocionada comprobación de que la gran prensa norteamericana es capaz de descubrir que Lumumba o Aliende fueron liquidados por la CIA, sin poner el acento en que eso no sirve para resucitarlos.

¿Y compromiso? Es la actitud que adoptan ciertos intelectuales, cuya carga ideológica perjudica notoriamente su arte. Después de todo, ¿cómo se atrevena frecuentar las provincias del espiritu, si es público y notorio que tales ámbitos son patrimonio exclusivo de los propietarios de la Iibertad?

**BENEDETTI, M**. _Perplejidades de fin de siglo_. Buenos Aires: Sudamericana, 1993 (adaptado)

Transformar palavras em atitudes tem sido um dos grandes dilemas dos intelectuais. Ao ponderar sobre essa temática, o autor, um dos grandes críticos e literatos latino-americanos da atualidade, leva o leitor a perceber que', 'C', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 3 (espanhol) · LC · Espanhol · Interpretação de texto em língua espanhola · H6
  (2020, 3, 1, 'espanhol', 'LC', 'Espanhol', 'Interpretação de texto em língua espanhola', 6, 86186, '**La violencia como bella arte**

Pues bien, ‘Relatos Salvajes’, de Damián Szifrón, es  
sobre todo un brilhante esfuerzo por poner rostro, por  
fotografiar, a la parte de la violencia que tanto cuesta ver  
en el cine. De repente, el director argentino coloca la  
espectador ante el espectáculo, digamos putrefacto, de  
una sociedad enferma de su propia indolencia,  
anestesiada por su ira, incapaz de entender el origen de  
la insatisfacción que la habita. ¿Cómo se quedan? Sí,  
estamos delante de la una película vocacionalmente  
violenta, obligadamente salvaje, pero, y sobre todo,  
deslumbrante en su claridad.  
Más allá del esplendor sabio de una producción  
perfecta, lo que más duele, lo que más divierte, lo que  
más conmueve es la sensación de reconocimiento. Cada  
uno de los damnificados, pese a su acento marcadamente  
argentino, somos nosotros. O, mejor, cada insulto  
proferido, y no siempre entendido, es nuestro, en algún  
momento ha salido de nuestra boca. O saldrá.  
La violencia no es sólo eso que tanto desagrada a los  
profesionales del buen gusto, a los programadores de  
ópera o a los filósofos de la nada; la violencia, la  
realmente insoportable, es también una cuestión de  
actitud, un simple gesto. Y esa violencia está por todas  
partes, está dentro. Y Szifrón acierta a retrataria tan  
fielmente que no queda otra cosa que romper a reír.  
Aunque sólo sea de simple desesperación. Brillante,  
magistral incluso.

**MARTÍNEZ, L**. Disponível em: www.elmundo.es. _Acesso em: 13 abr. 2015_ (adaptado).

Nessa resenha crítica acerca do filme Relatos Salvajes, o autor evidencia o', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 4 (espanhol) · LC · Espanhol · Interpretação de texto em língua espanhola · H8
  (2020, 4, 1, 'espanhol', 'LC', 'Espanhol', 'Interpretação de texto em língua espanhola', 8, 111973, 'Oye, Pito, ésta es: la vida bruta de un boy  
mis tierras eran  
nuevo méxico, colorado,  
california, arizona, tejas,  
y muchos otros senderos,  
aún cuando la luz existía  
sonrientemente  
en las palabras  
de mis antepasados…  
era entonces hombre,  
maduro y sencillo  
como los cerros y los peñascos,  
y mi cultura era el atole,  
el chaquehue, y los buenos días;  
mi idioma cantaba  
versículos  
por los cañones  
de tierra roja  
y tierra amarilla…  
Hoy sí, hoy ya no soy  
mejicano ni hispano  
ni tampoco americano,  
pero soy — y bien lo siento ser —  
una sombra del pasado  
y un esfuerzo  
hacia el futuro…

**SÁNCHEZ. R**. Disponível em: www.materialdelectura.unam.mx. _Acesso em: 4 dez. 2017._

Ao abordar a expropriação de territórios mexicanos pelos Estados Unidos, o eu lírico do poema revela um(a)', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 5 (espanhol) · LC · Espanhol · Interpretação de texto em língua espanhola · H5
  (2020, 5, 1, 'espanhol', 'LC', 'Espanhol', 'Interpretação de texto em língua espanhola', 5, 62053, 'Poco después apareció en casa de Elisenda Morales,  
arrastrando su cansancio y las contrariedades de un largo  
día que habla dejado su ánimo en ruínas. A pesar de todo,  
supo resistirlo, y cuando ella le ofreció una copa de  
mistela, abandonó su asiento para ir hasta la tienda en  
busca de algo más estimulante.  
Allí, en el corredor dela casa, en taburetes separados,  
recibieron los primeros cálidos soplos de la noche. Con su  
habitual entereza, Elisenda entró a conectar la luz de la  
sala, sofocando parte de su reflejo, mientras comentaba  
que así estarían mejor. Al menos, pensó el tio Camarillo,  
no habia sacado la lámpara como otras veces, ni le había  
entregado alguno de sus álbumes, y parecía en cambio  
decidida a mantener en ascuas al vecindario. Aquélla fue  
la primera vez que en mucho tiempo dejaron de lado el  
tema de las rentas, para entrar con pies de plomo en el  
espinoso terreno de las confidencias.

**SÁNCHEZ, H. El héroe de la familia. Bogotá. Tercer Mundo, 1988.**

No texto, no qual é narrada a visita à casa de uma personagem, a expressão “entrar con pies de plomo” é utilizada para se referir ao(à)', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 6 · LC · Língua Portuguesa · Gêneros textuais e funções da linguagem · H19
  (2020, 6, 1, NULL, 'LC', 'Língua Portuguesa', 'Gêneros textuais e funções da linguagem', 19, 63448, '_Vou-me embora p’ra Pasárgada_ foi o poema de mais longa gestação em toda a minha obra. Vi pela primeira vez esse nome Pasárgada quando tinha os meus dezesseis anos e foi num a autor grego. \[…\] Esse nome de Pasárgada, que significa “campo dos persas” ou “tesouro dos persas”, suscitou na minha imaginação uma paisagem fabulosa, um país de delícias, como o de _L’invitation au Voyage_, de Baudelaire. Mais de vinte anos depois, quando eu morava só na minha casa da Rua do Curvelo, num momento de fundo desânimo, da mais aguda sensação de tudo o que eu não tinha feito em minha vida por motivo da doença, saltou-me de súbito do subconsciente este grito estapafúrdio: “Vou-me embora p’ra Pasárgada!” Senti na redondilha a primeira célula de um poema, e tentei realizá-lo, mas fracassei. Alguns anos depois, em idênticas circunstâncias de desalento e tédio, me ocorreu o mesmo desabafo de evasão da “vida besta”. Desta vez o poema saiu sem esforço como se já estivesse pronto dentro de mim. Gosto desse poema porque vejo nele, em escorço, toda a minha vida; \[…\] Não sou arquiteto, como meu pai desejava, não fiz nenhuma casa, mas reconstruí e “não de uma forma imperfeita neste mundo de aparências”, uma cidade ilustre, que hoje não é mais a Pasárgada de Ciro, e sim a “minha” Pasárgada.

BANDEIRA, M. **Itinerário de Pasárgada**. Rio de Janeiro: Nova Fronteira; Brasília: INL, 1984.

Os processos de interação comunicativa preveem a presença ativa de múltiplos elementos da comunicação, entre os quais se destacam as funções da linguagem. Nesse fragmento, a função da linguagem predominante é a', 'C', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 7 · LC · Língua Portuguesa · Variação linguística e norma-padrão · H25
  (2020, 7, 1, NULL, 'LC', 'Língua Portuguesa', 'Variação linguística e norma-padrão', 25, 112130, '![](/midia/enem/2020/q007/8cae3db7-3d36-4e39-a58d-1ae299222289.webp)

Disponível em: www.globofilmes.globo.com. Acesso em: 13 dez. 2017 (adaptado).

A frase, título do filme, reproduz uma variedade linguística recorrente na fala de muitos brasileiros. Essa estrutura caracteriza-se pelo(a)', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 8 · LC · Artes · Produção e recepção de textos artísticos · H14
  (2020, 8, 1, NULL, 'LC', 'Artes', 'Produção e recepção de textos artísticos', 14, 21377, '_Slam_ do Corpo é um encontro pensado para surdos e ouvintes, existente desde 2014, em São Paulo. Uma iniciativa pioneira do grupo Corposinalizante, criado em 2008. (Antes de seguirmos, vale a explicação: o termo _slam_ vem do inglês e significa — numa nova acepção para o verbo geralmente utilizado para dizer “bater com força” — a “poesia falada nos ritmos das palavras e da cidade”). Nos saraus, o primeiro objetivo foi o de botar os poemas em Libras na roda, colocar os surdos para circular e entender esse encontro entre a poesia e a língua de sinais, compreender o encontro dessas duas línguas. Poemas de autoria própria, três minutos, um microfone. Sem figurino, nem adereços, nem  acompanhamento musical. O que vale é modular a voz e o corpo, um trabalho artesanal de tornar a palavra “visível”, numa arena cujo objetivo maior é o de emocionar a plateia, tirar o público da passividade, seja pelo humor, horror,  caos, doçura e outras tantas sensações.

NOVELLI. O. Poesia incorporada. Revista Continente, n. 189. set. 2016 (adaptado).

Na prática artística mencionada no texto, o corpo assume papel de destaque ao articular diferentes linguagens com o intuito de', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 9 · LC · Língua Portuguesa · Gêneros textuais e funções da linguagem · H20
  (2020, 9, 1, NULL, 'LC', 'Língua Portuguesa', 'Gêneros textuais e funções da linguagem', 20, 112138, 'É possível afirmar que muitas expressões idiomáticas transmitidas pela cultura regional possuem autores anônimos, no entanto, algumas delas surgiram em consequência de contextos históricos bem curiosos. “Aquele é um cabra da peste” é um bom exemplo dessas construções.

Para compreender essa expressão tão repetida no Nordeste brasileiro, faz-se necessário voltar o olhar para o século 16. “Cabra” remete à forma com que os navegadores portugueses chamavam os índios. Já “peste” estaria ligada à questão da superação e resistência, ou mesmo uma associação com o diabo. Assim, com o passar dos anos, passou-se a utilizar tal expressão para denominar qualquer indivíduo que se mostre corajoso, ou mesmo insolente, já que a expressão pode ter caráter positivo ou negativo. Aliás, quem já não ficou de “nhenhe-nhém” por aí? O termo, que normalmente tem significado de conversa interminável, monótona ou resmungo, tem origem no tupi-guarani e “nhém” significa “falar”.

Disponível em: http:///leiturasdahistoria.uol.com.br. Acesso em: 13 dez. 2017

A leitura do texto permite ao leitor entrar em contato com', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 10 · LC · Língua Portuguesa · Texto argumentativo e intencionalidade · H23
  (2020, 10, 1, NULL, 'LC', 'Língua Portuguesa', 'Texto argumentativo e intencionalidade', 23, 112059, '**O ouro do século 21**

Cério, gadolínio, lutécio, promécio e érbio; sumário, térbio e disprósio; hólmio, túlio e itérbio. Essa lista de nomes esquisitos e pouco conhecidos pode parecer a escalação de um time de futebol, que ainda teria no banco de reservas lantânio, neodímio, praseodímio, európio, escândio e ítrio. Mas esses 17 metais, chamados de terras raras, fazem parte da vida de quase todos os humanos do planeta. Chamados por muitos de “ouro do século 21”, “elementos do futuro” ou “vitaminas da indústria”, eles estão nos materiais usados na fabricação de lâmpadas, telas de computadores, tablets e celulares, motores de carros elétricos, baterias e até turbinas eólicas. Apesar de tantas aplicações, o Brasil, dono da segunda maior reserva do mundo desses metais, parou de extraí-los e usá-los em 2002. Agora, volta a pensar em retomar sua  exploração.

SILVEIRA, E. Disponível em: www.revistaplaneta.com.br. Acesso em: 6 dez. 2017 (adaptado).

As aspas sinalizam expressões metafóricas empregadas intencionalmente pelo autor do texto para', 'C', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 11 · LC · Literatura · Texto literário e contexto de produção · H16
  (2020, 11, 1, NULL, 'LC', 'Literatura', 'Texto literário e contexto de produção', 16, 96433, 'Na sua imaginação perturbada sentia a natureza toda agitando-se para sufocá-la. Aumentavam as sombras. No céu, nuvens colossais e túmidas rolavam para o abismo do horizonte… Na várzea, ao clarão indeciso do crepúsculo, os seres tomavam ares de monstros… As montanhas, subindo ameaçadoras da terra, perfilavam-se tenebrosas… Os caminhos, espreguiçando-se sobre os campos, animavam-se quais serpentes infinitas… As árvores soltas choravam ao vento, como carpideiras fantásticas da natureza morta… Os aflitivos pássaros noturnos gemiam agouros com pios fúnebres. Maria quis fugir, mas os membros cansados não acudiam aos ímpetos do medo e deixavam-na prostrada em uma angústia desesperada.

ARANHA, J. P. G. **Canaã**. São Paulo: Ática, 1997.

No trecho, o narrador mobiliza recursos de linguagem que geram uma expressividade centrada na percepção da', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 12 · LC · Língua Portuguesa · Gêneros textuais e funções da linguagem · H20
  (2020, 12, 1, NULL, 'LC', 'Língua Portuguesa', 'Gêneros textuais e funções da linguagem', 20, 112112, '**TEXTO I**

É pau, é pedra, é o fim do caminho  
É um resto de toco, é um pouco sozinho  
É um caco de vidro, é a vida, é o sol  
É a noite, é a morte, é o laço, é o anzol  
É peroba-do-campo, é o nó da madeira  
Caingá, candeia, é o matita-pereira

TOM JOBIM. Águas de março. O **Tom de Jobim e o tal de João Bosco** (disco de bolso). Salvador: Zen Produtora, 1972 (fragmento).

**TEXTO II**  
A inspiração súbita e certeira do compositor serve ainda de exemplo do lema antigo: nada vem do nada. Para ninguém, nem mesmo para Tom Jobim. Duas fontes são razoavelmente conhecidas. A primeira é o poema O caçador de esmeraldas, do mestre parnasiano Olavo Bilac: “Foi em março, ao findar da chuva, quase à entrada/ do outono, quando a terra em sede requeimada/  
bebera longamente as águas da estação \[…\]”. E a outra é um ponto de macumba, gravado com sucesso por J. B. Carvalho, do Conjunto Tupi: “É pau, é pedra, é seixo miúdo, roda a baiana por cima de tudo”. Combinar Olavo  
Bilac e macumba já seria bom; mas o que se vê em Águas de março vai muito além: tudo se transforma numa outra coisa e numa outra música, que recompõem o mundo para nós.  
NESTROVSKI, A, O samba mais bonito do mundo. In: **Três** **canções de Tom Jobim**. São Paulo: Cosac Naify, 2004

Ao situar a composição no panorama cultural brasileiro, o Texto II destaca o(a)', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 13 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H28
  (2020, 13, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 28, 112089, '**Deu vontade de jogar, mas não sabe como reunir**  
**os amigos…**

Muitas vezes é difícil encontrar grupos para bater uma bola. Em função disso, estão sendo disponibilizados aplicativos que reúnem times e reservam espaços para os adeptos da paixão nacional. Num exemplo dessas iniciativas, é possível organizar uma partida de futebol, se inscrever para participar de um jogo, alugar campos e quadras, convidar jogadores. O aplicativo tem dois tipos  
de usuários: um que o usa como ferramenta de gestão do grupo, convidando amigos para jogar, vendo quem confirmou e avaliando os jogos. Outro usuário é o que busca partidas perto de onde ele está, caso de pessoas que estão de passagem numa cidade.

BENEDICTO. M.; MARLI, M. Bola na rede. **Retratos: a revista do IBGE**, n. 2, 2017 (adaptado).

A inter-relação entre tecnologia e sociedade tem estimulado a criação de aplicativos. Nesse texto, isso é percebido pelo desenvolvimento de aplicativos para', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 14 · LC · Artes · Produção e recepção de textos artísticos · H12
  (2020, 14, 1, NULL, 'LC', 'Artes', 'Produção e recepção de textos artísticos', 12, 89327, '![](/midia/enem/2020/q014/242f89ec-6963-40c2-b02b-8f8f4f20167e.webp)

HIRST, O. **Mother and Child**. Bezerro dividido em duas partes: 1029 x 1689 x 625mm, 1993(detalhe). Vidro, aço pintado, silicone, acrílico, monofilamento, aço inoxidável, bezerro e solução de formaldeído.

**TEXTO II**  
O grupo Jovens Artistas Britânicos (YABs), que surgiu no final da década de 1980, possui obras diversificadas que incluem fotografias, instalações, pinturas e carcaças desmembradas. O trabalho desses artistas chamou a atenção no final do período da recessão, por utilizar materiais incomuns, como esterco de elefantes, sangue e legumes, o que expressava os detritos da vida e uma  
atmosfera de niilismo, temperada por um humor mordaz.

Disponível em: http://damienhirsti.com:Acesso em: 15 jul. 2015. FARTHING, S. **Tudo sobre arte**. Rio de Janeiro: Sextante, 2011 (adaptado).

A provocação desse grupo gera um debate em torno da obra de arte pelo(a)', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 15 · LC · Educação Física · Práticas corporais e cultura corporal · H9
  (2020, 15, 1, NULL, 'LC', 'Educação Física', 'Práticas corporais e cultura corporal', 9, 89906, 'O suor para estar em competições nacionais e internacionais de alto nível é o mesmo para homens e mulheres, mas não raramente as remunerações são menores para elas. Se no tênis, um dos esportes mais equânimes em termos de gênero, todos os principais torneiros oferecem prêmios idênticos nas disputas femininas e masculinas, no futebol a desigualdade atinge seu ápice. Neymar e Marta são dois expoentes dessa paixão nacional. Ela já foi eleita cinco vezes a melhor jogadora do mundo pela Fifa. Ele conquistou o terceiro lugar na última votação para melhor do mundo. Mas é na conta bancária que a diferença entre os dois se sobressai.

![](/midia/enem/2020/q015/9aee0809-7e40-49d8-9230-57a7ae6d6374.webp)

Disponível em: http://apublica.org. Acesso em: 9 ago. 2017 (adaptado).

O esporte é uma manifestação cultural na qual se estabelecem relações sociais. Considerando o texto, o futebol é uma mobilidade que', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 16 · LC · Literatura · Texto literário e contexto de produção · H17
  (2020, 16, 1, NULL, 'LC', 'Literatura', 'Texto literário e contexto de produção', 17, 96861, 'Fomos falar com o tal encarregado, depois com um engenheiro, depois com um supervisor que mandou chamar um engenheiro da nossa companhia, Esses homens são da sua companhia, engenheiro, ele falou, estão pedindo a conta. A companhia está empenhada nessa ponte, gente, falou o engenheiro, vocês não podem sair assim sem mais nem menos. Tinha uma serra circular cortando uns caíbros ali perto, então só dava pra falar quando a serra parava, e aquilo foi dando nos nervos.

Falei que a gente tinha o direito de sair quando a gente quisesse, e pronto. Nisso encostou em sujeito de paletó mas sem gravata, o engenheiro continuou falando e a serra cortando. Quando ele parou de falar, 50 Volts aproveitou uma parada da serra e falou que a gente não era bicho pra trabalhar daquele jeito; daí o supervisor falou que, se era falta de mulher, eles davam um jeito. O engenheiro falou que tinha mais de vinte companhias trabalhando na ponte, a maioria com prejuízo, porque era mais uma questão de honra, a gente tinha de acabar a ponte, a nossa companhia nunca ia esquecer nosso trabalho ali naquela ponte, um orgulho nacional.

PELLEGRINI, D. A maior ponte do mundo. In:

**Melhores contos**. São Paulo: Global, 2005.

As reivindicações dos operários, quanto às condições aviltantes de trabalho a que são submetidos, recebem algumas tentativas de neutralização dos representantes do empregador, das quais a mais forte é o(a)', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 17 · LC · Educação Física · Práticas corporais e cultura corporal · H10
  (2020, 17, 1, NULL, 'LC', 'Educação Física', 'Práticas corporais e cultura corporal', 10, 59955, 'Uma das mais contundentes críticas ao discurso da aptidão física relacionada à saúde está no caráter eminentemente individual de suas propostas, o que serve  
para obscurecer outros determinantes da saúde. Ou seja, costuma-se apresentar o indivíduo como o problema e a mudança do estilo de vida como a solução. Argumenta-se ainda que o movimento da aptidão física relacionada à  
saúde considera a existência de uma cultura homogênea na qual todos seriam livres para escolher seus estilos de vida, o que não condiz com a realidade. O fato é que vivemos numa sociedade dividida em classes sociais, na qual nem todas as pessoas têm condições econômicas para adotar um estilo de vida ativo e saudável. Há desigualdades estruturais com raízes políticas, econômicas e sociais que dificultam a adoção desses estilos de vida.

FERREIRA. M. S. Aptidão física e saúde na educação física escolar; ampliando o enfoque. **RBCE**, n. 2. jan. 2001 (adaptado).

Com base no texto, a relação entre saúde e estilos de vida', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 18 · LC · Literatura · Texto literário e contexto de produção · H16
  (2020, 18, 1, NULL, 'LC', 'Literatura', 'Texto literário e contexto de produção', 16, 17055, '**Retrato de homem**

A paisagem estrita  
ao apuro do muro  
feito vértebra a vértebra  
e escuro.  
A geração dos pelos  
sobre a casca e os rostos  
em seus diques de sombra  
repostos.  
Os poços com seu lodo  
de ira e de tensão:  
entre cimento e fronte  
— um vão.  
As setas se atiram  
às margens de ninguém,  
ilesas a si mesmas  
retêm.  
Compassos de evasão  
entre falange e rua  
sondando a solitude  
nua.  
E na armadura de coisa  
salobra, um só segredo:  
a polpa toda é fruição  
de medo.

ARAÚJO, L.C. **Cantochão**. Belo Horizonte: Imprensa Publicações — Governo do Estado de Minas Gerais, 1967.

No poema, a descrição lírica do objeto representado é orientada por um olhar que', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 19 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H4
  (2020, 19, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 4, 111819, 'Senhor Juiz  
O instrumento do “crime” que se arrola  
Nesse processo de contravenção  
Não é faca, revólver ou pistola,  
Simplesmente, doutor, é um violão.

Será crime, afinal, será pecado,  
Será delito de tão vis horrores,  
Perambular na rua um desgraçado  
Derramando nas praças suas dores?

Mande, pois, libertá-lo da agonia  
(a consciência assim nos insinua)  
Não sufoque o cantar que vem da rua,  
Que vem da noite para saudar o dia.  
É o apelo que aqui lhe dirigimos,  
Na certeza do seu acolhimento  
Juntada desta aos autos nós pedimos  
E pedimos, enfim, deferimento

Disponível em: www.migalhas.com.br. Acesso em: 23 set. 2020 (adaptado).

Essa petição de habeas corpus, ao transgredir o rigor da linguagem jurídica,', 'C', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 20 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H29
  (2020, 20, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 29, 52618, '**Por que a indústria do empreendedorismo de palco**  
**irá destruir você**

Se, antigamente, os livros, enormes e com suas setecentas páginas, cuspiam fórmulas, equações e cálculos que te ensinavam a lidar com o fluxo de caixa da sua empresa, hoje eles dizem: “Você irá chegar lá! Acredite, você irá vencer!”.

_Mindset_, empoderamento, _millennials_, _networking_, coworking, _deal_, _business_, _deadline_, _salesman_ com perfil _hunter_… tudo isso faz parte do seu vocabulário. O pacote de livros é sempre idêntico e as experiências são passadas da mesma forma: você está a um único centímetro da vitória. Não pare!

Se desistir agora, será para sempre. Tome, leia a estratégia do oceano azul. Faça mais uma mentoria, participe de mais uma sessão de _coaching_. O problema é que o seu _mindset_ não está ajustado. Você precisa ser mais proativo. Vamos fazer mais um _powermind_? Eu consigo um precinho bacana para você…

CARVALHO, I. C. Disponível em: https//medium.com. Acesso em: 17 ago. 2017 (adaptado)

De acordo com o texto, é possível identificar o “empreendedor de palco” por', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 21 · LC · Artes · Produção e recepção de textos artísticos · H13
  (2020, 21, 1, NULL, 'LC', 'Artes', 'Produção e recepção de textos artísticos', 13, 30842, 'Sou o coração do folclore nordestino  
Eu sou Mateus e Bastião do Boi-bumbá  
Sou o boneco de Mestre Vitalino  
Dançando uma ciranda em Itamaracá  
Eu sou um verso de Carlos Pena Filho  
Num frevo de Capiba  
Ao som da Orquestra Armorial  
Sou Capibaribe  
Num livro de João Cabral  
Sou mamulengo de São Bento do Una  
Vindo no baque solto de maracatu  
Eu sou um auto de Ariano Suassuna  
No meio da Feira de Caruaru  
Sou Frei Caneca do Pastoril do Faceta  
Levando a flor da lira  
Pra Nova Jerusalém  
Sou Luiz Gonzaga  
E sou do mangue também  
Eu sou mameluco, sou de Casa Forte  
Sou de Pernambuco, sou o Leão do Norte

LENINE; PINHEIRO, P.C. Leão do Norte. In: LENINE; SUZANO, M. **Olho de peixe**. São Paulo: Vetas. 1993 (fragmento).

O fragmento faz parte da canção brasileira contemporânea e celebra a cultura popular nordestina. Nele, o artista exalta as diferentes manifestações culturais pela', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 22 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H2
  (2020, 22, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 2, 111838, '![](/midia/enem/2020/q022/e2bb4218-b673-46d0-8ba4-70eefe576fae.webp)

Disponível em: www.facebook.com/ministeriodoesporte. Acesso em: 7 dez. 2017

Esse anúncio publicitário propõe soluções para um problema social recorrente, ao', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 23 · LC · Língua Portuguesa · Texto argumentativo e intencionalidade · H22
  (2020, 23, 1, NULL, 'LC', 'Língua Portuguesa', 'Texto argumentativo e intencionalidade', 22, 17413, 'Eu tenho empresas e sou digno do visto para ir a Nova York. O dinheiro que chove em Nova York é para pessoas com poder de compra. Pessoas que tenham um visto do consulado americano. O dinheiro que chove em Nova  
York também é para os nova-iorquinos. São milhares de dólares. \[…\] Estou indo para Nova York, onde está chovendo dinheiro. Sou um grande administrador. Sim, está chovendo dinheiro em Nova York. Deu no rádio. Vejo que há pedestres invadindo a via onde trafega o meu carro vermelho, importado da Alemanha. Vejo que há carros nacionais trafegando pela via onde trafega o meu carro vermelho, importado da Alemanha. Ao chegar em Nova York, tomarei providências.

SANTANNA, A. O importado vermelho de Noé. In: MORICONI. I. (Org.). _Os cem melhores contos_. Rio de Janeiro: Objetiva. 2001.

As repetições e as frases curtas constituem procedimentos linguísticos importantes para a compreensão da temática do texto, pois', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 24 · LC · Língua Portuguesa · Variação linguística e norma-padrão · H27
  (2020, 24, 1, NULL, 'LC', 'Língua Portuguesa', 'Variação linguística e norma-padrão', 27, 112151, '**DECRETO N. 28 314, DE 28 DE SETEMBRO DE**  
**2007**

Demite o Gerúndio do Distrito Federal  
e dá outras providências.

O **GOVERNADOR DO DISTRITO FEDERAL**, no uso das atribuições que lhe confere o artigo 100, incisos VII e XXVI, da Lei Orgânica do Distrito Federal,

DECRETA:  
Art. 1.° Fica demitido o Gerúndio de todos os órgãos do Governo do Distrito Federal.  
Art. 2.° Fica proibido, a partir desta data, o uso do gerúndio para desculpa de INEFICIÊNCIA.  
Art. 3.° Este Decreto entra em vigor na data de sua publicação.  
Art. 4.° Revogam-se as disposições em contrário.

Brasília, 28 de setembro de 2007.  
119.° da República e 48.° de Brasília

Disponível em: www.dodf.gov.br. Acesso em: 11 dez. 201

Esse decreto pauta-se na ideia de que o uso do gerúndio, como “desculpa de ineficiência”, indica', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 25 · LC · Artes · Produção e recepção de textos artísticos · H12
  (2020, 25, 1, NULL, 'LC', 'Artes', 'Produção e recepção de textos artísticos', 12, 15001, '![](/midia/enem/2020/q025/600a478d-bf8d-46fb-9e38-cd71bcf3464c.webp)

A obra de Joseph Kosuth data de 1965 e se constitui por uma fotografia de cadeira, uma cadeira exposta e um quadro com o verbete “Cadeira”. Trata-se de um exemplo de arte conceitual que revela o paradoxo entre verdade e imitação, já que a arte

KOSUTH J. _One and Three Chairs_. Museu Reina Sofia, Espanha, 1965.  
Disponível em: www.museoreinasofia.es. Acesso em: 4 jun. 2018  
(adaptado).

A obra de Joseph Kosuth data de 1965 e se constitui por uma fotografia de cadeira, uma cadeira exposta e um quadro com o verbete “Cadeira”. Trata-se de um exemplo
de arte conceitual que revela o paradoxo entre verdade e imitação, já que a arte', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 26 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H30
  (2020, 26, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 30, 64056, '![](/midia/enem/2020/q026/8abef0c5-b053-4973-9ace-4fa17bf73d53.webp)

A realidade virtual é uma tecnologia de informação que, conforme sugere a imagem, tem como uma de suas principais funções

Disponível em: www.iotforall.com. Acesso em: 22 jun. 2018.

A realidade virtual é uma tecnologia de informação que, conforme sugere a imagem, tem como uma de suas principais funções', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 27 · LC · Língua Portuguesa · Gêneros textuais e funções da linguagem · H18
  (2020, 27, 1, NULL, 'LC', 'Língua Portuguesa', 'Gêneros textuais e funções da linguagem', 18, 76967, 'Caminhando contra o vento,

Sem lenço e sem documento

No sol de quase dezembro

Eu vou

O sol se reparte em crimes

Espaçonaves, guerrilhas

Em cardinales bonitas

Eu vou

Em caras de presidentes

Em grandes beijos de amor

Em dentes, pernas, bandeiras

Bombas e Brigitte Bardot

O sol nas bancas de revista

Me enche de alegria e preguiça

Quem lê tanta notícia

Eu vou

VELOSO, C. Alegria, alegria. In: **Caetano Veloso**. São Paulo.

É comum coexistirem sequências tipológicas em um mesmo gênero textual. Nesse fragmento, os tipos textuais que se destacam na organização temática são', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 28 · LC · Artes · Produção e recepção de textos artísticos · H14
  (2020, 28, 1, NULL, 'LC', 'Artes', 'Produção e recepção de textos artísticos', 14, 11437, 'Leandro Aparecido Ferreira, o MC Fioti, compôs em 2017 a música _Bum bum tam tam_, que gerou, em nove meses, 480 milhões de visualizações no Youtube. É o funk brasileiro mais ouvido na história do site.

A partir de uma gravação da flauta que achou na internet, MC Fioti fez tudo sozinho: compôs, cantou e produziu em uma noite só, “Comecei a pesquisar alguns tipos de flauta, coisas antigas. E nisso eu achei a “flautinha do Sebantian Bach”, conta. A descoberta foi por acaso: Fioti não sabia quem era o música alemão e não sabe tocar o instrumento.

A “flauta envolvente” da música é um trecho da Partida em lá menor, escrita pelo alemão Johann Sebastian Bach por volta de 1723.

Disponível em: https//g1.globo.com. Acesso em: 8 jun. 2018. \[adaptado\]

A incorporação de um trecho da obra para a flauta solo de Johann Sebastian Bach na música do MC Fioti demonstra:', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 29 · LC · Língua Portuguesa · Texto argumentativo e intencionalidade · H23
  (2020, 29, 1, NULL, 'LC', 'Língua Portuguesa', 'Texto argumentativo e intencionalidade', 23, 12204, '**Seu delegado**

Eu sou viúvo e tenho um filho homem

Arrumei uma viúva e fui me casar

A minha sogra era muito teimosa

Com o meu filho foi se matrimoniar

Desse matrimônio nasceu um garoto

Desde esse dia que eu ando é louco

Esse garoto é filho do meu filho

E o filho da minha sogra é irmão da minha muher

Ele é meu neto e eu sou cunhado dele

A minha nora é minha sogra

Meu filho meu sogro é

Nesse confusão já nem sei quem sou

Acaba esse garoto sendo meu avô.

TRIO FORROZÃO. Agitando a rapaziada. Rio de Janeiro. Natasha Records. 2009.

Nessa letra da canção, a suposição do último verso sinaliza a intenção do autor de', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 30 · LC · Língua Portuguesa · Texto argumentativo e intencionalidade · H21
  (2020, 30, 1, NULL, 'LC', 'Língua Portuguesa', 'Texto argumentativo e intencionalidade', 21, 32400, '![](/midia/enem/2020/q030/bc547f7a-bd4f-429d-b888-d64bbd7fbd0b.webp)

Disponível em: www.bhaz.com.br. Acesso em: 14 jun. 2018.

Essa campanha de conscientização sobre o assédio sofrido pelas mulheres nas ruas constrói-se pela combinação da linguagem verbal e não verbal. A imagem da mulher com o nariz e a boca cobertos por um lenço é a representação não verbal do(a)', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 31 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H1
  (2020, 31, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 1, 111850, '**Mulher tem coração clinicamente partido após morte de cachorro**

Como explica o _The New England Journal of Medicine_, a paciente, chamada Joanie Simpson, tinha sinais de infarto, como dores no peito e pressão alta, e apresentava problemas nas artérias coronárias. Ao fazerem um ecocardiograma, os médicos encontraram o problema: cardiomiopatia de Takotsubo, conhecido como síndrome do coração partido.

Essa condição médica tipicamente acontece com mulheres em fase pós-menstrual e pode ser precedida por um evento muito estressante ou emotivo. Nesses casos, o coração apresenta um movimento discinético transitório da parede anterior do ventrículo esquerdo, com acentuação da cinética da base ventricular, de acordo com um artigo médico brasileiro que relata um caso semelhante. Simpson foi encaminhada para casa após dois dias e passou a tomar medicamentos regulares.

Ao _Washington Post_, ela contou que estava quase inconsolável após a perda do seu animal de estimação, um cão de raça yorkshire terrier. Recuperada após cerca de um ano, ela diz que não abrirá mão de ter um animal de estimação porque aprecia a companhia e o amor que os cachorros dão os humanos. O caso aconteceu em Houston, nos Estados Unidos.

Disponível em: https://exame.abril.com.br. Acesso em: 1 dez. 2017.

Pelas características do texto lido, que trata das consequências da perda de um animal de estimação, considera-se que ele se enquadra no gênero', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 32 · LC · Língua Portuguesa · Texto argumentativo e intencionalidade · H23
  (2020, 32, 1, NULL, 'LC', 'Língua Portuguesa', 'Texto argumentativo e intencionalidade', 23, 84295, 'Chiquito tinha quase trinta quando conheceu Mariana num baile de casamento na Forquilha, onde moravam uns parentes dele. Por lá foi ficando, remanchando. Fez mal à moça, como costumavam dizer, tiveram de casar às pressas. Morou uns tempos com o sogro, descombinaram. Foi só conta de colher o milho e vender. Mudou pra casa do velho Chico Lourenço \[seu pai\]. Fumaça própria só viu subir um par de anos depois, quando o pai repartiu as terras. De tão parecidos, pai e filho nunca combinaram direito. Cada qual mais topetudo, muitas vezes dona Aparecida ouvia o marido reclamar da natureza forte do filho. Ela escutava com paciência e respondia dum jeito sempre igual:

– “Quem herda, não rouba”.

Vinha um brilho nos olhos, o velho se acalmava.

ROMANO, O. **Casos de Minas**. Rio de Janeiro: Paz e Terra, 1982.

Os ditados populares são frases de sabedoria criadas pelo povo, utilizadas em várias situações da vida. Nesse texto, a personagem emprega um ditado popular com a intenção de', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 33 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H4
  (2020, 33, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 4, 111915, '**TEXTO I**

O caminho habitual para o trabalho, aquele em que a gente já nem repara direito, pode ficar mais belo com um poema. O projeto #UmLambePorDia nasceu desta intenção: trazer mais cor e alegria para a cidade por meio de cartazes coloridos ao estilo lambe-lambe. Quem teve a ideia foi o escritor Leonardo Beltrão, em Belo Horizonte. “Em meio a olhares cada vez mais viciados, acabamos nos esquecendo da beleza envolvida em cada esquina e no próprio poder transformador da palavra”. Assim, a cada dia um cartaz é colocado por aí, para nos lembrar de reparar na cidade, na vida que corre ao redor e também em nós mesmos.

**TEXTO II**

![](/midia/enem/2020/q033/b55ca6dc-ef55-4bdb-b9d7-a91df9eb6d6f.webp)

Disponível em: www.vidasimples.uol.com.br. Acesso em: 6 dez. 2017 (adaptado).

Considerando-se a função que os cartazes colados em postes normalmente exercem nas ruas das cidades grandes, esse texto evidencia a', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 34 · LC · Literatura · Texto literário e contexto de produção · H16
  (2020, 34, 1, NULL, 'LC', 'Literatura', 'Texto literário e contexto de produção', 16, 16501, 'A vida às vezes é como um jogo brincado na rua: estamos no último minuto de uma brincadeira bem quente e não sabemos que a qualquer momento pode chegar um mais velho e avisar que a brincadeira já acabou e está na hora do jantar. A vida afinal acontece muito de repente – nunca ninguém nos avisou que aquele era mesmo o último Carnaval da Vitória. O Carnaval também chegava sempre de repente. Nós, as crianças, vivíamos num tempo fora do tempo, sem nunca sabermos dos calendários de verdade. \[…\] O “dia da véspera do Carnaval”, como dizia a avó Nhé, era dia de confusão com roupas e pinturas a serem preparadas, sonhadas e inventadas. Mas quando acontecia era um dia rápido, porque os dias mágicos passam depressa deixando marcas fundas na nossa memória, que alguns chamam também de coração.

ONDJAKI. **Os da minha rua**. Rio de Janeiro: Língua Geral, 2007.

As significações afetivas engendradas no fragmento pressupõem o reconhecimento da', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 35 · LC · Educação Física · Práticas corporais e cultura corporal · H9
  (2020, 35, 1, NULL, 'LC', 'Educação Física', 'Práticas corporais e cultura corporal', 9, 44328, 'Em 2000 tivemos a primeira experiência do futebol feminino em um jogo de videogame, o Mia Hamm Soccer. Doze anos depois, uma petição on-line pedia que a EA Sports incluísse o futebol feminino no Fifa 13. Contudo, só em 2015, com uma nova petição on-line, que arrecadou milhares de assinaturas, tivemos o futebol feminino incluído no Fifa 16. Vendo um nicho de mercado inexplorado, a EA Sports produziu o jogo com 12 seleções femininas e o apresentou como inovação. A empresa sabe que mais de 40% dos praticantes de futebol nos EUA são meninas. Para elas, ver o futebol feminino representado em um jogo de videogame é extremamente importante. Ter o futebol feminino no Fifa 16 é um grande passo para a sua popularização na luta pela igualdade de gênero, num contexto machista, sexista, misógino e homofóbico.

Disponível em: www.ludopedio.com.br. Acesso em: 5 jun. 2018 (adaptado).

Os jogos eletrônicos presentes na cultura juvenil podem desempenhar uma relevante função na abordagem do futebol ao', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 36 · LC · Educação Física · Práticas corporais e cultura corporal · H11
  (2020, 36, 1, NULL, 'LC', 'Educação Física', 'Práticas corporais e cultura corporal', 11, 96814, 'LUTA: prática corporal imprevisível, caracterizada por determinado estado de contato proposital, que possibilita a duas ou mais pessoas se enfrentarem numa constante troca de ações ofensivas e/ou defensivas, regidas por regras, com o objetivo mútuo sobre um alvo móvel personificado no oponente.

GOMES, M. S. P. _et al_. Ensino das lutas: dos princípios condicionais aos grupos situacionais.

**Movimento**, n. 2, abr.-jun. 2010 (adaptado).

De acordo com o texto, podemos identificar uma abordagem das lutas nas aulas de educação física quando o professor realiza uma proposta envolvendo', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 37 · LC · Educação Física · Práticas corporais e cultura corporal · H10
  (2020, 37, 1, NULL, 'LC', 'Educação Física', 'Práticas corporais e cultura corporal', 10, 86091, 'O conceito de saúde formulado na histórica VIII Conferência Nacional de Saúde, no ano de 1986, ficou conhecido como um “conceito ampliado” de saúde, conforme ilustrado na figura. Esse conceito foi fruto de intensa mobilização em diversos países da América Latina nas décadas de 1970 e 1980, como resposta à crise dos sistemas públicos de saúde.

BATISTELLA, C. **Abordagens contemporâneas do conceito de saúde**.

Disponível em: www.dihs.ensp.fiocruz.br. Acesso em: 23 set. 2020.

![](/midia/enem/2020/q037/66ad553a-1aa0-423d-ba1c-c52e70be284d.webp)

Com base no conceito apresentado no texto, a saúde é consequência direta do(a)', 'E', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 38 · LC · Língua Portuguesa · Texto argumentativo e intencionalidade · H24
  (2020, 38, 1, NULL, 'LC', 'Língua Portuguesa', 'Texto argumentativo e intencionalidade', 24, 111989, '**Relatos de viagem: nas curvas da Nacional 222,** **em Portugal**

Em abril deste ano, fomos a Portugal para uma viagem de um mês que esperávamos há uma ano. Pois no dia 4 de maio, chegávamos ao Aeroporto Francisco Sá Carneiro, no Porto. Que linda a “antiga, muy nobre, sempre leal e invicta” cidade do Porto! “Encantei-me”, diriam eles… pelas belas paisagens, construções históricas com lindas fachadas, parques e praças muito bem cuidados.

Os tripeiros, sinônimo de portuenses, têm orgulho de sua cidade, apelidada de Invicta – nunca foi invadida. E valorizam tudo o que há de bom ali, como “a melhor estrada para se dirigir do mundo”, a Nacional 222.

Pois na manhã do 25 de abril, dia da Revolução dos Cravos, resolvemos conhecer a tal maravilha. A cada 10 km tínhamos que encostar: corríamos, dançávamos, tomávamos chocolate quente, sopa, tudo que fosse quentinho. E lá íamos para mais uma etapa. Uma aventura deliciosa. Depois de três horas – mais ou menos o dobro do tempo necessário, não fossem as paradas para aquecimento -, chegamos a casa! Congelados, mas maravilhados e invictos!

Disponível em: https://oglobo.globo.com. Acesso em: 6 dez. 2017 (adaptado).

Nesse texto, busca-se seduzir o leitor por meio da exploração de uma voz externa sobre a identidade histórica do povo português. O trecho que evidencia esse procedimento argumentativo é', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 39 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H3
  (2020, 39, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 3, 111903, '**Hino à Bandeira**

Em teu seio formoso retratas  
Este céu de puríssimo azul,  
A verdura sem par destas matas,  
E o esplendor do Cruzeiro do Sul.

Contemplando o teu vulto sagrado,  
Compreendemos o nosso dever,  
E o Brasil por seus filhos amado,  
Poderoso e feliz há de ser!

Sobre a imensa Nação Brasileira,  
Nos momentos de festa ou de dor,  
Paira sempre sagrada bandeira  
Pavilhão da justiça e do amor!

**BILAC, O**.: **BRAGA, F**. Disponível em: www2.planalto.gov.br. _Acesso em: 10 dez. 2017 (fragmento)_.

No Hino à Bandeira, a descrição é um recurso utilizado para exaltar o símbolo nacional na medida em que', 'C', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 40 · LC · Língua Portuguesa · Gêneros textuais e funções da linguagem · H18
  (2020, 40, 1, NULL, 'LC', 'Língua Portuguesa', 'Gêneros textuais e funções da linguagem', 18, 11966, '— O senhor pensa que eu tenho alguma fábrica de dinheiro? (O diretor diz essas coisas a ele, mas olha para todos como quem quer dar uma explicação a todos. Todas as caras sorriem.) Quando seu filho esteve doente, eu o ajudei como pude. Não me peça mais nada. Não me encarregue de pagar as suas contas: já tenho as minhas, e é o que me basta… (Risos.)

O diretor tem o rosto escanhoado, a camisa limpa. A palavra possui um tom educado, de pessoa que convive com gente inteligente, causeuse. O rosto do Dr. Rist resplandece, vermelho e glabro. Um que outro tem os olhos no chão, a atitude discreta.

Naziazeno espera que ele lhe dê as costas, vá reatar a palestra interrompida, aquelas observações sobre a questão social, comunismo e integralismo.

MACHADO, D. **Os ratos**, São Paulo: Círculo do Livro, s/d

A ficção modernista explorou tipos humanos em situação de conflito social. No fragmento do romancista gaúcho, esse conflito revela a', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 41 · LC · Língua Portuguesa · Variação linguística e norma-padrão · H26
  (2020, 41, 1, NULL, 'LC', 'Língua Portuguesa', 'Variação linguística e norma-padrão', 26, 18128, 'Policarpo Quaresma, cidadão brasileiro, funcionário público, certo de que a língua portuguesa é emprestada ao Brasil; certo também de que, por esse fato, o falar e o escrever em geral, sobretudo no campo das letras, se veem na humilhante contingência de sofrer continuamente censuras ásperas dos proprietários da língua; sabendo, além, que, dentro do nosso país, os autores e os escritores, com especialidade os gramáticos, não se entendem no tocante à correção gramatical, vendo-se, diariamente, surgir azedas polêmicas entre os mais profundos estudiosos do nosso idioma — usando do direito que lhe confere a Constituição, vem pedir que o Congresso Nacional decrete o tupi-guarani como língua oficial e nacional do povo brasileiro.

BARRETO. L. **Triste fim de Policarpo Quaresma**. Disponível em: www.dominiopublico.gov.br. Acesso em: 26 jun. 2012

Nessa petição da pitoresca personagem do romance de Lima Barreto, o uso da norma-padrão justifica-se pela', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 42 · LC · Educação Física · Práticas corporais e cultura corporal · H10
  (2020, 42, 1, NULL, 'LC', 'Educação Física', 'Práticas corporais e cultura corporal', 10, 112087, 'Atualmente os jovens estão imersos numa sociedade permeada pela tecnologia. Nesse contexto, os jogos digitais são artefatos muito empregados. Videogames ativos ou exergames foram introduzidos como forma de permitir que o corpo controlasse tais jogos. Como resultado, passaram a ser vistos como uma ferramenta auxiliar na adoção de um estilo de vida menos sedentário, com efeitos positivos sobre a saúde. Tem-se defendido que os exergames podem contribuir para a prática regular de atividade física moderada, bem como promover a interação entre jogadores, reduzindo o sentimento de isolamento social. Por outro lado, argumenta-se que os exergames não podem substituir a experiência real das práticas corporais, pois não motivam a longo prazo a prática permanente de atividades físicas.

FINCO, M. D.: REATEGUI. E. B.; ZARO, M.A. Laboratório de exorgames: um espaço complementar para as aulas de educação física. **Movimento**. n. 3, 2015 (adaptado).

Pela sua interatividade, os exergames apresentam-se como possibilidade para estimular o(a)', 'A', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 43 · LC · Tecnologias da Informação e Comunicação · Gêneros digitais e tecnologias da comunicação · H29
  (2020, 43, 1, NULL, 'LC', 'Tecnologias da Informação e Comunicação', 'Gêneros digitais e tecnologias da comunicação', 29, 33271, 'Quando quis agilizar o processo de seleção de novos alunos, a tradicional faculdade britânica de medicina St. George usou um software para definir quem deveria ser entrevistado. Ao reproduzir a forma como os funcionários faziam essa escolha, o programa eliminou, de cara, 60 de 2.000 candidatos. Só por causa do sexo ou da origem racial, numa dedução baseada em sobrenome e local de nascimento. Um estudo sobre o caso foi publicado em 1988, mas, 25 anos depois, outra pesquisa apontou que esse tipo de discriminação segue firme.

O exemplo recente envolve o buscador do Google: ao digitar nomes comuns entre negros dos EUA, a chance de os anúncios automáticos oferecerem checagem de antecedentes criminais pode aumentar 25%. E pode piorar com a pergunta “detido?” logo após a palavra procurada.

**Disponível em:** https://tab.uol.com.br. _Acesso em: 11 ago. 2017 (adaptado)._

O texto permite o desnudamento da sociedade ao relacionar as tecnologias de informação e comunicação com o(a)', 'D', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 44 · LC · Língua Portuguesa · Texto argumentativo e intencionalidade · H21
  (2020, 44, 1, NULL, 'LC', 'Língua Portuguesa', 'Texto argumentativo e intencionalidade', 21, 35684, '![](/midia/enem/2020/q044/2676a98e-0b86-425d-a2ed-429ede0b2438.webp)

Nessa campanha publicitária, a imagem da família e o texto verbal unem-se para reforçar a ideia de que', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 45 · LC · Literatura · Texto literário e contexto de produção · H15
  (2020, 45, 1, NULL, 'LC', 'Literatura', 'Texto literário e contexto de produção', 15, 20652, 'Viajo Curitiba das conferências positivistas, elas são onze em Curitiba, há treze no mundo inteiro; do tocador de realejo que não roda a manivela desde que o  
macaquinho morreu; dos bravos soldados do fogo que passam chispando no carro vermelho atrás do incêndio que ninguém não viu, esta Curitiba e a do cachorroquente com chope duplo no Buraco do Tatu eu viajo.

Curitiba, aquela do Burro Brabo, um cidadão misterioso morreu nos braços da Rosicler, quem foi? quem não foi? foi o reizinho do Sião; da Ponte Preta da  
estação, a única ponte da cidade, sem rio por baixo, esta Curitiba viajo.

Curitiba sem pinheiro ou céu azul, pelo que vosmecê é — província, cárcere, lar—, esta Curitiba, e não a outra para inglês ver, com amor eu viajo, viajo, viajo.

**TREVISAN. D**. _Em busca de Curitiba perdida_. Rio de Janeiro: Record. 1992.

A tematização de Curitiba é frequente na obra de Dalton Trevisan. No fragmento, a relação do narrador com o espaço urbano é caracterizada por um olhar', 'B', NULL, NULL, NULL, 'Os parâmetros publicados pelo INEP para esta área e edição não reproduzem as notas oficiais dos participantes: item fora do cálculo da nota no EstudEnem', 'habilidade'),
  -- Questão 46 · CH · Geografia · Espaço agrário, indústria e economia · H8
  (2020, 46, 1, NULL, 'CH', 'Geografia', 'Espaço agrário, indústria e economia', 8, 112017, 'Embora inegáveis os benefícios que ambas as economias têm auferido do intercâmbio comercial, o Brasil tem reiterado seu objetivo de desenvolver com a China uma relação comercial menos assimétrica. Os números revelam com clareza a assimetria. As exportações brasileiras de produtos básicos, especialmente soja, minério de ferro e petróleo, compõem, dependendo do ano, algo entre 75% e 80% da pauta, ao passo que as importações brasileiras consistem, aproximadamente, em 95% de produtos industrializados chineses, que vão desde os mais variados bens de consumo até máquinas e equipamentos de alto valor.

LEÃO, V. C. Prefácio. In: CINTRA, M. A. M.; SILVA FILHO, E. B.; PINTO, E. C. (Org.). **China em transformação**: dimensões econômicas e geopolíticas do desenvolvimento. Rio de Janeiro: Ipea, 2015.

Uma ação estatal de longo prazo capaz de reduzir a assimetria na balança comercial brasileira, conforme exposto no texto, é o(a)', 'D', 3.53336, 1.34087, 0.13677, NULL, 'palavras-chave'),
  -- Questão 47 · CH · Geografia · Espaço urbano e população · H17
  (2020, 47, 1, NULL, 'CH', 'Geografia', 'Espaço urbano e população', 17, 111987, 'As estatísticas mais recentes do Brasil rural revelam um paradoxo que interessa a toda sociedade: o emprego de natureza agrícola definha em praticamente todo o país, mas a população residente no campo voltou a crescer; ou pelo menos parou de cair. Esses sinais trocados sugerem que a dinâmica agrícola, embora fundamental, já não determina sozinha os rumos da demografia no campo. Esse novo cenário é explicado em parte pelo incremento do emprego não agrícola no campo. Ao mesmo tempo, aumentou a massa de desempregados, inativos e aposentados que mantêm residência rural.

SILVA, J.G. Velhos e novos mitos do rural brasileiro. **Estudos Avançados**, n. 43, dez. 2001.

Sobre o espaço brasileiro, o texto apresenta argumentos que refletem a', 'A', 2.47767, 1.82861, 0.30933, NULL, 'palavras-chave'),
  -- Questão 48 · CH · Sociologia · Trabalho e sociedade · H16
  (2020, 48, 1, NULL, 'CH', 'Sociologia', 'Trabalho e sociedade', 16, 111788, 'Nas últimas décadas, uma acentuada feminização no mundo do trabalho vem ocorrendo. Se a participação masculina pouco cresceu no período pós-1970, a intensificação da inserção das mulheres foi o traço marcante. Entretanto, essa presença feminina se dá mais no espaço dos empregos precários, onde a exploração, em grande medida, se encontra mais acentuada.

NOGUEIRA, C. M. As trabalhadoras do telemarketing: uma nova divisão sexual do trabalho? In: ANTUNES, R. _et al_. **Infoproletários**: degradação real do trabalho virtual. São Paulo: Boitempo, 2009.

A transformação descrita no texto tem sido insuficiente para o estabelecimento de uma condição de igualdade de oportunidade em virtude da(s)', 'B', 2.15838, 1.83008, 0.13413, NULL, 'palavras-chave'),
  -- Questão 49 · CH · Geografia · Espaço agrário, indústria e economia · H13
  (2020, 49, 1, NULL, 'CH', 'Geografia', 'Espaço agrário, indústria e economia', 13, 43978, 'A propriedade compreende, em seu conteúdo e alcance, além do tradicional direito de uso, gozo e disposição por parte de seu titular, a obrigatoriedade do atendimento de sua função social, cuja definição é inseparável do requisito obrigatório do uso racional da propriedade e dos recursos ambientais que lhe são integrantes. O proprietário, como membro integrante da comunidade, se sujeita a obrigações crescentes que, ultrapassando os limites do direitos de vizinhança, no âmbito do direito privado, abrangem o campo dos direitos da coletividade, visando o bem-estar geral, no âmbito do direito público.

JELINEK, R. **O princípio da função social da propriedade e sua repercussão sobre o sistema do Código Civil**. Disponível em: www.mp.rs.gov.br. Acesso em: 20 fev. 2013.

Os movimentos em prol da reforma agrária, que atuam com base no conceito de direito à propriedade apresentado no texto, propõem-se a', 'C', 3.11394, 1.33811, 0.15766, NULL, 'palavras-chave'),
  -- Questão 50 · CH · Geografia · Espaço urbano e população · H19
  (2020, 50, 1, NULL, 'CH', 'Geografia', 'Espaço urbano e população', 19, 84333, 'A expansão das cidades e a formação das aglomerações urbanas no Brasil foram marcadas pela produção industrial e pela consolidação das metrópoles como locais de seu desenvolvimento. Na segunda metade do século XX, as metrópoles brasileiras estenderam-se por áreas de ocupação contínua, configurando densas regiões urbanizadas.

MOURA, R. **Arranjos urbano-regionais no Brasil**: especificidades e reprodução de padrões. Disponível em: www.ub.edu. Acesso em: 11 fev. 2015.

O resultado do processo geográfico descrito foi o(a)', 'B', 1.33904, -0.24666, 0.20167, NULL, 'palavras-chave'),
  -- Questão 51 · CH · Geografia · Geografia física e questões ambientais · H6
  (2020, 51, 1, NULL, 'CH', 'Geografia', 'Geografia física e questões ambientais', 6, 111924, '**Zona de pastoreio e cultura do algodão e cereais do agreste (1963)**

![](/midia/enem/2020/q051/527a4568-c098-422a-bdaa-2c8f6bc42b84.webp)

ANDRADE, M. C. **A terra e o homem no Nordeste**. São Paulo: Brasiliense, 1963.

A dinâmica produtiva apresentada na imagem tem como estratégia central a', 'D', 1.04807, 0.55132, 0.21946, NULL, 'palavras-chave'),
  -- Questão 52 · CH · História · Brasil Colônia · H15
  (2020, 52, 1, NULL, 'CH', 'História', 'Brasil Colônia', 15, 89808, 'Dois grandes eventos históricos tornaram possível um caso como o de Menocchio: a invenção da imprensa e a Reforma. A imprensa lhe permitiu confrontar os livros com a tradição oral em que havia crescido e lhe forneceu as palavras que nele conviviam. A Reforma lhe deu audácia para comunicar o que pensava ao padre do vilarejo, conterrâneos, inquisidores — mesmo não tendo conseguido dizer tudo diante do papa, dos cardeais e dos príncipes, como queria.

GINZBURG, C. **O queijo e os vermes**: o cotidiano e as ideias de um moleiro perseguido pela Inquisição. São Paulo: Cia. das Letras, 2006.

Os acontecimentos históricos citados ajudaram esse indivíduo, no século XVI, a repensar a visão católica do mundo ao possibilitarem a', 'D', 2.10695, 0.73908, 0.14776, NULL, 'palavras-chave'),
  -- Questão 53 · CH · Geografia · Geopolítica e cartografia · H27
  (2020, 53, 1, NULL, 'CH', 'Geografia', 'Geopolítica e cartografia', 27, 112106, '“Devo estar chegando perto do centro da Terra. Deixe ver: deve ter sido mais de seis mil quilômetros, por aí…” (como se vê, Alice tinha aprendido uma porção de coisas desse tipo na escola, e embora essa não fosse uma oportunidade lá muito boa de demonstrar conhecimentos, já que não havia ninguém por perto para escutá-la, em todo caso era bom praticar um pouco) “… sim, deve ser mais ou menos essa a distância… mas então qual seria a latitude ou longitude em que estou?” (Alice não tinha a menor ideia do que fosse latitude ou longitude, mas acho que eram palavras muito imponentes).

CARROLL, L. Aventuras de Alice: no País das Maravilhas, Através do espelho e outros textos. São Paulo: Summus, 1980.

O texto descreve uma confusão da personagem em relação', 'D', 1.93888, 0.76774, 0.16887, NULL, 'palavras-chave'),
  -- Questão 54 · CH · História · Povos indígenas, africanos e diversidade cultural · H5
  (2020, 54, 1, NULL, 'CH', 'História', 'Povos indígenas, africanos e diversidade cultural', 5, 87040, 'A arte pré-histórica africana foi incontestavelmente em veículo de mensagens pedagógicas e sociais. Os San, que constituem hoje o povo mais próximo da realidade das representações rupestres, afirmam que seus antepassados lhes explicaram sua visão do mundo a partir desse gigantesco livro de imagens que são as galerias. A educação dos povos que desconhecem a escrita está baseada sobretudo na imagem e no som, no audiovisual.

KI-ZERBO, J. A arte pré-histórica africana. In: KI-ZERBO, J. (Org,). **História geral da África**, I: metodologia e pré-história da África. Brasília: Unesco, 2010.

De acordo com o texto, a arte mencionada é importante para os povos que a cultivam por colaborar para o(a)', 'A', 3.86355, 0.08927, 0.13133, NULL, 'palavras-chave'),
  -- Questão 55 · CH · História · Povos indígenas, africanos e diversidade cultural · H1
  (2020, 55, 1, NULL, 'CH', 'História', 'Povos indígenas, africanos e diversidade cultural', 1, 111912, 'Será que as coisas pareceriam diferentes se, de fato, todas elas existissem apenas na sua mente — se tudo o que você julgasse ser o mundo externo real fosse apenas um sonho ou alucinação gigante, de que você jamais fosse despertar? Se assim fosse, então é claro que você nunca poderia despertar, como faz quando sonha, pois significaria que não há mundo “real” no qual despertar. Logo, não seria exatamente igual a um sonho ou alucinação normal.

NAGEL, T. **Uma breve introdução à filosofia**. São Paulo: Martins Fontes, 2011.

O texto confere visibilidade a uma doutrina filosófica contemporânea conhecida como:', 'E', 1.63342, 3.51778, 0.12276, NULL, 'habilidade'),
  -- Questão 56 · CH · Geografia · Espaço agrário, indústria e economia · H30
  (2020, 56, 1, NULL, 'CH', 'Geografia', 'Espaço agrário, indústria e economia', 30, 112103, 'A demanda mundial para a produção de alimentos aumenta progressivamente a taxas muito altas. Atualmente, na maioria dos países, continentes e regiões, a água consumida na agricultura é de cerca de 70% da disponibilidade total.

**TUNDISI, J. G. Recursos hídricos no futuro: problemas e soluções. Estudos Avançados, n. 63, 2008 (adaptado).**

Para que haja a redução da pressão sobre o recurso natural mencionado, a expansão da agricultura demanda melhorias no(a)', 'D', 1.73079, 1.00147, 0.27, NULL, 'palavras-chave'),
  -- Questão 57 · CH · Geografia · Geopolítica e cartografia · H7
  (2020, 57, 1, NULL, 'CH', 'Geografia', 'Geopolítica e cartografia', 7, 111968, 'No caso do Departamento de Defesa dos Estados Unidos, a ênfase está posta no traçado de uma estratégia geral de desarticulação, não só dos inimigos reais como dos potenciais, inserida na concepção preventiva que supõe que a mínima dissidência é um sinal de perigo e de guerra futura. Deve-se ter capacidade para responder a uma guerra convencional tanto quanto para enfrentar um inimigo difuso, atentando simultaneamente para todas as áreas geográficas do planeta. Trata-se, sem dúvida, da estratégia com pretensões mais abrangentes que se desenvolveu até agora

**CECEÑA, A. E. Hegemonias e emancipações no século XXI.**  
**Buenos Aires: Clacso, 2005 (adaptado).**

Tomando o texto como parâmetro, qual tendência contemporânea impulsiona a formulação de estratégias mais abrangentes por parte do Estado americano?', 'B', 2.04864, 2.07959, 0.11925, NULL, 'palavras-chave'),
  -- Questão 58 · CH · Geografia · Espaço urbano e população · H19
  (2020, 58, 1, NULL, 'CH', 'Geografia', 'Espaço urbano e população', 19, 112012, 'O planejamento deixou de controlar o crescimento urbano e passou a encorajá-lo por todos os meios possíveis e imagináveis. Cidades, a nova mensagem soou em alto e bom som, eram máquinas de produzir riquezas: o primeiro e principal objetivo do planejamento devia ser o de azeitar a máquina.

**HALL, P. Cidades do amanhã:** uma história intelectual do planejamento e do projeto urbanos no século XX. São Paulo: Perspectiva. 2016 (adaptado).

O modelo de planejamento urbano problematizado no texto é marcado pelo(a)', 'E', 1.34049, 1.03565, 0.19675, NULL, 'palavras-chave'),
  -- Questão 59 · CH · Geografia · Espaço agrário, indústria e economia · H29
  (2020, 59, 1, NULL, 'CH', 'Geografia', 'Espaço agrário, indústria e economia', 29, 88041, 'Escudos antigos ou maciços cristalinos são blocos imensos de rochas antigas. Estes escudos são constituídos por rochas cristalinas (magmático-plutônicas), formadas em eras pré-cambrianas, ou por rochas metamórficas (material sedimentar) do Paleozoico. São resistentes, estáveis, porém bastante desgastadas. Correspondem a 36% da área territorial e dividem-se em duas grandes porções: o Escudo das Guianas (norte da Planície Amazônica) e o Escudo Brasileiro (porção centro-oriental brasileira).

Disponível em: http://ambientes.ambientebrasil.com.br. Acesso em: 25 jun. 2015.

As estruturas geológicas indicadas no texto são importantes economicamente para o Brasil por concentrarem', 'C', 1.30366, 1.05118, 0.23195, NULL, 'palavras-chave'),
  -- Questão 60 · CH · Filosofia · Filosofia moderna e contemporânea · H2
  (2020, 60, 1, NULL, 'CH', 'Filosofia', 'Filosofia moderna e contemporânea', 2, 87216, 'Em A morte de Ivan IIitch, Tolstoi descreve com detalhes repulsivos o terror de encarar a morte iminente. llitch adoece depois de um pequeno acidente e logo  
compreende que se encaminhá para o fim de modo impossível de parar. “Nas profundezas de seu coração, ele sabia estar morrendo, mas em vez de se acostumar com a ideia, simplesmente não o fazia e não conseguia compreendê-la”.

**KAZEZ, J.** O peso das coisas: filosofia para o bem-viver.  
Rio de Janeiro: Tinta Negra, 2004.

O texto descreve a experiência do personagem de Tolstoi diante de um aspecto incontornável de nossas vidas. Esse aspecto foi um tema central na tradição filosófica', 'E', 1.94651, 1.07266, 0.32936, NULL, 'palavras-chave'),
  -- Questão 61 · CH · História · Brasil Império · H9
  (2020, 61, 1, NULL, 'CH', 'História', 'Brasil Império', 9, 112065, 'A Divisão Internacional do Trabalho significa que alguns países se especializam em ganhar e outros, em perder. Nossa comarca no mundo, que hoje chamamos América Latica, foi precoce: especializou-se em perder desde os remotos tempos em que os europeus do Renascimento se aventuraram pelos mares e lhe cravaram os dentes na garganta. Passaram-se os séculos e a América Latina aprimorou suas funções.

GALEANO, E. **As velas abertas da América Latina**. São Paulo: Paz e Terra, 1978.

Escrito na décadas de 1970, o texto considera a participação da América Latina na Divisão Internacional do Trabalho marcado', 'C', 1.41212, 1.60777, 0.2112, NULL, 'palavras-chave'),
  -- Questão 62 · CH · História · Idade Moderna e Contemporânea · H12
  (2020, 62, 1, NULL, 'CH', 'História', 'Idade Moderna e Contemporânea', 12, 42444, 'Sexto rei sumério (governante entre os séculos XVIII e XVII a.C.) e nascido em Babel, “Khammu-rabi” (pronúncia em babilônio) foi fundador do I Império Babilônico (correspondente ao Iraque), unificando amplamente o mundo mesopotâmico, unindo os semitas e os sumérios e levando a Babilônia ao máximo esplendor. O nome de Hamurabi permanece indissociavelmente ligado ao código jurídico tido como o mais remoto já descoberto: o Código de Hamurabi. O legislador babilônico consolido a tradição jurídica, harmonizou os costumes e estendeu o direito e a lei a todos os súditos.

Disponível em: www.direitoshumanos.usp.br. Acesso em: 12 fev. 2013 (adaptado).

Nesse contexto de organização da vida social, as leis contidas no Código citado tinham sentido de', 'B', 2.20063, 1.67407, 0.24121, NULL, 'habilidade'),
  -- Questão 63 · CH · História · Brasil República · H23
  (2020, 63, 1, NULL, 'CH', 'História', 'Brasil República', 23, 15291, 'Desde o mundo antigo e sua filosofia, que o trabalho tem sido compreendido como expressão de vida e degradação, criação e infelicidade, atividade vital e escravidão, felicidade social e servidão. Trabalho e fadiga. Na Modernidade, sob o comando do mundo da mercadoria e do dinheiro, a prevalência do negócio (negar o ócio) veio sepultar o império do repouso, da folga e da preguiça, criando uma ética positiva de trabalho.

ANTUNES, R. O século XX e a era da degradação do trabalho. In: SILVA, J.P. (Org.). Por uma sociologia do século XX. São Paulo: Annablume, 2007 (adaptado).

O processo de ressignificação do trabalho nas sociedades modernas teve início a partir do surgimento de uma nova mentalidade, influenciada pela', 'B', 4.43583, 1.68003, 0.27045, NULL, 'palavras-chave'),
  -- Questão 64 · CH · Geografia · Geografia física e questões ambientais · H8
  (2020, 64, 1, NULL, 'CH', 'Geografia', 'Geografia física e questões ambientais', 8, 87999, 'É difícil imaginar que nos anos 1990, num país com setores da população na pobreza absoluta e sem uma rede de benefícios sociais em que se apoiar, um governo possa abandonar o papel de promotor de programas de geração de emprego, de assistência social, de desenvolvimento da infraestrutura e de promoção de regiões excluídas, na expectativa de que o mercado venha algum dia a dar uma resposta adequada a tudo isso.

SORJ, B. **A nova sociedade brasileira**. Rio de Janeiro: Jorge Zahar, 2000 (adaptado).

Nesse contexto, a criticada postura dos governos frente à situação social do país coincidiu com a priorização de que medidas?', 'E', 3.04125, 1.73772, 0.29717, NULL, 'palavras-chave'),
  -- Questão 65 · CH · Geografia · Espaço agrário, indústria e economia · H6
  (2020, 65, 1, NULL, 'CH', 'Geografia', 'Espaço agrário, indústria e economia', 6, 111792, '![](/midia/enem/2020/q065/e01ad380-5dc4-48fd-82c4-9e01c26796e9.webp)

O conjunto representado pelo agronegócio demanda condições específicas que passam a ser exigidas dos territórios. Como há uma elevação da formação de fluxos, materiais e imateriais, a crescente articulação com as escalas que vão do local ao global terminam por pressionar o Estado a agir visando uma instalação no território de fixos diversos, bem como uma regulação específica.

LIMA, R. C.; PENHA, N. A. A logística de transportes do agronegócio em Mato Grosso (Brasil). **Confins**, n.26, fev. 2016.

O mapa e o texto se complementam indicando que a expansão das rodovias se deu como resposta ao(à)', 'D', 2.99705, 1.18132, 0.18751, NULL, 'palavras-chave'),
  -- Questão 66 · CH · História · Povos indígenas, africanos e diversidade cultural · H3
  (2020, 66, 1, NULL, 'CH', 'História', 'Povos indígenas, africanos e diversidade cultural', 3, 88307, 'Um dos resquícios franceses na dança são os comandos proferidos pelo marcador da quadrilha. Seu papel é anunciar os próximos passos da coreografia. O abrasileiramento de termos franceses deu origem, por exemplo, ao saruê (_soirée_ — reunião social noturna, ordem para todos se juntarem no centro do salão), anarriê (_en arrière_ — para trás) e anavã (_en avant_ — para frente).

Disponível em: www.ebc.com.br. Acesso em: 6 jul. 2015.

A característica apresentada dessa manifestação popular resulta do seguinte processo socio-histórico:', 'E', 1.28092, -0.03828, 0.18724, NULL, 'habilidade'),
  -- Questão 67 · CH · Geografia · Geografia física e questões ambientais · H30
  (2020, 67, 1, NULL, 'CH', 'Geografia', 'Geografia física e questões ambientais', 30, 97979, '![](/midia/enem/2020/q067/c384d31a-87b1-4653-882b-ffa66c2643be.webp)

Disponível em: https://noticias.uol.com.br. Acesso em: l3 jun. 2018  
(adaptado).

Os aspectos físicos apresentados originam-se da atuação da força natural de', 'B', 1.63948, 3.22867, 0.14221, NULL, 'palavras-chave'),
  -- Questão 68 · CH · História · Povos indígenas, africanos e diversidade cultural · H2
  (2020, 68, 1, NULL, 'CH', 'História', 'Povos indígenas, africanos e diversidade cultural', 2, 111815, 'A reabilitação da biografia histórica integrou as aquisições da história social e cultural, oferecendo aos diferentes atores históricos uma importância diferenciada, distinta, individual. Mas não se tratava mais de fazer, simplesmente, a história dos grandes nomes, em formato hagiográfico — quase uma vida de santo —, sem problemas, nem máculas. Mas de examinar os atores (ou o ator) célebres ou não, como testemunhas, como reflexos, como reveladores de uma época.

DEL PRIORE, M. Biografia: quando o indivíduo encontra a história. Topoi, n. 19, jul.-dez. 2009.

De acordo com o texto, novos estudos têm valorizado a história do indivíduo por se constituir como possibilidade de', 'D', 2.05053, 0.95988, 0.14344, NULL, 'habilidade'),
  -- Questão 69 · CH · História · Brasil República · H12
  (2020, 69, 1, NULL, 'CH', 'História', 'Brasil República', 12, 84269, 'A sociedade como um sistema justo de cooperação social consiste em uma das ideias familiares fundamentais, que dá estrutura e organização à justiça como equidade. A cooperação social guia-se por regras e procedimentos publicamente reconhecidos e aceitos por aquele que cooperam como sendo apropriados para regular a sua conduta. Diz-se que a cooperação é justa porque seus termos são tais que todos os participantes podem razoavelmente aceitar, desde que todos os demais também o aceitem.

FERES JR., J.; POGREBINSCHI, T. **Teoria política contemporânea**: uma introdução. Rio de Janeiro: Elsevier, 2010.

No contexto do pensamento político, a ideia apresentada mostra-se consoante o(a)', 'E', 2.31975, 1.58949, 0.11892, NULL, 'palavras-chave'),
  -- Questão 70 · CH · História · Brasil República · H7
  (2020, 70, 1, NULL, 'CH', 'História', 'Brasil República', 7, 35686, 'Com efeito, até a destruição de Cartago, o povo e o Senado romano governaram a República em harmonia e sem paixão, e não havia entre os cidadãos luta por glória ou dominação; o medo do inimigo mantinha a cidade no cumprimento do dever. Mas, assim que o medo desapareceu dos espíritos, introduziram-se os males pelos quais a prosperidade tem predileção, isto é, a libertinagem e o orgulho.

SALÚSTIO. A conjuração de Catilina/A Guerra de Jugurta. Petrópolis: Vozes, 1990 (adaptado).

O acontecimento histórico mencionado no texto de Salústio, datado de I a.C., manteve correspondência com o processo de', 'E', 1.92473, 1.50185, 0.12074, NULL, 'palavras-chave'),
  -- Questão 71 · CH · Geografia · Geografia física e questões ambientais · H26
  (2020, 71, 1, NULL, 'CH', 'Geografia', 'Geografia física e questões ambientais', 26, 111917, '**O cântico da terra**

Eu sou a terra, eu sou a vida.  
A ti, ó lavrador, tudo quanto é meu.  
Teu arado, tua foice, teu machado.  
O berço pequenino de teu filho.  
O algodão de tua veste  
e o pão de tua casa.  
E um dia bem distante  
a mim tu voltarás.  
E no canteiro materno de meu seio  
tranquilo dormirás.  
Plantemos a roça.  
Lavremos a gleba.

CORALINA, C. **Textos e contextos**: poemas dos becos de Goiás e estórias mais. São Paulo: Global, 1997 (fragmento).

No contexto das distintas formas de apropriação da terra, o poema de Cora Coralina valoriza a relação entre', 'C', 1.72233, 0.22539, 0.22096, NULL, 'palavras-chave'),
  -- Questão 72 · CH · Sociologia · Cultura, identidade e movimentos sociais · H3
  (2020, 72, 1, NULL, 'CH', 'Sociologia', 'Cultura, identidade e movimentos sociais', 3, 85290, 'Montaigne deu o nome para um novo gênero literário; foi dos primeiros a instituir na literatura moderna um espaço privado, o espaço do “eu”, do texto íntimo. Ele cria um novo processo de escrita filosófica, no qual hesitações, autocríticas, correções entram no próprio texto.

COELHO, M. **Montaigne**. São Paulo: Publifolha, 2001 (adaptado).

O novo gênero de escrita aludido no texto é o(a)', 'B', 2.14778, 2.28546, 0.17138, NULL, 'palavras-chave'),
  -- Questão 73 · CH · Sociologia · Cidadania, Estado e direitos · H25
  (2020, 73, 1, NULL, 'CH', 'Sociologia', 'Cidadania, Estado e direitos', 25, 95418, 'Acreditamos e proclamamos que: toda criança tem direito fundamental à educação e deve ser dada a oportunidade de atingir e manter o nível adequado de aprendizagem; toda criança possui características, interesses, habilidades e necessidades de aprendizagem que são únicas; sistemas educacionais deveriam ser designados e programas educacionais deveriam ser implementados no sentido de se levar em conta a vasta diversidade de tais características e necessidades.

Disponível em: http://portal.mec.gov.br. Acesso em: 4 oct. 2015.

Como signatário da Declaração citada, o Brasil comprometeu-se com a elaboração de políticas públicas educacionais que contemplem a', 'C', 5.86603, 1.02878, 0.11527, NULL, 'palavras-chave'),
  -- Questão 74 · CH · História · Povos indígenas, africanos e diversidade cultural · H4
  (2020, 74, 1, NULL, 'CH', 'História', 'Povos indígenas, africanos e diversidade cultural', 4, 111930, '**TEXTO I**

Os meus pensamentos são todos sensações.  
Penso com os olhos e com os ouvidos  
E com as mãos e os pés  
E com o nariz e a boca.

PESSOA, F. O guardador de rebanhos – IX. In: GALHOZ, M. A. (Org.). **Obras poéticas**. Rio de Janeiro: Nova Aguilar, 1999 (fragmento).

**TEXTO II**

Tudo aquilo que sei do mundo, mesmo por ciência, eu o sei a partir de uma visão minha ou de uma experiência do mundo sem a qual os símbolos da ciência não poderiam dizer nada.

MERLEAU-PONTY, M. Fenomenologia da percepção. São Paulo: Martins Fontes, 1999 (adaptado).

Os textos mostram-se alinhados a um entendimento acerca da ideia de conhecimento, numa perspectiva que ampara a', 'C', 2.63281, 1.21099, 0.28106, NULL, 'habilidade'),
  -- Questão 75 · CH · Geografia · Geopolítica e cartografia · H11
  (2020, 75, 1, NULL, 'CH', 'Geografia', 'Geopolítica e cartografia', 11, 111919, 'Afirmar que a cartografia da época moderna integrou o processo de invenção da América por parte dos europeus significa que os conhecimentos dos ameríndios  
sobre o território foram ignorados pela cartografia europeia ou que eles foram privados de sua representação territorial e da autoridade que seus conhecimentos tinham sobre o espaço.

**OLIVEIRA, T. K.** Desconstruindo mapas, revelando espacializações: reflexões sobre o uso da cartografia em estudos sobre o Brasil colonial Revista Brasileira de Hlstória, n. 68. 2014. (adaptado.)

Na análise contida no texto, a representação cartográfica da América foi marcada por', 'C', 2.83963, 1.08367, 0.17694, NULL, 'palavras-chave'),
  -- Questão 76 · CH · Sociologia · Trabalho e sociedade · H24
  (2020, 76, 1, NULL, 'CH', 'Sociologia', 'Trabalho e sociedade', 24, 63343, '“A principal característica da situação social dos angloamericanos é seu caráter eminentemente democrático. Afirmei anteriormente que reinava uma igualdade muito grande entre os emigrantes que foram se estabelecer na Nova Inglaterra. Para isso contribuiu a influência das leis de sucessão. Estabelecidas de uma maneira, as leis de sucessão reúnem, concentram e agrupam em um só a propriedade e o poder. Estabelecidas por outros princípios, produzem o oposto: dividem, partilham e disseminam os bens e o poder.”

(**TOCQUEVILLE, A. A democracia na América.**  
Belo Horizonte: tabela; São Paulo: Edusp 1977. Adaptado.)

O texto tematiza o papel desempenhado por uma norma na criação de um ambiente propicio ao(à)', 'B', 1.6559, 1.87439, 0.19625, NULL, 'palavras-chave'),
  -- Questão 77 · CH · Filosofia · Filosofia antiga e medieval · H23
  (2020, 77, 1, NULL, 'CH', 'Filosofia', 'Filosofia antiga e medieval', 23, 46932, 'Vemos que toda cidade é uma espécie de comunidade, e toda comunidade se forma com vistas a algum bem, pois todas as ações de todos os homens são praticadas com vistas ao que lhe parece um bem; se todas as comunidades visam algum bem, é evidente que a mais importante de todas elas e que inclui todas as outras tem mais que todas este objetivo e visa ao mais importante de todos os bens.

**ARISTÓTELES Política**. Brasília: UnB,1988.

No fragmento, Aristóteles promove uma reflexão que associa dois elementos essenciais à discussão sobre a vida em comunidade, a saber:', 'A', 2.11017, 1.58198, 0.23073, NULL, 'palavras-chave'),
  -- Questão 78 · CH · Sociologia · Trabalho e sociedade · H16
  (2020, 78, 1, NULL, 'CH', 'Sociologia', 'Trabalho e sociedade', 16, 38675, '“O toyotismo, a partir dos anos 1970, teve grande impacto no mundo ocidental, quando se mostrou para os países avançados como uma opção possível para a superação de uma crise de acumulação.”

(ANTUNES, R. Os sentidos do trabalho: ensaio sobre a afirmação e a negação do trabalho. São Paulo: Boitempo. 2009. Adaptado.)

A característica organizacional do modelo em questão, requerida no contexto de crise, foi o(a)', 'C', 3.98011, 0.78922, 0.18995, NULL, 'palavras-chave'),
  -- Questão 79 · CH · História · Brasil Império · H18
  (2020, 79, 1, NULL, 'CH', 'História', 'Brasil Império', 18, 111945, '“O fenômeno histórico conhecido como “tráfico de coolies” esteve associado diretamente ao período que vai do final da década de 1840 até o ano de 1874, quando milhares de chineses foram encaminhados principalmente para Cuba e Peru e muitos abusos no recrutamento de mão de obra foram identificados. O tráfico de coolies ou, em outros termos, o transporte por meios coativos de mão de obra de um lugar para outro, foi comparado ao tráfico africano de escravos por muitos periodistas e analistas do século XIX.”

(SANTOS, M. A. Migrações e trabalho sob contato no século XIX.  
História. n. 12, 2017.)

A comparação mencionada no texto foi possível em razão da seguinte característica:', 'D', 1.68186, 0.1343, 0.17621, NULL, 'palavras-chave'),
  -- Questão 80 · CH · Geografia · Geografia física e questões ambientais · H22
  (2020, 80, 1, NULL, 'CH', 'Geografia', 'Geografia física e questões ambientais', 22, 111886, 'Os seringueiros amazônicos eram invisíveis no cenário nacional nos anos 1970. Começaram a se articular como um movimento agrário no início dos anos 1980, e na década seguinte conseguiram reconhecimento nacional, obtendo a implantação das primeiras reservas extrativas após o assassinato de Chico Mendes. Assim, em vinte anos, os camponeses da floresta passaram da invisibilidade à posição de paradigma de desenvolvimento sustentável com participação popular.

ALMEIRA, M. W. B. Direitos à floresta e ambientalismo: seringueiros e suas lutas. **Revista Brasileira de Ciências Sociais**, n. 55, 2004.

De acordo com o texto, a visibilidade dos seringueiros amazônicos foi estabelecida pela relação entre', 'C', 1.63725, 1.31747, 0.18855, NULL, 'palavras-chave'),
  -- Questão 81 · CH · História · Brasil Colônia · H11
  (2020, 81, 1, NULL, 'CH', 'História', 'Brasil Colônia', 11, 18425, 'Porque todos confessamos não se poder viver sem alguns escravos, que busquem a lenha e a água, e façam cada dia o pão que se come, e outros serviços que não são possíveis poderem-se fazer pelos Irmãos Jesuítas, máxime sendo tão poucos, que seria necessário deixar as confissões e tudo mais. Parece-me que a Companhia de Jesus deve ter e adquirir escravos, justamente, por meios que as Constituições permitem, quando puder para nossos colégios e casas de meninos.

LEITE, S. História da Companhia de Jesus no Brasil. Rio de Janeiro: Civilização Brasileira. 1938 (adaptado).

O texto explicita premissas da expansão ultramarina portuguesa ao buscar justificar a', 'C', 2.11495, 1.84337, 0.12869, NULL, 'palavras-chave'),
  -- Questão 82 · CH · Geografia · Geografia física e questões ambientais · H26
  (2020, 82, 1, NULL, 'CH', 'Geografia', 'Geografia física e questões ambientais', 26, 96883, 'As cidades de Puebla, no México, e Legazpi, nas Filipinas, não têm quase nada em comum. Estão muito longe uma da outra e são habitadas por povos muito diferentes. O que as une é um trágico detalhe de sua geografia. Elas foram erguidas na vizinhança de alguns dos vulcões mais perigosos do mundo: o mexicano Popocatepéti e  filipino Mayon. Seus habitantes precisam estar prontos para correr a qualquer hora. Eles fazem parte dos 550 milhões de indivíduos que moram em zonas de risco vulcânico no mundo. Ao contrário do que seria sensato, continuam ali, indiferentes ao perigo que os espreita.

ANGELO, C. Disponível em http://super.abril.com.br. Acesso em: 24 out. 2015 (adaptado).

A característica física que justifica a fixação do homem nos locais apresentados no texto é a ocorrência de', 'A', 2.73973, 0.99387, 0.26428, NULL, 'palavras-chave'),
  -- Questão 83 · CH · História · Antiguidade e Idade Média · H15
  (2020, 83, 1, NULL, 'CH', 'História', 'Antiguidade e Idade Média', 15, 95904, 'Ao abrigo do teto, sua jornada de fé começava na sala de jantar. Na pequena célula cristã, dividia-se a refeição e durante elas os crentes conversavam, rezavam e liam cartas de correligionários residentes em locais diferentes do Império Romano (século II da Era Cristã). Esse ambiente garantia peculiar apoio emocional às experiências intensamente individuais que abrigava.

SENNET, R. **Carne e pedra**. Rio de Janeiro. Record, 2008.

Um motivo que explica a ambientação da prática descrita no texto encontra-se no(a)', 'D', 2.30836, 1.49244, 0.2204, NULL, 'palavras-chave'),
  -- Questão 84 · CH · Geografia · Geografia física e questões ambientais · H29
  (2020, 84, 1, NULL, 'CH', 'Geografia', 'Geografia física e questões ambientais', 29, 95948, 'A colisão entre uma placa continental e uma oceânica provocará a subducção desta última sob a placa continental, que, a exemplo dos arcos e ilhas, produzirá um arco magmático na borda do continente, composto por rochas vulcânicas acompanhado de deformações e metamorfismo tanto de rochas preexistentes como de parte das rochas formadas no processo.

TEIXEIRA, W. et al. (Org.). **Decifrando a Terra**. São Paulo: Oficina de Textos, 2000.

Qual feição fisiográfica é gerada pelo processo tectônico apresentado?', 'E', 2.20464, 1.56358, 0.14004, NULL, 'palavras-chave'),
  -- Questão 85 · CH · Sociologia · Tecnologia, mídia e sociedade · H21
  (2020, 85, 1, NULL, 'CH', 'Sociologia', 'Tecnologia, mídia e sociedade', 21, 98153, 'O movimento sedicioso ocorrido na capitania de Pernambuco, no ano 1817, foi analisado de formas diferentes por dois meios de comunicação daquela época. O Correio Braziliense apontou para o fato de ser “a comoção no Brasil motivada por um descontentamento geral, e não por maquinações de alguns indivíduos”. Já a Gazeta do Rio de Janeiro considerou o movimento como um “pontual desvio de norma, apenas uma ‘mancha’ nas ‘páginas da História Portuguesa’, tão distinta pelos testemunhos de amor e respeito que os vassalos desta nação consagram ao seu soberano”.

JANCSÓ, I; PIMENTA, J. P. Peças de um mosaico. In: MOTA, C. G. (Org.). **Viagem Incompleta**: a experiência brasileira (1500-2000). São Paulo: Senac, 2000 (adaptado).

Os fragmentos das matérias jornalísticas sobre o acontecimento, embora com percepções diversas, relacionam-se a um aspecto do processo de independência da colônia luso-americana expresso em dissensões entre', 'B', 2.17784, 1.21931, 0.26503, NULL, 'palavras-chave'),
  -- Questão 86 · CH · História · Idade Moderna e Contemporânea · H22
  (2020, 86, 1, NULL, 'CH', 'História', 'Idade Moderna e Contemporânea', 22, 45217, 'Declaração de Direitos do Homem e do Cidadão — 1789

Os representantes do povo francês, tendo em vista que a ignorância, o esquecimento ou o desprezo dos direitos do homem são as únicas causas dos males públicos e da corrupção dos governos, resolveram declarar solenemente os direitos naturais, inalienáveis e sagrados do homem, a fim de que esta declaração, sempre presente em todos os membros do corpo social, lhes lembre permanentemente seus direitos e seus deveres; a fim de que as reivindicações dos cidadãos, fundados em princípios simples e incontestáveis, se dirijam sempre à conservação da Constituição e à felicidade geral.

Disponível em: www.direitoshumanosusp.br. Acesso em: 7 jun. 2018 (adaptado).

Esse documento, elaborado no contexto da Revolução Francesa, reflete uma profunda mudança social ao estabelecer a', 'D', 3.55293, 1.2341, 0.18404, NULL, 'palavras-chave'),
  -- Questão 87 · CH · História · Antiguidade e Idade Média · H24
  (2020, 87, 1, NULL, 'CH', 'História', 'Antiguidade e Idade Média', 24, 85886, 'Na Grécia, o conceito de povo abrange tão somente aqueles indivíduos considerados cidadãos. Assim é possível perceber que o conceito de povo era muito restritivo. Mesmo tendo isso em conta, a forma democrática vivenciada e experimentada pelos gregos atenienses nos séculos IV e V a.C. pode ser caracterizada, fundamentalmente, como direta.

MANDUCO, A. **Ciência política**. São Paulo: Saraiva, 2011.

Naquele contexto, a emergência do sistema de governo mencionado no excerto promoveu o(a)', 'E', 3.71752, 1.25879, 0.16922, NULL, 'palavras-chave'),
  -- Questão 88 · CH · Geografia · Geografia física e questões ambientais · H27
  (2020, 88, 1, NULL, 'CH', 'Geografia', 'Geografia física e questões ambientais', 27, 112015, '**TEXTO I**

![](/midia/enem/2020/q088/ada0afae-fb30-4b1b-884b-d49633da9513.webp)

Rio Tietê, São Paulo (SP). Foto: Delfim Martins/Pulsar.

**TEXTO II**

O Rio Tietê está morto. Ao menos uma parte dele: 137 quilômetros, para ser mais preciso. Uma pesquisa da Fundação SOS Mata Atlântica mostra que, em 2016, o trecho do rio com qualidade de água classificada como ruim ou péssima começa em Itaquaquecetuba, passa por toda a Região Metropolitana de São Paulo e chega até Cabreúva, já no interior de São Paulo. Nesse trecho, a água não tem oxigênio suficiente para abrigar vida.

Disponível em: http://epoca.globo.com. Acesso em: 7 dez. 2017 (adaptado).

Considerando a análise dos textos, a condição atual desse rio tem como origem a', 'C', 1.02685, 0.10876, 0.19583, NULL, 'palavras-chave'),
  -- Questão 89 · CH · História · Povos indígenas, africanos e diversidade cultural · H1
  (2020, 89, 1, NULL, 'CH', 'História', 'Povos indígenas, africanos e diversidade cultural', 1, 96190, 'Adão, ainda que supuséssemos que suas faculdades racionais fossem inteiramente perfeitas desde o início, não poderia ter inferido da fluidez e transparência da água que ela o sufocaria, nem da luminosidade e calor do fogo que este poderia consumi-lo. Nenhum objeto jamais revela, pelas qualidades que aparecem aos sentidos, nem as causas que o produziram, nem os efeitos que dele provirão; e tampouco nossa razão é capaz de extrair, sem auxílio da experiência, qualquer conclusão referente à existência efetiva de coisas ou questões de fato.

HUME, D. Uma investigação sobre o entendimento humano. São Paulo: Unesp, 2003.

Segundo o autor, qual é a origem do conhecimento humano?', 'D', 2.78486, 0.55811, 0.19808, NULL, 'habilidade'),
  -- Questão 90 · CH · Geografia · Geografia física e questões ambientais · H14
  (2020, 90, 1, NULL, 'CH', 'Geografia', 'Geografia física e questões ambientais', 14, 111863, '**TEXTO I**

O aumento de casos suspeitos de febre amarela em Minas pode estar relacionado à tragédia de Mariana, em 2015, segundo a bióloga da Fiocruz Márcia Chame. A hipótese tem como ponto de partida a localização das cidades mineiras que identificaram até o momento casos de pacientes com sintomas da doença. Grande parte está na região próxima do Rio Doce, afetado pelo rompimento da Barragem de Fundão, em novembro de 2015.

FORMENTI, L. Para a bióloga, surto de febre amarela pode ter relação com tragédia de Mariana. **O Estado de São Paulo**, 14 jan. 2017.

**TEXTO II**

Por outros lado, Servio Ribeiro considera remota a possibilidade de influência da tragédia de Mariana (MG) neste surto de febre amarela em Minas Gerais. “A febre amarela é uma doença de interior de floresta. O mosquito que a transmite põe ovos em cavidades de árvores e em bromélias. É um mosquito da estrutura da floresta. Ele não se relaciona muito com grandes corpos-d’água e com rios. As cidades afetadas pela doença estão em uma região onde os rejeitos não chegaram com força para derrubar a floresta”, diz o biólogo.

RODRIGUES, L. Especialistas investigam relação entre febre amarela e degradação ambiental. **Agência Brasil**, 25 jan. 2017.

Sobre a tragédia de Mariana, os textos apresentam divergência quanto ao(à)', 'D', 1.02714, 0.71578, 0.17357, NULL, 'palavras-chave'),
  -- Questão 91 · CN · Química · Modelos atômicos e tabela periódica · H3
  (2020, 91, 2, NULL, 'CN', 'Química', 'Modelos atômicos e tabela periódica', 3, 84184, '![](/midia/enem/2020/q091/2b4a24ac-8976-46b5-8eb0-67c6db97515d.webp)

DAVIS, J. Disponível em: http://garfield.com. Acesso em: 10 fev. 2015.

Por qual motivo ocorre a eletrização ilustrada na tirinha?', 'D', 1.85393, 0.63073, 0.178, NULL, 'palavras-chave'),
  -- Questão 92 · CN · Química · Química ambiental e energia · H19
  (2020, 92, 2, NULL, 'CN', 'Química', 'Química ambiental e energia', 19, 79124, 'A enorme quantidade de resíduos gerados pelo consumo crescente da sociedade traz para a humanidade uma preocupação socioambiental, em especial pela quantidade de lixo produzido. Além da reciclagem e do reúso, pode-se melhorar ainda mais a qualidade de vida, substituindo polímeros convencionais por polímeros biodegradáveis.

Esses polímeros têm grandes vantagens socioambientais em relação aos convencionais porque', 'D', 1.71246, -0.07547, 0.17405, NULL, 'palavras-chave'),
  -- Questão 93 · CN · Física · Eletricidade e magnetismo · H5
  (2020, 93, 2, NULL, 'CN', 'Física', 'Eletricidade e magnetismo', 5, 62745, 'Uma pessoa percebe que a bateria de seu veículo fica descarregada após cinco dias sem uso. No início desse período, a bateria funcionava normalmente e estava com o total de sua carga nominal, de 60 Ah. Pensando na possibilidade de haver uma corrente de fuga, que se estabelece mesmo com os dispositivos elétricos do veículo desligados, ele associa um amperímetro digital ao circuito do veículo.

Qual dos esquemas indica a maneira com que o amperímetro deve ser ligado e a leitura por ele realizada?', 'B', 2.74421, 1.55431, 0.18593, NULL, 'palavras-chave'),
  -- Questão 94 · CN · Química · Química orgânica · H24
  (2020, 94, 2, NULL, 'CN', 'Química', 'Química orgânica', 24, 60072, 'Um microempresário do ramo de cosméticos utiliza óleos essenciais e quer produzir um creme com fragrância de rosas. O principal componente do óleo de rosas tem cadeia poli-insaturada e hidroxila em carbono terminal. O catálogo dos óleos essenciais apresenta, para escolha da essência, estas estruturas químicas:

![](/midia/enem/2020/q094/cd807044-741c-49d0-893a-9d11bfd1e72b.webp)

Qual substância o empresário deverá utilizar?', 'A', 4.35472, 1.09202, 0.14701, NULL, 'palavras-chave'),
  -- Questão 95 · CN · Biologia · Ecologia e meio ambiente · H4
  (2020, 95, 2, NULL, 'CN', 'Biologia', 'Ecologia e meio ambiente', 4, 31244, 'A fragmentação dos hábitats é caracterizada pela formação de ilhas da paisagem original, circundadas por áreas transformadas. Esse tipo de interferência no ambiente ameaça a biodiversidade. Imagine que uma população de onças foi isolada em uma mata pequena. Elas se extinguiriam mesmo sem terem sido abatidas. Diversos componentes da ilha de hábitat, como o tamanho, a heterogeneidade, o seu entorno, a sua conectividade e o efeito de borda são determinantes para a persistência ou não das espécies originais.
Uma medida que auxilia na conservação da biodiversidade nas ilhas mencionadas no texto compreende a', 'C', 2.91476, 1.12362, 0.11243, NULL, 'palavras-chave'),
  -- Questão 96 · CN · Química · Estequiometria e grandezas químicas · H25
  (2020, 96, 2, NULL, 'CN', 'Química', 'Estequiometria e grandezas químicas', 25, 17936, 'A sacarase (ou invertase) é uma enzima que atua no intestino humano hidrolisando o dissacarídeo sacarose nos monossacarídeos glicose e frutose. Em um estudo cinético da reação de hidrólise da sacarose (C12H22O11), foram dissolvidos 171 g de sacarose em 500 mL de água. Observou-se que, a cada 100 minutos de reação, a concentração de sacarose foi reduzida à metade, qualquer que fosse o momento escolhido como tempo inicial. As massas molares dos elementos H, C e O são iguais a 1, 12 e 16 g mo1–1, respectivamente.

Qual é a concentração de sacarose depois de 400 minutos do início da reação de hidrólise?', 'B', 3.01205, 1.50249, 0.18745, NULL, 'palavras-chave'),
  -- Questão 97 · CN · Biologia · Ecologia e meio ambiente · H9
  (2020, 97, 2, NULL, 'CN', 'Biologia', 'Ecologia e meio ambiente', 9, 14966, 'Grandes reservatórios de óleo leve de melhor qualidade e que produz petróleo mais fino foram descobertos no litoral brasileiro numa camada denominada pré-sal, formada há 150 milhões de anos.

A utilização desse recurso energético acarreta para o ambiente um desequilíbrio no ciclo do', 'D', 1.99076, 0.67442, 0.18662, NULL, 'palavras-chave'),
  -- Questão 98 · CN · Física · Eletricidade e magnetismo · H23
  (2020, 98, 2, NULL, 'CN', 'Física', 'Eletricidade e magnetismo', 23, 59913, 'Em uma usina geradora de energia elétrica, seja através de uma queda-d’água ou através de vapor sob pressão, as pás do gerador são postas a girar. O movimento relativo de um ímã em relação a um conjunto de bobinas produz um fluxo magnético variável através delas, gerando uma diferença de potencial em seus terminais. Durante o funcionamento de um dos geradores, o operador da usina percebeu que houve um aumento inesperado da diferença de potencial elétrico nos terminais das bobinas.

Nessa situação, o aumento do módulo da diferença de potencial obtida nos terminais das bobinas resulta do aumento do(a)', 'D', 2.29781, 1.5026, 0.13077, NULL, 'palavras-chave'),
  -- Questão 99 · CN · Física · Mecânica: movimento e forças · H20
  (2020, 99, 2, NULL, 'CN', 'Física', 'Mecânica: movimento e forças', 20, 49867, 'Você foi contratado para sincronizar os quatro semáforos de uma avenida, indicados pelas letras O, A, B e C, conforme a figura.

![](/midia/enem/2020/q099/8e10e13c-cd79-41f1-8f07-0952b17a98c8.webp)

Os semáforos estão separados por uma distância de 500m. Segundo os dados estatísticos da companhia controladora de trânsito, um veículo, que está inicialmente parado no semáforo O, tipicamente parte com aceleração constante de 1 m s–2 até atingir a velocidade de 72 km h–1 e, a partir daí, prossegue com velocidade constante. Você deve ajustar os semáforos A, B e C de modo que eles mudem para a cor verde quando o veículo estiver a 100 m de cruzá-los, para que ele não tenha que reduzir a velocidade em nenhum momento.

Considerando essas condições, aproximadamente quanto tempo depois da abertura do semáforo O os semáforos A, B e C devem abrir, respectivamente?', 'D', 3.21388, 1.90806, 0.17205, NULL, 'palavras-chave'),
  -- Questão 100 · CN · Química · Soluções, ácidos, bases e sais · H26
  (2020, 100, 2, NULL, 'CN', 'Química', 'Soluções, ácidos, bases e sais', 26, 76371, 'Nos dias atuais, o amplo uso de objetos de plástico gera bastante lixo, que muitas vezes é eliminado pela população por meio da queima. Esse procedimento é prejudicial ao meio ambiente por lançar substâncias poluentes. Para constatar esse problema, um estudante analisou a decomposição térmica do policloreto de vinila (PVC), um tipo de plástico, cuja estrutura é representada na figura.

![](/midia/enem/2020/q100/be9ac81e-eeb8-4ad2-b10d-25c4c422d759.webp)

Para realizar esse experimento, o estudante colocou uma amostra de filme de PVC em um tubo de ensaio e o aqueceu, promovendo a decomposição térmica. Houve a liberação majoritária de um gás diatômico heteronuclear que foi recolhido em um recipiente acoplado ao tubo de ensaio. Esse gás, quando borbulhado em solução alcalina diluída contendo indicador ácido-base, alterou a cor da solução. Além disso, em contato com uma solução aquosa de carbonato de sódio (Na2CO3), liberou gás carbônico.

Qual foi o gás liberado majoritariamente na decomposição térmica desse tipo de plástico?', 'E', 2.39814, 1.69946, 0.19017, NULL, 'palavras-chave'),
  -- Questão 101 · CN · Biologia · Ecologia e meio ambiente · H16
  (2020, 101, 2, NULL, 'CN', 'Biologia', 'Ecologia e meio ambiente', 16, 10035, 'Uma população (momento A) sofre isolamento em duas subpopulações (momento B) por um fator de isolamento (I). Passado um tempo, essas subpopulações apresentam características fenotípicas e genotípicas que as distinguem (momento C), representadas na figura pelas tonalidades de cor. O posterior desaparecimento do fator de isolamento I pode levar, no momento D, às situações Dl e D2.

![](/midia/enem/2020/q101/aa85fb73-5f76-41ff-958e-c194b4a9a3eb.webp)

A representação indica que, no momento D, na situação', 'C', 2.40418, 0.72028, 0.21294, NULL, 'palavras-chave'),
  -- Questão 102 · CN · Química · Materiais, ligações e propriedades · H8
  (2020, 102, 2, NULL, 'CN', 'Química', 'Materiais, ligações e propriedades', 8, 79139, 'A obtenção de óleos vegetais, de maneira geral, passa pelas etapas descritas no quadro.

![](/midia/enem/2020/q102/4972c2e5-3c86-412f-96ca-52378d89740c.webp)

Qual das subetapas do processo é realizada em função apenas da polaridade das substâncias?', 'D', 3.31199, 1.88363, 0.1386, NULL, 'palavras-chave'),
  -- Questão 103 · CN · Química · Química ambiental e energia · H10
  (2020, 103, 2, NULL, 'CN', 'Química', 'Química ambiental e energia', 10, 87702, 'O dióxido de carbono passa para o estado sólido (gelo seco) a –78 °C e retorna ao estado gasoso à temperatura ambiente. O gás é facilmente solubilizado em água, capaz de absorver radiação infravermelha da superfície da terra e não conduz eletricidade. Ele é utilizado como maté – ria-prima para a fotossíntese até o limite de saturação. Após a fixação pelos organismos autotróficos, o gás retorna ao meio ambiente pela respiração aeróbica, fermentação, decomposição ou por resíduos industriais, queima de combustíveis fósseis e queimadas. Apesar da sua importância ecológica, seu excesso causa perturbações no equilíbrio ambiental.

Considerando as propriedades descritas, o aumento atmosférico da substância afetará os organismos aquáticos em razão da', 'A', 2.27533, 1.8581, 0.2625, NULL, 'palavras-chave'),
  -- Questão 104 · CN · Biologia · Botânica e diversidade dos seres vivos · H14
  (2020, 104, 2, NULL, 'CN', 'Biologia', 'Botânica e diversidade dos seres vivos', 14, 95441, 'Grupos de proteção ao meio ambiente conseguem resgatar muitas aves aquáticas vítimas de vazamentos de petróleo. Essas aves são lavadas com água e detergente neutro para a retirada completa do óleo de seu corpo e, posteriormente, são aquecidas, medicadas, desintoxicadas e alimentadas. Mesmo após esses cuidados, o retorno ao ambiente não pode ser imediato, pois elas precisam recuperar a capacidade de flutuação.

Para flutuar, essas aves precisam', 'E', 3.0376, 0.62392, 0.2084, NULL, 'palavras-chave'),
  -- Questão 105 · CN · Física · Calor e termodinâmica · H6
  (2020, 105, 2, NULL, 'CN', 'Física', 'Calor e termodinâmica', 6, 53548, 'Os manuais de refrigerador apresentam a recomendação de que o equipamento não deve ser instalado próximo a fontes de calor, como fogão e aquecedores, ou em local onde incida diretamente a luz do sol. A instalação em local inadequado prejudica o funcionamento do refrigerador e aumenta o consumo de energia.

O não atendimento dessa recomendação resulta em aumento do consumo de energia porque', 'D', 0.29544, 3.80025, 0.02691, NULL, 'palavras-chave'),
  -- Questão 106 · CN · Física · Mecânica: movimento e forças · H17
  (2020, 106, 2, NULL, 'CN', 'Física', 'Mecânica: movimento e forças', 17, 84444, 'Um mergulhador fica preso ao explorar uma caverna no oceano. Dentro da caverna formou-se um bolsão de ar, como mostrado na figura, onde o mergulhador se abrigou.

![](/midia/enem/2020/q106/3801fbf6-0a3e-4c46-8fc4-c4320a301b21.webp)

Durante o resgate, para evitar danos a seu organismo, foi necessário que o mergulhador passasse por um processo de descompressão antes de retornar à superfície para que seu corpo ficasse novamente sob pressão atmosférica. O gráfico mostra a relação entre os tempos de descompressão recomendados para indivíduos nessa situação e a variação de pressão.

![](/midia/enem/2020/q106/10dde44b-2cca-4b56-ac19-e02b9ad8c6ed.webp)

Considere que a aceleração da gravidade seja igual a ![](/midia/enem/2020/q106/94dd406d-624c-48ad-9818-0e3a20f7b55e.webp) e que a densidade da água seja de ![](/midia/enem/2020/q106/c214e00c-3d72-464f-80b7-0bcf86eeae14.webp).

Em minutos, qual é o tempo de descompressão a que o mergulhador deverá ser submetido?', 'C', 3.17216, 1.35723, 0.2178, NULL, 'palavras-chave'),
  -- Questão 107 · CN · Química · Materiais, ligações e propriedades · H7
  (2020, 107, 2, NULL, 'CN', 'Química', 'Materiais, ligações e propriedades', 7, 78655, 'A Torre Eiffel, com seus 324 metros de altura, feita com treliças de ferro, pesava 7 300 toneladas quando terminou de ser construída em 1889. Um arquiteto resolve construir um protótipo dessa torre em escala 1:100, usando os mesmos materiais (cada dimensão linear em escala de 1:100 do monumento real).  Considere que a torre real tenha uma massa Mtorre e exerça na fundação sobre a qual foi erguida uma pressão Ptorre. O modelo construído pelo arquiteto terá uma massa Mmodelo e exercerá uma pressão Pmodelo .

![](/midia/enem/2020/q107/c7f2aee2-29a9-4890-a8ac-7e5b0a2c774d.webp)

Como a pressão exercida pela torre se compara com a pressão exercida pelo protótipo? Ou seja, qual é a razão entre as pressões (Ptorre)/(Pmodelo)?', 'C', 0.50541, 0.95758, 0.04207, NULL, 'habilidade'),
  -- Questão 108 · CN · Biologia · Saúde e doenças · H30
  (2020, 108, 2, NULL, 'CN', 'Biologia', 'Saúde e doenças', 30, 83046, '“Na indústria farmacêutica, é muito comum o emprego de substâncias de revestimento em medicamentos de uso oral, pois trazem uma série de benefícios como alteração de sabor em medicamentos que tenham gosto ruim, melhoria da assimilação do composto, entre outras ações. Alguns compostos poliméricos à base do polissacarídeo celulose são utilizados para garantir que o fármaco somente seja liberado quando em contato com soluções aquosas cujo pH se encontre próximo da faixa da neutralidade.”

(BORTOLINI, K. et al. Análise de perfil de dissolução de cápsulas gastrorresistentes utilizando polímeros industriais com aplicação em farmácias magistrais, Revista da Unifebe, n. 12, 2013. Adaptado.)

Qual é a finalidade do uso desse revestimento à base de celulose?', 'C', 1.29492, 1.17942, 0.15943, NULL, 'palavras-chave'),
  -- Questão 109 · CN · Física · Calor e termodinâmica · H18
  (2020, 109, 2, NULL, 'CN', 'Física', 'Calor e termodinâmica', 18, 97512, 'As panelas de pressão reduzem o tempo de cozimento dos alimentos por elevar a temperatura de ebulição da água. Os usuários conhecedores do utensílio normalmente abaixam a intensidade do fogo em panelas de pressão após estas iniciarem a saída dos vapores.

Ao abaixar o fogo, reduz-se a chama, pois assim evita-se o(a)', 'E', 1.45425, 1.67689, 0.14048, NULL, 'palavras-chave'),
  -- Questão 110 · CN · Química · Transformações e reações químicas · H19
  (2020, 110, 2, NULL, 'CN', 'Química', 'Transformações e reações químicas', 19, 82708, 'A nanotecnologia pode ser caracterizada quando os compostos estão na ordem de milionésimos de milímetros, como na utilização de nanomateriais catalíticos nos processos industriais. O uso desses materiais aumenta a eficiência da produção, consome menos energia e gera menores quantidades de resíduos. O sucesso dessa aplicação tecnológica muitas vezes está relacionado ao aumento da velocidade da reação química envolvida.

O êxito da aplicação dessa tecnologia é por causa da realização de reações químicas que ocorrem em condições de', 'D', 2.11734, 1.59379, 0.09209, NULL, 'palavras-chave'),
  -- Questão 111 · CN · Física · Ondas, óptica e radiação · H1
  (2020, 111, 2, NULL, 'CN', 'Física', 'Ondas, óptica e radiação', 1, 85606, 'Os fones de ouvido tradicionais transmitem a música diretamente para os nossos ouvidos. Já os modelos dotados de tecnologia redutora de ruído — Cancelamento de Ruído (CR) — além de transmitirem música, também reduzem todo ruído inconsistente à nossa volta, como o barulho de turbinas de avião e aspiradores de pó. Os fones de ouvido CR não reduzem realmente barulhos irregulares como discursos e choros de bebês. Mesmo assim, a supressão do ronco das turbinas do avião contribui para reduzir a “fadiga de ruído”, um cansaço persistente provocado pela exposição a um barulho alto por horas a fio. Esses aparelhos também permitem que nós ouçamos músicas ou assistamos a vídeos no trem ou no avião a um volume muito menor (e mais seguro).

Disponível em: http://tecnologia.uol.com.br, Acesso em: 21 abr, 2015 (adaptado).

A tecnologia redutora de ruído CR utilizada na produção de fones de ouvido baseia-se em qual fenômeno ondulatório?', 'B', 2.97674, 1.69468, 0.29489, NULL, 'palavras-chave'),
  -- Questão 112 · CN · Química · Transformações e reações químicas · H6
  (2020, 112, 2, NULL, 'CN', 'Química', 'Transformações e reações químicas', 6, 111722, 'Para garantir que produtos eletrônicos estejam armazenados de forma adequada antes da venda, algumas empresas utilizam cartões indicadores de umidade nas embalagens desses produtos. Alguns desses cartões contêm um sal de cobalto que muda de cor em presença de água, de acordo com a equação química:

![](/midia/enem/2020/q112/3a5d84b5-cdc6-4ede-b856-91cf1b9bd52d.webp)

Como você procederia para reutilizar, num curto intervalo de tempo, um cartão que já estivesse com a coloração rosa?', 'D', 1.64715, 0.84954, 0.17537, NULL, 'palavras-chave'),
  -- Questão 113 · CN · Física · Mecânica: movimento e forças · H3
  (2020, 113, 2, NULL, 'CN', 'Física', 'Mecânica: movimento e forças', 3, 83584, 'Nos desenhos animados, com frequência se vê um personagem correndo na direção de um abismo, mas, ao invés de cair, ele continua andando no vazio e só quando percebe que não há nada sob seus pés é que ele para de andar e cai verticalmente. No entanto, para observar uma trajetória de queda num experimento real, pode-se lançar uma bolinha, com velocidade constante (V0), sobre a superfície de uma mesa e verificar o seu movimento de queda até o chão.

Qual figura melhor representa a trajetória de queda da bolinha?', 'D', 3.26129, 0.47507, 0.24933, NULL, 'palavras-chave'),
  -- Questão 114 · CN · Física · Ondas, óptica e radiação · H1
  (2020, 114, 2, NULL, 'CN', 'Física', 'Ondas, óptica e radiação', 1, 89494, 'Dois engenheiros estão verificando se uma cavidade perfurada no solo está de acordo com o planejamento de uma obra, cuja profundidade requerida é de 30 m. O teste é feito por um dispositivo denominado oscilador de áudio de frequência variável, que permite relacionar a profundidade com os valores da frequência de duas ressonâncias consecutivas, assim como em um tubo sonoro fechado. A menor frequência de ressonância que o aparelho mediu foi 135 Hz. Considere que a velocidade do som dentro da cavidade perfurada é de 360 m s–1.

Se a profundidade estiver de acordo com o projeto, qual será o valor da próxima frequência de ressonância que
será medida?', 'C', 2.28319, 2.62945, 0.24444, NULL, 'palavras-chave'),
  -- Questão 115 · CN · Biologia · Genética e biotecnologia · H11
  (2020, 115, 2, NULL, 'CN', 'Biologia', 'Genética e biotecnologia', 11, 49826, 'Instituições acadêmicas e de pesquisa no mundo estão inserindo genes em genomas de plantas que possam codificar produtos de interesse farmacológico. No Brasil, está sendo desenvolvida uma variedade de soja com um viricida ou microbicida capaz de prevenir a contaminação pelo vírus causador da aids. Essa leguminosa está sendo induzida a produzir a enzima cianovirina-N, que tem eficiência comprovada contra o vírus.

(OLIVEIRA, M. Remédio na planta. Pesquisa Fapesp, n. 206, abr. 2013.)

A técnica para gerar essa leguminosa é um exemplo de', 'B', 1.79438, 0.79213, 0.20738, NULL, 'palavras-chave'),
  -- Questão 116 · CN · Física · Eletricidade e magnetismo · H5
  (2020, 116, 2, NULL, 'CN', 'Física', 'Eletricidade e magnetismo', 5, 111430, 'Um estudante tem uma fonte de tensão com corrente contínua que opera em tensão fixa de 12 V. Como precisa alimentar equipamentos que operam em tensões menores, ele emprega quatro resistores de 100 para construir um divisor de tensão. Obtém-se este divisor associando os resistores, como exibido na figura. Os aparelhos podem ser ligados entre os pontos A, B, C, D e E, dependendo da tensão especificada.

![](/midia/enem/2020/q116/179bf71d-7af2-4a58-856b-2504c192636d.webp)

Ele tem um equipamento que opera em 9,0 V com uma resistência interna de 10 kΩ.

Entre quais pontos do divisor de tensão esse equipamento deve ser ligado para funcionar corretamente e qual será o valor da intensidade da corrente nele estabelecida?', 'D', 1.82854, 2.08846, 0.1837, NULL, 'palavras-chave'),
  -- Questão 117 · CN · Biologia · Citologia e bioquímica · H2
  (2020, 117, 2, NULL, 'CN', 'Biologia', 'Citologia e bioquímica', 2, 40151, '“Pesquisadores dos Estados Unidos desenvolveram uma nova técnica, que utiliza raios de luz infravermelha (invisíveis a olho nu) para destruir tumores. Primeiramente, o paciente recebe uma injeção com versões modificadas de anticorpos que têm a capacidade de “grudar” apenas nas células cancerosas. Sozinhos, eles não fazem nada contra o tumor. Entretanto, esses anticorpos estão ligados a uma molécula, denominada IR700, que funcionará como uma “microbomba”, que irá destruir o câncer. Em seguida, o paciente recebe raios infravermelhos. Esses raios penetram no corpo e chegam até a molécula IR700, que é ativada e libera uma substância que ataca a célula cancerosa.”

(Disponível em: http://super.abril.com.br. Acesso em: 13 dez. 2012. Adaptado.)

Com base nas etapas de desenvolvimento, o nome apropriado para a técnica descrita é:', 'D', 2.11847, 1.57164, 0.14442, NULL, 'palavras-chave'),
  -- Questão 118 · CN · Biologia · Fisiologia humana e animal · H28
  (2020, 118, 2, NULL, 'CN', 'Biologia', 'Fisiologia humana e animal', 28, 14993, 'Aranhas, escorpiões, carrapatos e ácaros são representantes da classe dos _Aracnídeos_. Esses animais são terrestres em sua grande maioria e ocupam os mais variados hábitats, tais como montanhas altas, pântanos, desertos e solos arenosos. Podem ter sido os primeiros representantes do filo _Arthropoda_ a habitar a terra seca.

A característica que justifica o sucesso adaptativo desse grupo na ocupação do ambiente terrestre é a presença de', 'C', 0.99966, 1.19437, 0.21325, NULL, 'palavras-chave'),
  -- Questão 119 · CN · Química · Estequiometria e grandezas químicas · H10
  (2020, 119, 2, NULL, 'CN', 'Química', 'Estequiometria e grandezas químicas', 10, 83684, 'Pesquisadores coletaram amostras de água de um rio em pontos diferentes, distantes alguns quilômetros um do outro. Ao longo do rio, há locais de águas limpas, como também locais que recebem descarga de esgoto de área urbana, e locais onde há decomposição ativa com ausência de peixes. Os pesquisadores  analisaram dois parâmetros: oxigênio dissolvido (OD) e demanda bioquímica de oxigênio (DBO) em cada ponto de coleta de água, obtendo o gráfico:

![](/midia/enem/2020/q119/af2a9279-03a1-4f50-82b8-260984294c04.webp)

> Valores limites permitidos para águas doces destinadas ao abaste cimento para o consumo humano após tratamento convencional, segundo Resolução Conama n. 357/2005: OD≥5mgL–1 e DBO ≤ 5mgL–1.

O OD é proveniente da atmosfera e da fotossíntese que ocorre no curso-d’água e sua concentração é função das variáveis físicas, químicas e bioquímicas  locais. A DBO é a quantidade de oxigênio consumido por microrganismos em condições aeróbicas para degradar uma determinada quantidade de matéria orgânica, durante um período de tempo, numa temperatura de incubação específica.

Disponível em: www.programaaguaazul.rn.gov.br. Acesso em: 16 ago. 2014 (adaptado)

Qual ponto de amostragem da água do rio está mais próximo ao local em que o rio recebe despejo de esgoto?', 'A', 1.7008, 1.15068, 0.14749, NULL, 'palavras-chave'),
  -- Questão 120 · CN · Química · Estequiometria e grandezas químicas · H12
  (2020, 120, 2, NULL, 'CN', 'Química', 'Estequiometria e grandezas químicas', 12, 111537, 'O crescimento da frota de veículos em circulação no mundo tem levado à busca e desenvolvimento de tecnologias que permitam minimizar emissões de poluentes atmosféricos. O uso de veículos elétricos é uma das propostas mais propagandeadas por serem de emissão zero. Podemos comparar a emissão de carbono na forma de CO2 (massa molar igual a 44 g mol–1) para os dois tipos de carros (a combustão e elétrico). Considere que os veículos tradicionais a combustão, movidos a etanol (massa molar igual a 46 g mol–1), emitem uma média de 2,6 mol de CO2 por quilômetro rodado, e os elétricos emitem o equivalente a 0,45 mol de CO2 por quilômetro rodado (considerando as emissões na geração e transmissão da eletricidade). A reação  e combustão do etanol pode ser representada pela equação química:

C2H5OH (l) + 3 O2 (g) → 2 CO2 (g) + 3 H2O (g)

Foram analisadas as emissões de CO2 envolvidas em dois veículos, um movido a etanol e outro elétrico, em um mesmo trajeto de 1 000 km.

CHIARADIA, C. A. Estudo da viabilidade da implantação de frotas de veículos elétricos e híbridos elétricos no atual cenário econômico, político, energético e ambiental brasileiro. Guaratinguetá: Unesp, 2015 (adaptado)

A quantidade equivalente de etanol economizada, em quilograma, com o uso do veículo elétrico nesse trajeto, é mais próxima de', 'A', 2.82041, 2.00971, 0.12385, NULL, 'palavras-chave'),
  -- Questão 121 · CN · Biologia · Botânica e diversidade dos seres vivos · H29
  (2020, 121, 2, NULL, 'CN', 'Biologia', 'Botânica e diversidade dos seres vivos', 29, 38012, 'Em uma aula sobre metabolismo energético, foi  
apresentado um experimento clássico realizado por  
Engelmann. Um recipiente contendo bactérias aeróbias e  
uma alga verde filamentosa foi submetido à iluminação  
de uma fonte de luz, representada pelo microespectro.  
Após a explicação, um aluno esquematizou na lousa o  
resultado do referido experimento.

![](/midia/enem/2020/q121/b5782e2b-1313-47af-9d6d-7cf3d59851a9.webp)

Considerando a figura, a faixa do microespectro em que a
alga possui maior taxa de realização fotossintética é a do:', 'E', 1.88342, 1.48748, 0.27044, NULL, 'palavras-chave'),
  -- Questão 122 · CN · Biologia · Citologia e bioquímica · H15
  (2020, 122, 2, NULL, 'CN', 'Biologia', 'Citologia e bioquímica', 15, 55948, 'O exame parasitológico de fezes é utilizado para detectar  
ovos de parasitos. Um dos métodos utilizados,  
denominado de centrífugo-flutuação, considera a  
densidade dos ovos em relação a uma solução de  
densidade 1,15 g mL–1. Assim, ovos que flutuam na  
superfície dessa solução são detectados. Os dados de  
densidade dos ovos de alguns parasitos estão  
apresentados na tabela.

![](/midia/enem/2020/q122/6d38b272-e416-4b4c-a0cf-ff0b323bd6ae.webp)

Considerando-se a densidade dos ovos e da solução, ovos
de quais parasitos podem ser detectados por esse método?', 'C', 2.9073, 0.12756, 0.21003, NULL, 'habilidade'),
  -- Questão 123 · CN · Química · Química ambiental e energia · H19
  (2020, 123, 2, NULL, 'CN', 'Química', 'Química ambiental e energia', 19, 82243, 'Em seu laboratório, um técnico em química foi  
incumbido de tratar um resíduo, evitando seu descarte  
direto no meio ambiente. Ao encontrar o frasco, observou  
a seguinte informação: “Resíduo: mistura de acetato de  
etila e água”.

![](/midia/enem/2020/q123/f756b27e-21a4-4da1-a7c6-6b456d828c24.webp)

A fim de tratar o resíduo, recuperando o acetato de etila,
o técnico deve', 'E', 1.92924, 2.72331, 0.17678, NULL, 'palavras-chave'),
  -- Questão 124 · CN · Química · Química orgânica · H12
  (2020, 124, 2, NULL, 'CN', 'Química', 'Química orgânica', 12, 87690, 'Em 2011, uma falha no processo de perfuração realizado
por uma empresa petrolífera ocasionou derramamento de
petróleo na bacia hidrográfica de Campos, no Rio de
Janeiro.
Os impactos decorrentes desse derramamento ocorrem
porque os componentes do petróleo', 'D', 2.54499, 0.32436, 0.18403, NULL, 'palavras-chave'),
  -- Questão 125 · CN · Biologia · Ecologia e meio ambiente · H13
  (2020, 125, 2, NULL, 'CN', 'Biologia', 'Ecologia e meio ambiente', 13, 98228, 'Uma população encontra-se em equilíbrio genético  
quanto ao sistema ABO, em que 25% dos indivíduos  
pertencem ao grupo O e 16%, ao grupo A homozigotos.  
Considerando que: p = frequência de 1A; q = frequência  
de IB; e r = frequência de i, espera-se encontrar:

![](/midia/enem/2020/q125/205529ca-6e5b-49db-880c-6060fec53a4d.webp)

A porcentagem de doadores compatíveis para alguém do
grupo B nessa população deve ser de', 'D', 1.57481, 1.65344, 0.22044, NULL, 'palavras-chave'),
  -- Questão 126 · CN · Química · Radioatividade · H23
  (2020, 126, 2, NULL, 'CN', 'Química', 'Radioatividade', 23, 111709, 'Embora a energia nuclear possa ser utilizada para fins
pacíficos, recentes conflitos geopolíticos têm trazido
preocupações em várias partes do planeta e estimulado
discussões visando o combate ao uso de armas de
destruição em massa. Além do potencial destrutivo da
bomba atômica, uma grande preocupação associada ao
emprego desse artefato bélico é a poeira radioativa
deixada após a bomba ser detonada.
Qual é o processo envolvido na detonação dessa bomba?', 'A', 2.21526, 0.67088, 0.17268, NULL, 'palavras-chave'),
  -- Questão 127 · CN · Biologia · Botânica e diversidade dos seres vivos · H4
  (2020, 127, 2, NULL, 'CN', 'Biologia', 'Botânica e diversidade dos seres vivos', 4, 84057, 'Plantas pioneiras são as que iniciam o processo natural de cicatrização de uma área desprovida de vegetação. Em geral, têm pequeno porte e crescem muito rápido, desenvolvem-se a pleno sol e são pouco exigentes quanto às condições do solo. Produzem grande quantidade de sementes e possuem ciclo de vida curto.

(BLUM, C. T. Lista preliminar de espécies vegetais pioneiras nativas do Paraná – versão 2005. Disponível em: www.chaua.org.br. Acesso em: 10 fev. 2015.)

Essas plantas são importantes em um projeto de restauração ambiental, pois promovem, no solo,', 'C', 0.74154, 0.63222, 0.01071, NULL, 'palavras-chave'),
  -- Questão 128 · CN · Física · Calor e termodinâmica · H6
  (2020, 128, 2, NULL, 'CN', 'Física', 'Calor e termodinâmica', 6, 81964, 'Mesmo para peixes de aquário, como o peixe arco-íris, a temperatura da água fora da faixa ideal (26°C a 28°C), bem como sua variação brusca, pode afetar a saúde do animal. Para manter a temperatura da água dentro do aquário na média desejada, utilizam-se dispositivos de aquecimento com termostato. Por exemplo, para um aquário de 50 L, pode-se utilizar um sistema de aquecimento de 50 W otimizado para suprir sua taxa de resfriamento. Essa taxa pode ser considerada praticamente constante, já que a temperatura externa ao aquário é mantida pelas estufas. Utilize para a água o calor específico 4,0 kJ kg–1 K–1 e a densidade 1 kg L–1.

Se o sistema de aquecimento for desligado por 1 h, qual o valor mais próximo para a redução da temperatura da água do aquário?', 'C', 2.93991, 1.73038, 0.232, NULL, 'palavras-chave'),
  -- Questão 129 · CN · Biologia · Citologia e bioquímica · H29
  (2020, 129, 2, NULL, 'CN', 'Biologia', 'Citologia e bioquímica', 29, 77782, 'Em uma pesquisa estão sendo testados cinco quimioterápicos quanto à sua capacidade antitumoral. No entanto, para o tratamento de pacientes, sabe-se que é necessário verificar também o quanto cada composto agride células normais. Para o experimento, partiu-se de cultivos de células tumorais  colunas escuras na figura) e células normais (colunas claras) com o mesmo número de células iniciais. Dois grupos-controle não receberam quimioterápicos: controle de células  tumorais (CT) e de células normais (CN). As colunas I, II, III, IV e V correspondem aos grupos tratados com os cinco compostos. O número de células viáveis após os tratamentos está representado pelas colunas.

![](/midia/enem/2020/q129/084d2bf5-6e94-4744-961a-7ed4b515338f.webp)

Qual quimioterápico deve ser escolhido desse tipo de tumor?', 'B', 2.6178, 0.81621, 0.05772, NULL, 'palavras-chave'),
  -- Questão 130 · CN · Física · Ondas, óptica e radiação · H22
  (2020, 130, 2, NULL, 'CN', 'Física', 'Ondas, óptica e radiação', 22, 90016, 'Herschel, em 1880, começou a escrever sobre a condensação da luz solar no foco de uma lente e queria verificar de que maneira os raios coloridos contribuem para o aquecimento. Para isso, ele projetou sobre um anteparo o espectro solar obtido com um prisma, colocou termômetros nas diversas faixas de cores e verificou nos dados obtidos que um dos termômetros iluminados indicou um aumento de  temperatura maior para uma determinada faixa de frequências.

SAYURI, M.; GASPAR, M. B. Infravermelho na sala de aula. Disponível em: www.cienciamao.usp.br. Acesso em: 15 ago. 2016 (adaptado).

Para verificar a hipótese de Herschel, um estudante montou o dispositivo apresentado na figura. Nesse aparato, cinco recipientes contendo água, à mesma temperatura inicial, e separados por um material isolante térmico e refletor são posicionados lado a lado (A, B, C, D e E) no interior de uma caixa de material isolante térmico e opaco. A luz solar, ao entrar na caixa, atravessa o prisma e incide sobre os recipientes. O estudante aguarda até que ocorra o aumento da temperatura e a afere em cada recipiente.

![](/midia/enem/2020/q130/dd0c4cef-83b4-4f1f-b3ad-61655da87a3a.webp)

Em qual dos recipientes a água terá maior temperatura ao final do experimento?', 'A', 1.0062, 2.26887, 0.12084, NULL, 'palavras-chave'),
  -- Questão 131 · CN · Química · Transformações e reações químicas · H26
  (2020, 131, 2, NULL, 'CN', 'Química', 'Transformações e reações químicas', 26, 87642, 'A Química Verde é um ramo da química que prega o desenvolvimento de processos eficientes, que transformem a maior parte do reagente em produto, de  forma mais rápida e seletiva, que utilizem poucos reagentes, que produzam somente o produto desejado, evitando a formação de coprodutos, e que utilizem solventes não agressivos ao meio ambiente. Assim, as indústrias contornariam problemas relacionados à poluição ambiental e ao desperdício de água e energia.

O perfil de um processo que segue todos os princípios desse ramo da química pode ser representado por:', 'E', 3.99324, 0.94637, 0.16656, NULL, 'palavras-chave'),
  -- Questão 132 · CN · Química · Química ambiental e energia · H27
  (2020, 132, 2, NULL, 'CN', 'Química', 'Química ambiental e energia', 27, 111501, 'Megaespetáculos com queima de grande quantidade de fogos de artifício em festas de final de ano são muito comuns no Brasil. Após a queima, grande quantidade de material particulado permanece suspensa no ar. Entre os  
resíduos, encontram-se compostos de sódio, potássio, bário, cálcio, chumbo, antimônio, cromo, além de percloratos e gases, como os dióxidos de nitrogênio e  
enxofre.

(BRUNNING, A. The Chemistry of Firework Pollution. Disponível em: www.compoundchem.com. Acesso em: 1 dez. 2017. Adaptado.)

Esses espetáculos promovem riscos ambientais, porque', 'D', 1.46882, -0.23526, 0.19946, NULL, 'palavras-chave'),
  -- Questão 133 · CN · Física · Eletricidade e magnetismo · H21
  (2020, 133, 2, NULL, 'CN', 'Física', 'Eletricidade e magnetismo', 21, 84063, 'Há muitos mitos em relação a como se proteger de raios, cobrir espelhos e não pegar em facas, garfos e outros objetos metálicos, por exemplo. Mas, de fato, se houver uma tempestade com raios, alguns cuidados são importantes, como evitar ambientes abertos. Um bom abrigo para proteção é o interior de um automóvel, desde que este não seja conversível.

OLIVEIRA, A. Raios nas tempestades de verão. Disponível em: http://cienciahoje.uol.com.br. Acesso em: 10 dez, 2014 (adaptado).

Qual o motivo físico da proteção fornecida pelos automóveis, conforme citado no texto?', 'C', 2.95498, 1.28416, 0.16449, NULL, 'palavras-chave'),
  -- Questão 134 · CN · Química · Materiais, ligações e propriedades · H7
  (2020, 134, 2, NULL, 'CN', 'Química', 'Materiais, ligações e propriedades', 7, 87675, 'As moedas despertam o interesse de colecionadores, numismatas e investidores há bastante tempo. Uma moeda de 100% cobre, circulante no período do Brasil Colônia, pode ser bastante valiosa. O elevado valor gera  
a necessidade de realização de testes que validem a procedência da moeda, bem como a veracidade de sua composição. Sabendo que a densidade do cobre metálico é próxima de 9 g cm–3, um investidor negocia a aquisição  
de um lote de quatro moedas A, B, C e D fabricadas supostamente de 100% cobre e massas 26 g, 27 g, 10g e 36 g, respectivamente. Com o objetivo de testar a densidade das moedas, foi realizado um procedimento em que elas foram sequencialmente inseridas em uma proveta contendo 5 mL de água, conforme  
esquematizado.

![](/midia/enem/2020/q134/7910dbb6-4184-4a58-96eb-1068360a01b3.webp)

Com base nos dados obtidos, o investidor adquiriu as moedas', 'D', 2.46972, 0.95056, 0.13112, NULL, 'palavras-chave'),
  -- Questão 135 · CN · Biologia · Citologia e bioquímica · H13
  (2020, 135, 2, NULL, 'CN', 'Biologia', 'Citologia e bioquímica', 13, 32352, 'Os diferentes tipos de café que consumimos nem sempre vêm da mesma espécie de planta. As duas espécies de café mais utilizadas são _Coffea canephora_ e _Coffea arabica_. A primeira é diploide (2n = 22) e a segunda é tetraploide (2n  
\= 44). Acredita-se que a espécie tetraploide surgiu de um cruzamento natural entre _C. canephora_ e _C. eugenioides_, ambas diploides, há milhões de anos. De fato, as análises genéticas atuais nos cromossomos de _C. arabica_ detectam os alelos de ambas as origens.

A alteração cromossômica que poderia explicar o surgimento do café da espécie C. arabica é:', NULL, NULL, NULL, NULL, 'Item desconsiderado pelo INEP no cálculo da nota (Anulado)', 'palavras-chave'),
  -- Questão 136 · MT · Matemática · Razão, proporção e regra de três · H18
  (2020, 136, 2, NULL, 'MT', 'Matemática', 'Razão, proporção e regra de três', 18, 85224, 'A fabricação da Bandeira Nacional deve obedecer ao descrito na Lei n. 5.700, de 1º de setembro de 1971, que trata dos Símbolos Nacionais. No artigo que se refere às dimensões da Bandeira, observa-se:

“Para cálculos das dimensões, será tomada por base a largura, dividindo-a em 14 (quatorze) partes iguais, sendo que cada uma das partes será considerada uma medida ou um módulo (M). Os demais requisitos dimensionais seguem o critério abaixo:

1.  Comprimento será de vinte módulos (20 M);
2.  A distância dos vértices do losango amarelo ao quadro externo será de um módulo e sete décimos (1,7 M);
3.  O raio do círculo azul no meio do losango amarelo será de três módulos e meio (3,5 M).”

BRASIL, Lei n. 5.700, de 1° de setembro de 1971. Disponível em: www.planalto.gov.br. Acesso em: 15 set. 2015.

A figura indica as cores da bandeira do Brasil e localiza o quadro externo a que se refere a Lei n. 5.700.

![](/midia/enem/2020/q136/d4125f5f-361b-4d70-b868-340dde832d81.webp)

Um torcedor, preparando-se para a Copa do Mundo e dispondo de cortes de tecidos verde (180 cm x 150 cm) e  
amarelo (o quanto baste), deseja confeccionar a maior Bandeira Nacional possível a partir das medidas do tecido verde.

Qual a medida, em centímetro, do lado do menor quadrado de tecido azul que deverá ser comprado para confecção do círculo da bandeira desejada?', 'D', 1.50087, 2.33109, 0.12155, NULL, 'habilidade'),
  -- Questão 137 · MT · Matemática · Razão, proporção e regra de três · H1
  (2020, 137, 2, NULL, 'MT', 'Matemática', 'Razão, proporção e regra de três', 1, 82724, 'Uma empresa de ônibus utiliza um sistema de vendas de passagens que fornece a imagem de todos os assentos do ônibus, diferenciando os assentos já vendidos, por uma cor mais escura, dos assentos ainda disponíveis. A empresa monitora, permanentemente, o número de assentos já vendidos e compara-o com o número total de assentos do ônibus para avaliar a necessidade de alocação de veículos extras.

Na imagem tem-se a informação dos assentos já vendidos e dos assentos ainda disponíveis em um determinado instante.

![](/midia/enem/2020/q137/ff9b404e-91ec-42e5-af3a-e9aa62f10112.webp)

A razão entre o número de assentos já vendidos e o total de assentos desse ônibus, no instante considerado na image, é', 'A', 1.5867, -0.08552, 0.20086, NULL, 'palavras-chave'),
  -- Questão 138 · MT · Matemática · Grandezas, medidas e escalas · H11
  (2020, 138, 2, NULL, 'MT', 'Matemática', 'Grandezas, medidas e escalas', 11, 32975, 'A caixa-d’água de um edifício terá a forma de um paralelepípedo retângulo reto com volume igual a 28 080 litros. Em uma maquete que representa o edifício, a caixa d’água tem dimensões 2 cm x 3,51 cm x 4 cm.

Dado: 1 dm3 = 1 L

A escala usada pelo arquiteto foi', 'B', 3.35137, 3.34168, 0.16605, NULL, 'habilidade'),
  -- Questão 139 · MT · Matemática · Leitura de gráficos e tabelas · H26
  (2020, 139, 2, NULL, 'MT', 'Matemática', 'Leitura de gráficos e tabelas', 26, 59546, 'Os gráficos representam a produção de peças em uma indústria e as horas trabalhadas dos funcionários no período de cinco dias. Em cada dia, o gerente de produção aplica uma metodologia diferente de trabalho. Seu objetivo é avaliar a metodologia mais eficiente para utilizá-la como modelo nos próximos períodos. Sabe-se que, neste caso, quanto maior for a razão entre o número de peças produzidas e o número de horas trabalhadas, maior será a eficiência da metodologia.

![](/midia/enem/2020/q139/21679558-7757-4d62-8aa4-f22647acf6d6.webp)

![](/midia/enem/2020/q139/f2008e36-2cc8-4d8e-8a86-89023b091a80.webp)

Em qual dia foi aplicada a metodologia mais eficiente?', 'C', 2.75624, 0.62447, 0.09203, NULL, 'habilidade'),
  -- Questão 140 · MT · Matemática · Geometria plana · H13
  (2020, 140, 2, NULL, 'MT', 'Matemática', 'Geometria plana', 13, 111432, 'O proprietário de um apartamento decidiu instalar porcelanato no piso da sala. Essa sala tem formato retangular com 3,2 m de largura e 3,6 m de comprimento. As peças do porcelanato têm formato de um quadrado com lado medindo 80 cm. Esse porcelanato é vendido em dois tipos de caixas, com os preços indicados a seguir.

*   Caixas do tipo A: 4 unidades de piso, R$ 35,00;
*   Caixas do tipo B: 3 unidades de piso, R$ 27,00.

Na instalação do porcelanato, as peças podem ser recortadas e devem ser assentadas sem espaçamento entre elas, aproveitando-se ao máximo os recortes feitos.

A compra que atende às necessidades do proprietário, proporciona a menor sobra de pisos e resulta no menor preço é', 'C', 1.18053, 2.23254, 0.20706, NULL, 'palavras-chave'),
  -- Questão 141 · MT · Matemática · Aritmética e conjuntos numéricos · H3
  (2020, 141, 2, NULL, 'MT', 'Matemática', 'Aritmética e conjuntos numéricos', 3, 29531, 'Um hotel de 3 andares está sendo construído. Cada andar terá 100 quartos. Os quartos serão numerados de 100 a 399 e cada um terá seu número afixado à porta. Cada número será composto por peças individuais, cada uma simbolizando um único algarismo.

Qual a quantidade mínima de peças, simbolizando o algarismo 2, necessárias para identificar o número de todos os quartos?', 'A', 1.73821, 2.6803, 0.13986, NULL, 'habilidade'),
  -- Questão 142 · MT · Matemática · Probabilidade · H28
  (2020, 142, 2, NULL, 'MT', 'Matemática', 'Probabilidade', 28, 8028, 'O Estatuto do Idoso, no Brasil, prevê certos direitos às pessoas com idade avançada, concedendo a estas, entre outros benefícios, a restituição de imposto de renda antes dos demais contribuintes. A tabela informa os nomes e as idades de 12 idosos que aguardam suas restituições de imposto de renda. Considere que, entre os idosos, a restituição seja concedida em ordem decrescente de idade e que, em subgrupos de pessoas com a mesma idade, a ordem seja decidida por sorteio.

![](/midia/enem/2020/q142/b2b35329-a61a-40a8-a643-097c520ea8bb.webp)

Nessas condições, a probabilidade de João ser a sétima pessoa do grupo a receber sua restituição é igual a', 'E', 2.09221, 0.99371, 0.1329, NULL, 'palavras-chave'),
  -- Questão 143 · MT · Matemática · Porcentagem e matemática financeira · H24
  (2020, 143, 2, NULL, 'MT', 'Matemática', 'Porcentagem e matemática financeira', 24, 37990, 'No Brasil, o tempo necessário para um estudante realizar sua formação até a diplomação em um curso superior, considerando os 9 anos de ensino fundamental, os 3 anos do ensino médio e os 4 anos de graduação (tempo médio), é de 16 anos. No entanto, a realidade dos brasileiros mostra que o tempo médio de estudo de pessoas acima de 14 anos é ainda muito pequeno, conforme apresentado na tabela

![](/midia/enem/2020/q143/044568f1-b210-4552-8a3f-f8caa97fa8db.webp)

Considere que o incremento no tempo de estudo, a cada período, para essas pessoas, se mantenha constante até o ano 2050, e que se pretenda chegar ao patamar de 70% do tempo necessário à obtenção do curso superior dado anteriormente.

O ano em que o tempo médio de estudo de pessoas acima de 14 anos atingirá o percentual pretendido será', 'D', 1.5164, 1.9226, 0.2304, NULL, 'palavras-chave'),
  -- Questão 144 · MT · Matemática · Geometria espacial · H12
  (2020, 144, 2, NULL, 'MT', 'Matemática', 'Geometria espacial', 12, 37286, 'Uma torneira está gotejando água em um balde com capacidade de 18 litros. No instante atual, o balde se encontra com ocupação de 50% de sua capacidade. A cada segundo caem 5 gotas de água da torneira, e uma gota é formada, em média, por 5 × 10⁻² mL de água.

Quanto tempo, em hora, será necessário para encher completamente o balde, partindo do instante atual?', 'B', 3.25442, 1.5772, 0.1355, NULL, 'palavras-chave'),
  -- Questão 145 · MT · Matemática · Geometria espacial · H11
  (2020, 145, 2, NULL, 'MT', 'Matemática', 'Geometria espacial', 11, 7633, 'Um clube deseja produzir miniaturas em escala do troféu que ganhou no último campeonato. O troféu está representado na Figura 1 e é composto por uma base em formato de um paralelepípedo reto-retângulo de madeira, sobre a qual estão fixadas três hastes verticais que sustentam uma esfera de 30 cm de diâmetro, que fica centralizada sobre a base de madeira. O troféu tem 100 cm de altura, incluída sua base.

![](/midia/enem/2020/q145/e67a686b-079d-4129-b359-4e99d93e616e.webp)

A miniatura desse troféu deverá ser instalada no interior de uma caixa de vidro, em formato de paralelepípedo reto-retângulo, cujas dimensões internas de sua base estão indicadas na Figura 2, de modo que a base do troféu seja colada na base da caixa e distante das paredes laterais da caixa de vidro em pelo menos 1 cm. Deve ainda haver uma distância de exatos 2 cm entre o topo da esfera e a tampa dessa caixa de vidro. Nessas condições deseja-se fazer a maior miniatura possível.

A medida da altura, em centímetro, dessa caixa de vidro deverá ser igual a', 'B', 2.73149, 2.49854, 0.13472, NULL, 'palavras-chave'),
  -- Questão 146 · MT · Matemática · Funções · H21
  (2020, 146, 2, NULL, 'MT', 'Matemática', 'Funções', 21, 15248, 'Uma casa de dois andares está sendo projetada. É necessário incluir no projeto a construção de uma escada para o acesso ao segundo andar. Para o cálculo das dimensões dos degraus utilizam-se as regras:

2_h_ + _b_ — 63,5 ≤ 1,5 e 16 ≤ _h_ ≤ 19,

nas quais _h_ é a altura do degrau (denominada espelho) e _b_ é a profundidade da pisada, como mostra a figura. Por conveniência, escolheu-se a altura do degrau como sendo _h_ = 16. As unidades de _h_ e _b_ estão em centímetro.

![](/midia/enem/2020/q146/7b775aa4-0afa-4e70-b6d0-3a49cf66c41f.webp)

Nesse caso, o mais amplo intervalo numérico ao qual a profundidade da pisada (b) deve pertencer, para que as regras sejam satisfeitas é', 'C', 3.29625, 2.86173, 0.25529, NULL, 'habilidade'),
  -- Questão 147 · MT · Matemática · Grandezas, medidas e escalas · H10
  (2020, 147, 2, NULL, 'MT', 'Matemática', 'Grandezas, medidas e escalas', 10, 86282, 'Muitos modelos atuais de veículos possuem computador de bordo. Os computadores informam em uma tela diversas variações de grandezas associadas ao desempenho do carro, dentre elas o consumo médio de combustível. Um veículo, de um determinado modelo, pode vir munido de um dos dois tipos de computadores de bordo:

*   Tipo A: informa a quantidade X de litro de combustível gasto para percorrer 100 quilômetros
*   Tipo B: informa a quantidade de quilômetro que o veículo é capaz de percorrer com um litro de combustível.

Um veículo utiliza o computador do Tipo A, e ao final de uma viagem o condutor viu apresentada na tela a informação “X/100”.

Caso o seu veículo utilizasse o computador do Tipo B, o valor informado na tela seria obtido pela operação', 'C', 2.26511, 2.77688, 0.23479, NULL, 'habilidade'),
  -- Questão 148 · MT · Matemática · Leitura de gráficos e tabelas · H25
  (2020, 148, 2, NULL, 'MT', 'Matemática', 'Leitura de gráficos e tabelas', 25, 77477, 'A Pesquisa Nacional por Amostra de Domicílios (Pnad) é uma pesquisa feita anualmente pelo IBGE, exceto nos anos em que há Censo. Em um ano, foram entrevistados 363 mil jovens para fazer um levantamento sobre suas atividades profissionais e/ou acadêmicas. Os resultados da pesquisa estão indicados no gráfico.

![](/midia/enem/2020/q148/c9d3a77b-08a1-449b-9aac-b59928d168ba.webp)

Disponível em: http://noticias.uol.com.br. Acesso em 20 ago. 2014.

De acordo com as informações dadas, o número de jovens entrevistados que trabalha é', 'C', 2.96092, 0.8958, 0.18532, NULL, 'habilidade'),
  -- Questão 149 · MT · Matemática · Funções · H19
  (2020, 149, 2, NULL, 'MT', 'Matemática', 'Funções', 19, 84253, 'A Lei de Zipf, batizada com o nome do linguista americano George Zipf, é uma lei empírica que relaciona a frequência (_f_) de uma palavra em um dado texto com o seu ranking (_r_). Ela é dada por

![](/midia/enem/2020/q149/2d8babc0-0742-463e-81ce-b59315ecfef6.webp)

O ranking da palavra é a sua posição ao ordenar as palavras por ordem de frequência. Ou seja, _r_ = 1 para a palavra mais frequente, _r_ = 2 para a segunda palavra mais frequente e assim sucessivamente. A e B são constantes positivas.

Disponível em: http://klein.sbm.org.br. Acesso em: 12 ago. 2020 (adaptado).

Com base nos valores de X = log (r) e Y = log (f), é possível estimar valores para A e B.
No caso hipotético em que a lei é verificada exatamente, a relação entre Y e X é', 'A', 2.88702, 2.82281, 0.13958, NULL, 'habilidade'),
  -- Questão 150 · MT · Matemática · Funções · H22
  (2020, 150, 2, NULL, 'MT', 'Matemática', 'Funções', 22, 111714, 'Enquanto um ser está vivo, a quantidade de carbono 14 nele existente não se altera. Quando ele morre, essa quantidade vai diminuindo. Sabe-se que a meia-vida do carbono 14 é de 5 730 anos, ou seja, num fóssil de um organismo que morreu há 5 730 anos haverá metade do carbono 14 que existia quando ele estava vivo. Assim, cientistas e arqueólogos usam a seguinte fórmula para saber a idade de um fóssil encontrado: ![](/midia/enem/2020/q150/2b0e7c3b-061d-4c0b-bc57-f39af78d04ed.webp) em que t é o tempo, medido em ano, Q(t) é a quantidade de carbono 14 medida no instante t e Q0 é a quantidade de carbono 14 no ser vivo correspondente.

Um grupo de arqueólogos, numa de suas expedições, encontrou 5 fósseis de espécies conhecidas e mediram a  
quantidade de carbono 14 neles existente. Na tabela temos esses valores juntamente com a quantidade de carbono 14 nas referidas espécies vivas.

![](/midia/enem/2020/q150/ee42e39e-3e37-4eee-9caf-10248de385c9.webp)

O fóssil mais antigo encontrado nessa expedição foi', 'B', 2.13749, 1.78181, 0.156, NULL, 'habilidade'),
  -- Questão 151 · MT · Matemática · Geometria plana · H7
  (2020, 151, 2, NULL, 'MT', 'Matemática', 'Geometria plana', 7, 111461, 'Uma das Sete Maravilhas do Mundo Moderno é o Templo de Kukulkán, localizado na cidade de Chichén Itzá, no México. Geometricamente, esse templo pode ser representado por um tronco reto de pirâmide de base quadrada.

As quantidades de cada tipo de figura plana que formam esse tronco de pirâmide são', 'C', 2.99017, 1.89021, 0.15884, NULL, 'habilidade'),
  -- Questão 152 · MT · Matemática · Funções · H19
  (2020, 152, 2, NULL, 'MT', 'Matemática', 'Funções', 19, 85793, 'Um processo de aeração, que consiste na introdução de ar num líquido, acontece do seguinte modo: uma bomba B retira o líquido de um tanque T1 e o faz passar pelo aerador A1, que aumenta o volume do líquido em 15%, e em seguida pelo aerador A2, ganhando novo aumento de volume de 10%. Ao final, ele fica armazenado num tanque T2, de acordo com a figura

![](/midia/enem/2020/q152/b470d661-018e-4c10-8df1-9fa29a8b01ec.webp)

Os tanques T1 e T2 são prismas retos de bases retangulares, sendo que a base de T1 tem comprimento c e largura L, e a base de T2 tem comprimento ![](/midia/enem/2020/q152/5547d80f-89c2-46f3-898c-7cc6a21068d5.webp) e largura 2L.

Para finalizar o processo de aeração sem derramamento do líquido em T2, o responsável deve saber a relação entre a altura da coluna de líquido que já saiu de T1, denotada por x, e a altura da coluna de líquido que chegou a T2, denotada por y.

Disponível em: www.dec.ufcg.edu.br. Acesso em: 21 abr. 2015.

A equação que relaciona as medidas das alturas y e x é dada por', 'A', 2.94722, 2.06568, 0.12112, NULL, 'habilidade'),
  -- Questão 153 · MT · Matemática · Razão, proporção e regra de três · H17
  (2020, 153, 2, NULL, 'MT', 'Matemática', 'Razão, proporção e regra de três', 17, 49782, 'Para chegar à universidade, um estudante utiliza um metrô e, depois, tem duas opções:

*   seguir num ônibus, percorrendo 2,0 km;
*   alugar uma bicicleta, ao lado da estação do metrô, seguindo 3,0 km pela ciclovia.

O quadro fornece as velocidades médias do ônibus e da bicicleta, em km/h, no trajeto metrô-universidade.

![](/midia/enem/2020/q153/e577551e-7571-4872-83d0-5cecc4a4d79d.webp)

A fim de poupar tempo no deslocamento para a universidade, em quais dias o aluno deve seguir pela ciclovia?', 'C', 1.08432, 0.84339, 0.01494, NULL, 'habilidade'),
  -- Questão 154 · MT · Matemática · Aritmética e conjuntos numéricos · H1
  (2020, 154, 2, NULL, 'MT', 'Matemática', 'Aritmética e conjuntos numéricos', 1, 63324, 'Pesquisadores da Universidade de Tecnologia de Viena, na Áustria, produziram miniaturas de objetos em impressoras 3D de alta precisão. Ao serem ativadas, tais impressoras lançam feixes de laser sobre um tipo de resina, esculpindo o objeto desejado. O produto final da impressão é uma escultura microscópica de três dimensões, como visto na imagem ampliada.

![](/midia/enem/2020/q154/6dd0ecd2-2d2d-4039-88e5-9f2728158724.webp)

A escultura apresentada é uma miniatura de um carro de Fórmula 1, com 100 micrômetros de comprimento. Um micrômetro é a milionésima parte de um metro.

Usando notação científica, qual é a representação do comprimento dessa miniatura, em metro?', 'C', 2.18282, 2.31084, 0.14885, NULL, 'habilidade'),
  -- Questão 155 · MT · Matemática · Sequências e progressões · H2
  (2020, 155, 2, NULL, 'MT', 'Matemática', 'Sequências e progressões', 2, 55387, 'O artista gráfico holandês Maurits Cornelius Escher criou belíssimas obras nas quais as imagens se repetiam, com diferentes tamanhos, induzindo ao raciocínio de repetição infinita das imagens. Inspirado por ele, um artista fez um rascunho de uma obra na qual propunha a ideia de construção de uma sequência de infinitos quadrados, cada vez menores, uns sob os outros, conforme indicado na figura.

![](/midia/enem/2020/q155/616a68ac-c5eb-4ba7-9ee9-d77bf3e76567.webp)

O quadrado _PRST_, com lado de medida 1, é o ponto de partida. O segundo quadrado é construído sob ele tomando-se o ponto médio da base do quadrado anterior e criando-se um novo quadrado, cujo lado corresponde à metade dessa base. Essa sequência de construção se repete recursivamente.

Qual é a medida do lado do centésimo quadrado construído de acordo com esse padrão?', 'B', 2.59667, 1.34028, 0.15449, NULL, 'palavras-chave'),
  -- Questão 156 · MT · Matemática · Leitura de gráficos e tabelas · H26
  (2020, 156, 2, NULL, 'MT', 'Matemática', 'Leitura de gráficos e tabelas', 26, 86803, 'O gerente de uma loja de cosméticos colocou à venda cinco diferentes tipos de perfume, tendo em estoque na loja as mesmas quantidades de cada um deles. O setor de controle de estoque encaminhou ao gerente registros gráficos descrevendo os preços unitários de cada perfume, em real, e a quantidade vendida de cada um deles, em percentual, ocorrida no mês de novembro.

![](/midia/enem/2020/q156/8a18ed35-dc64-41c5-961c-a30d5064606f.webp)

![](/midia/enem/2020/q156/0628f04c-0a96-4da1-877a-93da372b77e9.webp)

Dados a chegada do final de ano e o aumento das vendas, a gerência pretende aumentar a quantidade estocada do perfume do tipo que gerou a maior arrecadação em espécie, em real, no mês de novembro.

Nessas condições, qual o tipo de perfume que deverá ter maior reposição no estoque?', 'D', 2.04724, 1.08171, 0.1794, NULL, 'habilidade'),
  -- Questão 157 · MT · Matemática · Probabilidade · H28
  (2020, 157, 2, NULL, 'MT', 'Matemática', 'Probabilidade', 28, 44322, 'Amigo secreto é uma brincadeira tradicional nas festas de fim de ano. Um grupo de amigos se reúne e cada um deles sorteia o nome da pessoa que irá presentear. No dia da troca de presentes, uma primeira pessoa presenteia seu amigo secreto. Em seguida, o presenteado revela seu amigo secreto e o presenteia. A brincadeira continua até que todos sejam presenteados, mesmo no caso em que o ciclo se fecha. Dez funcionários de uma empresa, entre eles um casal, participarão de um amigo secreto. A primeira pessoa a revelar será definida por sorteio.

Qual é a probabilidade de que a primeira pessoa a revelar o seu amigo secreto e a última presenteada sejam as duas pessoas do casal?', NULL, NULL, NULL, NULL, 'Item desconsiderado pelo INEP no cálculo da nota (Anulado)', 'palavras-chave'),
  -- Questão 158 · MT · Matemática · Aritmética e conjuntos numéricos · H3
  (2020, 158, 2, NULL, 'MT', 'Matemática', 'Aritmética e conjuntos numéricos', 3, 48864, 'Três amigos, André, Bernardo e Carlos, moram em um condomínio fechado de uma cidade. O quadriculado representa a localização das ruas paralelas e perpendiculares, delimitando quadras de mesmo tamanho nesse condomínio, em que nos pontos A, B e C estão localizadas as casas de André, Bernardo e Carlos, respectivamente.

![](/midia/enem/2020/q158/2acb1f87-4c3a-442e-9900-eba934e304ea.webp)

André deseja deslocar-se da sua casa até a casa de Bernardo, sem passar pela casa de Carlos, seguindo ao longo das ruas do condomínio, fazendo sempre deslocamentos para a direita (→) ou para cima (↑), segundo o esquema da figura.

O número de diferentes caminhos que André poderá utilizar para realizar o deslocamento nas condições propostas é', 'C', 1.78193, 3.29884, 0.18914, NULL, 'habilidade'),
  -- Questão 159 · MT · Matemática · Aritmética e conjuntos numéricos · H4
  (2020, 159, 2, NULL, 'MT', 'Matemática', 'Aritmética e conjuntos numéricos', 4, 60666, 'Uma pessoa precisa comprar 15 sacos de cimento para uma reforma em sua casa. Faz pesquisa de preço em cinco depósitos que vendem o cimento de sua preferência e cobram frete para entrega do material, conforme a distância do depósito à sua casa. As informações sobre preço do cimento, valor do frete e distância do depósito até a casa dessa pessoa estão apresentadas no quadro.

![](/midia/enem/2020/q159/e08bbc57-85b1-4682-92b2-26297de393f7.webp)

A pessoa escolherá um desses depósitos para realizar sua compra, considerando os preços do cimento e do frete oferecidos em cada opção.

Se a pessoa decidir pela opção mais econômica, o depósito escolhido para a realização dessa compra será o', 'C', 0.96583, 2.50648, 0.2049, NULL, 'habilidade'),
  -- Questão 160 · MT · Matemática · Razão, proporção e regra de três · H18
  (2020, 160, 2, NULL, 'MT', 'Matemática', 'Razão, proporção e regra de três', 18, 10660, 'Um motociclista planeja realizar uma viagem cujo destino fica a 500 km de sua casa. Sua moto consome 5 litros de gasolina para cada 100 km rodados, e o tanque da moto tem capacidade para 22 litros. Pelo mapa, observou que no trajeto da viagem o último posto disponível para reabastecimento, chamado Estrela, fica a 80 km do seu destino. Ele pretende partir com o tanque da moto cheio e planeja fazer somente duas paradas para reabastecimento, uma na ida e outra na volta, ambas no posto Estrela. No reabastecimento para a viagem de ida, deve considerar também combustível suficiente para se deslocar por 200 km no seu destino.

A quantidade mínima de combustível, em litro, que esse motociclista deve reabastecer no posto Estrela na viagem de ida, que seja suficiente para fazer o segundo reabastecimento, é', 'C', 1.75839, 2.40752, 0.16633, NULL, 'habilidade'),
  -- Questão 161 · MT · Matemática · Geometria plana · H8
  (2020, 161, 2, NULL, 'MT', 'Matemática', 'Geometria plana', 8, 13085, 'Uma loja de materiais de construção vende dois tipos de caixas-d’água: tipo A e tipo B. Ambas têm formato cilíndrico e possuem o mesmo volume, e a altura da caixa-d’água do tipo B é igual a 25% da altura da caixa-d’água do tipo A.

Se R denota o raio da caixa-d’água do tipo A, então o raio da caixa-d’água do tipo B é', 'B', 4.06335, 2.18033, 0.2161, NULL, 'habilidade'),
  -- Questão 162 · MT · Matemática · Geometria plana · H9
  (2020, 162, 2, NULL, 'MT', 'Matemática', 'Geometria plana', 9, 111525, 'A lei municipal para a edificação de casas em lotes de uma cidade determina que sejam obedecidos os seguintes critérios:

*   afastamento mínimo de 4 m da rua;
*   afastamento mínimo de 1 m da divisa com outro lote;
*   área total construída da casa entre 40% e 50% da área total do lote.

Um construtor submeteu para aprovação na prefeitura dessa cidade uma planta com propostas para a construção de casas em seus 5 lotes. Cada lote tem área medindo 200 m2.

A imagem apresenta um esquema, sem escala, no qual estão representados os lotes, as ruas e os afastamentos considerados nos projetos entre as casas e as divisas dos lotes. As medidas indicadas no esquema estão expressas em metro.

![](/midia/enem/2020/q162/cd18aaa1-8c39-4431-a9ff-aa7dec5e5b4e.webp)

A prefeitura aprovará apenas a planta da casa', 'E', 2.14544, 1.73587, 0.22609, NULL, 'habilidade'),
  -- Questão 163 · MT · Matemática · Análise combinatória · H2
  (2020, 163, 2, NULL, 'MT', 'Matemática', 'Análise combinatória', 2, 30462, 'Nos livros _Harry Potter_, um anagrama do nome do personagem “TOM MARVOLO RIDDLE” gerou a frase “I AM LORD VOLDEMORT”.

Suponha que Harry quisesse formar todos os anagramas da frase “I AM POTTER”, de tal forma que as vogais e consoantes aparecessem sempre intercaladas, e sem considerar o espaçamento entre as letras.

Nessas condições, o número de anagramas formados é dado por', 'E', 1.57033, 2.17738, 0.11432, NULL, 'palavras-chave'),
  -- Questão 164 · MT · Matemática · Funções · H20
  (2020, 164, 2, NULL, 'MT', 'Matemática', 'Funções', 20, 88028, 'A exposição a barulhos excessivos, como os que percebemos em geral em trânsitos intensos, casas noturnas e espetáculos musicais, podem provocar insônia, estresse, infarto, perda de audição, entre outras enfermidades. De acordo com a Organização Mundial da Saúde, todo e qualquer som que ultrapasse os 55 decibéis (unidade de intensidade do som) já pode ser considerado nocivo para a saúde. O gráfico foi elaborado a partir da medição do ruído produzido, durante um dia, em um canteiro de obras.

![](/midia/enem/2020/q164/6d3ec2de-3c7f-4bf7-882e-2daf9d2afee7.webp)

Nesse dia, durante quantas horas o ruído esteve acima de 55 decibéis?', 'E', 2.31216, 0.44069, 0.18915, NULL, 'habilidade'),
  -- Questão 165 · MT · Matemática · Estatística · H30
  (2020, 165, 2, NULL, 'MT', 'Matemática', 'Estatística', 30, 83753, 'O técnico de um time de basquete pretende aumentar a estatura média de sua equipe de 1,93 m para, no mínimo, 1,99 m. Para tanto, dentre os 15 jogadores que fazem parte de sua equipe, irá substituir os quatro mais baixos, de estaturas: 1,78 m, 1,82 m, 1,84 m e 1,86 m. Para isso, o técnico contratou um novo jogador de 2,02 m. Os outros três jogadores que ele ainda precisa contratar devem satisfazer à sua necessidade de aumentar a média das estaturas da equipe. Ele fixará a média das estaturas para os três jogadores que ainda precisa contratar dentro do critério inicialmente estabelecido.

Qual deverá ser a média mínima das estaturas, em metro, que ele deverá fixar para o grupo de três novos jogadores que ainda irá contratar?', 'D', 2.5968, 2.82961, 0.09691, NULL, 'habilidade'),
  -- Questão 166 · MT · Matemática · Razão, proporção e regra de três · H15
  (2020, 166, 2, NULL, 'MT', 'Matemática', 'Razão, proporção e regra de três', 15, 111530, 'O consumo de espumantes no Brasil tem aumentado nos últimos anos. Uma das etapas do seu processo de produção consiste no envasamento da bebida em garrafas semelhantes às da imagem. Nesse processo, a vazão do líquido no interior da garrafa é constante e cessa quando atinge o nível de envasamento.

![](/midia/enem/2020/q166/1a4fc8c3-fe70-4f86-a2ea-6c1259c52930.webp)

Qual esboço de gráfico melhor representa a variação da altura do líquido em função do tempo, na garrafa indicada na imagem?', 'B', 2.59012, 2.03367, 0.18389, NULL, 'habilidade'),
  -- Questão 167 · MT · Matemática · Porcentagem e matemática financeira · H5
  (2020, 167, 2, NULL, 'MT', 'Matemática', 'Porcentagem e matemática financeira', 5, 83638, 'O quadro representa os gastos mensais, em real, de uma família com internet, mensalidade escolar e mesada do filho.

![](/midia/enem/2020/q167/b97cd861-19d3-4103-8332-c96d5cdc6bf0.webp)

No início do ano, a internet e a mensalidade escolar tiveram acréscimos, respectivamente, de 20% e 10%. Necessitando manter o valor da despesa mensal total com os itens citados, a família reduzirá a mesada do filho.

Qual será a porcentagem da redução da mesada?', 'B', 2.00634, 1.15438, 0.14059, NULL, 'palavras-chave'),
  -- Questão 168 · MT · Matemática · Geometria espacial · H14
  (2020, 168, 2, NULL, 'MT', 'Matemática', 'Geometria espacial', 14, 41676, 'Num recipiente com a forma de paralelepípedo reto-retângulo, colocou-se água até a altura de 8 cm e um objeto, que ficou flutuando na superfície da água.

Para retirar o objeto de dentro do recipiente, a altura da coluna de água deve ser de, pelo menos, 15 cm. Para a coluna de água chegar até essa altura, é necessário colocar dentro do recipiente bolinhas de volume igual a 6 cm³ cada, que ficarão totalmente submersas.

![Recipiente em forma de paralelepípedo com base de 4 cm por 3 cm e altura de 17 cm, com água até a altura de 8 cm e um objeto flutuando na superfície.](/midia/enem/2020/q168/q168-recipiente.webp)

O número mínimo de bolinhas necessárias para que se possa retirar o objeto que flutua na água, seguindo as instruções dadas, é de', 'A', 3.19891, 1.60834, 0.17181, NULL, 'palavras-chave'),
  -- Questão 169 · MT · Matemática · Aritmética e conjuntos numéricos · H3
  (2020, 169, 2, NULL, 'MT', 'Matemática', 'Aritmética e conjuntos numéricos', 3, 15897, 'Um grupo sanguíneo, ou tipo sanguíneo, baseia-se na presença ou ausência de dois antígenos, A e B, na superfície das células vermelhas do sangue. Como dois antígenos estão envolvidos, os quatro tipos sanguíneos distintos são:

*   Tipo A: apenas o antígeno A está presente;
*   Tipo B: apenas o antígeno B está presente;
*   Tipo AB: ambos os antígenos estão presentes;
*   Tipo O: nenhum dos antígenos está presente.

Disponível em: http://saude.hsw.uol.com.br. Acesso em: 15 abr. 2012 (adaptado).

Foram coletadas amostras de sangue de 200 pessoas e, após análise laboratorial, foi identificado que em 100 amostras está presente o antígeno A, em 110 amostras há presença do antígeno B e em 20 amostras nenhum dos antígenos está presente.

Dessas pessoas que foram submetidas à coleta de sangue, o número das que possuem o tipo sanguíneo A é igual a', 'C', 1.89497, 1.65188, 0.27993, NULL, 'habilidade'),
  -- Questão 170 · MT · Matemática · Funções · H23
  (2020, 170, 2, NULL, 'MT', 'Matemática', 'Funções', 23, 111719, 'Antônio, Joaquim e José são sócios de uma empresa cujo capital é dividido, entre os três, em partes proporcionais a: 4, 6 e 6, respectivamente. Com a intenção de igualar a participação dos três sócios no capital da empresa, Antônio pretende adquirir uma fração do capital de cada um dos outros dois sócios.

A fração do capital de cada sócio que Antônio deverá adquirir é', 'C', 1.22121, 2.10949, 0.09007, NULL, 'habilidade'),
  -- Questão 171 · MT · Matemática · Geometria plana · H9
  (2020, 171, 2, NULL, 'MT', 'Matemática', 'Geometria plana', 9, 24338, 'Azulejo designa peça de cerâmica vitrificada e/ou esmaltada usada, sobretudo, no revestimento de paredes. A origem das técnicas de fabricação de azulejos é oriental, mas sua expansão pela Europa traz consigo uma diversificação de estilos, padrões e usos, que podem ser decorativos, utilitários e arquitetônicos.

Disponível em: www.itaucultural.org.br. Acesso em: 31 jul. 2012.

Azulejos no formato de octógonos regulares serão utilizados para cobrir um painel retangular conforme ilustrado na figura.

![](/midia/enem/2020/q171/ef4071b9-7821-4c7b-a055-4983fdcd1b87.webp)

Entre os octógonos e na borda lateral dessa área, será necessária a colocação de 15 azulejos de outros formatos para preencher os 15 espaços em branco do painel. Uma loja oferece azulejos nos seguintes formatos:

1 — Triângulo retângulo isósceles;

2 — Triângulo equilátero;

3 — Quadrado.

Os azulejos necessários para o devido preenchimento das áreas em branco desse painel são os de formato', 'D', 1.33979, 1.93473, 0.18699, NULL, 'habilidade'),
  -- Questão 172 · MT · Matemática · Geometria plana · H14
  (2020, 172, 2, NULL, 'MT', 'Matemática', 'Geometria plana', 14, 111566, 'No período de fim de ano, o síndico de um condomínio resolveu colocar, em um poste, uma iluminação natalina em formato de cone, lembrando uma árvore de Natal, conforme as figuras 1 e 2.

![](/midia/enem/2020/q172/fa2897a7-4d80-4b91-ae62-16dc43487acf.webp)

A árvore deverá ser feita colocando-se mangueiras de iluminação, consideradas segmentos de reta de mesmo comprimento, a partir de um ponto situado a 3 m de altura no poste até um ponto de uma circunferência de fixação, no chão, de tal forma que esta fique dividida em 20 arcos iguais. O poste está fixado no ponto C (centro da circunferência) perpendicularmente ao plano do chão.

Para economizar, ele utilizará mangueiras de iluminação aproveitadas de anos anteriores, que juntas totalizaram pouco mais de 100 m de comprimento, dos quais ele decide usar exatamente 100 m e deixar o restante como reserva.

Para que ele atinja seu objetivo, o raio, em metro, da circunferência deverá ser de', 'A', 2.73154, 1.76976, 0.1412, NULL, 'palavras-chave'),
  -- Questão 173 · MT · Matemática · Grandezas, medidas e escalas · H14
  (2020, 173, 2, NULL, 'MT', 'Matemática', 'Grandezas, medidas e escalas', 14, 63901, 'Pergolado é o nome que se dá a um tipo de cobertura projetada por arquitetos, comumente em praças e jardins, para criar um ambiente para pessoas ou plantas, no qual há uma quebra da quantidade de luz, dependendo da posição do sol. É feito como um estrado de vigas iguais, postas paralelas e perfeitamente em fila, como ilustra a figura.

![](/midia/enem/2020/q173/b1116282-c341-4b8e-a3a4-9b589e302201.webp)

Um arquiteto projeta um pergolado com vãos de 30 cm de distância entre suas vigas, de modo que, no solstício de verão, a trajetória do sol durante o dia seja realizada num plano perpendicular à direção das vigas, e que o sol da tarde, no momento em que seus raios fizerem 30° com a posição a pino, gere a metade da luz que passa no pergolado ao meio-dia.

Para atender à proposta do projeto elaborado pelo arquiteto, as vigas do pergolado devem ser construídas de maneira que a altura, em centímetro, seja a mais próxima possível de', 'C', 2.42448, 3.0197, 0.15362, NULL, 'habilidade'),
  -- Questão 174 · MT · Matemática · Grandezas, medidas e escalas · H13
  (2020, 174, 2, NULL, 'MT', 'Matemática', 'Grandezas, medidas e escalas', 13, 85945, 'O fenômeno das manifestações populares de massa traz à discussão como estimar o número de pessoas presentes nesse tipo de evento. Uma metodologia usada é: no momento do ápice do evento, é feita uma foto aérea da via pública principal na área ocupada, bem como das vias afluentes que apresentem aglomerações de pessoas que acessam a via principal. A foto é sobreposta por um mapa virtual das vias, ambos na mesma escala, fazendo-se um esboço geométrico da situação. Em seguida, subdividese o espaço total em trechos, quantificando a densidade, da seguinte forma:

• 4 pessoas por metro quadrado, se elas estiverem andando em uma mesma direção;

• 5 pessoas por metro quadrado, se elas estiverem se movimentando sem deixar o local;

• 6 pessoas por metro quadrado, se elas estiverem paradas.

É feito, então, o cálculo do total de pessoas, considerando os diversos trechos, e desconta-se daí 1.000 pessoas para cada carro de som fotografado.

Com essa metodologia, procederam-se aos cálculos para estimar o número de participantes na manifestação cujo esboço geométrico é dado na figura. Há três trechos na via principal: MN, NO e OP, e um trecho numa via afluente da principal: _QR_.

![](/midia/enem/2020/q174/ad3422ff-1395-4c86-aca8-7645f4f66caa.webp)

**Obs.:** a figura não está em escala (considere as medidas dadas).

Segundo a metodologia descrita, o número estimado de pessoas presentes a essa manifestação foi igual a', 'B', 1.53928, 1.60311, 0.19657, NULL, 'habilidade'),
  -- Questão 175 · MT · Matemática · Funções · H20
  (2020, 175, 2, NULL, 'MT', 'Matemática', 'Funções', 20, 49630, 'Um administrador resolve estudar o lucro de sua empresa e, para isso, traça o gráfico da receita e do custo de produção de seus itens, em real, em função da quantidade de itens produzidos.

![](/midia/enem/2020/q175/33aa811b-1dc7-4083-a8c0-2aeeb9fd52d6.webp)

O lucro é determinado pela diferença: Receita – Custo.

O gráfico que representa o lucro dessa empresa, em função da quantidade de itens produzidos, é', 'A', 2.75865, 1.15201, 0.15163, NULL, 'habilidade'),
  -- Questão 176 · MT · Matemática · Geometria espacial · H7
  (2020, 176, 2, NULL, 'MT', 'Matemática', 'Geometria espacial', 7, 30344, 'Em um jogo desenvolvido para uso no computador, objetos tridimensionais vão descendo do alto da tela até alcançarem o plano da base. O usuário pode mover ou girar cada objeto durante sua descida para posicioná-lo convenientemente no plano horizontal. Um desses objetos é formado pela justaposição de quatro cubos idênticos, formando assim um sólido rígido, como ilustrado na figura

![](/midia/enem/2020/q176/a2a0721b-5aab-4802-a096-4da3fd68828b.webp)

Para facilitar a movimentação do objeto pelo usuário, o programa projeta ortogonalmente esse sólido em três planos quadriculados perpendiculares entre si, durante sua descida.

A figura que apresenta uma possível posição desse sólido, com suas respectivas projeções ortogonais sobre os três planos citados, durante sua descida é', 'E', 1.2009, 0.84968, 0.16359, NULL, 'palavras-chave'),
  -- Questão 177 · MT · Matemática · Geometria plana · H6
  (2020, 177, 2, NULL, 'MT', 'Matemática', 'Geometria plana', 6, 111491, 'A Figura 1 apresenta uma casa e a planta do seu telhado, em que as setas indicam o sentido do escoamento da água de chuva. Um pedreiro precisa fazer a planta do escoamento da água de chuva de um telhado que tem três caídas de água, como apresentado na Figura 2.

![](/midia/enem/2020/q177/08467fa4-373b-4fdf-911d-7354e2aab602.webp)

A figura que representa a planta do telhado da Figura 2 com o escoamento da água de chuva que o pedreiro precisa fazer é', 'B', 1.25662, -0.40358, 0.20406, NULL, 'habilidade'),
  -- Questão 178 · MT · Matemática · Probabilidade · H29
  (2020, 178, 2, NULL, 'MT', 'Matemática', 'Probabilidade', 29, 85053, 'Suponha que uma equipe de corrida de automóveis disponha de cinco tipos de pneu (I, II, III, IV, V), em que o fator de eficiência climática EC (índice que fornece o comportamento do pneu em uso, dependendo do clima) é apresentado:

*   EC do pneu I: com chuva 6, sem chuva 3;
*   EC do pneu II: com chuva 7, sem chuva –4;
*   EC do pneu III: com chuva –2, sem chuva 10;
*   EC do pneu IV: com chuva 2, sem chuva 8;
*   EC do pneu V: com chuva –6, sem chuva 7.

O coeficiente de rendimento climático (CRC) de um pneu é calculado como a soma dos produtos dos fatores de EC, com ou sem chuva, pelas correspondentes probabilidades de se ter tais condições climáticas: ele é utilizado para determinar qual pneu deve ser selecionado para uma dada corrida, escolhendo-se o pneu que apresentar o maior CRC naquele dia. No dia de certa corrida, a probabilidade de chover era de 70% e o chefe da equipe calculou o CRC de cada um dos cinco tipos de pneu.

O pneu escolhido foi', 'A', 0.93375, 1.1092, 0.07392, NULL, 'palavras-chave'),
  -- Questão 179 · MT · Matemática · Razão, proporção e regra de três · H16
  (2020, 179, 2, NULL, 'MT', 'Matemática', 'Razão, proporção e regra de três', 16, 43031, 'Um pé de eucalipto em idade adequada para o corte rende, em média, 20 mil folhas de papel A4. A densidade superficial do papel A4, medida pela razão da massa de uma folha desse papel por sua área, é de 75 gramas por metro quadrado, e a área de uma folha de A4 é 0,062 metro quadrado.

Disponível em: http://revistagalileu.globo.com. Acesso em: 28 fev. 2013 (adaptado).

Nessas condições, quantos quilogramas de papel rende, em média, um pé de eucalipto?', 'E', 2.99305, 1.84654, 0.06394, NULL, 'habilidade'),
  -- Questão 180 · MT · Matemática · Estatística · H27
  (2020, 180, 2, NULL, 'MT', 'Matemática', 'Estatística', 27, 62498, 'Com o objetivo de contratar uma empresa responsável pelo serviço de atendimento ao público, os executivos de uma agência bancária realizaram uma pesquisa de satisfação envolvendo cinco empresas especializadas nesse segmento. Os procedimentos analisados (com pesos que medem sua importância para a agência) e as respectivas notas que cada empresa recebeu estão organizados no quadro.

![](/midia/enem/2020/q180/8948b408-24e2-478b-85df-5607625e26e8.webp)

A agência bancária contratará a empresa com a maior média ponderada das notas obtidas nos procedimentos analisados.

Após a análise dos resultados da pesquisa de satisfação, os executivos da agência bancária contrataram a empresa', 'C', 3.02476, 1.33416, 0.11462, NULL, 'habilidade')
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
  (2020, 1, 'espanhol', 'A', 'Contrapor a individualidade de um sujeito a uma estrutura social marcada pela decepção na atuação política.'),
  (2020, 1, 'espanhol', 'B', 'Demonstrar que o problema sofrido pelo indivíduo atinge toda a comunidade.'),
  (2020, 1, 'espanhol', 'C', 'Relativizar a importância que se dá ao sofrimento individual em uma estrutura social baseada na exploração.'),
  (2020, 1, 'espanhol', 'D', 'Descrever a vida de um sujeito que nunca resolve suas inquietações e, por isso, mantém-se silencioso.'),
  (2020, 1, 'espanhol', 'E', 'Usar um apelido jocoso para designar a atuação de um indivíduo em seu próprio bairro.'),
  (2020, 2, 'espanhol', 'A', 'O compromisso político afasta o artista da criação.'),
  (2020, 2, 'espanhol', 'B', 'Os costumes sociais governam a linguagem e as atitudes das pessoas.'),
  (2020, 2, 'espanhol', 'C', 'O compromisso ideológico de alguns intelectuais está refletido em suas obras.'),
  (2020, 2, 'espanhol', 'D', 'A complexidade relacionada ao conceito de liberdade impede o compromisso.'),
  (2020, 2, 'espanhol', 'E', 'Os intelectuais latino-americanos têm um posiciona - mento acrítico perante o poder.'),
  (2020, 3, 'espanhol', 'A', 'Cômico como fuga da sociedade diante de situações violentas.'),
  (2020, 3, 'espanhol', 'B', 'Estado de apatia da sociedade perante a violência rotineira do mundo atual.'),
  (2020, 3, 'espanhol', 'C', 'Empecilho para o espectador vivenciar a violência bruta na realidade e na ficção.'),
  (2020, 3, 'espanhol', 'D', 'Sotaque reforçado dos personagens a fim de marca.r o espaço do cinema argentino.'),
  (2020, 3, 'espanhol', 'E', 'Autorreconhecimento diante dos diversos tipos de comportamento humano frente à violência.'),
  (2020, 4, 'espanhol', 'A', 'Rejeição da língua utilizada por seus antepassados.'),
  (2020, 4, 'espanhol', 'B', 'Desejo de pertencimento ao espaço estadunidense.'),
  (2020, 4, 'espanhol', 'C', 'Certeza de manutenção de suas tradições.'),
  (2020, 4, 'espanhol', 'D', 'Reivindicação de um mundo unificado.'),
  (2020, 4, 'espanhol', 'E', 'Sentimento de conflito de identidades.'),
  (2020, 5, 'espanhol', 'A', 'Determinação para conduzir discussões pessoais.'),
  (2020, 5, 'espanhol', 'B', 'Insensibilidade para lidar com temas do passado.'),
  (2020, 5, 'espanhol', 'C', 'Discrição para administrar questões financeiras.'),
  (2020, 5, 'espanhol', 'D', 'Disposição para resolver problemas familiares.'),
  (2020, 5, 'espanhol', 'E', 'Cuidado para tratar de assuntos íntimos.'),
  (2020, 6, NULL, 'A', 'Emotiva, porque o poeta expõe os sentimentos de angústia que o levaram à criação poética.'),
  (2020, 6, NULL, 'B', 'Referencial, porque o texto informa sobre a origem do nome empregado em um famoso poema de Bandeira.'),
  (2020, 6, NULL, 'C', 'Metalinguística, porque o poeta tece comentários sobre a gênese e o processo de escrita de um de seus poemas.'),
  (2020, 6, NULL, 'D', 'Poética, porque o texto aborda os elementos estéticos de um dos poemas mais conhecidos de Bandeira.'),
  (2020, 6, NULL, 'E', 'Apelativa, porque o poeta tenta convencer os leitores sobre sua dificuldade de compor um poema.'),
  (2020, 7, NULL, 'A', 'Uso de uma marcação temporal.'),
  (2020, 7, NULL, 'B', 'Imprecisão do referente de pessoa.'),
  (2020, 7, NULL, 'C', 'Organização interrogativa da frase.'),
  (2020, 7, NULL, 'D', 'Utilização de um verbo de ação.'),
  (2020, 7, NULL, 'E', 'Apagamento de uma preposição.'),
  (2020, 8, NULL, 'A', 'Imprimir ritmo e visibilidade à expressão poética.'),
  (2020, 8, NULL, 'B', 'Redefinir o espaço de circulação da poesia urbana.'),
  (2020, 8, NULL, 'C', 'Estimular produções autorais de usuários de Libras.'),
  (2020, 8, NULL, 'D', 'Traduzir expressões verbais para a língua de sinais.'),
  (2020, 8, NULL, 'E', 'Proporcionar performances estéticas de pessoas surdas.'),
  (2020, 9, NULL, 'A', 'Registros do inventário do português brasileiro.'),
  (2020, 9, NULL, 'B', 'Justificativas da variedade linguística do país.'),
  (2020, 9, NULL, 'C', 'Influências da fala do nordestino no uso da língua.'),
  (2020, 9, NULL, 'D', 'Explorações do falar de um grupo social específico.'),
  (2020, 9, NULL, 'E', 'Representações da mudança linguística do português.'),
  (2020, 10, NULL, 'A', 'Imprimir um tom irônico à reportagem.'),
  (2020, 10, NULL, 'B', 'Incorporar citações de especialistas à reportagem.'),
  (2020, 10, NULL, 'C', 'Atribuir maior valor aos metais, objeto da reportagem.'),
  (2020, 10, NULL, 'D', 'Esclarecer termos científicos empregados na reportagem.'),
  (2020, 10, NULL, 'E', 'Marcar a apropriação de termos de outra ciência pela reportagem.'),
  (2020, 11, NULL, 'A', 'Relação entre a natureza opressiva e o desejo de libertação da personagem.'),
  (2020, 11, NULL, 'B', 'Confluência entre o estado emocional da personagem e a configuração da paisagem.'),
  (2020, 11, NULL, 'C', 'Prevalência do mundo natural em relação à fragilidade humana.'),
  (2020, 11, NULL, 'D', 'Depreciação do sentido da vida diante da consciência da morte iminente.'),
  (2020, 11, NULL, 'E', 'Instabilidade psicológica da personagem face à realidade hostil.'),
  (2020, 12, NULL, 'A', 'Diálogo que a letra da canção estabelece com diferentes tradições da cultura nacional.'),
  (2020, 12, NULL, 'B', 'Singularidade com que o compositor converte referências eruditas em populares.'),
  (2020, 12, NULL, 'C', 'Caráter inovador com que o compositor concebe o processo de criação artística.'),
  (2020, 12, NULL, 'D', 'Relativização que a letra da canção promove na concepção tradicional de originalidade.'),
  (2020, 12, NULL, 'E', 'O resgate que a letra da canção promove de obras pouco conhecidas pelo público no país.'),
  (2020, 13, NULL, 'A', 'Organização de eventos de competições esportivas.'),
  (2020, 13, NULL, 'B', 'Agendamento de viagens para eventos de esporte amador.'),
  (2020, 13, NULL, 'C', 'Mapeamento dos interesses dos praticantes acerca dos esportes.'),
  (2020, 13, NULL, 'D', 'Identificação da escassez de espaços para a vivência dos esportes.'),
  (2020, 13, NULL, 'E', 'Formação de grupos em comunidades virtuais para a prática esportiva.'),
  (2020, 14, NULL, 'A', 'Recusa a crenças, convicções, valores morais, estéticos e políticos na história moderna.'),
  (2020, 14, NULL, 'B', 'Frutífero arsenal de materiais e formas que se relacionam com os objetos construídos.'),
  (2020, 14, NULL, 'C', 'Economia e problemas financeiros gerados pela recessão que tiveram grande impacto no mercado.'),
  (2020, 14, NULL, 'D', 'Influência desse grupo junto aos estilos pós-modernos que surgiram nos anos 1990.'),
  (2020, 14, NULL, 'E', 'Interesse em produtos indesejáveis que revela uma consciência sustentável no mercado.'),
  (2020, 15, NULL, 'A', 'Apresenta proximidades com o tênis, no que tange às relações de gênero entre homens e mulheres.'),
  (2020, 15, NULL, 'B', 'Se caracteriza por uma identidade masculina no Brasil, conferindo maior remuneração aos jogadores.'),
  (2020, 15, NULL, 'C', 'Traz remunerações, aos jogadores e jogadoras, proporcionais aos seus esforços no treinamento esportivo.'),
  (2020, 15, NULL, 'D', 'Resulta em melhor eficiência para as mulheres e, consequentemente, em remuneração mais alta às jogadoras.'),
  (2020, 15, NULL, 'E', 'Possui jogadores e jogadoras com a mesma visibilidade, apesar de haver expoentes feministas de destaque, como Marta.'),
  (2020, 16, NULL, 'A', 'Sequência da atribuição de responsabilidades e de poder decisório a terceiros.'),
  (2020, 16, NULL, 'B', 'Solicitação em nome dos prejuízos e compromissos para entrega da obra.'),
  (2020, 16, NULL, 'C', 'Intimidação pela discreta presença de um agente de segurança na cena.'),
  (2020, 16, NULL, 'D', 'Promessa de imediato atendimento da carência sexual dos operários.'),
  (2020, 16, NULL, 'E', 'Apelo pela identificação com a empresa extensiva ao amor patriótico.'),
  (2020, 17, NULL, 'A', 'Constrói a ideia de que a mudança individual de hábitos promove a saúde.'),
  (2020, 17, NULL, 'B', 'Considera a homogeneidade da escolha de hábitos saudáveis pelos indivíduos.'),
  (2020, 17, NULL, 'C', 'Reforça a necessidade de solucionar os problemas de saúde da sociedade com a prática de exercícios.'),
  (2020, 17, NULL, 'D', 'Problematiza a organização social e seu impacto na mudança de hábitos dos indivíduos.'),
  (2020, 17, NULL, 'E', 'Reproduz a noção de que a melhoria da aptidão física pela prática de exercícios promove a saúde.'),
  (2020, 18, NULL, 'A', 'Desvela sentimentos de vazio e angústia sob a aparente austeridade.'),
  (2020, 18, NULL, 'B', 'Expressa desilusão ante a possibilidade de superação do sofrimento.'),
  (2020, 18, NULL, 'C', 'Contrapõe a fragilidade emocional ao uso desmedido da força física.'),
  (2020, 18, NULL, 'D', 'Associa a incomunicabilidade emocional às determinações culturais.'),
  (2020, 18, NULL, 'E', 'Privilegia imagens relacionadas à exposição do dinamismo urbano.'),
  (2020, 19, NULL, 'A', 'Permite que a narrativa seja objetiva e repleta de sentidos denotativos.'),
  (2020, 19, NULL, 'B', 'Mostra que o cordel explora termos próprios da esfera do direito.'),
  (2020, 19, NULL, 'C', 'Demonstra que o jogo de linguagem proposto atenua a gravidade do delito.'),
  (2020, 19, NULL, 'D', 'Exemplifica como o texto em forma de cordel compromete a solicitação pretendida.'),
  (2020, 19, NULL, 'E', 'Esclarece que os termos “crime” e “processo de contravenção” são sinônimos.'),
  (2020, 20, NULL, 'A', 'Livros por ele indicados.'),
  (2020, 20, NULL, 'B', 'Suas habilidades em língua inglesa.'),
  (2020, 20, NULL, 'C', 'Experiências por ele compartilhadas.'),
  (2020, 20, NULL, 'D', 'Padrões de linguagem por ele utilizados.'),
  (2020, 20, NULL, 'E', 'Preços acessíveis de seus treinamentos.'),
  (2020, 21, NULL, 'A', 'Valorização do teatro, música, artesanato, literatura, dança, personagens históricos e artistas populares, compondo um tecido diversificado e enriquecedor da cultura popular como patrimônio regional e nacional.'),
  (2020, 21, NULL, 'B', 'Identificação dos lugares pernambucanos, manifestações culturais, como o bumba meu boi, as cirandas, os bonecos mamulengos e heróis locais, fazendo com que essa canção se apresente como uma referência à cultura popular nordestina.'),
  (2020, 21, NULL, 'C', 'Exaltação das raízes populares, como a poesia, a literatura de cordel e o frevo, misturadas ao erudito, como a Orquestra Armorial, compondo um rico tecido cultural, que transforma o popular em erudito.'),
  (2020, 21, NULL, 'D', 'Caracterização das festas populares como identidade cultural localizada e como representantes de uma cultura que reflete valores históricos e sociais próprios da população local.'),
  (2020, 21, NULL, 'E', 'Apresentação do Pastoril do Faceta, do maracatu, do bumba meu boi e dos autos como representação da musicalidade e do teatro popular religioso, bastante comum ao folclore brasileiro.'),
  (2020, 22, NULL, 'A', 'Promover ações de conscientização para reduzir a violência de gênero em eventos esportivos.'),
  (2020, 22, NULL, 'B', 'Estimular o compartilhamento de políticas públicas sobre a igualdade de gênero no esporte.'),
  (2020, 22, NULL, 'C', 'Divulgar para a população as novas regras complementares para as torcidas de futebol.'),
  (2020, 22, NULL, 'D', 'Informar ao público masculino as consequências de condutas ofensivas.'),
  (2020, 22, NULL, 'E', 'Regulamentar normas de boa convivência nos estádios.'),
  (2020, 23, NULL, 'A', 'Expressam a futilidade do discurso de poder e de distinção do narrador.'),
  (2020, 23, NULL, 'B', 'Disfarçam a falta de densidade das angústias existenciais narradas.'),
  (2020, 23, NULL, 'C', 'Ironizam a valorização da cultura norte-americana pelos brasileiros.'),
  (2020, 23, NULL, 'D', 'Explicitam a ganância financeira do capitalismo contemporâneo.'),
  (2020, 23, NULL, 'E', 'Criticam os estereótipos sociais das visões de mundo elitistas.'),
  (2020, 24, NULL, 'A', 'Conclusão de uma ação.'),
  (2020, 24, NULL, 'B', 'Realização de um evento.'),
  (2020, 24, NULL, 'C', 'Repetição de uma prática.'),
  (2020, 24, NULL, 'D', 'Continuidade de um processo.'),
  (2020, 24, NULL, 'E', 'Transferência de responsabilidade.'),
  (2020, 25, NULL, 'A', 'Não é a realidade, mas uma representação dela.'),
  (2020, 25, NULL, 'B', 'Fundamenta-se na repetição, construindo variações.'),
  (2020, 25, NULL, 'C', 'Não se define, pois depende da interpretação do fruidor.'),
  (2020, 25, NULL, 'D', 'Resiste ao tempo, beneficiada por múltiplas formas de registro.'),
  (2020, 25, NULL, 'E', 'Redesenha a verdade, aproximando-se das definições lexicais.'),
  (2020, 26, NULL, 'A', 'Promover a manipulação eficiente de conhecimentos e informações de difícil compreensão no mundo físico.'),
  (2020, 26, NULL, 'B', 'Conduzir escolhas profissionais da área de ciência da computação, oferecendo um leque de opções de atuação.'),
  (2020, 26, NULL, 'C', 'Transferir conhecimento da inteligência artificial para as áreas tradicionais, como as das ciências exatas e naturais.'),
  (2020, 26, NULL, 'D', 'Levar o ser humano a experimentar mentalmente outras realidades, para as quais é transportado sem sair de seu próprio lugar.'),
  (2020, 26, NULL, 'E', 'Delimitar tecnologias exclusivas de jogos virtuais, a fim de oferecer maior emoção ao jogador por meio de outras realidades.'),
  (2020, 27, NULL, 'A', 'Descritivo e argumentativo, pois o enunciador detalha cada lugar por onde passa, argumentando contra a violência urbana.'),
  (2020, 27, NULL, 'B', 'Dissertativo e argumentativo, pois o enunciador apresenta seu ponto de vista sobre as notícias relativas à cidade.'),
  (2020, 27, NULL, 'C', 'Expositivo e injuntivo, pois o enunciador fala de seus estados físicos e psicológicos e interage com a mulher amada.'),
  (2020, 27, NULL, 'D', 'Narrativo e descritivo, pois o enunciador conta sobre suas andanças pelas ruas da cidade ao mesmo tempo que a descreve.'),
  (2020, 27, NULL, 'E', 'Narrativo e injuntivo, pois o enunciador ensina o interlocutor como andar pelas ruas da cidade contanto sobre sua própria experiência.'),
  (2020, 28, NULL, 'A', 'Influência permanente da cultura eurocêntrica nas produções musicais brasileiras'),
  (2020, 28, NULL, 'B', 'Homenagem aos referenciais estéticos que deram origem às produções da música popular'),
  (2020, 28, NULL, 'C', 'Necessidade de divulgar a música de concerto nos meios populares nas periferias das grandes cidades'),
  (2020, 28, NULL, 'D', 'Utilização desintencional de uma música excessivamente distante da realidade cultural dos jovens brasileiros'),
  (2020, 28, NULL, 'E', 'Inter-relação de elementos culturais vindos de realidades distintas na construção de uma nova proposta musical", dizia a questão.'),
  (2020, 29, NULL, 'A', 'Ironizar as relações familiares modernas.'),
  (2020, 29, NULL, 'B', 'Reforçar o humor da situação representada.'),
  (2020, 29, NULL, 'C', 'Expressar perplexidade em relação ao parente.'),
  (2020, 29, NULL, 'D', 'Atribuir à criança a causa da dúvida existencial.'),
  (2020, 29, NULL, 'E', 'Questionar os lugares predeterminados da família'),
  (2020, 30, NULL, 'A', 'Silêncio imposto às mulheres, que não podem denunciar o assédio sofrido.'),
  (2020, 30, NULL, 'B', 'Metáfora de que as mulheres precisam defender-se do assédio masculino.'),
  (2020, 30, NULL, 'C', 'Constrangimento pelo qual passam as mulheres e sua tentativa de esconderem-se.'),
  (2020, 30, NULL, 'D', 'Necessidade que as mulheres têm de passarem despercebidas para evitar o assédio.'),
  (2020, 30, NULL, 'E', 'Incapacidade de as mulheres protegerem-se da agressão verbal dos assediadores.'),
  (2020, 31, NULL, 'A', 'Conto, pois exibe a história de vida de Joanie Simpson.'),
  (2020, 31, NULL, 'B', 'Depoimento, pois expõe o sofrimento da dona do animal.'),
  (2020, 31, NULL, 'C', 'Reportagem, pois discute cientificamente a cardiomiopatia.'),
  (2020, 31, NULL, 'D', 'Relato, pois narra um fato estressante vivido pela paciente.'),
  (2020, 31, NULL, 'E', 'Notícia, pois divulga fatos sobre a síndrome do coração partido.'),
  (2020, 32, NULL, 'A', 'Criticar a natureza forte do filho.'),
  (2020, 32, NULL, 'B', 'Justificar o gênio difícil de Chiquito.'),
  (2020, 32, NULL, 'C', 'Legitimar o direito do filho à herança.'),
  (2020, 32, NULL, 'D', 'Conter o ânimo violento de Chico Lourenço.'),
  (2020, 32, NULL, 'E', 'Condenar a agressividade do marido contra o filho.'),
  (2020, 33, NULL, 'A', 'Disseminação da arte poética em um veículo não convencional.'),
  (2020, 33, NULL, 'B', 'Manutenção da expectativa das pessoas ao andarem pelas ruas.'),
  (2020, 33, NULL, 'C', 'Necessidade de exposição de poemas pequenos em diferentes suportes.'),
  (2020, 33, NULL, 'D', 'Característica corriqueira do suporte lambe-lambe, muito comum nas ruas.'),
  (2020, 33, NULL, 'E', 'Exposição da beleza escondida das esquinas da cidade de Belo Horizonte.'),
  (2020, 34, NULL, 'A', 'Perspectiva infantil assumida pela voz narrativa.'),
  (2020, 34, NULL, 'B', 'Suspensão da linearidade temporal da narração.'),
  (2020, 34, NULL, 'C', 'Tentativa de materializar lembranças da infância.'),
  (2020, 34, NULL, 'D', 'Incidência da memória sobre as imagens narradas.'),
  (2020, 34, NULL, 'E', 'Alternância entre impressões subjetivas e relatos factuais.'),
  (2020, 35, NULL, 'A', 'Disseminarem uma modalidade, promovendo a igualdade de gênero.'),
  (2020, 35, NULL, 'B', 'Superarem jogos malsucedidos no mercado, lançados anteriormente.'),
  (2020, 35, NULL, 'C', 'Inovarem a modalidade com novas ofertas de jogos ao mercado.'),
  (2020, 35, NULL, 'D', 'Explorarem nichos de mercado antes ignorados, produzindo mais lucro.'),
  (2020, 35, NULL, 'E', 'Reforçarem estereótipos de gênero masculino ou feminino nos esportes.'),
  (2020, 36, NULL, 'A', 'Contato corporal intenso entre o aluno e seu oponente.'),
  (2020, 36, NULL, 'B', 'Contenda entre os alunos que se agridem fisicamente.'),
  (2020, 36, NULL, 'C', 'Confronto corporal em que os vencedores são previamente identificados.'),
  (2020, 36, NULL, 'D', 'Combate corporal intencional com ações regulamentadas entre os oponentes.'),
  (2020, 36, NULL, 'E', 'Conflito resolvido pelos alunos por meio de regras previamente estabelecidas.'),
  (2020, 37, NULL, 'A', 'Adoção de um estilo de vida ativo por parte dos indivíduos.'),
  (2020, 37, NULL, 'B', 'Disponibilidade de emprego no mercado de trabalho.'),
  (2020, 37, NULL, 'C', 'Condição habitacional presente nas cidades.'),
  (2020, 37, NULL, 'D', 'Acesso ao sistema educacional.'),
  (2020, 37, NULL, 'E', 'Forma de organização social.'),
  (2020, 38, NULL, 'A', '"Que linda a ''antiga, muy nobre, sempre leal e invicta'' cidade do Porto!".'),
  (2020, 38, NULL, 'B', '"''Encantei-me'', diriam eles... pelas belas paisagens, construções históricas com lindas fachadas [...]".'),
  (2020, 38, NULL, 'C', '"Os tripeiros, sinônimo de portuenses, têm orgulho de sua cidade [...]".'),
  (2020, 38, NULL, 'D', '"E valorizam tudo o que há de bom ali, como ''a melhor estrada para se dirigir do mundo'' [...]".'),
  (2020, 38, NULL, 'E', '"Pois na manhã do 25 de abril, dia da Revolução dos Cravos, resolvemos conhecer a tal maravilha".'),
  (2020, 39, NULL, 'A', 'Remete a um momento futuro.'),
  (2020, 39, NULL, 'B', 'Promove a união dos cidadãos.'),
  (2020, 39, NULL, 'C', 'Valoriza os seus elementos.'),
  (2020, 39, NULL, 'D', 'Emprega termos religiosos.'),
  (2020, 39, NULL, 'E', 'Recorre à sua história.'),
  (2020, 40, NULL, 'A', 'Sujeição moral amplificada pela pobreza.'),
  (2020, 40, NULL, 'B', 'Crise econômica em expansão nas cidades.'),
  (2020, 40, NULL, 'C', 'Salta de diálogo entre patrões e empregados.'),
  (2020, 40, NULL, 'D', 'Perspicácia marcada pela formação intelectual.'),
  (2020, 40, NULL, 'E', 'Tensão política gerada pelas ideologias vigentes.'),
  (2020, 41, NULL, 'A', 'Situação social de enunciação representada.'),
  (2020, 41, NULL, 'B', 'Divergência teórica entre gramáticos e literatos.'),
  (2020, 41, NULL, 'C', 'Pouca representatividade das línguas indígenas.'),
  (2020, 41, NULL, 'D', 'Atitude irônica diante da língua dos colonizadores.'),
  (2020, 41, NULL, 'E', 'Tentativa de solicitação do documento demandado.'),
  (2020, 42, NULL, 'A', 'Exercitação física, promovendo a saúde.'),
  (2020, 42, NULL, 'B', 'Vivência de exercícios físicos sistemáticos.'),
  (2020, 42, NULL, 'C', 'Envolvimento com atividades físicas ao longo da vida.'),
  (2020, 42, NULL, 'D', 'Jogo por meio de comandos fornecidos pelo videogame.'),
  (2020, 42, NULL, 'E', 'Disputa entre jogadores, contribuindo para o individualismo.'),
  (2020, 43, NULL, 'A', 'Agilidade dos softwares.'),
  (2020, 43, NULL, 'B', 'Passar dos anos.'),
  (2020, 43, NULL, 'C', 'Linguagem.'),
  (2020, 43, NULL, 'D', 'Preconceito.'),
  (2020, 43, NULL, 'E', 'Educação.'),
  (2020, 44, NULL, 'A', 'A família que adota é mais feliz.'),
  (2020, 44, NULL, 'B', 'A adoção tardia é muito positiva.'),
  (2020, 44, NULL, 'C', 'As famílias preferem adotar bebês.'),
  (2020, 44, NULL, 'D', 'A adoção de adolescentes é mais simples.'),
  (2020, 44, NULL, 'E', 'Os filhos adotivos são companheiros dos pais.'),
  (2020, 45, NULL, 'A', 'Destituido de afetividade, que ironiza os costumes e as tradições da sociedade curitibana.'),
  (2020, 45, NULL, 'B', 'Marcado pela negatividade, que busca desconstruir perspectivas habituais de representação da cidade.'),
  (2020, 45, NULL, 'C', 'Carregado de melancolia, que constata a falta de identidade cultural diante dos impactos da urbanização.'),
  (2020, 45, NULL, 'D', 'Embevecido pela simplicidade do cenário, indiferente à descrição de elementos de reconhecido valor histórico.'),
  (2020, 45, NULL, 'E', 'Distanciado dos elementos narrados, que recorre ao ponto de vista do viajante como expressão de estranhamento.'),
  (2020, 46, NULL, 'A', 'Expansão do setor extrativista.'),
  (2020, 46, NULL, 'B', 'Incremento da atividade agrícola.'),
  (2020, 46, NULL, 'C', 'Diversificação da matriz energética.'),
  (2020, 46, NULL, 'D', 'Fortalecimento da pesquisa científica.'),
  (2020, 46, NULL, 'E', 'Monitoramento do fluxo alfandegário.'),
  (2020, 47, NULL, 'A', 'Heterogeneidade do modo de vida agrário.'),
  (2020, 47, NULL, 'B', 'Redução do fluxo populacional nas cidades.'),
  (2020, 47, NULL, 'C', 'Correlação entre força de trabalho e migração sazonal.'),
  (2020, 47, NULL, 'D', 'Indissociabilidade entre local de moradia e acesso à renda.'),
  (2020, 47, NULL, 'E', 'Desregulamentação das propriedades nas zonas de fronteira.'),
  (2020, 48, NULL, 'A', 'Estagnação de direitos adquiridos e do anacronismo da legislação vigente.'),
  (2020, 48, NULL, 'B', 'Manutenção do status quo gerencial e dos padrões de socialização familiar.'),
  (2020, 48, NULL, 'C', 'Desestruturação da herança patriarcal e das mudanças do perfil ocupacional.'),
  (2020, 48, NULL, 'D', 'Disputas na composição sindical e da presença na esfera político-partidária.'),
  (2020, 48, NULL, 'E', 'Exigências de aperfeiçoamento profissional e de habilidades na competência diretiva.'),
  (2020, 49, NULL, 'A', 'Reverter o processo de privatização fundiária.'),
  (2020, 49, NULL, 'B', 'Ressaltar a inviabilidade da produção latifundiária.'),
  (2020, 49, NULL, 'C', 'Defender a desapropriação dos espaços improdutivos.'),
  (2020, 49, NULL, 'D', 'Impedir a produção exportadora nas terras agriculturáveis.'),
  (2020, 49, NULL, 'E', 'Coibir o funcionamento de empresas agroindustriais no campo.'),
  (2020, 50, NULL, 'A', 'Valorização da escala local.'),
  (2020, 50, NULL, 'B', 'Crescimento das áreas periféricas.'),
  (2020, 50, NULL, 'C', 'Densificação do transporte ferroviário.'),
  (2020, 50, NULL, 'D', 'Predomínio do planejamento estadual.'),
  (2020, 50, NULL, 'E', 'Inibição de consórcios intermunicipais.'),
  (2020, 51, NULL, 'A', 'Separação pelo tipo de solo.'),
  (2020, 51, NULL, 'B', 'Exportação da colheita sazonal.'),
  (2020, 51, NULL, 'C', 'Priorização da tecnologia moderna.'),
  (2020, 51, NULL, 'D', 'Adequação pelo tempo da natureza.'),
  (2020, 51, NULL, 'E', 'Intensificação da atividade pecuária.'),
  (2020, 52, NULL, 'A', 'Consulta pública das bibliotecas reais.'),
  (2020, 52, NULL, 'B', 'Sofisticação barroca do ritual litúrgico.'),
  (2020, 52, NULL, 'C', 'Aceitação popular da educação secular.'),
  (2020, 52, NULL, 'D', 'Interpretação autônoma dos textos bíblicos.'),
  (2020, 52, NULL, 'E', 'Correção doutrinária das heresias medievais.'),
  (2020, 53, NULL, 'A', 'Ao tipo de projeção cartográfica.'),
  (2020, 53, NULL, 'B', 'Aos contornos dos fusos horários.'),
  (2020, 53, NULL, 'C', 'À localização do norte magnético.'),
  (2020, 53, NULL, 'D', 'Aos referenciais de posição relativa.'),
  (2020, 53, NULL, 'E', 'Às distorções das formas continentais.'),
  (2020, 54, NULL, 'A', 'Transmissão dos saberes acumulados.'),
  (2020, 54, NULL, 'B', 'Expansão da propriedade individual.'),
  (2020, 54, NULL, 'C', 'Ruptura da disciplina hierárquica.'),
  (2020, 54, NULL, 'D', 'Surgimento dos laços familiares.'),
  (2020, 54, NULL, 'E', 'Rejeição de práticas exógenas.'),
  (2020, 55, NULL, 'A', 'Personalismo, que vincula a realidade circundante aos domínios do pessoal.'),
  (2020, 55, NULL, 'B', 'Falsificacionismo, que estabelece ciclos de problemas para refutar a conjectura.'),
  (2020, 55, NULL, 'C', 'Falibilismo, que rejeita mecanismos mentais para sustentar uma crença inequívoca.'),
  (2020, 55, NULL, 'D', 'Idealismo, que nega a existência de objetivos independentemente do trabalho cognoscente.'),
  (2020, 55, NULL, 'E', 'Solipsismo, que reconhece limitações cognitivas para compreender uma experiência compartilhada.'),
  (2020, 56, NULL, 'A', 'Fertilização química do solo.'),
  (2020, 56, NULL, 'B', 'Escoamento hídrico do terreno.'),
  (2020, 56, NULL, 'C', 'Manutenção de poços artesianos.'),
  (2020, 56, NULL, 'D', 'Eficiência das técnicas de irrigação.'),
  (2020, 56, NULL, 'E', 'Velocidade das máquinas colheitadeiras.'),
  (2020, 57, NULL, 'A', 'Erradicação dos conflitos em territórios.'),
  (2020, 57, NULL, 'B', 'Propagação de organizações em redes.'),
  (2020, 57, NULL, 'C', 'Eliminação das diferenças regionais.'),
  (2020, 57, NULL, 'D', 'Ampliação de modelo democrático'),
  (2020, 57, NULL, 'E', 'Projeção da diplomacia mundial.'),
  (2020, 58, NULL, 'A', 'Primazia da gestão popular'),
  (2020, 58, NULL, 'B', 'Uso de práticas sustentáveis'),
  (2020, 58, NULL, 'C', 'Construção do bem-estar social.'),
  (2020, 58, NULL, 'D', 'Soberania do poder governamental.'),
  (2020, 58, NULL, 'E', 'Ampliação da participação empresarial'),
  (2020, 59, NULL, 'A', 'Fontes de águas termais.'),
  (2020, 59, NULL, 'B', 'Afloramentos de sal-gema.'),
  (2020, 59, NULL, 'C', 'Jazidas de minerais metálicos.'),
  (2020, 59, NULL, 'D', 'Depósitos de calcário agrícola.'),
  (2020, 59, NULL, 'E', 'Reservas de combustível fóssil.'),
  (2020, 60, NULL, 'A', 'Marxista, no contexto do materialismo histórico.'),
  (2020, 60, NULL, 'B', 'Logicista, no propósito de entendimento dos fatos'),
  (2020, 60, NULL, 'C', 'Utilitarista, no sentido da racionalidade das ações.'),
  (2020, 60, NULL, 'D', 'Pós-modernista, na discussão da fluidez das relações.'),
  (2020, 60, NULL, 'E', 'Existencialista, na questão do reconhecimento de si.'),
  (2020, 61, NULL, 'A', 'Produção inovadora de padrões de tecnologia.'),
  (2020, 61, NULL, 'B', 'Superação paulatina do caráter agroexportador.'),
  (2020, 61, NULL, 'C', 'Apropriação imperialista dos recursos territoriais.'),
  (2020, 61, NULL, 'D', 'Valorização econômica dos saberes tradicionais.'),
  (2020, 61, NULL, 'E', 'Dependência externa do suprimento de alimentos.'),
  (2020, 62, NULL, 'A', 'Assegurar garantias individuais aos cidadãos livres.'),
  (2020, 62, NULL, 'B', 'Tipificar regras referentes aos atos dignos de punição.'),
  (2020, 62, NULL, 'C', 'Conceder benefícios de indulto aos prisioneiros de guera.'),
  (2020, 62, NULL, 'D', 'Promover distribuição de terras aos desempregados urbanos.'),
  (2020, 62, NULL, 'E', 'Conferir prerrogativas políticas aos descendentes de estrangeiros.'),
  (2020, 63, NULL, 'A', 'Reforma higienista, que combateu o caráter excessivo e insalubre do trabalho fabril.'),
  (2020, 63, NULL, 'B', 'Reforma Protestante, que expressou a importância das atividades laborais no mundo secularizado.'),
  (2020, 63, NULL, 'C', 'Força do sindicalismo, que emergiu no esteio do anarquismo reivindicando direitos trabalhistas.'),
  (2020, 63, NULL, 'D', 'Participação das mulheres em movimentos sociais, defendendo o direito ao trabalho.'),
  (2020, 63, NULL, 'E', 'Visão do catolicismo, que, desde a Idade Média, defendia a dignidade do trabalho e do lucro.'),
  (2020, 64, NULL, 'A', 'Expansão dos investimentos nas empresas públicas e nos bancos estatais.'),
  (2020, 64, NULL, 'B', 'Democratização do crédito habitacional e da aquisição de moradias populares.'),
  (2020, 64, NULL, 'C', 'Enxugamento da carga fiscal individual e da contribuição tributária empresarial.'),
  (2020, 64, NULL, 'D', 'Reformulação do acesso ao ensino superior e do financiamento científico nacional.'),
  (2020, 64, NULL, 'E', 'Reforma das políticas macroeconômicas e dos mecanismos de controle inflacionário.'),
  (2020, 65, NULL, 'A', 'Alteração da matriz econômica.'),
  (2020, 65, NULL, 'B', 'Substituição do modal hidroviário.'),
  (2020, 65, NULL, 'C', 'Retração do contingente demográfico.'),
  (2020, 65, NULL, 'D', 'Projeção do escoamento produtivo.'),
  (2020, 65, NULL, 'E', 'Estagnação de lavouras policultoras.'),
  (2020, 66, NULL, 'A', 'Massificação da arte erudita.'),
  (2020, 66, NULL, 'B', 'Rejeição de hábitos elitistas.'),
  (2020, 66, NULL, 'C', 'Laicização dos rituais religiosos.'),
  (2020, 66, NULL, 'D', 'Restauração dos costumes antigos.'),
  (2020, 66, NULL, 'E', 'Apropriação de práticas estrangeiras.'),
  (2020, 67, NULL, 'A', 'Colisão de placas tectônicas.'),
  (2020, 67, NULL, 'B', 'Rifteamento da crosta terrestre.'),
  (2020, 67, NULL, 'C', 'Subducção da plataforma oceânica.'),
  (2020, 67, NULL, 'D', 'Formação de cadeias montanhosas.'),
  (2020, 67, NULL, 'E', 'Metamorfismo de bordas continentais.'),
  (2020, 68, NULL, 'A', 'Adesão ao método positivista.'),
  (2020, 68, NULL, 'B', 'Expressão do papel das elites.'),
  (2020, 68, NULL, 'C', 'Resgate das narrativas heroicas.'),
  (2020, 68, NULL, 'D', 'Acesso ao cotidiano das comunidades.'),
  (2020, 68, NULL, 'E', 'Interpretação das manifestações do divino.'),
  (2020, 69, NULL, 'A', 'Ideal republicano de governo.'),
  (2020, 69, NULL, 'B', 'Corrente tripartite dos poderes.'),
  (2020, 69, NULL, 'C', 'Posicionamento crítico do socialismo.'),
  (2020, 69, NULL, 'D', 'Legitimidade do absolutismo monárquico.'),
  (2020, 69, NULL, 'E', 'Entendimento do contratualismo moderno.'),
  (2020, 70, NULL, 'A', 'Demarcação de terras públicas'),
  (2020, 70, NULL, 'B', 'Imposição da escravidão por dívidas.'),
  (2020, 70, NULL, 'C', 'Restrição da cidadania por parentesco.'),
  (2020, 70, NULL, 'D', 'Restauração de instituições ancestrais.'),
  (2020, 70, NULL, 'E', 'Expansão das fronteiras extrapeninsulares.'),
  (2020, 71, NULL, 'A', 'Grileiros e controle territorial.'),
  (2020, 71, NULL, 'B', 'Meeiros e divisão de trabalho.'),
  (2020, 71, NULL, 'C', 'Camponeses e uso da natureza.'),
  (2020, 71, NULL, 'D', 'Indígenas e o manejo agroecológico.'),
  (2020, 71, NULL, 'E', 'Latifundiários e a fertilização do solo.'),
  (2020, 72, NULL, 'A', 'Confissão, que relata experiências de transformação.'),
  (2020, 72, NULL, 'B', 'Ensaio, que expõe concepções subjetivas de um tema.'),
  (2020, 72, NULL, 'C', 'Carta, que comunica informações para um conhecido.'),
  (2020, 72, NULL, 'D', 'Meditação, que propõe preparações para o conhecimento.'),
  (2020, 72, NULL, 'E', 'Diálogo, que discute assuntos com diferentes interlocutores.'),
  (2020, 73, NULL, 'A', 'Criação de privilégios.'),
  (2020, 73, NULL, 'B', 'Contenção dos gastos.'),
  (2020, 73, NULL, 'C', 'Pluralidade dos sujeitos.'),
  (2020, 73, NULL, 'D', 'Padronização do currículo.'),
  (2020, 73, NULL, 'E', 'Valorização da meritocracia.'),
  (2020, 74, NULL, 'A', 'Anterioridade da razão no domínio cognitivo.'),
  (2020, 74, NULL, 'B', 'Confirmação da existência de saberes inatos.'),
  (2020, 74, NULL, 'C', 'Valorização do corpo na apreensão da realidade.'),
  (2020, 74, NULL, 'D', 'Verificabilidade de proposições no campo da lógica.'),
  (2020, 74, NULL, 'E', 'Possibilidade de contemplação de verdades atemporais.'),
  (2020, 75, NULL, 'A', 'Asserção da cultura dos nativos.'),
  (2020, 75, NULL, 'B', 'Avanço dos estudos do ambiente.'),
  (2020, 75, NULL, 'C', 'Afirmação das formas de dominação.'),
  (2020, 75, NULL, 'D', 'Exatidão da demarcação das regiões.'),
  (2020, 75, NULL, 'E', 'Aprimoramento do conceito de fronteira.'),
  (2020, 76, NULL, 'A', 'Emprego do trabalho escravo.'),
  (2020, 76, NULL, 'B', 'Consolidação dos valores burgueses.'),
  (2020, 76, NULL, 'C', 'Banimento das dissidências religiosas.'),
  (2020, 76, NULL, 'D', 'Contenção da identificação nacionalista.'),
  (2020, 76, NULL, 'E', 'Hierarquização dos agentes econômicos.'),
  (2020, 77, NULL, 'A', 'Ética e política, pois conduzem à eudaimonia.'),
  (2020, 77, NULL, 'B', 'Retórica e linguagem, pois cuidam dos discursos na ágora.'),
  (2020, 77, NULL, 'C', 'Metafísica e ontologia, pois tratam da filosofia primeira.'),
  (2020, 77, NULL, 'D', 'Democracia e sociedade, pois se referem a relações sociais.'),
  (2020, 77, NULL, 'E', 'Geração e corrupção, pois abarcam o campo da physis.'),
  (2020, 78, NULL, 'A', 'Expansão dos grandes estoques.'),
  (2020, 78, NULL, 'B', 'Incremento da fabricação em massa.'),
  (2020, 78, NULL, 'C', 'Adequação da produção à demanda.'),
  (2020, 78, NULL, 'D', 'Aumento da mecanização do trabalho.'),
  (2020, 78, NULL, 'E', 'Centralização das etapas de planejamento.'),
  (2020, 79, NULL, 'A', 'Oferta de contrato formal.'),
  (2020, 79, NULL, 'B', 'Origem étnica dos grupos de trabalhadores.'),
  (2020, 79, NULL, 'C', 'Conhecimento das tarefas desenvolvidas.'),
  (2020, 79, NULL, 'D', 'Controle opressivo das vidas dos indivíduos.'),
  (2020, 79, NULL, 'E', 'Investimento requerido dos empregadores.'),
  (2020, 80, NULL, 'A', 'Crescimento econômico e migração de trabalhadores.'),
  (2020, 80, NULL, 'B', 'Produção de borracha e escassez de recursos naturais.'),
  (2020, 80, NULL, 'C', 'Reivindicação de terra e preservação de mata nativa.'),
  (2020, 80, NULL, 'D', 'Incentivo governamental e conservação de territórios.'),
  (2020, 80, NULL, 'E', 'Modernização de plantio e comércio de látex.'),
  (2020, 81, NULL, 'A', 'Propagação do ideário cristão.'),
  (2020, 81, NULL, 'B', 'Valorização do trabalho braçal.'),
  (2020, 81, NULL, 'C', 'Adoção do cativeiro na Colônia.'),
  (2020, 81, NULL, 'D', 'Adesão ao ascetismo contemplativo.'),
  (2020, 81, NULL, 'E', 'Alfabetização dos indígenas nas Missões.'),
  (2020, 82, NULL, 'A', 'Solo fértil.'),
  (2020, 82, NULL, 'B', 'Encosta íngreme.'),
  (2020, 82, NULL, 'C', 'Vegetação diversificada.'),
  (2020, 82, NULL, 'D', 'Drenagem eficiente.'),
  (2020, 82, NULL, 'E', 'Clima ameno.'),
  (2020, 83, NULL, 'A', 'Regra judaica, que pregava a superioridade espiritual dos cultos das sinagogas.'),
  (2020, 83, NULL, 'B', 'Moralismo da legislação, que dificultava as reuniões abertas da juventude livre.'),
  (2020, 83, NULL, 'C', 'Adesão do patriarcado, que subvertia o conceito original dos valores estrangeiros.'),
  (2020, 83, NULL, 'D', 'Decisão política, que censurava as manifestações públicas da doutrina dissidente.'),
  (2020, 83, NULL, 'E', 'Violência senhorial, que impunha a desestruturação forçada das famílias escravas.'),
  (2020, 84, NULL, 'A', 'Planícies abissais.'),
  (2020, 84, NULL, 'B', 'Planaltos cristalinos.'),
  (2020, 84, NULL, 'C', 'Depressões absolutas.'),
  (2020, 84, NULL, 'D', 'Bacias sedimentares.'),
  (2020, 84, NULL, 'E', 'Dobramentos modernos.'),
  (2020, 85, NULL, 'A', 'Quadros dirigentes em torno da abolição da ordem escravocrata.'),
  (2020, 85, NULL, 'B', 'Grupos regionais acerca da configuração político-territorial.'),
  (2020, 85, NULL, 'C', 'Intelectuais laicos acerca da revogação do domínio eclesiástico.'),
  (2020, 85, NULL, 'D', 'Homens livres em torno da extensão do direito de voto.'),
  (2020, 85, NULL, 'E', 'Elites locais acerca da ordenação do monopólio fundiário.'),
  (2020, 86, NULL, 'A', 'Manutenção das terras comunais.'),
  (2020, 86, NULL, 'B', 'Supressão do poder constituinte.'),
  (2020, 86, NULL, 'C', 'Falência da sociedade burguesa.'),
  (2020, 86, NULL, 'D', 'Paridade do tratamento jurídico.'),
  (2020, 86, NULL, 'E', 'Abolição dos partidos políticos.'),
  (2020, 87, NULL, 'A', 'Competição para a escolha de representantes.'),
  (2020, 87, NULL, 'B', 'Campanha pela revitalização das oligarquias.'),
  (2020, 87, NULL, 'C', 'Estabelecimento de mandatos temporários.'),
  (2020, 87, NULL, 'D', 'Declínio da sociedade civil organizada.'),
  (2020, 87, NULL, 'E', 'Participação no exercício do poder.'),
  (2020, 88, NULL, 'A', 'Valorização do sítio urbano.'),
  (2020, 88, NULL, 'B', 'Extinção na vegetação nativa.'),
  (2020, 88, NULL, 'C', 'Recepção de densa carga de dejetos.'),
  (2020, 88, NULL, 'D', 'Captação desordenada do regime pluvial.'),
  (2020, 88, NULL, 'E', 'Expansão do uso de defensivos químicos.'),
  (2020, 89, NULL, 'A', 'A potência inata da mente.'),
  (2020, 89, NULL, 'B', 'A revelação da inspiração divina.'),
  (2020, 89, NULL, 'C', 'O estudo das tradições filosóficas.'),
  (2020, 89, NULL, 'D', 'A vivência dos fenômenos do mundo.'),
  (2020, 89, NULL, 'E', 'O desenvolvimento do raciocínio abstrato.'),
  (2020, 90, NULL, 'A', 'Poluição dos rios locais.'),
  (2020, 90, NULL, 'B', 'Identificação da área afetada.'),
  (2020, 90, NULL, 'C', 'Destruição da vegetação nativa.'),
  (2020, 90, NULL, 'D', 'Aparecimento de enfermidade endêmica.'),
  (2020, 90, NULL, 'E', 'Surgimento de comunidades desabrigadas.'),
  (2020, 91, NULL, 'A', 'Troca de átomos entre a calça e os pelos do gato.'),
  (2020, 91, NULL, 'B', 'Diminuição do número de prótons nos pelos do gato.'),
  (2020, 91, NULL, 'C', 'Criação de novas partículas eletrizadas nos pelos do gato.'),
  (2020, 91, NULL, 'D', 'Movimentação de elétrons entre a calça e os pelos do gato.'),
  (2020, 91, NULL, 'E', 'Repulsão entre partículas elétricas da calça e dos pelos do gato.'),
  (2020, 92, NULL, 'A', 'Não são tóxicos.'),
  (2020, 92, NULL, 'B', 'Não precisam ser reciclados.'),
  (2020, 92, NULL, 'C', 'Não causam poluição ambiental quando descartados.'),
  (2020, 92, NULL, 'D', 'São degradados em um tempo bastante menor que os convencionais.'),
  (2020, 92, NULL, 'E', 'Apresentam propriedades mecânicas semelhantes aos convencionais.'),
  (2020, 93, NULL, 'A', '![Alternativa A](/midia/enem/2020/q093/75495fcb-deab-4b98-880c-0b991cedea78.webp)'),
  (2020, 93, NULL, 'B', '![Alternativa B](/midia/enem/2020/q093/12474393-81b2-41ea-8fff-a7eaa7eeff86.webp)'),
  (2020, 93, NULL, 'C', '![Alternativa C](/midia/enem/2020/q093/2ccc28c6-075c-4a46-9cd1-7d5fac78c728.webp)'),
  (2020, 93, NULL, 'D', '![Alternativa D](/midia/enem/2020/q093/c2f5972e-7f32-422d-b9d8-e825dbc2d343.webp)'),
  (2020, 93, NULL, 'E', '![Alternativa E](/midia/enem/2020/q093/528211e6-f79f-4239-81f5-e13e6548786e.webp)'),
  (2020, 94, NULL, 'A', '1'),
  (2020, 94, NULL, 'B', '2'),
  (2020, 94, NULL, 'C', '3'),
  (2020, 94, NULL, 'D', '4'),
  (2020, 94, NULL, 'E', '5'),
  (2020, 95, NULL, 'A', 'Formação de micro-hábitats.'),
  (2020, 95, NULL, 'B', 'Ampliação do efeito de borda.'),
  (2020, 95, NULL, 'C', 'Construção de corredores ecológicos.'),
  (2020, 95, NULL, 'D', 'Promoção da sucessão ecológica.'),
  (2020, 95, NULL, 'E', 'Introdução de novas espécies de animais e vegetais.'),
  (2020, 96, NULL, 'A', '2,50 x 10–3 mol L–1'),
  (2020, 96, NULL, 'B', '6,25 x 10–2 mol L–1'),
  (2020, 96, NULL, 'C', '1,25 x 10–1 mol L–1'),
  (2020, 96, NULL, 'D', '2,50 x 10–1 mol L–1'),
  (2020, 96, NULL, 'E', '4,27 x 10–1 mol L–1'),
  (2020, 97, NULL, 'A', 'Nitrogênio, devido à nitrificação ambiental transformando amônia em nitrito.'),
  (2020, 97, NULL, 'B', 'Nitrogênio, devido ao aumento dos compostos nitrogenados no ambiente terrestre.'),
  (2020, 97, NULL, 'C', 'Carbono, devido ao aumento dos carbonatos dissolvidos no ambiente marinho.'),
  (2020, 97, NULL, 'D', 'Carbono, devido à liberação das cadeias carbônicas aprisionadas abaixo dos sedimentos.'),
  (2020, 97, NULL, 'E', 'Fósforo, devido à liberação dos fosfatos acumulados no ambiente marinho.'),
  (2020, 98, NULL, 'A', 'Intervalo de tempo em que as bobinas ficam imersas no campo magnético externo, por meio de uma diminuição de velocidade no eixo de rotação do gerador.'),
  (2020, 98, NULL, 'B', 'Fluxo magnético através das bobinas, por meio de um aumento em sua área interna exposta ao campo magnético aplicado.'),
  (2020, 98, NULL, 'C', 'Intensidade do campo magnético no qual as bobinas estão imersas, por meio de aplicação de campos magnéticos mais intensos.'),
  (2020, 98, NULL, 'D', 'Rapidez com que o fluxo magnético varia através das bobinas, por meio de um aumento em sua velocidade angular.'),
  (2020, 98, NULL, 'E', 'Resistência interna do condutor que constitui as bobinas, por meio de um aumento na espessura dos terminais.'),
  (2020, 99, NULL, 'A', '20s, 45s e 70s.'),
  (2020, 99, NULL, 'B', '25s, 50s e 75s.'),
  (2020, 99, NULL, 'C', '28s, 42s e 53s.'),
  (2020, 99, NULL, 'D', '30s, 55s e 80s.'),
  (2020, 99, NULL, 'E', '35s, 60s e 85s.'),
  (2020, 100, NULL, 'A', 'H2'),
  (2020, 100, NULL, 'B', 'Cl2'),
  (2020, 100, NULL, 'C', 'CO'),
  (2020, 100, NULL, 'D', 'CO2'),
  (2020, 100, NULL, 'E', 'HCl'),
  (2020, 101, NULL, 'A', 'Dl ocorre um novo fator de isolamento geográfico.'),
  (2020, 101, NULL, 'B', 'Dl existe uma única população distribuída em gradiente.'),
  (2020, 101, NULL, 'C', 'Dl ocorrem duas populações separadas por isolamento reprodutivo.'),
  (2020, 101, NULL, 'D', 'D2 coexistem duas populações com características fenotípicas distintas.'),
  (2020, 101, NULL, 'E', 'D2 foram preservadas as mesmas características fenotípicas da população original A.'),
  (2020, 102, NULL, 'A', 'Trituração.'),
  (2020, 102, NULL, 'B', 'Cozimento.'),
  (2020, 102, NULL, 'C', 'Prensagem.'),
  (2020, 102, NULL, 'D', 'Extração.'),
  (2020, 102, NULL, 'E', 'Destilação.'),
  (2020, 103, NULL, 'A', 'Redução do potencial hidrogeniônico da água.'),
  (2020, 103, NULL, 'B', 'Restrição da aerobiose pelo excesso de poluentes.'),
  (2020, 103, NULL, 'C', 'Diminuição da emissão de oxigênio pelos autótrofos.'),
  (2020, 103, NULL, 'D', 'Limitação de transferência de energia entre os seres vivos.'),
  (2020, 103, NULL, 'E', 'Retração dos oceanos pelo congelamento do gás nos polos.'),
  (2020, 104, NULL, 'A', 'Recuperar o tônus muscular.'),
  (2020, 104, NULL, 'B', 'Restaurar a massa corporal.'),
  (2020, 104, NULL, 'C', 'Substituir as penas danificadas.'),
  (2020, 104, NULL, 'D', 'Restabelecer a capacidade de homeotermia.'),
  (2020, 104, NULL, 'E', 'Refazer a camada de cera impermeabilizante das penas.'),
  (2020, 105, NULL, 'A', 'O fluxo de calor por condução no condensador sofre considerável redução.'),
  (2020, 105, NULL, 'B', 'A temperatura da substância refrigerante no condensador diminui mais rapidamente.'),
  (2020, 105, NULL, 'C', 'O fluxo de calor promove significativa elevação da temperatura no interior do refrigerador.'),
  (2020, 105, NULL, 'D', 'A liquefação da substância refrigerante no condensador exige mais trabalho do compressor.'),
  (2020, 105, NULL, 'E', 'As correntes de convecção nas proximidades do condensador ocorrem com maior dificuldade.'),
  (2020, 106, NULL, 'A', '100.'),
  (2020, 106, NULL, 'B', '80.'),
  (2020, 106, NULL, 'C', '60.'),
  (2020, 106, NULL, 'D', '40.'),
  (2020, 106, NULL, 'E', '20.'),
  (2020, 107, NULL, 'A', '100'),
  (2020, 107, NULL, 'B', '101'),
  (2020, 107, NULL, 'C', '102'),
  (2020, 107, NULL, 'D', '104'),
  (2020, 107, NULL, 'E', '106'),
  (2020, 108, NULL, 'A', 'Diminuir a absorção do princípio ativo no intestino.'),
  (2020, 108, NULL, 'B', 'Impedir que o fármaco seja solubilizado no intestino.'),
  (2020, 108, NULL, 'C', 'Garantir que o fármaco não seja afetado pelas secreções gástricas.'),
  (2020, 108, NULL, 'D', 'Permitir a liberação do princípio ativo pela ação das amilases salivares.'),
  (2020, 108, NULL, 'E', 'Facilitar a liberação do fármaco pela ação dos sais biliares sobre o revestimento.'),
  (2020, 109, NULL, 'A', 'Aumento da pressão interna e os riscos de explosão.'),
  (2020, 109, NULL, 'B', 'Dilatação da panela e a desconexão com sua tampa.'),
  (2020, 109, NULL, 'C', 'Perda da qualidade nutritiva do alimento.'),
  (2020, 109, NULL, 'D', 'Deformação da borracha de vedação.'),
  (2020, 109, NULL, 'E', 'Consumo de gás desnecessário.'),
  (2020, 110, NULL, 'A', 'Alta pressão.'),
  (2020, 110, NULL, 'B', 'Alta temperatura.'),
  (2020, 110, NULL, 'C', 'Excesso de reagentes.'),
  (2020, 110, NULL, 'D', 'Maior superfície de contato.'),
  (2020, 110, NULL, 'E', 'Elevada energia de ativação.'),
  (2020, 111, NULL, 'A', 'Absorção.'),
  (2020, 111, NULL, 'B', 'Interferência.'),
  (2020, 111, NULL, 'C', 'Polarização.'),
  (2020, 111, NULL, 'D', 'Reflexão.'),
  (2020, 111, NULL, 'E', 'Difração.'),
  (2020, 112, NULL, 'A', 'Resfriaria no congelador.'),
  (2020, 112, NULL, 'B', 'Borrifaria com spray de água.'),
  (2020, 112, NULL, 'C', 'Envolveria com papel alumínio.'),
  (2020, 112, NULL, 'D', 'Aqueceria com secador de cabelos.'),
  (2020, 112, NULL, 'E', 'Embrulharia em guardanapo de papel.'),
  (2020, 113, NULL, 'A', '![Alternativa A](/midia/enem/2020/q113/93881bb9-4eb6-4d30-bcaf-2254ce3e837c.webp)'),
  (2020, 113, NULL, 'B', '![Alternativa B](/midia/enem/2020/q113/ffe496b7-7c83-4a43-97e2-75287d63305e.webp)'),
  (2020, 113, NULL, 'C', '![Alternativa C](/midia/enem/2020/q113/ad12af23-b876-49f9-99a1-e6536b5c80a9.webp)'),
  (2020, 113, NULL, 'D', '![Alternativa D](/midia/enem/2020/q113/207108f6-f71e-49a2-9d39-dc1d100678d0.webp)'),
  (2020, 113, NULL, 'E', '![Alternativa E](/midia/enem/2020/q113/da16bf97-bac6-407f-b7b9-813cfd8c39d0.webp)'),
  (2020, 114, NULL, 'A', '137 Hz.'),
  (2020, 114, NULL, 'B', '138 Hz.'),
  (2020, 114, NULL, 'C', '141 Hz.'),
  (2020, 114, NULL, 'D', '144 Hz'),
  (2020, 114, NULL, 'E', '159 Hz'),
  (2020, 115, NULL, 'A', 'Hibridismo.'),
  (2020, 115, NULL, 'B', 'Transgenia.'),
  (2020, 115, NULL, 'C', 'Conjugação.'),
  (2020, 115, NULL, 'D', 'Terapia gênica.'),
  (2020, 115, NULL, 'E', 'Melhoramento genético.'),
  (2020, 116, NULL, 'A', 'Entre A e C; 30 mA.'),
  (2020, 116, NULL, 'B', 'Entre B e E; 30 mA.'),
  (2020, 116, NULL, 'C', 'Entre A e D; 1,2 mA.'),
  (2020, 116, NULL, 'D', 'Entre B e E; 0,9 mA.'),
  (2020, 116, NULL, 'E', 'Entre A e E; 0,9 mA.'),
  (2020, 117, NULL, 'A', 'Radioterapia.'),
  (2020, 117, NULL, 'B', 'Cromoterapia.'),
  (2020, 117, NULL, 'C', 'Quimioterapia.'),
  (2020, 117, NULL, 'D', 'Fotoimunoterapia.'),
  (2020, 117, NULL, 'E', 'Terapia magnética.'),
  (2020, 118, NULL, 'A', 'Quelíceras e pedipalpos que coordenam o movimento corporal.'),
  (2020, 118, NULL, 'B', 'Excreção de ácido úrico que confere estabilidade ao pH corporal.'),
  (2020, 118, NULL, 'C', 'Exoesqueleto constituído de quitina que auxilia no controle hídrico corporal.'),
  (2020, 118, NULL, 'D', 'Circulação sanguínea aberta que impede a desidratação dos tecidos corporais.'),
  (2020, 118, NULL, 'E', 'Sistema nervoso ganglionar que promove a coordenação central do movimento corporal.'),
  (2020, 119, NULL, 'A', '1'),
  (2020, 119, NULL, 'B', '2'),
  (2020, 119, NULL, 'C', '3'),
  (2020, 119, NULL, 'D', '4'),
  (2020, 119, NULL, 'E', '5'),
  (2020, 120, NULL, 'A', '50.'),
  (2020, 120, NULL, 'B', '60.'),
  (2020, 120, NULL, 'C', '95.'),
  (2020, 120, NULL, 'D', '99.'),
  (2020, 120, NULL, 'E', '120.'),
  (2020, 121, NULL, 'A', 'Anil.'),
  (2020, 121, NULL, 'B', 'Verde.'),
  (2020, 121, NULL, 'C', 'Violeta.'),
  (2020, 121, NULL, 'D', 'Amarelo.'),
  (2020, 121, NULL, 'E', 'Vermelho.'),
  (2020, 122, NULL, 'A', 'A. lumbricoides, A. suum e S. mansoni.'),
  (2020, 122, NULL, 'B', 'S. mansoni, T. saginata e Ancylostoma.'),
  (2020, 122, NULL, 'C', 'Ancylostoma, A. lumbricoides e A. suum.'),
  (2020, 122, NULL, 'D', 'T. saginata, S. mansoni e A. lumbricoides.'),
  (2020, 122, NULL, 'E', 'A. lumbricoides, A. suum e T. saginata'),
  (2020, 123, NULL, 'A', 'Evaporar o acetato de etila sem alterar o conteúdo de água.'),
  (2020, 123, NULL, 'B', 'Filtrar a mistura utilizando um funil comum e um papel de filtro.'),
  (2020, 123, NULL, 'C', 'Realizar uma destilação simples para separar a água do acetato de etila.'),
  (2020, 123, NULL, 'D', 'Proceder a uma centrifugação da mistura para remover o acetato de etila.'),
  (2020, 123, NULL, 'E', 'Decantar a mistura separando os dois componentes em um funil adequado.'),
  (2020, 124, NULL, 'A', 'Reagem com a água do mar e sofrem degradação, gerando compostos com elevada toxicidade.'),
  (2020, 124, NULL, 'B', 'Acidificam o meio, promovendo o desgaste das conchas calcárias de moluscos e a morte de corais.'),
  (2020, 124, NULL, 'C', 'Dissolvem-se na água, causando a mortandade dos seres marinhos por ingestão da água contaminada.'),
  (2020, 124, NULL, 'D', 'Têm caráter hidrofóbico e baixa densidade, impedindo as trocas gasosas entre o meio aquático e a atmosfera.'),
  (2020, 124, NULL, 'E', 'Têm cadeia pequena e elevada volatilidade, conta - minando a atmosfera local e regional em função dos ventos nas orlas marítimas.'),
  (2020, 125, NULL, 'A', '11%.'),
  (2020, 125, NULL, 'B', '19%'),
  (2020, 125, NULL, 'C', '26%'),
  (2020, 125, NULL, 'D', '36%'),
  (2020, 125, NULL, 'E', '60%.'),
  (2020, 126, NULL, 'A', 'Fissão nuclear do urânio, provocada por nêutrons.'),
  (2020, 126, NULL, 'B', 'Fusão nuclear do hidrogênio, provocada por prótons.'),
  (2020, 126, NULL, 'C', 'Desintegração nuclear do plutônio, provocada por elétrons.'),
  (2020, 126, NULL, 'D', 'Associação em cadeia de chumbo, provocada por pósitrons.'),
  (2020, 126, NULL, 'E', 'Decaimento radioativo do carbono, provocado por partículas beta.'),
  (2020, 127, NULL, 'A', 'Aumento da incidência de luz solar.'),
  (2020, 127, NULL, 'B', 'Diminuição da absorção de água.'),
  (2020, 127, NULL, 'C', 'Estabilização da umidade'),
  (2020, 127, NULL, 'D', 'Elevação de temperatura.'),
  (2020, 127, NULL, 'E', 'Liberação de oxigênio.'),
  (2020, 128, NULL, 'A', '4,0ºC'),
  (2020, 128, NULL, 'B', '3,6°C'),
  (2020, 128, NULL, 'C', '0,9°C'),
  (2020, 128, NULL, 'D', '0,6°C'),
  (2020, 128, NULL, 'E', '0,3°C'),
  (2020, 129, NULL, 'A', 'I'),
  (2020, 129, NULL, 'B', 'II'),
  (2020, 129, NULL, 'C', 'III'),
  (2020, 129, NULL, 'D', 'IV'),
  (2020, 129, NULL, 'E', 'V'),
  (2020, 130, NULL, 'A', 'A.'),
  (2020, 130, NULL, 'B', 'B.'),
  (2020, 130, NULL, 'C', 'C.'),
  (2020, 130, NULL, 'D', 'D.'),
  (2020, 130, NULL, 'E', 'E.'),
  (2020, 131, NULL, 'A', 'A + B + C → D (a reação ocorre a altas pressões).'),
  (2020, 131, NULL, 'B', 'A + B → C + D (a reação é fortemente endotérmica).'),
  (2020, 131, NULL, 'C', 'A +3B → C (a reação ocorre com uso de solvente orgânico).'),
  (2020, 131, NULL, 'D', '3A + 2B → 2C → 3D + 2E (a reação ocorre sob pressão atmosférica).'),
  (2020, 131, NULL, 'E', 'A + 1/2 B → C (a reação ocorre com o uso de um catalisador contendo um metal não tóxico).'),
  (2020, 132, NULL, 'A', 'As substâncias resultantes da queima de fogos de artifício são inflamáveis.'),
  (2020, 132, NULL, 'B', 'Os resíduos produzidos na queima de fogos de artifício ainda são explosivos.'),
  (2020, 132, NULL, 'C', 'O sódio e o potássio são os principais responsáveis pela toxicidade do produto da queima.'),
  (2020, 132, NULL, 'D', 'Os produtos da queima contêm metais pesados e gases tóxicos que resultam em poluição atmosférica.'),
  (2020, 132, NULL, 'E', 'O material particulado gerado se deposita na superfície das folhas das plantas impedindo os processos de respiração celular.'),
  (2020, 133, NULL, 'A', 'Isolamento elétrico dos pneus.'),
  (2020, 133, NULL, 'B', 'Efeito de para-raios da antena.'),
  (2020, 133, NULL, 'C', 'Blindagem pela carcaça metálica.'),
  (2020, 133, NULL, 'D', 'Escoamento da água pela lataria.'),
  (2020, 133, NULL, 'E', 'Aterramento pelo fio terra da bateria.'),
  (2020, 134, NULL, 'A', 'A e B'),
  (2020, 134, NULL, 'B', 'A e C.'),
  (2020, 134, NULL, 'C', 'B e C.'),
  (2020, 134, NULL, 'D', 'B e D.'),
  (2020, 134, NULL, 'E', 'C e D.'),
  (2020, 135, NULL, 'A', 'Duplicação em uma das plantas parentais antes do cruzamento.'),
  (2020, 135, NULL, 'B', 'Inversão durante a meiose gamética em ambas as plantas parentais.'),
  (2020, 135, NULL, 'C', 'Separação desigual na meiose gamética de uma das plantas parentais.'),
  (2020, 135, NULL, 'D', 'Falha na separação durante a meiose gamética em ambas as plantas parentais.'),
  (2020, 135, NULL, 'E', 'Deleções durante as primeiras mitoses zigóticas na planta descendente C. arabica'),
  (2020, 136, NULL, 'A', '27'),
  (2020, 136, NULL, 'B', '32'),
  (2020, 136, NULL, 'C', '53'),
  (2020, 136, NULL, 'D', '63'),
  (2020, 136, NULL, 'E', '90'),
  (2020, 137, NULL, 'A', '![Alternativa A](/midia/enem/2020/q137/17b0e46c-f67a-4fdb-88d2-c3c62f028274.webp)'),
  (2020, 137, NULL, 'B', '![Alternativa B](/midia/enem/2020/q137/231c1dc0-6132-49f1-96e9-6122a7ea609b.webp)'),
  (2020, 137, NULL, 'C', '![Alternativa C](/midia/enem/2020/q137/08971458-249f-4b7b-a76e-58ba41f9b9fa.webp)'),
  (2020, 137, NULL, 'D', '![Alternativa D](/midia/enem/2020/q137/6387c790-e6aa-43b8-96a5-608f7df083cf.webp)'),
  (2020, 137, NULL, 'E', '![Alternativa E](/midia/enem/2020/q137/1e9528c7-0911-4685-a8c0-657950a04b5f.webp)'),
  (2020, 138, NULL, 'A', '1 : 10'),
  (2020, 138, NULL, 'B', '1 : 100'),
  (2020, 138, NULL, 'C', '1 : 1 000'),
  (2020, 138, NULL, 'D', '1 : 10 000'),
  (2020, 138, NULL, 'E', '1 : 100 000'),
  (2020, 139, NULL, 'A', '1'),
  (2020, 139, NULL, 'B', '2'),
  (2020, 139, NULL, 'C', '3'),
  (2020, 139, NULL, 'D', '4'),
  (2020, 139, NULL, 'E', '5'),
  (2020, 140, NULL, 'A', '5 caixas do tipo A.'),
  (2020, 140, NULL, 'B', '1 caixa do tipo A e 4 caixas do tipo B.'),
  (2020, 140, NULL, 'C', '3 caixas do tipo A e 1 caixa do tipo B.'),
  (2020, 140, NULL, 'D', '5 caixas do tipo A e 1 caixa do tipo B.'),
  (2020, 140, NULL, 'E', '6 caixas do tipo B.'),
  (2020, 141, NULL, 'A', '160'),
  (2020, 141, NULL, 'B', '157'),
  (2020, 141, NULL, 'C', '130'),
  (2020, 141, NULL, 'D', '120'),
  (2020, 141, NULL, 'E', '60'),
  (2020, 142, NULL, 'A', '![Alternativa A](/midia/enem/2020/q142/5815f253-790c-489e-aa9e-8b734eca7eba.webp)'),
  (2020, 142, NULL, 'B', '![Alternativa B](/midia/enem/2020/q142/28e9c57b-3044-4216-8654-9b6058c015f3.webp)'),
  (2020, 142, NULL, 'C', '![Alternativa C](/midia/enem/2020/q142/168da0c8-5c83-4d49-a935-878c5999aef4.webp)'),
  (2020, 142, NULL, 'D', '![Alternativa D](/midia/enem/2020/q142/a70cee23-ba5d-4f3c-b76d-8a86b13bdb6b.webp)'),
  (2020, 142, NULL, 'E', '![Alternativa E](/midia/enem/2020/q142/c1567e92-2b0f-4ee8-9b31-81dc1cdc1be6.webp)'),
  (2020, 143, NULL, 'A', '2018.'),
  (2020, 143, NULL, 'B', '2023.'),
  (2020, 143, NULL, 'C', '2031.'),
  (2020, 143, NULL, 'D', '2035.'),
  (2020, 143, NULL, 'E', '2043.'),
  (2020, 144, NULL, 'A', '2 × 10¹'),
  (2020, 144, NULL, 'B', '1 × 10¹'),
  (2020, 144, NULL, 'C', '2 × 10⁻²'),
  (2020, 144, NULL, 'D', '1 × 10⁻²'),
  (2020, 144, NULL, 'E', '1 × 10⁻³'),
  (2020, 145, NULL, 'A', '12.'),
  (2020, 145, NULL, 'B', '14.'),
  (2020, 145, NULL, 'C', '16.'),
  (2020, 145, NULL, 'D', '18.'),
  (2020, 145, NULL, 'E', '20.'),
  (2020, 146, NULL, 'A', '30 ≤ b'),
  (2020, 146, NULL, 'B', '30 ≤ b ≤ 31,5'),
  (2020, 146, NULL, 'C', '30 ≤ b ≤ 33'),
  (2020, 146, NULL, 'D', '31,5 ≤ b ≤ 33'),
  (2020, 146, NULL, 'E', 'B ≤ 33'),
  (2020, 147, NULL, 'A', '![Alternativa A](/midia/enem/2020/q147/69c7e5f8-93ce-4ecd-8e44-ac7c28af96f2.webp)'),
  (2020, 147, NULL, 'B', '![Alternativa B](/midia/enem/2020/q147/f0b8be29-d7d6-419e-8c6b-0b87bc3d2335.webp)'),
  (2020, 147, NULL, 'C', '![Alternativa C](/midia/enem/2020/q147/f0df66d2-c7fe-423b-8513-79ade98380ae.webp)'),
  (2020, 147, NULL, 'D', '![Alternativa D](/midia/enem/2020/q147/12128e5e-c71c-4946-904b-156196ea62fd.webp)'),
  (2020, 147, NULL, 'E', '![Alternativa E](/midia/enem/2020/q147/0f541af7-0c49-4ce9-bfe8-de20e82ea2b7.webp)'),
  (2020, 148, NULL, 'A', '114 708.'),
  (2020, 148, NULL, 'B', '164 076.'),
  (2020, 148, NULL, 'C', '213 444.'),
  (2020, 148, NULL, 'D', '284 592.'),
  (2020, 148, NULL, 'E', '291 582.'),
  (2020, 149, NULL, 'A', '![Alternativa A](/midia/enem/2020/q149/2d21dea0-30c0-4149-80c4-e787a1ea4b0a.webp)'),
  (2020, 149, NULL, 'B', '![Alternativa B](/midia/enem/2020/q149/3da19e5d-4355-4e19-8ca2-f2350bd05c81.webp)'),
  (2020, 149, NULL, 'C', '![Alternativa C](/midia/enem/2020/q149/967ee169-6628-4c0b-b11d-52892773875f.webp)'),
  (2020, 149, NULL, 'D', '![Alternativa D](/midia/enem/2020/q149/86c3898b-ea61-4713-9f98-8f45bb6e81b7.webp)'),
  (2020, 149, NULL, 'E', '![Alternativa E](/midia/enem/2020/q149/4f3b7abd-f603-4692-9c84-7db33533c78c.webp)'),
  (2020, 150, NULL, 'A', '1.'),
  (2020, 150, NULL, 'B', '2.'),
  (2020, 150, NULL, 'C', '3.'),
  (2020, 150, NULL, 'D', '4.'),
  (2020, 150, NULL, 'E', '5.'),
  (2020, 151, NULL, 'A', '2 quadrados e 4 retângulos.'),
  (2020, 151, NULL, 'B', '1 retângulo e 4 triângulos isósceles.'),
  (2020, 151, NULL, 'C', '2 quadrados e 4 trapézios isósceles.'),
  (2020, 151, NULL, 'D', '1 quadrado, 3 retângulos e 2 trapézios retângulos.'),
  (2020, 151, NULL, 'E', '2 retângulos, 2 quadrados e 2 trapézios retângulos.'),
  (2020, 152, NULL, 'A', 'Y = 1,265x'),
  (2020, 152, NULL, 'B', 'Y = 1,250x'),
  (2020, 152, NULL, 'C', 'Y = 1,150x'),
  (2020, 152, NULL, 'D', 'Y = 1,125x'),
  (2020, 152, NULL, 'E', 'Y = x'),
  (2020, 153, NULL, 'A', 'Às segundas, quintas e sextas-feiras.'),
  (2020, 153, NULL, 'B', 'Às terças e quintas-feiras e aos sábados.'),
  (2020, 153, NULL, 'C', 'Às segundas, quartas e sextas-feiras.'),
  (2020, 153, NULL, 'D', 'Às terças, quartas e sextas-feiras.'),
  (2020, 153, NULL, 'E', 'Às terças e quartas-feiras e aos sábados.'),
  (2020, 154, NULL, 'A', '1,0 x 10-1'),
  (2020, 154, NULL, 'B', '1,0 x 10-3'),
  (2020, 154, NULL, 'C', '1,0 x 10-4'),
  (2020, 154, NULL, 'D', '1,0 x 10-6'),
  (2020, 154, NULL, 'E', '1,0 x 10-7'),
  (2020, 155, NULL, 'A', '![Alternativa A](/midia/enem/2020/q155/a5ad527d-b464-4305-bf0f-ea26a64a918e.webp)'),
  (2020, 155, NULL, 'B', '![Alternativa B](/midia/enem/2020/q155/e4dc8aff-576c-4a0b-8c94-34032a22579f.webp)'),
  (2020, 155, NULL, 'C', '![Alternativa C](/midia/enem/2020/q155/d93d2235-0dab-4fe1-bab4-2404d153f893.webp)'),
  (2020, 155, NULL, 'D', '![Alternativa D](/midia/enem/2020/q155/cc6d3cae-5262-44ea-8556-e2ce886bdda2.webp)'),
  (2020, 155, NULL, 'E', '![Alternativa E](/midia/enem/2020/q155/8fbc6313-98de-4749-9887-04d7816cb7f6.webp)'),
  (2020, 156, NULL, 'A', 'I'),
  (2020, 156, NULL, 'B', 'II'),
  (2020, 156, NULL, 'C', 'III'),
  (2020, 156, NULL, 'D', 'IV'),
  (2020, 156, NULL, 'E', 'V'),
  (2020, 157, NULL, 'A', '![Alternativa A](/midia/enem/2020/q157/11963c8b-6d88-40b5-b189-58c6ea572472.webp)'),
  (2020, 157, NULL, 'B', '![Alternativa B](/midia/enem/2020/q157/a3ce0158-40d5-4e6e-b25e-399f3cc4aef3.webp)'),
  (2020, 157, NULL, 'C', '![Alternativa C](/midia/enem/2020/q157/c97483d0-179e-4411-9ea7-d2e2a997439a.webp)'),
  (2020, 157, NULL, 'D', '![Alternativa D](/midia/enem/2020/q157/4e85053e-beba-4bc7-a878-b526b4ed5291.webp)'),
  (2020, 157, NULL, 'E', '![Alternativa E](/midia/enem/2020/q157/fab55269-3063-4362-b2e0-8bf56dfaf3e2.webp)'),
  (2020, 158, NULL, 'A', '4'),
  (2020, 158, NULL, 'B', '14'),
  (2020, 158, NULL, 'C', '17'),
  (2020, 158, NULL, 'D', '35'),
  (2020, 158, NULL, 'E', '48'),
  (2020, 159, NULL, 'A', 'A.'),
  (2020, 159, NULL, 'B', 'B.'),
  (2020, 159, NULL, 'C', 'C.'),
  (2020, 159, NULL, 'D', 'D.'),
  (2020, 159, NULL, 'E', 'E.'),
  (2020, 160, NULL, 'A', '13.'),
  (2020, 160, NULL, 'B', '14.'),
  (2020, 160, NULL, 'C', '17.'),
  (2020, 160, NULL, 'D', '18.'),
  (2020, 160, NULL, 'E', '21.'),
  (2020, 161, NULL, 'A', '![Alternativa A](/midia/enem/2020/q161/b1c014ca-a24a-413c-94fa-3a9738e43d15.webp)'),
  (2020, 161, NULL, 'B', '![Alternativa B](/midia/enem/2020/q161/82d66f6a-b63c-4dbe-aff4-db60a505a377.webp)'),
  (2020, 161, NULL, 'C', '![Alternativa C](/midia/enem/2020/q161/44c4f327-14d4-4977-aba5-fc772822fab0.webp)'),
  (2020, 161, NULL, 'D', '![Alternativa D](/midia/enem/2020/q161/88450c4c-cd06-4802-b378-c9fd4157e5d9.webp)'),
  (2020, 161, NULL, 'E', '![Alternativa E](/midia/enem/2020/q161/f2ebf7bd-9cea-4c0c-b51b-3ab66f0856b2.webp)'),
  (2020, 162, NULL, 'A', '1.'),
  (2020, 162, NULL, 'B', '2.'),
  (2020, 162, NULL, 'C', '3.'),
  (2020, 162, NULL, 'D', '4.'),
  (2020, 162, NULL, 'E', '5.'),
  (2020, 163, NULL, 'A', '![Alternativa A](/midia/enem/2020/q163/75af1ea2-c22d-4cdc-954a-2e3405bda3a4.webp)'),
  (2020, 163, NULL, 'B', '![Alternativa B](/midia/enem/2020/q163/2b88f67f-6135-45cc-b784-a8d530654d81.webp)'),
  (2020, 163, NULL, 'C', '![Alternativa C](/midia/enem/2020/q163/0f57a362-6c02-488c-8816-3ea8662979ba.webp)'),
  (2020, 163, NULL, 'D', '![Alternativa D](/midia/enem/2020/q163/d6537744-f3f3-46a2-b282-65bb82cf3ad4.webp)'),
  (2020, 163, NULL, 'E', '![Alternativa E](/midia/enem/2020/q163/a18fbd88-bdd0-4253-b707-a55e63714394.webp)'),
  (2020, 164, NULL, 'A', '5'),
  (2020, 164, NULL, 'B', '8'),
  (2020, 164, NULL, 'C', '10'),
  (2020, 164, NULL, 'D', '11'),
  (2020, 164, NULL, 'E', '13'),
  (2020, 165, NULL, 'A', '1,96'),
  (2020, 165, NULL, 'B', '1,98'),
  (2020, 165, NULL, 'C', '2,05'),
  (2020, 165, NULL, 'D', '2,06'),
  (2020, 165, NULL, 'E', '2,08'),
  (2020, 166, NULL, 'A', '![Alternativa A](/midia/enem/2020/q166/235d67a9-8f1e-49c2-8193-ce2399d4ab4c.webp)'),
  (2020, 166, NULL, 'B', '![Alternativa B](/midia/enem/2020/q166/2c4e5792-2a0c-4eb6-bbfa-4342fdc07977.webp)'),
  (2020, 166, NULL, 'C', '![Alternativa C](/midia/enem/2020/q166/6f1c120f-9e46-49ed-bd7e-41dc29be3b21.webp)'),
  (2020, 166, NULL, 'D', '![Alternativa D](/midia/enem/2020/q166/008dc49b-7aca-41ba-bc68-60b5683a35e2.webp)'),
  (2020, 166, NULL, 'E', '![Alternativa E](/midia/enem/2020/q166/e96561ab-4696-4165-bb85-dba7f6650dec.webp)'),
  (2020, 167, NULL, 'A', '15,0'),
  (2020, 167, NULL, 'B', '23,5'),
  (2020, 167, NULL, 'C', '30,0'),
  (2020, 167, NULL, 'D', '70,0'),
  (2020, 167, NULL, 'E', '76,5'),
  (2020, 168, NULL, 'A', '14.'),
  (2020, 168, NULL, 'B', '16.'),
  (2020, 168, NULL, 'C', '18.'),
  (2020, 168, NULL, 'D', '30.'),
  (2020, 168, NULL, 'E', '34.'),
  (2020, 169, NULL, 'A', '30.'),
  (2020, 169, NULL, 'B', '60.'),
  (2020, 169, NULL, 'C', '70.'),
  (2020, 169, NULL, 'D', '90.'),
  (2020, 169, NULL, 'E', '100.'),
  (2020, 170, NULL, 'A', '![Alternativa A](/midia/enem/2020/q170/80262705-c8d8-4938-b3f9-4e2d3221e530.webp)'),
  (2020, 170, NULL, 'B', '![Alternativa B](/midia/enem/2020/q170/1cb92205-9cf0-4d92-836d-964f17757a64.webp)'),
  (2020, 170, NULL, 'C', '![Alternativa C](/midia/enem/2020/q170/86d7f914-5ec5-4877-a793-0be80fae45ed.webp)'),
  (2020, 170, NULL, 'D', '![Alternativa D](/midia/enem/2020/q170/d0486bb1-a21f-4b8e-9362-5c7800a2a4b9.webp)'),
  (2020, 170, NULL, 'E', '![Alternativa E](/midia/enem/2020/q170/ffbeb7f2-cdbe-4f49-8acd-939a629ec5fc.webp)'),
  (2020, 171, NULL, 'A', '1.'),
  (2020, 171, NULL, 'B', '3.'),
  (2020, 171, NULL, 'C', '1 e 2.'),
  (2020, 171, NULL, 'D', '1 e 3.'),
  (2020, 171, NULL, 'E', '2 e 3.'),
  (2020, 172, NULL, 'A', '4,00.'),
  (2020, 172, NULL, 'B', '4,87.'),
  (2020, 172, NULL, 'C', '5,00.'),
  (2020, 172, NULL, 'D', '5,83.'),
  (2020, 172, NULL, 'E', '6,26.'),
  (2020, 173, NULL, 'A', '9.'),
  (2020, 173, NULL, 'B', '15.'),
  (2020, 173, NULL, 'C', '26.'),
  (2020, 173, NULL, 'D', '52.'),
  (2020, 173, NULL, 'E', '60.'),
  (2020, 174, NULL, 'A', '110.000'),
  (2020, 174, NULL, 'B', '104.000'),
  (2020, 174, NULL, 'C', '93.000'),
  (2020, 174, NULL, 'D', '92.000'),
  (2020, 174, NULL, 'E', '87.000'),
  (2020, 175, NULL, 'A', '![Alternativa A](/midia/enem/2020/q175/b3298ba7-589f-4ca3-a510-3cebdb9903cd.webp)'),
  (2020, 175, NULL, 'B', '![Alternativa B](/midia/enem/2020/q175/fdcc74b5-e93d-42c8-9cce-7e018e43eb67.webp)'),
  (2020, 175, NULL, 'C', '![Alternativa C](/midia/enem/2020/q175/8d380a8c-6b10-40a5-bafa-cfe75141c412.webp)'),
  (2020, 175, NULL, 'D', '![Alternativa D](/midia/enem/2020/q175/5c8b1402-d364-4c5f-beaa-559cb23d0891.webp)'),
  (2020, 175, NULL, 'E', '![Alternativa E](/midia/enem/2020/q175/f718a2fc-7a30-4e17-b4b3-28dfb028a6f5.webp)'),
  (2020, 176, NULL, 'A', '![Alternativa A](/midia/enem/2020/q176/12650113-adeb-44d9-bab9-5f322b12a945.webp)'),
  (2020, 176, NULL, 'B', '![Alternativa B](/midia/enem/2020/q176/0d5af792-b0f2-4d56-bb8f-263822707a1e.webp)'),
  (2020, 176, NULL, 'C', '![Alternativa C](/midia/enem/2020/q176/32d4ff53-fb72-426e-b6f1-4ecb7cca2855.webp)'),
  (2020, 176, NULL, 'D', '![Alternativa D](/midia/enem/2020/q176/80664cc4-530f-455b-83b9-2cc381ef7bec.webp)'),
  (2020, 176, NULL, 'E', '![Alternativa E](/midia/enem/2020/q176/4a0cbbd6-844f-445a-b758-4b01e2711e39.webp)'),
  (2020, 177, NULL, 'A', '![Alternativa A](/midia/enem/2020/q177/2a3a5b2b-7a9e-40a9-90d0-ed34e630fb4c.webp)'),
  (2020, 177, NULL, 'B', '![Alternativa B](/midia/enem/2020/q177/2936adf7-c7d7-41f8-9eb4-3aca045da1a7.webp)'),
  (2020, 177, NULL, 'C', '![Alternativa C](/midia/enem/2020/q177/e7ee9d94-a985-4e88-9bb2-e4583cef4d23.webp)'),
  (2020, 177, NULL, 'D', '![Alternativa D](/midia/enem/2020/q177/c14a7589-de74-41cd-a1d8-6117b0ac0909.webp)'),
  (2020, 177, NULL, 'E', '![Alternativa E](/midia/enem/2020/q177/9d34c268-f0e2-4b2b-8bcd-a8896ba52ea0.webp)'),
  (2020, 178, NULL, 'A', 'I.'),
  (2020, 178, NULL, 'B', 'II.'),
  (2020, 178, NULL, 'C', 'III.'),
  (2020, 178, NULL, 'D', 'IV.'),
  (2020, 178, NULL, 'E', 'V.'),
  (2020, 179, NULL, 'A', '4 301'),
  (2020, 179, NULL, 'B', '1 500'),
  (2020, 179, NULL, 'C', '930'),
  (2020, 179, NULL, 'D', '267'),
  (2020, 179, NULL, 'E', '93'),
  (2020, 180, NULL, 'A', 'X.'),
  (2020, 180, NULL, 'B', 'Y.'),
  (2020, 180, NULL, 'C', 'Z.'),
  (2020, 180, NULL, 'D', 'W.'),
  (2020, 180, NULL, 'E', 'T.')
) AS v(ano, numero, lingua, letra, texto)
JOIN questao q ON q.ano = v.ano AND q.numero = v.numero AND q.lingua_estrangeira IS NOT DISTINCT FROM v.lingua
ON CONFLICT DO NOTHING;

-- Conferência: a migration falha (e é desfeita) se alguma linha não encontrou suas chaves.
DO $$
DECLARE
  total_questoes integer := (SELECT COUNT(*) FROM questao WHERE ano = 2020);
  total_alternativas integer := (SELECT COUNT(*) FROM alternativa al JOIN questao q ON q.id = al.questao_id WHERE q.ano = 2020);
BEGIN
  IF total_questoes <> 180 OR total_alternativas <> 900 THEN
    RAISE EXCEPTION 'Carga do ENEM 2020 incompleta: % questões e % alternativas (esperado: 180 e 900)',
      total_questoes, total_alternativas;
  END IF;
END $$;
