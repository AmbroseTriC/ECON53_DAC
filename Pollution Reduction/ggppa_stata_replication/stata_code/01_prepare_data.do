version 17.0
clear all
set more off

capture log close
log using "${OUTLOG}/01_prepare_data.log", replace text

* -----------------------------------------------------------------------------
* 1. Rebuild emissions outcomes panel from the official ECCC raw CSV
* -----------------------------------------------------------------------------
import delimited using "${RAW}/EN_GHG_Econ_Can_Prov_Terr.csv", ///
    clear stringcols(_all) varnames(1) case(lower) encoding(UTF-8)

* Harmonize variable names in case Stata sanitizes them differently.
capture confirm variable sub_sector
if _rc != 0 {
    capture confirm variable subsector
    if _rc == 0 rename subsector sub_sector
}
capture confirm variable sub_sub_sector
if _rc != 0 {
    capture confirm variable subsubsector
    if _rc == 0 rename subsubsector sub_sub_sector
}

destring year, replace force
rename region province

gen double co2eq_kt = real(co2eq)
drop if missing(co2eq_kt)

replace sector = "" if missing(sector)
replace sub_sector = "" if missing(sub_sector)
replace sub_sub_sector = "" if missing(sub_sub_sector)

keep if province == "Newfoundland and Labrador" | ///
        province == "Prince Edward Island"      | ///
        province == "Nova Scotia"               | ///
        province == "New Brunswick"             | ///
        province == "Quebec"                    | ///
        province == "Ontario"                   | ///
        province == "Manitoba"                  | ///
        province == "Saskatchewan"              | ///
        province == "Alberta"                   | ///
        province == "British Columbia"

tempfile o1 o2 o3 o4 o5 o6 o7

preserve
    keep if source == "Provincial Inventory Total" & sector == ""
    keep year province co2eq_kt
    gen str25 outcome = "prov_total"
    save `o1'
restore

preserve
    keep if source == "Transport" & sector == ""
    keep year province co2eq_kt
    gen str25 outcome = "transport_total"
    save `o2'
restore

preserve
    keep if source == "Transport" & sector == "Passenger Transport" & sub_sector == ""
    keep year province co2eq_kt
    gen str25 outcome = "passenger_total"
    save `o3'
restore

preserve
    keep if source == "Transport" & sector == "Passenger Transport" & sub_sector == "Cars, Light Trucks and Motorcycles"
    keep year province co2eq_kt
    gen str25 outcome = "cars_lt_moto"
    save `o4'
restore

preserve
    keep if source == "Transport" & sector == "Freight Transport" & sub_sector == ""
    keep year province co2eq_kt
    gen str25 outcome = "freight_total"
    save `o5'
restore

preserve
    keep if source == "Transport" & sector == "Freight Transport" & sub_sector == "Heavy Duty Trucks, Rail"
    keep year province co2eq_kt
    gen str25 outcome = "freight_trucks_rail"
    save `o6'
restore

preserve
    keep if source == "Buildings" & sector == "Residential"
    keep year province co2eq_kt
    gen str25 outcome = "residential"
    save `o7'
restore

use `o1', clear
append using `o2' `o3' `o4' `o5' `o6' `o7'

gen str3 province_abbr = ""
replace province_abbr = "NL"  if province == "Newfoundland and Labrador"
replace province_abbr = "PEI" if province == "Prince Edward Island"
replace province_abbr = "NS"  if province == "Nova Scotia"
replace province_abbr = "NB"  if province == "New Brunswick"
replace province_abbr = "QC"  if province == "Quebec"
replace province_abbr = "ON"  if province == "Ontario"
replace province_abbr = "MB"  if province == "Manitoba"
replace province_abbr = "SK"  if province == "Saskatchewan"
replace province_abbr = "AB"  if province == "Alberta"
replace province_abbr = "BC"  if province == "British Columbia"

gen double co2eq_mt = co2eq_kt / 1000
gen double ln_co2eq = ln(co2eq_kt)
order year province co2eq_kt outcome province_abbr co2eq_mt ln_co2eq
sort province outcome year
save "${OUTPROC}/emissions_outcomes_panel.dta", replace
export delimited using "${OUTPROC}/emissions_outcomes_panel.csv", replace

* -----------------------------------------------------------------------------
* 2. Rebuild province-year policy schedule
* -----------------------------------------------------------------------------
preserve
    keep year
    duplicates drop
    sort year
    tempfile years
    save `years'
restore

clear
set obs 10
gen str32 province = ""
replace province = "Newfoundland and Labrador" in 1
replace province = "Prince Edward Island"      in 2
replace province = "Nova Scotia"               in 3
replace province = "New Brunswick"             in 4
replace province = "Quebec"                    in 5
replace province = "Ontario"                   in 6
replace province = "Manitoba"                  in 7
replace province = "Saskatchewan"              in 8
replace province = "Alberta"                   in 9
replace province = "British Columbia"          in 10

gen str3 province_abbr = ""
replace province_abbr = "NL"  if province == "Newfoundland and Labrador"
replace province_abbr = "PEI" if province == "Prince Edward Island"
replace province_abbr = "NS"  if province == "Nova Scotia"
replace province_abbr = "NB"  if province == "New Brunswick"
replace province_abbr = "QC"  if province == "Quebec"
replace province_abbr = "ON"  if province == "Ontario"
replace province_abbr = "MB"  if province == "Manitoba"
replace province_abbr = "SK"  if province == "Saskatchewan"
replace province_abbr = "AB"  if province == "Alberta"
replace province_abbr = "BC"  if province == "British Columbia"

cross using `years'
sort province year

