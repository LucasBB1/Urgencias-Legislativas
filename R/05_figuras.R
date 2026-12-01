# =============================================================================
# 05_figuras.R
# Figuras del documento.
# =============================================================================
source(file.path("R", "00_funciones.R"))
d <- readRDS(file.path(DIR_PROC, "descriptivos.rds")); cx <- readRDS(file.path(DIR_PROC, "cox.rds"))
it <- readRDS(file.path(DIR_PROC, "intensidad.rds"))
guardar <- function(p, f, w = 7, h = 4.2) ggsave(file.path(DIR_FIG, f), p, width = w, height = h, dpi = 300, bg = "white")

# Figura 1. Urgencias presentadas por mes de gobierno, por tipo.
f1 <- melt(d$t1w[, .(gob = gob_urg, meses, Simple, Suma, `Discusión inmediata`)], id.vars = c("gob", "meses"),
           variable.name = "tipo", value.name = "n")[, por_mes := n / meses]
f1[, tipo := factor(tipo, rev(names(COL_URG)))]
p1 <- ggplot(f1, aes(gob, por_mes, fill = tipo)) + geom_col(width = 0.7, colour = "white", linewidth = 0.4) +
  scale_fill_manual(values = COL_URG, name = NULL, breaks = names(COL_URG)) +
  labs(x = NULL, y = "Urgencias por mes de gobierno") + TEMA
guardar(p1, "fig1_urgencias_por_mes.png")

# Figura 2. Curvas de Kaplan-Meier: proporción de mensajes aún no despachados.
pr <- d$pr[tipo_proyecto != "Tratado o acuerdo internacional"]
km <- survfit(Surv(dias, evento) ~ gob, data = pr)
kd <- data.table(t = km$time, s = km$surv, gob = rep(sub("gob=", "", names(km$strata)), km$strata))
kd <- rbind(data.table(t = 0, s = 1, gob = unique(kd$gob)), kd)[, gob := factor(gob, GOBIERNOS)]
p2 <- ggplot(kd[t <= 1500], aes(t / 30.44, s, colour = gob)) + geom_step(linewidth = 0.8) +
  scale_colour_manual(values = COL_GOB, name = NULL) + scale_y_continuous(labels = label_percent()) +
  labs(x = "Meses desde el ingreso", y = "Mensajes aún no despachados") + TEMA + guides(colour = guide_legend(nrow = 1))
guardar(p2, "fig2_kaplan_meier.png")

# Figura 3. Razón de riesgos de despacho con una urgencia vigente, por gobierno.
hg <- copy(cx$hr_gob)[, gobierno := factor(gobierno, GOBIERNOS)]
p3 <- ggplot(hg, aes(gobierno, hr, colour = gobierno)) + geom_hline(yintercept = 1, linetype = "dashed", colour = "grey60") +
  geom_pointrange(aes(ymin = li, ymax = ls), size = 0.45, linewidth = 0.7) +
  scale_y_log10() + scale_colour_manual(values = COL_GOB, guide = "none") +
  labs(x = NULL, y = "Razón de riesgos (escala logarítmica)") + TEMA
guardar(p3, "fig3_hr_urgencia_gobierno.png")

# Figura 4. Peso del oficialismo en la Cámara y urgencias por mes de gobierno.
r <- copy(it$res)[, vj := fifelse(gob == "Kast", 2, -1)]
p4 <- ggplot(r, aes(pct_camara, urgencias_por_mes, colour = gob, label = gob)) +
  geom_vline(xintercept = 50, linetype = "dashed", colour = "grey60") + geom_point(size = 3) +
  geom_text(aes(vjust = vj), size = 3.3, show.legend = FALSE) +
  scale_colour_manual(values = COL_GOB, guide = "none") + scale_x_continuous(limits = c(40, 58)) +
  scale_y_continuous(limits = c(30, 135)) +
  labs(x = "Escaños del oficialismo en la Cámara al inicio del período (%)", y = "Urgencias por mes de gobierno") + TEMA
guardar(p4, "fig4_oficialismo_urgencias.png")
cat("Figuras listas\n")
