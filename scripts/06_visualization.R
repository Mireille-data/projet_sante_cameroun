# ============================================================
# 06_visualization.R -- Etape 6 : Visualisation
# Graphiques avec la charte graphique "sante" (00_theme.R).
# Les humains comprennent mieux visuellement.
# ============================================================

suppressPackageStartupMessages({
  library(tidyverse)
  library(scales)
})

source("scripts/00_theme.R")
df <- read_rds("data/clean/sante_cameroun_transformed.rds")

dir.create("outputs/figures", showWarnings = FALSE, recursive = TRUE)
save_plot <- function(p, name, w = 9, h = 5.5) {
  ggsave(file.path("outputs/figures", name), plot = p, width = w, height = h, dpi = 200, bg = brand$bg_card)
}

# 1. Consultations par region -----------------------------------------
p1 <- df %>%
  filter(region != "Non renseigné") %>%
  count(region) %>%
  mutate(region = fct_reorder(region, n)) %>%
  ggplot(aes(n, region)) +
  geom_col(fill = brand$teal, width = 0.7) +
  geom_text(aes(label = comma(n)), hjust = -0.15, size = 3.4, colour = brand$ink_soft) +
  scale_x_continuous(expand = expansion(mult = c(0, 0.18)), labels = comma) +
  labs(title = "Volume de consultations par région",
       subtitle = "Nombre total de consultations enregistrées",
       x = "Consultations", y = NULL) +
  theme_sante()
save_plot(p1, "01_consultations_par_region.png")

# 2. Frequence et cout moyen par diagnostic ---------------------------
p2 <- df %>%
  filter(diagnosis != "Non renseigné") %>%
  group_by(diagnosis) %>%
  summarise(n = n(), cout_moyen = mean(treatment_cost)) %>%
  mutate(diagnosis = fct_reorder(diagnosis, n)) %>%
  ggplot(aes(n, diagnosis, fill = cout_moyen)) +
  geom_col(width = 0.7) +
  scale_fill_gradientn(colours = sequential_blue, name = "Coût moyen ($)") +
  scale_x_continuous(expand = expansion(mult = c(0, 0.12)), labels = comma) +
  labs(title = "Fréquence des diagnostics et coût moyen associé",
       subtitle = "Couleur = coût moyen du traitement ($)",
       x = "Nombre de consultations", y = NULL) +
  theme_sante()
save_plot(p2, "02_diagnostic_frequence_cout.png")

# 3. Cout moyen par diagnostic (classement) ----------------------------
p3 <- df %>%
  filter(diagnosis != "Non renseigné") %>%
  group_by(diagnosis) %>%
  summarise(cout_moyen = mean(treatment_cost)) %>%
  mutate(diagnosis = fct_reorder(diagnosis, cout_moyen)) %>%
  ggplot(aes(cout_moyen, diagnosis)) +
  geom_col(fill = brand$navy, width = 0.7) +
  geom_text(aes(label = dollar(cout_moyen, accuracy = 0.1)), hjust = -0.15, size = 3.4, colour = brand$ink_soft) +
  scale_x_continuous(expand = expansion(mult = c(0, 0.18))) +
  labs(title = "Coût moyen du traitement par diagnostic",
       subtitle = "Les maladies chroniques coûtent significativement plus cher",
       x = "Coût moyen ($)", y = NULL) +
  theme_sante()
save_plot(p3, "03_cout_par_diagnostic.png")

# 4. Taux de rupture de stock par region --------------------------------
p4 <- df %>%
  filter(region != "Non renseigné") %>%
  group_by(region) %>%
  summarise(taux = mean(rupture_stock)) %>%
  mutate(region = fct_reorder(region, taux)) %>%
  ggplot(aes(taux, region)) +
  geom_col(fill = status$critical, width = 0.7) +
  geom_text(aes(label = percent(taux, accuracy = 0.1)), hjust = -0.15, size = 3.4, colour = brand$ink_soft) +
  scale_x_continuous(expand = expansion(mult = c(0, 0.18)), labels = percent) +
  labs(title = "Taux de rupture de stock de médicaments par région",
       subtitle = "Part des consultations où le médicament n'était pas disponible",
       x = "Taux de rupture", y = NULL) +
  theme_sante()
save_plot(p4, "04_rupture_stock_region.png")

# 5. Tendance mensuelle des consultations --------------------------------
p5 <- df %>%
  count(mois_num, mois) %>%
  ggplot(aes(mois, n, group = 1)) +
  geom_line(colour = brand$teal, linewidth = 1) +
  geom_point(colour = brand$navy, size = 2.2) +
  scale_y_continuous(labels = comma, expand = expansion(mult = c(0.05, 0.15))) +
  labs(title = "Évolution mensuelle du nombre de consultations",
       subtitle = "Année 2025 -- ensemble des régions",
       x = NULL, y = "Consultations") +
  theme_sante() +
  theme(axis.text.x = element_text(angle = 40, hjust = 1))
