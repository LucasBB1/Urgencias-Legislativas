# =============================================================================
# 04_intensidad.R
# Intensidad del uso de urgencias por mensaje: modelos binomiales negativos
# con exposición (días en tramitación) según el período y el peso del
# oficialismo en la Cámara; probabilidad de que una urgencia sea de
# discusión inmediata.
# =============================================================================
source(file.path("R", "00_funciones.R"))
d <- readRDS(file.path(DIR_PROC, "descriptivos.rds")); pr <- d$pr; ur <- d$ur
pr <- merge(pr, PER[, .(gob = factor(gobierno, GOBIERNOS), pct_camara, pct_senado, nep_camara)], by = "gob")
pr[, `:=`(post = as.integer(post), exp_meses = pmax(dias, 1) / 30.44)]
m <- pr[tipo_proyecto != "Tratado o acuerdo internacional"]

rob <- function(mod, cl) coeftest(mod, vcov. = vcovCL(mod, cluster = cl, type = "HC0"))
nb1 <- glm.nb(n_urg ~ post + tipo_proyecto + camara_origen + offset(log(exp_meses)), data = m)
nb2 <- glm.nb(n_urg ~ pct_camara + tipo_proyecto + camara_origen + offset(log(exp_meses)), data = m)
nb3 <- glm.nb(n_urg ~ post + pct_camara + tipo_proyecto + camara_origen + offset(log(exp_meses)), data = m)
out <- rbindlist(lapply(list(nb1 = nb1, nb2 = nb2, nb3 = nb3), function(x) {
  ct <- rob(x, m$boletin); k <- rownames(ct) %in% c("post", "pct_camara")
  data.table(termino = rownames(ct)[k], irr = round(exp(ct[k, 1]), 3), ee = round(ct[k, 2], 3), p = signif(ct[k, 4], 3), n = nobs(x))
}), idcol = "modelo")
escribir(out, "04_binomial_negativa.csv")

# Probabilidad de que una urgencia sea de discusión inmediata.
ur2 <- merge(ur[!is.na(gob_urg)], PER[, .(gob_urg = factor(gobierno, GOBIERNOS), pct_camara)], by = "gob_urg")
ur2[, `:=`(inm = as.integer(tipo == "Discusión inmediata"), post = as.integer(f_ingreso >= CORTE))]
l1 <- glm(inm ~ post, family = binomial, data = ur2)
l2 <- glm(inm ~ pct_camara, family = binomial, data = ur2)
lo <- rbindlist(lapply(list(l1 = l1, l2 = l2), function(x) {
  ct <- rob(x, ur2$boletin); k <- rownames(ct) != "(Intercept)"
  data.table(termino = rownames(ct)[k], or = round(exp(ct[k, 1]), 3), ee = round(ct[k, 2], 3), p = signif(ct[k, 4], 3), n = nobs(x))
}), idcol = "modelo")
escribir(lo, "04_logit_inmediata.csv")

# Resumen por gobierno para la hipótesis del gobierno minoritario.
res <- merge(d$t1w[, .(gob = gob_urg, urgencias_por_mes = por_mes, pct_inmediata)],
             d$t2[, .(gob, urgencias_por_mensaje)], by = "gob")
res <- merge(PER[, .(gob = factor(gobierno, GOBIERNOS), coalicion, pct_camara = round(pct_camara, 1),
                     pct_senado = round(pct_senado, 1), nep_camara)], res, by = "gob")
escribir(res, "04_resumen_gobiernos.csv")
cat("Correlación oficialismo en la Cámara y urgencias por mes:", round(cor(res$pct_camara, res$urgencias_por_mes), 2), "\n")
saveRDS(list(out = out, lo = lo, res = res), file.path(DIR_PROC, "intensidad.rds"))
print(out); print(lo); print(res)
