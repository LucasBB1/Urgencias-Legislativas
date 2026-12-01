# Todo es urgente: la inflación de las urgencias legislativas del Ejecutivo chileno frente a un Congreso fragmentado, 2006–2026

Código y datos del **Documento de trabajo N.° 9** de Lucas Bottinelli Baltra. El estudio reúne el historial completo de tramitación y urgencias de los 1.830 mensajes presentados por los gobiernos de Bachelet, Piñera, Boric y Kast entre 2006 y 2026 (20.111 urgencias) y estima modelos de conteo y modelos de Cox con urgencias que cambian en el tiempo para medir cómo cambió el uso de las urgencias y su efecto sobre el despacho desde que asumió el primer Congreso elegido con el sistema proporcional.

**Autor:** Lucas Bottinelli Baltra · [lucasbb1.github.io](https://lucasbb1.github.io) · ORCID [0009-0000-4865-7261](https://orcid.org/0009-0000-4865-7261)

El documento está en `documento/` (Word y PDF).

## Resultados principales

- Los gobiernos de Piñera II y Boric presentaron entre 112 y 119 urgencias por mes, frente a entre 42 y 72 en los gobiernos anteriores; la discusión inmediata pasó de cerca de 10% a cerca de 20% del total.
- Desde 2018, la tasa de urgencias por mes de tramitación es 80% mayor; la mayoría de las urgencias renuevan una anterior sobre el mismo proyecto (77% en Piñera II).
- El efecto de cada tipo de urgencia sobre la probabilidad de despacho es prácticamente igual antes y después de 2018, pero la probabilidad de despacho de un mensaje sin urgencia cayó a una cuarta parte.
- El uso de urgencias es mayor cuanto menor es el peso del oficialismo en la Cámara (correlación de −0,78 entre seis gobiernos), aunque esa relación coincide con el cambio de sistema electoral.

## Scripts

Correr en orden desde `Urgencias-Legislativas.Rproj`.

| Script | Qué hace |
|---|---|
| `00_funciones.R` | Paquetes, rutas, períodos presidenciales y composición del Congreso |
| `00_descarga.R` | Opcional. Descarga la lista de mensajes de la Cámara y el historial de cada uno desde el Senado |
| `01_importar.R` | Construye las bases de proyectos, urgencias y trámites, la fecha de despacho y el tipo de proyecto |
| `02_descriptivos.R` | Urgencias por gobierno, por mensaje, renovaciones, cadenas y tiempos de despacho |
| `03_supervivencia.R` | Intervalos con urgencias que cambian en el tiempo y modelos de Cox |
| `04_intensidad.R` | Modelos binomiales negativos y logit sobre la intensidad y el tipo de urgencias |
| `05_figuras.R` | Figuras del documento |

Paquetes: `data.table`, `jsonlite`, `survival`, `ggplot2`, `sandwich`, `lmtest`, `scales`, `MASS` (y `xml2` para la descarga).

## Datos

- `data/fuentes/urgencias_mensajes_2006_2026.json.gz`: historial de tramitación y urgencias de cada mensaje.
- `data/fuentes/periodos.csv`: gobiernos y composición del Congreso (ver `data/fuentes/LEEME.md`).
- `data/processed/` y `output/`: bases procesadas, tablas y figuras generadas por los scripts.

## Cómo citar

Bottinelli Baltra, L. (2026). *Todo es urgente: la inflación de las urgencias legislativas del Ejecutivo chileno frente a un Congreso fragmentado, 2006–2026* (Documento de trabajo N.° 9).

## Licencias

Código: MIT (`LICENSE`). Datos procesados, tablas, figuras y texto: CC BY 4.0 (`LICENSE-DATOS.md`). Los registros originales son información pública del Senado y de la Cámara de Diputadas y Diputados.
