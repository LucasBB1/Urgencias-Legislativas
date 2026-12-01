# =============================================================================
# 00_funciones.R
# Paquetes, rutas, períodos presidenciales y funciones comunes.
# =============================================================================
suppressPackageStartupMessages({
  library(data.table); library(jsonlite); library(survival); library(ggplot2)
  library(sandwich); library(lmtest); library(scales); library(MASS)
})
DIR_FUE  <- file.path("data", "fuentes")
DIR_PROC <- file.path("data", "processed")
DIR_TAB  <- file.path("output", "tablas")
DIR_FIG  <- file.path("output", "figuras")
for (d in c(DIR_PROC, DIR_TAB, DIR_FIG)) dir.create(d, showWarnings = FALSE, recursive = TRUE)
escribir <- function(x, nombre) fwrite(x, file.path(DIR_TAB, nombre), bom = TRUE)

PER <- fread(file.path(DIR_FUE, "periodos.csv"), encoding = "UTF-8")
PER[, `:=`(inicio = as.IDate(inicio), fin = as.IDate(fin),
           pct_camara = 100 * camara_oficialismo / camara_total,
           pct_senado = 100 * senado_oficialismo / senado_total)]
GOBIERNOS <- PER$gobierno
gobierno <- function(f) {
  i <- findInterval(as.integer(f), as.integer(PER$inicio))
  factor(ifelse(i == 0, NA, PER$gobierno[pmax(i, 1)]), levels = GOBIERNOS)
}
CORTE <- as.IDate("2018-03-11")   # primer Congreso elegido con el sistema proporcional
FIN_DATOS <- as.IDate("2026-11-30")

TEMA <- theme_minimal(base_size = 11) +
  theme(panel.grid.minor = element_blank(), legend.position = "bottom", strip.text = element_text(face = "bold"))
COL_GOB <- c("Bachelet I" = "#B2182B", "Piñera I" = "#2166AC", "Bachelet II" = "#D6604D",
             "Piñera II" = "#4393C3", "Boric" = "#F4A582", "Kast" = "#92C5DE")
COL_URG <- c("Simple" = "#C6DBEF", "Suma" = "#6BAED6", "Discusión inmediata" = "#08306B")
