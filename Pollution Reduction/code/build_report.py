#!/usr/bin/env python3
"""Build a DOCX report for the GGPPA empirical analysis."""
from __future__ import annotations

import math
from pathlib import Path
from typing import Iterable, List

import pandas as pd
from docx import Document
from docx.enum.section import WD_SECTION
from docx.enum.table import WD_ALIGN_VERTICAL
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Inches, Pt, RGBColor

ROOT = Path(__file__).resolve().parent.parent
PROC = ROOT / 'processed_data'
FIG = ROOT / 'figures'
REPORT_DIR = ROOT / 'report'
REPORT_DIR.mkdir(parents=True, exist_ok=True)

REPORT_DOCX = REPORT_DIR / 'ggppa_empirical_report.docx'

# 2023 full-backstop calendar-year average (cents/L)
# Calculated as (11.05 * 3 + 14.31 * 9) / 12 — see ggppa_analysis._full_year_avg_cents_per_litre
RATE_2023_FULL_CPL = 13.495


def shade_cell(cell, fill: str) -> None:
    tc_pr = cell._tc.get_or_add_tcPr()
    shd = OxmlElement('w:shd')
    shd.set(qn('w:fill'), fill)
    tc_pr.append(shd)


def set_cell_text(cell, text: str, bold: bool = False, font_size: int = 10) -> None:
    cell.text = ''
    p = cell.paragraphs[0]
    p.alignment = WD_ALIGN_PARAGRAPH.LEFT
    run = p.add_run(text)
    run.bold = bold
    run.font.size = Pt(font_size)
    run.font.name = 'Aptos'
    cell.vertical_alignment = WD_ALIGN_VERTICAL.CENTER


def style_table(table, header_fill: str = 'D9EAF7') -> None:
    table.style = 'Table Grid'
    for i, row in enumerate(table.rows):
        for cell in row.cells:
            for p in cell.paragraphs:
                for run in p.runs:
                    run.font.name = 'Aptos'
                    run.font.size = Pt(10)
            cell.vertical_alignment = WD_ALIGN_VERTICAL.CENTER
        if i == 0:
            for cell in row.cells:
                shade_cell(cell, header_fill)
                for p in cell.paragraphs:
                    for run in p.runs:
                        run.bold = True


def add_caption(doc: Document, text: str) -> None:
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    run = p.add_run(text)
    run.italic = True
    run.font.size = Pt(9)
    run.font.name = 'Aptos'
    p.paragraph_format.space_after = Pt(10)


def add_paragraph(doc: Document, text: str, *, first_line_indent: float = 0.0) -> None:
    p = doc.add_paragraph()
    p.style = doc.styles['Normal']
    p.paragraph_format.first_line_indent = Inches(first_line_indent)
    p.paragraph_format.space_after = Pt(6)
    run = p.add_run(text)
    run.font.name = 'Aptos'
    run.font.size = Pt(10.5)


def add_bullets(doc: Document, items: Iterable[str]) -> None:
    for item in items:
        p = doc.add_paragraph(style='List Bullet')
        p.paragraph_format.space_after = Pt(3)
        r = p.add_run(item)
        r.font.name = 'Aptos'
        r.font.size = Pt(10.5)


