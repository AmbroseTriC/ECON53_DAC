# Plan: GGPPA Tax and CCR Schedule Table

Date: 2026-03-21
Task: Create a LaTeX table summarizing the GGPPA fuel-charge schedule and the CCR schedule by year, saved under `Tables/Tax and CCR schedule/`.

## Sources

- `Quantitative/Analysis/v4/compute_ggppa_progressivity_v4.py`
- `Quantitative/Analysis/v4/Tax Rate Items_v2.xlsx`
- `Quantitative/Analysis/v4/DATA_DICTIONARY.md`

## Steps

1. Extract the policy-year fuel-charge schedule used in the v4 incidence model.
2. Extract the annual CCR base schedule by province and household type.
3. Save a reusable LaTeX table file in `Tables/Tax and CCR schedule/`.
4. Compile the table in a minimal standalone wrapper and confirm that it renders cleanly.

## Completion

- [x] Policy parameters located and cross-checked against the source Excel/script.
- [x] LaTeX table file created.
- [x] Standalone preview wrapper created for verification.
- [x] Compile/render verification.
