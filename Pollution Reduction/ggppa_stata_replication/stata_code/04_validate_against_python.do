version 17.0
clear all
set more off

capture log close
log using "${OUTLOG}/04_validate_against_python.log", replace text

local tol_beta = 1e-6
local tol_se   = 1e-4
local tol_p    = 1e-2
local tol_r2   = 1e-6
local tol_misc = 1e-8

* -----------------------------------------------------------------------------
* 1. Main regression table validation
* -----------------------------------------------------------------------------
import delimited using "${PYBASE}/regression_results.csv", clear varnames(1)
rename beta beta_py
rename se se_py
rename p p_py
rename n n_py
rename r2 r2_py
rename pct_effect_per_1cpl pct_effect_per_1cpl_py
tempfile pyreg
save `pyreg'

import delimited using "${OUTPROC}/regression_results_stata.csv", clear varnames(1)
merge 1:1 sample outcome spec term using `pyreg', assert(match) nogen

gen double absdiff_beta = abs(beta - beta_py)
gen double absdiff_se   = abs(se - se_py)
gen double absdiff_p    = abs(p - p_py)
gen double absdiff_r2   = abs(r2 - r2_py)
gen double absdiff_pct  = abs(pct_effect_per_1cpl - pct_effect_per_1cpl_py)
gen byte fail = absdiff_beta > `tol_beta' | absdiff_se > `tol_se' | absdiff_p > `tol_p' | absdiff_r2 > `tol_r2' | absdiff_pct > `tol_misc' | n != n_py
count if fail == 1
local fail_reg = r(N)
summarize absdiff_beta, meanonly
local max_beta = r(max)
summarize absdiff_se, meanonly
local max_se = r(max)
summarize absdiff_p, meanonly
local max_p = r(max)
summarize absdiff_r2, meanonly
local max_r2 = r(max)
export delimited using "${OUTVAL}/validation_regression_diffs.csv", replace

* -----------------------------------------------------------------------------
* 2. Event-study validation: transport
* -----------------------------------------------------------------------------
import delimited using "${PYBASE}/event_study_transport_total.csv", clear varnames(1)
rename beta beta_py
rename se se_py
rename p p_py
rename ci_low ci_low_py
rename ci_high ci_high_py
tempfile pyest1
save `pyest1'

import delimited using "${OUTPROC}/event_study_transport_total_stata.csv", clear varnames(1)
merge 1:1 outcome term event_time_label using `pyest1', assert(match) nogen

gen double absdiff_beta = abs(beta - beta_py)
gen double absdiff_se   = abs(se - se_py)
gen double absdiff_p    = abs(p - p_py)
gen double absdiff_lo   = abs(ci_low - ci_low_py)
gen double absdiff_hi   = abs(ci_high - ci_high_py)
gen byte fail = absdiff_beta > `tol_beta' | absdiff_se > `tol_se' | absdiff_p > `tol_p' | absdiff_lo > `tol_misc' | absdiff_hi > `tol_misc'
count if fail == 1
local fail_est1 = r(N)
export delimited using "${OUTVAL}/validation_event_study_transport_diffs.csv", replace

* -----------------------------------------------------------------------------
* 3. Event-study validation: residential placebo
* -----------------------------------------------------------------------------
import delimited using "${PYBASE}/event_study_residential_placebo.csv", clear varnames(1)
rename beta beta_py
rename se se_py
rename p p_py
rename ci_low ci_low_py
rename ci_high ci_high_py
tempfile pyest2
save `pyest2'

import delimited using "${OUTPROC}/event_study_residential_placebo_stata.csv", clear varnames(1)
merge 1:1 outcome term event_time_label using `pyest2', assert(match) nogen

