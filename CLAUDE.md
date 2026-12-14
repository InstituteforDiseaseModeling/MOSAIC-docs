# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with the MOSAIC documentation repository.

## Status: final edition

This site is the shelved record of **MOSAIC 2.0.0** (December 2026), the last release: cholera is no longer an actively developed MOSAIC disease system. The chapters describe that release in timeless present tense; the release history lives only in `06-model-versions.Rmd`, and the caveats of each design are stated where it is described. Edit only to correct an error, and check any correction against MOSAIC-pkg 2.0.0 (tag `v2.0.0`), `config_default` v8.0 and `priors_default` v19.0.

## REQUIRED READING BEFORE EDITING

**Before making any change to a `.Rmd` file, read [STYLE-GUIDE.md](./STYLE-GUIDE.md) in full.**

The style guide is binding. It locks down math notation (symbol assignments, sub/superscript order, `\text{}` vs `\mathrm{}` conventions, distribution notation, hat/bar/tilde meanings, units), voice (first-person plural, hedging, citation patterns), and structural conventions. Math fidelity is non-negotiable — do not improvise on notation. When in doubt, match the surrounding section verbatim and ask the maintainer before introducing a new symbol.

Key hard rules from the style guide:
- Do not invent math symbols for new parameters — propose and pause for approval.
- Do not re-derive an equation beyond what MOSAIC-pkg implements.
- Do not change an existing documented symbol.
- Use inline Markdown hyperlinks for citations, never `[@key]` BibTeX form. There is no bibliography file.
- Use `\varepsilon` (not `\epsilon`) for natural-immunity waning.
- Units in negative-exponent form (`\text{day}^{-1}`), never slash form.
- Cross-chapter links are `[text](#id)` with explicit heading IDs; never absolute URLs to the site.
- No version history in the chapters (it belongs in `06-model-versions.Rmd`).

## Chapters

`_bookdown.yml` fixes the order (`rmd_files`):

| File | Chapter | Page ID |
|---|---|---|
| `index.Rmd` | Welcome, contact, funding | (index) |
| `02-rationale.Rmd` | Rationale | `rationale` |
| `03-data.Rmd` | Data, including the data-vintage table | `data` |
| `04-model-description.Rmd` | Model description: canonical model spec and the table of model parameters | `model-description` |
| `05-model-calibration.Rmd` | Model calibration and forecasting | `model-calibration-1` |
| `06-model-versions.Rmd` | Model versions: the major versions and their designs, most recent first | `model-versions` |
| `07-code.Rmd` | Code | `code` |

Page URLs come from the heading IDs, not the file names. Keep every existing ID: other sites link to them (`model-calibration-1.html`, `#negative-binomial-density`, `#posterior-predictive-intervals` among others).

## Building

```bash
# Build HTML (bs4_book) and PDF into docs/
Rscript -e "bookdown::render_book('index.Rmd')"

# Preview locally
Rscript -e "bookdown::serve_book()"
```

The built site in `docs/` is committed; GitHub Pages serves `main:/docs` at https://docs.idmod.org/MOSAIC-docs/. Outputs are HTML (`bookdown::bs4_book`) and one PDF (`bookdown::pdf_book`, xelatex with `preamble.tex`). Google Analytics is included once, from `_analytics.html`, by `_output.yml`.

Tables are built with `knitr::kable()` and render as pandoc pipe tables in both outputs: math in cells needs `escape = FALSE`, and captions must not contain `_` or `$` (they break the PDF). A figure caption that holds a `\@ref()` goes in a text reference, `(ref:label-cap)`, with `fig.cap="(ref:label-cap)"` (STYLE-GUIDE §3.4); written straight into `fig.cap` it prints as raw text in the PDF.

## Figures and tables

- `figures/` and `tables/` hold only files a chapter uses. `.gitignore` ignores everything else in them, because about 40 MOSAIC-pkg functions write into `PATHS$DOCS_FIGURES` and `PATHS$DOCS_TABLES` (this repository's `figures/` and `tables/`). To add a figure, un-ignore it in `.gitignore`.
- `scripts/make_figures.R` rebuilds the figures from MOSAIC-pkg 2.0.0 and its shipped inputs (`Rscript scripts/make_figures.R [section ...]` from the repository root). Its header lists the figures it does not regenerate. It must never change MOSAIC-pkg's or MOSAIC-data's shipped inputs: it redirects every writer to a temporary folder and copies back only the figures the chapters use.
- `diagrams/v_2_0.drawio` is the model diagram (export the PNG with the draw.io desktop app).
- `archive/`, where present, is a local, git-ignored store of relic figures and files moved out of the repository when the docs were finalised (its `README.md` and `MANIFEST.tsv` describe every file). The build never reads it; do not move files from it back into the repository.

## Related repositories

- **MOSAIC-pkg**: the R package (functions, engine, calibration, default data objects). Read its source to check any equation or number.
- **MOSAIC-data**: processed inputs (`processed/`); `raw/` is read-only.
- Private repositories (open-meteo-pipeline, enso-data, ees-cholera-mapping, jhu_cholera_data, MOSAIC-OCV, MOSAIC-results, MOSAIC-Mozambique) may be named in prose but never linked. Do not mention or link MOSAIC-Kenya (identifiable line-list data) or MOSAIC-dashboard (internal).
