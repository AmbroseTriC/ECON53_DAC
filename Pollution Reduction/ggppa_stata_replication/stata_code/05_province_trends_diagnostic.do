version 17.0
clear all
set more off

capture log close
log using "${OUTLOG}/05_province_trends_diagnostic.log", replace text

* =============================================================================
* Figure 5: Why province-specific linear trends matter for GGPPA identification
*
* Panel (a): Raw ln(CO2eq) by province with pre-treatment OLS trend lines.
*            Shows that provinces have very different baseline trajectories.
* Panel (b): Detrended emissions averaged for treated vs control groups.
*            Reveals the treatment effect hidden in raw data.
* =============================================================================

* --- Load and prepare data ---------------------------------------------------
use "${OUTPROC}/analysis_panel.dta", clear
keep if outcome == "transport_total" & inrange(year, 2005, 2023)

* Pre-treatment indicator: years before first treatment, or <=2018 for never-treated
gen byte pretreat = 0
replace pretreat = 1 if !missing(first_treat_year) & year < first_treat_year
replace pretreat = 1 if  missing(first_treat_year) & year <= 2018

* Fit province-specific linear trends on pre-treatment data only
gen double trend_ln = .
levelsof province_abbr, local(provs)
foreach p of local provs {
    qui reg ln_co2eq year if province_abbr == "`p'" & pretreat == 1
    qui predict double _yhat if province_abbr == "`p'"
    qui replace trend_ln = _yhat if province_abbr == "`p'"
    qui drop _yhat
}

* Detrended residuals (used in Panel b)
gen double resid = ln_co2eq - trend_ln

* =============================================================================
* Panel (a): Province-level emissions with pre-treatment linear trends
* =============================================================================

* Create per-province variables for overlay plotting
foreach p of local provs {
    gen double raw_`p' = ln_co2eq if province_abbr == "`p'"
    gen double trn_`p' = trend_ln if province_abbr == "`p'"
}

* Extract trend endpoint values at 2023 for province labels
foreach p of local provs {
    qui su trn_`p' if year == 2023, meanonly
    local endval_`p' = r(mean)
}

* Color scheme:
*   Early federal (ON, MB, SK, AB, NB) = blue
*   Late federal  (NL, NS, PEI)        = orange
*   Never federal (BC, QC)             = forest_green
*
* Province order (alphabetical from levelsof): AB BC MB NB NL NS ON PEI QC SK
* Line numbering: raw_AB=1, trn_AB=2, raw_BC=3, trn_BC=4, ...
*                 raw_NL=9, raw_ON=13, raw_PEI=15, raw_QC=17, raw_SK=19

