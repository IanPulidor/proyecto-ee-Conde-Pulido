# R/recorte.R
# Recorta las descargas nacionales a Cundinamarca y las deja en datos/crudos/.
# Las descargas completas pesan demasiado para GitHub (la capa del MGN pasa
# de 99 MB), así que van en datos/descargas/, que está en el .gitignore.
# Este guion solo FILTRA filas: no cambia ningún valor ni ningún nombre.
#
# Descargas (2026-10-28), guardadas en datos/descargas/ sin cambiarles el nombre:
#   https://geoportal.dane.gov.co/descargas/mgn_2025/MGN2025_MPIO_GRAFICO.zip   (descomprimido)
#   https://www.policia.gov.co/sites/default/files/INFORMACI%C3%93N_DE_DELITOS_A_NIVEL_DE_REGISTRO_A%C3%91O_2024_3.xlsx
#   https://www.dane.gov.co/files/censo2018/proyecciones-de-poblacion/Municipal/PPED-AreaMun-2018-2042_VP.xlsx

library(sf)
library(readxl)

desc <- "datos/descargas"
dir.create("datos/crudos", showWarnings = FALSE, recursive = TRUE)

# ---- Geometría: municipios del MGN 2025 con código de departamento 25 ----
mgn <- st_read(file.path(desc, "MGN2025_MPIO_GRAFICO", "MGN_ADM_MPIO_GRAFICO.shp"),
               quiet = TRUE)
cund <- mgn[mgn$dpto_ccdgo == "25", ]
stopifnot(nrow(cund) == 116)
st_write(cund, "datos/crudos/municipios_cundinamarca.gpkg",
         delete_dsn = TRUE, quiet = TRUE)

# ---- Delitos 2024 a nivel de registro: filas con CODIGO DANE de Cundinamarca ----
# Los encabezados están en la fila 12 de la hoja; todo se lee como texto.
f_del <- list.files(desc, pattern = "DELITOS.*2024.*\\.xlsx$", full.names = TRUE)[1]
del <- read_excel(f_del, skip = 11, col_types = "text")
del <- del[!is.na(del[["CODIGO DANE"]]) & startsWith(del[["CODIGO DANE"]], "25"), ]
write.csv(del, "datos/crudos/delitos_2024_cundinamarca.csv",
          row.names = FALSE, fileEncoding = "UTF-8")

# ---- Proyección de población: pesa 4 MB, se copia entera ----
f_pob <- list.files(desc, pattern = "^PPED-AreaMun-2018-2042.*\\.xlsx$", full.names = TRUE)[1]
file.copy(f_pob, "datos/crudos/PPED-AreaMun-2018-2042_VP.xlsx", overwrite = TRUE)
