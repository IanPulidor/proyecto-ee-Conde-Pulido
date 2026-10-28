# Preregistro · Hito 2

> Escrito con los datos ya descargados y **antes de calcular ningún Moran**.
> Después de publicar la release `preregistro`, este archivo no se edita:
> cualquier cambio va como desviación en `avance.md`.

## 1. Pregunta e hipótesis

- **Pregunta:** 
- **Hipótesis:** autocorrelación espacial _[positiva / negativa / en cualquier dirección]_ de _[variable]_ entre _[unidades]_.
- **Razón en el territorio:** 

## 2. Las unidades y su escala

- **Unidades:** _[tipo]_, N = _[número]_ (año _[...]_).
- **Por qué esta escala y no otra (MAUP):** 

## 3. Las fuentes

| | Fuente | Enlace | Fecha de descarga |
|---|---|---|---|
| Geometría | | | |
| Variable | | | |

- **Llave de unión:** _[DIVIPOLA de 5 dígitos, leído como texto]_.

## 4. La variable y su normalización

- **Tasa:** _[numerador]_ / _[denominador]_ × _[100 000 / 1 000 / 100]_.
- **Riesgo de inestabilidad por pocos habitantes:** _[qué unidades, y cómo se va a leer]_.

## 5. El CRS

- EPSG:**9377** (MAGNA-SIRGAS Origen-Nacional), en metros. Todas las distancias y umbrales se miden en este CRS.

## 6. La W principal, y por qué

- **Criterio:** _[contigüidad reina / torre / k vecinos / umbral de distancia]_.
- **Estilo:** _[W, estandarizada por filas]_.
- **Por qué describe cómo se relacionan las unidades:** 
- **Islas y componentes** (de `R/pesos.R`): _[n islas; n componentes; qué se hace con ellas]_.

## 7. Las W alternativas (sensibilidad)

1. 
2. 

## 8. La inferencia

- **Moran global:** por permutación, `moran.mc()`, nsim = _[999]_, semilla = _[2026]_, alternativa _[greater / two.sided]_.
- **Análisis local:** LISA con `localmoran_perm()`, p bilateral por rangos, nsim = **49 999**, semilla = _[2026]_.
  - Comprobación: nsim + 1 > 40·N → 50 000 > 40 × _[N]_ = _[...]_ ✓
- **G<sub>i</sub>\*:** _[sí / no]_.
- **Corrección de multiplicidad:** _[Bonferroni / FDR]_, nivel α = 0,05.

## 9. Qué se concluirá si no sale

Con N = _[...]_ unidades, la prueba detecta una dependencia de ρ = 0,3 alrededor del _[...]_ % de las veces y una de ρ = 0,5 alrededor del _[...]_ % (tabla de potencia, módulo 2 de la guía). Un Moran no significativo **no** se leerá como ausencia de estructura, sino como que una dependencia de ese tamaño pudo pasar sin detectarse.
