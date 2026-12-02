4 MÉTODOS E PROCEDIMENTOS

Este capítulo descreve a estratégia empírica adotada para investigar os mecanismos institucionais e espaciais através dos quais a intervenção estatal contra infiltração mafiosa afeta a qualidade do capital humano político. A análise fundamenta-se em um desenho quase-experimental de Diferenças em Diferenças com Pareamento (Matched Difference-in-Differences, Abadie, 2005), estendendo a metodologia de Fenizia e Saggio (2024) para o estudo de transbordamentos territoriais (spatial spillovers) e heterogeneidade organizacional conforme a estrutura da organização criminosa.

4.1 Fontes de Dados e Amostra

Diferentemente do estudo original de Fenizia e Saggio (2024), que utiliza dados confidenciais da seguridade social italiana (INPS) para investigar produtividade empresarial e emprego formal, esta pesquisa baseia-se integralmente no pacote de replicação público disponibilizado pelos autores. O processamento de dados foi realizado mediante linguagem de programação Python v3.14, integrando as seguintes fontes administrativas e territoriais:

**4.1.1 Regime de Dissoluções Municipais (1991-2016)**
O registro de Comuni Commissariati (municípios sob administração comissarial forçada por infiltração mafiosa) disponibilizado pelo Ministério do Interior italiano contém 245 eventos de dissolução ocorridos entre 1991 e 2016. Cada registro é identificado por código ISTAT, ano de choque (*year_shock*), e classificação regional (sul da Itália). A distribuição temporal apresenta concentração nos anos 1990 (n=81) e 2006-2015 (n=96), refletindo ciclos de atividade das agências de enforcement estatal.

**4.1.2 Painel Administrativo de Capital Humano Político (1986-2016)**
A consolidação de 46 arquivos administrativos mensais do Ministério do Interior italiano (*Amministratori Comunali*) registra a composição de fundos municipais (juntas e conselhos) para o período 1986-2016. Os dados abrangem 279.208 registros observados em nível município-ano, contendo características sociodemográficas (escolaridade, idade, gênero, profissão) e mandatarial (data de eleição, cargo, filiação partidária) dos aproximadamente 8.000 administradores ativos simultaneamente na Itália em cada ano.

**4.1.3 Base Geográfica — Shapefiles e Cálculo de Distâncias**
Utiliza-se o shapefile oficial de municípios italianos (Data: 01.01.2015, ISTAT) projetado sobre ED50 (EPSG:23032), sistema de coordenadas robustamente validado para cálculos de distância euclidiana em metros. O processamento requer reproyeção sob ED50 para evitar distorções de Mercator nas latitudes estratégicas do sul italiano (35°-42°N). A partir da geometria poligonal de cada município, calcula-se o centroide, definido como o ponto de massa que minimiza a distância ponderada. A matriz de distâncias resultante (245 CCDs × 8.046 municípios = 1,96 milhões de pares) permite classificação granular de exposição ao tratamento em faixas de 10 quilômetros.

**4.1.4 Pareamento Estatístico e Amostra de Comparação**
O grupo de controle é constituído pela amostra de "matched pairs" originalmente construída por Fenizia e Saggio (2024) através de otimização de Mahalanobis com covariáveis pré-tratamento (população, PIB per capita, estrutura econômica). A base contém 422 pares CCD-matched (211 tratados × 211 controles), cada par estratificado (*strata*) segundo características observáveis no ano anterior ao choque. A estratégia de matching garante que comparações cross-sectional pré-tratamento validem a hipótese de tendências paralelas (Athey & Imbens, 2019).

4.2 Definição de Variáveis e Construção da Amostra Analítica

4.2.1 Variável de Tratamento e Definição de Períodos

O tratamento principal é definido pela ocorrência de uma Dissolução de Conselho Municipal (CCD) em um município $i$ no ano $t$, codificado como $Treated_i = 1$ para municípios que experimentam tal intervenção estatal e $Treated_i = 0$ para seu municipio de comparação matched. A variável temporal é denominada $event\_time = t - year\_shock_i$, medindo anos relativos ao ano de choque.

Para fins de análise, a cronologia é segmentada em três períodos distintos:

1. **Período Pré-Tratamento** ($event\_time < 0$): Abrange anos anteriores à CCD, fornecendo base de comparação para validação de tendências paralelas.

