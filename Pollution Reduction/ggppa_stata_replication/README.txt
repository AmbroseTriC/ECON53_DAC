GGPPA Stata Replication Package
===============================

Purpose
-------
This package recreates the empirical workflow from the Python GGPPA analysis in Stata.
It is self-contained: the raw CSV inputs used in the Python workflow are bundled here,
along with the Python baseline outputs needed for validation.

Folder structure
----------------
raw_data/
    Official raw CSV inputs used in the original analysis.
python_baseline/processed_data/
    Python-generated reference outputs for coefficient-by-coefficient validation.
python_baseline/code/
    Original Python scripts used in the initial package.
stata_code/
    Stata .do files for data preparation, estimation, event-study construction,
    figure generation, and validation against Python baseline results.
output/
    Destination for Stata-generated data, figures, logs, and validation tables.

How to run
----------
1. Open Stata.
2. Change the working directory to the extracted folder that contains this README.
3. Run:

       do master.do

The package assumes that the current working directory is the package root. The master
script will create all derived outputs inside output/.

What the scripts do
-------------------
- master.do
    Orchestrates the full workflow.
- stata_code/01_prepare_data.do
    Imports the raw CSV files, reconstructs the emissions panel, the policy schedule,
    the analysis panel, and the national gasoline series.
- stata_code/02_main_regressions.do
    Re-estimates the fixed-effects regressions from the Python workflow and writes
    Stata output tables.
- stata_code/03_event_study_and_figures.do
    Recreates the event-study tables, the descriptive transport index, and the figures.
- stata_code/04_validate_against_python.do
    Compares the Stata outputs against the Python baseline CSV files.

Important note on p-values
--------------------------
The Python workflow stored p-values using the asymptotic normal distribution from
statsmodels' clustered covariance output. Base Stata's clustered regression output uses
a finite-cluster t distribution for displayed p-values. To make the Stata-to-Python
comparison apples-to-apples, the exported Stata tables in this package store p-values
computed as 2*normal(-abs(beta/se)). Coefficients and standard errors are the primary
cross-check objects.

Expected key result
-------------------
In the Python baseline, the preferred specification is the 2005-2023 transport_total
continuous-treatment model with province fixed effects, year fixed effects, and
province-specific linear trends. The reference coefficient is:

    beta = -0.0092794268
    se   = 0.0046475591
    p    = 0.0458660724   (normal-based, matching Python export)

This implies about -0.924% per additional 1 cent/L of federal fuel charge, and roughly
-11.77% at the 2023 full-year-equivalent rate of 13.495 cents/L.

Environment note
----------------
This package contains complete Stata code and automated validation logic, but execution
still requires a local Stata installation because no Stata binary is bundled here.
