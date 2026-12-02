"""
04_heterogeneity_mafia_type.py
===============================
Extensão 1: Heterogeneidade Organizacional por Tipo de Máfia.

Analisa se o impacto da Dissolução de Conselhos Municipais varia de acordo com
a estrutura da máfia local (Cosa Nostra, 'Ndrangheta ou Camorra).

Estratégia:
  1. Classifica os municípios dissolvidos por tipo de organização mafiosa
     usando a localização geográfica (região Sul da Itália):
       - Sicília (cod_reg=19)      → Cosa Nostra
       - Calábria (cod_reg=18)     → 'Ndrangheta
       - Campânia (cod_reg=15)     → Camorra
       - Outros (Puglia=16, Lazio=12, etc.) → Outras / Mista

  2. Cruza com o índice de presença mafiosa de Dugato et al. (2020)
     quando disponível (mafia_pointmap_class.dta/csv)

  3. Prepara a base para rodar regressões de event-study separadas por tipo,
     conforme o modelo do paper:
       Y_it = α_i + γ_rt + Σ_τ β_τ × D_τ × Treated_i + ε_it
     rodado separadamente por mafia_type ∈ {CosaNostra, Ndrangheta, Camorra}

Dados utilizados (públicos):
  - Comuni_commissariati_jan2017.dta → CCDs
  - Com01012015_WGS84.shp → identificar região de cada município
  - Muni_Pairing_otherregion.xls → matched pairs
  - Amministratori comunais (CSV) → para contexto político

Uso:
    python3 scripts/04_heterogeneity_mafia_type.py

Saída:
    - data/processed/ccds_by_mafia_type.parquet
    - figures/ccds_by_mafia_type.pdf
    - figures/event_study_by_mafia_type.pdf (com dados simulados)
"""

from pathlib import Path
import pandas as pd
import numpy as np
import pyreadstat
import geopandas as gpd
import matplotlib.pyplot as plt
from matplotlib.patches import Patch

ROOT = Path(__file__).resolve().parent.parent
DATA_RAW = ROOT / "replication-package" / "data"
DATA_OUT = ROOT / "data" / "processed"
FIG_DIR = Path(__file__).resolve().parent / "figures"
DATA_OUT.mkdir(parents=True, exist_ok=True)
FIG_DIR.mkdir(parents=True, exist_ok=True)


# ===================================================================
# Mapeamento de regiões → tipo de organização mafiosa
# ===================================================================
# Baseado na literatura criminológica italiana:
#   - Cosa Nostra: predominante na Sicília
#   - 'Ndrangheta: predominante na Calábria
#   - Camorra: predominante na Campânia
#   - Sacra Corona Unita: Puglia (menor presença)
#   - Infiltrações em outras regiões classificadas como "Outras/Mista"

MAFIA_TYPE_MAP = {
    19: "Cosa Nostra",    # Sicilia
    18: "'Ndrangheta",    # Calabria
    15: "Camorra",        # Campania
    16: "SCU/Outras",     # Puglia
}

MAFIA_COLORS = {
    "Cosa Nostra": "#d62728",   # vermelho
    "'Ndrangheta": "#1f77b4",   # azul
    "Camorra": "#2ca02c",       # verde
    "SCU/Outras": "#ff7f0e",    # laranja
    "Outras": "#9467bd",        # roxo
}

# Províncias "core" — coração histórico de cada organização
# Referência: Catanzaro (2020), Ferrara & Ferraro (2021)
CORE_PROVINCES = {
    82: "Cosa Nostra",    # Palermo (PA) — 30 CCDs
    80: "'Ndrangheta",    # Reggio Calabria (RC) — 48 CCDs
    63: "Camorra",        # Napoli (NA) — 42 CCDs
    61: "Camorra",        # Caserta (CE) — 29 CCDs
}


# ===================================================================
# 1. Carregar e classificar CCDs por tipo de máfia
# ===================================================================
print("=" * 70)
print("EXTENSÃO: Heterogeneidade por Tipo de Organização Mafiosa")
print("=" * 70)

