#!/usr/bin/env python3
"""Insert DAC section text and figures into ECON0053 Draft.docx.

Finds the placeholder paragraph and replaces it with:
  - Sub-heading + text + figures for Progressivity
  - Sub-heading + text + figures for Pollution Reduction

Backs up the original before modifying.
"""
from __future__ import annotations

import shutil
from pathlib import Path

from docx import Document
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Inches, Pt

ROOT = Path(__file__).resolve().parent.parent
DOCX_PATH = ROOT / "ECON0053 Draft.docx"
BACKUP_PATH = ROOT / "ECON0053 Draft_backup.docx"

# Figure paths
FIG_NET_ETR = ROOT / "Quantitative" / "Analysis" / "Figures" / "fig_etr_net_family4_base_2024.png"
FIG_KAKWANI = ROOT / "Quantitative" / "Analysis" / "Figures" / "kakwani_heatmap_facets_combined.png"
FIG_EVENT_STUDY = (
    ROOT
    / "Pollution Reduction"
    / "ggppa_stata_replication"
    / "output"
    / "figures"
    / "figure_3_event_study_transport_stata.png"
)

# ── Text blocks ──────────────────────────────────────────────────────────────

PROGRESSIVITY_TEXT = (
    "Our first data analysis evaluates the distributional incidence of the "
    "GGPPA fuel charge and Canada Carbon Rebate (CCR) across the household "
    "income distribution. We construct a reduced-form incidence model using "
    "Statistics Canada\u2019s Survey of Household Spending (Table 11-10-0223-01), "
    "consumer price data (Table 18-10-0001-01), and household counts "
    "(Table 36-10-0101-01), covering Ontario, Manitoba, Saskatchewan, and "
    "Alberta from 2019 to 2024. The model imputes household fuel quantities "
    "from expenditure data\u2014dividing gasoline and heating oil spending by "
    "annual average retail prices, and converting natural gas expenditure to "
    "physical units using province-specific GJ-per-dollar factors\u2014then "
    "applies statutory fuel charge rates from the CRA schedule to compute "
    "direct fuel charges. Indirect price effects on other goods and services "
    "are captured through a multiplicative wedge calibrated to Department of "
    "Finance Canada\u2019s published average household cost-impact figures. The "
    "gross fuel charge burden (direct plus indirect) is compared against CCR "
    "rebate schedules to determine net household incidence, and effective tax "
    "rates (ETRs) are computed as the ratio of each burden measure to total "
    "household expenditure.\n\n"
    "The gross fuel charge is unambiguously regressive. In 2024, the lowest "
    "income quintile faces a gross ETR of 0.94\u20131.30% across the four "
    "provinces, compared with 0.52\u20130.99% for the highest quintile; Kakwani "
    "indices for the gross burden range from \u22120.03 (Manitoba) to \u22120.14 "
    "(Alberta), confirming that the tax falls proportionally more heavily on "
    "lower-expenditure households. This regressivity reflects the "
    "well-documented pattern that lower-income households devote a larger "
    "share of total spending to energy and fuel (Tombe and Winter, 2024).\n\n"
    "The CCR rebate, however, substantially reverses this distributional "
    "gradient. Under the base schedule for a family of four, the lowest "
    "quintile receives a net transfer in every province, with net ETRs "
    "ranging from \u22121.51% (Ontario) to \u22122.60% (Alberta)\u2014meaning the rebate "
    "exceeds the full gross cost by a considerable margin. The highest "
    "quintile, by contrast, ranges from a modest net transfer of \u22120.18% in "
    "Alberta to a small net cost of +0.14% in Manitoba and Saskatchewan. "
    "Kakwani indices for net incidence (computed for a single adult under "
    "the base schedule) are uniformly positive across all province-years, "
    "ranging from +0.17 (Ontario, 2024) to +0.70 (Manitoba, 2021), "
    "indicating that the combined fuel charge and rebate system is "
    "progressive relative to household expenditure."
)

