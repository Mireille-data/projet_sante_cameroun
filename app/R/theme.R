# ============================================================
# 00_theme.R
# Charte graphique "Sante Publique" -- couleurs, theme ggplot,
# et constantes partagees par tous les scripts et l'app Shiny.
# ============================================================

suppressPackageStartupMessages({
  library(ggplot2)
  library(scales)
})

# ---- Couleurs de marque (chrome / identite) -----------------
brand <- list(
  navy       = "#0B3D4F",   # bleu nuit medical -- header / sidebar
  navy_dark  = "#082A36",
  teal       = "#0B7285",   # accent institutionnel
  teal_light = "#E4F3F5",
  bg_page    = "#F4F7F8",   # fond de page
  bg_card    = "#FFFFFF",
  ink        = "#0B0B0B",
  ink_soft   = "#52514E",
  ink_muted  = "#898781",
  grid       = "#E1E0D9",
  border     = "rgba(11,11,11,0.10)"
)

# ---- Palette categorielle validee (ordre fixe, ne jamais permuter) ----
categorical <- c(
  blue    = "#2A78D6",
  orange  = "#EB6834",
  aqua    = "#1BAF7A",
  yellow  = "#EDA100",
  magenta = "#E87BA4",
  green   = "#008300",
  violet  = "#4A3AA7",
  red     = "#E34948"
)

# ---- Rampe sequentielle (bleu, clair -> fonce) pour magnitude ----
sequential_blue <- c(
  "#CDE2FB", "#9EC5F4", "#6DA7EC", "#3987E5", "#256ABF", "#184F95", "#0D366B"
)

# ---- Palette de statut (fixe -- jamais reutilisee pour une serie) ----
status <- list(
  good     = "#0CA30C",  # disponible / assure / conforme
  warning  = "#FAB219",  # a surveiller
  serious  = "#EC835A",  # degrade
  critical = "#D03B3B"   # rupture / non assure / critique
)

# 10 regions officielles du Cameroun, dans un ordre fixe (Nord -> Sud approx.)
regions_officielles <- c(
  "Extrême-Nord", "Nord", "Adamaoua", "Nord-Ouest", "Ouest",
  "Littoral", "Centre", "Est", "Sud-Ouest", "Sud"
)

# ---- Theme ggplot "sante", clean et moderne -------------------------
theme_sante <- function(base_size = 13) {
  theme_minimal(base_size = base_size, base_family = "sans") +
    theme(
      plot.background   = element_rect(fill = brand$bg_card, colour = NA),
      panel.background  = element_rect(fill = brand$bg_card, colour = NA),
      panel.grid.major  = element_line(colour = brand$grid, linewidth = 0.35),
      panel.grid.minor  = element_blank(),
      axis.text         = element_text(colour = brand$ink_muted, size = rel(0.85)),
      axis.title        = element_text(colour = brand$ink_soft, size = rel(0.9)),
      plot.title        = element_text(colour = brand$ink, face = "bold", size = rel(1.15), margin = margin(b = 4)),
      plot.subtitle     = element_text(colour = brand$ink_soft, size = rel(0.95), margin = margin(b = 10)),
      plot.caption      = element_text(colour = brand$ink_muted, size = rel(0.75), hjust = 0),
      legend.position   = "top",
      legend.title      = element_text(colour = brand$ink_soft, size = rel(0.85)),
      legend.text       = element_text(colour = brand$ink_soft, size = rel(0.85)),
      strip.background  = element_rect(fill = brand$teal_light, colour = NA),
      strip.text        = element_text(colour = brand$navy, face = "bold", size = rel(0.85)),
      plot.margin       = margin(12, 16, 12, 12)
    )
}

# Helper : palette nommee pour scale_fill/colour_manual sur une variable donnee
sante_palette <- function(n) {
  unname(categorical[seq_len(min(n, length(categorical)))])
}

# Format monetaire (FCFA -- on affiche les couts en unites du dataset, prefixe "$")
fmt_money <- function(x) dollar(x, prefix = "$", accuracy = 0.1)
fmt_pct   <- function(x) percent(x, accuracy = 0.1)