# Carregar CCDs
ccds, _ = pyreadstat.read_dta(
    str(DATA_RAW / "Comuni_commissariati_jan2017.dta"), encoding="latin1"
)
ccds["year_shock"] = ccds["year_shock"].astype(int)
ccds = ccds.rename(columns={
    "Codicecatastaleattualedelcom": "codice_cat",
    "CodiceISTATdelcomune": "codice_istat",
    "CodiceISTATdellaprovincia": "codice_prov",
    "Sigladellaprovinciaprecedente": "sigla_prov",
})
ccds["pro_com"] = ccds["codice_istat"].astype(int)
ccds["codice_prov"] = ccds["codice_prov"].astype(int)

# Carregar shapefile para obter cod_reg de cada município
munis = gpd.read_file(str(DATA_RAW / "Com01012015_WGS84.shp"))

# Merge CCDs → shapefile para obter região
ccds_geo = ccds.merge(
    munis[["PRO_COM", "COD_REG", "COD_PROV", "COMUNE"]],
    left_on="pro_com",
    right_on="PRO_COM",
    how="left",
)

# Classificar tipo de máfia baseado na região
ccds_geo["mafia_type"] = ccds_geo["COD_REG"].map(MAFIA_TYPE_MAP).fillna("Outras")

# Classificação restrita: apenas províncias "core" de cada organização
ccds_geo["mafia_type_core"] = ccds_geo["COD_PROV"].map(CORE_PROVINCES)

print(f"\n1. Classificação de {len(ccds_geo)} CCDs por tipo de máfia:")
print(ccds_geo["mafia_type"].value_counts().to_string())
print(f"\n  Classificação Core (apenas províncias principais):")
print(ccds_geo["mafia_type_core"].value_counts(dropna=False).to_string())


# ===================================================================
# 2. Estatísticas descritivas por tipo de máfia
# ===================================================================
print("\n" + "=" * 70)
print("2. Estatísticas descritivas por tipo de organização mafiosa")
print("=" * 70)

# Tabela cruzada: tipo × período
ccds_geo["periodo"] = pd.cut(
    ccds_geo["year_shock"],
    bins=[1990, 1995, 2000, 2005, 2010, 2016],
    labels=["1991-95", "1996-00", "2001-05", "2006-10", "2011-16"],
)

cross_tab = pd.crosstab(ccds_geo["mafia_type"], ccds_geo["periodo"], margins=True)
print("\nDistribuição temporal por tipo de máfia:")
print(cross_tab.to_string())

# Dissoluções repetidas por tipo
repeat_by_type = (
    ccds_geo.groupby(["codice_cat", "mafia_type"])
    .size()
    .reset_index(name="n_dissolutions")
    .groupby("mafia_type")["n_dissolutions"]
    .describe()
)
print("\nMúltiplas dissoluções por tipo:")
print(repeat_by_type[["count", "mean", "max"]].to_string())


# ===================================================================
# 3. Vincular com Matched Pairs
# ===================================================================
print("\n" + "=" * 70)
print("3. Vinculando classificação mafiosa aos pares matched")
print("=" * 70)

pairs = pd.read_excel(str(DATA_RAW / "Muni_Pairing_otherregion.xls"), keep_default_na=False)
pairs = pairs.rename(columns={
    "anno": "year_shock",
    "codice_comune_old": "codice_cat",
})
# Identificar tratados: municípios na lista de CCDs
treated_codes_set = set(ccds["codice_cat"].unique())
pairs["treated"] = pairs["codice_cat"].isin(treated_codes_set).astype(int)

# Classificação dos tratados: CCD → mafia_type + mafia_type_core
treated_type = (
    ccds_geo[["codice_cat", "mafia_type", "mafia_type_core", "year_shock"]]
    .drop_duplicates(subset=["codice_cat", "year_shock"])
)

# Merge: cada par herda o tipo de máfia do tratado no seu strata
pairs_typed = pairs.merge(
    treated_type,
    on=["codice_cat", "year_shock"],
    how="left",
)

# Para controles: herdar tipo do tratado no mesmo strata (strict matching)
# drop_duplicates garante 1 tipo por strata → controles SEMPRE usam o seu par
strata_type = (
    pairs_typed[pairs_typed["treated"] == 1]
    [["strata", "mafia_type", "mafia_type_core"]]
    .rename(columns={"mafia_type": "mafia_type_strata",
                     "mafia_type_core": "mafia_type_core_strata"})
    .drop_duplicates(subset=["strata"])
)
pairs_typed = pairs_typed.merge(strata_type, on="strata", how="left")
pairs_typed["mafia_type_final"] = pairs_typed["mafia_type"].fillna(
    pairs_typed["mafia_type_strata"]
)
pairs_typed["mafia_type_core_final"] = pairs_typed["mafia_type_core"].fillna(
    pairs_typed["mafia_type_core_strata"]
)

