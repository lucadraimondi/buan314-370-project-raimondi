# Project rules

This is a BUAN 314-370 course project in exploratory data analysis. Luca Raimondi is the analyst and decision-maker. The assistant writes and runs code, explains each step in plain English, and does not make project decisions alone.

## Tools

- Language: R for all data work, analysis, models, and figures. Do not switch languages.
- Finished visualizations are saved by numbered scripts in `scripts/`; those files are used in the LaTeX report and slides. Quick trials go in `scratch/`.
- The interactive report is one hand-written HTML file in `docs/index.html`, with CSS and JavaScript inside it. Rebuild visualizations in the page; do not paste chart images into it. No page generators, notebook exports, or web-loaded libraries.
- The static report is LaTeX, compiled in Overleaf.
- Use paths relative to the project folder. Set a seed wherever anything is random.

## Data

- Never change, rename, or delete anything in `data/raw/`.
- Every data change happens in a numbered script in `scripts/`, never by hand or in a one-off command.
- Never drop rows or columns, fill missing values, join files, choose thresholds, or recode categories unless Luca has approved that specific step.
- Show row counts and before/after evidence for every consequential step.
- Photo-derived features describe the outcome and must never be used as predictors of the sunset score.
- Commercial sunset-forecast scores, including Sunsethue, are benchmark/context only. Never use them as the outcome or predictors.
- Distinguish weather known before sunset from reanalysis and evening averages that include post-sunset information. Do not hide that timing limitation.

## Documentation

- After any step that changes rows or columns, add a row to `documentation/wrangling_log.md`: step, change, reason, rows before, rows after, and script.
- Whenever a variable is created, renamed, or recoded, update `documentation/codebook.md`.
- After each prompt, add an entry to `documentation/prompt_log.md`: date, Luca's prompt as written, one-line summary of the work, and files changed.
- Take variable definitions from source documentation. If a definition is unavailable, write `UNDOCUMENTED`; do not guess.
- Keep provenance in `documentation/data_provenance.md`, including source, access date, license/permission, and reconstruction steps.

## Models

- Ordinary linear regression only. The numeric target uses linear regression; the yes/no target uses a linear probability model.
- Follow the course instructions: fit models on all rows of the processed data. Do not split the data or select variables automatically unless Professor Levkoff explicitly changes that instruction.
- Predictors must be justified from exploration and available before sunset for the predictive framing.
- Report fit plainly, including linear-probability predictions outside 0 to 1 and the limitation of judging a model on its own data.

## Results and writing

- Report every number with the count behind it and where it was saved.
- Do not interpret findings or write conclusions unless Luca asks.
- Luca owns the problem statements, interpretation, and postmortem. Critique structure and clarity; do not ghostwrite his personal assessment.
- Challenge weak assumptions and label uncertainty. Do not blindly agree.

## Git and safety

- Ask before installing software, deleting files, creating anything on GitHub, or sending anything externally.
- No passwords, keys, tokens, or personal information in any file.
- When a step is finished and checked, propose a commit message saying what changed and why. Commit and push only within Luca's approval. Never rewrite history.
- Keep files over 50 MB out of Git unless Luca explicitly approves a large-file plan.

## Decision rule

- Do not assume. Ask King before making project decisions, including figure selection, titles/interpretation, variables, thresholds, controls, and design choices that change meaning. Label unapproved choices provisional in logs.