def set_document_defaults(doc: Document) -> None:
    sec = doc.sections[0]
    sec.top_margin = Inches(0.8)
    sec.bottom_margin = Inches(0.7)
    sec.left_margin = Inches(0.9)
    sec.right_margin = Inches(0.9)

    styles = doc.styles
    styles['Normal'].font.name = 'Aptos'
    styles['Normal'].font.size = Pt(10.5)

    for style_name, size, color in [
        ('Title', 24, RGBColor(31, 78, 121)),
        ('Heading 1', 15, RGBColor(31, 78, 121)),
        ('Heading 2', 12.5, RGBColor(46, 88, 129)),
        ('Heading 3', 11.5, RGBColor(46, 88, 129)),
    ]:
        style = styles[style_name]
        style.font.name = 'Aptos'
        style.font.size = Pt(size)
        style.font.color.rgb = color
        style.font.bold = True

    # Header/footer
    header_p = sec.header.paragraphs[0]
    header_p.alignment = WD_ALIGN_PARAGRAPH.RIGHT
    header_run = header_p.add_run('Empirical evaluation of the Canadian GGPPA')
    header_run.font.name = 'Aptos'
    header_run.font.size = Pt(8)
    header_run.font.color.rgb = RGBColor(90, 90, 90)

    footer_p = sec.footer.paragraphs[0]
    footer_p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    footer_run = footer_p.add_run('Prepared for ECON0053 tax policy analysis package')
    footer_run.font.name = 'Aptos'
    footer_run.font.size = Pt(8)
    footer_run.font.color.rgb = RGBColor(90, 90, 90)


def fmt_p(x: float) -> str:
    if pd.isna(x):
        return ''
    if x < 0.001:
        return '< .001'
    return f'= {x:.3f}'


