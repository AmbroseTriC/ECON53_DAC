from __future__ import annotations

from pathlib import Path

import matplotlib.dates as mdates
import matplotlib.pyplot as plt
from matplotlib.lines import Line2D
import pandas as pd


ROOT = Path(__file__).resolve().parent
INPUT_XLSX = ROOT / "18100001.xlsx"
OUTPUT_PDF = ROOT / "fuel_price_panels_2024_2025.pdf"
OUTPUT_PNG = ROOT / "fuel_price_panels_2024_2025.png"

START_DATE = pd.Timestamp("2024-11-01")
END_DATE = pd.Timestamp("2025-12-01")
ANNOUNCEMENT_DATE = pd.Timestamp("2025-03-14")
REPEAL_DATE = pd.Timestamp("2025-04-01")
TICK_DATES = pd.to_datetime(
    [
        "2024-11-01",
        "2025-01-01",
        "2025-04-01",
        "2025-07-01",
        "2025-10-01",
        "2025-12-01",
    ]
)

FUEL_ORDER = [
    "Regular unleaded gasoline at self service filling stations",
    "Premium unleaded gasoline at self service filling stations",
    "Diesel fuel at self service filling stations",
    "Household heating fuel",
]

PANEL_TITLES = {
    "Regular unleaded gasoline at self service filling stations": "Regular gasoline",
    "Premium unleaded gasoline at self service filling stations": "Premium gasoline",
    "Diesel fuel at self service filling stations": "Diesel",
    "Household heating fuel": "Household heating fuel",
}

PROVINCE_CITY_MAP = {
    "Ontario": [
        "Toronto, Ontario",
        "Thunder Bay, Ontario",
        "Ottawa-Gatineau, Ontario part, Ontario/Quebec",
    ],
    "Manitoba": ["Winnipeg, Manitoba"],
    "Saskatchewan": ["Regina, Saskatchewan", "Saskatoon, Saskatchewan"],
    "Alberta": ["Calgary, Alberta", "Edmonton, Alberta"],
}

CITY_PROVINCE_MAP = {
    city: province
    for province, cities in PROVINCE_CITY_MAP.items()
    for city in cities
}

PROVINCE_ORDER = ["Ontario", "Manitoba", "Saskatchewan", "Alberta"]
PROVINCE_COLORS = {
    "Ontario": "#1d3557",
    "Manitoba": "#2a9d8f",
    "Saskatchewan": "#bc6c25",
    "Alberta": "#4a4e69",
}

SOURCE_NOTE = (
    "Source: Statistics Canada table 18-10-0001-01 (file 18100001). "
    "Province series are unweighted averages of available urban centres. "
    "Alberta household heating fuel is unavailable in this table."
)


def load_and_prepare_data() -> tuple[pd.DataFrame, pd.DataFrame]:
    df = pd.read_excel(INPUT_XLSX)
    df["REF_DATE"] = pd.to_datetime(df["REF_DATE"], format="%Y-%m")

    mask = (
        df["Type of fuel"].isin(FUEL_ORDER)
        & df["GEO"].isin(CITY_PROVINCE_MAP)
        & (df["REF_DATE"] >= START_DATE)
        & (df["REF_DATE"] <= END_DATE)
    )
    filtered = df.loc[mask, ["REF_DATE", "GEO", "Type of fuel", "VALUE", "UOM"]].copy()
    filtered["Province"] = filtered["GEO"].map(CITY_PROVINCE_MAP)

    province_month = (
        filtered.groupby(["REF_DATE", "Province", "Type of fuel"], as_index=False)["VALUE"]
        .mean()
        .sort_values(["Type of fuel", "Province", "REF_DATE"])
    )
    return filtered, province_month


