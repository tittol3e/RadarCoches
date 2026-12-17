# Cómo llegan los anuncios de RadarCoches a JuanCAR

[Diagrama de la ingesta](DIAGRAMA_INGESTA.md) · [Guía para ejecutar RadarCoches](GUIA_PRESENTACION_PROFESOR.md) · [Volver al inicio](../README.md)

Para explicar mi proyecto de Big Data Aplicado voy a usar un caso sencillo. Estoy mirando un Peugeot 308 de Málaga que cuesta **8.032 €**. Al volver a consultar el anuncio, el precio ha bajado a **7.932 €**. Me interesa saber cuánto ha bajado, conservar el precio anterior y seguir viendo un solo coche en el inventario.

Esa es la parte de la ingesta que quiero enseñar. RadarCoches recoge los anuncios y guarda sus cambios. En la demostración de clase, JuanCAR usa el último precio validado para calcular qué margen quedaría si se vendiera el coche.

## Cómo resuelvo lo que pide la práctica

### 1. Simular dos fuentes de datos

Para poder repetir la prueba sin depender de un portal de pago, uso dos API con datos sintéticos, `demo_a` y `demo_b`. Cada una empieza con cinco coches. Puedo consultar el inventario en `/ads` o pedir las novedades en `/changes`.

Las dos API funcionan en local. El enunciado propone Render como ejemplo de alojamiento. En esta demostración no hay un despliegue en Render ni se extraen anuncios de portales reales.

### 2. Leer las novedades con dlt

Para saber por dónde seguir, dlt guarda un cursor por cada fuente. Es como dejar un marcador en cada portal. Si uno publica un anuncio nuevo, puedo leerlo sin volver a pedir todos los anteriores.

Durante la lectura fijo un límite para que las páginas de una misma consulta sean coherentes. Si llega otro cambio después de ese límite, entrará en la siguiente revisión. Los eventos pasan a `landing.duckdb` con `merge` por `event_id` y quedan en una cola persistente antes del envío.

### 3. Sincronizar los cambios con Kafka

Kafka me permite separar el momento en que llega un cambio del momento en que lo proceso. El productor envía el mensaje con la fuente y el ID del anuncio como clave. El consumidor lee el evento, comprueba su huella y actualiza la ficha si la versión es más reciente.

Por ejemplo, si recibo dos veces la misma bajada de 100 €, la ficha sigue marcando 7.932 €. Si llega otra versión del anuncio con un precio distinto, esa sí se guarda. Así puedo distinguir un reenvío de una actualización.

### 4. Guardar y consultar los datos

En SQLite se conservan la cola, las fichas y sus versiones. En DuckDB puedo consultar la tabla `anuncios` para ver qué hay ahora y la tabla `historial` para saber qué ha cambiado. El inventario vigente también se exporta a `anuncios.parquet`.

Para enseñar las bajadas, esta consulta se puede ejecutar en `analitica.duckdb`. Divido entre 100 porque los importes se guardan en céntimos.

```sql
SELECT source, id, version,
       old_price / 100.0 AS antes_eur,
       new_price / 100.0 AS ahora_eur,
       (old_price - new_price) / 100.0 AS bajada_eur
FROM historial
WHERE old_price > new_price
ORDER BY source, id, version;
```

## Qué se ve en la demostración

En la versión de clase, Airflow ejecuta en orden la preparación de las fuentes, la extracción, el envío a Kafka, el consumo y la validación. Cada vez que pulso el botón de la pantalla de ingesta se ejecuta una revisión. Si falta algún evento o el inventario no cuadra, JuanCAR conserva la última revisión válida.

Estos son los resultados del ensayo local del 16 de diciembre de 2026 con Kafka y Airflow. La tabla muestra los anuncios vigentes y los eventos acumulados al terminar cada revisión.

| Revisión | Acción | Anuncios vigentes | Eventos | Posición confirmada | Pendientes |
|---|---|---:|---:|---:|---:|
| 0 | Cargar 10 anuncios | 10 | 10 | 10 | 0 |
| 1 | Añadir 2 anuncios | 12 | 12 | 12 | 0 |
| 2 | Aplicar 2 cambios de precio | 12 | 14 | 14 | 0 |
| 3 | Repetir sin cambios | 12 | 14 | 14 | 0 |

**¿Por qué hay 14 eventos y solo 12 coches?** Hay 12 altas y dos bajadas de precio. Las dos bajadas corresponden a coches que ya estaban en el inventario. En la última revisión se mantiene la misma huella del inventario que en la anterior. Al repetir la carga sin novedades, el resultado se conserva.

En la partición de este ensayo, los 14 mensajes ocupan las posiciones del 0 al 13. El consumidor ha confirmado la posición 14, que es la siguiente que le tocaría leer. Como coincide con el final del registro, quedan cero pendientes.

## Qué cambia en el cálculo de JuanCAR

Al marcar **Solo bajadas** salen dos Peugeot 308. Elijo el de Málaga de 2012, con 99.204 km. Para comparar, mantengo la misma reventa prevista de **9.200 €** y los mismos **600 €** de preparación.

| Concepto | Antes de la bajada | Después de la bajada |
|---|---:|---:|
| Precio anunciado | 8.032 € | 7.932 € |
| Compra y preparación | 8.632 € | 8.532 € |
| Margen estimado antes del ajuste fiscal | 568 € | 668 € |

La diferencia son los mismos 100 € que ha bajado el anuncio. Los 9.200 € los pongo como supuesto para hacer la cuenta. El informe solo encuentra dos comparables útiles y exige al menos cuatro para dar un intervalo de mercado. Por eso puedo explicar de dónde salen los 668 €, pero no asegurar que el coche se vaya a vender a ese precio.

## Qué se puede probar desde GitHub

Este repositorio incluye las [API simuladas](../actividad_ingesta/pipeline/apis.py), la [ingesta con dlt y Kafka](../actividad_ingesta/pipeline/distributed.py), el [control de versiones](../actividad_ingesta/pipeline/storage.py) y las [consultas de ejemplo](../actividad_ingesta/consultas/ejemplos.sql). La [guía de ejecución](GUIA_PRESENTACION_PROFESOR.md) explica cómo probar la carga por lotes y la integración distribuida.

La pantalla de JuanCAR y el flujo de Airflow pertenecen a la ampliación local que uso en clase. Su código queda fuera de esta actualización. El ensayo se hizo en un solo equipo y con ejecuciones manuales. Queda por probar cómo se recupera el sistema ante una caída real del servidor de Kafka.