def main() -> None:
    reg = pd.read_csv(PROC / 'regression_results.csv')
    report_key = pd.read_csv(PROC / 'report_key_regressions.csv')
    transport_es = pd.read_csv(PROC / 'event_study_transport_total.csv')
    residential_es = pd.read_csv(PROC / 'event_study_residential_placebo.csv')
    gas = pd.read_csv(PROC / 'national_gross_gasoline_sales_2004_2024.csv')
    policy = pd.read_csv(PROC / 'policy_schedule_province_year.csv')

    pref = reg[(reg['sample'] == '2005_2023') & (reg['outcome'] == 'transport_total') & (reg['spec'] == 'cont_fe_trend')].iloc[0]
    eff_1cpl = 100 * (math.exp(pref['beta']) - 1)
    eff_2023 = 100 * (math.exp(pref['beta'] * RATE_2023_FULL_CPL) - 1)
    eff_2023_low = 100 * (math.exp((pref['beta'] - 1.96 * pref['se']) * RATE_2023_FULL_CPL) - 1)
    eff_2023_high = 100 * (math.exp((pref['beta'] + 1.96 * pref['se']) * RATE_2023_FULL_CPL) - 1)

    nat_2019 = gas.loc[gas['year'] == 2019, 'gross_gasoline_billion_litres'].iloc[0]
    nat_2020 = gas.loc[gas['year'] == 2020, 'gross_gasoline_billion_litres'].iloc[0]
    nat_2024 = gas.loc[gas['year'] == 2024, 'gross_gasoline_billion_litres'].iloc[0]

    doc = Document()
    set_document_defaults(doc)

    # ------------------------------------------------------------------
    # Title page
    # ------------------------------------------------------------------
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.space_before = Pt(60)
    p.paragraph_format.space_after = Pt(18)
    run = p.add_run('Evaluating the Canadian Greenhouse Gas Pollution Pricing Act')
    run.font.name = 'Aptos'
    run.font.size = Pt(22)
    run.bold = True
    run.font.color.rgb = RGBColor(31, 78, 121)

    p2 = doc.add_paragraph()
    p2.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p2.paragraph_format.space_after = Pt(8)
    r2 = p2.add_run('Province-year evidence on transport emissions, with official fuel-consumption data used descriptively')
    r2.font.name = 'Aptos'
    r2.font.size = Pt(13)
    r2.font.color.rgb = RGBColor(70, 70, 70)

    p3 = doc.add_paragraph()
    p3.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p3.paragraph_format.space_after = Pt(22)
    r3 = p3.add_run('Analytical report and reproducible package')
    r3.font.name = 'Aptos'
    r3.font.size = Pt(11)
    r3.italic = True
    r3.font.color.rgb = RGBColor(90, 90, 90)

    callout = doc.add_table(rows=1, cols=1)
    callout.autofit = True
    cell = callout.cell(0, 0)
    shade_cell(cell, 'EAF4FB')
    cell.text = ''
    p = cell.paragraphs[0]
    p.paragraph_format.space_after = Pt(0)
    r = p.add_run('Headline finding. ')
    r.bold = True
    r.font.name = 'Aptos'
    r.font.size = Pt(11)
    r2 = p.add_run(
        f"In the preferred continuous-treatment difference-in-differences model, each additional 1 cent per litre of federal fuel charge is associated with about {eff_1cpl:.2f}% lower provincial transport emissions. Applied to the 2023 full-year-equivalent backstop rate, that maps to an implied transport-emissions reduction of about {eff_2023:.1f}% relative to a zero-federal-charge counterfactual (95% CI {eff_2023_low:.1f}% to {eff_2023_high:.1f}%)."
    )
    r2.font.name = 'Aptos'
    r2.font.size = Pt(11)

    doc.add_paragraph('')
    meta = doc.add_paragraph()
    meta.alignment = WD_ALIGN_PARAGRAPH.CENTER
    m = meta.add_run('Prepared from official ECCC, CRA, Department of Finance Canada, and Statistics Canada sources\nMarch 2026')
    m.font.name = 'Aptos'
    m.font.size = Pt(10)
    m.font.color.rgb = RGBColor(90, 90, 90)

    doc.add_page_break()

    # ------------------------------------------------------------------
    # Abstract
    # ------------------------------------------------------------------
    doc.add_heading('Abstract', level=1)
    add_paragraph(
        doc,
        'This report evaluates whether the federal backstop created by the Greenhouse Gas Pollution Pricing Act (GGPPA) reduced carbon-intensive fuel use in Canada. The empirical design exploits province-year variation in the federal consumer fuel charge: Ontario, Manitoba, Saskatchewan, and New Brunswick entered on 1 April 2019; Alberta on 1 January 2020; New Brunswick exited in April 2020 and re-entered in July 2023; and Newfoundland and Labrador, Nova Scotia, and Prince Edward Island entered in July 2023. The core causal analysis uses Environment and Climate Change Canada’s official province-by-sector greenhouse gas inventory for 1990-2023, focusing on transport emissions as the closest policy-relevant proxy for fuel use that could be fully staged and audited in this sandbox. A continuous-treatment difference-in-differences specification with province fixed effects, year fixed effects, and province-specific linear trends yields a negative estimated effect of the federal fuel charge on provincial transport emissions. Simpler specifications and shorter samples are less decisive, and a placebo residential-sector outcome becomes null once province trends are included. The balance of evidence is therefore suggestive rather than definitive: the federal backstop appears to have reduced transport emissions, but the magnitude is sensitive to specification and the inferential setting is constrained by a small number of provinces.'
    )

    # ------------------------------------------------------------------
    # 1. Background and evaluand
    # ------------------------------------------------------------------
    doc.add_heading('1. Policy background and evaluand', level=1)
    add_paragraph(
        doc,
        'The GGPPA created a federal carbon-pricing backstop with two main components: a fuel charge applied to covered fuels in listed provinces and an output-based pricing system for large industrial emitters. This report evaluates the consumer-facing fuel charge only. The analysis window ends in 2023 because the official provincial emissions panel currently available in the local package runs through that year, even though the federal government subsequently set fuel-charge rates to zero effective 1 April 2025.'
    )
    add_paragraph(
        doc,
        'The estimand is not “carbon pricing versus no carbon pricing anywhere.” Quebec and British Columbia, the cleanest control provinces for the federal consumer fuel charge, operated their own pricing systems. Accordingly, the estimates should be interpreted as the incremental effect of being under the federal fuel-charge backstop relative to provinces not under the federal consumer fuel charge in the same year.'
    )

    t = doc.add_table(rows=1, cols=3)
    hdr = t.rows[0].cells
    set_cell_text(hdr[0], 'Province group', bold=True)
    set_cell_text(hdr[1], 'Federal fuel-charge timing', bold=True)
    set_cell_text(hdr[2], 'Role in design', bold=True)
    rows = [
        ('Ontario, Manitoba, Saskatchewan', 'From 1 April 2019', 'Early treated'),
        ('Alberta', 'From 1 January 2020', 'Early treated'),
        ('New Brunswick', '1 April 2019; off from 1 April 2020; on again from 1 July 2023', 'Treated with interruption'),
        ('Newfoundland and Labrador, Nova Scotia, Prince Edward Island', 'From 1 July 2023', 'Late treated'),
        ('Quebec, British Columbia', 'No federal consumer fuel charge during sample', 'Never-federal controls'),
    ]
    for row in rows:
        cells = t.add_row().cells
        for i, text in enumerate(row):
            set_cell_text(cells[i], text)
    style_table(t)
    add_caption(doc, 'Table 1. Province treatment timing used in the empirical design.')

    # ------------------------------------------------------------------
    # 2. Data provenance
    # ------------------------------------------------------------------
    doc.add_heading('2. Data provenance and scope', level=1)
    add_paragraph(
        doc,
        'Three official datasets underpin the package. First, the main outcome data are from Environment and Climate Change Canada’s official greenhouse gas inventory, which reports annual provincial emissions by economic sector and subsector through 2023. Second, official fuel-charge rates and commencement dates were taken from Canada Revenue Agency and Department of Finance Canada pages. Third, Statistics Canada Table 23-10-0066-01 (“Sales of fuel used for road motor vehicles, annual”) was partially staged through an official chart CSV and the official cube metadata file. The national gasoline-sales series is therefore included directly in the package, while the full province-by-fuel cube export could not be programmatically staged because the selected-data endpoint repeatedly failed inside the sandbox.'
    )

    t = doc.add_table(rows=1, cols=4)
    hdr = t.rows[0].cells
    for i, text in enumerate(['Source', 'Coverage', 'Variables used', 'Purpose in analysis']):
        set_cell_text(hdr[i], text, bold=True)
    source_rows = [
        ('ECCC official greenhouse gas inventory', '1990-2023, province by sector/subsector', 'kt CO2e for total transport, passenger transport, cars/light trucks/motorcycles, freight transport, freight trucks/rail, residential buildings, total provincial inventory', 'Main causal outcomes'),
        ('CRA fuel-charge schedule', '2019-2025, by fuel type', 'Gasoline cents per litre; statutory timing', 'Treatment intensity construction'),
        ('Statistics Canada Table 23-10-0066-01', '1987-2024, road motor vehicle fuel sales', 'National gross gasoline chart CSV; cube metadata', 'Descriptive fuel-consumption context and source verification'),
    ]
    for row in source_rows:
        cells = t.add_row().cells
        for i, text in enumerate(row):
            set_cell_text(cells[i], text)
    style_table(t)
    add_caption(doc, 'Table 2. Official data sources used in the package.')

    add_paragraph(
        doc,
        'The scope was intentionally chosen to balance causal credibility against data availability. A province-year transport-emissions panel offers consistent coverage, a long pre-period, and a direct connection to the policy’s central objective—reducing greenhouse gas emissions from fossil-fuel use. The report therefore treats transport emissions as the primary evaluand and national gasoline sales as descriptive supporting evidence.'
    )

    # ------------------------------------------------------------------
    # 3. Methodology
    # ------------------------------------------------------------------
    doc.add_heading('3. Methodology', level=1)
    add_paragraph(
        doc,
        'The core specification is a continuous-treatment difference-in-differences model. Rather than coding treatment as a simple on/off variable, the model uses the annual average federal gasoline charge (in cents per litre) faced by each province-year. This matters because the backstop rate increased over time and some provinces entered mid-year. The preferred estimating equation is:'
    )
    eq = doc.add_paragraph()
    eq.alignment = WD_ALIGN_PARAGRAPH.CENTER
    r = eq.add_run('ln(E_it) = α_i + γ_t + β FC_it + δ_i·t + ε_it')
    r.font.name = 'Cambria Math'
    r.font.size = Pt(12)
    add_paragraph(
        doc,
        'Here E_it denotes the emissions outcome for province i in year t, FC_it is the calendar-year average federal gasoline fuel charge, α_i are province fixed effects, γ_t are year fixed effects, and δ_i·t are province-specific linear trends. Standard errors are clustered by province. Because the outcome is logged, β is a semi-elasticity: the implied percentage effect of a tax change Δ is 100·(exp(βΔ)-1).'
    )
    add_paragraph(
        doc,
        'Two complementary diagnostics are also reported. First, a simpler two-way fixed-effects model omits province trends to show how much the result depends on flexible province-specific trajectories. Second, a coarse event-study checks for obvious pre-trends and the timing of post-treatment adjustment. A binary-treatment fixed-effects model is shown as a lower-information benchmark.'
    )
    add_paragraph(
        doc,
        'An instrumental-variables price regression was considered but not adopted as the main design. When researchers estimate fuel-demand elasticities using market gasoline prices, prices are endogenous and gasoline taxes are a tempting instrument. Yet the gasoline-tax IV itself can be compromised by anticipatory purchases around known tax changes. Because this project’s question is about the policy’s reduced-form causal effect, the statutory fuel-charge schedule is cleaner to use directly as treatment than to re-route the analysis through potentially endogenous retail prices.'
    )

    # ------------------------------------------------------------------
    # 4. Data engineering and calculations
    # ------------------------------------------------------------------
    doc.add_heading('4. Data engineering and calculations', level=1)
    add_bullets(doc, [
        'ECCC raw data were filtered to the 10 provinces and converted from text to numeric kilotonnes of CO2 equivalent.',
        'Outcome series were extracted for total provincial emissions, total transport, passenger transport, cars/light trucks/motorcycles, total freight transport, heavy-duty trucks/rail, and residential buildings (placebo sector).',
        'CRA fiscal-year gasoline charge rates were converted into calendar-year averages. For example, a province treated for the full calendar year 2020 faces (3 months × 2019-20 rate + 9 months × 2020-21 rate) / 12.',
        'Mid-year entries were handled proportionally. For example, the Atlantic provinces entering on 1 July 2023 receive 6/12 of the 2023-24 gasoline rate for calendar year 2023.',
        'The preferred regression sample is 2005-2023, which preserves a long pre-period while avoiding excessive reliance on the very early 1990s.'
    ])

    pcalc = doc.add_paragraph()
    pcalc.paragraph_format.space_after = Pt(6)
    rr = pcalc.add_run('Worked example for 2023. ')
    rr.bold = True
    rr.font.name = 'Aptos'
    rr.font.size = Pt(10.5)
    rr2 = pcalc.add_run('The statutory gasoline rate for 2023-24 is 14.31 cents per litre. A province subject to the federal fuel charge for the full 2023 calendar year faces 13.495 cents per litre on a calendar-year basis because January-March 2023 used the 2022-23 rate (11.05 cents) and April-December used the 2023-24 rate (14.31 cents). Provinces entering only on 1 July 2023 face 7.155 cents per litre for calendar year 2023.')
    rr2.font.name = 'Aptos'
    rr2.font.size = Pt(10.5)

    # ------------------------------------------------------------------
    # 5. Results
    # ------------------------------------------------------------------
    doc.add_heading('5. Results', level=1)
    doc.add_heading('5.1 Descriptive context', level=2)
    add_paragraph(
        doc,
        f'Statistics Canada’s national gross gasoline-sales series shows why a simple Canada-wide before/after comparison would be a trap. Gross gasoline sales were {nat_2019:.3f} billion litres in 2019, fell to {nat_2020:.3f} billion litres in 2020 during the pandemic shock, and recovered to {nat_2024:.3f} billion litres by 2024. Aggregate national data therefore combine policy effects with large confounders such as COVID-19, macroeconomic recovery, and regional composition changes.'
    )
    doc.add_picture(str(FIG / 'figure_1_national_gross_gasoline_sales.png'), width=Inches(6.5))
    add_caption(doc, 'Figure 1. Canada gross gasoline sales, from the official Statistics Canada Daily chart CSV derived from Table 23-10-0066-01.')

    add_paragraph(
        doc,
        'A simple indexed comparison of early backstop provinces versus the never-federal provinces (British Columbia and Quebec) suggests a post-2019 relative softening in transport emissions for the treated group, though the pattern is not monotonic because 2020-2021 remain dominated by pandemic and reopening dynamics.'
    )
    doc.add_picture(str(FIG / 'figure_2_transport_index_early_vs_never_federal.png'), width=Inches(6.5))
    add_caption(doc, 'Figure 2. Indexed transport emissions for early federal fuel-charge provinces versus never-federal provinces, 2018 = 100.')

    doc.add_heading('5.2 Main regression results', level=2)
    add_paragraph(
        doc,
        f'The preferred regression estimate for total transport emissions is β = {pref["beta"]:.4f} (SE = {pref["se"]:.4f}, p {fmt_p(pref["p"])}). Interpreted as a semi-elasticity, that is about {eff_1cpl:.2f}% lower provincial transport emissions per additional 1 cent per litre of federal fuel charge. At the 2023 full-year-equivalent backstop rate of 13.495 cents per litre, the implied reduction is {eff_2023:.1f}% (95% CI {eff_2023_low:.1f}% to {eff_2023_high:.1f}%).'
    )
    add_paragraph(
        doc,
        'The effect is directionally similar but imprecise for the narrower “cars, light trucks and motorcycles” series (trend-adjusted coefficient = -0.0069, SE = 0.0058, p = 0.229). That is not shocking: annual province-level subsector data are noisy, and the treatment is applied to all covered fuels rather than gasoline alone. A placebo residential-buildings outcome becomes essentially zero once province trends are included, which increases confidence that the preferred transport result is not merely picking up broad province-specific decarbonization trends.'
    )

    # Key results table
    doc.add_page_break()
    mapping = {
        'transport_total': 'Transport, total',
        'cars_lt_moto': 'Cars, light trucks & motorcycles',
        'residential': 'Residential buildings (placebo)',
        'cont_fe': 'Continuous treatment + FE',
        'cont_fe_trend': 'Continuous treatment + FE + province trends',
        'binary_fe': 'Binary treatment + FE',
    }
    compact = report_key[
        ((report_key['outcome'] == 'transport_total') & (report_key['spec'].isin(['cont_fe', 'cont_fe_trend', 'binary_fe'])))
        | ((report_key['outcome'] == 'residential') & (report_key['spec'] == 'cont_fe_trend'))
    ].copy()
    table = doc.add_table(rows=1, cols=5)
    headers = table.rows[0].cells
    for i, text in enumerate(['Outcome', 'Specification', 'Coefficient', 'SE', 'p-value']):
        set_cell_text(headers[i], text, bold=True)
    for _, row in compact.iterrows():
        cells = table.add_row().cells
        set_cell_text(cells[0], mapping[row['outcome']])
        set_cell_text(cells[1], mapping[row['spec']])
        set_cell_text(cells[2], f"{row['beta']:.4f}")
        set_cell_text(cells[3], f"{row['se']:.4f}")
        set_cell_text(cells[4], f"{row['p']:.3f}")
    style_table(table)
    add_caption(doc, 'Table 3. Compact regression summary for the preferred sample (2005-2023). Continuous-treatment coefficients are semi-elasticities with respect to the annual average federal gasoline charge in cents per litre.')

    doc.add_heading('5.3 Dynamic evidence and pre-trends', level=2)
    add_paragraph(
        doc,
        'The event-study provides a sanity check rather than a magic truth machine. The lead coefficients for transport emissions are small and statistically indistinguishable from zero, which is reassuring insofar as it suggests no glaring pre-treatment divergence immediately before adoption. Post-treatment coefficients turn negative over time, but confidence intervals are wide. This is consistent with a modest cumulative effect rather than a dramatic instantaneous break.'
    )
    doc.add_picture(str(FIG / 'figure_3_event_study_transport.png'), width=Inches(6.3))
    add_caption(doc, 'Figure 3. Event-study for transport emissions. The omitted year is one year before first treatment. Never-federal provinces act as controls.')

    # ------------------------------------------------------------------
    # 6. Discussion and balanced interpretation
    # ------------------------------------------------------------------
    doc.add_heading('6. Discussion and balanced interpretation', level=1)
    add_paragraph(
        doc,
        'Supportive interpretation. The preferred continuous-treatment model indicates a negative, statistically significant association between the federal backstop and provincial transport emissions, and the placebo sector no longer responds once province-specific trends are introduced. The sign and broad magnitude are also consistent with earlier Canadian evidence finding that British Columbia’s carbon tax reduced gasoline demand and emissions more than an equivalent untaxed price movement would predict.'
    )
    add_paragraph(
        doc,
        'Skeptical interpretation. The result is not rock-solid across every reasonable specification. Simpler fixed-effects models are not statistically significant, shorter-sample estimates weaken, and the event-study is imprecise. Moreover, the comparison is between federal-backstop provinces and provinces not under the federal consumer fuel charge, not between carbon pricing and a clean no-pricing world. Quebec and British Columbia had their own pricing systems, which likely biases the federal-backstop estimate toward a smaller incremental effect. In addition, only ten provinces are available for clustered inference, so p-values deserve humility rather than swagger.'
    )
    add_paragraph(
        doc,
        'The sensible synthesis is that the federal fuel-charge backstop appears to have reduced transport emissions, but the current evidence package should be described as suggestive and policy-relevant rather than final or bulletproof.'
    )

    # ------------------------------------------------------------------
    # 7. Limitations
    # ------------------------------------------------------------------
    doc.add_heading('7. Limitations', level=1)
    add_bullets(doc, [
        'The strongest limitation is outcome measurement for direct fuel consumption. The official Statistics Canada fuel-sales table was identified and partially staged, but the dynamic province-level selected-data export endpoint could not be reliably fetched inside the sandbox. The package therefore relies on the official ECCC transport-emissions panel for the main causal analysis and uses official national fuel-sales data only descriptively.',
        'The province count is small, so cluster-robust inference is inherently fragile.',
        'The controls are not untreated in a broad policy sense. Quebec and British Columbia operated their own pricing systems, so the estimates are best read as incremental federal-backstop effects.',
        'Annual data smooth over within-year pass-through, behavioural anticipation, and possible short-run stockpiling around tax changes.',
        'Additional macro controls such as provincial GDP, unemployment, or population would be useful extensions, but the present design instead leans on fixed effects and province-specific trends.'
    ])

    # ------------------------------------------------------------------
    # 8. Conclusion
    # ------------------------------------------------------------------
    doc.add_heading('8. Conclusion', level=1)
    add_paragraph(
        doc,
        'Within the constraints of auditable official data successfully staged in this environment, the federal consumer fuel-charge component of the GGPPA appears to have moved emissions in the intended direction. The preferred estimate implies roughly a 12% reduction in provincial transport emissions at the 2023 full-year-equivalent federal backstop rate relative to a zero-federal-charge counterfactual, but this conclusion is specification-sensitive and should be stated with caution. The most honest bottom line is neither “the tax obviously failed” nor “case closed, victory parade”: the evidence supports effectiveness, but not with the kind of precision that would justify chest-thumping.'
    )
    add_paragraph(
        doc,
        'The next empirical upgrade should be to recover the full province-by-fuel Statistics Canada cube and estimate the same design on direct road-fuel sales or fuel use per capita. That would tighten the link between the statutory fuel charge and the behavioural margin it was designed to target.'
    )

    # ------------------------------------------------------------------
    # Appendix
    # ------------------------------------------------------------------
    doc.add_page_break()
    doc.add_heading('Appendix A. Dynamic placebo check', level=1)
    add_paragraph(
        doc,
        'For completeness, Figure A1 shows the same event-study design applied to residential building emissions. The absence of a coherent post-treatment response after allowing for province-level trends in the main regressions is consistent with the interpretation that the federal fuel charge primarily operates through transport-related energy use rather than broad, mechanically simultaneous reductions across all sectors.'
    )
    doc.add_picture(str(FIG / 'figure_4_event_study_residential_placebo.png'), width=Inches(6.3))
    add_caption(doc, 'Figure A1. Event-study placebo: residential building emissions.')

    doc.add_heading('Appendix B. Transport result robustness across samples', level=1)
    transport_rows = reg[(reg['outcome'] == 'transport_total') & (reg['spec'].isin(['cont_fe', 'cont_fe_trend', 'binary_fe']))].copy()
    table = doc.add_table(rows=1, cols=6)
    hdr = table.rows[0].cells
    for i, text in enumerate(['Sample', 'Specification', 'Coefficient', 'SE', 'p-value', 'N']):
        set_cell_text(hdr[i], text, bold=True)
    for _, row in transport_rows.iterrows():
        cells = table.add_row().cells
        set_cell_text(cells[0], row['sample'])
        set_cell_text(cells[1], mapping.get(row['spec'], row['spec']))
        set_cell_text(cells[2], f"{row['beta']:.4f}")
        set_cell_text(cells[3], f"{row['se']:.4f}")
        set_cell_text(cells[4], f"{row['p']:.3f}")
        set_cell_text(cells[5], str(int(row['n'])))
    style_table(table)
    add_caption(doc, 'Table A1. Transport-emissions estimates across sample definitions.')

    doc.add_heading('References', level=1)
    refs = [
        'Arcila, A., & Baker, J. D. (2022). Evaluating carbon tax policy: A methodological reassessment of a natural experiment. Energy Economics, 111, 106053. https://doi.org/10.1016/j.eneco.2022.106053',
        'Coglianese, J., Davis, L. W., Kilian, L., & Stock, J. H. (2017). Anticipation, tax avoidance, and the price elasticity of gasoline demand. Journal of Applied Econometrics, 32(1), 1-15.',
        'Department of Finance Canada. (2025, March 22). Removing the consumer carbon price, effective April 1, 2025. Government of Canada.',
        'Environment and Climate Change Canada. (2025). Canada’s official greenhouse gas inventory. Government of Canada.',
        'Rivers, N., & Schaufele, B. (2015). Salience of carbon taxes in the gasoline market. Journal of Environmental Economics and Management, 74, 23-36. https://doi.org/10.1016/j.jeem.2015.07.002',
        'Statistics Canada. (2025). Table 23-10-0066-01: Sales of fuel used for road motor vehicles, annual. Government of Canada.',
        'Canada Revenue Agency. (2025). Fuel charge rates. Government of Canada.',
        'Canada Revenue Agency. (2025). Charge on fuel held in a listed province on adjustment day. Government of Canada.',
    ]
    for ref in refs:
        add_paragraph(doc, ref)

    doc.save(REPORT_DOCX)
    print(f'[OK] wrote {REPORT_DOCX}')


if __name__ == '__main__':
    main()