save_plot(p5, "05_tendance_mensuelle.png")

# 6. Pyramide des ages par genre -------------------------------------------
p6 <- df %>%
  filter(gender %in% c("Male", "Female")) %>%
  count(tranche_age, gender) %>%
  mutate(n = if_else(gender == "Male", -n, n)) %>%
  ggplot(aes(tranche_age, n, fill = gender)) +
  geom_col(width = 0.7) +
  coord_flip() +
  scale_y_continuous(labels = function(x) comma(abs(x))) +
  scale_fill_manual(values = c(Male = categorical[["blue"]], Female = categorical[["magenta"]]), name = NULL) +
  labs(title = "Pyramide des âges des patients par genre",
       subtitle = "Gauche = hommes, droite = femmes",
       x = NULL, y = "Nombre de patients") +
  theme_sante()
save_plot(p6, "06_pyramide_age_genre.png")

# 7. Cout moyen : assure vs non assure -------------------------------------
p7 <- df %>%
  filter(insurance_status != "Non renseigné") %>%
  group_by(insurance_status) %>%
  summarise(cout_moyen = mean(treatment_cost), n = n()) %>%
  ggplot(aes(insurance_status, cout_moyen, fill = insurance_status)) +
  geom_col(width = 0.55) +
  geom_text(aes(label = dollar(cout_moyen, accuracy = 0.1)), vjust = -0.6, colour = brand$ink_soft) +
  scale_fill_manual(values = c(Insured = status$good, Uninsured = status$critical), guide = "none") +
  scale_y_continuous(expand = expansion(mult = c(0, 0.15))) +
  labs(title = "Coût moyen du traitement : assurés vs non assurés",
       x = NULL, y = "Coût moyen ($)") +
  theme_sante()
save_plot(p7, "07_cout_assurance.png", w = 6, h = 5)

# 8. Repartition par categorie clinique (donut) ----------------------------
p8 <- df %>%
  filter(categorie_diagnostic != "Non renseigné") %>%
  count(categorie_diagnostic) %>%
  mutate(pct = n / sum(n),
         categorie_diagnostic = fct_reorder(categorie_diagnostic, n, .desc = TRUE)) %>%
  ggplot(aes(x = 2, y = pct, fill = categorie_diagnostic)) +
  geom_col(width = 1, colour = brand$bg_card, linewidth = 1.5) +
  coord_polar(theta = "y") +
  xlim(0.5, 2.5) +
  scale_fill_manual(values = sante_palette(3), name = NULL) +
  geom_text(aes(label = percent(pct, accuracy = 1)), position = position_stack(vjust = 0.5),
            colour = "white", fontface = "bold", size = 4) +
  labs(title = "Répartition des consultations par catégorie clinique") +
  theme_void(base_size = 13) +
  theme(plot.title = element_text(colour = brand$ink, face = "bold", hjust = 0.5, margin = margin(b = 8)),
        legend.position = "bottom",
        plot.background = element_rect(fill = brand$bg_card, colour = NA))
save_plot(p8, "08_categorie_clinique_donut.png", w = 6.5, h = 6)

# 9. Type de consultation ----------------------------------------------
p9 <- df %>%
  count(consultation_type) %>%
  mutate(consultation_type = fct_reorder(consultation_type, n)) %>%
  ggplot(aes(n, consultation_type)) +
  geom_col(fill = categorical[["aqua"]], width = 0.65) +
  geom_text(aes(label = comma(n)), hjust = -0.15, size = 3.4, colour = brand$ink_soft) +
  scale_x_continuous(expand = expansion(mult = c(0, 0.18)), labels = comma) +
  labs(title = "Volume de consultations par type",
       x = "Consultations", y = NULL) +
  theme_sante()
save_plot(p9, "09_type_consultation.png")

# 10. Distribution du cout de traitement -------------------------------
p10 <- df %>%
  ggplot(aes(treatment_cost)) +
  geom_histogram(bins = 40, fill = brand$teal, colour = brand$bg_card, linewidth = 0.2) +
  geom_vline(xintercept = median(df$treatment_cost), colour = status$critical, linetype = "dashed", linewidth = 0.7) +
  annotate("text", x = median(df$treatment_cost), y = Inf, label = "Médiane",
           colour = status$critical, vjust = 2, hjust = -0.1, size = 3.5) +
  scale_x_continuous(labels = dollar) +
  labs(title = "Distribution du coût de traitement",
       subtitle = "Après nettoyage des valeurs aberrantes",
       x = "Coût ($)", y = "Nombre de consultations") +
  theme_sante()
save_plot(p10, "10_distribution_cout.png")

cat("=== VISUALISATION ===\n")
cat("10 graphiques generes -> outputs/figures/\n")
