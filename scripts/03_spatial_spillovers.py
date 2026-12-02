"""
03_spatial_spillovers.py
========================
Extensão 2: Investigação de Spillovers Espaciais Granulares.

Analisa o decaimento do efeito da política de Dissolução de Conselhos Municipais
conforme a distância, indo além do teste básico de 20km de Fenizia & Saggio (2024).

Metodologia:
  1. Calcula centroides de todos os municípios italianos (projeção ED50 em metros)
  2. Para cada CCD, identifica municípios vizinhos em faixas de distância
     (0-10km, 10-20km, 20-30km, 30-50km, 50-100km)
  3. Constrói um painel município-ano de "exposição ao tratamento" por faixa
  4. Estima um modelo Matched DiD espacial usando regressão de painel:
       Y_it = α_i + γ_rt + Σ_d β_d × Ring_d × Post_it + ε_it
  5. Plota o gradiente espacial β_d vs. distância

Dados utilizados (todos públicos):
  - Comuni_commissariati_jan2017.dta → CCDs
  - Muni_Pairing_otherregion.xls → pares matched
  - Com2015_ED50_g.shp → centroides de municípios

Uso:
    python3 scripts/03_spatial_spillovers.py

Saída:
    - data/processed/distance_matrix.parquet
    - data/processed/spillover_panel.parquet
    - figures/spatial_spillover_gradient.pdf
"""

from pathlib import Path
import pandas as pd
import numpy as np
import pyreadstat
import geopandas as gpd
import matplotlib.pyplot as plt
from scipy.spatial.distance import cdist

ROOT = Path(__file__).resolve().parent.parent
DATA_RAW = ROOT / "replication-package" / "data"
DATA_OUT = ROOT / "data" / "processed"
FIG_DIR = Path(__file__).resolve().parent / "figures"
DATA_OUT.mkdir(parents=True, exist_ok=True)
FIG_DIR.mkdir(parents=True, exist_ok=True)


# ===================================================================
# 1. Carregar dados
# ===================================================================
print("=" * 70)
print("EXTENSÃO: Spillovers Espaciais Granulares")
print("=" * 70)

# CCDs
ccds, _ = pyreadstat.read_dta(
    str(DATA_RAW / "Comuni_commissariati_jan2017.dta"), encoding="latin1"
)
ccds["year_shock"] = ccds["year_shock"].astype(int)
ccds = ccds.rename(columns={
    "Codicecatastaleattualedelcom": "codice_cat",
    "CodiceISTATdelcomune": "codice_istat",
})

# Matched pairs
pairs = pd.read_excel(str(DATA_RAW / "Muni_Pairing_otherregion.xls"))
pairs = pairs.rename(columns={
    "anno": "year_shock",
    "codice_comune_old": "codice_cat",
})
# Identificar tratados: municípios na lista de CCDs
treated_codes = set(ccds["codice_cat"].unique()) | set(ccds["Codicecatastaledelcomune"].unique())
pairs["treated"] = pairs["codice_cat"].isin(treated_codes).astype(int)

# Shapefile de municípios em ED50 (projeção métrica)
munis = gpd.read_file(str(DATA_RAW / "Com2015_ED50_g.shp"))
munis["centroid"] = munis.geometry.centroid
munis["x_centroid"] = munis["centroid"].x
munis["y_centroid"] = munis["centroid"].y
print(f"  Municípios no shapefile: {len(munis)}")
print(f"  CCDs carregadas: {len(ccds)}")
print(f"  Pares matched: {len(pairs)}")


# ===================================================================
# 2. Mapear códigos cadastrais → coordenadas ISTAT
# ===================================================================
print("\n2. Vinculando CCDs às coordenadas dos municípios...")

# Para fazer o merge CCD → shapefile, precisamos vincular codice_istat
# O shapefile usa PRO_COM (código numérico ISTAT composto)
# CCDs usam codice_istat (string ISTAT) → converter para inteiro
ccds["pro_com"] = ccds["codice_istat"].astype(int)

