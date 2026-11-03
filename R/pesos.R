# R/pesos.R
# Construye y describe la W principal y las alternativas.
# NO toca la variable: lee solo la geometría, y se corre ANTES del preregistro
# para saber si la W que se va a fijar deja islas o componentes sueltos.

library(sf)
library(spdep)

unidades <- st_read("datos/crudos/municipios_cundinamarca.gpkg", quiet = TRUE)
unidades <- st_transform(unidades, 9377)            # metros: nunca construir W en grados
unidades <- unidades[order(unidades$mpio_cdpmp), ]
N <- nrow(unidades)

cent <- st_centroid(st_geometry(unidades))

ws <- list(
  reina = poly2nb(unidades, queen = TRUE),
  torre = poly2nb(unidades, queen = FALSE),
  k5    = knn2nb(knearneigh(cent, k = 5))
)

describe <- function(nb) {
  c(unidades    = length(nb),
    islas       = sum(card(nb) == 0),
    componentes = n.comp.nb(nb)$nc,
    vecinos_min = min(card(nb)),
    vecinos_med = round(mean(card(nb)), 2),
    vecinos_max = max(card(nb)))
}
print(t(sapply(ws, describe)))

# Municipios con menos vecinos en la W principal
cr <- card(ws$reina)
print(data.frame(municipio = unidades$mpio_cnmbr, vecinos = cr)[order(cr), ][1:5, ])

# Réplicas para el LISA con Bonferroni: nsim + 1 > 40 N
cat("40 N =", 40 * N, "-> nsim = 49 999 alcanza:", 49999 + 1 > 40 * N, "\n")