gen double ggppa_gas_cpl = 0
local rate2019 = (3*0 + 9*4.42)/12
local rate2020 = (3*4.42 + 9*6.63)/12
local rate2021 = (3*6.63 + 9*8.84)/12
local rate2022 = (3*8.84 + 9*11.05)/12
local rate2023 = (3*11.05 + 9*14.31)/12

replace ggppa_gas_cpl = `rate2019' if inlist(province, "Ontario", "Manitoba", "Saskatchewan") & year == 2019
replace ggppa_gas_cpl = `rate2020' if inlist(province, "Ontario", "Manitoba", "Saskatchewan") & year == 2020
replace ggppa_gas_cpl = `rate2021' if inlist(province, "Ontario", "Manitoba", "Saskatchewan") & year == 2021
replace ggppa_gas_cpl = `rate2022' if inlist(province, "Ontario", "Manitoba", "Saskatchewan") & year == 2022
replace ggppa_gas_cpl = `rate2023' if inlist(province, "Ontario", "Manitoba", "Saskatchewan") & year == 2023

replace ggppa_gas_cpl = `rate2020' if province == "Alberta" & year == 2020
replace ggppa_gas_cpl = `rate2021' if province == "Alberta" & year == 2021
replace ggppa_gas_cpl = `rate2022' if province == "Alberta" & year == 2022
replace ggppa_gas_cpl = `rate2023' if province == "Alberta" & year == 2023

replace ggppa_gas_cpl = `rate2019' if province == "New Brunswick" & year == 2019
replace ggppa_gas_cpl = 6.63 * 3 / 12 if province == "New Brunswick" & year == 2020
replace ggppa_gas_cpl = 0 if province == "New Brunswick" & inlist(year, 2021, 2022)
replace ggppa_gas_cpl = 14.31 * 6 / 12 if province == "New Brunswick" & year == 2023

replace ggppa_gas_cpl = 14.31 * 6 / 12 if inlist(province, "Newfoundland and Labrador", "Nova Scotia", "Prince Edward Island") & year == 2023

gen byte ggppa_on = ggppa_gas_cpl > 0
bysort province: egen first_treat_year = min(cond(ggppa_on == 1, year, .))
gen byte ever_treated = !missing(first_treat_year)
gen double event_time = year - first_treat_year if ever_treated

gen str40 policy_group = ""
replace policy_group = "Never federal fuel charge (BC, QC)" if inlist(province, "Quebec", "British Columbia")
replace policy_group = "Late federal fuel charge (Atlantic, 2023)" if inlist(province, "Newfoundland and Labrador", "Nova Scotia", "Prince Edward Island")
replace policy_group = "Early federal fuel charge (2019/2020)" if policy_group == ""

order province province_abbr year ggppa_gas_cpl ggppa_on first_treat_year ever_treated event_time policy_group
sort province year
save "${OUTPROC}/policy_schedule_province_year.dta", replace
export delimited using "${OUTPROC}/policy_schedule_province_year.csv", replace

* -----------------------------------------------------------------------------
* 3. Merge emissions and policy schedule into the analysis panel
* -----------------------------------------------------------------------------
use "${OUTPROC}/emissions_outcomes_panel.dta", clear
sort province province_abbr year
merge m:1 province province_abbr year using "${OUTPROC}/policy_schedule_province_year.dta", keep(match) nogen
sort province outcome year
save "${OUTPROC}/analysis_panel.dta", replace
export delimited using "${OUTPROC}/analysis_panel.csv", replace

* -----------------------------------------------------------------------------
* 4. Rebuild national gasoline sales series from the Statistics Canada chart CSV
* -----------------------------------------------------------------------------
import delimited using "${RAW}/cg250922e001-eng.csv", clear ///
    stringcols(_all) varnames(nonames) encoding(UTF-8)

* Strip embedded double-quote characters (CSV stores "2004" with literal quotes)
foreach var of varlist _all {
    capture replace `var' = subinstr(`var', char(34), "", .)
}

keep if regexm(v1, "^[0-9][0-9][0-9][0-9]$")
destring v1, gen(year) force
destring v2, gen(gross_gasoline_million_litres) force
gen double gross_gasoline_billion_litres = gross_gasoline_million_litres / 1000
keep year gross_gasoline_million_litres gross_gasoline_billion_litres
sort year
save "${OUTPROC}/national_gross_gasoline_sales_2004_2024.dta", replace
export delimited using "${OUTPROC}/national_gross_gasoline_sales_2004_2024.csv", replace

log close
