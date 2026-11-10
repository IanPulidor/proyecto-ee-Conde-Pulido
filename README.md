# Proyecto integrador · Estadística Espacial · Corte III

**Universidad El Bosque · 2026-II**

## Integrantes

- Santiago Conde
- Ian Gessu Pulido Ramírez

## Pregunta

> ¿La tasa de hurto a personas de 2024 se agrupa espacialmente entre los municipios de Cundinamarca, y dónde están los conglomerados?

## Territorio y unidades

- **Unidades:** los 116 municipios de Cundinamarca (Bogotá excluida), 2024
- **CRS de trabajo:** EPSG:9377 (MAGNA-SIRGAS Origen-Nacional)

## Fuentes de datos

Descargadas el **2026-10-28**. Las descargas nacionales completas van en `datos/descargas/` (fuera de git, por tamaño); `R/recorte.R` las filtra a Cundinamarca y escribe `datos/crudos/`, sin cambiar ningún valor.

| Archivo en `datos/crudos/` | Qué es | Fuente | Descarga completa | Fecha |
|---|---|---|---|---|
| `municipios_cundinamarca.gpkg` | Geometría: 116 municipios (`dpto_ccdgo == "25"`) | DANE, Marco Geoestadístico Nacional 2025 | [MGN2025_MPIO_GRAFICO.zip](https://geoportal.dane.gov.co/descargas/mgn_2025/MGN2025_MPIO_GRAFICO.zip) | 2026-10-28 |
| `delitos_2024_cundinamarca.csv` | Numerador: delitos 2024 a nivel de registro, filas con `CODIGO DANE` de Cundinamarca. Se usa `ICCS == "05022"` (hurto a personas) | Policía Nacional, Estadística delictiva | [xlsx](https://www.policia.gov.co/sites/default/files/INFORMACI%C3%93N_DE_DELITOS_A_NIVEL_DE_REGISTRO_A%C3%91O_2024_3.xlsx) | 2026-10-28 |
| `PPED-AreaMun-2018-2042_VP.xlsx` | Denominador: proyección de población municipal, total 2024 (actualización de julio de 2025) | DANE, Proyecciones de población | [xlsx](https://www.dane.gov.co/files/censo2018/proyecciones-de-poblacion/Municipal/PPED-AreaMun-2018-2042_VP.xlsx) | 2026-10-28 |

**Llave de unión:** código DIVIPOLA municipal de 5 dígitos, leído como texto (`mpio_cdpmp` en el MGN, `CODIGO DANE` en la Policía, `MPIO` en el DANE).

## Estructura

```
├── README.md            # este archivo
├── ficha.md             # Hito 1
├── preregistro.md       # Hito 2: protocolo, congelado antes del primer Moran
├── avance.md            # Hito 3
├── informe.Rmd          # Hito 4 (desde la plantilla del curso)
├── informe.html         # Hito 4, renderizado
├── R/
│   ├── recorte.R        # recorta las descargas nacionales a Cundinamarca
│   ├── datos.R          # lee datos/crudos/, une por la llave y escribe datos/
│   ├── avance.R         # Hito 3: mapa de la tasa, W reina descrita y Moran global
│   └── pesos.R          # construye y describe las W (no toca la variable)
├── datos/
│   ├── descargas/       # descargas nacionales completas (no se suben)
│   ├── crudos/          # el recorte de Cundinamarca
│   ├── unidades.gpkg    # geometría unida con la variable (la escribe R/datos.R)
│   ├── conteo-union.csv # unidades antes y después de unir (la escribe R/datos.R)
│   ├── w-reina-*.csv    # resumen y reparto de vecinos de la W principal (R/avance.R)
│   └── moran-avance.csv # Moran global con la W principal (R/avance.R)
└── figuras/             # mapas
```

## Cómo reproducir

1. Clona el repositorio y abre `proyecto-ee-Conde-Pulido.Rproj` en RStudio.
2. Instala los paquetes: `install.packages(c("sf", "spdep", "readxl", "ggplot2", "classInt", "rmarkdown"))`.
3. (Opcional) Para rehacer el recorte, baja las tres descargas a `datos/descargas/` y ejecuta `source("R/recorte.R")`.
4. Ejecuta `source("R/datos.R")`: escribe `datos/unidades.gpkg` y `datos/conteo-union.csv`.
5. Ejecuta `source("R/avance.R")`: escribe los mapas de `figuras/` y los resúmenes de la W y del Moran en `datos/`.
6. Abre `informe.Rmd` y pulsa **Knit**.

Todas las rutas son relativas a la raíz del proyecto.

## Entregas (releases)

| Hito | Etiqueta | Cierra |
|---|---|---|
| Ficha | `ficha` | martes 27 de octubre, 11:00 |
| Preregistro | `preregistro` | martes 3 de noviembre, 11:00 |
| Avance | `avance` | martes 10 de noviembre, 11:00 |
| Informe | `informe` | domingo 15 de noviembre, 11:00 |