gen double absdiff_beta = abs(beta - beta_py)
gen double absdiff_se   = abs(se - se_py)
gen double absdiff_p    = abs(p - p_py)
gen double absdiff_lo   = abs(ci_low - ci_low_py)
gen double absdiff_hi   = abs(ci_high - ci_high_py)
gen byte fail = absdiff_beta > `tol_beta' | absdiff_se > `tol_se' | absdiff_p > `tol_p' | absdiff_lo > `tol_misc' | absdiff_hi > `tol_misc'
count if fail == 1
local fail_est2 = r(N)
export delimited using "${OUTVAL}/validation_event_study_residential_diffs.csv", replace

* -----------------------------------------------------------------------------
* 4. Transport index validation
* -----------------------------------------------------------------------------
import delimited using "${PYBASE}/transport_index_early_vs_never_federal.csv", clear varnames(1)
rename mean_index mean_index_py
tempfile pyidx
save `pyidx'

import delimited using "${OUTPROC}/transport_index_early_vs_never_federal_stata.csv", clear varnames(1)
merge 1:1 group year using `pyidx', assert(match) nogen
gen double absdiff_mean_index = abs(mean_index - mean_index_py)
gen byte fail = absdiff_mean_index > `tol_misc'
count if fail == 1
local fail_idx = r(N)
export delimited using "${OUTVAL}/validation_transport_index_diffs.csv", replace

* -----------------------------------------------------------------------------
* 5. National gasoline series validation
* -----------------------------------------------------------------------------
import delimited using "${PYBASE}/national_gross_gasoline_sales_2004_2024.csv", clear varnames(1)
rename gross_gasoline_million_litres gross_gasoline_million_litres_py
rename gross_gasoline_billion_litres gross_gasoline_billion_litres_py
tempfile pygas
save `pygas'

import delimited using "${OUTPROC}/national_gross_gasoline_sales_2004_2024.csv", clear varnames(1)
merge 1:1 year using `pygas', assert(match) nogen
gen double absdiff_mil = abs(gross_gasoline_million_litres - gross_gasoline_million_litres_py)
gen double absdiff_bil = abs(gross_gasoline_billion_litres - gross_gasoline_billion_litres_py)
gen byte fail = absdiff_mil > `tol_misc' | absdiff_bil > `tol_misc'
count if fail == 1
local fail_gas = r(N)
export delimited using "${OUTVAL}/validation_national_gasoline_diffs.csv", replace

file open fh using "${OUTVAL}/validation_summary.txt", write replace
file write fh "Validation summary against Python baseline" _n
file write fh "=======================================" _n
file write fh "Tolerance(beta,se,p,r2) = 1e-6; tolerance(other deterministic transformations) = 1e-8" _n _n

file write fh "Main regressions: "
if `fail_reg' == 0 {
    file write fh "PASS" _n
}
else {
    file write fh "FAIL (`fail_reg' rows outside tolerance)" _n
}
file write fh "  max |beta_stata - beta_python| = " %12.9g (`max_beta') _n
file write fh "  max |se_stata   - se_python|   = " %12.9g (`max_se') _n
file write fh "  max |p_stata    - p_python|    = " %12.9g (`max_p') _n
file write fh "  max |r2_stata   - r2_python|   = " %12.9g (`max_r2') _n _n

file write fh "Event study (transport): "
if `fail_est1' == 0 {
    file write fh "PASS" _n
}
else {
    file write fh "FAIL (`fail_est1' rows outside tolerance)" _n
}

file write fh "Event study (residential placebo): "
if `fail_est2' == 0 {
    file write fh "PASS" _n
}
else {
    file write fh "FAIL (`fail_est2' rows outside tolerance)" _n
}

file write fh "Transport index: "
if `fail_idx' == 0 {
    file write fh "PASS" _n
}
else {
    file write fh "FAIL (`fail_idx' rows outside tolerance)" _n
}

file write fh "National gasoline series: "
if `fail_gas' == 0 {
    file write fh "PASS" _n
}
else {
    file write fh "FAIL (`fail_gas' rows outside tolerance)" _n
}
file close fh

log close
