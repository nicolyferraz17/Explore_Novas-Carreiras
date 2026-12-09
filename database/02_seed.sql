/* =====================================================================
   Trilhas de Carreira - Script 02: carga inicial (PostgreSQL)
   Fonte: "Trilhas de Carreira - Relacao das trilhas.xlsx" (aba Base, gerada
   da Planilha_Mor_1) + "Planilha Mor":
     - responsabilidades: coluna "Atividade e Responsabilidade" (aba Folha 1 - Sem form)
     - requisitos e indicadores: aba Folha 1 - Sem form
     - competências: aba Folha 1
   - Áreas do mapa: Lojas e Unidades (antiga Operações) e Negócios
     (antiga Operações Assistência + Ceven).
   - Só entram os cargos que já estão em uma trilha (RN01).
   - A ordem dos cargos em cada trilha é proposta e precisa de validação do RH.
   - Idempotente: pode rodar de novo; áreas e textos dos cargos são atualizados.
   ===================================================================== */
BEGIN;

-- Áreas
INSERT INTO trilhas.area (id, nome, ordem) VALUES
  (2, 'Lojas e Unidades', 1),
  (1, 'Negócios', 2)
ON CONFLICT (id) DO UPDATE SET nome = EXCLUDED.nome, ordem = EXCLUDED.ordem;

