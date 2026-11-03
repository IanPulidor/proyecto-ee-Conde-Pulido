# R/datos.R
# Lee datos/crudos/, une las tres fuentes por el código DIVIPOLA y escribe:
#   datos/unidades.gpkg     los 116 municipios con hurtos, población y tasa
#   datos/conteo-union.csv  cuántas unidades trae cada fuente y cuántas quedan al unir

library(sf)
library(readxl)

# ---- 1. Geometría: 116 municipios de Cundinamarca (MGN 2025) ----
geo <- st_read("datos/crudos/municipios_cundinamarca.gpkg", quiet = TRUE)
geo <- st_transform(geo, 9377)                     # MAGNA-SIRGAS Origen-Nacional, metros
geo <- geo[, c("mpio_cdpmp", "mpio_cnmbr")]
names(geo)[1:2] <- c("codigo", "municipio")

# ---- 2. Numerador: hurto a personas 2024 (ICCS 05022) ----
# Todo como texto: leído como número, el código DIVIPOLA pierde los ceros.
del <- read.csv("datos/crudos/delitos_2024_cundinamarca.csv",
                colClasses = "character", encoding = "UTF-8")
hurto <- del[del$ICCS == "05022", ]                # «(05022) Hurto a personas»
hurto$CANTIDAD <- as.numeric(hurto$CANTIDAD)
num <- aggregate(CANTIDAD ~ CODIGO.DANE, data = hurto, FUN = sum)
names(num) <- c("codigo", "hurtos")

# ---- 3. Denominador: población total proyectada 2024 (DANE, actualización 2025) ----
# Hoja 3 («PobMunicipalxÁrea»); los encabezados están en la fila 8.
pob <- read_excel("datos/crudos/PPED-AreaMun-2018-2042_VP.xlsx", sheet = 3,
                  skip = 7, col_types = "text")
names(pob) <- c("dp", "dpnom", "codigo", "mpnom", "anio", "area", "total")
pob <- pob[!is.na(pob$dp) & pob$dp == "25" & pob$anio == "2024" & pob$area == "Total", ]
pob <- data.frame(codigo = pob$codigo, poblacion = as.numeric(pob$total))

# ---- 4. Unión contada ----
u <- merge(geo, pob, by = "codigo", all.x = TRUE)
u <- merge(u, num, by = "codigo", all.x = TRUE)

cat("Geometría:", nrow(geo), "| Población:", nrow(pob),
    "| Municipios con algún hurto:", nrow(num), "\n")
stopifnot(!anyNA(u$poblacion))                     # los 116 tienen población
cat("Sin ningún registro de hurto en 2024 (se toman como 0):\n")
print(st_drop_geometry(u)[is.na(u$hurtos), c("codigo", "municipio")])
u$hurtos[is.na(u$hurtos)] <- 0

# ---- 5. La tasa ----
u$tasa <- 1e5 * u$hurtos / u$poblacion             # hurtos por 100 000 habitantes

# Complemento (preregistro, sección 10): tasa suavizada por Bayes empírico
# hacia la media global, método de momentos de Marshall (1991).
u$tasa_eb <- 1e5 * spdep::EBest(u$hurtos, u$poblacion)$estmm

# ---- 6. Escritura ----
st_write(u, "datos/unidades.gpkg", delete_dsn = TRUE, quiet = TRUE)
write.csv(data.frame(fuente = c("geometria", "poblacion", "hurtos (municipios con registro)", "unidas"),
                     unidades = c(nrow(geo), nrow(pob), nrow(num), nrow(u))),
          "datos/conteo-union.csv", row.names = FALSE)
