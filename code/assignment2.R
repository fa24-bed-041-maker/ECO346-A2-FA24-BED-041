# ==============================================================================
# ECO346: Data Visualization Techniques for Economists - Assignment 2
# Registration No: FA24-BED-041 | Focus Country: Colombia (COL)
# ==============================================================================

# 1. Load Required Libraries (Install if missing)
packages <- c("tidyverse", "ggrepel", "patchwork", "mFilter", "scales", "svglite")
installed <- packages %in% rownames(installed.packages())
if (any(!installed)) install.packages(packages[!installed])

library(tidyverse)
library(ggrepel)
library(patchwork)
library(mFilter)
library(scales)

# Create figures directory if it doesn't exist
if (!dir.exists("figures")) dir.create("figures")

# Define your 6 countries (Focus country first)
my_iso3 <- c("COL", "FRA", "LAO", "LCA", "ISR", "PAK")
focus_iso3 <- "COL"

# 2. Load Data Directly from Course Repository
wdi_url <- "https://raw.githubusercontent.com/rafi-amiruddin/DVTE/main/data/wdi_multi.csv"
countries_url <- "https://raw.githubusercontent.com/rafi-amiruddin/DVTE/main/data/countries.csv"
mpd_url <- "https://raw.githubusercontent.com/rafi-amiruddin/DVTE/main/data/mpd2023.csv"

wdi_raw <- read_csv(wdi_url, show_col_types = FALSE)
countries_df <- read_csv(countries_url, show_col_types = FALSE)
mpd_raw <- read_csv(mpd_url, show_col_types = FALSE)

# ==============================================================================
# DATA PREPARATION (COMMON DEFINITIONS)
# ==============================================================================

# Cross-section for Q1-Q2: Latest value between 2019 and 2024 on 8 indicators
indicators <- c("gdppc_ppp", "life_exp", "u5mr", "ter_gross", 
                "internet", "lfp_female", "fertility", "urban")

wdi_clean <- wdi_raw %>%
  filter(year >= 2019 & year <= 2024) %>%
  arrange(iso3, desc(year)) %>%
  group_by(iso3) %>%
  summarise(across(all_of(indicators), ~ first(na.omit(.x))), .groups = "drop") %>%
  drop_na()

cat("Check Cross-section Count (Must be 137):", nrow(wdi_clean), "\n")

# Add country names if available
if ("iso3" %in% names(countries_df)) {
  name_col <- intersect(c("country", "name", "country_name", "table_name"), names(countries_df))[1]
  if (!is.na(name_col)) {
    wdi_clean <- wdi_clean %>%
      left_join(countries_df %>% select(iso3, country_name = all_of(name_col)), by = "iso3")
  }
}
if (!"country_name" %in% names(wdi_clean)) wdi_clean$country_name <- wdi_clean$iso3

# Panel for Q3-Q4: 1950-2022, complete 73 years, drop RUS, SUN, CSK, YUG
mpd_clean <- mpd_raw %>%
  filter(year >= 1950 & year <= 2022) %>%
  filter(!countrycode %in% c("RUS", "SUN", "CSK", "YUG")) %>%
  filter(!is.na(gdppc)) %>%
  group_by(countrycode) %>%
  filter(n() == 73) %>%
  ungroup()

cat("Check Panel Countries Count (Must be 141):", n_distinct(mpd_clean$countrycode), "\n\n")

# ==============================================================================
# QUESTION 1: RANKING THE WORLD THREE WAYS
# ==============================================================================

clamp01 <- function(x) pmin(pmax(x, 0), 1)

q1_df <- wdi_clean %>%
  mutate(
    s_gdp  = clamp01((log(gdppc_ppp) - log(100)) / (log(75000) - log(100))),
    s_life = clamp01((life_exp - 20) / (85 - 20)),
    s_u5mr = clamp01((200 - u5mr) / (200 - 0)),
    s_ter  = clamp01((ter_gross - 0) / (100 - 0)),
    s_net  = clamp01((internet - 0) / (100 - 0)),
    s_lfp  = clamp01((lfp_female - 0) / (100 - 0)),
    
    # Indices
    I1 = (s_gdp + s_life + s_u5mr + s_ter + s_net) / 5,
    I2 = (s_gdp * s_life * s_u5mr * s_ter * s_net)^(1/5),
    I3 = (s_gdp + s_life + s_u5mr + s_ter + s_net + s_lfp) / 6,
    
    # Ranks (1 = highest)
    Rank_I1 = min_rank(desc(I1)),
    Rank_I2 = min_rank(desc(I2)),
    Rank_I3 = min_rank(desc(I3))
  )

