# Monografia — Economia (UnB)

**Autor:** Caio Jardim

Replicação e extensão de Fenizia & Saggio (2024), *Organized Crime and Economic Growth: Evidence from Municipalities Infiltrated by the Mafia*, American Economic Review 114(7): 2171–2200. DOI: [10.1257/aer.20221687](https://doi.org/10.1257/aer.20221687).

A análise em Python replica a Figura 1 do artigo e estende o estudo com **spillovers espaciais** da dissolução de câmaras municipais infiltradas pela máfia e **heterogeneidade por tipo de máfia**.

## Estrutura

| Pasta | Conteúdo |
|---|---|
| `scripts/` | Scripts de análise (`01` a `04`), documentação (`README.md`) e texto do capítulo 4 |
| `scripts/figures/` | Figuras geradas |
| `data/processed/` | Painéis processados em Parquet, gerados por `01_load_and_clean_data.py` |
| `replication-package/` | Códigos Stata (`master.do`, `codes/`), figuras e README do pacote original dos autores |

## Dados brutos (não incluídos)

A pasta `replication-package/data/` (~1,5 GB) **não está neste repositório**: os dados pertencem ao pacote de replicação original. Para rodar do zero, baixe o pacote no openICPSR e coloque os arquivos em `replication-package/data/`:

> Fenizia, Alessandra, and Saggio, Raffaele. *Data and Code for Organized Crime and Economic Growth.* American Economic Association / ICPSR, 2024. https://doi.org/10.3886/E197843V1

Os painéis já processados em `data/processed/` permitem rodar os scripts `02` a `04` sem os dados brutos.

## Como rodar

```bash
python3 -m venv venv && source venv/bin/activate
pip install pandas numpy geopandas pyreadstat linearmodels matplotlib scipy pyarrow
python scripts/01_load_and_clean_data.py   # requer replication-package/data/
python scripts/02_validate_figure1.py
python scripts/03_spatial_spillovers.py
python scripts/04_heterogeneity_mafia_type.py
```

Detalhes de cada etapa em [`scripts/README.md`](scripts/README.md).
