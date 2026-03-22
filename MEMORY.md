# Project Memory

Corrections and learned facts that persist across sessions.
When a mistake is corrected, append a `[LEARN:category]` entry below.

---

<!-- Append new entries below. Most recent at bottom. -->

## Workflow Patterns

[LEARN:workflow] Requirements specification phase catches ambiguity before planning → reduces rework 30-50%. Use spec-then-plan for complex/ambiguous tasks (>1 hour or >3 files).

[LEARN:workflow] Spec-then-plan protocol: AskUserQuestion (3-5 questions) → create `quality_reports/specs/YYYY-MM-DD_description.md` with MUST/SHOULD/MAY requirements → declare clarity status (CLEAR/ASSUMED/BLOCKED) → get approval → then draft plan.

[LEARN:workflow] Context survival before compression: (1) Update MEMORY.md with [LEARN] entries, (2) Ensure session log current (last 10 min), (3) Active plan saved to disk, (4) Open questions documented. The pre-compact hook displays checklist.

[LEARN:workflow] Plans, specs, and session logs must live on disk (not just in conversation) to survive compression and session boundaries. Quality reports only at merge time.

## Documentation Standards

[LEARN:documentation] When adding new features, update BOTH README and guide immediately to prevent documentation drift. Stale docs break user trust.

[LEARN:documentation] Always document new templates in README's "What's Included" section with purpose description. Template inventory must be complete and accurate.

[LEARN:documentation] Guide must be generic (framework-oriented) not prescriptive. Provide templates with examples for multiple workflows (LaTeX, R, Python, Jupyter), let users customize. No "thou shalt" rules.

[LEARN:documentation] Date fields in frontmatter and README must reflect latest significant changes. Users check dates to assess currency.

## Design Philosophy

[LEARN:design] Framework-oriented > Prescriptive rules. Constitutional governance works as a TEMPLATE with examples users customize to their domain. Same for requirements specs.

[LEARN:design] Quality standard for guide additions: useful + pedagogically strong + drives usage + leaves great impression + improves upon starting fresh + no redundancy + not slow. All 7 criteria must hold.

[LEARN:design] Generic means working for any academic workflow: pure LaTeX (no Quarto), pure R (no LaTeX), Python/Jupyter, any domain (not just econometrics). Test recommendations across use cases.

## File Organization

[LEARN:files] Specifications go in `quality_reports/specs/YYYY-MM-DD_description.md`, not scattered in root or other directories. Maintains structure.

[LEARN:files] Templates belong in `templates/` directory with descriptive names. Currently have: session-log.md, quality-report.md, exploration-readme.md, archive-readme.md, requirements-spec.md, constitutional-governance.md.

## Constitutional Governance

[LEARN:governance] Constitutional articles distinguish immutable principles (non-negotiable for quality/reproducibility) from flexible user preferences. Keep to 3-7 articles max.

[LEARN:governance] Example articles: Primary Artifact (which file is authoritative), Plan-First Threshold (when to plan), Quality Gate (minimum score), Verification Standard (what must pass), File Organization (where files live).

[LEARN:governance] Amendment process: Ask user if deviating from article is "amending Article X (permanent)" or "overriding for this task (one-time exception)". Preserves institutional memory.

## Skill Creation

[LEARN:skills] Effective skill descriptions use trigger phrases users actually say: "check citations", "format results", "validate protocol" → Claude knows when to load skill.

[LEARN:skills] Skills need 3 sections minimum: Instructions (step-by-step), Examples (concrete scenarios), Troubleshooting (common errors) → users can debug independently.

[LEARN:skills] Domain-specific examples beat generic ones: citation checker (psychology), protocol validator (biology), regression formatter (economics) → shows adaptability.

## Memory System

[LEARN:memory] Two-tier memory solves template vs working project tension: MEMORY.md (generic patterns, committed), personal-memory.md (machine-specific, gitignored) → cross-machine sync + local privacy.

[LEARN:memory] Post-merge hooks prompt reflection, don't auto-append → user maintains control while building habit.

## Meta-Governance

[LEARN:meta] Repository dual nature requires explicit governance: what's generic (commit) vs specific (gitignore) → prevents template pollution.

[LEARN:meta] Dogfooding principles must be enforced: plan-first, spec-then-plan, quality gates, session logs → we follow our own guide.

[LEARN:meta] Template development work (building infrastructure, docs) doesn't create session logs in quality_reports/ → those are for user work (slides, analysis), not meta-work. Keeps template clean for users who fork.

## GGPPA Project Context

[LEARN:ggppa] Scope: Part I fuel charge only (not Part II OBPS); four backstop provinces ON, MB, SK, AB; years 2019–2025. Do NOT include QC or BC (they have their own systems).