cat("--- Q1 RESULTS (FA24-BED-041) ---\n")
print(q1_df %>% filter(iso3 %in% my_iso3) %>% 
        select(iso3, country_name, Rank_I1, Rank_I2, Rank_I3))

# Figure 1: Slopegraph of Ranks
fig1_data <- q1_df %>%
  filter(iso3 %in% my_iso3) %>%
  select(iso3, country_name, Rank_I1, Rank_I2, Rank_I3) %>%
  pivot_longer(cols = starts_with("Rank_"), names_to = "Index", values_to = "Rank") %>%
  mutate(
    Index = factor(Index, levels = c("Rank_I1", "Rank_I2", "Rank_I3"),
                   labels = c("I1 (Arithmetic, 5)", "I2 (Geometric, 5)", "I3 (Arithmetic, 6)")),
    is_focus = ifelse(iso3 == focus_iso3, "Focus (Colombia)", "Comparison")
  )

fig1 <- ggplot(fig1_data, aes(x = Index, y = Rank, group = iso3, color = is_focus)) +
  geom_line(aes(linewidth = is_focus)) +
  geom_point(size = 3) +
  geom_text_repel(
    data = fig1_data %>% filter(Index == "I1 (Arithmetic, 5)"),
    aes(label = paste0(iso3, " (#", Rank, ")")),
    nudge_x = -0.15, direction = "y", hjust = 1, size = 3.5, show.legend = FALSE
  ) +
  geom_text_repel(
    data = fig1_data %>% filter(Index == "I3 (Arithmetic, 6)"),
    aes(label = paste0(iso3, " (#", Rank, ")")),
    nudge_x = 0.15, direction = "y", hjust = 0, size = 3.5, show.legend = FALSE
  ) +
  scale_y_reverse(limits = c(137, 1), breaks = c(1, 25, 50, 75, 100, 125, 137)) +
  scale_color_manual(values = c("Focus (Colombia)" = "#D55E00", "Comparison" = "#4A6FE3")) +
  scale_linewidth_manual(values = c("Focus (Colombia)" = 1.4, "Comparison" = 0.8)) +
  labs(
    title = "World Ranks Across Composite Indices (1 = Highest of 137 Countries)",
    subtitle = "Comparing formula change (I1 to I2) vs. indicator addition (I1 to I3)",
    x = NULL, y = "World Rank (Inverted)", color = NULL, linewidth = NULL
  ) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "top", panel.grid.minor = element_blank())

ggsave("figures/fig1.svg", fig1, width = 8.5, height = 5.5)

# ==============================================================================
# QUESTION 2: CORRELATIONS AND COUNTRY PROFILES
# ==============================================================================

corr_data <- wdi_clean %>%
  mutate(log_gdppc = log(gdppc_ppp)) %>%
  select(log_gdppc, life_exp, u5mr, ter_gross, internet, lfp_female, fertility, urban)

cor_mat <- cor(corr_data, method = "spearman")

cat("\n--- Q2 MEAN ABSOLUTE CORRELATION PER INDICATOR ---\n")
mean_abs_cor <- apply(abs(cor_mat), 2, function(x) (sum(x) - 1) / (length(x) - 1))
print(sort(round(mean_abs_cor, 3)))

# Hierarchical clustering to reorder rows and columns
hc <- hclust(as.dist(1 - cor_mat))
ordered_vars <- colnames(cor_mat)[hc$order]
cor_mat_ordered <- cor_mat[ordered_vars, ordered_vars]

cor_long <- as.data.frame(as.table(cor_mat_ordered)) %>%
  rename(Var1 = Var1, Var2 = Var2, Correlation = Freq)

# Figure 2a: Heatmap
fig2a <- ggplot(cor_long, aes(x = Var1, y = Var2, fill = Correlation)) +
  geom_tile(color = "white") +
  geom_text(aes(label = sprintf("%.2f", Correlation)), size = 3.2) +
  scale_fill_gradient2(low = "#B2182B", mid = "white", high = "#2166AC", 
                       midpoint = 0, limits = c(-1, 1)) +
  labs(
    title = "Spearman Rank Correlations Across 137 Countries",
    subtitle = "Clustered order; GDP per capita in logs",
    x = NULL, y = NULL, fill = "Spearman r"
  ) +
  theme_minimal(base_size = 11) +
  theme(axis.text.x = element_text(angle = 45, hjust = 1),
        panel.grid = element_blank())

ggsave("figures/fig2a.svg", fig2a, width = 7.5, height = 6)