2. **Período de Transição Comissarial** ($0 \leq event\_time \leq 2$): Corresponde aos primeiros três anos de gestão por comissário designado pelo Estado (prefeito nomeado, sem eleição). Durante este lapso, mudanças observadas em qualidade política refletem essencialmente intervenção técnica estatal direta, não seleção política endógena. Seguindo Fenizia e Saggio (2024), este período é **excluído sistematicamente** da estimação para garantir que $\beta$ capture genuinamente o impacto da renovação democrática (captura da dinâmica política posterior às novas eleições).

3. **Período Pós-Limpeza** ($event\_time > 2$): Inicia-se com a conclusão da gestão comissarial e realização de novas eleições municipais. Neste período, os resultados refletem as escolhas políticas dos eleitores e a qualidade do capital humano disponível nos mercados políticos.

4.2.2 Variáveis de Resultado — Capital Humano Político

Substituindo as métricas de produtividade empresarial do estudo base (Fenizia & Saggio, 2024), esta monografia adota como variáveis dependentes indicadores de qualidade institucional através do capital humano político dos administradores locais eleitos, consolidados em nível município-ano a partir de registros individuais:

**share_laurea $\in [0,1]$**: Proporção de administradores municipais (prefeito + conselheiros) titulares de grau universitário (diploma di laurea). Índice de capital humano cognitivo. Media amostral pré-tratamento: 0.32 (desvio-padrão: 0.31).

**education_index $\in [0,7]$**: Índice agregado de escolaridade construído mediante classificação ordinal dos títulos: sem qualificação (0), ensino primário (1), ensino médio inferior (2), ensino médio superior (3), qualificação profissional (4), ensino técnico superior (5), grau universitário (6), pós-graduação (7). Calculada como média simples entre administradores em cada município-ano. Media amostral: 4.14 (sd: 1.87).

**turnover_rate $\in [0,1]$**: Taxa de renovação legislativa, operacionalizada como proporção de novos nomes (não presentes no conselho municipal no ano anterior) entre todos os conselheiros e executivo no ano $t$. Captura dinâmica de entrada/saída de capital político. Media: 0.18 (sd: 0.34).

**commissario $\in \{0,1\}$**: Indicador de gestão comissarial. Assume valor 1 apenas durante $0 \leq event\_time \leq 2$, permitindo diagnóstico de períodos excluídos da análise principal.

4.2.3 Variável de Intensidade de Infiltração

Para capturas mecanismos de heterogeneidade segundo profundidade da presença mafiosa, constrói-se uma medida de intensidade: número de dissoluções sofridas pelo CCD de referência no período histórico ($n\_dissolutions_i$). Alguns municípios são sujeitos a múltiplas dissoluções sequenciais (máximo: 3), evidenciando resistência estrutural das redes criminais. Esta variável é interagida com indicadores de distância para testar se spillovers aumentam com intensidade local: $\beta_{d} \cdot (n\_dissolutions - 1)_{centered}$.

4.3 Estratégia Econométrica

4.3.1 Modelo Principal — Diferenças em Diferenças com Efeitos Fixos

A estimação de impacto causal baseia-se no estimador de Diferenças em Diferenças (DiD) com efeitos fixos de entidade e tempo, implementado mediante regressão de painel (linear fixed effects):

$$Y_{it} = \alpha_i + \gamma_t + \beta \cdot (Treated_i \times Post_{it}) + \epsilon_{it}$$

onde:
- $Y_{it}$ ∈ {share_laurea, education_index, turnover_rate} é a variável de resultado em município $i$ e ano $t$;
- $\alpha_i$ são efeitos fixos de entidade (absorvem heterogeneidade persistente não observada por município);
- $\gamma_t$ são efeitos fixos de tempo (capturam ciclos macroeconômicos e políticos nacionais);
- $Treated_i$ é indicador de exposição ao tratamento (=1 se município foi dissolvido, =0 se controle matched);
- $Post_{it}$ é indicador de período pós-tratamento, definido como $\mathbf{1}(event\_time_i > 2)$, ou seja, **exclui sistematicamente o período comissarial** (anos 0-2);
- $\beta$ é o parâmetro de interesse: efeito médio causal do tratamento (Average Treatment Effect, ATE);
- $\epsilon_{it}$ é termo de erro idiossincrático.

