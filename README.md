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

Todo lo que está en `datos/crudos/` es la descarga original, sin editar a mano.

| Archivo en `datos/crudos/` | Qué es | Fuente | Enlace | Fecha de descarga |
|---|---|---|---|---|
| _[municipios.gpkg]_ | Geometría municipal | DANE, Marco Geoestadístico Nacional | _[url]_ | _[AAAA-MM-DD]_ |
| _[hurto_personas_2024.csv]_ | Hurtos a personas 2024 (numerador) | Policía Nacional, Datos Abiertos Colombia | _[url]_ | _[AAAA-MM-DD]_ |
| _[poblacion_2024.csv]_ | Proyección de población 2024 (denominador) | DANE | _[url]_ | _[AAAA-MM-DD]_ |

**Llave de unión:** código DIVIPOLA municipal de 5 dígitos, leído como texto (los de Cundinamarca empiezan por 25).

## Estructura

```
├── README.md            # este archivo
├── ficha.md             # Hito 1
├── preregistro.md       # Hito 2: protocolo, congelado antes del primer Moran
├── avance.md            # Hito 3
├── informe.Rmd          # Hito 4 (desde la plantilla del curso)
├── informe.html         # Hito 4, renderizado
├── R/
│   ├── datos.R          # lee las descargas, une por la llave y escribe datos/
│   └── pesos.R          # construye y describe las W (no toca la variable)
├── datos/
│   ├── crudos/          # descargas originales
│   ├── unidades.gpkg    # geometría unida con la variable (la escribe R/datos.R)
│   └── conteo-union.csv # unidades antes y después de unir (la escribe R/datos.R)
└── figuras/             # mapas
```

## Cómo reproducir

1. Clona el repositorio y abre `proyecto-ee-Conde-Pulido.Rproj` en RStudio.
2. Instala los paquetes: `install.packages(c("sf", "spdep", "tmap", "rmarkdown"))`.
3. Ejecuta `source("R/datos.R")`: escribe `datos/unidades.gpkg` y `datos/conteo-union.csv`.
4. Abre `informe.Rmd` y pulsa **Knit**.

Todas las rutas son relativas a la raíz del proyecto.

## Entregas (releases)

| Hito | Etiqueta | Cierra |
|---|---|---|
| Ficha | `ficha` | martes 27 de octubre, 11:00 |
| Preregistro | `preregistro` | martes 3 de noviembre, 11:00 |
| Avance | `avance` | martes 10 de noviembre, 11:00 |
| Informe | `informe` | domingo 15 de noviembre, 11:00 |