# Figure 2b: Small Multiples of Goalpost Scores
fig2b_data <- q1_df %>%
  filter(iso3 %in% my_iso3) %>%
  select(iso3, s_gdp, s_life, s_u5mr, s_ter, s_net, s_lfp) %>%
  pivot_longer(cols = starts_with("s_"), names_to = "Indicator", values_to = "Score") %>%
  mutate(
    Indicator = factor(Indicator, 
                       levels = c("s_gdp", "s_life", "s_u5mr", "s_ter", "s_net", "s_lfp"),
                       labels = c("Log GDP", "Life Exp", "U5MR (Rev)", "Tertiary", "Internet", "Female LFP")),
    iso3 = factor(iso3, levels = my_iso3)
  )

fig2b <- ggplot(fig2b_data, aes(x = Indicator, y = Score, fill = iso3 == focus_iso3)) +
  geom_col(width = 0.65, show.legend = FALSE) +
  facet_wrap(~ iso3, ncol = 3) +
  scale_y_continuous(limits = c(0, 1), breaks = c(0, 0.5, 1)) +
  scale_fill_manual(values = c("TRUE" = "#D55E00", "FALSE" = "#4A6FE3")) +
  labs(
    title = "Goalpost Score Profiles Across Six Indicators (0–1 Scale)",
    subtitle = "Colombia (Focus) highlighted in orange; Pakistan included as benchmark",
    x = NULL, y = "Normalized Score"
  ) +
  theme_minimal(base_size = 11) +
  theme(axis.text.x = element_text(angle = 45, hjust = 1),
        panel.grid.minor = element_blank())

ggsave("figures/fig2b.svg", fig2b, width = 9, height = 5.5)

# ==============================================================================
# QUESTION 3: ONE COUNTRY, FOUR VIEWS (COLOMBIA, 1950-2022)
# ==============================================================================

col_df <- mpd_clean %>%
  filter(countrycode == focus_iso3) %>%
  arrange(year)

# Growth rate 1950-2022
y_1950 <- col_df$gdppc[col_df$year == 1950]
y_2022 <- col_df$gdppc[col_df$year == 2022]
avg_growth <- 100 * (log(y_2022) - log(y_1950)) / 72

# Base year choice: 1990 (major economic liberalization / Apertura Economica in Colombia)
base_yr <- 1990
y_base <- col_df$gdppc[col_df$year == base_yr]

# Centered 5-year moving average & HP filter (lambda = 100) on log(gdppc)
col_df <- col_df %>%
  mutate(
    log_gdppc = log(gdppc),
    index_base = (gdppc / y_base) * 100,
    ma5 = as.numeric(stats::filter(log_gdppc, rep(1/5, 5), sides = 2)),
    hp_trend = as.numeric(hpfilter(log_gdppc, freq = 100, type = "lambda")$trend)
  )

cat("\n--- Q3 RESULTS (COLOMBIA) ---\n")
cat("Base Year:", base_yr, "\n")
cat("Average Annual Growth Rate (1950-2022):", sprintf("%.2f%%", avg_growth), "\n")

p3a <- ggplot(col_df, aes(x = year, y = gdppc)) +
  geom_line(color = "#1B9E77", linewidth = 1) +
  scale_y_continuous(labels = comma) +
  labs(title = "(a) Linear Scale", x = NULL, y = "GDP per capita") +
  theme_minimal(base_size = 10)

p3b <- ggplot(col_df, aes(x = year, y = gdppc)) +
  geom_line(color = "#D95F02", linewidth = 1) +
  scale_y_log10(labels = comma) +
  labs(title = "(b) Log Scale", x = NULL, y = "GDP per capita (log)") +
  theme_minimal(base_size = 10)

p3c <- ggplot(col_df, aes(x = year, y = index_base)) +
  geom_hline(yintercept = 100, linetype = "dashed", color = "grey50") +
  geom_line(color = "#7570B3", linewidth = 1) +
  labs(title = paste0("(c) Index (", base_yr, " = 100)"), x = NULL, y = "Index") +
  theme_minimal(base_size = 10)

p3d <- ggplot(col_df, aes(x = year)) +
  geom_line(aes(y = log_gdppc, color = "Log GDPpc"), linewidth = 0.7, alpha = 0.6) +
  geom_line(aes(y = ma5, color = "5-Yr Centered MA"), linewidth = 1) +
  geom_line(aes(y = hp_trend, color = "HP Trend (lambda=100)"), linewidth = 1, linetype = "dashed") +
  scale_color_manual(values = c("Log GDPpc" = "grey40", "5-Yr Centered MA" = "#E7298A", "HP Trend (lambda=100)" = "#000000")) +
  labs(title = "(d) Trend & Cycle (Log GDPpc)", x = NULL, y = "Log GDP per capita", color = NULL) +
  theme_minimal(base_size = 10) +
  theme(legend.position = "bottom")

fig3 <- (p3a | p3b) / (p3c | p3d) +
  plot_annotation(title = "Colombia (COL): Four Views of GDP per Capita (1950–2022)")

