# ===========================================================================
# CETUS · Cetacis a l'Atlàntic: observacions i context ambiental
# Preparació de dades - Part II de la pràctica
#
# Autora: Sol Aliart Vicente
# Assignatura: M2.959 - Visualització de dades (UOC)
# Data: desembre de 2026
#
# Què fa aquest script:
#   1) A partir del Darwin Core Archive del projecte CETUS (observacions de
#      cetacis des de vaixells a l'Atlàntic nord-est i la Macaronèsia),
#      construeix una taula amb una fila per posició de seguiment en esforç
#      actiu (juliol-octubre de 2023 i 2024), amb la detecció de cetacis i
#      les condicions d'observació (onatge, vent, visibilitat, pluja).
#   2) Hi afegeix el context ambiental mensual de satèl·lit: temperatura
#      superficial del mar (NOAA OISST) i clorofil·la-a (VIIRS), assignades
#      per any-mes i cel·la de graella més propera, sense interpolació.
#
# Dades d'entrada (carpeta rawdata):
#   - dwca-cetus_cetaceans-v1/event.txt, occurrence.txt,
#     extendedmeasurementorfact.txt   (CETUS via EurOBIS/GBIF, versió 2025)
#   - noaa_psl_2d74_d418_a6fb_37cf_1945_1529.nc  (SST mensual, NOAA OISST)
#   - noaa_snpp_chla_monthly_20c3_696f_cff0_U1794947857625.nc (clorofil·la-a
#     mensual, NOAA CoastWatch VIIRS)
#
# Sortida: rawdata/cetus_final.csv (una fila per posició)
#
# Reproducció: executar des de la carpeta de la pràctica (la que conté
# rawdata). Paquets: install.packages(c("readr", "dplyr", "tidyr", "ncdf4"))
# ===========================================================================

library(readr)
library(dplyr)
library(tidyr)
library(ncdf4)

carpeta <- file.path("rawdata", "dwca-cetus_cetaceans-v1")

# 1. Lectura de les tres taules CETUS (separades per tabuladors) ------------
esdev   <- read_tsv(file.path(carpeta, "event.txt"), show_col_types = FALSE)
ocurr   <- read_tsv(file.path(carpeta, "occurrence.txt"), show_col_types = FALSE)
mesures <- read_tsv(file.path(carpeta, "extendedmeasurementorfact.txt"),
                    show_col_types = FALSE)

# 2. Posicions en esforç actiu, juliol-octubre 2023 i 2024 ------------------
#    Jerarquia: ruta > viatge > transsecte > posició. Les posiciones porten
#    eventRemarks "on-effort" / "off-effort"; ens quedem amb l'esforç actiu.
posicions <- esdev %>%
  filter(type == "position", eventRemarks == "on-effort") %>%
  mutate(
    data = as.Date(eventDate),
    any  = as.integer(format(data, "%Y")),
    mes  = as.integer(format(data, "%m"))
  ) %>%
  filter((any == 2023 & mes %in% 7:10) | (any == 2024 & mes %in% 7:10))

# 3. Detecció de cetacis ----------------------------------------------------
#    occurrence.txt inclou presències I absències, i altres grups (tortugues,
#    cnidaris). Ens quedem amb mamífers presents.
ocurr_cet <- ocurr %>%
  filter(class == "Mammalia", occurrenceStatus == "present")

posicions <- posicions %>%
  mutate(deteccio = id %in% ocurr_cet$id)

# 4. Condicions d'observació: de format llarg a columnes --------------------
condicions <- mesures %>%
  filter(measurementType %in% c("Wave height", "Wind speed",
                                "Visibility", "Presence of rain")) %>%
  select(id, measurementType, measurementValue) %>%
  distinct(id, measurementType, .keep_all = TRUE) %>%
  pivot_wider(names_from = measurementType, values_from = measurementValue)

taula <- posicions %>%
  left_join(condicions, by = "id") %>%
  transmute(
    eventID, data, any, mes,
    lat = decimalLatitude, lon = decimalLongitude,
    transsect = parentEventID,
    deteccio,
    onatge      = `Wave height`,
    vent        = `Wind speed`,
    visibilitat = `Visibility`,
    pluja       = `Presence of rain`
  )

cat("== COMPROVACIONS (Part I: 2.131 posicions, 477 deteccions) ==\n")
cat("Posicions:", nrow(taula), "\n")
cat("Amb deteccio:", sum(taula$deteccio), "\n")

# 5. Context ambiental de satèl·lit -----------------------------------------
#    Per a cada posició: mateix any-mes i cel·la de graella més propera.
#    Si aquella cel·la no té dada, el valor queda buit (no es busca una
#    cel·la alternativa ni s'interpola), igual que a la Part I.

llegeix_graella <- function(fitxer_nc, variable) {
  nc   <- nc_open(file.path("rawdata", fitxer_nc))
  val  <- ncvar_get(nc, variable)
  latg <- ncvar_get(nc, "latitude")
  long <- ncvar_get(nc, "longitude")
  temps <- ncvar_get(nc, "time")
  nc_close(nc)
  # Reordenar la matriu a [temps, lat, lon] sigui quin sigui l'ordre original
  dm <- dim(val)
  ordre <- c(which(dm == length(temps)), which(dm == length(latg)),
             which(dm == length(long)))
  val <- aperm(val, ordre)
  mesos <- format(as.POSIXct(temps, origin = "1970-01-01", tz = "UTC"), "%Y-%m")
  # Longituds 0-360 -> -180/180 si cal
  if (max(long) > 180) long <- ifelse(long > 180, long - 360, long)
  list(valors = val, lat = latg, lon = long, mesos = mesos)
}

sst_g <- llegeix_graella("noaa_psl_2d74_d418_a6fb_37cf_1945_1529.nc", "sst")
chl_g <- llegeix_graella("noaa_snpp_chla_monthly_20c3_696f_cff0_U1794947857625.nc", "chlor_a")

assigna <- function(graella, any, mes, lat, lon) {
  ym <- sprintf("%04d-%02d", any, mes)
  ti <- match(ym, graella$mesos)
  if (is.na(ti)) return(NA_real_)
  i <- which.min(abs(graella$lat - lat))
  j <- which.min(abs(graella$lon - lon))
  graella$valors[ti, i, j]
}

taula <- taula %>%
  rowwise() %>%
  mutate(
    temperatura = assigna(sst_g, any, mes, lat, lon),
    clorofilla  = assigna(chl_g, any, mes, lat, lon)
  ) %>%
  ungroup()

cat("\n== SATÈL·LIT ==\n")
cat("Amb temperatura:", sum(!is.na(taula$temperatura)), "\n")
cat("Amb clorofil·la:", sum(!is.na(taula$clorofilla)), "\n")

# 6. Desar la taula definitiva ----------------------------------------------
write_csv(taula, file.path("rawdata", "cetus_final.csv"))
cat("\nTaula definitiva desada a:", file.path("rawdata", "cetus_final.csv"), "\n")



