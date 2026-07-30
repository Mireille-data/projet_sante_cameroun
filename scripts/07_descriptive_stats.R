# ============================================================
# 07_descriptive_stats.R -- Etape 7 : Statistiques descriptives
# Resumer les donnees : moyenne, mediane, variance, distribution.
# Comprendre les tendances generales avant le dashboard.
# ============================================================

suppressPackageStartupMessages({
  library(tidyverse)
})

df <- read_rds("data/clean/sante_cameroun_transformed.rds")

dir.create("outputs/tables", showWarnings = FALSE, recursive = TRUE)

# --- Stats sur les variables numeriques ---------------------------------
num_stats <- function(x) {
  tibble(
    n         = sum(!is.na(x)),
    moyenne   = mean(x, na.rm = TRUE),
    mediane   = median(x, na.rm = TRUE),
    ecart_type = sd(x, na.rm = TRUE),
    variance  = var(x, na.rm = TRUE),
    min       = min(x, na.rm = TRUE),
    q1        = quantile(x, 0.25, na.rm = TRUE),
    q3        = quantile(x, 0.75, na.rm = TRUE),
    max       = max(x, na.rm = TRUE)
  )
}

stats_age  <- num_stats(df$patient_age)  %>% mutate(variable = "patient_age", .before = 1)
stats_cost <- num_stats(df$treatment_cost) %>% mutate(variable = "treatment_cost", .before = 1)
stats_num  <- bind_rows(stats_age, stats_cost)

write_csv(stats_num, "outputs/tables/07_stats_numeriques.csv")

# --- Stats numeriques par groupe (region, diagnostic) -------------------
stats_cost_par_region <- df %>%
  filter(region != "Non renseigné") %>%
  group_by(region) %>%
  summarise(
    n = n(),
    moyenne = mean(treatment_cost), mediane = median(treatment_cost),
    ecart_type = sd(treatment_cost), .groups = "drop"
  ) %>%
  arrange(desc(moyenne))
write_csv(stats_cost_par_region, "outputs/tables/07_stats_cout_par_region.csv")

stats_age_par_diag <- df %>%
  filter(diagnosis != "Non renseigné") %>%
  group_by(diagnosis) %>%
  summarise(
    n = n(),
    age_moyen = mean(patient_age), age_median = median(patient_age),
    age_sd = sd(patient_age), .groups = "drop"
  ) %>%
  arrange(desc(age_moyen))
write_csv(stats_age_par_diag, "outputs/tables/07_stats_age_par_diagnostic.csv")

# --- Distributions categorielles (frequences + proportions) -------------
freq_table <- function(data, var) {
  data %>%
    count({{ var }}, name = "n") %>%
    mutate(pct = n / sum(n)) %>%
    arrange(desc(n))
}

dist_region     <- freq_table(df, region)
dist_gender     <- freq_table(df, gender)
dist_diagnosis  <- freq_table(df, diagnosis)
dist_insurance  <- freq_table(df, insurance_status)
dist_stockout   <- freq_table(df, medication_available)
dist_type       <- freq_table(df, consultation_type)
dist_tranche    <- freq_table(df, tranche_age)

write_csv(dist_region,    "outputs/tables/07_distribution_region.csv")
write_csv(dist_gender,    "outputs/tables/07_distribution_gender.csv")
write_csv(dist_diagnosis, "outputs/tables/07_distribution_diagnosis.csv")
write_csv(dist_insurance, "outputs/tables/07_distribution_insurance.csv")
write_csv(dist_stockout,  "outputs/tables/07_distribution_stockout.csv")
write_csv(dist_type,      "outputs/tables/07_distribution_type.csv")
write_csv(dist_tranche,   "outputs/tables/07_distribution_tranche_age.csv")

# --- Rapport texte -------------------------------------------------------
con <- file("outputs/tables/07_descriptive_stats_report.txt", open = "wt", encoding = "UTF-8")
sink(con)
cat("============================================================\n")
cat("STATISTIQUES DESCRIPTIVES\n")
cat("============================================================\n\n")
cat("--- Variables numeriques ---\n"); print(stats_num); cat("\n")
cat("--- Cout moyen par region ---\n"); print(stats_cost_par_region); cat("\n")
cat("--- Age moyen par diagnostic ---\n"); print(stats_age_par_diag); cat("\n")
cat("--- Distribution : tranche d'age ---\n"); print(dist_tranche); cat("\n")
cat("--- Distribution : genre ---\n"); print(dist_gender); cat("\n")
sink(); close(con)

cat("=== STATISTIQUES DESCRIPTIVES ===\n")
cat("Age moyen :", round(stats_age$moyenne, 1), "| mediane :", stats_age$mediane,
    "| ecart-type :", round(stats_age$ecart_type, 1), "\n")
cat("Cout moyen :", round(stats_cost$moyenne, 2), "| mediane :", stats_cost$mediane,
    "| ecart-type :", round(stats_cost$ecart_type, 2), "\n")
cat("Tables exportees -> outputs/tables/07_*.csv\n")
