# Fuentes

| Archivo | Contenido | Origen |
|---|---|---|
| `urgencias_mensajes_2006_2026.json.gz` | Para cada mensaje presidencial ingresado entre 2006 y 2026: boletín, título, fecha de ingreso, cámara de origen, etapa y estado; todas sus urgencias (tipo, fecha y cámara de ingreso, fecha y cámara de retiro) y todos sus trámites (fecha, descripción, etapa, cámara). | Lista de mensajes por año de los datos abiertos de la Cámara de Diputadas y Diputados (`retornarMensajesXAnno`) e historial de cada boletín del servicio de datos del Senado (`tramitacion.php`), descargados el 1 de diciembre de 2026. Se reconstruye con `R/00_descarga.R`. |
| `periodos.csv` | Gobiernos, coalición, escaños del oficialismo en la Cámara y el Senado al inicio de cada período y número efectivo de partidos en la Cámara. | Resultados oficiales de las elecciones parlamentarias de 2005, 2009, 2013, 2017, 2021 y 2025; número efectivo de partidos del Documento de trabajo N.° 4 (https://doi.org/10.5281/zenodo.23924456). |