-- Cargos (salario_base é restrito: nunca sai pela API)
INSERT INTO trilhas.cargo (id, area_id, nome, setor, lideranca, codigo_cbo, salario_base, missao, responsabilidades, requisitos, competencias, indicadores) VALUES
  (1, 1, 'Agente de Televendas', 'Televendas', false, '422320', 1736.00,
   'Atuar na Central de Vendas com foco em compreender as necessidades do consumidor final, oferecendo soluções e proposta de valor que impulsionem as vendas, fortaleçam o relacionamento com nossos clientes e consolidem nossa empresa como referência no mercado.',
   'Auxiliar na resolução de problemas de clientes e potenciais clientes, seguindo os procedimentos estabelecidos. Apoiar a gestão em atividades de baixa complexidade, contribuindo para o fluxo de trabalho da equipe e garantindo a execução de tarefas administrativas quando necessário. Manter registros precisos de todas as interações com clientes, atualizando informações de contato e registrando detalhes relevantes sobre reclamações, solicitações ou feedbacks. Analisar e avaliar as questões levantadas pelos clientes e fornecer o tratamento adequado, buscando soluções rápidas e satisfatórias para cada situação. Colaborar com diferentes áreas da empresa para resolver problemas, identificar melhorias e aprimorar processos que impactam diretamente a experiência do cliente. Trabalhar para alcançar metas individuais e da equipe relacionadas à satisfação do cliente e reforçando o compromisso com a excelência no relacionamento. Executar outras atividades correlatas.',
   '• Ensino Médio completo;
• Boa comunicação verbal e escrita, com domínio da língua portuguesa;
• Desejável experiência na área de vendas',
   '• Boa comunicação verbal e escrita;
• Empatia e escuta ativa;
• Foco em resultados e metas;
• Proatividade e iniciativa;
• Comprometimento com a satisfação do cliente;
• Resiliência diante de desafios e objeções',
   'Faturamento. Positivação de clientes.Crescimento da base comprante de clientes.'),
  (2, 1, 'Consultor Comercial', 'Relacionamento', false, '521110', 2217.00,
   'Responsável por identificar oportunidades de negócios, prospectar clientes, negociar e vender produtos ou serviços, garantindo a satisfação e fidelização dos clientes. Atua como um intermediário entre a empresa e o mercado, contribuindo para o alcance de metas e para o crescimento sustentável do negócio.',
   'Prospectar novos clientes e oportunidades de negócio. Negociar condições comerciais, como preços e prazos. Apresentar produtos ou serviços de forma convincente aos clientes. Acompanhar o cliente durante o processo de compra e pós-venda. Fidelizar clientes e manter relacionamento contínuo. Analisar o mercado e a concorrência para identificar oportunidades. Cumprir metas e indicadores de desempenho estabelecidos. Executar outras atividades correlatas.',
   '• Ensino Médio Completo;
• Desejável Conhecimento em Técnicas de Vendas e Negociação;
• Domínio de estratégias de vendas, abordagem e fechamento;
• Habilidade em trabalhar com metas comerciais;
• Domínio de Pacote Office e Ferramentas Digitais.',
   '• Atendimento ao Cliente;
• Comunicação;
• Foco em Resultados;
• Resolução de Problemas;
• Habilidades de Vendas.',
   'Faturamento. Prospecção de novos clientes. Prospecção de Clientes. Venda. PósVenda e Suporte. Positivação'),
  (3, 1, 'Supervisor de Vendas', 'Vendas', true, '520110', 2474.00,
   'O objetivo final do cargo é supervisionar a equipe, gerenciar as pessoas e processo de vendas, a fim de comercializar os produtos Autoglass e serviços no mercado de reposição de vidros automotivos, buscando rentabilidade e crescimento no faturamento.',
   'Garantir a execução do planejamento comercial diário, semanal e mensal. Acompanhar indicadores de vendas, produtividade, devoluções e rentabilidade. Desenvolver e implementar estratégias e campanhas comerciais para incremento de resultados. Liderar, motivar e desenvolver a equipe de vendas, promovendo feedbacks e treinamentos contínuos. Realizar reuniões periódicas com a equipe, assegurando alinhamento e engajamento com as metas. Monitorar o mercado e a concorrência, identificando oportunidades de expansão e ajustes estratégicos. Gerir rotinas administrativas da equipe, como ponto, férias e relatórios operacionais. Analisar resultados e propor planos de ação corretivos e preventivos. Garantir a padronização e eficiência dos processos comerciais e operacionais. Atuar de forma integrada com outras áreas para assegurar a execução eficaz das estratégias de vendas. Realizar atividades correlatas.',
   '• Ensino Superior completo ou em andamento;
• Gestão de equipes e liderança;
• Conhecimento intermediário em pacote office;',
   '• Planejamento e execução de estratégias comerciais;
• Acompanhamento de indicadores e metas;
• Liderança orientada a resultados;
• Capacidade analítica e tomada de decisão;
• Foco em metas e proatividade;
• Visão estratégica para o negócio.',
   'Faturamento total. Positivação de Clientes. % de devolução. Produtividade da equipe. Conversão de Clientes.NPS.'),
  (4, 1, 'Gerente de Vendas', 'Relacionamento', true, '142320', 2217.00,
   'Gerir de forma estratégica a área de vendas, definindo diretrizes, políticas e metas que assegurem o crescimento sustentável do negócio. Liderar coordenadores gerais e garantir o alinhamento das estratégias comerciais com os objetivos corporativos, impulsionando resultados e promovendo a excelência operacional e de relacionamento com o cliente.',
   'Definir estratégias e políticas comerciais alinhadas ao planejamento da empresa. Estabelecer metas de faturamento, rentabilidade e expansão, acompanhando sua execução por todas as equipes de vendas. Realizar análises de desempenho e mercado para identificar oportunidades e riscos. Liderar e orientar coordenadores gerais, garantindo coesão e foco nas prioridades estratégicas. Tomar decisões sobre precificação, margens e condições comerciais, assegurando competitividade e sustentabilidade. Fomentar o desenvolvimento das lideranças da área e a cultura de alta performance. Representar a área comercial em comitês, reuniões estratégicas e projetos corporativos. Realizar atividades correlatas.',
   '• Ensino Superior em andamento ou finalizado em Administração ou áreas afins;
• Experiencia com Gestão de Pessoas e Processos;
• Experiência com Área Comercial;
• Experiência com ferramentas de Planejamento;
• Conhecimento intermediário ou avançado em Excel.',
   '• Liderança e gestão de pessoas;
• Comunicação clara e assertiva;
• Visão estratégica e foco em resultados;
• Capacidade analítica e tomada de decisão;
• Proatividade e resiliência.',
   'Faturamento geral dos segmentos de atuação.Faturamento por agrupamento de produtos dos segmentos. MKP.Indicadores de desempenho por segmentos. NPS geral do segmento. Indicadores de devolução. Indicador de representatividade em vendas web. CMV e controle de despesas operacionais de vendas. Indicadores de vendas web autônoma.'),
  (5, 1, 'Gerente Executivo de Vendas', 'Ceven', true, '142320', 3446.00,
   'Gerir a área comercial, garantindo a execução do planejamento estratégico, o alcance de metas e o desenvolvimento das lideranças, integrando processos e promovendo inovação contínua; assegurar desempenho sustentável e excelência na experiência do cliente, alinhado ao norte estratégico do grupo e com reporte à alta liderança.',
   'Gerenciar equipes, assegurando a execução de metas e a consistência dos resultados. Promover o alinhamento estratégico das equipes com os objetivos corporativos. Definir metas de resultados para a área, garantindo a execução eficaz das estratégias estabelecidas. Implantar e cultivar a inovação, buscando melhoria contínua nos processos e resultados. Estabelecer objetivos estratégicos para a área, com foco no crescimento e desenvolvimento sustentável. Desenvolver e implementar planos de crescimento e sucessão para as lideranças da área. Garantir a integração dos processos administrativos e comerciais, promovendo sinergia entre as equipes. Reportar resultados e análises à Vice-Presidência, oferecendo suporte nas decisões estratégicas. Estabelecer e manter relacionamento com os demais gerentes, Vice-Presidência e Presidência do grupo. Executar atividades correlatas.',
   'Gerenciar equipes, assegurando a execução de metas e a consistência dos resultados;
Promover o alinhamento estratégico das equipes com os objetivos corporativos;
Definir metas de resultados para a área, garantindo a execução eficaz das estratégias estabelecidas;
Implantar e cultivar a inovação, buscando melhoria contínua nos processos e resultados;
Estabelecer objetivos estratégicos para a área, com foco no crescimento e desenvolvimento sustentável;
Desenvolver e implementar planos de crescimento e sucessão para as lideranças da área;
Garantir a integração dos processos administrativos e comerciais, promovendo sinergia entre as equipes;
Reportar resultados e análises à Vice-Presidência, oferecendo suporte nas decisões estratégicas;
Estabelecer e manter relacionamento com os demais gerentes, Vice-Presidência e Presidência do grupo;
Executar atividades correlatas.',
   'Liderança e influência;
 Pensamento estratégico;
 Comunicação clara e inspiradora;
 Foco em resultado e performance;
 Planejamento e organização;
 Desenvolvimento de pessoas.
 Tomada de decisão;
 Inovação e melhoria',
   'Faturamento geral dos segmentos de atuação.Faturamento por agrupamento de produtos dos segmentos. MKP.Indicadores de desempenho por segmentos. NPS geral do segmento. Indicadores de devolução. Indicador de representatividade em vendas web. CMV e controle de despesas operacionais de vendas. Indicadores de vendas web autônoma.'),
  (6, 1, 'Agente de Atendimento', 'Atendimento', false, '422315', 1918.00,
   'Prestar atendimento telefônico aos clientes, registrando abertura e posicionamento de atendimento, solucionando dúvidas, registrando informações, sendo resolutivo e garantindo a satisfação do cliente. Atua como a primeira linha de contato da empresa, sendo responsável por construir e manter um relacionamento positivo com os clientes.',
   'Prestar um atendimento de qualidade, humanizado, atendendo a necessidade do cliente, tanto no primeiro contato para abertura quanto para um posicionamento. Receber e atender ligações de clientes, oferecendo suporte e informações sobre produtos e serviços da Maxpar. Interagir com áreas pares visando a solução  atendimento. Atingir as metas estabelecidas pela empresa em relação aos indicadores de desempenho. Manter-se atualizado sobre os produtos e serviços das CIAs e processos da empresa. Registrar todas as interações com os clientes em sistema próprio, garantindo a precisão e a atualização das informações. Identificar, analisar e solucionar problemas dos clientes de forma eficiente e eficaz, buscando sempre a melhor solução. Acompanhar resultados diários. Entre outras atividades pertinentes ao cargo. Executar outras atividades correlatas.',
   '• Formação: Ensino Médio Completo.
• Diferencial: Experiência em Call Center e/ou atendimento ao cliente.
• Desejável: Disponibilidade de horários.
• Conhecimento básico em ferramentas do pacote Office.',
   '• Comunicação humanizada;
• Planejamento;
• Foco em Resultados;
• Inteligência emocional;
• Foco no cliente.',
   'TMA. Aderência. Absenteísmo. Reparo. Serviço móvel. NPS. Resolutividade. Monitoria. Transferência pesquisa. Reclamação. Web'),
  (7, 1, 'Líder Equipe Atendimento I', 'Atendimento', true, '420135', 3544.00,
   'Responsável por garantir a excelência no atendimento ao cliente por meio da supervisão direta da equipe de atendimento voz, promovendo soluções ágeis e assegurando o cumprimento das metas operacionais e dos padrões de qualidade.',
   'Monitorar as metas diárias e o desempenho da equipe. Sugerir ações para engajar o time no alcance dos indicadores operacionais. Executar a gestão da equipe, incluindo feedbacks, PDI com registro no HCM, controle de ponto e férias. Acompanhar o fluxo de chamadas, dados do CMS, WFM, QM, Tableau e o cumprimento das pausas e da jornada de trabalho dos agentes. Contribuir com o aperfeiçoamento de processos e recursos que gerem ganhos em qualidade e produtividade, com base em análise de dados. Ter pleno domínio dos indicadores da área e apresentar diagnósticos claros sobre eventuais desvios de desempenho. Executar outras atividades correlatas.',
   '• Formação: Desejável Graduação completa em Administração ou áreas afins;
• Necessário: Experiência prévia em atendimento ao cliente e/ou liderança de equipes.
• Conhecimento básico em ferramentas de CRM e pacote Office.
• Habilidade para lidar com métricas de atendimento, como TMA, NPS e SLA.',
   'Comunicação assertiva.
 Capacidade de resolução de conflitos.
 Liderança orientada para resultados.
 Organização e planejamento.',
   'TMA. Aderência. Absenteísmo. Reparo. Serviço móvel. NPS. Resolutividade. Monitoria. Transferência pesquisa. Reclamação. WEB'),
  (8, 1, 'Líder Equipe Atendimento II', 'Atendimento', true, '420135', 4186.00,
   'Responsável por liderar equipe de atendimento por meio da gestão segmentada de áreas, promovendo o desenvolvimento da equipe e alinhando a operação aos objetivos organizacionais, garantindo resultados sustentáveis e a melhoria contínua da experiência do cliente.',
   'Atuação principal liderando ilhas exclusivas. Propor projetos para melhoria dos nossos processos (análise de dados). Realizar Gestão da Equipe (Feedback, e PDI com registro no HCM, Gestão do Ponto e Férias). Identificar, acompanhar e desenvolver talentos e potenciais. Aperfeiçoar processos e recursos que visem ganhos de qualidade e produtividade. (análise de dados). Ter total domínio sobre os indicadores da área, e entregar um diagnóstico sobre os indicadores não atingidos. Realizar atividades correlatas, de acordo com orientação do gestor. Executar outras atividades correlatas.',
   '• Formação: Desejável Graduação completa em Administração ou áreas afins.
• Necessário: Experiência consolidada em liderança de equipes de atendimento.
• Conhecimento avançado em ferramentas de CRM, análise de dados e indicadores de performance.
• Habilidade em gestão de projetos e desenvolvimento de pessoas.',
   'Visão estratégica e sistêmica.
 Alta capacidade de liderança e influência.
 Gestão de tempo e definição de prioridades.
 Capacidade de análise crítica e tomada de decisão.',
   'TMA. Aderência. Absenteísmo. Reparo. NPS. Resolutividade. Monitoria. Transferência pesquisa. Reclamação. Indicadores referente as ilhas exclusivas, como indicadores de sinistro e/ou whatsapp'),
  (9, 1, 'Supervisor de Atendimento I', 'Atendimento', true, '420135', 5435.00,
   'Responsável por supervisionar equipes de call center, direcionar a liderança da área com questões operacionais e evolutivas, controlar os indicadores e garantir o funcionamento efetivo da operação.',
   'Assegurar o cumprimento das metas pré-estabelecidas, apoiando os líderes no alcance dos resultados. Supervisionar a área, acompanhando indicadores e a performance dos times. Definir metas individuais e coletivas alinhadas aos objetivos da operação. Conduzir processos de contratação e integração de novos colaboradores. Direcionar as equipes por meio de orientações claras e feedbacks estruturados. Identificar e implementar oportunidades de melhoria nos processos operacionais. Avaliar o desempenho dos times com base nas métricas da área. Manter a gerência atualizada sobre ocorrências relevantes ou desvios de rota. Elaborar e apresentar relatórios mensais e anuais de desempenho da equipe. Executar outras atividades correlatas.',
   '• Desejável Graduação em Administração, Engenharia de produção ou áreas afins;
• Experiência em liderança;
• Conhecimento prático de Office.',
   'Liderança
 Negociação
 Relacionamento Interpessoal
 Comunicação assertiva
 Foco em Resultado',
   'TMA. Absenteísmo. Jornada de Atendimento ao Cliente. Aderência. Monitoria. Reclamação. NPS. Reparo. Resolutividade'),
  (10, 1, 'Supervisor de Atendimento II', 'Atendimento', true, '420135', 5435.00,
   'Responsável por supervisionar a operação com maior autonomia, garantindo a performance dos times, otimizando processos e apoiando a liderança no alcance dos resultados estratégicos com foco em qualidade, produtividade e evolução contínua.',
   'Garantir a entrega dos resultados das metas pré estabelecidas, apoiando o time de líderes ao alcance dos resultados. Realizar a coordenação da área, acompanhando os times e indicadores. Criar metas para colaboradores e equipes. Contratar e integrar novos funcionários. Orientar equipes e dar feedbacks. Otimizar processos. Avaliar desempenho dos times com as métricas da área. Manter a gerência informada sobre qualquer tipo de problema. Apresentar resultados mensais/anuais e relatórios de desempenho. Executar outras atividades correlatas.',
   '• Desejável Graduação em Administração, Engenharia de produção ou áreas afins;
• Experiência com liderança;
• Conhecimento prático de Office.',
   'Liderança
 Negociação
 Relacionamento Interpessoal
 Comunicação assertiva
 Foco em Resultado',
   'CMS. TMA. Absenteísmo. Jornada de Atendimento ao Cliente. Aderência. Monitoria. Reclamação. NPS. Reparo. Resolutividade'),
  (11, 1, 'Coordenador de Atendimento', 'Atendimento', true, '420135', 6377.00,
   'Coordenar a área da Central de Atendimento com excelência, garantindo a qualidade, entrega dos níveis de serviços contratados pelos clientes e buscar a inovação e melhoria contínua nos processos om o objetivo de obter eficiência operacional.',
   'Coordenar a equipe, promovendo o desenvolvimento dos colaboradores por meio de feedbacks, PDI e avaliações de desempenho. Engajar o time nas ações estratégicas da operação. Cumprir as atividades definidas pela gerência conforme rotina estabelecida ¿ Painel de Performance. Monitorar e incentivar o time no alcance das metas estipuladas. Responder e-mails e demandas comerciais de forma ágil e clara. Colaborar com a equipe nas campanhas e ações do departamento. Oferecer suporte às dúvidas e solicitações dos liderados, sendo referência nos assuntos relacionados à equipe. Coordenar as atividades da equipe, garantindo prazos, qualidade, produtividade e controle de custos. Responder aos apontamentos enviados pelas áreas de monitoria, control desk e relacionamento com cliente. Estabelecer e fortalecer o relacionamento comercial com as seguradoras. Executar outras atividades correlatas.',
   '• Desejável nível superior completo e pós graduação em áreas correlatas;
• Experiência com liderança;
• Domínio de negociação.',
   '• Liderança
• Negociação
• Tomada de decisão
• Comunicação assertiva
• Foco em Resultado
• Resolutividade',
   'CMS. TMA. Absenteísmo.Aderência. Monitoria. Reclamação. NPS. Reparo. Resolutividade.'),
  (12, 1, 'Assistente de Sinistro', 'Sinistro', false, '351720', 3262.00,
   'Assegurar o suporte operacional aos processos de sinistro, realizando tratativas administrativas, atualizações e acompanhamentos de Ordens de Serviço, contribuindo para a agilidade dos atendimentos, a conformidade dos processos e a qualidade da experiência do cliente.',
   'Negociar peças de veículos de baixo valor, conforme classificação da área, com a rede credenciada e concessionárias. Tratar com urgência os atendimentos dos clientes com objetivo de evitar reclamações. Contribuir com a identificação de problemas da área e apoiar na solução. Inovar e melhorar os processos. Fazer contatos telefônicos com segurados e corretores sempre que necessário. Apoiar as áreas de staff na resolução de problemas nos atendimentos sempre que acionados. Atuar na regulação dos sinistros para evitar fraudes. Executar outras atividades correlatas.',
   '• Formação: Desejável Ensino superior em andamento
• Excel para interpretação de indicadores e noções de custos/precificação.
• Desejável experiência em negociação e atendimento ao cliente',
   '• Organização;
• Atenção aos detalhes;
• Comunicação clara e objetiva;
• Agilidade operacional;
• Capacidade analítica;
• Trabalho em equipe;
• Proatividade.',
   'Produtividade;'),
  (13, 1, 'Analista de Sinistro I', 'Sinistro', false, '351710', 2635.00,
   'Responsável por contribuir para a solução dos sinistros de veículos segurados, realizando a análise e negociação de peças e ordens de serviço de baixo valor, conforme classificação da área, junto à rede credenciada e concessionárias, assegurando agilidade, qualidade no atendimento e adequação dos custos.',
   'Auxiliar na negociação das peças de veículos de baixo valor, conforme classificação da área, com a rede credenciada e concessionárias. Atuar no atendimento inicial ao cliente e apoio na resolução de problemas simples. Contribuir com a identificação de problemas da área e apoiar na solução. Sugerir melhorias para os processos da área. Fazer contatos telefônicos com segurados e corretores sempre que necessário. Apoiar as áreas de staff na resolução de problemas nos atendimentos sempre que acionados. Atuar na regulação dos sinistros para evitar fraudes. Realizar demais atividades correlatas ao cargo.',
   '• Formação: Ensino superior em andamento
• Experiência: Vivência em processos de análise, operações de sinistros ou assistência automotiva.
• Conhecimento: Excel para interpretação de indicadores e noções de custos/precificação.',
   'Comunicação assertiva;
 Poder de negociação;
 Relacionamento interpessoal;
 Organização;
 Orientação por metas.',
   'Quantidade de chamados atendidos.'),
  (14, 1, 'Analista de Sinistro II', 'Sinistro', false, '351710', 2208.00,
   'Responsável por solucionar os problemas de veículos segurados através da negociação de ordens de serviços de valor médio, conforme classificação da área, com a rede credenciada e concessionárias no menor tempo, com a melhor qualidade e a um custo adequado.',
   'Negociar peças de veículos de médio valor, conforme classificação da área, com a rede credenciada e concessionárias. Tratar com urgência os atendimentos dos clientes com objetivo de evitar reclamações. Contribuir com a identificação de problemas da área e apoiar na solução. Sugerir melhorias para os processos da área. Fazer contatos telefônicos com segurados e corretores sempre que necessário. Apoiar as áreas de staff na resolução de problemas nos atendimentos sempre que acionados. Atuar na regulação dos sinistros para evitar fraudes. Realizar demais atividades correlatas ao cargo.',
   '• Formação: Desejável Graduação completa ou em Administração, Engenharia de produção ou áreas afins;
• Diferencial: Experiência em negociação e atendimento ao cliente.',
   'Comunicação assertiva;
 Poder de negociação;
 Relacionamento interpessoal;
 Organização;
 Orientação por metas.',
   'Custo médio de sinistro. Contato com o cliente. % de fornecimento e atacado/sinistro. Reparo. NPS. Resolutividade. MVR. Absenteísmo. Procedência. Produtividade. Auditoria'),
  (15, 1, 'Analista de Sinistro III', 'Sinistro', false, '351710', 2208.00,
   'Responsável por solucionar os problemas de veículos segurados através da negociação de ordens de serviços de médio/alto valor, conforme classificação da área, com a rede credenciada e concessionárias no menor tempo, com a melhor qualidade e a um custo adequado.',
   'Negociar peças de veículos de médio/alto valor, conforme classificação da área, com a rede credenciada e concessionárias. Atuar com máxima urgência e autonomia para evitar impactos no atendimento ao cliente. Trabalhar proativamente na identificação e solução de problemas complexos da área. Propor inovações e melhorias operacionais. Realizar contatos estratégicos com segurados e corretores. Apoiar as áreas de staff na resolução de problemas nos atendimentos sempre que acionados. Atuar com autonomia na regulação dos sinistros para evitar fraudes. Realizar demais atividades correlatas ao cargo.',
   '• Formação: Desejável Graduação completa em Administração, Engenharia de produção ou áreas afins;
• Alto domínio em negociação e atendimento ao cliente.',
   'Comunicação assertiva;
 Poder de negociação;
 Relacionamento interpessoal;
 Organização;
 Orientação por metas.',
   'Custo médio de sinistro. % de fornecimento e atacado/sinistro. NPS. Resolutividade. MVR. Absenteísmo. Procedência. Produtividade. Auditoria.'),
  (16, 1, 'Analista de Sinistro IV', 'Sinistro', false, '351710', 2208.00,
   'Ser o responsável por solucionar os problemas de veículos segurados através da negociação de ordens de serviços de alto valor, conforme classificação da área, com todos os credenciados e concessionárias no menor tempo, com a melhor qualidade e a um custo adequado.',
   'Negociar peças de veículos de médio/alto valor, conforme classificação da área, com a rede credenciada e concessionárias. Atuar com máxima urgência e autonomia para evitar impactos no atendimento ao cliente. Trabalhar proativamente na identificação e solução de problemas complexos da área. Propor inovações e melhorias operacionais. Manter contato com clientes e corretores em situações estratégicas. Apoiar as áreas de staff na resolução de problemas nos atendimentos sempre que acionados. Assegurar a regulação de sinistros com foco em prevenção de fraudes e redução de custos. Realizar demais atividades correlatas ao cargo.',
   '• Formação: Desejável Graduação completa em Administração, Engenharia de produção ou áreas afins;
• Alto domínio em negociação e atendimento ao cliente.',
   'Comunicação assertiva;
 Poder de negociação;
 Relacionamento interpessoal;
 Organização;
 Orientação por metas.',
   'Custo médio de sinistro. % de fornecimento e atacado/sinistro. Reparo. NPS. Resolutividade. MVR. Absenteísmo. Procedência. Produtividade. Auditoria'),
  (17, 1, 'Líder de Sinistro I', 'Sinistro', true, '410105', 2208.00,
   'Garantir o acompanhamento das encomendas em Rede Credenciada/Própria e follow-up com o cliente, reportando sobre o status do seu atendimento. Inspirar e desenvolver a equipe de Focais, alinhando suas ações às metas estabelecidas, contribuindo para o crescimento sustentável da empresa.',
   'Atuar na liderança da equipe, sendo responsável pelo desenvolvimento dos liderados por meio de feedback, PDI e avaliação de desempenho. Envolver a equipe nas ações estratégicas da operação. Executar as atividades definidas pela coordenação conforme rotina programada - Painel de Performance. Acompanhar e estimular a equipe para o cumprimento das metas estipuladas. Realizar o retorno dos e-mails e contatos comerciais. Atuar junto a equipe nas campanhas e ações do departamento. Atuar como principal suporte a dúvidas e solicitações dos liderados e assuntos referente aos mesmos. Atuar no controle e atividades da equipe, prezando pelo prazo, qualidade, produtividade e custo adequado. Dar retorno aos apontamentos enviados pelas equipes de monitoria, control desk e relacionamento com cliente. Outras atividades correlatas. Executar outras atividades correlatas.',
   '• Formação: Superior completo em Administração ou áreas correlatas;
• Diferencial: Pós Graduação em áreas correlatas.',
   'Liderança
   Negociação
   Relacionamento Interpessoal
   Comunicação
   Foco em Resultado',
   'Acuracidade de saldo de estoque'),
  (18, 1, 'Líder de Sinistro II', 'Sinistro', true, '410105', 2208.00,
   'Conduzir equipes multidisciplinares que atendem seguradoras e afinidades de menor complexidade, considerando o processo completo de central de atendimento e sinistro, que tenham como atividade fim o atendimento ao cliente, liberação do serviço e negociação de peças e/ou serviços, sempre com excelência, garantindo a qualidade, custo, inovação e eficiência operacional.',
   'Atuar na liderança da equipe, sendo responsável pelo desenvolvimento dos liderados por meio de feedback, PDI e avaliação de desempenho. Envolver a equipe nas ações estratégicas da operação. Executar as atividades definidas pela gerência conforme rotina programada - Painel de Performance. Acompanhar e estimular a equipe para o cumprimento das metas estipuladas. Realizar o retorno dos e-mails e contatos comerciais. Atuar junto a equipe nas campanhas e ações do departamento. Atuar como principal suporte a dúvidas e solicitações dos liderados e assuntos referente aos mesmos. Atuar no controle e atividades da equipe, prezando pelo prazo, qualidade, produtividade e custo adequado. Dar retorno aos apontamentos enviados pelas equipes de monitoria, control desk e relacionamento com cliente. Executar outras atividades correlatas.',
   '• Formação: Superior completo em Administração ou áreas correlatas;
• Diferencial: Pós Graduação em áreas correlatas.',
   'Liderança
   Negociação
   Relacionamento Interpessoal
   Comunicação
   Foco em Resultado',
   'Acuracidade de saldo de estoque'),
  (19, 1, 'Líder de Sinistro III', 'Sinistro', true, '410105', 2208.00,
   'Conduzir equipes de sinistro que atendem seguradoras, considerando o processo da área, que tenham como atividade fim a negociação de peças e/ou serviços, sempre com excelência, garantindo a qualidade, custo, inovação e eficiência operacional.',
   'Atuar na liderança da equipe, sendo responsável pelo desenvolvimento dos liderados por meio de feedback, PDI e avaliação de desempenho. Envolver a equipe nas ações estratégicas da operação. Executar as atividades definidas pela gerência conforme rotina programada - Painel de Performance. Acompanhar e estimular a equipe para o cumprimento das metas estipuladas. Realizar o retorno dos e-mails e contatos comerciais. Atuar junto a equipe nas campanhas e ações do departamento. Atuar como principal suporte a dúvidas e solicitações dos liderados e assuntos referente aos mesmos. Atuar no controle e atividades da equipe, prezando pelo prazo, qualidade, produtividade e custo adequado. Dar retorno aos apontamentos enviados pelas equipes de monitoria, control desk e relacionamento com cliente. Outras atividades correlatas. Executar outras atividades correlatas.',
   '• Formação: Superior completo em Administração ou áreas correlatas;
• Diferencial: Pós Graduação em áreas correlatas.',
   'Liderança
   Negociação
   Relacionamento Interpessoal
   Comunicação
   Foco em Resultado',
   'Acuracidade de saldo de estoque'),
  (20, 1, 'Líder de Sinistro IV', 'Sinistro', true, '410105', 2208.00,
   'Conduzir equipes de sinistro que atendem seguradoras, considerando o processo da área, que tenham como atividade fim a negociação de peças e/ou serviços, sempre com excelência, garantindo a qualidade, custo, inovação e eficiência operacional. E, ainda, garantir a sustentação do relacionamento comercial com as companhias de seguro que são clientes.',
   'Atuar na liderança da equipe, sendo responsável pelo desenvolvimento dos liderados por meio de feedback, PDI e avaliação de desempenho. Envolver a equipe nas ações estratégicas da operação. Executar as atividades definidas pela gerência conforme rotina programada - Painel de Performance. Acompanhar e estimular a equipe para o cumprimento das metas estipuladas. Realizar o retorno dos e-mails e contatos comerciais. Atuar junto a equipe nas campanhas e ações do departamento. Atuar como principal suporte a dúvidas e solicitações dos liderados e assuntos referente aos mesmos. Atuar no controle e atividades da equipe, prezando pelo prazo, qualidade, produtividade e custo adequado. Dar retorno aos apontamentos enviados pelas equipes de monitoria, control desk e relacionamento com cliente. Criar e manter relacionamento comercial com as seguradoras. Executar outras atividades correlatas.',
   '• Formação: Superior completo em Administração ou áreas correlatas;
• Diferencial: Pós Graduação em áreas correlatas.',
   'Liderança
   Negociação
   Relacionamento Interpessoal
   Comunicação
   Foco em Resultado',
   'Acuracidade de saldo de estoque'),
  (21, 1, 'Supervisor de Sinistro', 'Sinistro', true, '410105', 2817.00,
   'Supervisionar a área de Sinistro com excelência, garantindo a qualidade, inovação, eficiência e o custo. Inspirar e desenvolver as equipes de Líderes de Sinistro, alinhando suas ações às metas e diretrizes do departamento.',
   'Supervisionar o time de Líderes, gerando desenvolvimento e crescimento por meio de feedback, PDI e avaliação de desempenho, a fim de garantir o atingimento das metas estabelecidas. Envolver o time nas ações estratégicas da operação. Executar as atividades definidas pela gerência conforme rotina programada - Painel de Performance. Acompanhar e estimular a equipe para o cumprimento das metas estipuladas. Realizar o retorno dos e-mails e contatos comerciais. Atuar junto às equipes nas campanhas e ações do departamento. Atuar como principal suporte a dúvidas e solicitações dos liderados e assuntos referente aos mesmos. Atuar no controle e atividades das equipes, prezando pelo prazo, qualidade, produtividade e custo adequado. Criar e manter relacionamento comercial com as seguradoras/clientes. Executar outras atividades correlatas.',
   '• Formação: Superior completo em Administração ou áreas correlatas;
• Diferencial: Pós Graduação em áreas correlatas.',
   'Liderança
   Negociação
   Relacionamento Interpessoal
   Comunicação
   Foco em Resultado',
   'Entregar soluções eficientes em contato com o cliente. Negociação de ordens de serviços com a rede de prestadores. Gerir todos os sinistros. Monitorar followup dos atendimentos. Criar e sustentar relacionamento com a CIA de Seguros. Superar as metas de Produtividade e NPS.'),
  (22, 2, 'Auxiliar Operador de Estoque', NULL, false, '414125', 1878.00,
   'Apoiar o recebimento, armazenamento e separação de materiais, garantindo a organização, integridade e controle dos produtos no estoque.',
   'Auxiliar na conferência e recebimento de mercadorias. Armazenar produtos em local adequado e identificado. Separar e preparar materiais para expedição. Controlar validade, integridade e condições dos produtos. Apoiar inventários e controles de movimentação. Manter o estoque limpo, organizado e conforme padrões da empresa. Executar outras atividades correlatas.',
   'Auxiliar na conferência e recebimento de mercadorias;
Armazenar produtos em local adequado e identificado;
Separar e preparar materiais para expedição;
Controlar validade, integridade e condições dos produtos;
Apoiar inventários e controles de movimentação;
Manter o estoque limpo, organizado e conforme padrões da empresa;
Executar outras atividades correlatas.',
   'Organização e disciplina.
 Atenção aos detalhes.
 Agilidade e comprometimento.
 Trabalho em equipe.
 Proatividade e responsabilidade.',
   'Acuracidade do estoque (%). Tempo médio de separação e expedição. Cumprimento de prazos de atendimento interno. Conformidade nas auditorias e inventários. Organização e conservação da área de trabalho.'),
  (23, 2, 'Operador de Estoque', NULL, false, '414110', 1878.00,
   'Executar atividades de movimentação, controle e análise de estoque com maior complexidade, assegurando a acuracidade das informações, o cumprimento dos padrões operacionais e a eficiência na distribuição e armazenagem de materiais.',
   'Auxilia na conferencia das notas fiscais, pedidos de compra e quantidades recebidas. Garantir que os materiais recebidos estejam dentro do padrão de qualidade. Atuar na operação da empilhadeira quando não houver operador disponível. Acondicionar corretamente os itens no estoque, respeitando critérios de segurança e conservação. Manter os produtos identificados e organizados para fácil acesso. Realizar movimentações internas de endereços. Atender requisições internas (produção, manutenção, obra, etc.). Separar, embalar e preparar materiais para expedição. Apoiar na conferência e carregamento de mercadorias. Manter o estoque limpo, organizado e seguro. Cumprir normas de segurança, saúde e meio ambiente. Evitar perdas, extravios e desperdícios. Executar outras atividades correlatas.',
   'Receber, conferir e registrar materiais;
Analisar divergências de estoque e propor correções;
Monitorar processos de armazenagem e distribuição;
Apoiar a execução de inventários e relatórios de acompanhamento;
Colaborar na implementação de melhorias em processos logísticos;
Garantir a integridade física e organizacional dos materiais;
Cumprir os procedimentos internos de segurança e qualidade;
Executar outras atividades correlatas.',
   'Organização e disciplina operacional;
 Atenção aos detalhes e foco em qualidade;
 Capacidade analítica e raciocínio lógico;
 Proatividade e comprometimento;
 Trabalho em equipe e comunicação clara;
 Responsabilidade e zelo pelo patrimônio da empresa.',
   'Auditoria de qualidade. Auditoria Patrimonial. Auditoria de estoque. Tempo de atendimento'),
  (24, 2, 'Operador de Estoque II', NULL, false, '414110', NULL,
   'Executar atividades de movimentação, controle e análise de estoque com maior complexidade, assegurando a acuracidade das informações, o cumprimento dos padrões operacionais e a eficiência na distribuição e armazenagem de materiais.',
   'Receber, conferir e registrar materiais com alto nível de detalhamento. Analisar divergências de estoque e propor correções. Monitorar processos de armazenagem e distribuição. Apoiar a execução de inventários e relatórios de acompanhamento. Colaborar na implementação de melhorias em processos logísticos. Garantir a integridade física e organizacional dos materiais. Cumprir os procedimentos internos de segurança e qualidade. Executar outras atividades correlatas.',
   'Receber, conferir e registrar materiais;
Analisar divergências de estoque e propor correções;
Monitorar processos de armazenagem e distribuição;
Apoiar a execução de inventários e relatórios de acompanhamento;
Colaborar na implementação de melhorias em processos logísticos;
Garantir a integridade física e organizacional dos materiais;
Cumprir os procedimentos internos de segurança e qualidade;
Executar outras atividades correlatas.',
   'Organização e disciplina operacional;
  	Atenção aos detalhes e foco em qualidade;
  	Capacidade analítica e raciocínio lógico;
  	Proatividade e comprometimento;
  	Trabalho em equipe e comunicação clara;
  	Responsabilidade e zelo pelo patrimônio da empresa.',
   'Acuracidade de estoque (%). Número de divergências identificadas e tratadas. Cumprimento de prazos em inventários e conferências. Organização e conformidade do estoque (auditorias). Redução de perdas, avarias e retrabalhos. Nível de atendimento logístico às demandas das unidades.'),
  (25, 2, 'Estoquista', NULL, false, '414105', 2300.00,
   'Garantir o controle, a organização e a acuracidade do estoque da unidade, executando os processos físicos e sistêmicos e orientando os operadores de estoque na rotina, de forma a assegurar o abastecimento das vendas e instalações, conforme os procedimentos da empresa.',
   'Receber, conferir e armazenar materiais (chapas, perfis, tubos, consumíveis e componentes);',
   '• Ensino médio completo, sendo desejável curso técnico ou graduação em Logística ou áreas afins;
• Experiência de 6 meses a 1 ano na área de estoque ou almoxarifado;
• Experiência na utilização de sistema WMS;
• Noções de informática;
• Desejável conhecimento básico em peças automotivas;
• Desejável curso de operação de empilhadeira;
• Desejável experiência em liderança de equipes.',
   '• Atenção a detalhes
• Organização
• Responsabilidade e disciplina
• Trabalho em equipe
• Proatividade
• Agilidade e senso de prioridade
• Comunicação clara
• Visão sistêmica
• Pensamento lean',
   'Conformidade em auditoria de estoque'),
  (26, 2, 'Ajudante de Motorista', NULL, false, '783225', NULL,
   'Auxiliar nas atividades de transporte, apoiando o motorista e garantindo a entrega correta de produtos ou materiais.',
   'Auxiliar no carregamento e descarregamento. Conferir produtos ou documentos. Acompanhar o motorista durante o trajeto. Manter o veículo organizado. Reportar ocorrências. Executar outras atividades correlatas.',
   '• Ensino fundamental completo;
• Desejável experiência em transporte ou logística.',
   '• Agilidade;
• Organização;
• Responsabilidade;
• Trabalho em equipe;
• Atenção aos detalhes.',
   '% de entregas realizadas sem avarias ou divergências. Cumprimento de prazos de entrega. Organização e conservação do veículo. Número de ocorrências ou retrabalhos por falha operacional'),
  (27, 2, 'Motorista', NULL, false, '782510', NULL,
   'Conduzir veículos da empresa, garantindo entregas seguras, dentro do prazo e em conformidade com as normas de trânsito e padrões de qualidade operacional.',
   'Dirigir veículos leves ou médios de forma segura e responsável. Conferir carga e documentação antes de cada deslocamento. Planejar rotas eficientes de acordo com o itinerário definido. Manter o veículo limpo e em boas condições de uso. Cumprir as normas de trânsito e os padrões da empresa. Apoiar a operação logística quando solicitado. Reportar à liderança qualquer anormalidade ou necessidade de manutenção. Executar outras atividades correlatas.',
   '• Ensino fundamental completo.
• Carteira Nacional de Habilitação categoria B ou superior.
• Desejável experiência prévia em transporte de cargas.
• Conhecimento básico em manutenção preventiva de veículos.
• Prática em rotas urbanas e interestaduais.',
   '• Pontualidade e comprometimento.
• Responsabilidade e zelo com o patrimônio da empresa.
• Atenção e foco em segurança.
• Organização e planejamento.
• Trabalho em equipe e comunicação clara.',
   'Cumprimento do cronograma de entregas (%). Índice de entregas sem avarias ou devoluções (%). Controle de consumo de combustível e manutenção preventiva. Pontualidade nas coletas e entregas. Satisfação dos clientes internos e externos. Cumprimento das normas de segurança e direção defensiva.'),
  (28, 2, 'Auxiliar Administrativo Unidades', 'Administrativo', false, '411005', 1721.00,
   'Responsável por oferecer suporte aos diferentes setores existentes na loja, incluindo vendas, estoque e caixa, contribuindo para  o funcionamento eficiente dessas áreas e o alcance das metas estabelecidas, proporcionando uma experiência positiva aos clientes.',
   'Apoiar as atividades do caixa da unidade, sob orientação da equipe responsável.  Prestar suporte ao estoquista nas rotinas de organização e controle de materiais.  Apoiar o atendimento ao cliente, conforme direcionamento da equipe responsável.  Colaborar com a equipe de vendas no suporte às atividades operacionais.  Atender chamadas telefônicas e encaminhar as demandas conforme instruções.  Auxiliar na conferência de notas fiscais recebidas, seguindo orientações da liderança.  Apoiar o controle e a organização das ordens de serviço.  Realizar o registro fotográfico dos veículos no início do atendimento, conforme procedimento estabelecido.  Apoiar o processo de liberação de veículos ao final do atendimento.  Auxiliar na conferência do número de chassi dos veículos, sob supervisão.  Contribuir com o controle de ponto dos colaboradores, mediante solicitação.  Auxiliar nas demais atividades administrativas correlatas à função. Executar outras atividades correlatas.',
   '• Ensino médio completo;
• Conhecimento básico no Pacote Offiice.',
   'Organização;
 Adaptabilidade;
 Perfil colaborativo;
 Comunicação assertiva;
 Proatividade.',
   'NPS da Unidade. Auditoria da Unidade. Kaizen registrado da Unidade. Reconhecimento em reuniões.'),
  (29, 2, 'Assistente Administrativo Unidade', 'Administrativo', false, '411010', 1621.00,
   'Controlar as rotinas financeiras e administrativas da unidade, assegurando o correto registro das movimentações de caixa, a emissão de documentos fiscais e o suporte à gestão local para o bom funcionamento das operações.',
   'Controlar o fluxo de caixa da unidade e realizar o fechamento diário. Emitir notas fiscais e comprovantes de recebimento. Organizar e arquivar documentos financeiros e administrativos. Acompanhar despesas e solicitar reembolsos conforme políticas. Apoiar o gerente da unidade em demandas administrativas. Assegurar o cumprimento das normas internas e prazos corporativos. Executar outras atividades correlatas.',
   'Controlar o fluxo de caixa da unidade e realizar o fechamento diário;
Emitir notas fiscais e comprovantes de recebimento;
Organizar e arquivar documentos financeiros e administrativos;
Acompanhar despesas e solicitar reembolsos conforme políticas;
Apoiar o gerente da unidade em demandas administrativas;
Assegurar o cumprimento das normas internas e prazos corporativos;
Executar outras atividades correlatas.',
   'Organização e responsabilidade.
 Atenção a detalhes e controle numérico.
 Agilidade e foco em resultado.
 Comunicação clara e postura profissional.
 Ética e zelo pelo patrimônio da empresa.',
   'Garantir a eficácia na abertura de chamado de notas fiscais;'),
  (30, 2, 'Vendedor Técnico', NULL, false, '354135', 1878.00,
   'Responsável por realizar a instalação de vidros e peças automotivas com foco na qualidade e agilidade do serviço, assegurando a satisfação do cliente e a eficiência operacional, em conformidade com os padrões e estratégias da empresa.',
   'Realizar avaliações técnicas detalhadas dos veículos, identificando as necessidades de substituição de vidros e peças. Preparar e planejar a instalação de forma eficiente, assegurando que todos os materiais e ferramentas necessários estejam disponíveis. Executar a instalação de vidros e peças com precisão e atenção aos detalhes, seguindo os padrões de qualidade e segurança. Garantir a conformidade com as especificações do fabricante e os requisitos técnicos durante o processo de instalação. Resolver de forma rápida e eficaz quaisquer problemas técnicos que surgirem durante a instalação, assegurando a satisfação do cliente. Acompanhar e coletar feedback dos clientes após a instalação, buscando continuamente melhorar a qualidade dos serviços prestados. Proporcionar atendimento ao cliente de excelência, compreendendo e atendendo às suas necessidades específicas. Executar outras atividades correlatas.',
   '• Ensino médio completo.
• CNH B.
• Não é necessário experiência, fornecemos treinamento e capacitação. Valorizamos se você tiver:
• Experiência de trabalho como vendedor ou cargo similar;
• Histórico de conquistas de cotas de vendas;
• Excelente habilidade de comunicação, capaz de construir relações de confiança.',
   'Atendimento ao Cliente
 Comunicação
 Planejamento e Organização
 Foco em Resultados
 Resolução de Problemas Técnicos
 Conhecimento Técnico em Instalação de Vidros e Peças Automotivas
 Atenção aos Detalhes
 Habilidade em Trabalhar com Ferramentas e Equipamentos Específicos
 Flexibilidade e Adaptabilidade',
   'Atendimento ao Cliente. Avaliação Técnica dos Veículos. Preparação e Planejamento da Instalação. Instalação de Vidros e Peças. Garantia de Qualidade e Conformidade. Resolução de Problemas Técnicos. Acompanhamento e Feedback do Cliente. Produtividade. Qualidade. Faturamento'),
  (31, 2, 'Vendedor Técnico II', NULL, false, '523110', 1906.00,
   'Responsável por realizar a instalação de vidros e peças automotivas com foco na qualidade e agilidade do serviço, assegurando a satisfação do cliente e a eficiência operacional, em conformidade com os padrões e estratégias da empresa.',
   'Realizar avaliações técnicas detalhadas dos veículos, identificando as necessidades de substituição de vidros e peças. Preparar e planejar a instalação de forma eficiente, assegurando que todos os materiais e ferramentas necessários estejam disponíveis. Executar a instalação de vidros e peças com precisão e atenção aos detalhes, seguindo os padrões de qualidade e segurança. Garantir a conformidade com as especificações do fabricante e os requisitos técnicos durante o processo de instalação. Resolver de forma rápida e eficaz quaisquer problemas técnicos que surgirem durante a instalação, assegurando a satisfação do cliente. Acompanhar e coletar feedback dos clientes após a instalação, buscando continuamente melhorar a qualidade dos serviços prestados. Proporcionar atendimento ao cliente de excelência, compreendendo e atendendo às suas necessidades específicas. Executar outras atividades correlatas.',
   '• Ensino médio completo.
• CNH B.
• Não é necessário experiência, fornecemos treinamento e capacitação. Valorizamos se você tiver:
• Experiência de trabalho como vendedor ou cargo similar;
• Histórico de conquistas de cotas de vendas;
• Excelente habilidade de comunicação, capaz de construir relações de confiança.',
   'Atendimento ao Cliente
 Comunicação
 Planejamento e Organização
 Foco em Resultados
 Resolução de Problemas Técnicos
 Conhecimento Técnico em Instalação de Vidros e Peças Automotivas
 Atenção aos Detalhes
 Habilidade em Trabalhar com Ferramentas e Equipamentos Específicos
 Flexibilidade e Adaptabilidade',
   'Assegurar a Qualidade. Bater metas. Garantir Satisfação do cliente. Produtividade. Qualidade. Faturamento. Resolução de Problemas Técnicos.'),
  (32, 2, 'Líder de Unidade', 'Lider de Equipe', true, '520110', 1621.00,
   'Garantir a operação eficiente da unidade, liderando a equipe e os processos para o atingimento das metas de qualidade, produtividade e satisfação do cliente, atuando como apoio direto ao gerente e assegurando o cumprimento dos padrões Autoglass.',
   'Liderar e acompanhar o desempenho da equipe operacional. Controlar indicadores de produtividade e qualidade. Assegurar o cumprimento das normas, padrões e procedimentos Autoglass. Promover treinamentos e orientações diárias à equipe. Apoiar o gerente na execução de metas e planos de ação. Garantir a organização e disciplina operacional da unidade. Ser o ponto focal da equipe nas rotinas do dia a dia. Executar outras atividades correlatas.',
   '• Ensino superior em andamento ou completo em Administração, Gestão ou áreas correlatas;
• Desejável experiência prévia em liderança de equipes;
• Conhecimento básico em indicadores operacionais e processos administrativos;
• Familiaridade com ferramentas de acompanhamento (Excel, Flow, Planner, etc.).',
   'Liderança e influência positiva;
 Planejamento e organização;
 Comunicação eficaz;
 Capacidade analítica;
 Foco em resultados;
 Resiliência e controle emocional;
 Espírito de equipe.',
   'Acuracidade de saldo de estoque'),
  (33, 2, 'Gerente de Unidade', 'Lider de Equipe', true, '141415', 1621.00,
   'Gerir todas as operações da unidade, garantindo eficiência operacional, resultados financeiros e qualidade no atendimento, assegurando o cumprimento dos padrões Autoglass e a satisfação dos clientes.',
   'Gerir a equipe da unidade, promovendo engajamento e desenvolvimento. Planejar e monitorar processos operacionais e administrativos. Acompanhar e garantir o cumprimento de metas de faturamento e rentabilidade. Assegurar o cumprimento das políticas e normas da empresa. Monitorar indicadores de performance e aplicar planos de ação. Garantir a qualidade dos serviços prestados e a satisfação do cliente. Apoiar a supervisão na execução de campanhas e estratégias corporativas. Representar a cultura e os valores Autoglass dentro da unidade. Executar outras atividades correlatas.',
   '• Graduação em Administração, Gestão ou áreas correlatas;
• Experiência comprovada como líder de unidade ou evidência prévia em gestão no grupo Autoglass;
• Conhecimento em indicadores financeiros e operacionais;
• Domínio de Excel e ferramentas de acompanhamento corporativo;
• Habilidade em liderança e tomada de decisão.',
   '• Liderança e desenvolvimento de pessoas;
• Planejamento e execução;
• Comunicação clara e assertiva;
• Tomada de decisão baseada em dados;
• Organização e foco em resultados;
• Capacidade de análise e resolução de problemas;
• Postura ética e representatividade institucional.',
   'Resultado financeiro da unidade (receita, margem e despesas). Índice de Satisfação do Cliente (NPS / Reclame Aqui). Pontuação no Ranking de Unidades. Auditorias de Qualidade (presenciais e remotas). Aderência operacional e cumprimento de metas. Gestão de horas extras e produtividade da equipe. Taxa de reparo e performance técnica.')
