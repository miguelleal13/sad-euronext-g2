"""Gráficos dos resultados para o relatório (capítulo 8), a partir de data/processed/kpis_choque_*.xlsx.

  report/figures/res_queda_chartists.png - queda máxima no dia do choque por nº de trend followers, para cada
                                           conjunto de colares (Cenário 4, reserva de 3 min), com IC 95%
  report/figures/res_troca_limiares.png  - troca entre a queda máxima e os minutos em reserva no mercado com
                                           manada (60 trend followers, 2 sinais), para cada limiar estático

Uso: python scripts/graficos_resultados.py
"""
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from scipy import stats

ROOT = Path(__file__).resolve().parent.parent
P = ROOT / "data" / "processed"
OUT = ROOT / "report" / "figures"
TEXT, TEXT2, GRID = "#191919", "#666666", "#e6e6e6"
NEUTRAL = "#5c5c5c"                       # referência "sem colares" (cinzento de propósito)
SERIES = ["#257de0", "#f47230", "#00b894"]  # azul, laranja, verde-água (validados, ordem fixa)
plt.rcParams.update({"font.family": "DejaVu Sans", "font.size": 9, "axes.edgecolor": TEXT2,
                     "axes.labelcolor": TEXT, "xtick.color": TEXT2, "ytick.color": TEXT2})


def ci(x):
    x = x.dropna()
    return stats.t.ppf(0.975, len(x) - 1) * x.std() / np.sqrt(len(x))


def style(ax):
    ax.grid(axis="y", color=GRID, linewidth=0.8)
    ax.set_axisbelow(True)
    for s in ("top", "right"):
        ax.spines[s].set_visible(False)


def queda_chartists():
    r = pd.read_excel(P / "kpis_choque_cenario4_final.xlsx", sheet_name="runs")
    r = r[r["label"].str.contains("_h3.0_")]
    sets = [(0, "No collars", NEUTRAL, "o"), (1, "2% / 5%", SERIES[0], "s"),
            (2, "3% / 8% (current)", SERIES[1], "D"), (3, "5% / 10%", SERIES[2], "^")]
    fig, ax = plt.subplots(figsize=(6.3, 3.6), dpi=200)
    for c, name, col, mk in sets:
        g = r[r["colares"] == c].groupby("n_chartists")["queda_max_dia"]
        m, e = 100 * g.mean(), 100 * g.agg(ci)
        ax.errorbar(m.index, m.values, yerr=e.values, color=col, marker=mk, markersize=5, linewidth=2,
                    capsize=2.5, elinewidth=1, label=name, zorder=3 if c else 2)
        ax.annotate(name, (m.index[-1], m.values[-1]), xytext=(6, 0), textcoords="offset points",
                    va="center", fontsize=8, color=TEXT)
    ax.axhline(-17.44, color=TEXT2, linewidth=1, linestyle=(0, (4, 3)))
    ax.text(73, -17.2, "crash threshold (-17.44%)", fontsize=7.5, color=TEXT2, ha="right")
    ax.set_xlabel("Number of trend followers")
    ax.set_ylabel("Maximum fall on the shock day (%)")
    ax.set_xticks(sorted(r["n_chartists"].unique()))
    ax.set_xlim(8, 74)
    style(ax)
    ax.legend(title="Dynamic / static collar", fontsize=7.5, title_fontsize=7.5, frameon=False, loc="lower left")
    fig.tight_layout()
    fig.savefig(OUT / "res_queda_chartists.png")


def troca_limiares():
    c3 = pd.read_excel(P / "kpis_choque_cenario3_comStartDay.xlsx", sheet_name="runs")
    c4 = pd.read_excel(P / "kpis_choque_cenario4_final.xlsx", sheet_name="runs")
    lm = pd.read_excel(P / "kpis_choque_limiares_manada.xlsx", sheet_name="runs")
    pts = [("No collars", c3[(c3["colares"] == 0) & c3["label"].str.contains("_ht2_")])]
    pts.append(("5%", c4[(c4["colares"] == 1) & (c4["n_chartists"] == 60) & c4["label"].str.contains("_h3.0_")]))
    for s, name in [("0.06", "6%"), ("0.08", "8% (current)"), ("0.1", "10%"), ("0.12", "12%")]:
        pts.append((name, lm[lm["label"].str.contains(f"_s{s}_")]))
    fig, ax = plt.subplots(figsize=(6.3, 3.6), dpi=200)
    for i, (name, g) in enumerate(pts):
        x, y = g["min_reserva_dia_choque"], 100 * g["queda_max_dia"]
        col = NEUTRAL if i == 0 else SERIES[0]
        ax.errorbar(x.mean(), y.mean(), xerr=ci(x), yerr=100 * ci(g["queda_max_dia"]), fmt="o", color=col,
                    markersize=6, capsize=2.5, elinewidth=1, markeredgecolor="white", markeredgewidth=1.5, zorder=3)
        off = (7, -12) if name == "10%" else (7, 5)
        ax.annotate(name if i == 0 else f"static {name}", (x.mean(), y.mean()), xytext=off,
                    textcoords="offset points", fontsize=8, color=TEXT)
    ax.set_xlabel("Minutes without continuous trading on the shock day")
    ax.set_ylabel("Maximum fall on the shock day (%)")
    ax.set_xlim(-10, 195)
    style(ax)
    ax.text(0.99, 0.03, "60 trend followers, herding (two signals); 30 runs each; bars: 95% CI",
            transform=ax.transAxes, ha="right", fontsize=7, color=TEXT2)
    fig.tight_layout()
    fig.savefig(OUT / "res_troca_limiares.png")


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    queda_chartists()
    troca_limiares()
    print("Guardado em", OUT / "res_queda_chartists.png", "e", OUT / "res_troca_limiares.png")
