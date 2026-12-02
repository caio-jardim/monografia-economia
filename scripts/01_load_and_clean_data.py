"""
01_load_and_clean_data.py
=========================
Carrega e limpa os datasets públicos do pacote de replicação de Fenizia & Saggio (2024).
Produz DataFrames prontos para análise e imprime metadados detalhados de cada fonte.

Uso:
    python3 scripts/01_load_and_clean_data.py

Saída:
    - data/processed/ccds.parquet          → Lista de dissoluções (CCDs)
    - data/processed/munis_geo.parquet     → Shapefile de municípios com centroides
    - data/processed/matched_pairs.parquet → Pares do matching (treated + control)
    - data/processed/admin_panel.parquet   → Painel de administradores comunais
    - data/processed/archiviati.parquet    → Municípios investigados mas não dissolvidos
"""

import os
import sys
import warnings
from pathlib import Path

import pandas as pd
import numpy as np
import pyreadstat
import geopandas as gpd

warnings.filterwarnings("ignore", category=FutureWarning)

# ---------------------------------------------------------------------------
# Paths
# ---------------------------------------------------------------------------
ROOT = Path(__file__).resolve().parent.parent
DATA_RAW = ROOT / "replication-package" / "data"
DATA_OUT = ROOT / "data" / "processed"
DATA_OUT.mkdir(parents=True, exist_ok=True)


# ===================================================================
# 1. COMUNI COMMISSARIATI (CCDs) — Lista de Dissoluções
# ===================================================================
print("=" * 70)
print("1. Carregando Comuni_commissariati_jan2017.dta (Lista de CCDs)")
print("=" * 70)

ccds, ccds_meta = pyreadstat.read_dta(
    str(DATA_RAW / "Comuni_commissariati_jan2017.dta"), encoding="latin1"
)

# Renomear colunas para nomes mais claros
ccds = ccds.rename(columns={
    "year_shock": "year_shock",
    "Codicecatastaledelcomune": "codice_cat_orig",
    "CodiceISTATdelcomune": "codice_istat",
    "Sigladellaprovincia": "sigla_prov",
    "CodiceISTATdellaprovincia": "codice_prov",
    "Codicecatastaleattualedelcom": "codice_cat",
    "Sigladellaprovinciaprecedente": "sigla_prov_old",
})

ccds["year_shock"] = ccds["year_shock"].astype(int)
ccds["codice_prov"] = ccds["codice_prov"].astype(int)

print(f"  Dimensão: {ccds.shape}")
print(f"  Colunas: {list(ccds.columns)}")
print(f"  Labels originais: {ccds_meta.column_names_to_labels}")
print(f"  Total de dissoluções (CCDs): {len(ccds)}")
print(f"  Municípios únicos: {ccds['codice_cat'].nunique()}")
print(f"  Período: {ccds['year_shock'].min()} – {ccds['year_shock'].max()}")
print(f"  Dissoluções múltiplas:")
dissolution_counts = ccds.groupby("codice_cat").size().value_counts().sort_index()
for n_times, n_munis in dissolution_counts.items():
    print(f"    {n_munis} municípios dissolvidos {n_times}x")
print()

ccds.to_parquet(DATA_OUT / "ccds.parquet", index=False)


# ===================================================================
# 2. SHAPEFILE DE MUNICÍPIOS — Geografia
# ===================================================================
print("=" * 70)
print("2. Carregando Shapefiles de Municípios")
print("=" * 70)

# Shapefile principal (WGS84 — para mapas interativos / lat-lon)
munis_wgs = gpd.read_file(str(DATA_RAW / "Com01012015_WGS84.shp"))
print(f"  Com01012015_WGS84: {munis_wgs.shape[0]} municípios, CRS={munis_wgs.crs}")
print(f"  Colunas: {[c for c in munis_wgs.columns if c != 'geometry']}")

# Shapefile em ED50 (para cálculo de distâncias em metros)
munis_ed50 = gpd.read_file(str(DATA_RAW / "Com2015_ED50_g.shp"))
print(f"  Com2015_ED50_g: {munis_ed50.shape[0]} municípios, CRS={munis_ed50.crs}")

