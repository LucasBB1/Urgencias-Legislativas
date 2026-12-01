# =============================================================================
# 00_descarga.R
# Descarga opcional de los datos. 1) Lista de mensajes ingresados cada año en
# los datos abiertos de la Cámara. 2) Historial de tramitación y urgencias de
# cada mensaje en el servicio de datos del Senado. El repositorio ya incluye el
# resultado en data/fuentes/urgencias_mensajes_2006_2026.json.gz.
# Requiere conexión a opendata.camara.cl y tramitacion.senado.cl.
# =============================================================================
source(file.path("R", "00_funciones.R"))
suppressPackageStartupMessages(library(xml2))
CAM <- "https://opendata.camara.cl/camaradiputados/WServices/WSLegislativo.asmx/retornarMensajesXAnno?prmAnno=%d"
SEN <- "https://tramitacion.senado.cl/wspublico/tramitacion.php?boletin=%s"
txt <- function(n, x) { e <- xml_find_first(n, x); if (is.na(e)) "" else xml_text(e) }

boletines <- unlist(lapply(2006:2026, function(a) {
  x <- xml_ns_strip(read_xml(sprintf(CAM, a)))
  sub("-.*$", "", xml_text(xml_find_all(x, "//ProyectoLey/NumeroBoletin")))
}))
proyectos <- list(); sin <- character()
for (b in boletines) {
  x <- tryCatch(read_xml(sprintf(SEN, b)), error = function(e) NULL); Sys.sleep(0.5)
  p <- if (is.null(x)) NA else xml_find_first(x, "//proyecto")
  if (is.null(x) || is.na(p)) { sin <- c(sin, b); next }
  proyectos[[length(proyectos) + 1]] <- list(
    b = txt(p, "descripcion/boletin"), tit = txt(p, "descripcion/titulo"), fi = txt(p, "descripcion/fecha_ingreso"),
    ini = txt(p, "descripcion/iniciativa"), co = txt(p, "descripcion/camara_origen"), ua = txt(p, "descripcion/urgencia_actual"),
    et = txt(p, "descripcion/etapa"), se = txt(p, "descripcion/subetapa"), es = txt(p, "descripcion/estado"),
    urg = lapply(xml_find_all(x, "//urgencias/urgencia"), function(u)
      c(txt(u, "TIPO"), txt(u, "FECHAINGRESO"), txt(u, "CAMARAINGRESO"), txt(u, "FECHARETIRO"), txt(u, "CAMARARETIRO"))),
    tr = lapply(xml_find_all(x, "//tramitacion/tramite"), function(t)
      c(txt(t, "FECHA"), substr(txt(t, "DESCRIPCIONTRAMITE"), 1, 160), txt(t, "ETAPDESCRIPCION"), txt(t, "CAMARATRAMITE"))))
}
con <- gzfile(file.path(DIR_FUE, "urgencias_mensajes_2006_2026.json.gz"), "w")
writeLines(toJSON(list(fuente = "tramitacion.senado.cl/wspublico; opendata.camara.cl", descargado = format(Sys.time()),
                       sin_registro = sin, proyectos = proyectos), auto_unbox = TRUE), con); close(con)
cat("Mensajes:", length(proyectos), " Sin registro:", length(sin), "\n")
