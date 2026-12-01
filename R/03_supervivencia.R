# =============================================================================
# 03_supervivencia.R
# Modelos de Cox con urgencias que cambian en el tiempo. Cada mensaje se
# divide en intervalos según la urgencia vigente (ninguna, simple, suma o
# discusión inmediata), el gobierno en funciones y el número acumulado de
# urgencias recibidas. El evento es el despacho al Ejecutivo.
# =============================================================================
source(file.path("R", "00_funciones.R"))
d <- readRDS(file.path(DIR_PROC, "descriptivos.rds")); pr <- d$pr; ur <- copy(d$ur)
ur[is.na(f_retiro), f_retiro := FIN_DATOS]
niv <- c("Ninguna", "Simple", "Suma", "Discusión inmediata")

# Puntos de corte: ingreso, inicio y retiro de cada urgencia, cambios de
# gobierno y fin de la observación.
cortes_gob <- as.integer(PER$inicio)
episodios <- rbindlist(lapply(split(pr, by = "boletin"), function(p) {
  u <- ur[boletin == p$boletin]
  t0 <- as.integer(p$ingreso); t1 <- as.integer(p$fin_obs)
  if (t1 <= t0) t1 <- t0 + 1L
  pts <- sort(unique(c(t0, t1, as.integer(u$f_ingreso), as.integer(u$f_retiro), cortes_gob)))
  pts <- pts[pts >= t0 & pts <= t1]
  if (length(pts) < 2) return(NULL)
  a <- head(pts, -1); z <- tail(pts, -1)
  act <- vapply(a, function(x) {
    v <- u[as.integer(f_ingreso) <= x & as.integer(f_retiro) > x, as.integer(tipo)]
    if (length(v)) max(v) + 1L else 1L }, integer(1))
  acum <- vapply(a, function(x) sum(as.integer(u$f_ingreso) <= x), integer(1))
  data.table(boletin = p$boletin, tstart = a - t0, tstop = z - t0, urg = factor(niv[act], levels = niv),
             acum = acum, gob_t = gobierno(as.IDate(a)), evento = as.integer(z == t1 & p$evento == 1))
}))
episodios <- merge(episodios, pr[, .(boletin, tipo_proyecto, camara_origen, gob, ingreso)], by = "boletin")
episodios[, `:=`(post_t = as.integer(gob_t %in% c("Piñera II", "Boric", "Kast")),
                 urg_activa = as.integer(urg != "Ninguna"),
                 acum_c = cut(acum, c(-1, 0, 3, 9, Inf), labels = c("0", "1 a 3", "4 a 9", "10 o más")))]
episodios <- merge(episodios, PER[, .(gob_t = factor(gobierno, GOBIERNOS), pct_camara, pct_senado)], by = "gob_t")
saveRDS(episodios, file.path(DIR_PROC, "episodios.rds"))
cat("Intervalos:", nrow(episodios), " Eventos:", sum(episodios$evento), "\n")

base <- episodios[tipo_proyecto != "Tratado o acuerdo internacional"]
ctl <- "+ tipo_proyecto + camara_origen"
modelos <- list(
  c1 = coxph(as.formula(paste("Surv(tstart, tstop, evento) ~ urg", ctl, "+ strata(gob_t) + cluster(boletin)")), data = base),
  c2 = coxph(as.formula(paste("Surv(tstart, tstop, evento) ~ urg * post_t", ctl, "+ cluster(boletin)")), data = base),
  c3 = coxph(as.formula(paste("Surv(tstart, tstop, evento) ~ urg_activa * post_t", ctl, "+ cluster(boletin)")), data = base),
  c4 = coxph(as.formula(paste("Surv(tstart, tstop, evento) ~ urg + acum_c", ctl, "+ strata(gob_t) + cluster(boletin)")), data = base),
  c5 = coxph(as.formula(paste("Surv(tstart, tstop, evento) ~ urg_activa * gob_t", ctl, "+ cluster(boletin)")), data = base),
  c6 = coxph(as.formula(paste("Surv(tstart, tstop, evento) ~ urg_activa * post_t", ctl, "+ cluster(boletin)")), data = episodios)
)
tab <- rbindlist(lapply(names(modelos), function(k) {
  s <- summary(modelos[[k]])$coefficients
  data.table(modelo = k, termino = rownames(s), hr = round(exp(s[, "coef"]), 3),
             ee_robusto = round(s[, "robust se"], 3), p = signif(s[, "Pr(>|z|)"], 3),
             n = modelos[[k]]$n, eventos = modelos[[k]]$nevent)
}))
escribir(tab, "03_cox.csv")

# Razón de riesgos de tener una urgencia vigente en cada gobierno (modelo c5).
m5 <- modelos$c5; b <- coef(m5); V <- vcov(m5)
hr_gob <- rbindlist(lapply(GOBIERNOS, function(g) {
  w <- c(urg_activa = 1); k <- paste0("urg_activa:gob_t", g)
  if (k %in% names(b)) w[k] <- 1
  est <- sum(b[names(w)]); se <- sqrt(drop(t(w) %*% V[names(w), names(w)] %*% w))
  data.table(gobierno = g, hr = exp(est), li = exp(est - 1.96 * se), ls = exp(est + 1.96 * se))
}))
escribir(hr_gob[, lapply(.SD, function(x) if (is.numeric(x)) round(x, 3) else x)], "03_hr_urgencia_gobierno.csv")

# Razón de riesgos de cada tipo de urgencia antes y después de 2018 (modelo c2).
m2 <- modelos$c2; b <- coef(m2); V <- vcov(m2)
hr_tipo <- rbindlist(lapply(niv[-1], function(t) rbindlist(lapply(0:1, function(po) {
  w <- setNames(1, paste0("urg", t)); if (po == 1) w[paste0("urg", t, ":post_t")] <- 1
  est <- sum(b[names(w)]); se <- sqrt(drop(t(w) %*% V[names(w), names(w)] %*% w))
  data.table(tipo = t, periodo = ifelse(po == 1, "2018–2026", "2006–2018"), hr = exp(est),
             li = exp(est - 1.96 * se), ls = exp(est + 1.96 * se))
}))))
escribir(hr_tipo[, lapply(.SD, function(x) if (is.numeric(x)) round(x, 3) else x)], "03_hr_tipo_periodo.csv")

# Proporcionalidad de riesgos (test de Schoenfeld) del modelo principal.
zp <- cox.zph(modelos$c3)
escribir(data.table(termino = rownames(zp$table), chisq = round(zp$table[, 1], 2), p = signif(zp$table[, 3], 3)), "03_schoenfeld.csv")
saveRDS(list(tab = tab, hr_gob = hr_gob, hr_tipo = hr_tipo), file.path(DIR_PROC, "cox.rds"))
print(tab[!grepl("tipo_proyecto|camara", termino)]); print(hr_gob); print(hr_tipo); print(zp)
