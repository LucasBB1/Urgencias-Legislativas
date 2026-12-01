# =============================================================================
# 01_importar.R
# Lee el historial de tramitación y urgencias de los mensajes presidenciales
# (servicio web del Senado, lista de mensajes de los datos abiertos de la
# Cámara) y construye tres bases: proyectos, urgencias y trámites.
# =============================================================================
source(file.path("R", "00_funciones.R"))
j <- fromJSON(gzfile(file.path(DIR_FUE, "urgencias_mensajes_2006_2026.json.gz")), simplifyVector = FALSE)
P <- j$proyectos
cat("Mensajes con registro en el Senado:", length(P), " Sin registro:", length(j$sin_registro), "\n")
f <- function(x) as.IDate(x, format = "%d/%m/%Y")

pr <- rbindlist(lapply(P, function(p) data.table(
  boletin = p$b, titulo = p$tit, ingreso = f(p$fi), camara_origen = p$co,
  etapa = p$et, estado = p$es, urgencia_actual = p$ua)))
ur <- rbindlist(lapply(P, function(p) if (length(p$urg)) rbindlist(lapply(p$urg, function(u)
  data.table(boletin = p$b, tipo = u[[1]], f_ingreso = f(u[[2]]), camara = u[[3]], f_retiro = f(u[[4]]))))))
tr <- rbindlist(lapply(P, function(p) if (length(p$tr)) rbindlist(lapply(p$tr, function(t)
  data.table(boletin = p$b, fecha = f(t[[1]]), descripcion = t[[2]], etapa = t[[3]], camara = t[[4]])))))

# Fecha de despacho: primer oficio de ley al Ejecutivo (aprobación del Congreso).
desp <- tr[grepl("oficio de ley al ejecutivo", descripcion, ignore.case = TRUE), .(despacho = min(fecha, na.rm = TRUE)), by = boletin]
ult <- tr[, .(ultimo_tramite = max(fecha, na.rm = TRUE)), by = boletin]
pr <- merge(pr, desp, by = "boletin", all.x = TRUE)
pr <- merge(pr, ult, by = "boletin", all.x = TRUE)
pr[estado == "Publicado" & is.na(despacho), despacho := ultimo_tramite]

# Tipo de proyecto.
pr[, tipo_proyecto := fcase(
  grepl("^(Aprueba|Proyecto de acuerdo).*(tratado|acuerdo|convenio|convenci|protocolo|enmienda|memor)", titulo, ignore.case = TRUE) |
    grepl("^(Aprueba el|Aprueba la|Aprueba los|Aprueba las) ", titulo), "Tratado o acuerdo internacional",
  grepl("reforma constitucional|modifica la Constituci|Carta Fundamental", titulo, ignore.case = TRUE), "Reforma constitucional",
  grepl("presupuesto", titulo, ignore.case = TRUE) & grepl("sector p", titulo, ignore.case = TRUE), "Ley de presupuestos",
  grepl("reajust", titulo, ignore.case = TRUE), "Reajuste",
  default = "Ley")]
pr[, `:=`(gob = gobierno(ingreso), post = ingreso >= CORTE)]
pr <- pr[!is.na(gob)]   # excluye mensajes del gobierno de Lagos (enero a marzo de 2006)
pr[, fin_obs := pmin(fcoalesce(despacho, ultimo_tramite, FIN_DATOS), FIN_DATOS)]
pr[estado %in% c("En tramitación") , fin_obs := FIN_DATOS]
pr[, `:=`(evento = as.integer(!is.na(despacho) & despacho <= FIN_DATOS),
          dias = pmax(as.integer(fin_obs - ingreso), 1L))]

ur <- ur[boletin %in% pr$boletin & !is.na(f_ingreso)]
ur[, tipo := factor(fifelse(grepl("^Discusi", tipo), "Discusión inmediata", tipo), levels = names(COL_URG))]
ur[, `:=`(gob_urg = gobierno(f_ingreso), dur = as.integer(f_retiro - f_ingreso))]
setorder(ur, boletin, f_ingreso)

saveRDS(list(pr = pr, ur = ur, tr = tr[boletin %in% pr$boletin]), file.path(DIR_PROC, "base.rds"))
cat("Mensajes analizados:", nrow(pr), " Urgencias:", nrow(ur), "\n")
print(pr[, .N, by = tipo_proyecto]); print(pr[, .(n = .N, despachados = sum(evento)), by = gob])
