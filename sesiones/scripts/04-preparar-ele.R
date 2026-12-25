# =============================================================================
# Sesión 4 · Base recortada de la Encuesta Longitudinal de Empresas (ELE)
# -----------------------------------------------------------------------------
# Lee las olas 4 (2015), 5 (2017), 6 (2019) y 7 (2022) y guarda un panel de
# empresas con solo dos variables de interés: presencia de sindicato y ventas.
# Los identificadores de empresa son los ficticios que publica la encuesta.
#
# Uso (desde la carpeta raíz del repo):
#   ruta_ele <- "C:/ruta/a/las/bases"
#   source("sesiones/scripts/04-preparar-ele.R")
# =============================================================================

library(tidyverse)
library(haven)

if (!exists("ruta_ele")) stop("Defina `ruta_ele` con la carpeta de las bases ELE.")

leer_csv <- function(patron, ...) {
  archivo <- list.files(ruta_ele, pattern = patron, full.names = TRUE)
  read_delim(archivo, delim = ";", show_col_types = FALSE,
             locale = locale(encoding = "ISO-8859-1", ...))
}

# La ELE 6 viene en módulos: finanzas (c2) y recursos humanos (c3)
olas <- list(
  `2015` = read_dta(file.path(ruta_ele, "BBDD ELE4.dta")),
  `2017` = read_dta(file.path(ruta_ele, "BBDD ELE5 - Formato dta.dta")),
  `2019` = full_join(leer_csv("^c2.*ele6", decimal_mark = ","),
                     leer_csv("^c3.*ele6", decimal_mark = ","),
                     by = c("ROL_ficticio", "DV_ficticio")),
  `2022` = leer_csv("ele7")
)

# Valor de la UF con que se deflacta cada ola (los mismos de la pauta de la Tarea 3)
uf <- c(`2015` = 25629.09, `2017` = 26798.14, `2019` = 28309.94, `2022` = 35110.98)

procesar_ola <- function(datos, ola_anio) {
  datos <- zap_labels(datos)
  # En la ELE 4 las variables llevan el sufijo "_ELE4"
  names(datos) <- str_remove(tolower(names(datos)), "_ele4$")
  if (!"rol_ficticio" %in% names(datos)) datos <- rename(datos, rol_ficticio = id)

  # Número de sindicatos: i107 en las olas 4 a 6, i120 en la ola 7
  n_sindicatos <- as.numeric(if (ola_anio == "2022") datos$i120 else datos$i107)

  tibble(
    id              = as.character(datos$rol_ficticio),
    anio            = as.integer(ola_anio),
    ola             = match(ola_anio, names(uf)),
    sindicato       = as.integer(coalesce(n_sindicatos, 0) > 0),
    sindicato_falta = is.na(n_sindicatos),
    # Ventas del mismo año de la encuesta: ingresos totales (c041) menos
    # otros ingresos no operacionales (c040). Ojo: c001 es del año anterior.
    ventas_uf = (as.numeric(datos$c041) - coalesce(as.numeric(datos$c040), 0)) / uf[[ola_anio]]
  )
}

ele <- imap_dfr(olas, procesar_ola)

dir.create("sesiones/datos-procesados", showWarnings = FALSE)
saveRDS(ele, "sesiones/datos-procesados/ele_sindicatos.rds", compress = "xz")
message("Base guardada: ", nrow(ele), " observaciones de ", n_distinct(ele$id), " empresas.")