[LEARN:ggppa] Analysis language: Python (not R); main model is `Quantitative/Analysis/v4/compute_ggppa_progressivity_v4.py`. Quantitative/ is a separate git repo — do NOT commit it from the parent repo.

[LEARN:ggppa] Key data limitation: SHS expenditure observed only in 2019, 2021, 2023 (Statistics Canada survey years); all other years are interpolated linearly. 2024–2025 extrapolated; 2025 uses zero carbon price (policy wind-down convention).

[LEARN:ggppa] Variable convention: subscripts p = province, q = quintile, t = year. ETR = (gross fuel charge − direct CCR rebate + indirect wedge burden) / total household expenditure. Kakwani index = concentration curve of tax minus Lorenz curve.

[LEARN:ggppa] Indirect effects modeled via calibrated wedge κ_pt (proportion of non-fuel expenditure subject to embedded carbon costs), anchored to Finance Canada distributional estimates. This is partial equilibrium; no CGE.

[LEARN:ggppa] CCR (Canada Carbon Rebate, formerly CAI) delivered as flat quarterly lump sum by province and family type via CRA. Rural supplement = 10% additional. Rebate adequacy = net burden (gross charge minus CCR) as share of household expenditure by quintile.

[LEARN:ggppa] Carbon price schedule (backstop): $20/tonne 2019, +$10/year to $50 in 2022, then +$15/year to $170 in 2030. Fuel conversion factors from Environment & Climate Change Canada (e.g., gasoline: 2.289 kg CO₂/litre).

[LEARN:ggppa] Key data tables: SHS = 11-10-0223-01; CPI = 18-10-0001-01; household counts = 36-10-0101-01. Always cite StatCan table numbers alongside data use.

## Pollution Reduction Analysis

[LEARN:ggppa-pollution] Pollution Reduction analysis uses continuous-treatment DiD on ECCC province-by-sector GHG inventory (1990-2023). Treatment = annual average federal gasoline charge (cents/litre). Preferred spec: ln(E_it) = α_i + γ_t + β·FC_it + δ_i·t + ε_it with province FE, year FE, province-specific linear trends, clustered SEs.

[LEARN:ggppa-pollution] Key result: β = -0.0093 (SE = 0.0046, p = 0.046) for transport_total with province trends. At 2023 backstop rate (13.495 cpl), implied reduction ≈ -11.8% (95% CI: -22.0% to -0.2%). Without province trends, β = -0.0015 (p = 0.794) — not significant.

[LEARN:ggppa-pollution] Identification: Early treated = ON/MB/SK (April 2019), AB (Jan 2020); NB treated with interruption; Atlantic late-treated (July 2023); QC/BC never-federal controls. Panel: 10 provinces × 19 years (2005-2023), N=190.

[LEARN:ggppa-pollution] Placebo: Residential buildings outcome β ≈ 0 (p = 0.958) with province trends — supports transport-specific channel, not broad decarbonization trends.

[LEARN:ggppa-pollution] Evidence is "suggestive rather than definitive": spec-sensitive, small province count for clustering, QC/BC have own pricing systems so comparison is incremental federal effect, not carbon pricing vs none.

[LEARN:ggppa-pollution] Files: code in `Pollution Reduction/code/ggppa_analysis.py`, report in `Pollution Reduction/report/ggppa_empirical_report.pdf`, Stata replication in `Pollution Reduction/ggppa_stata_replication/`. Data from ECCC official GHG inventory + CRA fuel charge rates + StatCan Table 23-10-0066-01.

## Beamer Slide Review Patterns

[LEARN:beamer] `[shrink=N]` on every frame signals systemic content overflow — use spacing-first fixes (remove \medskip, use \smallskip, tighten columns) before reaching for shrink. Reserve shrink for a last resort.

[LEARN:beamer] Use `definitionbox` ONLY for formal definitions (ETR, Kakwani, etc.), not for regression tables or data tables — those belong in plain `block` or bold-text tables.

[LEARN:beamer] Box saturation: if >50% of slides have 2 colored boxes, demote some to plain italic/bold text. Reserve `keybox` for 3-4 most pivotal findings per deck.

[LEARN:beamer] When `alertblock` appears on only one slide in a deck, replace with `keybox` for environment consistency. `alertblock` is for truly exceptional warnings, not summary points.

[LEARN:ggppa] Net Kakwani ranges (all province-years, single-adult base CCR): gross = [-0.14, -0.03]; net = [+0.09, +0.70]. Ontario 2019 net = +0.10, Ontario 2020 net = +0.09 are the lowest; Manitoba 2021 = +0.697 is the highest.