# Merge CCDs com coordenadas
ccds_geo = ccds.merge(
    munis[["PRO_COM", "x_centroid", "y_centroid"]],
    left_on="pro_com",
    right_on="PRO_COM",
    how="left",
)

n_matched = ccds_geo["x_centroid"].notna().sum()
print(f"  CCDs com coordenadas: {n_matched}/{len(ccds_geo)}")

# Remover CCDs sem coordenadas (muitas devem casar)
ccds_geo = ccds_geo.dropna(subset=["x_centroid"])


# ===================================================================
# 3. Calcular matriz de distâncias CCD → todos os municípios
# ===================================================================
print("\n3. Calculando matriz de distâncias (CCD → todos os municípios)...")

# Coordenadas dos CCDs (tratados)
coords_treated = ccds_geo[["x_centroid", "y_centroid"]].values

# Coordenadas de todos os municípios
coords_all = munis[["x_centroid", "y_centroid"]].values

# Distância euclidiana em metros → converter para km
dist_matrix = cdist(coords_treated, coords_all) / 1000.0

print(f"  Matriz: {dist_matrix.shape} (CCDs × Municípios)")
print(f"  Distância mínima: {dist_matrix[dist_matrix > 0].min():.1f} km")
print(f"  Distância máxima: {dist_matrix.max():.1f} km")


# ===================================================================
# 4. Classificar municípios por faixas de distância (rings)
# ===================================================================
print("\n4. Classificando municípios em faixas de distância...")

# Definir faixas de distância (em km)
DISTANCE_RINGS = [
    (0, 10, "0-10km"),
    (10, 20, "10-20km"),
    (20, 30, "20-30km"),
    (30, 50, "30-50km"),
    (50, 100, "50-100km"),
]

# Para cada município, encontrar se está em algum ring de algum CCD
# e qual o year_shock correspondente
ring_records = []

for i, (_, ccd_row) in enumerate(ccds_geo.iterrows()):
    yr = int(ccd_row["year_shock"])
    distances = dist_matrix[i, :]

    for d_min, d_max, ring_label in DISTANCE_RINGS:
        mask = (distances >= d_min) & (distances < d_max)
        neighbor_idxs = np.where(mask)[0]

        for idx in neighbor_idxs:
            muni_pro_com = munis.iloc[idx]["PRO_COM"]
            ring_records.append({
                "pro_com_neighbor": int(muni_pro_com),
                "year_shock": yr,
                "ring": ring_label,
                "distance_km": round(distances[idx], 2),
                "pro_com_treated": int(ccd_row["pro_com"]),
            })

rings_df = pd.DataFrame(ring_records)

# Remover vizinhos que são eles mesmos CCDs (para evitar contaminar o controle)
treated_pro_coms = set(ccds_geo["pro_com"].astype(int).values)
rings_df = rings_df[~rings_df["pro_com_neighbor"].isin(treated_pro_coms)]

print(f"  Total de relações (vizinho, CCD, ring): {len(rings_df)}")
for ring_label in [r[2] for r in DISTANCE_RINGS]:
    n = rings_df[rings_df["ring"] == ring_label]["pro_com_neighbor"].nunique()
    print(f"    {ring_label}: {n} municípios vizinhos únicos")


# ===================================================================
# 5. Construir painel de spillovers
# ===================================================================
print("\n5. Construindo painel de exposição a spillovers...")

# Para cada vizinho, criar indicador de exposição pós-CCD
# Um município pode estar exposto a múltiplos CCDs em anos diferentes
# Usamos o CCD mais próximo (menor distância) como referência

# Encontrar o CCD mais próximo por vizinho
closest = (
    rings_df.sort_values("distance_km")
    .groupby("pro_com_neighbor")
    .first()
    .reset_index()
)

# Criar painel: município × ano (1988-2016, como no paper)
YEAR_MIN, YEAR_MAX = 1988, 2016
years = range(YEAR_MIN, YEAR_MAX + 1)

