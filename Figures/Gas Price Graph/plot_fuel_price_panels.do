version 17
clear all
set more off
set scheme s2color

* Reproduce the 2x2 monthly fuel-price figure from 18100001.xlsx.
* Outputs:
*   - fuel_price_panels_2024_2025_stata.pdf
*   - fuel_price_panels_2024_2025_stata.png

local dofile `"`c(filename)'"'
local root `"`dofile'"'
local suffix "plot_fuel_price_panels.do"
if strpos(`"`root'"', `"`suffix'"') > 0 {
    local root = substr(`"`root'"', 1, length(`"`root'"') - length(`"`suffix'"'))
}
else {
    local root `"`c(pwd)'/"'
}
local root = subinstr(`"`root'"', "\", "/", .)
cd `"`root'"'

local inxlsx  "18100001.xlsx"
local outpdf  "fuel_price_panels_2024_2025_stata.pdf"
local outpng  "fuel_price_panels_2024_2025_stata.png"

local fuel_regular "Regular unleaded gasoline at self service filling stations"
local fuel_premium "Premium unleaded gasoline at self service filling stations"
local fuel_diesel  "Diesel fuel at self service filling stations"
local fuel_heat    "Household heating fuel"

local geo_on1 "Toronto, Ontario"
local geo_on2 "Thunder Bay, Ontario"
local geo_on3 "Ottawa-Gatineau, Ontario part, Ontario/Quebec"
local geo_mb1 "Winnipeg, Manitoba"
local geo_sk1 "Regina, Saskatchewan"
local geo_sk2 "Saskatoon, Saskatchewan"
local geo_ab1 "Calgary, Alberta"
local geo_ab2 "Edmonton, Alberta"

import excel using `"`inxlsx'"', firstrow clear

foreach v of varlist _all {
    local lbl : variable label `v'
    if `"`lbl'"' == "REF_DATE"      local ref_var `v'
    if `"`lbl'"' == "GEO"           local geo_var `v'
    if `"`lbl'"' == "Type of fuel"  local fuel_var `v'
    if `"`lbl'"' == "VALUE"         local value_var `v'
    if `"`lbl'"' == "UOM"           local uom_var `v'
}

rename `ref_var'  ref_date
rename `geo_var'  geo
rename `fuel_var' fuel
rename `value_var' value
rename `uom_var'  uom

keep ref_date geo fuel value uom
keep if fuel == `"`fuel_regular'"' | fuel == `"`fuel_premium'"' | fuel == `"`fuel_diesel'"' | fuel == `"`fuel_heat'"'
keep if geo == `"`geo_on1'"' | geo == `"`geo_on2'"' | geo == `"`geo_on3'"' | ///
        geo == `"`geo_mb1'"' | geo == `"`geo_sk1'"' | geo == `"`geo_sk2'"' | ///
        geo == `"`geo_ab1'"' | geo == `"`geo_ab2'"'

gen mdate = monthly(ref_date, "YM")
format mdate %tmMon_CCYY
keep if inrange(mdate, ym(2024, 11), ym(2025, 12))

assert uom == "Cents per litre"

gen str12 province = ""
replace province = "Ontario"      if geo == `"`geo_on1'"' | geo == `"`geo_on2'"' | geo == `"`geo_on3'"'
replace province = "Manitoba"     if geo == `"`geo_mb1'"'
replace province = "Saskatchewan" if geo == `"`geo_sk1'"' | geo == `"`geo_sk2'"'
replace province = "Alberta"      if geo == `"`geo_ab1'"' | geo == `"`geo_ab2'"'
assert province != ""

capture destring value, replace force

preserve
    keep if mdate == ym(2025, 3) & province == "Ontario" & fuel == `"`fuel_regular'"'
    count
    assert r(N) == 3
    summarize value, meanonly
    local ont_mean = r(mean)
restore

preserve
    keep if mdate == ym(2025, 6) & province == "Alberta" & fuel == `"`fuel_diesel'"'
    count
    assert r(N) == 2
    summarize value, meanonly
    local ab_mean = r(mean)
restore

collapse (mean) price = value, by(mdate province fuel)

assert abs(price - `ont_mean') < 1e-10 if mdate == ym(2025, 3) & province == "Ontario" & fuel == `"`fuel_regular'"'
assert abs(price - `ab_mean')  < 1e-10 if mdate == ym(2025, 6) & province == "Alberta" & fuel == `"`fuel_diesel'"'
count if province == "Alberta" & fuel == `"`fuel_heat'"'
assert r(N) == 0

gen date = dofm(mdate)
format date %tdMon_CCYY

gen fuel_id = .
replace fuel_id = 1 if fuel == `"`fuel_regular'"'
replace fuel_id = 2 if fuel == `"`fuel_premium'"'
replace fuel_id = 3 if fuel == `"`fuel_diesel'"'
replace fuel_id = 4 if fuel == `"`fuel_heat'"'

label define fuel_lab ///
    1 "Regular gasoline" ///
    2 "Premium gasoline" ///
    3 "Diesel" ///
    4 "Household heating fuel"
label values fuel_id fuel_lab

local x1 = td(01nov2024)
local x2 = td(01jan2025)
local x3 = td(01apr2025)
local x4 = td(01jul2025)
local x5 = td(01oct2025)
local x6 = td(01dec2025)
local announcement = td(14mar2025)
local repeal       = td(01apr2025)

local col_on "navy"
local col_mb "teal"
local col_sk "orange_red"
local col_ab "cranberry"
local lw "medthin"

local panel_xlab xlabel(`x1' "Nov 2024" ///
                        `x2' "Jan 2025" ///
                        `x3' "Apr 2025" ///
                        `x4' "Jul 2025" ///
                        `x5' "Oct 2025" ///
                        `x6' "Dec 2025", angle(45) labsize(small))

local panel_opts ///
    xscale(range(`x1' `x6')) ///
    xline(`announcement', lcolor(red) lpattern(dot) lwidth(medthin)) ///
    xline(`repeal', lcolor(red) lpattern(dash) lwidth(medthin)) ///
    `panel_xlab' ///
    xtitle("") ///
    ytitle("Cents per litre", size(small)) ///
    ylabel(, angle(horizontal) labsize(small)) ///
    legend(off) ///
    graphregion(color(white) margin(small)) ///
    plotregion(fcolor(white) lcolor(none) margin(medsmall))

twoway ///
    (line price date if fuel_id == 1 & province == "Ontario", sort lcolor(`col_on') lpattern(solid)     lwidth(`lw')) ///
    (line price date if fuel_id == 1 & province == "Manitoba", sort lcolor(`col_mb') lpattern(dash)      lwidth(`lw')) ///
    (line price date if fuel_id == 1 & province == "Saskatchewan", sort lcolor(`col_sk') lpattern(shortdash) lwidth(`lw')) ///
    (line price date if fuel_id == 1 & province == "Alberta", sort lcolor(`col_ab') lpattern(longdash)   lwidth(`lw')), ///
    title("Regular gasoline", size(medsmall)) ///
    `panel_opts' ///
    name(panel_regular, replace)

twoway ///
    (line price date if fuel_id == 2 & province == "Ontario", sort lcolor(`col_on') lpattern(solid)     lwidth(`lw')) ///
    (line price date if fuel_id == 2 & province == "Manitoba", sort lcolor(`col_mb') lpattern(dash)      lwidth(`lw')) ///
    (line price date if fuel_id == 2 & province == "Saskatchewan", sort lcolor(`col_sk') lpattern(shortdash) lwidth(`lw')) ///
    (line price date if fuel_id == 2 & province == "Alberta", sort lcolor(`col_ab') lpattern(longdash)   lwidth(`lw')), ///
    title("Premium gasoline", size(medsmall)) ///
    `panel_opts' ///
    name(panel_premium, replace)

twoway ///
    (line price date if fuel_id == 3 & province == "Ontario", sort lcolor(`col_on') lpattern(solid)     lwidth(`lw')) ///
    (line price date if fuel_id == 3 & province == "Manitoba", sort lcolor(`col_mb') lpattern(dash)      lwidth(`lw')) ///
    (line price date if fuel_id == 3 & province == "Saskatchewan", sort lcolor(`col_sk') lpattern(shortdash) lwidth(`lw')) ///
    (line price date if fuel_id == 3 & province == "Alberta", sort lcolor(`col_ab') lpattern(longdash)   lwidth(`lw')), ///
    title("Diesel", size(medsmall)) ///
    `panel_opts' ///
    name(panel_diesel, replace)

twoway ///
    (line price date if fuel_id == 4 & province == "Ontario", sort lcolor(`col_on') lpattern(solid)     lwidth(`lw')) ///
    (line price date if fuel_id == 4 & province == "Manitoba", sort lcolor(`col_mb') lpattern(dash)      lwidth(`lw')) ///
    (line price date if fuel_id == 4 & province == "Saskatchewan", sort lcolor(`col_sk') lpattern(shortdash) lwidth(`lw')) ///
    (line price date if fuel_id == 4 & province == "Alberta", sort lcolor(`col_ab') lpattern(longdash)   lwidth(`lw')), ///
    title("Household heating fuel", size(medsmall)) ///
    `panel_opts' ///
    name(panel_heating, replace)

graph combine panel_regular panel_premium panel_diesel panel_heating, ///
    cols(2) ///
    imargin(tiny) ///
    xsize(11.5) ysize(8.2) ///
    title("Monthly retail fuel prices in four backstop provinces", size(medium)) ///
    subtitle("Ontario = navy solid; Manitoba = teal dash; Saskatchewan = orange-red shortdash; Alberta = cranberry longdash", size(vsmall)) ///
    note("Source: Statistics Canada table 18-10-0001-01 (file 18100001)." ///
         "Province series are unweighted averages of available urban centres. Alberta household heating fuel is unavailable in this table." ///
         "Red dotted line = announcement (14 Mar 2025); red dashed line = repeal (1 Apr 2025).", ///
         size(vsmall) span) ///
    graphregion(color(white) margin(medsmall)) ///
    name(fuel_panels, replace)

graph export `"`outpdf'"', replace
graph export `"`outpng'"', width(3600) replace

display as result "Wrote `outpdf'"
display as result "Wrote `outpng'"
