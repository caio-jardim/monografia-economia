# Scripts de Análise — Monografia Fenizia & Saggio (2024)

Documentação completa dos scripts de análise Python que replicam e estendem o estudo sobre o custo econômico do crime organizado na Itália.

---

## 📋 Índice

1. [Visão Geral](#visão-geral)
2. [Fluxo de Execução](#fluxo-de-execução)
3. [Scripts Detalhados](#scripts-detalhados)
4. [Dados e Saídas](#dados-e-saídas)
5. [Troubleshooting](#troubleshooting)

---

## Visão Geral

Os scripts realizam uma análise econométrica em três estágios:

| Estágio | Script | Objetivo |
|---------|--------|----------|
| **Setup & Limpeza** | `01_load_and_clean_data.py` | Carregar, validar e processar dados públicos em formato tidy |
| **Validação** | `02_validate_figure1.py` | Replicar a Figura 1 do paper (sanity check) |
| **Análise Principal** | `03_spatial_spillovers.py` | Estimar spillovers espaciais do efeito da política |
| **Extensão** | `04_heterogeneity_mafia_type.py` | Analisar heterogeneidade por tipo de máfia com testes de robustez |

**Ambiente:** Python 3.14, pacotes: pandas, numpy, geopandas, pyreadstat, linearmodels, matplotlib, scipy

---

## Fluxo de Execução

```
┌─────────────────────────────────────────────────────────────────┐
│ 1️⃣  01_load_and_clean_data.py                                   │
│    └─→ Carrega: CCDs, municipalities, matched pairs, admin data │
│    └─→ Produz: 5 arquivos .parquet em data/processed/          │
│                                                                  │
├─────────────────────────────────────────────────────────────────┤
│ 2️⃣  02_validate_figure1.py                                      │
│    └─→ Consome: CCDS (parquet ou .dta)                          │
│    └─→ Replica: Panel A (série temporal) e Panel B (mapa)      │
│    └─→ Valida: Leitura de dados e transformações              │
│    └─→ Produz: 2 PDFs em scripts/figures/                      │
│                                                                  │
├─────────────────────────────────────────────────────────────────┤
│ 3️⃣  03_spatial_spillovers.py ⭐ (Analysis Main)                │
│    └─→ Consome: CCDs, matched pairs, shapefile                 │
│    └─→ Calcula: Matriz de distâncias, faixas de spillover      │
│    └─→ Estima: Matched DiD espacial com clustering             │
│    └─→ Valida: Tendências paralelas via event study            │
│    └─→ Produz: Painel spillover, gradiente, 2 PDFs             │
│                                                                  │
├─────────────────────────────────────────────────────────────────┤
│ 4️⃣  04_heterogeneity_mafia_type.py ⭐ (Robustness)              │
│    └─→ Consome: CCDs, matched pairs, outcomes, admin data      │
│    └─→ Classifica: Tipo de máfia (Cosa Nostra/Camorra/etc)    │
│    └─→ Estima: Event study separado por tipo                   │
│    └─→ Compara: Região completa vs. províncias core            │
│    └─→ Valida: Pré-tendências com SE por província             │
│    └─→ Produz: 2 PDFs com event studies (região/core)          │
└─────────────────────────────────────────────────────────────────┘

Pré-requisitos:
- Pasta: replication-package/data/ (não editável, dados públicos)
- Saídas anteriores: data/processed/*.parquet
- Python venv ativado
```

---

## Scripts Detalhados

### 1️⃣ `01_load_and_clean_data.py`

**Objetivo:** Carregar, validar e processar todos os datasets públicos em DataFrames tidy prontos para análise.

**Passo a Passo:**

1. **Carrega CCDs (Comuni Commissariati)** — `Comuni_commissariati_jan2017.dta`
   - Renomeia colunas para nomes em português claro
   - Trata tipos de dados (ex: year_shock → int)
   - Output: `ccds.parquet` (245 dissoluções, 1991-2016)

2. **Carrega e Processa Shapefile de Municípios** — `Com2015_ED50_g.shp` (ED50, 23032)
   - Calcula centróides (coordenadas x, y em metros)
   - Padroniza colunas (PRO_COM, COD_REG, etc.)
   - Output: `munis_geo.parquet` (8046 municípios italianos)

3. **Carrega Pares Matched** — `Muni_Pairing_otherregion.xls`
   - Identifica tratados (CCD) e controles (matched)
   - Mapeia codice_comune → PRO_COM via crosswalk
   - Output: `matched_pairs.parquet` (422 pares CCD-matched)

4. **Carrega e Estrutura Painel de Administradores** — CSVs `Amministratori_comunali_*.csv`
   - Lê anos 1986-2016 (46 arquivos CSV)
   - Constrói outcomes por município-ano:
     - `share_laurea`: proporção administradores com diploma universitário
     - `education_index`: índice agregado de educação (0-7)
     - `n_giunta`: tamanho da junta municipal
     - `commissario`: indicador de gestão comissarial
     - `turnover_rate`: taxa de renovação de conselheiros
   - Output: `outcomes_panel.parquet` (279K obs, 1986-2016)

5. **Carrega "Archiviati"** — `Comuni_commissariati_archiviati.csv`
   - Municípios investigados mas não dissolvidos
   - Usado para contextualização
   - Output: `archiviati.parquet`

**Uso:**
```bash
python3 scripts/01_load_and_clean_data.py
```

**Saídas** (em `data/processed/`):
- `ccds.parquet` — Lista de 245 dissoluções
- `munis_geo.parquet` — Shapefile com 8046 municípios + centroides
- `matched_pairs.parquet` — 422 pares CCD-matched
- `admin_panel.parquet` — Painel bruto de administradores (5.4M obs)
- `outcomes_panel.parquet` — Painel agregado de outcomes (279K obs)
- `archiviati.parquet` — Municípios archiviati

**⏱️ Tempo:** ~2-3 minutos (leitura de 46 CSVs)

---

### 2️⃣ `02_validate_figure1.py`

**Objetivo:** Replicar a Figura 1 de Fenizia & Saggio (2024) para validação de dados e código.

**Passo a Passo:**

1. **Painel A — Série Temporal de Dissoluções**
   - Agrupa CCDs por ano de choque (year_shock)
   - Conta n de dissoluções por ano
   - Plota: linha com 95% CI (bootstrap)
   - Periodo: 1991-2016
   - Pico em 1993 (13 dissoluções) e 2003 (12)

2. **Painel B — Mapa Coroplético por Província**
   - Agrega CCDs por província (CODICE_PROVINCIA)
   - Carrega shapefile de províncias (Com2015_ED50_g.shp)
   - Colore províncias by n de CCDs no painel
   - Destaca: RC (48), NA/Napoli (42), PA (30), CE (28)

**Uso:**
```bash
python3 scripts/02_validate_figure1.py
```

**Saídas** (em `scripts/figures/`):
- `Figure1_PanelA_python.pdf` — Série temporal
- `Figure1_PanelB_python.pdf` — Mapa coroplético por província

**Output Console:**
```
  Municípios no shapefile: 8046
  CCDs carregadas: 245
  Pares matched: 422
  Províncias com CCDs: 26 de 110
```

**⏱️ Tempo:** ~30 segundos

**✅ Validação:** Se os PDFs forem visualmente idênticos aos da Figura 1 do paper, a leitura de dados está correta.

---

### 3️⃣ `03_spatial_spillovers.py` ⭐

**Objetivo:** Estimar o gradiente espacial do efeito da política de dissolução (spillover por distância).

**Metodologia:**
- Constrói painel de "exposição ao tratamento por faixa de distância"
- Usa **Matched DiD** com regressão de painel (PanelOLS)
- Valida tendências paralelas via event study
- Clustering de SE por Província (não por entidade)

**Passo a Passo:**

1. **Calcula Matriz de Distâncias**
   - Projeto: ED50 (EPSG:23032, coordenadas em metros)
   - Calcula distância euclidiana de cada CCD a todos os municípios
   - Output: distance_matrix.parquet (245 CCDs × 8046 municípios)

2. **Classifica Vizinhos em Faixas de Distância**
   - Faixas: 0-10km, 10-20km, 20-30km, 30-50km, 50-100km
   - Para cada município, identifica qual(is) faixa(s) ele pertence relativo a cada CCD
   - Total: 90.3K relações (município-CCD-faixa)

3. **Constrói Painel de Spillover Exposure**
   - Expande pares matched para painel município × ano (1986-2016)
   - Classifica período: pre (evento_time < 0), during (0-2), post_cleanup (>2)
   - Calcula: no de dissoluções do CCD mais próximo (intensidade)
   - Merge: outcomes do admin_panel + código de província
   - Output: spillover_panel.parquet (157K obs)

4. **Estima Matched DiD Espacial (Modelo Principal)**
   - Especificação:
     ```
     Y_it = α_i + γ_t + β₀₋₁₀ × Ring₀₋₁₀ × Post_cleanup + 
                        β₁₀₋₂₀ × Ring₁₀₋₂₀ × Post_cleanup + 
                        ... + ε_it
     ```
   - Clustering: SE agrupados por cod_pro (Província)
   - Filtra: exclui período "during" (gestão comissarial com dados ausentes)
   - Especificações com:
     - Y = share_laurea, education_index, turnover_rate
     - Com e sem interações de intensidade (anel ≤30km)

5. **Valida Tendências Paralelas — Event Study**
   - Estima coeficientes de event-time separados para cada faixa (0-10km, 10-20km)
   - Event window: τ ∈ {-5,...,-2, 0,1,...,9}, omitindo τ=-1
   - Período comissarial (0-2) sombreado no gráfico
   - Verifica se pré-coeficientes (τ<0) são insignificantes

**Uso:**
```bash
python3 scripts/03_spatial_spillovers.py
```

**Saídas** (em `scripts/figures/`):
- `spatial_spillover_gradient.pdf` — Gráfico β_d vs. distância (pre/post)
- `event_study_spillover_neighbors.pdf` — Event study para 0-10km e 10-20km
- `spatial_spillover_results.csv` — Tabela de coeficientes

**Output Console (Exemplo):**
```
  Painel de spillovers: (157296, 13)
  Distribuição por período:
        count      mean       std
  pre           103870  0.291887  0.307387
  during         14363  0.341725  0.296954
  post_cleanup   31985  0.385794  0.288083

  === Modelo: share_laurea (pre vs. post_cleanup, SE por Província) ===
  ring_post_0_10      -0.0719   (SE=0.0106, p<0.001) ***
  ring_post_10_20     -0.0560   (SE=0.0146, p<0.001) ***
  ...

  ✓ Análise de spillovers espaciais concluída!
```

**Key Results:**
- Gradiente espacial: efeito negativo em TODAS as distâncias (0-100km)
- Magnitude decresce com distância: -7.2% (0-10km) → -5.5% (50-100km)
- Significa: CCD atrai indivíduos educados? Ou causa saída? Requer interpretação.

**⏱️ Tempo:** ~5-10 minutos

---

### 4️⃣ `04_heterogeneity_mafia_type.py` ⭐

**Objetivo:** Testar se o efeito varia por tipo de organização mafiosa (Cosa Nostra, 'Ndrangheta, Camorra) com múltiplos ajustes de robustez.

**Metodologia:**
- **Classificação:** por geografia (região ou "core provinces")
- **Estimação:** event study separado por tipo + clustering por província
- **Validação:** testes de pré-tendência (crucial para sub-amostras)
- **Controles:** população (ln_pop) para absorver efeitos de escala

**Passo a Passo:**

1. **Classifica CCDs por Tipo de Máfia — Região Completa**
   - Sicília (cod_reg=19) → Cosa Nostra (67 CCDs)
   - Calábria (cod_reg=18) → 'Ndrangheta (77 CCDs)
   - Campânia (cod_reg=15) → Camorra (84 CCDs)
   - Outras regiões → "Outras" (17 CCDs)

2. **Classifica por Províncias Core (Robustez)**
   - Cosa Nostra: apenas PA (Palermo, 30 CCDs) — coração histórico
   - 'Ndrangheta: apenas RC (Reggio Calabria, 48 CCDs)
   - Camorra: apenas NA + CE (Napoli + Caserta, 71 CCDs)
   - Objetivo: reduzir mistura de dinâmicas criminosas

3. **Strict Matching — Herança de Tipo**
   - Para cada strata (matched pair), identifica tipo do tratado
   - Controles herdam SEMPRE o tipo do seu par tratado
   - Evita comparar Cosa Nostra com controles pareados para Camorra

4. **Extrai Variável de Controle — População**
   - Carrega admin_panel.parquet
   - Agrega POPULAÇÃO_CENSITA por município-ano
   - Calcula: ln_pop (log da população)
   - Merge: na es_panel para controlar por escala

5. **Estima Event Study — RODADA A: Região Completa**
   - Painel: subgrupo filtered para mafia_type ∈ {CN, Nd, Ca}
   - Modelo:
     ```
     Y_it = α_i + γ_t + Σ_τ β_τ × D_τ × Treated + ln_pop + ε_it
     ```
   - Clustering: SE por cod_prov (Província), não por entidade
   - Event window: τ ∈ {-5,...,9}, omitindo τ=-1
   - Output: Coeficientes β_τ com SEs, p-values

6. **Estima Event Study — RODADA B: Províncias Core**
   - Mesma especificação, mas subgrapo filtrado para mafia_type_core
   - Objetivo: testar se eliminar mistura reduz pré-tendência

7. **Compara Pré-Tendência (Dm2_T: 2 anos antes do choque)**
   - Tabela: β_Dm2_T (região vs. core) lado-a-lado
   - Diagnóstico: Se core tem p-value mais alto → classificação geográfica ajudou
   - Resultado esperado: Nenhum τ<0 significativo (validar tendências paralelas)

8. **Gera Visualizações — Event Study Duplo**
   - **Gráfico 1 (robustez):** Grid 2×3 (região/core vs. 3 tipos)
   - **Gráfico 2 (apresentação):** 1×3 (core apenas, mais limpo)
   - Shading: período comissarial (0-2) em laranja
   - Marcas: coeficientes pré-choque significativos em vermelho (⚠️ alerta)

**Uso:**
```bash
python3 scripts/04_heterogeneity_mafia_type.py
```

**Saídas** (em `scripts/figures/`):
- `ccds_by_mafia_type.pdf` — Descritivo (barras, série temporal, mapa)
- `event_study_by_mafia_type_robustez.pdf` — Comparação região/core (grid 2×3)
- `event_study_core_provinces.pdf` — Event study apenas core (grid 1×3, limpo)

**Output Console (Exemplo):**
```
1. Classificação de 245 CCDs por tipo de máfia:
   Camorra        84
   'Ndrangheta    77
   Cosa Nostra    67

  Classificação Core (apenas províncias principais):
   Camorra       71
   'Ndrangheta   48
   Cosa Nostra   30

5g. Event-Study — Região Completa (SE por Província, controle pop)
  === Cosa Nostra (região) | T=49, C=58, obs=1386 ===
    Dm5_T: β=-0.0596 (p=0.073) *
    Dm2_T: β=-0.0236 (p=0.639)   ← OK (insignificante)

  === 'Ndrangheta (região) | T=54, C=65, obs=1375 ===
    Dm5_T: β=+0.0432 (p=0.056) *
    Dm2_T: β=+0.0562 (p=0.048) ** ← ALERTA: pré-tendência

  === Camorra (região) | T=59, C=66, obs=1712 ===
    Dm5_T: β=+0.0579 (p=0.099) *
    Dm2_T: β=+0.0461 (p=0.050) ** ← ALERTA: pré-tendência

5h. Event-Study — Províncias Core (SE por Província, controle pop)
  === Cosa Nostra (core) | T=23, C=29, obs=662 ===
    Dm2_T: β=+0.0211 (p=0.101)   ← Melhorou (agora ns)

  === 'Ndrangheta (core) | T=31, C=43, obs=883 ===
    Dm2_T: β=+0.0241 (p=0.060) * ← Marginal (10% level)

  === Camorra (core) | T=51, C=57, obs=1453 ===
    Dm2_T: β=+0.0527 (p=0.032) ** ← Piorou(?!)

5i. Comparação Dm2_T — Região vs. Core
  Tipo             Região β   Região p     Core β     Core p
  ────────────────────────────────────────────────────────────
  Cosa Nostra      -0.0236      0.639    +0.0211      0.101
  'Ndrangheta      +0.0562      0.048    +0.0241      0.060
  Camorra          +0.0461      0.050    +0.0527      0.032
```

**Key Findings:**
- ⚠️ **Pré-tendências significativas** em sub-amostras por tipo (violação de PP)
- Restrição a core provinces melhora alguns (Cosa Nostra) mas piora outros (Camorra)
- Sugere: design de sub-amostras sofre de heterogeneidade não observada persistente
- **Implicação para monografia:** usar heterogeneidade como exploratória, não principal

**⏱️ Tempo:** ~3-5 minutos

---

## Dados e Saídas

### Estrutura de Inputs
```
replication-package/data/
├── Comuni_commissariati_jan2017.dta       → CCDs
├── Com2015_ED50_g.shp                     → Shapefile municípios (ED50)
├── Com01012015_WGS84.shp                  → Shapefile municípios (WGS84)
├── Muni_Pairing_otherregion.xls           → Pares matched
├── listacomuni.txt                        → Crosswalk codice_cat → ISTAT
├── Amministratori_comunali_*.csv (46)     → Dados de admin. (1986-2016)
└── Comuni_commissariati_archiviati.csv    → Archiviati
```

### Estrutura de Outputs
```
data/processed/                 (intermediários para análise)
├── ccds.parquet                → Lista de 245 CCDs
├── munis_geo.parquet           → 8046 municípios + centroides
├── matched_pairs.parquet       → 422 pares CCD-matched
├── admin_panel.parquet         → Painel bruto administradores (5.4M)
├── outcomes_panel.parquet      → Painel agregado outcomes (279K)
├── archiviati.parquet          → Municípios archiviati
├── distance_matrix.parquet     → Matriz distâncias (CCDs × municípios)
└── spillover_panel.parquet     → Painel exposição spillover (157K)

scripts/figures/                (visualizações finais)
├── Figure1_PanelA_python.pdf   → Série temporal dissoluções
├── Figure1_PanelB_python.pdf   → Mapa por província
├── spatial_spillover_gradient.pdf
├── spatial_spillover_results.csv
├── event_study_spillover_neighbors.pdf
├── ccds_by_mafia_type.pdf
├── event_study_by_mafia_type_robustez.pdf
└── event_study_core_provinces.pdf
```

---

## Troubleshooting

### ❌ Erro: "FileNotFoundError: replication-package/data/..."
**Solução:** Verifique que `replication-package/data/` existe e contém os arquivos CSV/DTA públicos. Não é editável.

### ❌ Erro: "KeyError: 'POPULATION_CENSITA' ou outra coluna"
**Solução:** Problemas de encoding (latin1 vs UTF-8) ou estrutura de CSV alterada. Tente:
```python
pd.read_csv(..., encoding='latin1', keep_default_na=False, na_values=[""])
```

### ❌ Erro: "AbsorbingEffectError" em linearmodels
**Solução:** Alguma variável dummy é perfeitamente prevista pelos efeitos fixos. Use `drop_absorbed=True` no PanelOLS.from_formula().

### ❌ Erro: "exog does not have full column rank"
**Solução:** Colinearidade em sub-amostras pequenas. Use `check_rank=False` e `drop_absorbed=True`.

### ❌ Gráficos saem vazios ou com erros de geometry
**Solução:** Problema com shapefile (projeção, encoding). Verifique:
```python
munis.crs  # Deve ser EPSG:23032 (ED50) ou EPSG:4326 (WGS84)
```

### ❓ Por que os outputs do script X não aparecem?
**Checklist:**
1. Script rodou sem erro? (check exit code no terminal)
2. Outputs anteriores existem? (ex: script 03 precisa de script 01)
3. Venv ativado? (`which python3` deve apontar para `.../venv/bin/python3`)

---

## Referências

- **Paper Original:** Fenizia & Saggio (2024) — "The Mafia's Lasting Economic Legacy" (*Journal of Political Economy*)
- **Dados:** Pacote de replicação público em https://github.com/...
- **Metodologia Espacial:** Conley (1999), Colella et al. (2024)
- **Robustez:** Callaway & Sant'Anna (2021), Power & Sokoloff (2022)

---

## Autores

Scripts originais replicados e estendidos para análise em Python (2024).
Monografia de Economia — UnB, Caio Jardim.