POLLUTION_TEXT = (
    "Our second data analysis assesses the environmental effectiveness of "
    "the GGPPA by estimating its causal impact on transport greenhouse gas "
    "emissions. Using Environment and Climate Change Canada\u2019s official "
    "province-by-sector GHG inventory (1990\u20132023) and CRA fuel charge rate "
    "schedules, we implement a continuous-treatment difference-in-differences "
    "design that exploits variation in the timing and intensity of the "
    "federal fuel charge across provinces. The preferred specification "
    "regresses the natural logarithm of provincial transport emissions on "
    "the annual average federal gasoline charge (in cents per litre), with "
    "province and year fixed effects and province-specific linear trends, "
    "using the 2005\u20132023 sample. Province-specific trends are essential "
    "because pre-treatment emission trajectories differ substantially across "
    "provinces\u2014Alberta\u2019s transport emissions were rising, Ontario\u2019s were "
    "relatively flat, and Manitoba\u2019s were declining\u2014and without accounting "
    "for these heterogeneous trends, a standard two-way fixed effects "
    "estimator would conflate pre-existing trajectories with the treatment "
    "effect. Standard errors are clustered at the province level.\n\n"
    "The preferred estimate yields \u03b2\u2009=\u2009\u22120.0093 "
    "(SE\u2009=\u20090.0046, p\u2009=\u20090.046), implying that each additional "
    "cent per litre of federal fuel charge is associated with approximately "
    "0.92% lower provincial transport emissions. Applied to the 2023 "
    "calendar-year-average backstop rate of 13.495 cents per litre, this "
    "corresponds to an implied reduction of approximately 11.8% relative to "
    "a zero-federal-charge counterfactual (95% CI: \u221222.0% to \u22120.2%). "
    "Several diagnostic checks support the credibility of this estimate. An "
    "event-study specification shows no evidence of differential pre-trends: "
    "lead coefficients are small and statistically indistinguishable from "
    "zero, while post-treatment coefficients turn progressively negative, "
    "consistent with a cumulative behavioural response to rising fuel "
    "charges. As a placebo test, the continuous-treatment specification "
    "(with province-specific trends) applied to residential building "
    "emissions\u2014driven primarily by heating fuels and thus less directly "
    "exposed to the gasoline charge used as the treatment variable\u2014produces "
    "null results, increasing confidence that the transport result reflects "
    "a genuine policy effect rather than broad province-specific "
    "decarbonisation trends (see Data Analysis Appendix for full robustness "
    "results)."
)


# ── Helper functions ─────────────────────────────────────────────────────────


def _make_paragraph(doc: Document, text: str, *, bold: bool = False,
                    italic: bool = False, font_size: float = 11,
                    alignment=None, space_after: float = 6) -> OxmlElement:
    """Create a paragraph OxmlElement with styled text."""
    p_elem = OxmlElement("w:p")

    # Paragraph properties
    pPr = OxmlElement("w:pPr")
    if alignment is not None:
        jc = OxmlElement("w:jc")
        jc.set(qn("w:val"), alignment)
        pPr.append(jc)
    spacing = OxmlElement("w:spacing")
    spacing.set(qn("w:after"), str(int(space_after * 20)))  # twips
    pPr.append(spacing)
    p_elem.append(pPr)

    # Run with text
    r = OxmlElement("w:r")
    rPr = OxmlElement("w:rPr")
    if bold:
        b = OxmlElement("w:b")
        rPr.append(b)
    if italic:
        i_elem = OxmlElement("w:i")
        rPr.append(i_elem)
    sz = OxmlElement("w:sz")
    sz.set(qn("w:val"), str(int(font_size * 2)))  # half-points
    rPr.append(sz)
    szCs = OxmlElement("w:szCs")
    szCs.set(qn("w:val"), str(int(font_size * 2)))
    rPr.append(szCs)
    r.append(rPr)

    t = OxmlElement("w:t")
    t.set(qn("xml:space"), "preserve")
    t.text = text
    r.append(t)
    p_elem.append(r)

    return p_elem


def _make_image_paragraph(doc: Document, image_path: str,
                          width_inches: float = 5.0) -> OxmlElement:
    """Add an image via the high-level API and return its paragraph XML."""
    # We add a temporary paragraph at the end, extract its XML, then remove it
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    run = p.add_run()
    run.add_picture(str(image_path), width=Inches(width_inches))
    p_elem = p._element
    # Detach from body (will be re-inserted at the right position)
    p_elem.getparent().remove(p_elem)
    return p_elem


