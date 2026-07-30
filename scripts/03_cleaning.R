# ============================================================
# 03_cleaning.R -- Etape 3 : Data cleaning
# NA, doublons, fautes de frappe, categories incoherentes,
# dates incoherentes, valeurs aberrantes -> dataset fiable.
# ============================================================

suppressPackageStartupMessages({
  library(tidyverse)
  library(janitor)
})

raw <- read_rds("data/raw/raw_snapshot.rds")
n_start <- nrow(raw)

# ------------------------------------------------------------
# 3.1 Standardiser les categories textuelles (fautes de frappe,
#     casse, abreviations) AVANT toute deduplication : beaucoup
#     de "doublons par patient_id" ne different que par une
#     variante orthographique du meme champ.
# ------------------------------------------------------------
clean_region <- function(x) {
  x <- str_squish(x)
  x_low <- str_to_lower(x)
  case_when(
    x_low %in% c("littoral")                        ~ "Littoral",
    x_low %in% c("centre", "center", "ctr")          ~ "Centre",
    x_low %in% c("sud-ouest", "sud ouest", "sw")     ~ "Sud-Ouest",
    x_low %in% c("nord-ouest")                       ~ "Nord-Ouest",
    x_low %in% c("extrême-nord", "extreme-nord")     ~ "Extrême-Nord",
    x_low %in% c("adamaoua")                         ~ "Adamaoua",
    x_low %in% c("est")                              ~ "Est",
    x_low %in% c("nord")                             ~ "Nord",
    x_low %in% c("ouest")                            ~ "Ouest",
    x_low %in% c("sud")                              ~ "Sud",
    TRUE                                              ~ NA_character_
  )
}

clean_gender <- function(x) {
  x_low <- str_to_lower(str_squish(x))
  case_when(
    x_low %in% c("male", "m", "masculin")   ~ "Male",
    x_low %in% c("female", "f", "feminin", "féminin") ~ "Female",
    TRUE ~ NA_character_
  )
}

# Deux formats de date melanges : AAAA-MM-JJ et JJ/MM/AAAA
parse_consult_date <- function(x) {
  iso <- suppressWarnings(ymd(x, quiet = TRUE))
  dmy_fmt <- suppressWarnings(dmy(x, quiet = TRUE))
  coalesce(iso, dmy_fmt)
}

standardized <- raw %>%
  mutate(
    region            = clean_region(region),
    gender            = clean_gender(gender),
    diagnosis         = str_squish(diagnosis),
    district          = str_squish(district),
    facility_name     = str_squish(facility_name),
    consultation_date = parse_consult_date(consultation_date),
    # Ages impossibles (< 0 ou > 100 ans) -> NA, flag conserve pour audit
    age_valide        = patient_age >= 0 & patient_age <= 100,
    patient_age       = if_else(age_valide, patient_age, NA_real_),
    # Couts negatifs ou aberrants (bornes IQR) -> NA
    treatment_cost    = if_else(treatment_cost < 0, NA_real_, treatment_cost)
  )

# Bornes de cout par methode IQR (Tukey) sur les valeurs positives connues
q <- quantile(standardized$treatment_cost, probs = c(0.25, 0.75), na.rm = TRUE)
iqr <- q[2] - q[1]
upper_fence <- q[2] + 3 * iqr   # facteur 3 : on ne coupe que les aberrations extremes (9999, 50000)

standardized <- standardized %>%
  mutate(
    cost_valide    = is.na(treatment_cost) | treatment_cost <= upper_fence,
    treatment_cost = if_else(cost_valide, treatment_cost, NA_real_)
  ) %>%
  select(-age_valide, -cost_valide)

# ------------------------------------------------------------
# 3.2 Deduplication
#     a) doublons stricts (ligne identique en tout point) -> on garde 1 copie
#     b) meme patient_id restant en double (variante mineure) -> on garde
#        la ligne la plus complete (moins de NA), sinon la premiere occurrence
# ------------------------------------------------------------
before_exact <- nrow(standardized)
deduped_exact <- standardized %>% distinct()
removed_exact <- before_exact - nrow(deduped_exact)

