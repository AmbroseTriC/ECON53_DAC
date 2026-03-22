version 17.0
clear all
set more off

capture log close
log using "${OUTLOG}/02_main_regressions.log", replace text

use "${OUTPROC}/analysis_panel.dta", clear
egen province_id = group(province)
encode province, gen(province_fe)
tempfile fullpanel
save `fullpanel'

tempname posth
postfile `posth' str20 sample str25 outcome str20 spec str15 term ///
    double beta se p p_stata_t n r2 pct_effect_per_1cpl ///
    using "${OUTPROC}/regression_results_stata.dta", replace

foreach sample_name in 2005_2023 2010_2023 2005_2023_no2020 {
    use `fullpanel', clear

    if "`sample_name'" == "2005_2023" {
        keep if inrange(year, 2005, 2023)
    }
    else if "`sample_name'" == "2010_2023" {
        keep if inrange(year, 2010, 2023)
    }
    else if "`sample_name'" == "2005_2023_no2020" {
        keep if inrange(year, 2005, 2023) & year != 2020
    }

    summarize year, meanonly
    gen double t = year - r(min)

    di as txt _n "========================================"
    di as txt "SAMPLE: `sample_name'"
    di as txt "========================================"
    di as txt %20s "Outcome" %16s "Spec" %12s "Beta" %12s "SE" %10s "p-value"
    di as txt _dup(72) "-"

    foreach outcome_name in transport_total passenger_total cars_lt_moto freight_total freight_trucks_rail prov_total residential {
        preserve
            keep if outcome == "`outcome_name'"

            quietly regress ln_co2eq ggppa_gas_cpl i.province_fe i.year, vce(cluster province_id)
            local b = _b[ggppa_gas_cpl]
            local s = _se[ggppa_gas_cpl]
            local pnorm = 2 * normal(-abs(`b' / `s'))
            local pstata = 2 * ttail(e(df_r), abs(`b' / `s'))
            local nobs = e(N)
            local rsq = e(r2)
            local pct = 100 * (exp(`b') - 1)
            post `posth' ("`sample_name'") ("`outcome_name'") ("cont_fe") ("ggppa_gas_cpl") (`b') (`s') (`pnorm') (`pstata') (`nobs') (`rsq') (`pct')
            di as txt %20s "`outcome_name'" %16s "cont_fe" %12.6f `b' %12.6f `s' %10.4f `pnorm'

            quietly regress ln_co2eq ggppa_gas_cpl i.province_fe i.year c.t#i.province_fe, vce(cluster province_id)
            local b = _b[ggppa_gas_cpl]
            local s = _se[ggppa_gas_cpl]
            local pnorm = 2 * normal(-abs(`b' / `s'))
            local pstata = 2 * ttail(e(df_r), abs(`b' / `s'))
            local nobs = e(N)
            local rsq = e(r2)
            local pct = 100 * (exp(`b') - 1)
            post `posth' ("`sample_name'") ("`outcome_name'") ("cont_fe_trend") ("ggppa_gas_cpl") (`b') (`s') (`pnorm') (`pstata') (`nobs') (`rsq') (`pct')
            di as txt %20s "" %16s "cont_fe_trend" %12.6f `b' %12.6f `s' %10.4f `pnorm'

            quietly regress ln_co2eq ggppa_on i.province_fe i.year, vce(cluster province_id)
            local b = _b[ggppa_on]
            local s = _se[ggppa_on]
            local pnorm = 2 * normal(-abs(`b' / `s'))
            local pstata = 2 * ttail(e(df_r), abs(`b' / `s'))
            local nobs = e(N)
            local rsq = e(r2)
            local pct = 100 * (exp(`b') - 1)
            post `posth' ("`sample_name'") ("`outcome_name'") ("binary_fe") ("ggppa_on") (`b') (`s') (`pnorm') (`pstata') (`nobs') (`rsq') (`pct')
            di as txt %20s "" %16s "binary_fe" %12.6f `b' %12.6f `s' %10.4f `pnorm'
            di as txt ""
        restore
    }
    di as txt _dup(72) "-"
}

postclose `posth'
use "${OUTPROC}/regression_results_stata.dta", clear
sort sample outcome spec term
save "${OUTPROC}/regression_results_stata.dta", replace
export delimited using "${OUTPROC}/regression_results_stata.csv", replace

preserve
    keep if sample == "2005_2023" & ///
        (outcome == "transport_total" | outcome == "cars_lt_moto" | outcome == "residential") & ///
        (spec == "cont_fe" | spec == "cont_fe_trend" | spec == "binary_fe")
    export delimited using "${OUTPROC}/report_key_regressions_stata.csv", replace
restore

preserve
    keep if sample == "2005_2023" & outcome == "transport_total" & spec == "cont_fe_trend"
    local b = beta[1]
    local s = se[1]
    local pnorm = p[1]
    local effect1 = pct_effect_per_1cpl[1]
    local rate2023 = 13.495
    local point2023 = 100 * (exp(`b' * `rate2023') - 1)
    local low2023 = 100 * (exp((`b' - 1.96 * `s') * `rate2023') - 1)
    local high2023 = 100 * (exp((`b' + 1.96 * `s') * `rate2023') - 1)
restore

file open fh using "${OUTLOG}/analysis_summary_stata.txt", write replace
file write fh "Empirical summary for GGPPA analysis (Stata replication)" _n
file write fh "====================================================" _n
file write fh "Preferred specification: ln(transport emissions) on annual average federal gasoline charge, province FE, year FE, province-specific linear trends, sample 2005-2023." _n
file write fh "beta = " %12.9f (`b') ", se = " %12.9f (`s') ", p(normal) = " %12.9f (`pnorm') _n
file write fh "Approximate effect per +1 cent/L = " %9.4f (`effect1') "%" _n
file write fh "Approximate effect at the 2023 full-year backstop rate (13.495 cents/L): " %9.4f (`point2023') "% (95% CI " %9.4f (`low2023') " to " %9.4f (`high2023') ")." _n
file close fh

* -----------------------------------------------------------------------------
* LaTeX: comprehensive all-results table (3 panels x 7 outcomes x 3 specs)
* -----------------------------------------------------------------------------
capture mkdir "${OUT}/tables"
local outtab "${OUT}/tables"
local outtex "`outtab'/regression_table_all_results_stata.tex"

use "${OUTPROC}/regression_results_stata.dta", clear

gen str3 stars = ""
replace stars = "***" if p < 0.01
replace stars = "**"  if p >= 0.01 & p < 0.05
replace stars = "*"   if p >= 0.05 & p < 0.10

local lbl_transport_total     "Total transport"
local lbl_passenger_total     "Total passenger"
local lbl_cars_lt_moto        "Cars, LT \& motorcycles"
local lbl_freight_total       "Total freight"
local lbl_freight_trucks_rail "Freight trucks \& rail"
local lbl_prov_total          "Total provincial"
local lbl_residential         "Residential (placebo)"

local panel_2005_2023        "Panel A: Sample 2005--2023"
local panel_2010_2023        "Panel B: Sample 2010--2023"
local panel_2005_2023_no2020 "Panel C: Sample 2005--2023, excluding 2020"

file open tex using "`outtex'", write replace
file write tex "\documentclass[10pt]{article}" _n
file write tex "\usepackage[a4paper,landscape,top=1.5cm,bottom=2cm,left=1.5cm,right=1.5cm]{geometry}" _n
file write tex "\usepackage{booktabs}" _n
file write tex "\usepackage{caption}" _n
file write tex "\begin{document}" _n
file write tex "\begin{table}[htbp]" _n
file write tex "\centering\small" _n
file write tex "\caption{GGPPA Effect on Log Emissions --- All Regression Results}" _n
file write tex "\label{tab:reg_all_results}" _n
file write tex "\begin{tabular}{l ccc}" _n
file write tex "\toprule" _n
file write tex "& (1) & (2) & (3) \\" _n
file write tex "Outcome & Continuous FE & Cont.\\ FE + Trends & Binary FE \\" _n
file write tex "\midrule" _n

foreach sm in 2005_2023 2010_2023 2005_2023_no2020 {
    file write tex "\multicolumn{4}{l}{\textbf{`panel_`sm''}} \\" _n
    file write tex "\midrule" _n

    qui su n if sample == "`sm'" & spec == "cont_fe"      & outcome == "transport_total", meanonly
    local nobs_cf  = int(r(mean))
    qui su n if sample == "`sm'" & spec == "cont_fe_trend" & outcome == "transport_total", meanonly
    local nobs_cft = int(r(mean))
    qui su n if sample == "`sm'" & spec == "binary_fe"    & outcome == "transport_total", meanonly
    local nobs_bf  = int(r(mean))

    foreach oc in transport_total passenger_total cars_lt_moto freight_total freight_trucks_rail prov_total residential {
        foreach sp in cont_fe cont_fe_trend binary_fe {
            qui su beta if sample == "`sm'" & outcome == "`oc'" & spec == "`sp'", meanonly
            local b_`sp' = r(mean)
            qui su se   if sample == "`sm'" & outcome == "`oc'" & spec == "`sp'", meanonly
            local se_`sp' = r(mean)
            qui su p    if sample == "`sm'" & outcome == "`oc'" & spec == "`sp'", meanonly
            local p_`sp' = r(mean)
            if `p_`sp'' < 0.01       local st_`sp' "***"
            else if `p_`sp'' < 0.05  local st_`sp' "**"
            else if `p_`sp'' < 0.10  local st_`sp' "*"
            else                     local st_`sp' ""
        }

        local bf1 = string(`b_cont_fe',       "%9.4f") + "`st_cont_fe'"
        local bf2 = string(`b_cont_fe_trend', "%9.4f") + "`st_cont_fe_trend'"
        local bf3 = string(`b_binary_fe',     "%9.4f") + "`st_binary_fe'"
        local sf1 = "(" + string(`se_cont_fe',       "%9.4f") + ")"
        local sf2 = "(" + string(`se_cont_fe_trend', "%9.4f") + ")"
        local sf3 = "(" + string(`se_binary_fe',     "%9.4f") + ")"

        file write tex "`lbl_`oc'' & `bf1' & `bf2' & `bf3' \\" _n
        file write tex "& `sf1' & `sf2' & `sf3' \\" _n
        file write tex "\addlinespace[2pt]" _n
    }

    file write tex "Observations & `nobs_cf' & `nobs_cft' & `nobs_bf' \\" _n
    if "`sm'" != "2005_2023_no2020" file write tex "\midrule" _n
}

file write tex "\midrule" _n
file write tex "Province FE     & Yes & Yes & Yes \\" _n
file write tex "Year FE         & Yes & Yes & Yes \\" _n
file write tex "Province trends & No  & Yes & No  \\" _n
file write tex "\bottomrule" _n
file write tex "\multicolumn{4}{l}{\textit{Notes:} Clustered SE by province in parentheses (10 clusters). * p<0.10; ** p<0.05; *** p<0.01.} \\" _n
file write tex "\end{tabular}" _n
file write tex "\end{table}" _n
file write tex "\end{document}" _n
file close tex

di as txt "Compiling PDF: `outtex'"
shell pdflatex -output-directory "`outtab'" -interaction=nonstopmode "`outtex'"
di as txt "All-results PDF: `outtab'/regression_table_all_results_stata.pdf"

log close