# Calcular centroides (em coordenadas projetadas ED50 para distâncias corretas)
munis_ed50["centroid"] = munis_ed50.geometry.centroid
munis_ed50["x_centroid"] = munis_ed50["centroid"].x
munis_ed50["y_centroid"] = munis_ed50["centroid"].y

# Shapefile de províncias (para mapas temáticos)
provs = gpd.read_file(str(DATA_RAW / "CMProv2015_ED50_g.shp"))
print(f"  CMProv2015_ED50_g: {provs.shape[0]} províncias, CRS={provs.crs}")

# Criar versão limpa para merge
munis_geo = munis_ed50[["PRO_COM", "COD_REG", "COD_PRO", "COMUNE",
                         "x_centroid", "y_centroid", "geometry"]].copy()
munis_geo = munis_geo.rename(columns={
    "PRO_COM": "pro_com",
    "COD_REG": "cod_reg",
    "COD_PRO": "cod_pro",
    "COMUNE": "comune",
})

print(f"\n  GeoDataFrame de municípios processado: {munis_geo.shape}")
print(f"  Exemplo de centroides (km):")
print(munis_geo[["comune", "x_centroid", "y_centroid"]].head(3).to_string(index=False))
print()

munis_geo.to_parquet(DATA_OUT / "munis_geo.parquet", index=False)


# ===================================================================
# 3. MATCHED PAIRS — Pares do Matching (DiD)
# ===================================================================
print("=" * 70)
print("3. Carregando Muni_Pairing_otherregion.xls (Matched Pairs)")
print("=" * 70)

pairs = pd.read_excel(str(DATA_RAW / "Muni_Pairing_otherregion.xls"))
pairs = pairs.rename(columns={
    "anno": "year_shock",
    "codice_comune_old": "codice_cat",
    "strata": "strata",
    "d0": "d0",  # dummy para o ano do choque (=1 para ambos no par)
    "ln_imp_tm1": "ln_imp_tm1",
})
pairs["year_shock"] = pairs["year_shock"].astype(int)

# Identificar tratados: municípios que aparecem na lista de CCDs
treated_codes = set(ccds["codice_cat"].unique())
pairs["treated"] = pairs["codice_cat"].isin(treated_codes).astype(int)

n_strata = pairs["strata"].nunique()
n_treated = pairs[pairs["treated"] == 1].shape[0]
n_control = pairs[pairs["treated"] == 0].shape[0]

print(f"  Dimensão: {pairs.shape}")
print(f"  Colunas: {list(pairs.columns)}")
print(f"  Número de strata (pares): {n_strata}")
print(f"  Tratados: {n_treated}, Controles: {n_control}")
print(f"  Período: {pairs['year_shock'].min()} – {pairs['year_shock'].max()}")
print(f"  Peso (ln_imp_tm1) — média: {pairs['ln_imp_tm1'].mean():.3f}, "
      f"std: {pairs['ln_imp_tm1'].std():.3f}")
print()

pairs.to_parquet(DATA_OUT / "matched_pairs.parquet", index=False)


# ===================================================================
# 4. AMMINISTRATORI COMUNALI — Painel de Políticos
# ===================================================================
print("=" * 70)
print("4. Carregando CSVs de Administradores Comunais (1986-2020)")
print("=" * 70)

admin_files = sorted(DATA_RAW.glob("Amministratori_comunali_31dic*.csv"))
print(f"  Encontrados {len(admin_files)} arquivos anuais")

admin_frames = []
for f in admin_files:
    year = int(f.stem.split("dic")[-1])
    df = pd.read_csv(
        str(f), sep=";", encoding="latin1", low_memory=False,
        keep_default_na=False, na_values=[""],
    )
    df["anno_riferimento"] = year
    admin_frames.append(df)

admin = pd.concat(admin_frames, ignore_index=True)

# Limpar nomes de colunas (remover espaços, padronizar)
admin.columns = [c.strip().upper() for c in admin.columns]

