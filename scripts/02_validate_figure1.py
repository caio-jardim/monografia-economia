"""
02_validate_figure1.py
======================
Replica a Figura 1 de Fenizia & Saggio (2024) para validar a leitura dos dados.

  Painel A: Série temporal — nº de CCDs por ano (1991-2016)
  Painel B: Mapa coroplético — nº de CCDs por província

Referência em Stata (codes/Figure1.do):
  - Panel A: collapse (sum) shock_b, by(year_shock) → line plot
  - Panel B: spmap n_shocks usando CMProv2015_ED50_g → mapa por província

Uso:
    python3 scripts/02_validate_figure1.py

Saída:
    - figures/Figure1_PanelA_python.pdf
    - figures/Figure1_PanelB_python.pdf
"""

from pathlib import Path
import pandas as pd
import numpy as np
import pyreadstat
import geopandas as gpd
import matplotlib.pyplot as plt
import matplotlib.colors as mcolors

ROOT = Path(__file__).resolve().parent.parent
DATA_RAW = ROOT / "replication-package" / "data"
FIG_DIR = Path(__file__).resolve().parent / "figures"
FIG_DIR.mkdir(parents=True, exist_ok=True)


# ===================================================================
# Carregar dados
# ===================================================================
ccds, _ = pyreadstat.read_dta(
    str(DATA_RAW / "Comuni_commissariati_jan2017.dta"), encoding="latin1"
)
ccds["year_shock"] = ccds["year_shock"].astype(int)


# ===================================================================
# PAINEL A — Série temporal de dissoluções por ano
# ===================================================================
print("Gerando Painel A: Série temporal de CCDs por ano...")

ccds_by_year = ccds.groupby("year_shock").size().reset_index(name="n_ccds")

fig, ax = plt.subplots(figsize=(10, 5))
ax.plot(
    ccds_by_year["year_shock"],
    ccds_by_year["n_ccds"],
    color="black",
    linewidth=2.5,
    marker="",
)
ax.set_title(
    "City Council Dismissals due to Mafia Infiltration",
    fontsize=14,
    fontweight="bold",
)
ax.set_xlabel("")
ax.set_ylabel("")
ax.text(
    0.5, 0.95, "1991–2016",
    transform=ax.transAxes, ha="center", va="top", fontsize=11, style="italic",
)
ax.set_xlim(1990, 2017)
ax.set_xticks(range(1991, 2017, 2))
ax.spines["top"].set_visible(False)
ax.spines["right"].set_visible(False)
ax.grid(axis="y", alpha=0.3)

fig.tight_layout()
fig.savefig(str(FIG_DIR / "Figure1_PanelA_python.pdf"), dpi=300)
print(f"  Salvo: {FIG_DIR / 'Figure1_PanelA_python.pdf'}")

# Imprimir tabela de validação
print("\n  Validação — CCDs por ano:")
print(ccds_by_year.to_string(index=False))
print(f"\n  Total: {ccds_by_year['n_ccds'].sum()} dissoluções")


# ===================================================================
# PAINEL B — Mapa coroplético por província
# ===================================================================
print("\nGerando Painel B: Mapa de CCDs por província...")

# Agregar dissoluções por sigla da província (campo usado no Stata)
ccds_by_prov = (
    ccds.groupby("Sigladellaprovinciaprecedente")
    .size()
    .reset_index(name="n_shocks")
    .rename(columns={"Sigladellaprovinciaprecedente": "SIGLA"})
)

# Carregar shapefile de províncias
provs = gpd.read_file(str(DATA_RAW / "CMProv2015_ED50_g.shp"))

# Merge — províncias sem CCDs recebem 0
provs = provs.merge(ccds_by_prov, on="SIGLA", how="left")
provs["n_shocks"] = provs["n_shocks"].fillna(0).astype(int)

# Classificação por bins (como no Stata: 0, 1, 4, 7, 48)
bins = [-1, 0, 1, 4, 7, 48]
labels = ["0", "1", "2–4", "5–7", "8+"]
provs["shock_cat"] = pd.cut(provs["n_shocks"], bins=bins, labels=labels)

# Paleta OrRd com branco para 0
from matplotlib.colors import ListedColormap
base_cmap = plt.cm.OrRd
colors_list = ["white"] + [base_cmap(i / 4) for i in range(1, 5)]
cmap = ListedColormap(colors_list)

fig, ax = plt.subplots(figsize=(10, 12))
provs.plot(
    column="shock_cat",
    ax=ax,
    legend=True,
    cmap=cmap,
    edgecolor="gray",
    linewidth=0.3,
    categorical=True,
    legend_kwds={"loc": "lower left", "title": "Nº de CCDs", "fontsize": 9},
    missing_kwds={"color": "white", "edgecolor": "gray"},
)
ax.set_title(
    "City Council Dismissals by Province (1991–2016)",
    fontsize=14,
    fontweight="bold",
)
ax.axis("off")

fig.tight_layout()
fig.savefig(str(FIG_DIR / "Figure1_PanelB_python.pdf"), dpi=300)
print(f"  Salvo: {FIG_DIR / 'Figure1_PanelB_python.pdf'}")

# Estatísticas de validação
print(f"\n  Províncias com CCDs: {(provs['n_shocks'] > 0).sum()} de {len(provs)}")
print(f"  Top 5 províncias por nº de dissoluções:")
top5 = provs.nlargest(5, "n_shocks")[["SIGLA", "PROVINCIA", "n_shocks"]]
print(top5.to_string(index=False))

print("\n✓ Figura 1 replicada com sucesso!")