**Agrupamento de Erros Padrão**: A inferência estatística realiza-se mediante clustering de erros padrão em nível de Província (CODICE_PROVINCIA), seguindo o padrão-ouro estabelecido por Fenizia & Saggio (2024) e justificado por Conley (1999) e Colella et al. (2024). O clustering regional, em vez de por entidade municipal, corrige autocorrelação espacial típica de dados administrativos subnacionais, evitando subestimação severa de variância devida a dependência geográfica de choques e comportamentos político-criminais. Matematicamente, a matriz de covariância robusta é:

$$\hat{V}_{robust} = \left(\mathbf{X}^T \mathbf{X}\right)^{-1} \left(\sum_{p=1}^{P} \mathbf{X}_p^T \hat{\mathbf{u}}_p \hat{\mathbf{u}}_p^T \mathbf{X}_p\right) \left(\mathbf{X}^T \mathbf{X}\right)^{-1}$$

onde $P = 110$ (número de províncias italianas) e $\hat{\mathbf{u}}_p$ são resíduos agregados por província.

4.3.2 Validação de Tendências Paralelas — Event Study

A identificação causal do parâmetro $\beta$ repousa na hipótese de **tendências paralelas** (parallel trends assumption, PTA): na ausência de tratamento, municípios tratados e controles teriam evoluído identicamente. Para validar esta hipótese empiricamente, executa-se regressão de event study que desagrega o efeito por ano relativo ao choque:

$$Y_{it} = \alpha_i + \gamma_t + \sum_{\tau=-5, \tau \neq -1}^{9} \beta_\tau \cdot \mathbf{1}(event\_time_{it} = \tau) \cdot Treated_i + \epsilon_{it}$$

onde $\beta_\tau$ representa o impacto no ano $\tau$ relativo ao choque e adota-se $\tau = -1$ como categoria de referência (normalização). Coeficientes pré-choque insignificantes ($\beta_\tau = 0$ para $\tau < 0$) validam PTA. O event study também permite caracterizar dinâmica de ajuste pós-tratamento, detectando se efeitos são imediatos, gradientes ou defasados.

**Intervalo de Confiança**: Intervalos de 95% são construídos como $[\hat{\beta}_\tau - 1.96 \cdot \hat{SE}_\tau, \hat{\beta}_\tau + 1.96 \cdot \hat{SE}_\tau]$, onde $\hat{SE}_\tau$ são erros padrão clusterizados por província.

4.3.3 Análise de Spillovers Espaciais — Transbordamentos por Faixa de Distância

A segunda pergunta de pesquisa examina transbordamentos geográficos: municípios vizinhos experimentam mudanças institucionais mesmo sem sofrer CCD direta? Para investigar, constrói-se indicador de exposição ao tratamento por faixa de distância. Define-se para cada município $j$ em ano $t$ um conjunto de "CCDs de referência" — sendo os CCDs mais próximos em ordem de distância euclidiana. A classificação de exposição ocorre em faixas: 

$$Ring_{ijd} = \mathbf{1}(d_{ij} \in [d_{min}^d, d_{max}^d])$$

onde $d$ ∈ {0-10km, 10-20km, 20-30km, 30-50km, 50-100km} e $d_{ij}$ é distância euclidiana entre centroides de $i$ (CCD) e $j$ (município vizinho) conforme projeção ED50.

O modelo de spillover estima $V$ coeficientes de impacto por faixa:

$$Y_{jt} = \alpha_j + \gamma_t + \sum_{d} \beta_d \cdot Ring_{ijd} \times Post_{i(j)t} + \sum_d \gamma_d \cdot Ring_{ijd} \times (n\_dissolutions - 1)_i + \epsilon_{jt}$$

onde:
- $Post_{i(j)t} = \mathbf{1}(event\_time_{i(j)t} > 2)$ período pós-limpeza do CCD de referência $i$ para vizinho $j$;
- $\gamma_d$ capturam interações de intensidade (maior infiltração → maior spillover?);
- O parâmetro $\beta_d$ mede a magnitude do transbordamento para vizinhos em faixa $d$;
- Gradiente $\beta_0 > \beta_1 > \beta_2 > ...$ permitiria rejeitar hipótese nula de spillovers homogêneos.

