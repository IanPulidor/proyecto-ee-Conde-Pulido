# R/pesos.R
# Construye y describe la W principal y las alternativas.
# NO toca la variable: se puede (y conviene) correr ANTES del preregistro,
# para saber si la W que se va a fijar deja islas o componentes sueltos.

library(sf)
library(spdep)

# Solo la geometría: lee la descarga cruda, no el dato unido.
unidades <- st_read("datos/crudos/municipios.gpkg", quiet = TRUE)
unidades <- st_transform(unidades, 9377)            # metros: nunca construir W en grados
N <- nrow(unidades)

cent <- st_centroid(st_geometry(unidades))

# La W principal y dos alternativas (deben coincidir con el preregistro)
ws <- list(
  reina = poly2nb(unidades, queen = TRUE),
  torre = poly2nb(unidades, queen = FALSE),
  k5    = knn2nb(knearneigh(cent, k = 5))
)

describe <- function(nb) {
  c(unidades     = length(nb),
    islas        = sum(card(nb) == 0),
    componentes  = n.comp.nb(nb)$nc,
    vecinos_min  = min(card(nb)),
    vecinos_med  = round(mean(card(nb)), 2),
    vecinos_max  = max(card(nb)))
}

print(t(sapply(ws, describe)))

# Islas de la W principal, si las hay (decidir qué hacer y declararlo)
islas <- which(card(ws$reina) == 0)
if (length(islas)) print(st_drop_geometry(unidades)[islas, ])

# Réplicas que pide Bonferroni con el p bilateral: nsim + 1 > 40 N
cat("40 N =", 40 * N, "-> nsim = 49 999 alcanza:", 49999 + 1 > 40 * N, "\n")
