# ECO346-A2-FA24-BED-041
# ECO346: Data Visualization Techniques for Economists — Assignment 2

* **Registration Number:** FA24-BED-041
* **Section:** A
* **Focus Country:** Colombia (COL)
* **Comparison Countries:** France (FRA), Israel (ISR), Lao PDR (LAO), St. Lucia (LCA), Pakistan (PAK)

---

## Question 1: Ranking the World Three Ways

* **Colombia World Ranks (out of 137 countries):**
  * **I1 (Arithmetic Mean, 5 indicators):** 68
  * **I2 (Geometric Mean, 5 indicators):** 66
  * **I3 (Arithmetic Mean, 6 indicators):** 68

**Written Answer:**
For my set of six countries, expanding the indicator list from I1 to I3 (by incorporating female labor force participation) produced much larger rank shifts than altering the mathematical formula from I1 to I2. Colombia's position barely budged—staying at 68 under both I1 and I3, and nudging up to 66 under I2—whereas adding female participation triggered sharp rank changes for St. Lucia (100 to 90), Lao PDR (113 to 104), and Pakistan (116 to 128). Because the original five development indicators move closely together, penalizing uneven performance via a geometric mean changes rankings only modestly; however, female labor force participation is largely unrelated to those dimensions, so including it reshuffles the table. A reader examining any single league table should avoid treating rank positions as definitive measures of national success, since small design choices substantially alter outcomes.

---

## Question 2: How the Indicators Move Together, and Where Your Countries Break the Pattern

* **Least Correlated Indicator:** `lfp_female` (Women's labor force participation, mean absolute Spearman correlation = 0.044)

**Written Answer:**
Women's labor force participation (`lfp_female`) exhibits the weakest relationship with the remaining variables, recording a mean absolute Spearman correlation of just 0.044. Adding an almost orthogonal indicator to a composite index weakens its internal coherence and creates rank instability, because nations at comparable economic stages can differ widely in female employment due to social norms and labor market structures. Within my sample, Lao PDR clearly breaks the broader heatmap pattern: although it scores poorly on log GDP per capita, internet access, and tertiary education, it posts a remarkably high score on female labor participation. I selected small multiples because they make evaluating each country's internal profile across indicators immediate and uncluttered, though comparing exact values across different countries requires slightly more eye movement than overlapping parallel coordinates.

---

## Question 3: One Country, Four Views (Colombia, 1950–2022)

* **Chosen Base Year:** 1990
* **Average Annual Growth Rate (1950–2022):** 2.00%

**Written Answer:**
Panel (b), plotted on a logarithmic axis, represents Colombia's long-run growth more faithfully than panel (a). On a linear scale, steady proportional growth looks deceptively sluggish in earlier decades and overly steep later on because of compounding, whereas a log scale translates a constant growth rate into a straight line. I anchored the index at 1990 because that year marks Colombia's landmark economic opening (*Apertura Económica*), making it easy to contrast post-liberalization performance against earlier decades; picking a much earlier base year like 1950 would visually flatten early business cycles and make later index numbers look artificially huge. During 2018–2022, the centered 5-year moving average terminates in 2020 since future years are unavailable, while the HP trend continues to 2022 but bends downward due to end-point sensitivity around the 2020 pandemic downturn.

---

## Question 4: Your Countries Among the World's Trajectories

* **Doubling Year of Focus Country (Colombia):** 1986
* **Standard Deviation of Log GDP per Capita (My 6 Countries):**
  * **1950:** 0.97
  * **2022:** 0.82

**Written Answer:**
Among my six countries, the standard deviation of log GDP per capita declined from 0.97 in 1950 to 0.82 in 2022, pointing to modest sigma convergence, whereas the full global sample of 141 economies diverged over most of the postwar period before leveling off. While Figure 4a tracks absolute income differences across calendar years, Figure 4b aligns economies in event time around their respective doubling years (t = 0), highlighting growth trajectories immediately before and after each nation doubled its 1950 income—illustrating how strongly Lao PDR surged after doubling in 1986 compared to steadier paths in Colombia (1986) and Pakistan (1983). Still, any convergence finding from this small group carries an important limitation: with only six contrasting countries ranging from France and Israel to Pakistan, rapid growth or stagnation in just one economy heavily influences the group's overall dispersion.
