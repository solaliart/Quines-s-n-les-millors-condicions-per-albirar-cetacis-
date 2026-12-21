# ===========================================================================
# CETUS · Cetacis a l'Atlàntic: observacions i context ambiental
# Taules per als gràfics de la visualització (Flourish) - Part II
#
# Autora: Sol Aliart Vicente
# Assignatura: M2.959 - Visualització de dades (UOC)
# Data: desembre de 2026
#
# Què fa: llegeix rawdata/cetus_final.csv (generat per
# preparacio_dades_cetus.R) i escriu a la carpeta flourish/ un CSV per cada
# gràfic de la història: mapa, temperatura, clorofil·la, estat de la mar,
# vent i mesos. Cada taula porta el nombre de posicions, les deteccions i
# la taxa de detecció (% de posicions amb detecció).
# ===========================================================================

library(readr)
library(dplyr)

taula <- read_csv(file.path("rawdata", "cetus_final.csv"),
                  show_col_types = FALSE)
dir.create("flourish", showWarnings = FALSE)

# Funció: resumeix la taxa de detecció per intervals d'una variable --------
per_intervals <- function(df, variable, punts_tall) {
  df %>%
    filter(!is.na(.data[[variable]])) %>%
    mutate(interval = cut(.data[[variable]], breaks = punts_tall,
                          right = FALSE, include.lowest = TRUE)) %>%
    group_by(interval) %>%
    summarise(
      posicions  = n(),
      deteccions = sum(deteccio),
      taxa_deteccio = round(mean(deteccio) * 100, 1),
      .groups = "drop"
    )
}

# 1. Mapa: totes les posicions amb el seu resultat --------------------------
taula %>%
  transmute(lat, lon,
            resultat = if_else(deteccio, "Amb detecció", "Sense detecció")) %>%
  write_csv(file.path("flourish", "mapa.csv"))

# 2. Temperatura superficial del mar ----------------------------------------
taula %>%
  per_intervals("temperatura", c(18, 20, 21, 22, 23, 24, 25, 26)) %>%
  write_csv(file.path("flourish", "temperatura.csv"))

# 3. Clorofil·la-a -----------------------------------------------------------
taula %>%
  per_intervals("clorofilla", c(0, 0.5, 1, 2, 3, 5, 50)) %>%
  write_csv(file.path("flourish", "clorofilla.csv"))

# 4. Estat de la mar i 5. Vent (valors del dataset, codis propis) -----------
taula %>%
  filter(!is.na(onatge), onatge != "NA") %>%
  mutate(onatge = as.numeric(onatge)) %>%
  group_by(onatge) %>%
  summarise(posicions = n(), deteccions = sum(deteccio),
            taxa_deteccio = round(mean(deteccio) * 100, 1), .groups = "drop") %>%
  write_csv(file.path("flourish", "onatge.csv"))

taula %>%
  filter(!is.na(vent), vent != "NA") %>%
  mutate(vent = as.numeric(vent)) %>%
  group_by(vent) %>%
  summarise(posicions = n(), deteccions = sum(deteccio),
            taxa_deteccio = round(mean(deteccio) * 100, 1), .groups = "drop") %>%
  write_csv(file.path("flourish", "vent.csv"))

# 6. Mesos (context estacional) ----------------------------------------------
taula %>%
  mutate(mes_any = sprintf("%02d/%d", mes, any)) %>%
  group_by(mes_any) %>%
  summarise(posicions = n(), deteccions = sum(deteccio),
            taxa_deteccio = round(mean(deteccio) * 100, 1), .groups = "drop") %>%
  write_csv(file.path("flourish", "mesos.csv"))

cat("CSVs creats a la carpeta flourish/:\n")
print(list.files("flourish"))