twoway ///
    (line raw_AB  year, sort lcolor(blue%40)         lwidth(vthin)) ///
    (line trn_AB  year, sort lcolor(blue)            lwidth(thin) lpattern(dash)) ///
    (line raw_BC  year, sort lcolor(forest_green%40) lwidth(vthin)) ///
    (line trn_BC  year, sort lcolor(forest_green)    lwidth(thin) lpattern(dash)) ///
    (line raw_MB  year, sort lcolor(blue%40)         lwidth(vthin)) ///
    (line trn_MB  year, sort lcolor(blue)            lwidth(thin) lpattern(dash)) ///
    (line raw_NB  year, sort lcolor(blue%40)         lwidth(vthin)) ///
    (line trn_NB  year, sort lcolor(blue)            lwidth(thin) lpattern(dash)) ///
    (line raw_NL  year, sort lcolor(orange%40)       lwidth(vthin)) ///
    (line trn_NL  year, sort lcolor(orange)          lwidth(thin) lpattern(dash)) ///
    (line raw_NS  year, sort lcolor(orange%40)       lwidth(vthin)) ///
    (line trn_NS  year, sort lcolor(orange)          lwidth(thin) lpattern(dash)) ///
    (line raw_ON  year, sort lcolor(blue%40)         lwidth(vthin)) ///
    (line trn_ON  year, sort lcolor(blue)            lwidth(thin) lpattern(dash)) ///
    (line raw_PEI year, sort lcolor(orange%40)       lwidth(vthin)) ///
    (line trn_PEI year, sort lcolor(orange)          lwidth(thin) lpattern(dash)) ///
    (line raw_QC  year, sort lcolor(forest_green%40) lwidth(vthin)) ///
    (line trn_QC  year, sort lcolor(forest_green)    lwidth(thin) lpattern(dash)) ///
    (line raw_SK  year, sort lcolor(blue%40)         lwidth(vthin)) ///
    (line trn_SK  year, sort lcolor(blue)            lwidth(thin) lpattern(dash)), ///
    xline(2019, lpattern(shortdash) lcolor(black%50)) ///
    text(`endval_AB' 2023.3 "AB" `endval_MB' 2023.3 "MB" ///
         `endval_NB' 2023.3 "NB" `endval_ON' 2023.3 "ON" ///
         `endval_SK' 2023.3 "SK", ///
         size(tiny) color(blue) placement(e)) ///
    text(`endval_NL' 2023.3 "NL" `endval_NS' 2023.3 "NS" ///
         `endval_PEI' 2023.3 "PEI", ///
         size(tiny) color(orange) placement(e)) ///
    text(`endval_BC' 2023.3 "BC" `endval_QC' 2023.3 "QC", ///
         size(tiny) color(forest_green) placement(e)) ///
    xtitle("Year") ytitle("ln(Transport CO{sub:2}eq, kt)") ///
    title("(a) Province emissions with pre-treatment linear trends", size(medium)) ///
    legend(order(1 "Early federal (2019/2020)" ///
                 9 "Late federal (Atlantic, 2023)" ///
                 3 "Never federal (BC, QC)") ///
           rows(1) size(vsmall) position(6)) ///
    graphregion(color(white)) ///
    name(panel_a, replace)

* =============================================================================
* Panel (b): Detrended emissions — treated vs. control averages
* =============================================================================
preserve

gen str45 did_group = "Treated (federal backstop provinces)"
replace did_group = "Control (BC, QC)" ///
    if province == "Quebec" | province == "British Columbia"

collapse (mean) resid, by(did_group year)
sort did_group year

* Separate into two variables for clean plotting
gen double resid_treated = resid if did_group == "Treated (federal backstop provinces)"
gen double resid_control = resid if did_group == "Control (BC, QC)"

* Shading bounds for post-treatment region
qui su resid
local ymin = r(min) - 0.02
local ymax = r(max) + 0.02
local ytext = `ymax' - 0.01

gen double shade_top = `ymax' if year >= 2019 & did_group == "Treated (federal backstop provinces)"
gen double shade_bot = `ymin' if year >= 2019 & did_group == "Treated (federal backstop provinces)"

twoway ///
    (rarea shade_top shade_bot year, color(red%8) lwidth(none)) ///
    (connected resid_treated year, sort lcolor(blue) lwidth(medthick) ///
        msymbol(O) msize(small) mcolor(blue)) ///
    (connected resid_control year, sort lcolor(forest_green) lwidth(medthick) ///
        msymbol(O) msize(small) mcolor(forest_green)), ///
    xline(2019, lpattern(shortdash) lcolor(black%50)) ///
    yline(0, lcolor(gs12) lwidth(thin)) ///
    text(`ytext' 2021 "Post-treatment", size(small) color(red%70)) ///
    xtitle("Year") ytitle("Residual ln(CO{sub:2}eq) after province trend") ///
    title("(b) Detrended emissions: treated vs. control averages", size(medium)) ///
    legend(order(2 "Treated (federal backstop provinces)" ///
                 3 "Control (BC, QC)") ///
           rows(1) size(vsmall) position(6)) ///
    graphregion(color(white)) ///
    name(panel_b, replace)

restore

* =============================================================================
* Combine panels and export
* =============================================================================
graph combine panel_a panel_b, ///
    rows(1) ///
    title("Pollution trends across provinces", ///
          size(medsmall)) ///
    graphregion(color(white)) ///
    xsize(12) ysize(5)
graph export "${OUTFIG}/figure_5_province_trends_diagnostic_stata.pdf", replace

graph drop panel_a panel_b

di as result "Figure 5 saved: ${OUTFIG}/figure_5_province_trends_diagnostic_stata.pdf"

log close