def run_validations(filtered: pd.DataFrame, province_month: pd.DataFrame) -> None:
    assert sorted(filtered["Type of fuel"].unique().tolist()) == sorted(FUEL_ORDER)
    assert filtered["REF_DATE"].min() == START_DATE
    assert filtered["REF_DATE"].max() == END_DATE
    assert filtered["UOM"].dropna().nunique() == 1
    assert filtered["UOM"].dropna().iloc[0] == "Cents per litre"

    ont_check_month = pd.Timestamp("2025-03-01")
    ont_raw = filtered[
        (filtered["REF_DATE"] == ont_check_month)
        & (filtered["Province"] == "Ontario")
        & (
            filtered["Type of fuel"]
            == "Regular unleaded gasoline at self service filling stations"
        )
    ]
    ont_expected = ont_raw["VALUE"].mean()
    ont_actual = province_month[
        (province_month["REF_DATE"] == ont_check_month)
        & (province_month["Province"] == "Ontario")
        & (
            province_month["Type of fuel"]
            == "Regular unleaded gasoline at self service filling stations"
        )
    ]["VALUE"].iloc[0]
    assert abs(ont_actual - ont_expected) < 1e-10

    ab_check_month = pd.Timestamp("2025-06-01")
    ab_raw = filtered[
        (filtered["REF_DATE"] == ab_check_month)
        & (filtered["Province"] == "Alberta")
        & (filtered["Type of fuel"] == "Diesel fuel at self service filling stations")
    ]
    ab_expected = ab_raw["VALUE"].mean()
    ab_actual = province_month[
        (province_month["REF_DATE"] == ab_check_month)
        & (province_month["Province"] == "Alberta")
        & (province_month["Type of fuel"] == "Diesel fuel at self service filling stations")
    ]["VALUE"].iloc[0]
    assert abs(ab_actual - ab_expected) < 1e-10

    heating_ab = province_month[
        (province_month["Province"] == "Alberta")
        & (province_month["Type of fuel"] == "Household heating fuel")
    ]
    assert heating_ab.empty


def style_axes(ax: plt.Axes) -> None:
    ax.spines["top"].set_visible(False)
    ax.spines["right"].set_visible(False)
    ax.grid(axis="y", color="#d9d9d9", linewidth=0.7, alpha=0.9)
    ax.set_axisbelow(True)
    ax.tick_params(axis="both", labelsize=10)


def plot_panels(province_month: pd.DataFrame) -> None:
    plt.rcParams.update(
        {
            "font.family": "serif",
            "font.size": 11,
            "axes.titlesize": 12,
            "axes.labelsize": 11,
            "legend.fontsize": 10.5,
            "xtick.labelsize": 10,
            "ytick.labelsize": 10,
        }
    )

    fig, axes = plt.subplots(2, 2, figsize=(12.5, 8.5), sharex=True)
    axes = axes.ravel()

    for idx, (ax, fuel) in enumerate(zip(axes, FUEL_ORDER)):
        fuel_data = province_month[province_month["Type of fuel"] == fuel]
        for province in PROVINCE_ORDER:
            series = fuel_data[fuel_data["Province"] == province].sort_values("REF_DATE")
            if series.empty:
                continue
            ax.plot(
                series["REF_DATE"],
                series["VALUE"],
                color=PROVINCE_COLORS[province],
                linewidth=2.25,
                label=province,
            )

        ax.axvline(ANNOUNCEMENT_DATE, color="#c1121f", linestyle=":", linewidth=1.8)
        ax.axvline(REPEAL_DATE, color="#c1121f", linestyle="--", linewidth=1.8)
        ax.set_title(PANEL_TITLES[fuel], loc="left", pad=8)
        ax.set_ylabel("Cents per litre")
        ax.set_xlim(START_DATE, END_DATE)
        style_axes(ax)

        if idx == 0:
            ymin, ymax = ax.get_ylim()
            y_text = ymax - 0.06 * (ymax - ymin)
            ax.text(
                REPEAL_DATE + pd.Timedelta(days=14),
                y_text,
                "GGPPA repeal\n(1 Apr 2025)",
                color="#c1121f",
                fontsize=10,
                ha="left",
                va="top",
                bbox={"facecolor": "white", "edgecolor": "none", "alpha": 0.85, "pad": 2.5},
            )

        ax.set_xticks(TICK_DATES)
        ax.xaxis.set_major_formatter(mdates.DateFormatter("%b\n%Y"))

    legend_handles = [
        Line2D([0], [0], color=PROVINCE_COLORS[province], linewidth=2.25, label=province)
        for province in PROVINCE_ORDER
    ]
    fig.legend(
        handles=legend_handles,
        loc="upper center",
        ncol=4,
        frameon=False,
        bbox_to_anchor=(0.5, 0.98),
    )

    fig.suptitle("Monthly retail fuel prices in four backstop provinces", y=0.995, fontsize=14)
    fig.text(0.01, 0.02, SOURCE_NOTE, ha="left", va="bottom", fontsize=9)
    fig.subplots_adjust(top=0.88, bottom=0.13, left=0.08, right=0.98, hspace=0.28, wspace=0.18)

    fig.savefig(OUTPUT_PDF, bbox_inches="tight")
    fig.savefig(OUTPUT_PNG, dpi=300, bbox_inches="tight")
    plt.close(fig)


def main() -> None:
    filtered, province_month = load_and_prepare_data()
    run_validations(filtered, province_month)
    plot_panels(province_month)
    print(f"Wrote {OUTPUT_PDF}")
    print(f"Wrote {OUTPUT_PNG}")


if __name__ == "__main__":
    main()