ON CONFLICT (id) DO UPDATE SET
    area_id = EXCLUDED.area_id,
    missao = EXCLUDED.missao,
    responsabilidades = EXCLUDED.responsabilidades,
    requisitos = EXCLUDED.requisitos,
    competencias = EXCLUDED.competencias,
    indicadores = EXCLUDED.indicadores;

-- Trilhas
INSERT INTO trilhas.trilha (id, area_id, nome) VALUES
  (1, 1, 'Vendas (Ceven)'),
  (2, 1, 'Atendimento'),
  (3, 1, 'Sinistro'),
  (4, 2, 'Estoque'),
  (5, 2, 'Frota'),
  (6, 2, 'Lojas (Salão e Unidades)')
ON CONFLICT (id) DO UPDATE SET area_id = EXCLUDED.area_id;

-- Ordem dos cargos em cada trilha
INSERT INTO trilhas.trilha_etapa (trilha_id, cargo_id, ordem) VALUES
  (1, 1, 1),
  (1, 2, 2),
  (1, 3, 3),
  (1, 4, 4),
  (1, 5, 5),
  (2, 6, 1),
  (2, 7, 2),
  (2, 8, 3),
  (2, 9, 4),
  (2, 10, 5),
  (2, 11, 6),
  (3, 12, 1),
  (3, 13, 2),
  (3, 14, 3),
  (3, 15, 4),
  (3, 16, 5),
  (3, 17, 6),
  (3, 18, 7),
  (3, 19, 8),
  (3, 20, 9),
  (3, 21, 10),
  (4, 22, 1),
  (4, 23, 2),
  (4, 24, 3),
  (4, 25, 4),
  (5, 26, 1),
  (5, 27, 2),
  (6, 28, 1),
  (6, 29, 2),
  (6, 30, 3),
  (6, 31, 4),
  (6, 32, 5),
  (6, 33, 6)
ON CONFLICT (trilha_id, cargo_id) DO NOTHING;

-- Ceven passou a fazer parte de Negócios: remove a área antiga (id 3) se existir
DELETE FROM trilhas.area a
WHERE a.id = 3
  AND NOT EXISTS (SELECT 1 FROM trilhas.trilha t WHERE t.area_id = a.id)
  AND NOT EXISTS (SELECT 1 FROM trilhas.cargo  c WHERE c.area_id = a.id);

-- Ajusta as sequências de identidade depois dos ids informados acima
SELECT setval(pg_get_serial_sequence('trilhas.area',   'id'), (SELECT max(id) FROM trilhas.area));
SELECT setval(pg_get_serial_sequence('trilhas.cargo',  'id'), (SELECT max(id) FROM trilhas.cargo));
SELECT setval(pg_get_serial_sequence('trilhas.trilha', 'id'), (SELECT max(id) FROM trilhas.trilha));

COMMIT;