deduped_exact <- deduped_exact %>%
  mutate(.na_count = rowSums(is.na(across(everything()))))

before_pid <- nrow(deduped_exact)
clean <- deduped_exact %>%
  arrange(patient_id, .na_count) %>%
  distinct(patient_id, .keep_all = TRUE) %>%
  select(-.na_count) %>%
  arrange(patient_id)
removed_pid <- before_pid - nrow(clean)

# ------------------------------------------------------------
# 3.3 Diagnostic manquant / region manquante / assurance manquante :
#     on les garde mais avec un libelle explicite plutot que NA,
#     pour ne pas perdre la ligne dans les analyses de repartition.
# ------------------------------------------------------------
clean <- clean %>%
  mutate(
    diagnosis        = replace_na(diagnosis, "Non renseigné"),
    region            = replace_na(region, "Non renseigné"),
    gender            = replace_na(gender, "Non renseigné"),
    insurance_status  = replace_na(insurance_status, "Non renseigné")
  )

# treatment_cost manquant/aberrant : impute par la mediane du diagnostic
# (plus fiable qu'une mediane globale), sinon mediane globale si diagnostic
# lui-meme non renseigne.
median_by_diag <- clean %>%
  filter(diagnosis != "Non renseigné") %>%
  group_by(diagnosis) %>%
  summarise(med_cost = median(treatment_cost, na.rm = TRUE), .groups = "drop")

global_median_cost <- median(clean$treatment_cost, na.rm = TRUE)

clean <- clean %>%
  left_join(median_by_diag, by = "diagnosis") %>%
  mutate(
    cost_impute       = is.na(treatment_cost),
    treatment_cost    = case_when(
      !is.na(treatment_cost) ~ treatment_cost,
      !is.na(med_cost)       ~ med_cost,
      TRUE                   ~ global_median_cost
    )
  ) %>%
  select(-med_cost)

# patient_age manquant : impute par la mediane globale (age flag conserve)
global_median_age <- median(clean$patient_age, na.rm = TRUE)
clean <- clean %>%
  mutate(
    age_impute  = is.na(patient_age),
    patient_age = if_else(is.na(patient_age), global_median_age, patient_age)
  )

clean <- clean %>%
  mutate(patient_age = round(patient_age))

# ------------------------------------------------------------
# 3.4 Rapport de nettoyage
# ------------------------------------------------------------
dir.create("outputs/tables", showWarnings = FALSE, recursive = TRUE)
con <- file("outputs/tables/03_cleaning_report.txt", open = "wt", encoding = "UTF-8")
sink(con)

cat("============================================================\n")
cat("RAPPORT DE NETTOYAGE\n")
cat("============================================================\n\n")
cat("Lignes de depart               :", n_start, "\n")
cat("Doublons stricts supprimes     :", removed_exact, "\n")
cat("Doublons patient_id supprimes  :", removed_pid, "\n")
cat("Lignes finales                 :", nrow(clean), "\n\n")

cat("Valeurs de cout imputees (mediane par diagnostic) :", sum(clean$cost_impute), "\n")
cat("Valeurs d'age imputees (mediane globale)          :", sum(clean$age_impute), "\n\n")

cat("Verification categories apres nettoyage :\n\n")
cat("-- region --\n"); print(clean %>% count(region, sort = TRUE))
cat("\n-- gender --\n"); print(clean %>% count(gender, sort = TRUE))
cat("\n-- diagnosis --\n"); print(clean %>% count(diagnosis, sort = TRUE))
cat("\n-- insurance_status --\n"); print(clean %>% count(insurance_status, sort = TRUE))

cat("\nValeurs manquantes restantes :\n")
print(colSums(is.na(clean)))

sink(); close(con)

write_csv(clean, "data/clean/sante_cameroun_clean.csv")
write_rds(clean, "data/clean/sante_cameroun_clean.rds")

cat("Nettoyage termine.\n")
cat(n_start, "->", nrow(clean), "lignes (", n_start - nrow(clean), "supprimees ).\n")
cat("Fichier propre -> data/clean/sante_cameroun_clean.csv\n")
cat("Rapport -> outputs/tables/03_cleaning_report.txt\n")