print(f"  Pares com classificação mafiosa: {pairs_typed['mafia_type_final'].notna().sum()}/{len(pairs_typed)}")
print(f"\n  Distribuição de pares por tipo:")
print(pairs_typed.groupby(["mafia_type_final", "treated"]).size().unstack(fill_value=0).to_string())

# Salvar
pairs_typed.to_parquet(DATA_OUT / "ccds_by_mafia_type.parquet", index=False)


# ===================================================================
# 4. Visualização: CCDs por tipo de máfia
# ===================================================================
print("\n4. Gerando visualizações...")

fig, axes = plt.subplots(1, 3, figsize=(18, 5))

# 4a. Barras: CCDs por tipo
ax = axes[0]
type_counts = ccds_geo["mafia_type"].value_counts()
colors = [MAFIA_COLORS.get(t, "gray") for t in type_counts.index]
bars = ax.bar(range(len(type_counts)), type_counts.values, color=colors, edgecolor="white")
ax.set_xticks(range(len(type_counts)))
ax.set_xticklabels(type_counts.index, rotation=45, ha="right")
ax.set_ylabel("Nº de Dissoluções")
ax.set_title("CCDs por Tipo de Organização\nMafiosa", fontweight="bold")
ax.spines["top"].set_visible(False)
ax.spines["right"].set_visible(False)
for bar, val in zip(bars, type_counts.values):
    ax.text(bar.get_x() + bar.get_width()/2, bar.get_height() + 1,
            str(val), ha="center", va="bottom", fontsize=10)

# 4b. Evolução temporal por tipo
ax = axes[1]
for mtype in ["Cosa Nostra", "'Ndrangheta", "Camorra"]:
    subset = ccds_geo[ccds_geo["mafia_type"] == mtype]
    yearly = subset.groupby("year_shock").size()
    ax.plot(yearly.index, yearly.values, label=mtype,
            color=MAFIA_COLORS[mtype], linewidth=2, marker="o", markersize=4)
ax.legend(fontsize=9)
ax.set_xlabel("Ano")
ax.set_ylabel("Nº de Dissoluções")
ax.set_title("Evolução Temporal por Tipo\nde Máfia", fontweight="bold")
ax.spines["top"].set_visible(False)
ax.spines["right"].set_visible(False)
ax.grid(axis="y", alpha=0.3)

# 4c. Mapa: localização dos CCDs por tipo
ax = axes[2]
# Carregar shapefile ED50 para mapa base
munis_ed50 = gpd.read_file(str(DATA_RAW / "Com2015_ED50_g.shp"))
# Plot base (Itália inteira)
italy_border = munis_ed50.dissolve()
italy_border.plot(ax=ax, facecolor="whitesmoke", edgecolor="gray", linewidth=0.3)

# Plot CCDs como pontos coloridos por tipo
ccds_points = ccds_geo.dropna(subset=["PRO_COM"]).merge(
    munis_ed50[["PRO_COM", "geometry"]].rename(columns={"geometry": "geom_ed50"}),
    on="PRO_COM",
    how="left",
)
ccds_points = gpd.GeoDataFrame(ccds_points, geometry="geom_ed50")
ccds_points["centroid_pt"] = ccds_points.geometry.centroid
ccds_points = ccds_points.set_geometry("centroid_pt")

for mtype, color in MAFIA_COLORS.items():
    subset = ccds_points[ccds_points["mafia_type"] == mtype]
    if len(subset) > 0:
        subset.plot(ax=ax, color=color, markersize=15, alpha=0.7, label=mtype)

ax.legend(fontsize=8, loc="upper left")
ax.set_title("Localização Geográfica dos CCDs\npor Tipo de Máfia", fontweight="bold")
ax.axis("off")

fig.tight_layout()
fig.savefig(str(FIG_DIR / "ccds_by_mafia_type.pdf"), dpi=300)
print(f"  Salvo: {FIG_DIR / 'ccds_by_mafia_type.pdf'}")


# ===================================================================
# 5. Event-Study por Tipo de Máfia — com Ajustes de Robustez
# ===================================================================
print("\n" + "=" * 70)
print("5. Event-Study por Tipo de Máfia — Ajustes de Robustez")
print("=" * 70)

