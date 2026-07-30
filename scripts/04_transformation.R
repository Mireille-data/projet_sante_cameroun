# ============================================================
# 04_transformation.R -- Etape 4 : Transformation
# Creer de nouvelles variables, preparer pour l'analyse.
# ============================================================

suppressPackageStartupMessages({
  library(tidyverse)
  library(lubridate)
})

clean <- read_rds("data/clean/sante_cameroun_clean.rds")

# Regroupement clinique des diagnostics (utile pour l'analyse par categorie)
diag_group_map <- c(
  "Paludisme"              = "Maladie infectieuse",
  "Tuberculose"            = "Maladie infectieuse",
  "Typhoïde"               = "Maladie infectieuse",
  "Diarrhée"               = "Maladie infectieuse",
  "Infection Respiratoire" = "Maladie infectieuse",
  "Hypertension"           = "Maladie chronique",
  "Diabète"                = "Maladie chronique",
  "Anémie"                 = "Nutrition / carence",
  "Malnutrition"           = "Nutrition / carence",
  "Non renseigné"          = "Non renseigné"
)

mois_fr  <- c("Janvier","Février","Mars","Avril","Mai","Juin",
              "Juillet","Août","Septembre","Octobre","Novembre","Décembre")
jours_fr <- c("Dimanche","Lundi","Mardi","Mercredi","Jeudi","Vendredi","Samedi")

transformed <- clean %>%
  mutate(
    # --- Temporel (noms francais construits manuellement : la locale
    # fr_FR n'est pas garantie disponible sur toutes les installations R) ---
    annee              = year(consultation_date),
    mois_num           = month(consultation_date),
    mois               = factor(mois_fr[mois_num], levels = mois_fr),
    trimestre          = quarter(consultation_date),
    jour_semaine       = factor(jours_fr[wday(consultation_date)], levels = jours_fr),
    weekend            = wday(consultation_date, week_start = 1) %in% c(6, 7),

    # --- Demographie ---
    tranche_age = cut(
      patient_age,
      breaks = c(-1, 4, 14, 24, 44, 64, 200),
      labels = c("0-4 ans", "5-14 ans", "15-24 ans", "25-44 ans", "45-64 ans", "65 ans et +")
    ),

    # --- Clinique ---
    categorie_diagnostic = recode(diagnosis, !!!diag_group_map),

    # --- Acces aux soins / systeme de sante ---
    rupture_stock = medication_available == "Stockout",
    assure        = insurance_status == "Insured",

    # --- Cout ---
    cout_categorie = cut(
      treatment_cost,
      breaks = quantile(treatment_cost, probs = c(0, 1/3, 2/3, 1), na.rm = TRUE),
      labels = c("Faible", "Moyen", "Eleve"),
      include.lowest = TRUE
    )
  )

write_csv(transformed, "data/clean/sante_cameroun_transformed.csv")
write_rds(transformed, "data/clean/sante_cameroun_transformed.rds")

cat("=== TRANSFORMATION ===\n")
cat("Nouvelles variables : annee, mois, trimestre, jour_semaine, weekend,\n")
cat("tranche_age, categorie_diagnostic, rupture_stock, assure, cout_categorie\n\n")
glimpse(transformed)
cat("\nFichier transforme -> data/clean/sante_cameroun_transformed.csv\n")
