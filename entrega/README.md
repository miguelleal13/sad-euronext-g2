# DSS Group 2 – Euronext Lisbon Simulator (BCP)

Agent-based model, built in AnyLogic, of the volatility interruptions (circuit breakers) of Euronext Lisbon, calibrated on the BCP share.

## Contents

| Path | What it is |
|---|---|
| `DSS_Report_Group2_Euronext_LaTeX_v2.pdf` | Final report |
| `model/Euronext_Main/Euronext_Main.alp` | AnyLogic model (with the dashboard logo) |
| `model/Euronext_Main/output/` | `precos.csv` and `halts.csv`, written by every run (Section 5.3 of the report). They are empty here. |
| `data/processed/` | Input files read by the model (`choques_reais*.csv`, `residuos_reais.csv`) and the Excel result files listed in Appendix F |
| `data/raw/` | Daily and one-minute BCP prices (Yahoo Finance) and the list of news events (`noticias_bcp.csv`) |
| `scripts/` | Python scripts used for the data, calibration and indicators (Sections 3, 5.3, 6 and 8) |

## Running the model

1. Extract the whole zip. The model looks for `data/processed` in the folders above it, so keep the folder structure as it is.
2. Open `model/Euronext_Main/Euronext_Main.alp` in AnyLogic 8.9 (the Personal Learning Edition is enough).
3. Run the `Simulation` experiment to see the dashboard and the investor network.

The experiments of the report are the Parameter Variation experiments `Base`, `Cenario2`, `Cenario3`, `Cenario4`, `Limiares` and `Sens_orderLife`. The other sensitivity experiments were run from `Sens_orderLife` by changing the parameter that varies, as shown in the sensitivity table of the report. `Teste` and `Teste2020` are the out-of-sample tests (Section 6.4). `Cenario1` was a preliminary experiment and is not used in the report.

Before running a new experiment, empty or move the files in `output/`, because the model appends to them.

## Running the scripts (optional)

Python 3.10 or later:

```
pip install -r scripts/requirements.txt
python scripts/kpis_choque.py <folder with precos.csv and halts.csv> 30600 -0.1744 -0.1452
```

The use of each script is described at the top of the file. The Excel files they produce are already in `data/processed`.