# --- 5a. Carregar crosswalk codice_catastale → ISTAT ---
xwalk = pd.read_csv(
    str(DATA_RAW / "listacomuni.txt"), sep=";",
    keep_default_na=False, na_values=[""],
    encoding="latin1",
)
xwalk = xwalk.rename(columns={"Istat": "istat", "CodFisco": "codice_cat"})
xwalk["pro_com"] = xwalk["istat"].astype(int)
cat_to_procom = xwalk[["codice_cat", "pro_com"]].drop_duplicates(subset=["codice_cat"])
print(f"  Crosswalk listacomuni: {len(cat_to_procom)} mappings")

# --- 5b. Carregar outcomes reais ---
outcomes_path = DATA_OUT / "outcomes_panel.parquet"
if not outcomes_path.exists():
    print("  AVISO: outcomes_panel.parquet não encontrado.")
    print("  Execute scripts/01_load_and_clean_data.py primeiro.")
    import sys
    sys.exit(1)

outcomes = pd.read_parquet(outcomes_path)
print(f"  Outcomes carregados: {outcomes.shape}")

# --- 5c. Extrair população (ln_pop) e província do admin_panel ---
admin_path = DATA_OUT / "admin_panel.parquet"
if admin_path.exists():
    admin_pop = pd.read_parquet(
        admin_path,
        columns=["ISTAT_CODICE_COMUNE", "ANNO_RIFERIMENTO",
                  "POPOLAZIONE_CENSITA", "CODICE_PROVINCIA"],
    )
    pop = (
        admin_pop
        .groupby(["ISTAT_CODICE_COMUNE", "ANNO_RIFERIMENTO"])
        .agg(pop=("POPOLAZIONE_CENSITA", "first"),
             codice_prov_admin=("CODICE_PROVINCIA", "first"))
        .reset_index()
    )
    pop = pop.rename(columns={"ISTAT_CODICE_COMUNE": "pro_com",
                               "ANNO_RIFERIMENTO": "anno"})
    pop["pro_com"] = pop["pro_com"].astype(int)
    pop["anno"] = pop["anno"].astype(int)
    pop["ln_pop"] = np.log(pop["pop"].astype(float).clip(lower=1))
    print(f"  População extraída: {len(pop)} obs município-ano")
    HAS_POP = True
else:
    print("  AVISO: admin_panel.parquet não encontrado — sem controle de população.")
    pop = pd.DataFrame()
    HAS_POP = False

# Mapeamento pro_com → COD_PROV via shapefile (para todos os municípios)
prov_map = (
    munis[["PRO_COM", "COD_PROV"]]
    .rename(columns={"PRO_COM": "pro_com", "COD_PROV": "cod_prov"})
    .drop_duplicates(subset=["pro_com"])
)

# --- 5d. Mapear codice_cat → pro_com nos matched pairs ---
pairs_mapped = pairs_typed.merge(cat_to_procom, on="codice_cat", how="left")
n_mapped = pairs_mapped["pro_com"].notna().sum()
print(f"  Pares com pro_com mapeado: {n_mapped}/{len(pairs_mapped)}")

# --- 5e. Construir painel de event-study ---
EVENT_WINDOW = list(range(-5, 10))  # -5 a +9
OMIT = -1
YEAR_MIN, YEAR_MAX = 1986, 2016

panel_rows = []
for _, row in pairs_mapped.iterrows():
    yr_shock = int(row["year_shock"])
    codice_cat = row["codice_cat"]
    pro_com_val = row.get("pro_com")
    treated = int(row["treated"])
    strata = row["strata"]
    mafia_type = row.get("mafia_type_final", "Unknown")
    mafia_type_core = row.get("mafia_type_core_final", np.nan)

    for year in range(max(YEAR_MIN, yr_shock - 5), min(YEAR_MAX, yr_shock + 9) + 1):
        event_time = year - yr_shock
        if event_time not in EVENT_WINDOW:
            continue
        panel_rows.append({
            "codice_cat": codice_cat,
            "pro_com": int(pro_com_val) if pd.notna(pro_com_val) else 0,
            "anno": year,
            "year_shock": yr_shock,
            "event_time": event_time,
            "treated": treated,
            "strata": strata,
            "mafia_type": mafia_type,
            "mafia_type_core": mafia_type_core,
        })

