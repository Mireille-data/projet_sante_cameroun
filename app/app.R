# ============================================================
# app.R -- Dashboard "Sante Publique Cameroun"
# Etape 8 du workflow : interface interactive avec Shiny.
# Charte graphique sante : bleu medical / blanc, statuts reserves.
# (le theme et les couleurs sont dans R/theme.R, auto-charge par Shiny)
# ============================================================

suppressPackageStartupMessages({
  library(shiny)
  library(bslib)
  library(bsicons)
  library(tidyverse)
  library(plotly)
  library(DT)
  library(scales)
  library(shinycssloaders)
})

df <- readRDS("data/sante_cameroun_transformed.rds")

# ------------------------------------------------------------
# Theme bslib -- charte graphique sante publique
# ------------------------------------------------------------
app_theme <- bs_theme(
  version      = 5,
  bg           = brand$bg_page,
  fg           = brand$ink,
  primary      = brand$teal,
  secondary    = brand$navy,
  success      = status$good,
  warning      = status$warning,
  danger       = status$critical,
  info         = categorical[["blue"]],
  base_font    = "system-ui, -apple-system, 'Segoe UI', Roboto, sans-serif",
  heading_font = "system-ui, -apple-system, 'Segoe UI', Roboto, sans-serif",
  "navbar-bg"  = brand$navy,
  "card-border-radius" = "0.75rem",
  "card-box-shadow"    = "0 1px 3px rgba(11,11,11,0.08)"
) %>%
  bs_add_rules(sprintf("
    body { background-color: %s; }
    .navbar-brand { font-weight: 700; letter-spacing: 0.2px; }
    .navbar .navbar-nav .nav-link { color: rgba(255,255,255,0.85) !important; }
    .navbar .navbar-nav .nav-link.active { color: #ffffff !important; font-weight: 600; }
    .bslib-value-box .value-box-title { font-size: 0.78rem; text-transform: uppercase; letter-spacing: 0.2px; opacity: 0.9; white-space: nowrap; }
    .bslib-value-box .value-box-value { font-weight: 700; }
    .card { border: 1px solid rgba(11,11,11,0.06); }
    .card-header { background-color: %s; color: %s; font-weight: 600; border-top-left-radius: 0.75rem; border-top-right-radius: 0.75rem; }
    #sidebar { background-color: %s; }
    .form-select, .form-control { border-radius: 0.5rem; }
    .irs--shiny .irs-bar { background: %s; border-color: %s; }
    footer.app-footer { color: %s; font-size: 0.8rem; padding: 18px 6px; }
  ", brand$bg_page, brand$teal_light, brand$navy, brand$bg_card, brand$teal, brand$teal, brand$ink_muted))

# ------------------------------------------------------------
# Helpers
# ------------------------------------------------------------
regions_choices    <- sort(unique(df$region[df$region != "Non renseigné"]))
diag_choices       <- sort(unique(df$diagnosis[df$diagnosis != "Non renseigné"]))
type_choices       <- sort(unique(df$consultation_type))
insurance_choices  <- sort(unique(df$insurance_status[df$insurance_status != "Non renseigné"]))
date_min <- min(df$consultation_date); date_max <- max(df$consultation_date)

plotly_clean <- function(p, legend = TRUE) {
  p %>%
    layout(
      font = list(family = "system-ui, -apple-system, 'Segoe UI', sans-serif", color = brand$ink_soft),
      paper_bgcolor = brand$bg_card, plot_bgcolor = brand$bg_card,
      margin = list(t = 40),
      showlegend = legend,
      legend = list(orientation = "h", y = 1.12, x = 0)
    ) %>%
    config(displaylogo = FALSE, modeBarButtonsToRemove = c(
      "select2d", "lasso2d", "autoScale2d", "toggleSpikelines",
      "hoverCompareCartesian", "hoverClosestCartesian"
    ))
}

kpi_card <- function(title, value, subtitle = NULL, icon_name = "clipboard2-pulse", color = "primary") {
  value_box(
    title = title,
    value = value,
    subtitle,
    showcase = bs_icon(icon_name),
    theme = value_box_theme(bg = switch(color,
      primary = brand$teal, navy = brand$navy, good = status$good,
      warning = status$warning, critical = status$critical, brand$teal
    ), fg = "#FFFFFF"),
    full_screen = FALSE
  )
}

# ============================================================
# UI
# ============================================================
ui <- page_navbar(
  title = tagList(bs_icon("heart-pulse-fill"), " Santé Publique Cameroun"),
  theme = app_theme,
  fillable = TRUE,
  sidebar = sidebar(
    id = "sidebar", width = 300, open = "open",
    title = tagList(bs_icon("funnel-fill"), " Filtres"),
    dateRangeInput("filtre_dates", "Période",
                    start = date_min, end = date_max,
                    min = date_min, max = date_max,
                    language = "fr", format = "dd/mm/yyyy"),
    selectizeInput("filtre_region", "Région", choices = regions_choices,
                    selected = regions_choices, multiple = TRUE,
                    options = list(plugins = list("remove_button"))),
    selectizeInput("filtre_diagnostic", "Diagnostic", choices = diag_choices,
                    selected = diag_choices, multiple = TRUE,
                    options = list(plugins = list("remove_button"))),
    selectizeInput("filtre_type", "Type de consultation", choices = type_choices,
                    selected = type_choices, multiple = TRUE,
                    options = list(plugins = list("remove_button"))),
    selectizeInput("filtre_assurance", "Statut assurance", choices = insurance_choices,
                    selected = insurance_choices, multiple = TRUE,
                    options = list(plugins = list("remove_button"))),
    hr(),
    actionButton("reset_filtres", "Réinitialiser les filtres",
                 icon = icon("rotate-left"), class = "btn-outline-secondary btn-sm w-100"),
    hr(),
    div(style = sprintf("color:%s; font-size:0.78rem;", brand$ink_muted),
        "Données de consultations en centres de santé -- 2025.",
        br(), "Source : Ministère de la Santé (dataset simulé).")
  ),

  nav_panel(
    title = "Vue d'ensemble", icon = bs_icon("speedometer2"),
    layout_columns(
      fill = FALSE, col_widths = c(3, 3, 3, 3),
      uiOutput("kpi_total"), uiOutput("kpi_cout"),
      uiOutput("kpi_rupture"), uiOutput("kpi_assurance")
    ),
    layout_columns(
      col_widths = c(7, 5),
      card(full_screen = TRUE,
        card_header("Évolution mensuelle des consultations"),
        withSpinner(plotlyOutput("plot_tendance", height = "360px"), color = brand$teal, type = 6)
      ),
      card(full_screen = TRUE,
        card_header("Répartition par catégorie clinique"),
        withSpinner(plotlyOutput("plot_categorie", height = "360px"), color = brand$teal, type = 6)
      )
    ),
    layout_columns(
      col_widths = c(6, 6),
      card(full_screen = TRUE,
        card_header("Consultations par région"),
        withSpinner(plotlyOutput("plot_region", height = "380px"), color = brand$teal, type = 6)
      ),
      card(full_screen = TRUE,
        card_header("Consultations par type"),
        withSpinner(plotlyOutput("plot_type", height = "380px"), color = brand$teal, type = 6)
      )
    )
  ),

  nav_panel(
    title = "Diagnostics", icon = bs_icon("clipboard2-pulse"),
    layout_columns(
      col_widths = c(6, 6),
      card(full_screen = TRUE,
        card_header("Fréquence des diagnostics et coût moyen"),
        withSpinner(plotlyOutput("plot_diag_freq", height = "420px"), color = brand$teal, type = 6)
      ),
      card(full_screen = TRUE,
        card_header("Coût moyen par diagnostic"),
        withSpinner(plotlyOutput("plot_diag_cout", height = "420px"), color = brand$teal, type = 6)
      )
    ),
    card(
      card_header("Détail par diagnostic"),
      withSpinner(DTOutput("table_diagnostic"), color = brand$teal, type = 6)
    )
  ),

  nav_panel(
    title = "Démographie", icon = bs_icon("people-fill"),
    layout_columns(
      col_widths = c(7, 5),
      card(full_screen = TRUE,
        card_header("Pyramide des âges par genre"),
        withSpinner(plotlyOutput("plot_pyramide", height = "420px"), color = brand$teal, type = 6)
      ),
      card(full_screen = TRUE,
        card_header("Répartition par genre"),
        withSpinner(plotlyOutput("plot_genre", height = "420px"), color = brand$teal, type = 6)
      )
    )
  ),

  nav_panel(
    title = "Accès aux soins", icon = bs_icon("shield-plus"),
    layout_columns(
      col_widths = c(6, 6),
      card(full_screen = TRUE,
        card_header("Taux de rupture de stock par région"),
        withSpinner(plotlyOutput("plot_rupture", height = "400px"), color = brand$teal, type = 6)
      ),
      card(full_screen = TRUE,
        card_header("Coût moyen : assurés vs non assurés"),
        withSpinner(plotlyOutput("plot_assurance", height = "400px"), color = brand$teal, type = 6)
      )
    ),
    card(
      card_header("Établissements les plus exposés aux ruptures (≥ 20 consultations)"),
      withSpinner(DTOutput("table_etablissements"), color = brand$teal, type = 6)
    )
  ),

  nav_panel(
    title = "Données", icon = bs_icon("table"),
    card(
      card_header(
        div(class = "d-flex justify-content-between align-items-center",
          span("Table des consultations (filtrée)"),
          downloadButton("download_data", "Télécharger CSV", class = "btn-sm btn-outline-primary")
        )
      ),
      withSpinner(DTOutput("table_donnees"), color = brand$teal, type = 6)
    )
  ),

  nav_spacer(),
  nav_item(tags$span(class = "navbar-text", style = "color:rgba(255,255,255,0.75); font-size:0.8rem;",
                      "Dashboard analytique -- Analyste Junior, Santé Publique"))
)

# ============================================================
# SERVER
# ============================================================
server <- function(input, output, session) {

  observeEvent(input$reset_filtres, {
    updateDateRangeInput(session, "filtre_dates", start = date_min, end = date_max)
    updateSelectizeInput(session, "filtre_region", selected = regions_choices)
    updateSelectizeInput(session, "filtre_diagnostic", selected = diag_choices)
    updateSelectizeInput(session, "filtre_type", selected = type_choices)
    updateSelectizeInput(session, "filtre_assurance", selected = insurance_choices)
  })

  filtered <- reactive({
    req(input$filtre_dates)
    df %>%
      filter(
        consultation_date >= input$filtre_dates[1],
        consultation_date <= input$filtre_dates[2],
        region %in% input$filtre_region,
        diagnosis %in% input$filtre_diagnostic,
        consultation_type %in% input$filtre_type,
        insurance_status %in% input$filtre_assurance
      )
  })

  # ---- KPI value boxes ---------------------------------------------
  output$kpi_total <- renderUI({
    kpi_card("Consultations", comma(nrow(filtered())), "Sur la période filtrée",
             "clipboard2-pulse", "navy")
  })
  output$kpi_cout <- renderUI({
    d <- filtered()
    kpi_card("Coût moyen", dollar(mean(d$treatment_cost), accuracy = 0.1),
              paste("Médiane :", dollar(median(d$treatment_cost), accuracy = 0.1)),
              "currency-dollar", "primary")
  })
  output$kpi_rupture <- renderUI({
    d <- filtered()
    taux <- if (nrow(d) > 0) mean(d$rupture_stock) else 0
    coul <- if (taux > 0.20) "critical" else if (taux > 0.15) "warning" else "good"
    kpi_card("Rupture de stock", percent(taux, accuracy = 0.1),
              "Médicament indisponible", "exclamation-triangle-fill", coul)
  })
  output$kpi_assurance <- renderUI({
    d <- filtered()
    taux <- if (nrow(d) > 0) mean(d$assure) else 0
    kpi_card("Assurance", percent(taux, accuracy = 0.1),
              "Patients assurés", "shield-check", "good")
  })

  # ---- Vue d'ensemble -------------------------------------------------
  output$plot_tendance <- renderPlotly({
    d <- filtered() %>% count(mois_num, mois)
    p <- ggplot(d, aes(mois, n, group = 1,
                       text = paste0(mois, "<br>Consultations : ", comma(n)))) +
      geom_line(colour = brand$teal, linewidth = 1) +
      geom_point(colour = brand$navy, size = 2) +
      scale_y_continuous(labels = comma, expand = expansion(mult = c(0.05, 0.15))) +
      labs(x = NULL, y = "Consultations") +
      theme_sante() + theme(axis.text.x = element_text(angle = 40, hjust = 1))
    ggplotly(p, tooltip = "text") %>% plotly_clean(legend = FALSE)
  })

  output$plot_categorie <- renderPlotly({
    d <- filtered() %>%
      filter(categorie_diagnostic != "Non renseigné") %>%
      count(categorie_diagnostic) %>%
      mutate(pct = n / sum(n))
    plot_ly(d, labels = ~categorie_diagnostic, values = ~n, type = "pie", hole = 0.55,
            marker = list(colors = sante_palette(3), line = list(color = brand$bg_card, width = 2)),
            textinfo = "label+percent", textfont = list(color = "white", size = 13),
            hovertemplate = "%{label}: %{value} consultations (%{percent})<extra></extra>") %>%
      plotly_clean(legend = TRUE)
  })

  output$plot_region <- renderPlotly({
    d <- filtered() %>% filter(region != "Non renseigné") %>% count(region) %>%
      mutate(region = fct_reorder(region, n))
    p <- ggplot(d, aes(n, region, text = paste0(region, "<br>Consultations : ", comma(n)))) +
      geom_col(fill = brand$teal, width = 0.7) +
      scale_x_continuous(labels = comma, expand = expansion(mult = c(0, 0.12))) +
      labs(x = "Consultations", y = NULL) + theme_sante()
    ggplotly(p, tooltip = "text") %>% plotly_clean(legend = FALSE)
  })

  output$plot_type <- renderPlotly({
    d <- filtered() %>% count(consultation_type) %>%
      mutate(consultation_type = fct_reorder(consultation_type, n))
    p <- ggplot(d, aes(n, consultation_type, text = paste0(consultation_type, "<br>Consultations : ", comma(n)))) +
      geom_col(fill = categorical[["aqua"]], width = 0.65) +
      scale_x_continuous(labels = comma, expand = expansion(mult = c(0, 0.12))) +
      labs(x = "Consultations", y = NULL) + theme_sante()
    ggplotly(p, tooltip = "text") %>% plotly_clean(legend = FALSE)
  })

  # ---- Diagnostics ------------------------------------------------------
  output$plot_diag_freq <- renderPlotly({
    d <- filtered() %>% filter(diagnosis != "Non renseigné") %>%
      group_by(diagnosis) %>% summarise(n = n(), cout_moyen = mean(treatment_cost)) %>%
      mutate(diagnosis = fct_reorder(diagnosis, n))
    p <- ggplot(d, aes(n, diagnosis, fill = cout_moyen,
                       text = paste0(diagnosis, "<br>Consultations : ", comma(n),
                                     "<br>Coût moyen : ", dollar(cout_moyen, accuracy = 0.1)))) +
      geom_col(width = 0.7) +
      scale_fill_gradientn(colours = sequential_blue, name = "Coût moyen ($)") +
      scale_x_continuous(labels = comma, expand = expansion(mult = c(0, 0.12))) +
      labs(x = "Consultations", y = NULL) + theme_sante()
    ggplotly(p, tooltip = "text") %>% plotly_clean(legend = FALSE)
  })

  output$plot_diag_cout <- renderPlotly({
    d <- filtered() %>% filter(diagnosis != "Non renseigné") %>%
      group_by(diagnosis) %>% summarise(cout_moyen = mean(treatment_cost)) %>%
      mutate(diagnosis = fct_reorder(diagnosis, cout_moyen))
    p <- ggplot(d, aes(cout_moyen, diagnosis, text = paste0(diagnosis, "<br>Coût moyen : ", dollar(cout_moyen, accuracy = 0.1)))) +
      geom_col(fill = brand$navy, width = 0.7) +
      scale_x_continuous(labels = dollar, expand = expansion(mult = c(0, 0.12))) +
      labs(x = "Coût moyen ($)", y = NULL) + theme_sante()
    ggplotly(p, tooltip = "text") %>% plotly_clean(legend = FALSE)
  })

  output$table_diagnostic <- renderDT({
    d <- filtered() %>% filter(diagnosis != "Non renseigné") %>%
      group_by(diagnosis) %>%
      summarise(
        Consultations = n(),
        `Âge moyen` = round(mean(patient_age), 1),
        `Coût moyen ($)` = round(mean(treatment_cost), 2),
        `Taux de rupture` = percent(mean(rupture_stock), accuracy = 0.1),
        .groups = "drop"
      ) %>% arrange(desc(Consultations)) %>% rename(Diagnostic = diagnosis)
    datatable(d, rownames = FALSE, options = list(pageLength = 9, dom = "tip"),
              class = "stripe hover")
  })

  # ---- Demographie --------------------------------------------------------
  output$plot_pyramide <- renderPlotly({
    d <- filtered() %>% filter(gender %in% c("Male", "Female")) %>%
      count(tranche_age, gender) %>%
      mutate(n_signed = if_else(gender == "Male", -n, n))
    p <- ggplot(d, aes(tranche_age, n_signed, fill = gender,
                       text = paste0(gender, " -- ", tranche_age, "<br>Patients : ", comma(n)))) +
      geom_col(width = 0.7) + coord_flip() +
      scale_y_continuous(labels = function(x) comma(abs(x))) +
      scale_fill_manual(values = c(Male = categorical[["blue"]], Female = categorical[["magenta"]]), name = NULL) +
      labs(x = NULL, y = "Nombre de patients") + theme_sante()
    ggplotly(p, tooltip = "text") %>% plotly_clean(legend = TRUE)
  })

  output$plot_genre <- renderPlotly({
    d <- filtered() %>% filter(gender != "Non renseigné") %>% count(gender) %>% mutate(pct = n / sum(n))
    plot_ly(d, labels = ~gender, values = ~n, type = "pie", hole = 0.55,
            marker = list(colors = c(categorical[["blue"]], categorical[["magenta"]]),
                          line = list(color = brand$bg_card, width = 2)),
            textinfo = "label+percent", textfont = list(color = "white", size = 13),
            hovertemplate = "%{label}: %{value} patients (%{percent})<extra></extra>") %>%
      plotly_clean(legend = TRUE)
  })

  # ---- Acces aux soins ------------------------------------------------------
  output$plot_rupture <- renderPlotly({
    d <- filtered() %>% filter(region != "Non renseigné") %>%
      group_by(region) %>% summarise(taux = mean(rupture_stock)) %>%
      mutate(region = fct_reorder(region, taux))
    p <- ggplot(d, aes(taux, region, text = paste0(region, "<br>Taux de rupture : ", percent(taux, accuracy = 0.1)))) +
      geom_col(fill = status$critical, width = 0.7) +
      scale_x_continuous(labels = percent, expand = expansion(mult = c(0, 0.12))) +
      labs(x = "Taux de rupture", y = NULL) + theme_sante()
    ggplotly(p, tooltip = "text") %>% plotly_clean(legend = FALSE)
  })

  output$plot_assurance <- renderPlotly({
    d <- filtered() %>% filter(insurance_status != "Non renseigné") %>%
      group_by(insurance_status) %>% summarise(cout_moyen = mean(treatment_cost))
    p <- ggplot(d, aes(insurance_status, cout_moyen, fill = insurance_status,
                       text = paste0(insurance_status, "<br>Coût moyen : ", dollar(cout_moyen, accuracy = 0.1)))) +
      geom_col(width = 0.55) +
      scale_fill_manual(values = c(Insured = status$good, Uninsured = status$critical), guide = "none") +
      scale_y_continuous(expand = expansion(mult = c(0, 0.15))) +
      labs(x = NULL, y = "Coût moyen ($)") + theme_sante()
    ggplotly(p, tooltip = "text") %>% plotly_clean(legend = FALSE)
  })

  output$table_etablissements <- renderDT({
    d <- filtered() %>%
      group_by(region, district, facility_name) %>%
      summarise(Consultations = n(), taux = mean(rupture_stock), .groups = "drop") %>%
      filter(Consultations >= 20) %>%
      arrange(desc(taux)) %>%
      transmute(`Région` = region, District = district, `Établissement` = facility_name,
                Consultations, `Taux de rupture` = percent(taux, accuracy = 0.1))
    datatable(d, rownames = FALSE, options = list(pageLength = 10, dom = "tip"), class = "stripe hover")
  })

  # ---- Donnees -------------------------------------------------------------
  output$table_donnees <- renderDT({
    d <- filtered() %>%
      transmute(
        `ID Patient` = patient_id, Date = format(consultation_date, "%d/%m/%Y"),
        `Région` = region, District = district, `Établissement` = facility_name,
        `Âge` = patient_age, Genre = gender, Diagnostic = diagnosis,
        `Coût ($)` = round(treatment_cost, 2), `Médicament` = medication_available,
        `Type consultation` = consultation_type, Assurance = insurance_status
      )
    datatable(d, rownames = FALSE, filter = "top",
              options = list(pageLength = 15, scrollX = TRUE), class = "stripe hover")
  })

  output$download_data <- downloadHandler(
    filename = function() paste0("consultations_sante_cameroun_", Sys.Date(), ".csv"),
    content = function(file) write_csv(filtered(), file)
  )
}

shinyApp(ui, server)