panel_rows = []
for _, row in closest.iterrows():
    pro_com = row["pro_com_neighbor"]
    yr_shock = row["year_shock"]
    ring = row["ring"]
    dist = row["distance_km"]

    for year in years:
        event_time = year - yr_shock
        post = int(year >= yr_shock)
        # Classificar período: pre / during (comissário, 0-2 anos) / post_cleanup
        if event_time < 0:
            period = "pre"
        elif event_time <= 2:
            period = "during"
        else:
            period = "post_cleanup"
        panel_rows.append({
            "pro_com": pro_com,
            "anno": year,
            "year_shock": yr_shock,
            "event_time": event_time,
            "post": post,
            "period": period,
            "post_cleanup": int(period == "post_cleanup"),
            "ring": ring,
            "distance_km": dist,
            "exposed": post,
        })

spillover_panel = pd.DataFrame(panel_rows)

# Adicionar informações geográficas (inclui COD_PRO para clustering por província)
spillover_panel = spillover_panel.merge(
    munis[["PRO_COM", "COD_REG", "COD_PRO"]].rename(
        columns={"PRO_COM": "pro_com", "COD_REG": "cod_reg", "COD_PRO": "cod_pro"}
    ),
    on="pro_com",
    how="left",
)

# Criar variável de FE região×ano
spillover_panel["regione_anno"] = (
    spillover_panel["cod_reg"].astype(str) + "_" + spillover_panel["anno"].astype(str)
)

print(f"  Painel de spillovers: {spillover_panel.shape}")
print(f"  Municípios vizinhos: {spillover_panel['pro_com'].nunique()}")
print(f"  Anos: {YEAR_MIN}–{YEAR_MAX}")

# Salvar
spillover_panel.to_parquet(DATA_OUT / "spillover_panel.parquet", index=False)
rings_df.to_parquet(DATA_OUT / "distance_rings.parquet", index=False)
print(f"  Salvos em: {DATA_OUT}")


# ===================================================================
# 6. Estatísticas descritivas dos rings
# ===================================================================
print("\n6. Estatísticas descritivas por faixa de distância:")

ring_stats = (
    closest.groupby("ring")
    .agg(
        n_neighbors=("pro_com_neighbor", "nunique"),
        dist_mean=("distance_km", "mean"),
        dist_min=("distance_km", "min"),
        dist_max=("distance_km", "max"),
    )
    .reindex([r[2] for r in DISTANCE_RINGS])
)
print(ring_stats.to_string())


# ===================================================================
# 7. Visualização: Distribuição de vizinhos por ring
# ===================================================================
print("\n7. Gerando gráfico de distribuição por ring...")

fig, axes = plt.subplots(1, 2, figsize=(14, 5))

# Painel esquerdo: histograma de distâncias
ax = axes[0]
ax.hist(closest["distance_km"], bins=50, color="steelblue", edgecolor="white", alpha=0.8)
ax.set_xlabel("Distância ao CCD mais próximo (km)", fontsize=11)
ax.set_ylabel("Nº de municípios", fontsize=11)
ax.set_title("Distribuição de Distâncias\nCCD→Vizinhos", fontsize=12, fontweight="bold")
ax.spines["top"].set_visible(False)
ax.spines["right"].set_visible(False)

# Painel direito: nº de vizinhos por ring
ax = axes[1]
ring_order = [r[2] for r in DISTANCE_RINGS]
counts = closest["ring"].value_counts().reindex(ring_order).fillna(0)
bars = ax.bar(range(len(counts)), counts.values, color="coral", edgecolor="white")
ax.set_xticks(range(len(counts)))
ax.set_xticklabels(ring_order, rotation=45, ha="right")
ax.set_ylabel("Nº de municípios vizinhos", fontsize=11)
ax.set_title("Municípios por Faixa de Distância", fontsize=12, fontweight="bold")
ax.spines["top"].set_visible(False)
ax.spines["right"].set_visible(False)

