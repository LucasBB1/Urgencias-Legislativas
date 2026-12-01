# =============================================================================
# 02_descriptivos.R
# Uso de las urgencias por gobierno: intensidad, tipo, renovaciones y
# duración de la tramitación.
# =============================================================================
source(file.path("R", "00_funciones.R"))
b <- readRDS(file.path(DIR_PROC, "base.rds")); pr <- b$pr; ur <- b$ur

# Urgencias presentadas por cada gobierno (sobre cualquier mensaje), por mes de gobierno.
meses <- PER[, .(gob_urg = factor(gobierno, GOBIERNOS),
                 meses = as.numeric(pmin(fin, FIN_DATOS) - inicio) / 30.44)]
t1 <- ur[!is.na(gob_urg), .N, by = .(gob_urg, tipo)][meses, on = "gob_urg"][, por_mes := N / meses]
t1w <- dcast(t1, gob_urg + meses ~ tipo, value.var = "N", fill = 0)
t1w[, total := Simple + Suma + `Discusión inmediata`][, `:=`(por_mes = round(total / meses, 1),
     pct_inmediata = round(100 * `Discusión inmediata` / total, 1), meses = round(meses, 1))]
escribir(t1w, "02_urgencias_por_gobierno.csv")

# Urgencias por mensaje ingresado en cada gobierno.
nu <- ur[, .(n_urg = .N, n_inm = sum(tipo == "Discusión inmediata"), n_suma = sum(tipo == "Suma")), by = boletin]
pr <- merge(pr, nu, by = "boletin", all.x = TRUE)
for (v in c("n_urg", "n_inm", "n_suma")) set(pr, which(is.na(pr[[v]])), v, 0L)
t2 <- pr[, .(mensajes = .N, con_urgencia = round(100 * mean(n_urg > 0), 1),
             urgencias_por_mensaje = round(mean(n_urg), 1),
             mediana_con_urgencia = as.numeric(median(n_urg[n_urg > 0])),
             con_inmediata = round(100 * mean(n_inm > 0), 1),
             despachados = round(100 * mean(evento), 1)), by = gob][order(gob)]
escribir(t2, "02_urgencias_por_mensaje.csv")

# Renovación: urgencias presentadas el mismo día en que se retiró la anterior
# del mismo proyecto (o dentro de dos días).
setorder(ur, boletin, f_ingreso)
ur[, prev_retiro := shift(f_retiro), by = boletin]
ur[, renovacion := !is.na(prev_retiro) & as.integer(f_ingreso - prev_retiro) %between% c(0, 2)]
t3 <- ur[!is.na(gob_urg), .(urgencias = .N, pct_renovacion = round(100 * mean(renovacion), 1),
                           duracion_mediana = as.numeric(median(dur, na.rm = TRUE))), by = .(gob_urg)][order(gob_urg)]
escribir(t3, "02_renovaciones.csv")

# Cadenas: secuencias de urgencias renovadas sin interrupción sobre un mismo proyecto.
ur[, cadena := cumsum(!renovacion), by = boletin]
ca <- ur[, .(largo = .N, gob = gob_urg[1], inicio = min(f_ingreso)), by = .(boletin, cadena)]
t4 <- ca[!is.na(gob), .(cadenas = .N, largo_medio = round(mean(largo), 1),
                       pct_10_o_mas = round(100 * mean(largo >= 10), 1), max = max(largo)), by = gob][order(gob)]
escribir(t4, "02_cadenas.csv")

# Tiempo hasta el despacho (mediana de Kaplan-Meier) por gobierno de ingreso.
km <- survfit(Surv(dias, evento) ~ gob, data = pr[tipo_proyecto != "Tratado o acuerdo internacional"])
t5 <- data.table(gob = sub("gob=", "", names(km$strata)), mediana_dias = summary(km)$table[, "median"])
escribir(t5, "02_mediana_despacho.csv")

saveRDS(list(pr = pr, ur = ur, t1w = t1w, t2 = t2, t3 = t3, t4 = t4, t5 = t5), file.path(DIR_PROC, "descriptivos.rds"))
print(t1w); print(t2); print(t3); print(t4); print(t5)
