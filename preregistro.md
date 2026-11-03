# Preregistro · Hito 2

**Santiago Conde e Ian Pulido** · Escrito con los datos ya descargados en `datos/crudos/` y **antes de calcular ningún Moran**. Tras la release `preregistro` no se edita: los cambios van como desviación en `avance.md`.

## 1. Pregunta e hipótesis

- **Pregunta:** ¿la tasa de hurto a personas de 2024 se agrupa espacialmente entre los municipios de Cundinamarca, y dónde están los conglomerados?
- **Hipótesis:** autocorrelación espacial **positiva** (prueba unilateral, `alternative = "greater"`).
- **Razón en el territorio:** el hurto a personas es un delito urbano, ligado a la densidad, el comercio y el flujo de personas. En Cundinamarca eso se concentra en la sabana y el corredor alrededor de Bogotá (Soacha, Mosquera, Funza, Cota, Chía, Zipaquirá), que comparten vías, transporte y población flotante, y decae hacia las provincias rurales. Se esperan tasas altas junto a altas en la sabana y bajas junto a bajas en la periferia.

## 2. Las unidades y su escala

- **Unidades:** municipios, **N = 116** (todos los de Cundinamarca, departamento 25), año 2024.
- **Por qué esta escala (MAUP):** es la menor unidad en que la Policía publica el delito con código DIVIPOLA y el DANE proyecta la población, y la escala de las decisiones de seguridad (alcaldías, estaciones). Agregar a las 15 provincias quedaría bajo el mínimo de 25; bajar a veredas no es posible con estas fuentes.
- **Bogotá queda fuera:** con más de 7 millones de habitantes dominaría la W, y la pregunta es sobre el departamento. Deja un hueco: **15 municipios limitan con Bogotá** y pierden ese vecino, lo que puede cortar la sabana norte de la sur. Se tendrá en cuenta al leer los conglomerados.

## 3. Las fuentes

