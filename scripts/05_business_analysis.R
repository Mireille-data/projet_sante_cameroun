# ============================================================
# 05_business_analysis.R -- Etape 5 : Analyse business
# Repondre aux questions metier attendues par le ministere / le
# programme de sante publique. Le business attend des reponses,
# pas juste des tables.
# ============================================================

suppressPackageStartupMessages({
  library(tidyverse)
})

df <- read_rds("data/clean/sante_cameroun_transformed.rds")

dir.create("outputs/tables", showWarnings = FALSE, recursive = TRUE)
con <- file("outputs/tables/05_business_analysis_report.txt", open = "wt", encoding = "UTF-8")
sink(con)

cat("============================================================\n")
cat("ANALYSE BUSINESS -- Programme de sante publique, Cameroun\n")
cat("============================================================\n\n")

# Q1 -----------------------------------------------------------
cat("Q1. Quelle est la charge de consultations par region ?\n")
q1 <- df %>% count(region, sort = TRUE, name = "consultations")
print(q1)
cat("-> ", q1$region[1], "concentre le plus de consultations (", q1$consultations[1], ").\n\n")

# Q2 -----------------------------------------------------------
cat("Q2. Quel diagnostic est le plus frequent, et son cout moyen ?\n")
q2 <- df %>%
  filter(diagnosis != "Non renseigné") %>%
  group_by(diagnosis) %>%
  summarise(n = n(), cout_moyen = mean(treatment_cost), .groups = "drop") %>%
  arrange(desc(n))
print(q2)
cat("\n")

# Q3 -----------------------------------------------------------
cat("Q3. Taux de rupture de stock (medication_available == Stockout) par region.\n")
q3 <- df %>%
  group_by(region) %>%
  summarise(taux_rupture = mean(rupture_stock), n = n(), .groups = "drop") %>%
  arrange(desc(taux_rupture))
print(q3)
cat("-> Region la plus exposee aux ruptures :", q3$region[1],
    sprintf("(%.1f%%)\n\n", q3$taux_rupture[1] * 100))

# Q4 -----------------------------------------------------------
cat("Q4. Taux de couverture assurance par region, et lien avec le cout moyen.\n")
q4 <- df %>%
  filter(insurance_status != "Non renseigné") %>%
  group_by(region) %>%
  summarise(taux_assurance = mean(assure), cout_moyen = mean(treatment_cost), .groups = "drop") %>%
  arrange(taux_assurance)
print(q4)
cat("\n")

cat("Cout moyen : assure vs non assure (global)\n")
q4b <- df %>%
  filter(insurance_status != "Non renseigné") %>%
  group_by(insurance_status) %>%
  summarise(cout_moyen = mean(treatment_cost), n = n(), .groups = "drop")
print(q4b)
cat("\n")

# Q5 -----------------------------------------------------------
cat("Q5. Repartition par age/genre : quelles pathologies touchent quelles tranches d'age ?\n")
q5 <- df %>%
  filter(diagnosis != "Non renseigné") %>%
  count(tranche_age, diagnosis) %>%
  group_by(tranche_age) %>%
  slice_max(n, n = 1) %>%
  ungroup()
print(q5)
cat("\n")

# Q6 -----------------------------------------------------------
cat("Q6. Tendance mensuelle des consultations -- saisonnalite eventuelle (ex. Paludisme).\n")
q6 <- df %>% count(mois_num, mois, name = "consultations") %>% arrange(mois_num)
print(q6)
cat("\n")
q6b <- df %>%
  filter(diagnosis == "Paludisme") %>%
  count(mois_num, mois, name = "cas_paludisme") %>%
  arrange(mois_num)
print(q6b)
cat("\n")

# Q7 -----------------------------------------------------------
cat("Q7. Quels diagnostics coutent le plus cher en moyenne (classement) ?\n")
q7 <- q2 %>% arrange(desc(cout_moyen))
print(q7)
cat("-> Diagnostic le plus couteux :", q7$diagnosis[1],
    sprintf("(cout moyen %.2f)\n\n", q7$cout_moyen[1]))

# Q8 -----------------------------------------------------------
cat("Q8. Volume de consultations par type (Urgence, Suivi, Prenatal, ...).\n")
q8 <- df %>% count(consultation_type, sort = TRUE)
print(q8)
cat("\n")

# Q9 -----------------------------------------------------------
cat("Q9. Etablissements avec le plus fort volume ET le plus fort taux de rupture.\n")
q9 <- df %>%
  group_by(region, district, facility_name) %>%
  summarise(consultations = n(), taux_rupture = mean(rupture_stock), .groups = "drop") %>%
  arrange(desc(consultations))
print(head(q9, 10))
cat("\n")
q9b <- df %>%
  group_by(facility_name) %>%
  summarise(consultations = n(), taux_rupture = mean(rupture_stock), .groups = "drop") %>%
  filter(consultations >= 30) %>%
  arrange(desc(taux_rupture))
cat("Etablissements (>=30 consultations) les plus touches par les ruptures :\n")
print(head(q9b, 10))
cat("\n")

# Q10 ----------------------------------------------------------
cat("Q10. Categorie clinique (infectieux / chronique / nutrition) : poids et cout.\n")
q10 <- df %>%
  filter(categorie_diagnostic != "Non renseigné") %>%
  group_by(categorie_diagnostic) %>%
  summarise(n = n(), part = n() / nrow(df %>% filter(categorie_diagnostic != "Non renseigné")),
            cout_moyen = mean(treatment_cost), .groups = "drop") %>%
  arrange(desc(n))
print(q10)

sink(); close(con)

# Sauvegarde des tables cles pour le dashboard / rapport
write_csv(q1,  "outputs/tables/q1_consultations_region.csv")
write_csv(q2,  "outputs/tables/q2_diagnostic_frequence_cout.csv")
write_csv(q3,  "outputs/tables/q3_rupture_stock_region.csv")
write_csv(q4,  "outputs/tables/q4_assurance_region.csv")
write_csv(q4b, "outputs/tables/q4b_cout_par_assurance.csv")
write_csv(q5,  "outputs/tables/q5_diagnostic_par_age.csv")
write_csv(q6,  "outputs/tables/q6_tendance_mensuelle.csv")
write_csv(q6b, "outputs/tables/q6b_paludisme_mensuel.csv")
write_csv(q7,  "outputs/tables/q7_cout_par_diagnostic.csv")
write_csv(q8,  "outputs/tables/q8_type_consultation.csv")
write_csv(q9,  "outputs/tables/q9_etablissements_volume.csv")
write_csv(q9b, "outputs/tables/q9b_etablissements_rupture.csv")
write_csv(q10, "outputs/tables/q10_categorie_clinique.csv")

cat("Analyse business terminee -> outputs/tables/05_business_analysis_report.txt\n")
cat("10 tables metier exportees dans outputs/tables/\n")
