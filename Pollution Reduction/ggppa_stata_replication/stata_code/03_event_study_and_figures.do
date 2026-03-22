version 17.0
clear all
set more off

capture log close
log using "${OUTLOG}/03_event_study_and_figures.log", replace text

capture program drop make_eventstudy
program define make_eventstudy
    version 17.0
    syntax, Outcome(string) Outfile(string)

    use "${OUTPROC}/analysis_panel.dta", clear
    keep if outcome == "`outcome'" & inrange(year, 2005, 2023)

    egen province_id = group(province)
    encode province, gen(province_fe)

    gen str6 event_bin = ""
    replace event_bin = "ev_m4" if ever_treated == 1 & event_time <= -4
    replace event_bin = "ev_m3" if ever_treated == 1 & event_time == -3
    replace event_bin = "ev_m2" if ever_treated == 1 & event_time == -2
    replace event_bin = "ev_m1" if ever_treated == 1 & event_time == -1
    replace event_bin = "ev_0"  if ever_treated == 1 & event_time == 0
    replace event_bin = "ev_1"  if ever_treated == 1 & event_time == 1
    replace event_bin = "ev_2"  if ever_treated == 1 & event_time == 2
    replace event_bin = "ev_p3" if ever_treated == 1 & event_time >= 3

    foreach b in ev_m4 ev_m3 ev_m2 ev_0 ev_1 ev_2 ev_p3 {
        gen byte `b' = (event_bin == "`b'") & (ever_treated == 1)
    }

    regress ln_co2eq ev_m4 ev_m3 ev_m2 ev_0 ev_1 ev_2 ev_p3 i.province_fe i.year, vce(cluster province_id)

    di as txt _n "--- Event-study coefficients: `outcome' ---"
    di as txt _dup(56) "-"
    di as txt %12s "Term" %12s "Beta" %12s "SE" %12s "p-value"
    di as txt _dup(56) "-"
    foreach b in ev_m4 ev_m3 ev_m2 ev_0 ev_1 ev_2 ev_p3 {
        local _bb = _b[`b']
        local _ss = _se[`b']
        local _pp = 2 * normal(-abs(`_bb' / `_ss'))
        di as txt %12s "`b'" %12.4f `_bb' %12.4f `_ss' %12.4f `_pp'
    }
    di as txt _dup(56) "-" _n

    clear
    set obs 7
    gen str25 outcome = "`outcome'"
    gen str10 term = ""
    gen str10 event_time_label = ""
    gen double beta = .
    gen double se = .
    gen double p = .
    gen double p_stata_t = .
    gen double ci_low = .
    gen double ci_high = .

    local i = 1
    foreach b in ev_m4 ev_m3 ev_m2 ev_0 ev_1 ev_2 ev_p3 {
        replace term = "`b'" in `i'
        if "`b'" == "ev_m4" replace event_time_label = "<= -4" in `i'
        if "`b'" == "ev_m3" replace event_time_label = "-3" in `i'
        if "`b'" == "ev_m2" replace event_time_label = "-2" in `i'
        if "`b'" == "ev_0"  replace event_time_label = "0" in `i'
        if "`b'" == "ev_1"  replace event_time_label = "1" in `i'
        if "`b'" == "ev_2"  replace event_time_label = "2" in `i'
        if "`b'" == "ev_p3" replace event_time_label = ">= 3" in `i'

        local bb = _b[`b']
        local ss = _se[`b']
        local pp = 2 * normal(-abs(`bb' / `ss'))
        local pt = 2 * ttail(e(df_r), abs(`bb' / `ss'))

        replace beta = `bb' in `i'
        replace se = `ss' in `i'
        replace p = `pp' in `i'
        replace p_stata_t = `pt' in `i'
        replace ci_low = `bb' - 1.96 * `ss' in `i'
        replace ci_high = `bb' + 1.96 * `ss' in `i'
        local ++i
    }

    save "`outfile'", replace
end

make_eventstudy, outcome("transport_total") outfile("${OUTPROC}/event_study_transport_total_stata.dta")
use "${OUTPROC}/event_study_transport_total_stata.dta", clear
export delimited using "${OUTPROC}/event_study_transport_total_stata.csv", replace

make_eventstudy, outcome("residential") outfile("${OUTPROC}/event_study_residential_placebo_stata.dta")
use "${OUTPROC}/event_study_residential_placebo_stata.dta", clear
export delimited using "${OUTPROC}/event_study_residential_placebo_stata.csv", replace

* -----------------------------------------------------------------------------
* Descriptive transport index
* -----------------------------------------------------------------------------
use "${OUTPROC}/analysis_panel.dta", clear
keep if outcome == "transport_total"
keep if province == "Quebec" | province == "British Columbia" | province == "Ontario" | ///
        province == "Manitoba" | province == "Saskatchewan" | province == "Alberta" | ///
        province == "New Brunswick"

bysort province: egen double base_2018 = max(cond(year == 2018, co2eq_kt, .))
keep if base_2018 > 0
gen double index_2018_100 = 100 * co2eq_kt / base_2018

gen str35 group = "Early federal fuel charge"
replace group = "Never federal fuel charge (BC/QC)" if province == "Quebec" | province == "British Columbia"

collapse (mean) mean_index = index_2018_100, by(group year)
sort group year
save "${OUTPROC}/transport_index_early_vs_never_federal_stata.dta", replace
export delimited using "${OUTPROC}/transport_index_early_vs_never_federal_stata.csv", replace

* -----------------------------------------------------------------------------
* Figures
* -----------------------------------------------------------------------------
use "${OUTPROC}/national_gross_gasoline_sales_2004_2024.dta", clear
twoway line gross_gasoline_billion_litres year, sort ///
    xline(2019, lpattern(dash)) xline(2020, lpattern(dot)) ///
    title("Canada gross gasoline sales (Statistics Canada)") ///
    xtitle("Year") ytitle("Billion litres") legend(off) ///
    graphregion(color(white))
graph export "${OUTFIG}/figure_1_national_gross_gasoline_sales_stata.pdf", replace

use "${OUTPROC}/transport_index_early_vs_never_federal_stata.dta", clear
twoway ///
    (line mean_index year if group == "Never federal fuel charge (BC/QC)", sort) ///
    (line mean_index year if group == "Early federal fuel charge", sort), ///
    xline(2019, lpattern(dash)) ///
    title("Indexed transport emissions: early federal backstop vs never-federal provinces") ///
    xtitle("Year") ytitle("2018 = 100") ///
    legend(order(1 "Never federal fuel charge (BC/QC)" 2 "Early federal fuel charge")) ///
    graphregion(color(white))
graph export "${OUTFIG}/figure_2_transport_index_early_vs_never_federal_stata.pdf", replace

use "${OUTPROC}/event_study_transport_total_stata.dta", clear
gen x = _n
twoway ///
    (rcap ci_low ci_high x) ///
    (scatter beta x), ///
    yline(0, lpattern(dash)) ///
    xlabel(1 "<= -4" 2 "-3" 3 "-2" 4 "0" 5 "1" 6 "2" 7 ">= 3") ///
    xtitle("Years relative to first federal fuel charge year (omitted = -1)") ///
    ytitle("Log-point effect") ///
    title("Event-study: transport emissions") ///
    legend(off) graphregion(color(white))
graph export "${OUTFIG}/figure_3_event_study_transport_stata.pdf", replace

use "${OUTPROC}/event_study_residential_placebo_stata.dta", clear
gen x = _n
twoway ///
    (rcap ci_low ci_high x) ///
    (scatter beta x), ///
    yline(0, lpattern(dash)) ///
    xlabel(1 "<= -4" 2 "-3" 3 "-2" 4 "0" 5 "1" 6 "2" 7 ">= 3") ///
    xtitle("Years relative to first federal fuel charge year (omitted = -1)") ///
    ytitle("Log-point effect") ///
    title("Event-study: residential emissions placebo") ///
    legend(off) graphregion(color(white))
graph export "${OUTFIG}/figure_4_event_study_residential_placebo_stata.pdf", replace

* -----------------------------------------------------------------------------
* LaTeX table export: all specifications
* -----------------------------------------------------------------------------
global OUTTAB "${OUT}/tables"
capture mkdir "${OUTTAB}"

local dol = char(36)    // literal $ for LaTeX math mode

* ── Table 1: All outcomes × all 3 specs, 2005-2023 sample ───────────────────
use "${OUTPROC}/regression_results_stata.dta", clear
keep if sample == "2005_2023"

* Outcome display labels (LaTeX-safe)
local lbl_transport_total     "Total transport"
local lbl_passenger_total     "Total passenger"
local lbl_cars_lt_moto        "Cars, LT \& motorcycles"
local lbl_freight_total       "Total freight"
local lbl_freight_trucks_rail "Freight trucks \& rail"
local lbl_prov_total          "Total provincial"
local lbl_residential         "Residential (placebo)"

* Shared observation count
qui su n if spec == "cont_fe" & outcome == "transport_total", meanonly
local nobs = int(r(mean))

file open tex using "${OUTTAB}/regression_table_all_specs_stata.tex", write replace
file write tex "% Auto-generated by 03_event_study_and_figures.do" _n
file write tex "% Sample: 2005-2023. Outcome: log GHG emissions (kt CO2eq)." _n
file write tex "\begin{table}[htbp]" _n
file write tex "\centering\small" _n
file write tex "\caption{GGPPA Effect on Log Emissions --- All Specifications (2005--2023)}" _n
file write tex "\label{tab:reg_all_specs}" _n
file write tex "\begin{tabular}{l ccc}" _n
file write tex "\hline\hline" _n
file write tex "& (1) & (2) & (3) \\" _n
file write tex "Outcome & Continuous FE & Cont.\ FE + Trends & Binary FE \\" _n
file write tex "\hline" _n

foreach oc in transport_total passenger_total cars_lt_moto freight_total freight_trucks_rail prov_total residential {
    foreach sp in cont_fe cont_fe_trend binary_fe {
        qui su beta if outcome == "`oc'" & spec == "`sp'", meanonly
        local b_`sp' = r(mean)
        qui su se   if outcome == "`oc'" & spec == "`sp'", meanonly
        local se_`sp' = r(mean)
        qui su p    if outcome == "`oc'" & spec == "`sp'", meanonly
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
    file write tex "\addlinespace[3pt]" _n
}

file write tex "\hline" _n
file write tex "Province FE     & Yes & Yes & Yes \\" _n
file write tex "Year FE         & Yes & Yes & Yes \\" _n
file write tex "Province trends & No  & Yes & No  \\" _n
file write tex "Observations    & `nobs' & `nobs' & `nobs' \\" _n
file write tex "\hline\hline" _n
file write tex "\multicolumn{4}{l}{\textit{Notes:} SE clustered by province (10 clusters).} \\" _n
file write tex "\multicolumn{4}{l}{* p<0.10; ** p<0.05; *** p<0.01.} \\" _n
file write tex "\end{tabular}" _n
file write tex "\end{table}" _n
file close tex

di as txt "LaTeX table 1 saved: ${OUTTAB}/regression_table_all_specs_stata.tex"

* ── Table 2: Transport total × all specs × all samples (robustness) ──────────
use "${OUTPROC}/regression_results_stata.dta", clear
keep if outcome == "transport_total"

local lbl_2005_2023        "2005--2023"
local lbl_2010_2023        "2010--2023"
local lbl_2005_2023_no2020 "2005--2023 (ex.\ 2020)"

file open tex using "${OUTTAB}/regression_table_robustness_stata.tex", write replace
file write tex "% Auto-generated by 03_event_study_and_figures.do" _n
file write tex "% Outcome: log total transport GHG emissions." _n
file write tex "\begin{table}[htbp]" _n
file write tex "\centering\small" _n
file write tex "\caption{GGPPA Effect on Log Transport Emissions --- Robustness across Samples}" _n
file write tex "\label{tab:reg_robustness}" _n
file write tex "\begin{tabular}{l ccc}" _n
file write tex "\hline\hline" _n
file write tex "& (1) & (2) & (3) \\" _n
file write tex "Sample & Continuous FE & Cont.\ FE + Trends & Binary FE \\" _n
file write tex "\hline" _n

foreach sm in 2005_2023 2010_2023 2005_2023_no2020 {
    foreach sp in cont_fe cont_fe_trend binary_fe {
        qui su beta if sample == "`sm'" & spec == "`sp'", meanonly
        local b_`sp' = r(mean)
        qui su se   if sample == "`sm'" & spec == "`sp'", meanonly
        local se_`sp' = r(mean)
        qui su n    if sample == "`sm'" & spec == "`sp'", meanonly
        local n_`sp' = int(r(mean))
        qui su p    if sample == "`sm'" & spec == "`sp'", meanonly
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

    file write tex "`lbl_`sm'' & `bf1' & `bf2' & `bf3' \\" _n
    file write tex "& `sf1' & `sf2' & `sf3' \\" _n
    file write tex "N & `n_cont_fe' & `n_cont_fe_trend' & `n_binary_fe' \\" _n
    file write tex "\addlinespace[3pt]" _n
}

file write tex "\hline" _n
file write tex "Province FE     & Yes & Yes & Yes \\" _n
file write tex "Year FE         & Yes & Yes & Yes \\" _n
file write tex "Province trends & No  & Yes & No  \\" _n
file write tex "\hline\hline" _n
file write tex "\multicolumn{4}{l}{\textit{Notes:} Outcome: log total transport emissions.} \\" _n
file write tex "\multicolumn{4}{l}{SE clustered by province (10 clusters).} \\" _n
file write tex "\multicolumn{4}{l}{* p<0.10; ** p<0.05; *** p<0.01.} \\" _n
file write tex "\end{tabular}" _n
file write tex "\end{table}" _n
file close tex

di as txt "LaTeX table 2 saved: ${OUTTAB}/regression_table_robustness_stata.tex"

log close
