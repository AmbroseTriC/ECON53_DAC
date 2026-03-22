# AGENTS.md -- GGPPA Distributional & Environmental Analysis

**Project:** GGPPA Distributional & Environmental Analysis
**Institution:** University College London (UCL)
**Branch:** main

---

## Codex Compatibility

- For Codex, treat `CLAUDE.md` as the primary project guidance document.
- This `AGENTS.md` file exists as a Codex-compatible shim and should preserve the same project intent.
- Keep the Claude workspace authoritative under `.claude/`; Codex compatibility assets live beside it under `.codex/` and `.agents/`.
- If guidance here and `CLAUDE.md` diverge, follow `CLAUDE.md` and keep this file aligned with it.

---

## Core Principles

- **Plan first** -- enter plan mode before non-trivial tasks; save plans to `quality_reports/plans/`
- **Verify after** -- compile/render and confirm output at the end of every task
- **Single source of truth** -- Beamer `.tex` is authoritative; Quarto `.qmd` derives from it
- **Quality gates** -- nothing ships below 80/100
- **[LEARN] tags** -- when corrected, save `[LEARN:category] wrong → right` to MEMORY.md
- **Python-first** -- quantitative analysis uses Python (not R); `/review-r` not primary

---

## Folder Structure

```
econ_claude/
├── AGENTS.md                    # This file
├── .Codex/                     # Rules, skills, agents, hooks
├── Bibliography_base.bib        # Centralized bibliography
├── Figures/                     # Figures and images for slides
├── Preambles/header.tex         # LaTeX headers
├── Slides/                      # Beamer .tex files (not yet started)
├── Quarto/                      # RevealJS .qmd files + theme (not yet started)
├── docs/                        # GitHub Pages (auto-generated)
├── scripts/                     # Utility scripts
├── quality_reports/             # Plans, session logs, merge reports
├── explorations/                # Research sandbox (see rules)
├── templates/                   # Session log, quality report templates
├── master_supporting_docs/      # Papers and existing slides
└── Quantitative/                # Python analysis (separate git repo, do NOT commit from here)
    └── Analysis/v4/             # Current model: compute_ggppa_progressivity_v4.py
```

---

## Commands

```bash
# LaTeX (3-pass, XeLaTeX only)
cd Slides && TEXINPUTS=../Preambles:$TEXINPUTS xelatex -interaction=nonstopmode file.tex
BIBINPUTS=..:$BIBINPUTS bibtex file
TEXINPUTS=../Preambles:$TEXINPUTS xelatex -interaction=nonstopmode file.tex
TEXINPUTS=../Preambles:$TEXINPUTS xelatex -interaction=nonstopmode file.tex

# Python analysis (run from Quantitative/Analysis/v4/)
cd Quantitative/Analysis/v4 && python compute_ggppa_progressivity_v4.py

# Compile existing incidence report
cd Quantitative/Analysis/Report && pdflatex ggppa_progressivity_report.tex

# Deploy Quarto to GitHub Pages
./scripts/sync_to_docs.sh LectureN

# Quality score
python scripts/quality_score.py Quarto/file.qmd
```

---

## Quality Thresholds

| Score | Gate | Meaning |
|-------|------|---------|
| 80 | Commit | Good enough to save |
| 90 | PR | Ready for deployment |
| 95 | Excellence | Aspirational |

---

## Skills Quick Reference

| Command | What It Does |
|---------|-------------|
| `/compile-latex [file]` | 3-pass XeLaTeX + bibtex |
| `/deploy [LectureN]` | Render Quarto + sync to docs/ |
| `/extract-tikz [LectureN]` | TikZ → PDF → SVG |
| `/proofread [file]` | Grammar/typo/overflow review |
| `/visual-audit [file]` | Slide layout audit |
| `/pedagogy-review [file]` | Narrative, notation, pacing review |
| `/review-r [file]` | R code quality review (supplementary use) |
| `/qa-quarto [LectureN]` | Adversarial Quarto vs Beamer QA |
| `/slide-excellence [file]` | Combined multi-agent review |
| `/translate-to-quarto [file]` | Beamer → Quarto translation |
| `/validate-bib` | Cross-reference citations |
| `/devils-advocate` | Challenge slide design |
| `/create-lecture` | Full lecture creation |
| `/commit [msg]` | Stage, commit, PR, merge |
| `/lit-review [topic]` | Literature search + synthesis |
| `/research-ideation [topic]` | Research questions + strategies |
| `/interview-me [topic]` | Interactive research interview |
| `/review-paper [file]` | Manuscript review |
| `/data-analysis [dataset]` | End-to-end analysis workflow |
| `/learn [skill-name]` | Extract discovery into persistent skill |
| `/context-status` | Show session health + context usage |
| `/deep-audit` | Repository-wide consistency audit |

---

## Beamer Custom Environments

*To be filled when first slides are created.*

| Environment       | Effect        | Use Case       |
|-------------------|---------------|----------------|
| `keybox`          | TBD           | Key policy findings |
| `definitionbox`   | TBD           | Formal definitions (ETR, Kakwani, etc.) |

---

## Quarto CSS Classes

*To be filled when Quarto slides are created.*

| Class              | Effect        | Use Case       |
|--------------------|---------------|----------------|
| `.smaller`         | TBD           | Dense content / equation slides |
| `.highlight`       | TBD           | Policy punchlines |

---

## Current Project State

| Output | File | Status | Key Content |
|--------|------|--------|-------------|
| Incidence report | `Quantitative/Analysis/Report/ggppa_progressivity_report.tex` | Complete | ETR, Kakwani, CCR adequacy, 2019–2025 |
| Python model v4 | `Quantitative/Analysis/v4/compute_ggppa_progressivity_v4.py` | Complete | Household incidence, ON/MB/SK/AB |
| Pollution reduction | `Pollution Reduction/` | Complete | DiD transport emissions, β=-0.0093, Stata replication |
| ECON0053 Overview | `Slides/ECON0053_GGPPA_Overview.tex` | Complete | 8-slide comprehensive deck |
| Speech | `Slides/ECON0053_GGPPA_Speech.tex` | Complete | 10-minute presentation script |
| Lecture 1 | `Slides/Lecture1_GGPPA_Incidence.tex` | Complete | Detailed incidence analysis (24 slides) |
| Quarto | `Quarto/` | Not started | -- |
