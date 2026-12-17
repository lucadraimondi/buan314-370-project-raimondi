# Interactive report plan

| Figure | Sub-question | HTML version | Reader action | What changes | Data needed |
|---|---|---|---|---|---|
| 1. Score distribution | Q1-Q2 | Interactive histogram | Move beautiful cutoff from 40 to 85 | Highlighted bars, count and share at or above cutoff | 953 day scores |
| 2. Score by season | Q4 | Interactive box/strip plot | Toggle seasons and hover days | Visible seasons, median and share at least 70 | Date, season, day score |
| 3. Winning frame | Q3 | Static bars | None | None | Four frame-win shares |
| 4. Low cloud and score | Q7, Q10 | Interactive scatter | Toggle seasons, hover points, zoom | Visible points and season summary | Date, season, low cloud, day score |
| 5. Temperature within season | Q11 | Interactive small multiples | Select season and low-cloud group | Panels, median score, share at least 70 | Season, temperature, low cloud, day score |
| 6. Correlation heat map | Q14 | Interactive correlation chart | Hover drivers and toggle overall/within-season | Visible correlation series and ranked values | 12 overall and within-season correlations |
| 7. Score bands by season | Q12 | Static stacked bars | None | None | Season-by-band shares and counts |

## Explorer

Controls:

1. Season selector: All, Winter, Spring, Summer, Fall. Starting value: All.
2. Beautiful cutoff slider: 40 to 85. Starting value: 70.
3. Maximum low-cloud slider: 0 to 100 percent. Starting value: 100.

The explorer shows a low-cloud versus day-score scatter plot. Changing controls updates the visible days, number of days, median score, count and share at or above the cutoff, and a small table by season. It uses the 953 processed daily rows, below the 5,000-point limit.

Interaction is justified because the decision-maker needs to see how the definition of beautiful and the low-cloud condition change the number of evenings worth promoting. Static figures remain static where interaction would not change the comparison.