ggsave("figures/fig3.svg", fig3, width = 9.5, height = 7)

# ==============================================================================
# QUESTION 4: TRAJECTORIES, EVENT TIME, CONVERGENCE
# ==============================================================================

# Figure 4a: All 141 trajectories + 6 highlighted
my_mpd <- mpd_clean %>% filter(countrycode %in% my_iso3)
end_labels <- my_mpd %>% filter(year == 2022)

fig4a <- ggplot() +
  geom_line(data = mpd_clean, aes(x = year, y = gdppc, group = countrycode),
            color = "grey82", linewidth = 0.35, alpha = 0.7) +
  geom_line(data = my_mpd, aes(x = year, y = gdppc, color = countrycode), linewidth = 1.1) +
  geom_text_repel(data = end_labels, aes(x = year, y = gdppc, label = countrycode, color = countrycode),
                  nudge_x = 1.5, direction = "y", hjust = 0, size = 3.5, show.legend = FALSE) +
  scale_y_log10(labels = comma) +
  scale_x_continuous(limits = c(1950, 2027), breaks = seq(1950, 2020, 10)) +
  labs(
    title = "GDP per Capita Trajectories: Selected 6 vs. World (141 Countries)",
    subtitle = "Log scale, 1950–2022",
    x = "Year", y = "GDP per capita (log scale)", color = "Country"
  ) +
  theme_minimal(base_size = 11) +
  theme(legend.position = "none")

ggsave("figures/fig4a.svg", fig4a, width = 8.5, height = 5.5)

# Figure 4b: Event time (Doubling year relative to 1950)
doubling_df <- my_mpd %>%
  group_by(countrycode) %>%
  arrange(year) %>%
  mutate(
    gdppc_1950 = first(gdppc),
    is_doubled = gdppc >= 2 * gdppc_1950
  ) %>%
  filter(is_doubled) %>%
  summarise(doubling_year = min(year), .groups = "drop")

cat("\n--- Q4 DOUBLING YEARS ---\n")
print(doubling_df)

event_df <- my_mpd %>%
  left_join(doubling_df, by = "countrycode") %>%
  mutate(event_time = year - doubling_year) %>%
  group_by(countrycode) %>%
  mutate(
    gdppc_t0 = gdppc[event_time == 0],
    event_index = (gdppc / gdppc_t0) * 100
  ) %>%
  ungroup() %>%
  filter(event_time >= -10 & event_time <= 25)

fig4b <- ggplot(event_df, aes(x = event_time, y = event_index, color = countrycode)) +
  geom_vline(xintercept = 0, linetype = "dashed", color = "grey50") +
  geom_hline(yintercept = 100, linetype = "dotted", color = "grey50") +
  geom_line(linewidth = 1) +
  labs(
    title = "Event-Time Growth Around GDP per Capita Doubling Year (t = 0)",
    subtitle = "Index = 100 at each country's first year reaching 2x its 1950 level",
    x = "Years Relative to Doubling Year (t)", y = "GDP per capita Index (t=0 is 100)", color = "Country"
  ) +
  theme_minimal(base_size = 11)

ggsave("figures/fig4b.svg", fig4b, width = 8.5, height = 5)

# Figure 4c: Sigma Convergence (SD of log GDPpc)
sd_world <- mpd_clean %>%
  group_by(year) %>%
  summarise(sd_log_gdp = sd(log(gdppc)), Group = "World (141 Countries)", .groups = "drop")

sd_six <- my_mpd %>%
  group_by(year) %>%
  summarise(sd_log_gdp = sd(log(gdppc)), Group = "My 6 Countries", .groups = "drop")

sd_combined <- bind_rows(sd_world, sd_six)

cat("\n--- Q4 SIGMA CONVERGENCE (MY 6 COUNTRIES) ---\n")
print(sd_six %>% filter(year %in% c(1950, 2022)) %>% mutate(sd_log_gdp = round(sd_log_gdp, 2)))

fig4c <- ggplot(sd_combined, aes(x = year, y = sd_log_gdp, color = Group)) +
  geom_line(linewidth = 1.1) +
  scale_color_manual(values = c("My 6 Countries" = "#D55E00", "World (141 Countries)" = "#2166AC")) +
  labs(
    title = "Sigma Convergence: Dispersion of Log GDP per Capita (1950–2022)",
    subtitle = "Standard deviation across your 6 countries vs. all 141 countries",
    x = "Year", y = "Standard Deviation of Log GDPpc", color = NULL
  ) +
  theme_minimal(base_size = 11) +
  theme(legend.position = "top")

ggsave("figures/fig4c.svg", fig4c, width = 8.5, height = 5)

cat("\nALL DONE! Check the 'figures/' folder for your 7 SVG files.\n")
