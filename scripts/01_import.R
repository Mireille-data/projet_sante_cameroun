# ============================================================
# 01_import.R -- Etape 1 : Import
# Charger les donnees brutes de consultations de sante (Cameroun)
# ============================================================

suppressPackageStartupMessages({
  library(tidyverse)
})

raw <- read_csv(
  "data/raw/sante_cameroun_raw.csv",
  locale = locale(encoding = "UTF-8"),
  show_col_types = FALSE
)

cat("=== IMPORT ===\n")
cat("Dimensions :", nrow(raw), "lignes x", ncol(raw), "colonnes\n\n")
glimpse(raw)

write_rds(raw, "data/raw/raw_snapshot.rds")
cat("\nSnapshot brut sauvegarde -> data/raw/raw_snapshot.rds\n")
