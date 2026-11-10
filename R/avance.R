# R/avance.R · Hito 3
# Lo que pide el avance, en el orden del preregistro:
#   1. el mapa exploratorio de la tasa          -> figuras/mapa-tasa.png
#   2. la W principal (reina, estilo W), descrita -> figuras/vecinos-reina.png, datos/w-reina-resumen.csv
#   3. el Moran global con esa W, por permutación -> datos/moran-avance.csv
# Todavía SIN la sensibilidad a las otras W ni el análisis local (eso va en el informe).
# Antes hay que haber corrido R/datos.R, que escribe datos/unidades.gpkg.

library(sf)
library(spdep)
library(ggplot2)
library(classInt)

u <- st_read("datos/unidades.gpkg", quiet = TRUE)
u <- u[order(u$codigo), ]
stopifnot(nrow(u) == 116, st_crs(u)$epsg == 9377)   # EPSG:9377, en metros
dir.create("figuras", showWarnings = FALSE)

# ---- 1. Mapa exploratorio: tasa cruda, 5 clases por cuantiles ---------------
cortes <- classIntervals(u$tasa, n = 5, style = "quantile")$brks
etq <- sprintf("%s – %s", format(round(head(cortes, -1)), big.mark = " "),
               format(round(cortes[-1]), big.mark = " "))
u$clase <- cut(u$tasa, cortes, labels = etq, include.lowest = TRUE)
pequenos <- st_centroid(st_geometry(u[u$poblacion < 5000, ]))  # preregistro, sección 4

mapa <- ggplot(u) +
  geom_sf(aes(fill = clase), colour = "grey35", linewidth = 0.15) +
  geom_sf(data = st_sf(geometry = pequenos, tipo = "Menos de 5 000 habitantes"),
          aes(shape = tipo), size = 1.1, colour = "grey10") +
  scale_fill_brewer(palette = "YlOrRd", name = "Hurtos por\n100 000 hab.") +
  scale_shape_manual(values = 16, name = NULL) +
  labs(title = "Tasa de hurto a personas, Cundinamarca 2024",
       subtitle = "Cinco clases por cuantiles (23-24 municipios cada una) · Bogotá excluida",
       caption = "Fuentes: Policía Nacional (delitos 2024), DANE (MGN 2025 y proyección de población 2024). EPSG:9377.") +
  theme_void(base_size = 10) +
  theme(legend.position = "right", plot.title = element_text(face = "bold"),
        plot.caption = element_text(size = 7, colour = "grey30"))
ggsave("figuras/mapa-tasa.png", mapa, width = 7.5, height = 7, dpi = 200, bg = "white")

# ---- 2. La W principal, descrita ---------------------------------------------
nb <- poly2nb(u, queen = TRUE)
lw <- nb2listw(nb, style = "W")                     # sin islas: no hace falta zero.policy
k  <- card(nb)
resumen <- data.frame(
  unidades = length(nb), islas = sum(k == 0), componentes = n.comp.nb(nb)$nc,
  vecinos_min = min(k), vecinos_media = round(mean(k), 2), vecinos_mediana = median(k),
  vecinos_max = max(k), enlaces = sum(k), pct_no_cero = round(100 * sum(k) / length(nb)^2, 2))
print(resumen)
print(table(vecinos = k))
write.csv(resumen, "datos/w-reina-resumen.csv", row.names = FALSE)
write.csv(as.data.frame(table(vecinos = k), responseName = "municipios"),
          "datos/w-reina-reparto.csv", row.names = FALSE)

g_vec <- ggplot(data.frame(k = k), aes(factor(k, levels = min(k):max(k)))) +
  geom_bar(fill = "grey45", width = 0.75) +
  scale_x_discrete(drop = FALSE) +
  labs(title = "W principal: contigüidad reina",
       subtitle = sprintf("%d municipios · %d islas · %d componente", nrow(u),
                          sum(k == 0), n.comp.nb(nb)$nc),
       x = "Número de vecinos", y = "Municipios") +
  theme_minimal(base_size = 10)
ggsave("figuras/vecinos-reina.png", g_vec, width = 6, height = 3.5, dpi = 200, bg = "white")

# ---- 3. Moran global con la W principal (preregistro, sección 8) -------------
set.seed(2026)
mc <- moran.mc(u$tasa, lw, nsim = 999, alternative = "greater")
print(mc)
write.csv(data.frame(w = "reina, estilo W", variable = "tasa cruda", nsim = 999, semilla = 2026,
                     alternativa = "greater", I = unname(mc$statistic),
                     esperanza = -1 / (nrow(u) - 1), p = mc$p.value),
          "datos/moran-avance.csv", row.names = FALSE)

# Diagrama de Moran
z  <- as.numeric(scale(u$tasa))
wz <- lag.listw(lw, z)
g_mor <- ggplot(data.frame(z, wz), aes(z, wz)) +
  geom_hline(yintercept = 0, colour = "grey60") + geom_vline(xintercept = 0, colour = "grey60") +
  geom_point(size = 1.4, alpha = 0.7) +
  geom_smooth(method = "lm", se = FALSE, colour = "firebrick", linewidth = 0.7, formula = y ~ x) +
  labs(title = "Diagrama de Moran · tasa cruda, W reina",
       subtitle = sprintf("I = %.3f · p = %.3f (999 permutaciones, semilla 2026)",
                          mc$statistic, mc$p.value),
       x = "Tasa estandarizada", y = "Rezago espacial de la tasa") +
  theme_minimal(base_size = 10)
ggsave("figuras/moran-reina.png", g_mor, width = 5.5, height = 4.5, dpi = 200, bg = "white")
