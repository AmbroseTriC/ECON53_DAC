clear all
set more off

* Run this file from the package root.
global REPO "."
global RAW  "${REPO}/raw_data"
global CODE "${REPO}/stata_code"
global PYBASE "${REPO}/python_baseline/processed_data"
global OUT  "${REPO}/output"
global OUTPROC "${OUT}/processed_data"
global OUTFIG  "${OUT}/figures"
global OUTLOG  "${OUT}/logs"
global OUTVAL  "${OUT}/validation"

capture mkdir "${OUT}"
capture mkdir "${OUTPROC}"
capture mkdir "${OUTFIG}"
capture mkdir "${OUTLOG}"
capture mkdir "${OUTVAL}"

di as txt "Running 01_prepare_data.do"
do "${CODE}/01_prepare_data.do"

di as txt "Running 02_main_regressions.do"
do "${CODE}/02_main_regressions.do"

di as txt "Running 03_event_study_and_figures.do"
do "${CODE}/03_event_study_and_figures.do"

di as txt "Running 04_validate_against_python.do"
do "${CODE}/04_validate_against_python.do"

di as txt "Running 05_province_trends_diagnostic.do"
do "${CODE}/05_province_trends_diagnostic.do"

di as result "GGPPA Stata replication completed. See output/ for artifacts."
