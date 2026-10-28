# R/datos.R
# Lee las descargas de datos/crudos/, las une por la llave y escribe:
#   datos/unidades.gpkg     la geometría unida con la variable
#   datos/conteo-union.csv  cuántas unidades hay antes y después de unir
# Los archivos de datos/crudos/ NO se editan a mano: toda corrección va aquí, anotada.

library(sf)

# Código DIVIPOLA municipal a 5 caracteres con ceros a la izquierda ("5001" -> "05001")
pad5 <- function(x) {
  x <- trimws(as.character(x))
  ifelse(nchar(x) < 5, paste0(strrep("0", 5 - nchar(x)), x), x)
}

# ---- 1. Lectura ---------------------------------------------------------
# Cambia nombres de archivo y de columnas por los tuyos.
geo <- st_read("datos/crudos/municipios.gpkg", quiet = TRUE)
geo <- st_transform(geo, 9377)                      # MAGNA-SIRGAS Origen-Nacional, en metros

# La llave se lee como TEXTO: leída como número, 05001 pasa a 5001 y no casa.
tabla <- read.csv("datos/crudos/variable.csv",
                  colClasses = c(codigo = "character"),
                  encoding = "UTF-8")

geo$codigo   <- pad5(geo$codigo)    # <- cambia `codigo` por el nombre real de la columna
tabla$codigo <- pad5(tabla$codigo)

# ---- 2. Unión contada ---------------------------------------------------
n_geo   <- nrow(geo)
n_tabla <- nrow(tabla)

unidas <- merge(geo, tabla, by = "codigo")          # por la llave, nunca por la posición

cat("Geometría:", n_geo, "| Variable:", n_tabla, "| Unidas:", nrow(unidas), "\n")
cat("En la geometría sin dato:\n");      print(setdiff(geo$codigo, unidas$codigo))
cat("En la tabla sin geometría:\n");     print(setdiff(tabla$codigo, unidas$codigo))

# ---- 3. La tasa ---------------------------------------------------------
# Numerador, denominador y escala: los del preregistro.
unidas$tasa <- 1e5 * unidas$numerador / unidas$denominador

# ---- 4. Escritura -------------------------------------------------------
st_write(unidas, "datos/unidades.gpkg", delete_dsn = TRUE, quiet = TRUE)
write.csv(data.frame(geometria = n_geo, variable = n_tabla, unidas = nrow(unidas)),
          "datos/conteo-union.csv", row.names = FALSE)