# Adicionar rótulos nas barras
for bar, val in zip(bars, counts.values):
    ax.text(
        bar.get_x() + bar.get_width() / 2, bar.get_height() + 5,
        str(int(val)), ha="center", va="bottom", fontsize=10,
    )

fig.tight_layout()
fig.savefig(str(FIG_DIR / "spatial_spillover_rings.pdf"), dpi=300)
print(f"  Salvo: {FIG_DIR / 'spatial_spillover_rings.pdf'}")


# ===================================================================
# 8. Carregar outcomes reais e estimar DiD Espacial
# ===================================================================
print("\n" + "=" * 70)
print("8. Modelo de DiD Espacial — Outcomes Reais (Pós-Limpeza)")
print("=" * 70)

# --- 8a. Variável de Intensidade de Infiltração ---
n_diss = ccds.groupby("codice_cat").size().reset_index(name="n_dissolutions")
codice_to_procom = (
    ccds[["codice_cat", "pro_com"]]
    .drop_duplicates(subset=["codice_cat"])
)
n_diss = n_diss.merge(codice_to_procom, on="codice_cat", how="left")

closest_with_intensity = closest.merge(
    n_diss[["pro_com", "n_dissolutions"]].rename(
        columns={"pro_com": "pro_com_treated"}
    ),
    on="pro_com_treated",
    how="left",
)
closest_with_intensity["n_dissolutions"] = closest_with_intensity[
    "n_dissolutions"
].fillna(1).astype(int)

spillover_panel = spillover_panel.merge(
    closest_with_intensity[["pro_com_neighbor", "n_dissolutions"]].rename(
        columns={"pro_com_neighbor": "pro_com"}
    ),
    on="pro_com",
    how="left",
)
spillover_panel["n_dissolutions"] = spillover_panel["n_dissolutions"].fillna(1).astype(int)

print(f"  Intensidade (n_dissolutions do CCD de referência):")
print(spillover_panel.groupby("n_dissolutions")["pro_com"].nunique().to_string())

# --- 8b. Carregar outcomes reais ---
outcomes_path = DATA_OUT / "outcomes_panel.parquet"
if not outcomes_path.exists():
    print("  AVISO: outcomes_panel.parquet não encontrado.")
    print("  Execute scripts/01_load_and_clean_data.py primeiro.")
    import sys
    sys.exit(1)

outcomes = pd.read_parquet(outcomes_path)
print(f"\n  Outcomes carregados: {outcomes.shape}")

spillover_panel = spillover_panel.merge(
    outcomes, on=["pro_com", "anno"], how="left",
)

n_with_outcome = spillover_panel["share_laurea"].notna().sum()
print(f"  Obs com outcome (share_laurea): {n_with_outcome}/{len(spillover_panel)}")

# --- 8c. Diagnóstico do período de intervenção ---
print("\n  Distribuição de observações por período:")
print(spillover_panel.groupby("period")["share_laurea"].agg(["count", "mean", "std"]).to_string())

print("\n  NOTA: Período 'during' (event_time 0–2) inclui gestão por comissários.")
print("  Excluindo 'during' para evitar viés nos estimadores de spillover.")

# --- 8d. Filtrar: manter apenas pre + post_cleanup ---
DURING_WINDOW = 2  # anos de gestão comissarial (0, 1, 2)
panel_clean = spillover_panel[spillover_panel["period"] != "during"].copy()

print(f"\n  Painel limpo (sem 'during'): {panel_clean.shape}")
print(f"  Obs removidas: {len(spillover_panel) - len(panel_clean)}")