es_panel = pd.DataFrame(panel_rows)

# Merge com outcomes
es_panel = es_panel.merge(outcomes, on=["pro_com", "anno"], how="left")

# Merge com população
if HAS_POP:
    es_panel = es_panel.merge(pop[["pro_com", "anno", "ln_pop"]], on=["pro_com", "anno"], how="left")
    n_pop = es_panel["ln_pop"].notna().sum()
    print(f"  Obs com população: {n_pop}/{len(es_panel)}")

# Merge com província (via shapefile)
es_panel = es_panel.merge(prov_map, on="pro_com", how="left")

n_with_y = es_panel["share_laurea"].notna().sum()
print(f"  Painel event-study: {es_panel.shape}")
print(f"  Obs com outcome (share_laurea): {n_with_y}/{len(es_panel)}")

# --- 5f. Função de estimação ---
try:
    from linearmodels.panel import PanelOLS

    def run_event_study(panel_sub, dep_var, event_window, omit,
                        cluster_col="cod_prov", controls=None):
        """Estima event-study com SE agrupados por província."""
        sub = panel_sub.dropna(subset=[dep_var]).copy()
        if len(sub) < 50:
            return None, []

        # Limpar controles com missing
        if controls:
            sub = sub.dropna(subset=controls)

        if len(sub) < 50:
            return None, []

        # Dummies de event-time × treated
        D_cols = []
        for t in event_window:
            if t == omit:
                continue
            col_safe = f"Dm{abs(t)}_T" if t < 0 else f"D{t}_T"
            sub[col_safe] = (
                (sub["event_time"] == t) & (sub["treated"] == 1)
            ).astype(int)
            D_cols.append(col_safe)

        # Regressores
        regressors = D_cols[:]
        if controls:
            regressors.extend(controls)

        # Index
        sub["entity_id"] = (
            sub["codice_cat"].astype(str) + "_" + sub["treated"].astype(str)
        )
        sub = sub.set_index(["entity_id", "anno"])

        formula = f"{dep_var} ~ {' + '.join(regressors)} + EntityEffects + TimeEffects"
        model = PanelOLS.from_formula(formula, data=sub, check_rank=False, drop_absorbed=True)
        result = model.fit(
            cov_type="clustered", cluster_entity=False,
            clusters=sub[cluster_col],
        )
        # Coletar D_cols efetivamente estimados (após absorção)
        D_cols_estimated = [c for c in D_cols if c in result.params.index]
        return result, D_cols_estimated

    dep_var = "share_laurea"
    main_types = ["Cosa Nostra", "'Ndrangheta", "Camorra"]
    controls = ["ln_pop"] if HAS_POP else None

    # =================================================================
    # RODADA A: Região Completa (baseline + clustering por província
    #           + controle de população)
    # =================================================================
    print("\n" + "=" * 70)
    print("5g. Event-Study — Região Completa (SE por Província, controle pop)")
    print("=" * 70)

    results_region = {}
    for mtype in main_types:
        sub = es_panel[es_panel["mafia_type"] == mtype].copy()
        n_treated = sub[sub["treated"] == 1]["codice_cat"].nunique()
        n_control = sub[sub["treated"] == 0]["codice_cat"].nunique()

        result, D_cols = run_event_study(
            sub, dep_var, EVENT_WINDOW, OMIT,
            cluster_col="cod_prov", controls=controls,
        )
        if result is None:
            print(f"\n  [{mtype}] Obs insuficientes. Pulando.")
            continue

        results_region[mtype] = (result, D_cols)
        print(f"\n  === {mtype} (região) | T={n_treated}, C={n_control}, obs={result.nobs} ===")

        # Pre-trend check: coeficientes τ < 0
        pre_cols = [c for c in D_cols if c.startswith("Dm")]
        has_pretrend = False
        for c in pre_cols:
            p = result.pvalues[c]
            b = result.params[c]
            star = " ***" if p < 0.01 else " **" if p < 0.05 else " *" if p < 0.10 else ""
            if p < 0.10:
                has_pretrend = True
            print(f"    {c}: β={b:+.4f} (p={p:.3f}){star}")

        if has_pretrend:
            print(f"  ⚠ ALERTA: pré-tendência significativa detectada para {mtype}")
        else:
            print(f"  ✓ Sem pré-tendência significativa para {mtype}")

    # =================================================================
    # RODADA B: Províncias Core (robustez — coração histórico)
    # =================================================================
    print("\n" + "=" * 70)
    print("5h. Event-Study — Províncias Core (SE por Província, controle pop)")
    print("=" * 70)
    print("  Core: PA (Cosa Nostra), RC ('Ndrangheta), NA+CE (Camorra)")

    results_core = {}
    for mtype in main_types:
        sub = es_panel[es_panel["mafia_type_core"] == mtype].copy()
        n_treated = sub[sub["treated"] == 1]["codice_cat"].nunique()
        n_control = sub[sub["treated"] == 0]["codice_cat"].nunique()

        if n_treated == 0:
            print(f"\n  [{mtype}] Sem tratados core. Pulando.")
            continue

        result, D_cols = run_event_study(
            sub, dep_var, EVENT_WINDOW, OMIT,
            cluster_col="cod_prov", controls=controls,
        )
        if result is None:
            print(f"\n  [{mtype}] Obs insuficientes (core). Pulando.")
            continue

        results_core[mtype] = (result, D_cols)
        print(f"\n  === {mtype} (core) | T={n_treated}, C={n_control}, obs={result.nobs} ===")

        pre_cols = [c for c in D_cols if c.startswith("Dm")]
        has_pretrend = False
        for c in pre_cols:
            p = result.pvalues[c]
            b = result.params[c]
            star = " ***" if p < 0.01 else " **" if p < 0.05 else " *" if p < 0.10 else ""
            if p < 0.10:
                has_pretrend = True
            print(f"    {c}: β={b:+.4f} (p={p:.3f}){star}")

        if has_pretrend:
            print(f"  ⚠ ALERTA: pré-tendência significativa detectada para {mtype} (core)")
        else:
            print(f"  ✓ Sem pré-tendência significativa para {mtype} (core)")

    # =================================================================
    # COMPARAÇÃO: Dm2_T região vs. core
    # =================================================================
    print("\n" + "=" * 70)
    print("5i. Comparação Dm2_T — Região vs. Core")
    print("=" * 70)
    print(f"  {'Tipo':<20} {'Região β':>10} {'Região p':>10} {'Core β':>10} {'Core p':>10}")
    print("  " + "-" * 62)
    for mtype in main_types:
        reg_str, core_str = "—", "—"
        reg_p, core_p = "—", "—"
        if mtype in results_region:
            r = results_region[mtype][0]
            if "Dm2_T" in r.params.index:
                reg_str = f"{r.params['Dm2_T']:+.4f}"
                reg_p = f"{r.pvalues['Dm2_T']:.3f}"
        if mtype in results_core:
            r = results_core[mtype][0]
            if "Dm2_T" in r.params.index:
                core_str = f"{r.params['Dm2_T']:+.4f}"
                core_p = f"{r.pvalues['Dm2_T']:.3f}"
        print(f"  {mtype:<20} {reg_str:>10} {reg_p:>10} {core_str:>10} {core_p:>10}")

    # =================================================================
    # GRÁFICO: Event-Study (2 linhas: região / core)
    # =================================================================
    event_times = sorted([t for t in EVENT_WINDOW if t != OMIT])
    D_cols_plot = []
    for t in event_times:
        D_cols_plot.append(f"Dm{abs(t)}_T" if t < 0 else f"D{t}_T")

    n_types = len(main_types)
    fig, axes = plt.subplots(2, n_types, figsize=(6 * n_types, 10), sharey="row")

    for row_idx, (label, results_dict) in enumerate([
        ("Região Completa", results_region),
        ("Províncias Core", results_core),
    ]):
        for col_idx, mtype in enumerate(main_types):
            ax = axes[row_idx, col_idx]

            if mtype not in results_dict:
                ax.text(0.5, 0.5, "Dados insuficientes",
                        ha="center", va="center", transform=ax.transAxes,
                        fontsize=11, color="gray")
                ax.set_title(f"{mtype}\n({label})", fontweight="bold",
                             color=MAFIA_COLORS[mtype], fontsize=11)
                ax.spines["top"].set_visible(False)
                ax.spines["right"].set_visible(False)
                continue

            result, D_cols_r = results_dict[mtype]
            coefs = [result.params.get(c, np.nan) for c in D_cols_plot]
            ses = [result.std_errors.get(c, np.nan) for c in D_cols_plot]

            ci_lo = [b - 1.96 * s for b, s in zip(coefs, ses)]
            ci_hi = [b + 1.96 * s for b, s in zip(coefs, ses)]

            ax.fill_between(event_times, ci_lo, ci_hi,
                            alpha=0.15, color=MAFIA_COLORS[mtype])
            ax.plot(event_times, coefs, "o-", color=MAFIA_COLORS[mtype],
                    linewidth=2, markersize=5)
            ax.axhline(0, color="gray", linestyle="--", linewidth=0.8)
            ax.axvline(-0.5, color="gray", linestyle=":", linewidth=0.8)

            # Marcar coeficientes pré-choque significativos
            for i, t in enumerate(event_times):
                if t < 0:
                    col = D_cols_plot[i]
                    if col in result.pvalues.index and result.pvalues[col] < 0.05:
                        ax.plot(t, coefs[i], "s", color="red", markersize=10,
                                zorder=5, markeredgecolor="darkred")

            ax.set_xlabel("Event Time (τ)", fontsize=10)
            if col_idx == 0:
                ax.set_ylabel(f"β_τ ({dep_var})", fontsize=10)
            ax.set_title(f"{mtype}\n({label})", fontweight="bold",
                         color=MAFIA_COLORS[mtype], fontsize=11)
            ax.spines["top"].set_visible(False)
            ax.spines["right"].set_visible(False)
            ax.grid(axis="y", alpha=0.3)

    fig.suptitle(
        "Event-Study por Tipo de Máfia — Validação de Tendências Paralelas\n"
        "(Y = share_laurea, SE agrupados por Província, controle de população)",
        fontsize=13, fontweight="bold", y=1.02,
    )
    fig.tight_layout()
    fig.savefig(str(FIG_DIR / "event_study_by_mafia_type_robustez.pdf"),
                dpi=300, bbox_inches="tight")
    print(f"\n  Gráfico salvo: {FIG_DIR / 'event_study_by_mafia_type_robustez.pdf'}")

    # --- Gráfico separado: apenas Core (mais limpo para a monografia) ---
    if results_core:
        n_core = len(results_core)
        fig2, axes2 = plt.subplots(1, n_core, figsize=(6 * n_core, 5), sharey=True)
        if n_core == 1:
            axes2 = [axes2]

        for idx, (mtype, (result, D_cols_r)) in enumerate(results_core.items()):
            ax = axes2[idx]
            coefs = [result.params.get(c, np.nan) for c in D_cols_plot]
            ses = [result.std_errors.get(c, np.nan) for c in D_cols_plot]

            ci_lo = [b - 1.96 * s for b, s in zip(coefs, ses)]
            ci_hi = [b + 1.96 * s for b, s in zip(coefs, ses)]

            ax.fill_between(event_times, ci_lo, ci_hi,
                            alpha=0.15, color=MAFIA_COLORS[mtype])
            ax.plot(event_times, coefs, "o-", color=MAFIA_COLORS[mtype],
                    linewidth=2, markersize=5)
            ax.axhline(0, color="gray", linestyle="--", linewidth=0.8)
            ax.axvline(-0.5, color="gray", linestyle=":", linewidth=0.8)
            ax.set_xlabel("Event Time (τ)", fontsize=11)
            if idx == 0:
                ax.set_ylabel(f"β_τ ({dep_var})", fontsize=11)
            ax.set_title(f"{mtype} (Core)", fontweight="bold",
                         color=MAFIA_COLORS[mtype], fontsize=13)
            ax.spines["top"].set_visible(False)
            ax.spines["right"].set_visible(False)
            ax.grid(axis="y", alpha=0.3)

        fig2.suptitle(
            "Event-Study — Províncias Core\n"
            "(SE por Província, controle de população)",
            fontsize=14, fontweight="bold", y=1.03,
        )
        fig2.tight_layout()
        fig2.savefig(str(FIG_DIR / "event_study_core_provinces.pdf"),
                     dpi=300, bbox_inches="tight")
        print(f"  Gráfico salvo: {FIG_DIR / 'event_study_core_provinces.pdf'}")

except ImportError:
    print("  AVISO: 'linearmodels' não instalado. Instale com: pip install linearmodels")


print("\n✓ Análise de heterogeneidade por tipo de máfia concluída!")
print("  Arquivos salvos em:", DATA_OUT)