| | Fuente | Descarga |
|---|---|---|
| Geometría | DANE, Marco Geoestadístico Nacional 2025, municipios ([zip](https://geoportal.dane.gov.co/descargas/mgn_2025/MGN2025_MPIO_GRAFICO.zip)) | 2026-10-28 |
| Numerador | Policía Nacional, delitos a nivel de registro 2024 ([xlsx](https://www.policia.gov.co/sites/default/files/INFORMACI%C3%93N_DE_DELITOS_A_NIVEL_DE_REGISTRO_A%C3%91O_2024_3.xlsx)) | 2026-10-28 |
| Denominador | DANE, proyecciones de población municipal 2018–2042, actualización 2025 ([xlsx](https://www.dane.gov.co/files/censo2018/proyecciones-de-poblacion/Municipal/PPED-AreaMun-2018-2042_VP.xlsx)) | 2026-10-28 |

- **Llave:** código DIVIPOLA de 5 dígitos, leído como texto. Las tres fuentes traen los mismos 116 códigos; `R/recorte.R` filtra Cundinamarca y `R/datos.R` une y cuenta.
- El MGN es de 2025 y el dato de 2024; como los códigos coinciden uno a uno, la diferencia de año no cambia las unidades. Los datos 2024 de la Policía ya son definitivos.

## 4. La variable y su normalización

- **Tasa:** hurtos a personas de 2024 (ICCS `05022`, suma de `CANTIDAD`) / población total proyectada 2024 × **100 000**.
- **Revisión previa del dato** (sin mapearlo ni calcular nada espacial): no hay valores faltantes en la llave, la fecha ni la cantidad; todas las fechas son de 2024 y cada fila es un registro con `CANTIDAD = 1`. Las filas idénticas no se eliminan: el archivo no trae identificador y dos víctimas del mismo día, municipio, sexo, edad y arma dan filas iguales.
- **Ceros:** Gachalá y Pulí no tienen ningún registro en 2024. Entran con tasa 0, no como faltante.
- **Atípicos:** cuatro municipios superan Q3 + 1,5·RIC: Cota, Girardot, Chía y Funza (850 a 1 180 por 100 000). Son municipios grandes, así que no son ruido de pocos habitantes, y no se excluyen ni se transforman. Girardot recibe mucha población flotante que el denominador no cuenta; se dirá al interpretarlo.
- **Inestabilidad por pocos habitantes:** 27 municipios tienen menos de 5 000 habitantes; ahí un hurto mueve la tasa entre 20 y 60 por 100 000. El análisis principal usa la tasa cruda, marca esos municipios en el mapa y lee con cautela un conglomerado que dependa de ellos. El complemento de la sección 10 lo controla. Se mide denuncia, no delito: puede haber subregistro desigual.

## 5. El CRS

EPSG:**9377** (MAGNA-SIRGAS Origen-Nacional), en metros. La geometría llega en EPSG:4326 y se transforma al leerla; centroides, distancias y vecinos se calculan en 9377.

## 6. La W principal, y por qué

- **Contigüidad reina** (`poly2nb(queen = TRUE)`), estilo **W** (estandarizada por filas).
- **Por qué:** municipios que comparten límite comparten vías, transporte y mercados, que es por donde se mueven las personas y el delito.
- **Islas y componentes** (`R/pesos.R`, sin la variable): **0 islas, 1 componente**; de 2 a 10 vecinos, media 5,10. Los de menos vecinos son Cabrera, Paratebueno y Simijaca (2).

## 7. Las W alternativas (sensibilidad)

1. **Contigüidad torre**, estilo W (0 islas, 1 componente, media 5,03): ¿pesan los municipios que solo se tocan en un vértice?
2. **5 vecinos más cercanos** por centroide en EPSG:9377, estilo W (0 islas, 1 componente). Da a todos el mismo número de vecinos: ¿depende el resultado de la periferia con pocos vecinos o de los que perdieron a Bogotá? Se usa k = 5 porque es el número medio de vecinos de la reina.

La conclusión sale de la W principal; las alternativas solo dicen si es robusta.

## 8. La inferencia

- **Moran global:** `moran.mc()`, nsim = **999**, semilla **2026**, alternativa **greater**, α = 0,05, con las tres W.
- **LISA:** `localmoran_perm()` con la W principal, p bilateral por rangos, nsim = **49 999**, semilla **2026**. Comprobación: nsim + 1 = 50 000 > 40 × 116 = 4 640 ✓.
- **Corrección:** **Bonferroni** sobre los 116 p, α = 0,05 (p < 0,00043). Sin corrección saldrían unos 6 conglomerados por puro azar.
- Los significativos se clasifican en alto-alto, bajo-bajo, alto-bajo y bajo-alto por el cuadrante del diagrama de Moran. **G<sub>i</sub>\*:** no.

## 9. Qué se concluirá si no sale

Con N = 116 estamos por encima de la última fila de la tabla de potencia (N = 100), que sirve de piso: la prueba detecta ρ = 0,3 al menos el **55 %** de las veces y ρ = 0,5 al menos el **91 %**. Un Moran no significativo **no** se leerá como ausencia de estructura: una dependencia moderada (ρ ≈ 0,3) pudo pasar sin detectarse; una fuerte (ρ ≈ 0,5), muy probablemente no.

## 10. Complemento: tasas suavizadas por Bayes empírico

Declarado como complemento, no como núcleo, siguiendo a Sánchez Jabba y otros (2012, Banco de la República), que suavizan así las tasas municipales de homicidio antes del LISA.

- **Moran global:** `EBImoran.mc(n = hurtos, x = poblacion, listw = W principal, nsim = 999)` (Assunção y Reis, 1999), semilla **2026**, alternativa **greater**.
- **LISA:** sobre la tasa suavizada hacia la media global (`EBest()`, Marshall 1991) × 100 000, con la W principal y la misma configuración de la sección 8.
- **Lectura:** si el Moran y los conglomerados se mantienen al suavizar, el resultado no depende de los municipios pequeños. Si un conglomerado de la tasa cruda desaparece, se atribuye a la inestabilidad por poca población, no a estructura.