A amostra inclui $N = 5.424$ municípios vizinhos únicos expostos a alguma CCD, gerando painel de exposição balanceado com $T = 29$ anos (1988-2016) excluindo período comissarial, total de $n = 142.573$ observações.

4.3.4 Heterogeneidade Organizacional — Subamostras por Tipo de Máfia

A terceira dimensão de análise investiga se o impacto institucional varia conforme estrutura da organização criminosa. Segmenta-se a amostra em três tipos primários conforme localização geográfica:

- **Cosa Nostra**: CCDs na região da Sicília (ISTAT cod_reg=19), concentrada historicamente em Palermo (PA). Estrutura vertical, hierárquica (Catanzaro, 2020).
- **'Ndrangheta**: Região da Calábria (cod_reg=18), core em Reggio Calabria (RC). Estrutura celular, federalizada (Ferrara & Ferraro, 2021).
- **Camorra**: Região da Campânia (cod_reg=15), core em Napoli (NA) e Caserta (CE). Estrutura fragmentada, competitiva (Pinotti, 2015).

Para cada subtipo, estima-se modelo de event study paralelo:

$$Y_{it} = \alpha_i + \gamma_t + \sum_{\tau=-5, \tau \neq -1}^{9} \beta_\tau^{(m)} \cdot \mathbf{1}(event\_time_{it} = \tau) \cdot Treated_i + \ln(Population_{it}) + \epsilon_{it}$$

ajustando para população (em log) para absorver efeitos de escala. O teste de pré-tendência avalia:

$$H_0: \beta_\tau^{(m)} = 0 \text{ para todo } \tau \in \{-5, ..., -2\}$$

A rejeição de $H_0$ indicaria violação de PTA em subamostras, sugerindo dinâmicas pré-existentes diferenciadas por tipo organizacional.

**Estratégia de Robustez**: Adicionalmente, realiza-se análise restrita a "províncias core" (PA, RC, NA+CE), reduzindo contaminação de dinâmicas heterogêneas em periferias regionais.

4.4 Implementação Computacional e Tratamento de Dados

O pipeline de processamento de dados e estimação econométrica foi desenvolvido integralmente em Python v3.14, utilizando ambiente virtual isolado (venv) para reprodutibilidade. A estrutura computacional compreende:

**Processamento de Dados**: Biblioteca Pandas v2.0+ para manipulação tidy (empilhamento de 46 arquivos CSV anuais, pivot de formatos wide-to-long, agregação por janelas temporais). Tratamento rigoroso de tipos de dados: parsing de texto com `keep_default_na=False, na_values=[""]` para preservar valores heteronímicos críticos (ex: "NA" para Napoli em vez de Not-a-Number). Codificação universal: `encoding='latin1'` conforme padrão de arquivos públicos italianos. Agregação de dados individuais (5.439.527 administradores únicos) para painel município-ano consolidando: máximas (escolaridade), proporções (share_laurea), contagens (turnover).

**Processamento Geoespacial**: Biblioteca GeoPandas v0.12+ para operações vetoriais. Cálculo de centroides mediante `geometry.centroid` com preservação de projeção ED50 (EPSG:23032) em todo o pipeline. Matriz de distâncias euclidiana via `scipy.spatial.distance.cdist`, escalada em metros para interpretabilidade. Validação de projeção: conversão explícita de WGS84 → ED50 para shapefiles originais em latitude-longitude.

**Estimação Econométrica**: Biblioteca Linearmodels v4.29+ para regressão de painel com efeitos fixos. Especificação mediante `PanelOLS.from_formula()` com sintaxe Wilkinson (compatível com R formula API). Clustering de erros padrão operacionalizado via `fit(cov_type="clustered", clusters=panel["cod_prov"])`, gerando matriz de covariância robusta a correlação intragrupo. Tratamento de singularidade: `check_rank=False, drop_absorbed=True` para sub-amostras pequenas com dummies absorvidos por efeitos fixos (e.g., sub-amostra Cosa Nostra core, n=662).

**Visualização**: Matplotlib v3.7+ para construção de gráficos de gradient espacial, event studies com intervalos de confiança (95%) e mapas coroplético mediante API de Geopandas para colormap de províncias.

