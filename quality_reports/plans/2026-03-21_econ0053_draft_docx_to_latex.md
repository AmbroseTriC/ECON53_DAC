# ECON0053 Draft DOCX to LaTeX Plan

Date: 2026-03-21
Source: `ECON0053 Draft.docx`

## Objective

Convert the Word document to LaTeX while keeping the document content unchanged and ensuring the LaTeX output supports internal cross-references and Chicago author-date citations.

## Steps

1. Inspect the DOCX package structure and extract document text, references, and media inventory.
2. Determine whether direct conversion with `pandoc` is sufficient or whether citation and cross-reference cleanup is required.
3. Generate LaTeX, bibliography, and extracted assets in stable output locations.
4. Patch the generated LaTeX only where necessary to preserve content and make citation/cross-reference behavior explicit.
5. Compile with LaTeX plus bibliography processing and fix build issues.
6. Verify the final PDF against the source document for obvious structural or rendering regressions.

## Deliverables

- `output/doc/ECON0053_Draft.tex`
- Supporting bibliography and extracted assets needed for compilation
- A compiled PDF for verification

## Risks

- Word citations may be stored as plain text rather than structured citation fields.
- Internal references may need manual label insertion if the DOCX does not encode them structurally.
- Equation, table, or image layout may require limited cleanup after conversion.
