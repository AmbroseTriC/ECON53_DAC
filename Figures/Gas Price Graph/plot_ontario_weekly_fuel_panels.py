from __future__ import annotations

from pathlib import Path

import matplotlib.dates as mdates
import matplotlib.pyplot as plt
import pandas as pd


ROOT = Path(__file__).resolve().parent
INPUT_CSV = ROOT / "Ontario_Weekly.csv"
OUTPUT_PDF = ROOT / "ontario_weekly_fuel_panels_2024_2025.pdf"
OUTPUT_PNG = ROOT / "ontario_weekly_fuel_panels_2024_2025.png"

DATE_COLUMN = "Date"
VALUE_COLUMN = "Ontario Average/Moyenne provinciale"
FUEL_COLUMN = "Fuel Type"

START_DATE = pd.Timestamp("2024-11-01")
END_DATE = pd.Timestamp("2025-12-31")
EXPECTED_START = pd.Timestamp("2024-11-04")
EXPECTED_END = pd.Timestamp("2025-12-29")
ANNOUNCEMENT_DATE = pd.Timestamp("2025-03-14")
REPEAL_DATE = pd.Timestamp("2025-04-01")

FUEL_ORDER = [
    "Regular Unleaded Gasoline",
    "Mid-Grade Gasoline",
    "Premium Gasoline",
    "Diesel",
]

PANEL_TITLES = {
    "Regular Unleaded Gasoline": "Regular gasoline",
    "Mid-Grade Gasoline": "Mid-grade gasoline",
    "Premium Gasoline": "Premium gasoline",
    "Diesel": "Diesel",
}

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

SERIES_COLOR = "#1d3557"
POLICY_COLOR = "#c1121f"
SOURCE_NOTE = (
    "Source: Government of Ontario, Fuels Price Survey Information. Series shown are Ontario provincial weekly averages. "
    "Red dotted line = announcement (14 Mar 2025); red dashed line = repeal (1 Apr 2025)."
)


def load_and_prepare_data() -> pd.DataFrame:
    df = pd.read_csv(INPUT_CSV)
    df[DATE_COLUMN] = pd.to_datetime(df[DATE_COLUMN])

    filtered = df.loc[
        df[FUEL_COLUMN].isin(FUEL_ORDER)
        & (df[DATE_COLUMN] >= START_DATE)
        & (df[DATE_COLUMN] <= END_DATE),
        [DATE_COLUMN, FUEL_COLUMN, VALUE_COLUMN],
    ].copy()

    filtered = filtered.sort_values([FUEL_COLUMN, DATE_COLUMN]).reset_index(drop=True)
    return filtered


def run_validations(filtered: pd.DataFrame) -> None:
    assert sorted(filtered[FUEL_COLUMN].unique().tolist()) == sorted(FUEL_ORDER)
    assert filtered[DATE_COLUMN].min() == EXPECTED_START
    assert filtered[DATE_COLUMN].max() == EXPECTED_END

    for fuel in FUEL_ORDER:
        series = filtered.loc[filtered[FUEL_COLUMN] == fuel, VALUE_COLUMN]
        assert len(series) == 61
        assert series.isna().sum() == 0
        assert (series == 0).sum() == 0


def style_axes(ax: plt.Axes) -> None:
    ax.spines["top"].set_visible(False)
    ax.spines["right"].set_visible(False)
    ax.grid(axis="y", color="#d9d9d9", linewidth=0.7, alpha=0.9)
    ax.set_axisbelow(True)
    ax.tick_params(axis="both", labelsize=10)


def plot_panels(filtered: pd.DataFrame) -> None:
    plt.rcParams.update(
        {
            "font.family": "serif",
            "font.size": 11,
            "axes.titlesize": 12,
            "axes.labelsize": 11,
            "xtick.labelsize": 10,
            "ytick.labelsize": 10,
        }
    )

    fig, axes = plt.subplots(2, 2, figsize=(12.0, 8.0), sharex=True)
    axes = axes.ravel()

    for idx, (ax, fuel) in enumerate(zip(axes, FUEL_ORDER)):
        fuel_data = filtered.loc[filtered[FUEL_COLUMN] == fuel]
        ax.plot(
            fuel_data[DATE_COLUMN],
            fuel_data[VALUE_COLUMN],
            color=SERIES_COLOR,
            linewidth=2.0,
        )
        ax.axvline(ANNOUNCEMENT_DATE, color=POLICY_COLOR, linestyle=":", linewidth=1.7)
        ax.axvline(REPEAL_DATE, color=POLICY_COLOR, linestyle="--", linewidth=1.7)
        ax.set_title(PANEL_TITLES[fuel], loc="left", pad=8)
        ax.set_ylabel("Cents per litre")
        ax.set_xlim(START_DATE, END_DATE)
        ax.set_xticks(TICK_DATES)
        ax.xaxis.set_major_formatter(mdates.DateFormatter("%b\n%Y"))
        style_axes(ax)

        if idx == 0:
            ymin, ymax = ax.get_ylim()
            y_text = ymax - 0.06 * (ymax - ymin)
            ax.text(
                REPEAL_DATE + pd.Timedelta(days=14),
                y_text,
                "GGPPA repeal\n(1 Apr 2025)",
                color=POLICY_COLOR,
                fontsize=10,
                ha="left",
                va="top",
                bbox={"facecolor": "white", "edgecolor": "none", "alpha": 0.85, "pad": 2.5},
            )

    fig.suptitle("Ontario weekly retail fuel prices", y=0.985, fontsize=14)
    fig.text(0.01, 0.02, SOURCE_NOTE, ha="left", va="bottom", fontsize=9)
    fig.subplots_adjust(
        top=0.90,
        bottom=0.13,
        left=0.08,
        right=0.98,
        hspace=0.30,
        wspace=0.18,
    )

    fig.savefig(OUTPUT_PDF, bbox_inches="tight")
    fig.savefig(OUTPUT_PNG, dpi=300, bbox_inches="tight")
    plt.close(fig)


def main() -> None:
    filtered = load_and_prepare_data()
    run_validations(filtered)
    plot_panels(filtered)
    print(f"Wrote {OUTPUT_PDF}")
    print(f"Wrote {OUTPUT_PNG}")


if __name__ == "__main__":
    main()