print(f"  Painel completo: {admin.shape}")
print(f"  Colunas: {list(admin.columns)}")
print(f"  Anos: {sorted(admin['ANNO_RIFERIMENTO'].unique())[:5]} ... "
      f"{sorted(admin['ANNO_RIFERIMENTO'].unique())[-5:]}")
print(f"  Registros por ano (amostra):")
print(admin.groupby("ANNO_RIFERIMENTO").size().tail(5).to_string())
print()

admin.to_parquet(DATA_OUT / "admin_panel.parquet", index=False)


# ===================================================================
# 4b. CONSTRUIR OUTCOMES MUNICÍPIO × ANO a partir dos administradores
# ===================================================================
print("=" * 70)
print("4b. Construindo variáveis de outcome (município × ano)")
print("=" * 70)

# --- Mapeamento ordinal de escolaridade ---
EDUCATION_ORDINAL = {
    "NESSUN TITOLO DI STUDIO POSSEDUTO": 0,
    "SA LEGGERE E SCRIVERE - SENZA TITOLO DI STUDIO": 0,
    "3^ ELEMENTARE - PROSCIOGLIMENTO": 1,
    "LICENZA ELEMENTARE": 1,
    "LICENZA DI SCUOLA MEDIA INF. O TITOLI EQUIPOLLENTI": 2,
    "LICENZA MEDIA INFERIORE": 2,
    "TITOLI O DIPLOMI PROFESSIONALI POST LIC.ELEMENTARE": 2,
    "TITOLI O DIPLOMI PROFESSIONALI POST MEDIA INFER.": 3,
    "LICENZA DI SCUOLA MEDIA SUP. O TITOLI EQUIPOLLENTI": 4,
    "LICENZA MEDIA SUPERIORE": 4,
    "TITOLI O DIPLOMI PROFESSIONALI POST MEDIA SUPER.": 4,
    "LAUREA  BREVE": 5,
    "LAUREA": 6,
    "SPECIALIZZAZIONE POST LAUREA / DOTTORATO DI RICERCA": 7,
    "ALTRI TITOLI  POST-LAUREA": 7,
}
LAUREA_THRESHOLD = 5  # diploma universitario ou acima

admin["edu_ordinal"] = admin["TITOLO_DI_STUDIO"].map(EDUCATION_ORDINAL)
admin["has_laurea"] = (admin["edu_ordinal"] >= LAUREA_THRESHOLD).astype(float)
# Missing education → NaN (excluído das médias)
admin.loc[admin["edu_ordinal"].isna(), "has_laurea"] = np.nan

# --- Identificador de político (para calcular turnover) ---
admin["politician_id"] = (
    admin["COGNOME"].astype(str).str.strip().str.upper() + "_"
    + admin["NOME"].astype(str).str.strip().str.upper() + "_"
    + admin["DATA_NASCITA"].astype(str).str.strip()
)

# --- Indicador de commissario (gestão extraordinária = efeito direto de CCD) ---
admin["is_commissario"] = admin["DESCRIZIONE_CARICA"].astype(str).str.contains(
    r"[Cc]ommissar|[Cc]ommissione [Ss]traordinaria", regex=True
).astype(int)

# --- Converter ISTAT_CODICE_COMUNE para numérico ---
admin["pro_com"] = pd.to_numeric(admin["ISTAT_CODICE_COMUNE"], errors="coerce")
admin = admin.dropna(subset=["pro_com"])
admin["pro_com"] = admin["pro_com"].astype(int)

# --- Filtrar apenas giunta (sindaco, vicesindaco, assessori) para educação ---
# LIVELLO_CARICA: 10=Sindaco, 20=Vicesindaco, 50=Assessore
giunta = admin[admin["LIVELLO_CARICA"].isin([10, 20, 50])].copy()

# --- Agregar por município × ano ---

# a) Educação da giunta
edu_muni = (
    giunta.groupby(["pro_com", "ANNO_RIFERIMENTO"])
    .agg(
        share_laurea=("has_laurea", "mean"),
        education_index=("edu_ordinal", "mean"),
        n_giunta=("has_laurea", "count"),
    )
    .reset_index()
)

