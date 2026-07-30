# 🩺 Santé Publique Cameroun — Analyse & Dashboard R

![R](https://img.shields.io/badge/R-4.6-276DC3?logo=r&logoColor=white)
![Shiny](https://img.shields.io/badge/Shiny-dashboard-0B7285?logo=rstudio&logoColor=white)
![Status](https://img.shields.io/badge/status-complete-2A9D8F)

Pipeline d'analyse de données de bout en bout — **`dirty data → clean data →
business insights → dashboard interactif`** — appliqué à un jeu de données
simulé de **10 300 consultations** dans **150 centres de santé** répartis sur
les **10 régions du Cameroun**.

Réalisé dans le rôle d'un analyste junior travaillant avec un programme de
santé publique en collaboration avec un ministère de la Santé : les données
brutes sont volontairement imparfaites (valeurs manquantes, doublons, fautes
de frappe, dates incohérentes, valeurs aberrantes), comme c'est presque
toujours le cas en conditions réelles.

## Sommaire

- [Le pipeline](#le-pipeline)
- [Résultats clés](#résultats-clés)
- [Dashboard Shiny](#dashboard-shiny)
- [Rapport HTML](#rapport-html)
- [Structure du projet](#structure-du-projet)
- [Installation & exécution](#installation--exécution)
- [Déploiement (Posit Cloud / Connect / shinyapps.io)](#déploiement-posit-cloud--connect--shinyappsio)
- [Recommandations](#recommandations)

## Le pipeline

```mermaid
flowchart LR
    A["1. Import"] --> B["2. Exploration"]
    B --> C["3. Data cleaning"]
    C --> D["4. Transformation"]
    D --> E["5. Analyse business"]
    E --> F["6. Visualisation"]
    F --> G["7. Stats descriptives"]
    G --> H["8. Dashboard Shiny"]
    H --> I["9. Reporting"]
    I --> J["10. Recommandations"]
```

Chaque étape est un script R autonome dans [`scripts/`](scripts/), exécutable
indépendamment ou en séquence.

## Résultats clés

**Qualité des données — avant / après nettoyage**

| Indicateur | Avant | Après |
|---|---|---|
| Lignes | 10 300 | **10 000** (-300 doublons) |
| Valeurs de `region` | 18 variantes (`LITTORAL`, `sud ouest`, `Ctr`, ...) | 10 régions officielles |
| Valeurs de `gender` | 8 variantes (`M`, `Masculin`, `female`, ...) | 2 valeurs (`Male`/`Female`) |
| Formats de date | 2 formats mélangés (`AAAA-MM-JJ` et `JJ/MM/AAAA`) | 1 format `Date` unifié |
| Âges aberrants | 17 négatifs, 33 > 100 ans (jusqu'à 222) | bornés à [0, 100] |
| Coûts aberrants | 16 négatifs, valeurs jusqu'à 50 000 | nettoyés (méthode IQR) |
| Valeurs manquantes | 5 à 8 % selon la colonne | imputées ou libellées explicitement |

**Insights métier**

- 🏥 La charge de consultations est homogène entre régions (~900 à 1 015),
  l'**Adamaoua** en tête — pas de région clairement sous-dotée.
- 💊 Le taux de **rupture de stock** est de **18 % en moyenne national**, mais
  grimpe à **plus de 30 % dans certains établissements** — un signal bien
  plus actionnable qu'une moyenne régionale.
- 💰 Les maladies **chroniques** (Diabète : 29,7 $, Tuberculose : 28,0 $,
  Hypertension : 22,1 $) coûtent **2 à 3 fois plus cher** en moyenne que les
  maladies infectieuses courantes (Diarrhée : 8,1 $, Anémie : 10,3 $).
- 🛡️ Seuls **34,8 %** des patients sont assurés, et le coût moyen du
  traitement est identique qu'on soit assuré ou non (~17,4 $).
- 👥 La tranche d'âge **25-44 ans** concentre le plus de consultations ; la
  répartition par genre est quasi équilibrée (50,5 % / 49,5 %).

→ Détail complet des 10 questions métier dans [`outputs/tables/`](outputs/tables/)
et analyse commentée dans le [rapport HTML](report/rapport_sante_cameroun.html).

## Dashboard Shiny

Dashboard interactif avec charte graphique "santé publique" (bleu médical /
teal, couleurs de statut réservées vert-ambre-rouge), filtres dynamiques
(région, période, diagnostic, type de consultation, assurance), graphiques
interactifs (plotly) et export CSV.

**Vue d'ensemble** — indicateurs clés, tendance mensuelle, répartition par région et catégorie clinique

![Vue d'ensemble du dashboard](docs/screenshots/01_vue_ensemble.png)

<details>
<summary><b>Voir les autres sections du dashboard</b></summary>

**Diagnostics** — fréquence, coût moyen, détail par pathologie

![Diagnostics](docs/screenshots/02_diagnostics.png)

**Démographie** — pyramide des âges, répartition par genre

![Démographie](docs/screenshots/03_demographie.png)

**Accès aux soins** — ruptures de stock par région et par établissement, coût assurés/non-assurés

![Accès aux soins](docs/screenshots/04_acces_soins.png)

**Données** — table filtrable et export CSV

![Données](docs/screenshots/05_donnees.png)

</details>

Lancer le dashboard localement :

```r
shiny::runApp("app")
```

## Rapport HTML

Un rapport auto-généré ([`report/rapport_sante_cameroun.html`](report/rapport_sante_cameroun.html))
reprend l'ensemble de la démarche (qualité des données, graphiques, tableaux,
synthèse) dans un document partageable, avec la même charte graphique.

![Aperçu du rapport HTML](docs/screenshots/06_rapport_html.png)

## Structure du projet

```
├── data/
│   ├── raw/                    Données brutes (CSV source + snapshot .rds)
│   └── clean/                  Données nettoyées et transformées (CSV + .rds)
├── scripts/
│   ├── 00_theme.R              Charte graphique santé (couleurs, thème ggplot)
│   ├── 01_import.R             Étape 1 : import
│   ├── 02_exploration.R        Étape 2 : exploration
│   ├── 03_cleaning.R           Étape 3 : nettoyage (NA, doublons, typos, dates, outliers)
│   ├── 04_transformation.R     Étape 4 : nouvelles variables
│   ├── 05_business_analysis.R  Étape 5 : réponses aux questions métier
│   ├── 06_visualization.R      Étape 6 : graphiques
│   └── 07_descriptive_stats.R  Étape 7 : statistiques descriptives
├── outputs/
│   ├── figures/                Graphiques exportés (PNG)
│   └── tables/                 Tables et rapports texte (CSV / TXT)
├── app/
│   ├── app.R                   Étape 8 : dashboard Shiny
│   ├── R/theme.R                Charte graphique (auto-chargé par Shiny)
│   ├── data/                   Données embarquées pour le déploiement
│   └── manifest.json            Manifeste de déploiement (Posit Connect/Cloud)
├── report/
│   ├── 09_reporting.Rmd        Étape 9 : rapport R Markdown
│   └── rapport_sante_cameroun.html
├── docs/screenshots/            Captures d'écran pour ce README
├── RECOMMANDATIONS.md            Étape 10 : recommandations actionnables
└── README.md
```

## Installation & exécution

**Prérequis** : R ≥ 4.3, et les packages `tidyverse`, `shiny`, `bslib`,
`bsicons`, `plotly`, `DT`, `scales`, `janitor`, `rmarkdown`, `knitr`,
`kableExtra`, `lubridate`, `shinycssloaders`.

```r
install.packages(c(
  "tidyverse", "shiny", "bslib", "bsicons", "thematic", "DT", "plotly",
  "scales", "janitor", "shinyWidgets", "rmarkdown", "knitr", "kableExtra",
  "RColorBrewer", "lubridate", "shinycssloaders"
))
```

Exécuter le pipeline complet (import → stats descriptives) :

```r
source("scripts/01_import.R")
source("scripts/02_exploration.R")
source("scripts/03_cleaning.R")
source("scripts/04_transformation.R")
source("scripts/05_business_analysis.R")
source("scripts/06_visualization.R")
source("scripts/07_descriptive_stats.R")
```

Lancer le dashboard :

```r
shiny::runApp("app")
```

Régénérer le rapport HTML :

```r
rmarkdown::render("report/09_reporting.Rmd", output_file = "rapport_sante_cameroun.html")
```

## Déploiement (Posit Cloud / Connect / shinyapps.io)

Le dossier [`app/`](app/) est autonome (données + thème embarqués) et prêt à
être déployé : il contient un `manifest.json` généré via
`rsconnect::writeManifest()`, qui liste les 115 dépendances R et les fichiers
nécessaires à l'exécution.

**Sur Posit Cloud** : créer un projet à partir de ce dépôt Git, ouvrir
`app/app.R`, puis cliquer sur *Run App* — ou utiliser *Publish* pour déployer
sur Posit Connect / shinyapps.io directement depuis le `manifest.json`.

**En ligne de commande** (avec le package `rsconnect` configuré) :

```r
rsconnect::deployApp("app", appName = "sante-publique-cameroun")
```

Pour régénérer le manifeste après une modification de `app.R` :

```r
rsconnect::writeManifest("app")
```

## Recommandations

Six recommandations actionnables issues de l'analyse (ciblage des ruptures de
stock par établissement, budgétisation différenciée des maladies chroniques,
couverture assurance, fiabilisation de la collecte, ...) sont détaillées dans
[`RECOMMANDATIONS.md`](RECOMMANDATIONS.md).

---

<sub>Dataset simulé à but pédagogique. Élaboré avec R, tidyverse, Shiny et bslib.</sub>