# --- 8e. Estimar modelos ---
try:
    from linearmodels.panel import PanelOLS

    # Criar dummies de ring × post_cleanup
    for ring_label in [r[2] for r in DISTANCE_RINGS]:
        col_name = f"ring_post_{ring_label.replace('-','_').replace('km','')}"
        panel_clean[col_name] = (
            (panel_clean["ring"] == ring_label).astype(int)
            * panel_clean["post_cleanup"]
        )

    # Interações ring × post_cleanup × intensidade (centrada)
    panel_clean["intensity_centered"] = panel_clean["n_dissolutions"] - 1
    for ring_label in [r[2] for r in DISTANCE_RINGS]:
        col_base = f"ring_post_{ring_label.replace('-','_').replace('km','')}"
        col_int = f"{col_base}_x_intensity"
        panel_clean[col_int] = (
            panel_clean[col_base] * panel_clean["intensity_centered"]
        )

    # Preparar para PanelOLS
    panel = panel_clean.dropna(subset=["share_laurea"]).copy()
    panel = panel.set_index(["pro_com", "anno"])

    ring_post_cols = sorted([c for c in panel.columns if c.startswith("ring_post_") and "_x_" not in c])

    # ================================================================
    # MODELO 1: Gradiente espacial (pre vs. post_cleanup)
    #           SE agrupados por Província
    # ================================================================
    print("\n" + "=" * 70)
    print("8e. Modelos DiD — pre vs. post_cleanup (SE agrupados por Província)")
    print("=" * 70)

    dep_vars = ["share_laurea", "education_index", "turnover_rate"]

    for dep_var in dep_vars:
        panel_y = panel.dropna(subset=[dep_var])
        if len(panel_y) < 100:
            print(f"\n  [{dep_var}] Obs insuficientes ({len(panel_y)}). Pulando.")
            continue

        formula = f"{dep_var} ~ {' + '.join(ring_post_cols)} + EntityEffects + TimeEffects"
        print(f"\n  === Modelo: {dep_var} (pre vs. post_cleanup, SE por Província) ===")
        print(f"  Obs: {len(panel_y)}")

        model = PanelOLS.from_formula(formula, data=panel_y)
        result = model.fit(
            cov_type="clustered",
            cluster_entity=False,
            clusters=panel_y["cod_pro"],
        )
        print(result.summary.tables[1])

    # ================================================================
    # MODELO 2: Com interação de intensidade (share_laurea, rings ≤30km)
    # ================================================================
    ring_int_cols = sorted([c for c in panel.columns if "_x_intensity" in c])
    inner_ring_labels = ["0_10", "10_20", "20_30"]
    inner_int_cols = [
        f"ring_post_{r}_x_intensity" for r in inner_ring_labels
        if f"ring_post_{r}_x_intensity" in panel.columns
    ]

    panel_y = panel.dropna(subset=["share_laurea"])
    if len(panel_y) >= 100 and inner_int_cols:
        all_regressors = ring_post_cols + inner_int_cols
        formula_int = f"share_laurea ~ {' + '.join(all_regressors)} + EntityEffects + TimeEffects"
        print(f"\n  === Modelo: share_laurea (com intensidade, rings ≤30km) ===")
        print(f"  Obs: {len(panel_y)}")

        model_int = PanelOLS.from_formula(formula_int, data=panel_y, check_rank=False)
        result_int = model_int.fit(
            cov_type="clustered",
            cluster_entity=False,
            clusters=panel_y["cod_pro"],
        )
        print(result_int.summary.tables[1])

    # ================================================================
    # GRÁFICO 1: Gradiente espacial (share_laurea, pós-limpeza)
    # ================================================================
    panel_y = panel.dropna(subset=["share_laurea"])
    formula = f"share_laurea ~ {' + '.join(ring_post_cols)} + EntityEffects + TimeEffects"
    model = PanelOLS.from_formula(formula, data=panel_y)
    result = model.fit(
        cov_type="clustered", cluster_entity=False, clusters=panel_y["cod_pro"],
    )

    ring_midpoints = [5, 15, 25, 40, 75]
    betas = [result.params[c] for c in ring_post_cols]
    ses = [result.std_errors[c] for c in ring_post_cols]

    fig, ax = plt.subplots(figsize=(8, 5))
    ax.errorbar(
        ring_midpoints, betas, yerr=[1.96 * s for s in ses],
        fmt="o-", color="darkred", capsize=5, linewidth=2, markersize=8,
    )
    ax.axhline(0, color="gray", linestyle="--", linewidth=0.8)
    ax.set_xlabel("Distância ao município tratado (km)", fontsize=12)
    ax.set_ylabel("Coeficiente β (spillover)", fontsize=12)
    ax.set_title(
        "Gradiente Espacial do Efeito de Spillover\n"
        "(Y = Share Laurea, pre vs. post_cleanup, SE por Província)",
        fontsize=13, fontweight="bold",
    )
    ax.set_xticks(ring_midpoints)
    ax.set_xticklabels(["0–10", "10–20", "20–30", "30–50", "50–100"])
    ax.spines["top"].set_visible(False)
    ax.spines["right"].set_visible(False)
    ax.grid(axis="y", alpha=0.3)

    fig.tight_layout()
    fig.savefig(str(FIG_DIR / "spatial_spillover_gradient.pdf"), dpi=300)
    print(f"\n  Gráfico salvo: {FIG_DIR / 'spatial_spillover_gradient.pdf'}")

    # ================================================================
    # 9. Event Study para vizinhos (0-10km e 10-20km)
    # ================================================================
    print("\n" + "=" * 70)
    print("9. Event Study de Spillover — Vizinhos 0-10km e 10-20km")
    print("=" * 70)

    # Usar painel completo (sem excluir 'during') para mostrar toda a dinâmica
    panel_es = spillover_panel.dropna(subset=["share_laurea"]).copy()

    # Restringir event window: τ ∈ [-5, ..., +9]
    ES_MIN, ES_MAX = -5, 9
    ES_OMIT = -1
    panel_es = panel_es[
        (panel_es["event_time"] >= ES_MIN) & (panel_es["event_time"] <= ES_MAX)
    ].copy()

    # Criar dummies de event-time × ring (nomes sem "-" para o parser)
    for t in range(ES_MIN, ES_MAX + 1):
        if t == ES_OMIT:
            continue
        t_label = f"m{abs(t)}" if t < 0 else str(t)
        for ring_label in ["0-10km", "10-20km"]:
            ring_safe = ring_label.replace("-", "_").replace("km", "")
            col = f"es_{ring_safe}_t{t_label}"
            panel_es[col] = (
                (panel_es["event_time"] == t)
                & (panel_es["ring"] == ring_label)
            ).astype(int)

    panel_es = panel_es.set_index(["pro_com", "anno"])

    fig, axes = plt.subplots(1, 2, figsize=(14, 5), sharey=True)

    for idx, ring_label in enumerate(["0-10km", "10-20km"]):
        ring_safe = ring_label.replace("-", "_").replace("km", "")
        es_cols = []
        event_times_plot = []
        for t in range(ES_MIN, ES_MAX + 1):
            if t == ES_OMIT:
                continue
            t_label = f"m{abs(t)}" if t < 0 else str(t)
            col = f"es_{ring_safe}_t{t_label}"
            es_cols.append(col)
            event_times_plot.append(t)

        # Estimar usando todo o painel (controle: outros rings)
        formula_es = f"share_laurea ~ {' + '.join(es_cols)} + EntityEffects + TimeEffects"

        panel_y = panel_es.dropna(subset=["share_laurea"])
        model_es = PanelOLS.from_formula(formula_es, data=panel_y)
        result_es = model_es.fit(
            cov_type="clustered", cluster_entity=False, clusters=panel_y["cod_pro"],
        )

        coefs = [result_es.params.get(c, np.nan) for c in es_cols]
        ses_es = [result_es.std_errors.get(c, np.nan) for c in es_cols]

        ci_lo = [b - 1.96 * s for b, s in zip(coefs, ses_es)]
        ci_hi = [b + 1.96 * s for b, s in zip(coefs, ses_es)]

        ax = axes[idx]
        ax.fill_between(event_times_plot, ci_lo, ci_hi, alpha=0.15, color="darkred")
        ax.plot(event_times_plot, coefs, "o-", color="darkred", linewidth=2, markersize=5)
        ax.axhline(0, color="gray", linestyle="--", linewidth=0.8)
        ax.axvline(-0.5, color="gray", linestyle=":", linewidth=0.8, label="CCD")
        # Sombrear período comissarial (during: 0, 1, 2)
        ax.axvspan(-0.5, 2.5, alpha=0.08, color="orange", label="Comissário")
        ax.set_xlabel("Event Time (τ = anos desde CCD vizinho)", fontsize=11)
        if idx == 0:
            ax.set_ylabel("Coeficiente β_τ (share_laurea)", fontsize=11)
        ax.set_title(f"Vizinhos {ring_label}", fontsize=13, fontweight="bold")
        ax.spines["top"].set_visible(False)
        ax.spines["right"].set_visible(False)
        ax.grid(axis="y", alpha=0.3)
        ax.legend(fontsize=9, loc="upper left")

        # Imprimir coeficientes
        print(f"\n  --- Event-Study: {ring_label} ---")
        for t, b, s in zip(event_times_plot, coefs, ses_es):
            sig = "*" if abs(b / s) > 1.96 else ""
            print(f"    τ={t:+d}: β={b:+.4f} (SE={s:.4f}){sig}")

    fig.suptitle(
        "Event Study — Spillover sobre Vizinhos\n"
        "(Y = Share Laurea, SE agrupados por Província)",
        fontsize=14, fontweight="bold", y=1.03,
    )
    fig.tight_layout()
    fig.savefig(str(FIG_DIR / "event_study_spillover_neighbors.pdf"),
                dpi=300, bbox_inches="tight")
    print(f"\n  Gráfico salvo: {FIG_DIR / 'event_study_spillover_neighbors.pdf'}")

    # ================================================================
    # 10. Tabela de Resultados Consolidada
    # ================================================================
    print("\n" + "=" * 70)
    print("10. Tabela de Resultados (SE robustos por Província)")
    print("=" * 70)

    # Re-estimar os 3 modelos para montar tabela
    table_rows = []
    panel_tbl = panel.copy()

    for dep_var in dep_vars:
        panel_y = panel_tbl.dropna(subset=[dep_var])
        if len(panel_y) < 100:
            continue

        formula = f"{dep_var} ~ {' + '.join(ring_post_cols)} + EntityEffects + TimeEffects"
        model = PanelOLS.from_formula(formula, data=panel_y)
        result = model.fit(
            cov_type="clustered", cluster_entity=False, clusters=panel_y["cod_pro"],
        )

        for col in ring_post_cols:
            b = result.params[col]
            se = result.std_errors[col]
            p = result.pvalues[col]
            stars = "***" if p < 0.01 else "**" if p < 0.05 else "*" if p < 0.10 else ""
            table_rows.append({
                "Outcome": dep_var,
                "Ring": col.replace("ring_post_", "").replace("_", "-") + "km",
                "β": round(b, 4),
                "SE": round(se, 4),
                "p-value": round(p, 4),
                "Sig": stars,
            })

    results_table = pd.DataFrame(table_rows)
    results_pivot = results_table.pivot_table(
        index="Ring", columns="Outcome",
        values=["β", "SE", "Sig"], aggfunc="first",
    )
    print("\n  Resultados DiD (pre vs. post_cleanup):")
    print(results_table.to_string(index=False))

    # Salvar tabela como CSV
    results_table.to_csv(str(FIG_DIR / "spatial_spillover_results.csv"), index=False)
    print(f"\n  Tabela salva: {FIG_DIR / 'spatial_spillover_results.csv'}")

except ImportError:
    print("  AVISO: 'linearmodels' não instalado. Instale com:")
    print("    pip install linearmodels")


print("\n✓ Análise de spillovers espaciais concluída!")
