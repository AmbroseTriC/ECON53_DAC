# Plan: PDF to SVG Conversion

Date: 2026-03-21
Task: Convert all single-page PDFs in `SVG Figures and Tables/PDFs/` into SVG files while preserving vector quality.

## Sources

- `SVG Figures and Tables/PDFs/`
- `CLAUDE.md`
- `/Users/ambrosewang/.codex/skills/pdf/SKILL.md`

## Steps

1. Confirm the input PDFs and check whether they are single-page files suitable for one-SVG-per-PDF conversion.
2. Use a vector-preserving converter to export each PDF to SVG in `SVG Figures and Tables/SVGs/`.
3. Verify that each SVG was created and inspect the markup for raster image tags that would indicate non-vector content.

## Completion

- [x] Inputs enumerated and page counts checked.
- [x] SVG exports completed.
- [x] Output verification completed.
