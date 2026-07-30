# ============================================================
# 02_exploration.R -- Etape 2 : Exploration
# Comprendre les donnees avant d'agir : structure, valeurs manquantes,
# categories, doublons, valeurs aberrantes.
# ============================================================

suppressPackageStartupMessages({
  library(tidyverse)
  library(janitor)
})

raw <- read_rds("data/raw/raw_snapshot.rds")

con <- file("outputs/tables/02_exploration_report.txt", open = "wt", encoding = "UTF-8")
sink(con)

cat("============================================================\n")
cat("RAPPORT D'EXPLORATION -- Consultations sante, Cameroun\n")
cat("============================================================\n\n")

cat("--- Dimensions ---\n")
cat(nrow(raw), "lignes,", ncol(raw), "colonnes\n\n")

cat("--- Valeurs manquantes par colonne ---\n")
print(colSums(is.na(raw)))
cat("\n")

cat("--- % de valeurs manquantes ---\n")
print(round(colMeans(is.na(raw)) * 100, 1))
cat("\n")

cat("--- Doublons ---\n")
cat("Lignes strictement dupliquees (occurrences en trop) :", sum(duplicated(raw)), "\n")
cat("patient_id duplique (occurrences en trop) :", sum(duplicated(raw$patient_id)), "\n\n")

cat("--- Categories : region (avant nettoyage) ---\n")
print(raw %>% count(region, sort = TRUE))
cat("\n")

cat("--- Categories : gender (avant nettoyage) ---\n")
print(raw %>% count(gender, sort = TRUE))
cat("\n")

cat("--- Categories : diagnosis (avant nettoyage) ---\n")
print(raw %>% count(diagnosis, sort = TRUE))
cat("\n")

cat("--- Categories : medication_available ---\n")
print(raw %>% count(medication_available, sort = TRUE))
cat("\n")

cat("--- Categories : consultation_type ---\n")
print(raw %>% count(consultation_type, sort = TRUE))
cat("\n")

cat("--- Categories : insurance_status ---\n")
print(raw %>% count(insurance_status, sort = TRUE))
cat("\n")

cat("--- patient_age : distribution brute ---\n")
print(summary(raw$patient_age))
cat("Ages < 0  :", sum(raw$patient_age < 0, na.rm = TRUE), "\n")
cat("Ages > 100:", sum(raw$patient_age > 100, na.rm = TRUE), "\n\n")

cat("--- treatment_cost : distribution brute ---\n")
print(summary(raw$treatment_cost))
cat("Couts negatifs :", sum(raw$treatment_cost < 0, na.rm = TRUE), "\n\n")

cat("--- consultation_date : formats ---\n")
cat("Exemples :", paste(head(unique(raw$consultation_date), 8), collapse = ", "), "\n")
n_iso <- sum(str_detect(raw$consultation_date, "^\\d{4}-\\d{2}-\\d{2}$"))
n_dmy <- sum(str_detect(raw$consultation_date, "^\\d{2}/\\d{2}/\\d{4}$"))
cat("Format AAAA-MM-JJ :", n_iso, " | Format JJ/MM/AAAA :", n_dmy,
    " | Autre/non reconnu :", nrow(raw) - n_iso - n_dmy, "\n\n")

cat("--- district / facility_name : cardinalite ---\n")
cat("Districts uniques :", n_distinct(raw$district), "\n")
cat("Etablissements uniques :", n_distinct(raw$facility_name), "\n\n")

cat("============================================================\n")
cat("CONCLUSION EXPLORATION\n")
cat("============================================================\n")
cat("Le dataset presente : valeurs manquantes (region, gender, diagnosis,\n")
cat("treatment_cost, insurance_status), des categories incoherentes\n")
cat("(casse, abreviations, fautes de frappe sur region/gender), deux\n")
cat("formats de date melanges, des ages et couts aberrants, et des\n")
cat("doublons (exacts et par patient_id apres normalisation).\n")
cat("-> Etape suivante : 03_cleaning.R\n")

sink()
close(con)
cat("Rapport d'exploration ecrit -> outputs/tables/02_exploration_report.txt\n")
