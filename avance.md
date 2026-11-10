# Avance · Hito 3

**Santiago Conde e Ian Pulido** · Todo sale de `R/datos.R` (la unión) y `R/avance.R` (el mapa, la W y el Moran), en ese orden. Sigue el protocolo de la release `preregistro`.

## 1. La unión, contada

`R/datos.R` une las tres fuentes por el código DIVIPOLA, leído como texto, y escribe el conteo en `datos/conteo-union.csv`:

| Fuente | Unidades |
|---|---|
| Geometría (MGN 2025, departamento 25) | 116 |
| Población proyectada 2024 (DANE) | 116 |
| Municipios con al menos un hurto a personas en 2024 (Policía) | 114 |
| **Unidas** | **116** |

- **No se pierde ninguna unidad.** Los 116 códigos de la geometría están en la tabla de población y viceversa.
- **Los dos municipios sin registro** en el archivo de la Policía, Gachalá (25293) y Pulí (25580), no son códigos que no casaron: no tienen ningún hurto a personas en 2024. Entran con 0 hurtos y tasa 0, como se fijó en el preregistro (sección 4).
- **Bogotá (11001)** aparece en el archivo de la Policía con el departamento «CUNDINAMARCA», pero queda fuera porque el recorte es por código (empieza por 25), como se preregistró.

## 2. El mapa exploratorio de la tasa

![Tasa de hurto a personas por municipio, 2024](figuras/mapa-tasa.png)

- **Variable:** tasa cruda, hurtos a personas de 2024 por 100 000 habitantes. No se mapea el conteo.
- **Clasificación: cuantiles, 5 clases**, de 23 o 24 municipios cada una (lo dicen el subtítulo y la leyenda del mapa). Cortes: 0 · 82 · 138 · 220 · 398 · 1 176. Se eligieron cuantiles porque la tasa es muy asimétrica (Cota, Girardot, Chía y Funza superan los 840): con intervalos iguales, casi todo el departamento caería en la primera clase.
- **Puntos negros:** los 27 municipios de menos de 5 000 habitantes, donde un hurto mueve la tasa entre 20 y 60 puntos (preregistro, sección 4).
- **Lo que se ve, sin inferencia todavía:** la clase más alta se concentra en la sabana alrededor de Bogotá (Soacha, Mosquera, Funza, Madrid, Cota, Chía, Cajicá, Tenjo, Tocancipá, Zipaquirá, Facatativá, Bojacá) y en el eje del Alto Magdalena hacia Girardot (Girardot, Ricaurte, Nilo, Tocaima, Agua de Dios, Nariño). La más baja está en el noroccidente (Rionegro: Yacopí, Paime, La Palma, Topaipí, Villagómez…) y en el norte (Ubaté: Susa, Fúquene, Guachetá, Carmen de Carupa). De los 27 municipios pequeños, 18 caen en las dos clases más bajas y solo uno en la más alta. El hueco del centro es Bogotá.

## 3. La W principal, descrita

Contigüidad **reina**, estilo **W** (estandarizada por filas), construida en EPSG:9377, como dice el preregistro (sección 6). Resumen en `datos/w-reina-resumen.csv`.

| Vecinos | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|
| Municipios | 3 | 17 | 29 | 21 | 25 | 10 | 6 | 4 | 1 |

![Reparto de vecinos con la W reina](figuras/vecinos-reina.png)

- **Vecinos:** de 2 a 10; media 5,10 y mediana 5. Hay 592 enlaces y la matriz tiene el 4,4 % de celdas distintas de cero.
- **Islas: ninguna.** Por eso no se usa `zero.policy = TRUE`: no hay ningún municipio con rezago cero por falta de vecinos.
- **Componentes conexos: 1.** Desde cualquier municipio se llega a cualquier otro por vecinos.
- **Los de menos vecinos** (2 cada uno) son Cabrera, Paratebueno y Simijaca, en el borde del departamento. Su rezago es el promedio de solo dos vecinos y por eso es más ruidoso. Se tendrá en cuenta al leer el LISA.

## 4. El Moran global con la W principal

`moran.mc()` sobre la tasa cruda, W reina, **999 permutaciones, semilla 2026, alternativa `greater`**, como se preregistró (sección 8). Resultado en `datos/moran-avance.csv`.

| I de Moran | E[I] bajo H₀ | p (permutación) |
|---|---|---|
| **0,524** | −0,009 | **0,001** |

![Diagrama de Moran](figuras/moran-reina.png)

- **Lectura:** autocorrelación espacial **positiva y significativa** al 5 %. Los municipios vecinos tienen tasas de hurto más parecidas de lo que se esperaría por azar, en la dirección de la hipótesis.
- **p = 0,001 es el mínimo posible con 999 permutaciones** (1/1 000): ninguna permutación dio un I tan alto. No se lee como «p exacto = 0,001», sino como p ≤ 0,001.
- En el diagrama, 90 de los 116 municipios están en los cuadrantes alto-alto (31) y bajo-bajo (59); 26 están en los cruzados (10 alto-bajo y 16 bajo-alto). Los cuatro de tasa más alta (z > 2,5: Cota, Girardot, Chía y Funza) pesan mucho en la pendiente. Si el resultado depende de ellos, se verá en el LISA y en el complemento con Bayes empírico.
- Todavía **no** hay sensibilidad a las W alternativas ni análisis local: van en el informe, en el orden del preregistro.

## 5. Desviaciones del preregistro

**Ninguna en el protocolo.** La unidad, la tasa, el CRS, la W, las réplicas, la semilla y la alternativa son las preregistradas, y la W no dejó islas, así que no hubo que decidir nada sobre ellas.

Dos aclaraciones que no cambian el análisis:

1. Además de lo que pide el avance, `R/avance.R` guarda el reparto de vecinos (`datos/w-reina-reparto.csv`) y el diagrama de Moran. Son salidas descriptivas, no análisis nuevos.
2. `R/datos.R` ya calcula la tasa suavizada (`tasa_eb`) que usará el complemento de la sección 10 del preregistro. Todavía no se ha calculado ningún Moran con ella.