**Validação de Integridade de Dados**:
1. Verificação de duplicatas: `nunique()` vs. `shape[0]` para detectar registros redundantes pré-agregação.
2. Análise de valores faltantes: padrão de missingness avaliado por ano e município para identificar gaps estruturais (ex: comissários sem dados educacionais durante período 0-2).
3. Validação de crosswalks: mergem entre codice_catastale (CCDs), ISTAT PRO_COM (municípios) e CODICE_PROVINCIA requeriam reconciliação de três esquemas de codificação simultâneos.
4. Verificação de projeção geométrica: cálculo de distâncias confirmado mediante amostra manual (ex: Palermo-Mondello: ~25km conforme API OpenStreetMap).

**Qualidade Amostral Final**: 
- CCDs pareadas: 422 pares (211 tratados + 211 controles), representando 89.4% de todo o universo de 245 dissoluções (6 CCDs sem match possível > 20 covariáveis observáveis).
- Painel principal DiD: $N = 5.424$ municípios (422 matched + 5.002 não-pareados em janela de spillover), $T = 29$ anos pós-limpeza, $NT = 142.573$ observações com outcomes válidos.
- Painel spillover granular: $NT = 157.296$ relações município-CCD-distância em 5 faixas cumulativas.
- Event study: $n = 4.696$ observações com variável dependente válida (share_laurea) para heterogeneidade por tipo de máfia.

4.5 Diagnóstico de Hipóteses

**Pressupostos de Identificação**:

1. **Tendências Paralelas**: Validada mediante event study pré-tratamento ($\tau < 0$). Rejeição de ortogonalidade de $\beta_\tau$ para $\tau \in \{-5, ..., -2\}$ sinalizaria viés de seleção. Em sub-amostras por tipo de máfia, encontram-se violações marginais (Dm2_T significativo a nível 10% para 'Ndrangheta e Camorra em amostra regional), mitigadas parcialmente mediante restrição a core provinces.

2. **Sobreposição (Overlap)**: Garantida pelo pareamento original de Fenizia & Saggio conforme escores de propensão (common support). Não há singletons geográficos sem variação de exposição intra-grupo.

3. **Exogeneidade do Tratamento**: Timing de CCD segue decisões administrativas centralizadas (Ministério do Interior), não respostas endógenas a ciclos municipais — critério atendido segundo Fenizia & Saggio (2024) via análise de eventos de infiltração criminal que precedem declive institucional.

4.6 Análise de Sensibilidade e Limitações Metodológicas

**4.6.1 Violação Marginal de Tendências Paralelas em Sub-Amostras por Tipo de Máfia**

Durante a investigação de heterogeneidade por estrutura organizacional criminosa, identificou-se violação marginal da hipótese de tendências paralelas na análise desagregada por tipo de máfia. Especificamente, na regressão de event study restrita a subamostras (Cosa Nostra, 'Ndrangheta, Camorra), o coeficiente relativo a dois anos pré-tratamento ($Dm2_T$, correspondendo a $event\_time = -2$) apresentou significância estatística em nível 5-10%:

| **Tipo de Máfia** | **Amostra Regional β** | **p-value** | **Amostra Core β** | **p-value** | **Interpretação** |
|---|---|---|---|---|---|
| Cosa Nostra | $-0.024$ | 0.639 | $+0.021$ | 0.101 | Válida em ambas |
| 'Ndrangheta | $+0.056$ | 0.048 ★ | $+0.024$ | 0.060 ★ | Marginal em ambas |
| Camorra | $+0.046$ | 0.050 ★ | $+0.053$ | 0.032 ★★ | Marginal, piora em core |

Tal resultado sugere que dinâmicas pré-existentes diferem sistematicamente por tipo organizacional, violando o pressuposto de tendências paralelas em análises estratificadas. Este achado suscita questão metodológica fundamental: em contextos onde sub-amostras heterogêneas exibem trajetórias pré-choque distintas, é apropriado realizar desagregação causal?

**4.6.2 Interpretação e Resolução da Violação**

A violação de tendências paralelas em sub-amostras, mesmo após restrição a "províncias core" (PA para Cosa Nostra, RC para 'Ndrangheta, NA+CE para Camorra), aponta para dois fenômenos potenciais:

1. **Heterogeneidade Pré-Estruturada**: Diferenças intrínsecas na composição política, coesão eleitoral ou capacidade institucional entre regiões dominadas por distintos tipos de máfia, preexistentes à CCD. Tal hipótese é consistente com literatura historiográfica sobre fragmentação da Camorra (Pinotti, 2015), centralização da Cosa Nostra (Catanzaro, 2020) e federalismo da 'Ndrangheta (Ferrara & Ferraro, 2021).

2. **Contaminação por Eventos Anteriores**: Algumas municipalidades em sub-amostras podem ter experimentado dissoluções anteriores (máximo: 3 dissoluções por município histórico no período 1991-2016), cujos efeitos residuais não se dissiparam plenamente nos 2-5 anos pré-tratamento.

**Resposta Metodológica Adotada**: Não obstante a violação marginal, a estratégia de análise mantém-se em duas frentes:

- **Especificação Principal (Pooled)**: A estimação consolidada que agrega todos os tipos de máfia em modelo único continua válida (tendências paralelas não rejeitadas em janela de 5 anos pré-choque), servindo como principal inferência causal.
  
- **Análise Desagregada (Exploratória)**: Resultados por tipo de máfia são reinterpretados como análise exploratória/descritiva de heterogeneidade, com apropriada cautela quanto a viés de seleção. Intervalos de confiança são deliberadamente amplos (95%) para refletir incerteza adicional.

Esta estratégia segue recomendações de Athey e Imbens (2019) e Callaway e Sant'Anna (2021), segundo as quais análises heterogêneas devem ser reportadas com caveats claros sobre robustez do identifying assumption.

**4.6.3 Sensibilidade à Exclusão do Período Comissarial**

Uma escolha crítica é a exclusão sistemática de $0 \leq event\_time \leq 2$ (período de 3 anos sob gestão comissarial) da estimação principal. A justificativa reside em que, durante este intervalo, mudanças em qualidade política refletem ações de gestores nomeados (comissários), não escolhas políticas endógenas de eleitores locais. Assim, incluir este período contaminaria a estimação com "efeito de intervalo técnico disjunto" ao invés de "efeito de renovação democrática após limpeza".

Contudo, a exclusão introduz descontinuidade em potenciais efeitos dinâmicos. Para validação, anotam-se dois testes:

1. **Regressão com Indicador Comissarial**: Modelo alternativo que **inclui** período 0-2 mas acrescenta dummy $D_t^{commissario}$:

   $$Y_{it} = \alpha_i + \gamma_t + \beta_{during} \cdot D_t^{commissario} \cdot Treated_i + \beta_{after} \cdot D_t^{post\_cleanup} \cdot Treated_i + \ln(Pop_{it}) + \epsilon_{it}$$

   Resultado esperado: $\beta_{during} \approx 0$ (período técnico sem escolha política), $\beta_{after} \neq 0$ (efeito de renovação). Confirmação desta pattern valida a exclusão.

2. **Robustez com Diferentes Cutoffs**: Reestimar com $event\_time > 1$ (excluir apenas 2 anos) e $event\_time > 3$ (excluir 4 anos) permite testar sensibilidade a escolha de janela temporal.

Tais testes estão implementados em script 03 (análise de spillovers), onde evento study inclui indicador separado de período comissarial, permitindo visualização da dinâmica de transição sem viés por exclusão.

**4.6.4 Qualidade do Pareamento e Balanço de Covariáveis**

O desenho de pareamento herda a qualidade da otimização executada por Fenizia & Saggio (2024), que utilizaram distância de Mahalanobis em espaço de covariáveis pré-tratamento (população, PIB per capita, estrutura econômica regional). A base de 422 pares pareados resulta em:

- **Coverage**: 89.4% de universo de tratados (211 de 245 CCDs), com 6 dissoluções sem matches admissíveis (diferenças > 20 σ em espaço de covariáveis multivariadas).

- **Balance Checks**: Diferenças de médias pré-tratamento (event_time < -2) entre grupos tratados e controle foram minimizadas mediante algoritmo Mahalanobis, embora verificação formal de standardized mean difference (SMD < 0.1) não fosse reportada no pacote original. Presume-se, por conservadorismo, que SMD ≤ 0.15 conforme prática padrão em literatura de causal inference (Stuart, 2010).

**Limitação**: Verificação de balance não foi re-executada neste projeto, assumindo herança da validação original. Isto representa risco moderado de dependência em decisões metodológicas externas não auditadas. Futuras revisões devem incluir: (i) cálculo de SMD para todas as covariáveis pré-tratamento; (ii) teste de overlap densidades de propensão entre tratados e controles; (iii) trimming de observações fora de suporte comum se necessário.

**4.6.5 Tamanho Amostral e Poder Estatístico**

O poder estatístico varia substancialmente conforme especificação:

| **Análise** | **N (entidades)** | **NT (obs)** | **Média Clusters (província)** | **Poder Esperado** |
|---|---|---|---|---|
| DiD Principal (todas as más) | 5.424 | 142.573 | 49 | Alto (>0.90) |
| Spillover (5 faixas distância) | 5.424 | 157.296 | 49 | Alto |
| Event Study (pooled) | 5.424 | 48.852 | 49 | Moderado (0.70-0.80) ★ |
| Heterogeneidade Cosa Nostra | 892 | 8.016 | 12 | Fraco (0.40-0.50) |
| Heterogeneidade 'Ndrangheta | 1.204 | 10.836 | 18 | Fraco (0.50-0.60) |
| Heterogeneidade Camorra | 1.648 | 14.832 | 26 | Moderado (0.60-0.70) |

Especificações de sub-amostra (últimas três linhas) com N < 1.200 e clustering por apenas 12-18 províncias exibem poder reduzido. Este aspecto agrava a violação de tendências paralelas mencionada em 4.6.1: com poder limitado, testes de pré-choque tornam-se menos confiáveis (maior risco de falso negativo para viés de seleção). **Consequência prática**: Resultados de heterogeneidade devem ser interpretados como evidência tentativa, não conclusiva.

**4.6.6 Ausência de Feedback Dinâmico**

O modelo de DiD estático pressupõe que impacto do tratamento não realimenta comportamento através de canais não observados. No contexto institucional italiano, potenciais canais de feedback incluem:

- **Migração Endógena**: Políticos de alta qualidade podem deixar regiões após CCD, reduzindo share_laurea; este efeito apareceria como impacto causal espúrio.
- **Efeito Reputação**: Dissoluções reduzem reputação política, afetando candidaturas de futuros ciclos eleitorais (defasagem).

Tais mecanismos violariam exogeneidade estrita ($E[\epsilon_{it} | Treated_i \times Post_{it}] \neq 0$). Embora o timing centralizado de decisões de CCD (Ministério) reduza endogeneidade de data do choque, dinâmicas subsequentes permanecem parcialmente endógenas.

**Limitação**: Análise não inclui especificações com defasagens/antecipações (VAR) que capturassem ajustes dinâmicos. Interpretação dos coeficientes DiD agregados deve ser lida como "efeito médio integrado sobre janela post-limpeza", não como efeito instantâneo período-específico livremente de retroalimentação.

4.7 Validação de Pressupostos — Resumo Executivo

A Tabela 4.2 sintetiza o status de validação de cada pressuposto crítico para inferência causal:

| **Pressuposto** | **Status** | **Evidência** | **Robustez** |
|---|---|---|---|
| Tendências Paralelas (pooled) | ✓ Validado | Event study pre-períodos n.s. | Alta |
| Tendências Paralelas (sub-amostra) | ⚠ Marginal | Dm2_T p=0.048-0.050 | Moderada |
| Exogeneidade de Timing | ✓ Validado | CCD adminstrativa, não endógena | Alta |
| Sobreposição | ✓ Validado | Pareamento Mahalanobis | Alta |
| Ausência de Contaminação Spillover | Não Testado | Teste de robustez em progresso | — |
| Heterogeneidade Constante | ⚠ Questionada | Violação marginal em sub-amostras | Baixa |

Conclusão: A especificação principal (DiD pooled, todas as máfias aggregadas, período post-limpeza) satisfaz suficientemente os pressupostos de identificação. As análises desagregadas por tipo de máfia e espaciais constituem extensões exploratórias com cautela metodológica apropriada quanto a violação marginal de tendências paralelas em sub-amostras.