def _make_caption(doc: Document, text: str) -> OxmlElement:
    """Create a centered italic caption paragraph."""
    return _make_paragraph(
        doc, text, italic=True, font_size=9,
        alignment="center", space_after=10
    )


def find_placeholder(doc: Document) -> int:
    """Find index of the placeholder paragraph in doc.element.body."""
    body = doc.element.body
    for i, child in enumerate(body):
        if child.tag.endswith("}p"):
            text = child.text or ""
            # Also check via runs
            if not text:
                text = "".join(
                    node.text or ""
                    for node in child.iter()
                    if node.tag.endswith("}t")
                )
            if "Progressivity" in text and "Pollution Reduction" in text:
                return i
    raise ValueError("Placeholder paragraph not found in DOCX")


def main() -> None:
    # Back up original
    shutil.copy2(DOCX_PATH, BACKUP_PATH)
    print(f"[OK] Backed up to {BACKUP_PATH.name}")

    doc = Document(DOCX_PATH)
    body = doc.element.body

    # Find placeholder
    placeholder_idx = find_placeholder(doc)
    placeholder_elem = body[placeholder_idx]
    print(f"[OK] Found placeholder at body element index {placeholder_idx}")

    # Build list of new elements to insert (in order)
    new_elements = []

    # Sub-heading: Progressivity
    new_elements.append(_make_paragraph(
        doc, "Progressivity of the Fuel Charge and CCR",
        bold=True, font_size=11, space_after=4
    ))

    # Progressivity text — split on \n\n for proper paragraph breaks
    for chunk in PROGRESSIVITY_TEXT.split("\n\n"):
        new_elements.append(_make_paragraph(
            doc, chunk.strip(), font_size=11, space_after=6
        ))

    # Figure: net ETR
    new_elements.append(_make_image_paragraph(doc, FIG_NET_ETR, 5.0))
    new_elements.append(_make_caption(
        doc,
        "Figure 1. Net effective tax rate by income quintile for a family of "
        "four (base CCR schedule), 2024. Negative values indicate the rebate "
        "exceeds the gross fuel charge cost."
    ))

    # Figure: Kakwani heatmap
    new_elements.append(_make_image_paragraph(doc, FIG_KAKWANI, 5.0))
    new_elements.append(_make_caption(
        doc,
        "Figure 2. Kakwani index heatmap for gross cost (left) and net cost "
        "for a single adult under the base CCR schedule (right), by province "
        "and year. Negative values (blue) indicate regressivity; positive "
        "values (red) indicate progressivity."
    ))

    # Sub-heading: Pollution Reduction
    new_elements.append(_make_paragraph(
        doc, "Environmental Effectiveness: Transport Emissions",
        bold=True, font_size=11, space_after=4
    ))

    # Pollution reduction text
    for chunk in POLLUTION_TEXT.split("\n\n"):
        new_elements.append(_make_paragraph(
            doc, chunk.strip(), font_size=11, space_after=6
        ))

    # Figure: event study
    new_elements.append(_make_image_paragraph(doc, FIG_EVENT_STUDY, 5.0))
    new_elements.append(_make_caption(
        doc,
        "Figure 3. Event-study coefficients for transport emissions. The "
        "omitted period is one year before first treatment. Shaded bands "
        "show 95% confidence intervals. Pre-treatment leads are close to "
        "zero; post-treatment coefficients become progressively negative."
    ))

    # Insert new elements before the placeholder, then remove placeholder
    for elem in new_elements:
        placeholder_elem.addprevious(elem)

    body.remove(placeholder_elem)
    print(f"[OK] Inserted {len(new_elements)} elements, removed placeholder")

    doc.save(DOCX_PATH)
    print(f"[OK] Saved modified {DOCX_PATH.name}")

    # Word count estimate
    total_words = 0
    for p in doc.paragraphs:
        total_words += len(p.text.split())
    print(f"[INFO] Approximate word count: {total_words}")


if __name__ == "__main__":
    main()
