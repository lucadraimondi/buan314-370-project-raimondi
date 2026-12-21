# Interactive figure plan

All six report figures are rebuilt in HTML with the page's own CSS/JavaScript and SVG, using the same palette as `documentation/figure_palette.json`. No figure is pasted in as an image.

| Figure | HTML version | Interaction |
|---|---|---|
| 1. Score distribution | Histogram with score-band colors | Explorer controls below |
| 2. Score by season | Jittered strip plot | Hover an evening for date, score, season, and band |
| 3. Low cloud by season | Four scatter panels | Hover details; season toggles because points overlap |
| 4. Temperature by season | Four scatter panels colored by low-cloud group | Low-cloud group toggles because groups overlap |
| 5. Correlation heat map | Lower-triangle heat map | Hover a cell for variable pair, r, and n |
| 6. Score bands by season | Horizontal 100% stacked bars | Hover a segment for season, band, count, and share |

## Explorer

Figure 1 becomes the explorer with two controls:

- Beautiful cutoff slider, 60 to 90, starting at Luca's cutoff of 70.
- Season selector, starting at All seasons.

Changing either control updates the histogram and a summary showing evenings at or above the cutoff as a count and percentage. The embedded data are the 953 daily rows used by R, exported to JSON so HTML numbers match the R output.