# b) Commissario presente (qualquer cargo naquele ano)
comm_muni = (
    admin.groupby(["pro_com", "ANNO_RIFERIMENTO"])["is_commissario"]
    .max()
    .reset_index()
    .rename(columns={"is_commissario": "commissario"})
)

# c) Turnover: proporção de políticos novos (não presentes no ano anterior)
#    Approach: merge-based (vectorized) instead of loop
admin_ids = admin[["pro_com", "ANNO_RIFERIMENTO", "politician_id"]].drop_duplicates()

# Criar cópia deslocada: se político existia no ano anterior
prev_year = admin_ids[["pro_com", "ANNO_RIFERIMENTO", "politician_id"]].copy()
prev_year["ANNO_RIFERIMENTO"] = prev_year["ANNO_RIFERIMENTO"] + 1
prev_year["was_present"] = 1

# Merge: marcar quem já existia no ano anterior
merged_turnover = admin_ids.merge(
    prev_year, on=["pro_com", "ANNO_RIFERIMENTO", "politician_id"], how="left",
)
merged_turnover["is_new"] = merged_turnover["was_present"].isna().astype(int)

# Agregar: taxa de turnover por município × ano
turnover_df = (
    merged_turnover.groupby(["pro_com", "ANNO_RIFERIMENTO"])["is_new"]
    .mean()
    .reset_index()
    .rename(columns={"is_new": "turnover_rate"})
)

# --- Juntar tudo num painel de outcomes ---
outcomes = edu_muni.merge(comm_muni, on=["pro_com", "ANNO_RIFERIMENTO"], how="outer")
outcomes = outcomes.merge(turnover_df, on=["pro_com", "ANNO_RIFERIMENTO"], how="outer")
outcomes = outcomes.rename(columns={"ANNO_RIFERIMENTO": "anno"})

print(f"  Painel de outcomes: {outcomes.shape}")
print(f"  Municípios: {outcomes['pro_com'].nunique()}")
print(f"  Anos: {outcomes['anno'].min()} – {outcomes['anno'].max()}")
print(f"  Variáveis:")
print(f"    share_laurea     — média: {outcomes['share_laurea'].mean():.3f}")
print(f"    education_index  — média: {outcomes['education_index'].mean():.2f}")
print(f"    commissario      — prevalência: {outcomes['commissario'].mean():.4f}")
print(f"    turnover_rate    — média: {outcomes['turnover_rate'].mean():.3f}")
print()

outcomes.to_parquet(DATA_OUT / "outcomes_panel.parquet", index=False)


# ===================================================================
# 5. COMUNI ARCHIVIATI — Investigados mas não dissolvidos
# ===================================================================
print("=" * 70)
print("5. Carregando Comuni_Archiviati.dta")
print("=" * 70)

archiviati, arch_meta = pyreadstat.read_dta(
    str(DATA_RAW / "Comuni_Archiviati.dta"), encoding="latin1"
)

print(f"  Dimensão: {archiviati.shape}")
print(f"  Colunas: {list(archiviati.columns)}")
print(f"  Descrição: Municípios investigados por infiltração mafiosa")
print(f"  mas cujo processo foi arquivado (sem dissolução)")
print(archiviati.head().to_string())
print()

archiviati.to_parquet(DATA_OUT / "archiviati.parquet", index=False)


# ===================================================================
# RESUMO FINAL
# ===================================================================
print("=" * 70)
print("RESUMO — Arquivos processados salvos em:", DATA_OUT)
print("=" * 70)
for f in sorted(DATA_OUT.glob("*.parquet")):
    df_check = pd.read_parquet(f)
    print(f"  {f.name:30s}  →  {df_check.shape[0]:>6,} linhas × {df_check.shape[1]:>3} cols")

print("\n✓ Dados prontos para análise em Python!")
print("  Use pd.read_parquet('data/processed/<nome>.parquet') nos scripts seguintes.")
