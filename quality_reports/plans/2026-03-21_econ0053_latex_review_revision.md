# Plan: ECON0053 LaTeX Review and Revision

**Date:** 2026-03-21

## Objective

Convert `ECON0053 Draft_1.docx` into a final LaTeX manuscript and PDF, incorporate findings from both the proofread and referee-style reviews, and preserve the DAC appendix in a single combined deliverable.

## Planned Work

1. Reuse the existing proofread artifact and create the missing referee-style review report in `quality_reports/`.
2. Build a self-contained manuscript workspace under `Writing/econ0053_draft_rev/` with staged PDF figures and cleaned LaTeX table inputs.
3. Rewrite the draft into article-form LaTeX with:
   - abstract, introduction, literature and policy context
   - incidence and efficiency discussion
   - transport-emissions results
   - evaluation and conclusion
   - `\appendix` for DAC methodology, robustness, and supplementary tables/figures
4. Update `Bibliography_base.bib` with verified citations used in the revised manuscript.
5. Compile with `xelatex`, `bibtex`, `xelatex`, `xelatex`, then verify word count and rendered output.

## Success Criteria

- No remaining draft artifacts, malformed captions, or placeholder references.
- All cited sources appear in the bibliography.
- Main text stays below the 2,500-word target, excluding bibliography and appendix.
- Final deliverables exist as:
  - `quality_reports/paper_review_econ0053_draft_1.md`
  - `quality_reports/ECON0053_Draft_1_revision_matrix.md`
  - `Writing/econ0053_draft_rev/ECON0053_Draft_rev.tex`
  - `Writing/econ0053_draft_rev/ECON0053_Draft_rev.pdf`
