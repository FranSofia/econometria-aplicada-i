# =============================================================================
# Sesión 4 · Base recortada de Di Tella y Schargrodsky (2004)
# -----------------------------------------------------------------------------
# Parte de la base usada en la ayudantía 3 del curso (`base.dta`), un panel de
# 876 cuadras de Buenos Aires entre abril y diciembre de 1994.
#
# Uso (desde la carpeta raíz del repo):
#   ruta_policia <- "C:/ruta/a/base.dta"
#   source("sesiones/scripts/04-preparar-policia.R")
# =============================================================================

library(tidyverse)
library(haven)

if (!exists("ruta_policia")) stop("Defina `ruta_policia` con la ruta a base.dta.")

policia <- read_dta(ruta_policia) |>
  zap_labels() |>
  transmute(
    cuadra    = as.integer(block),
    mes       = as.integer(month),
    protegida = as.integer(sameblock),   # 1 si hay una institución judía en la cuadra
    distancia = as.integer(distance),    # cuadras hasta la institución más cercana
    robos     = as.numeric(thefts)       # robos de autos en la cuadra durante el mes
  )

dir.create("sesiones/datos-procesados", showWarnings = FALSE)
saveRDS(policia, "sesiones/datos-procesados/policia_ditella.rds", compress = "xz")
message("Base guardada: ", n_distinct(policia$cuadra), " cuadras, ", nrow(policia), " observaciones.")
