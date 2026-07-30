options(repos = c(CRAN = "https://cloud.r-project.org"))
pkgs <- c("tidyverse", "shiny", "bslib", "thematic", "DT", "plotly",
          "scales", "janitor", "shinyWidgets", "rmarkdown", "knitr",
          "RColorBrewer", "lubridate", "shinycssloaders")
to_install <- pkgs[!pkgs %in% installed.packages()[,"Package"]]
if (length(to_install) > 0) {
  install.packages(to_install, dependencies = TRUE)
}
cat("DONE INSTALLING\n")
installed <- pkgs %in% installed.packages()[,"Package"]
names(installed) <- pkgs
print(installed)
