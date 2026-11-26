# Apache Spark en RadarCoches

Las dos fuentes de anuncios sintéticos alimentan la ingesta incremental. El
consumidor mantiene el inventario vigente y lo exporta a `anuncios.parquet`.
Spark lee esa instantánea, selecciona los campos que necesita, filtra precios
positivos y calcula el número de anuncios y el precio medio por fuente mediante
Spark SQL. El Parquet contiene el inventario vigente. El historial de cambios
está en la tabla `historial` de DuckDB.

## Docker y JupyterLab

Desde la raíz del proyecto, con Docker Desktop abierto y las dependencias Big
Data de RadarCoches instaladas (`scripts/instalar.ps1 -BigData`):

```powershell
.\iniciar_spark.ps1
```

El iniciador prepara una práctica aislada con 12 anuncios, seis por fuente, y
construye un contenedor con Python 3.12, Java 17 y PySpark 4.1.1. Para analizar
un Parquet que ya produjo dlt o el ejercicio distribuido, pasa su ruta con
`-Parquet`.

1. Obtén la URL con token mediante
   `docker compose -f actividad_ingesta/spark/compose.yml exec spark jupyter server list`.
   Abre esa URL con el host `127.0.0.1:8888` y conserva el token.
2. Abre `practica.ipynb` y ejecuta las celdas en orden. El saludo debe sumar
   5.050. Usa esta referencia para contrastar la salida del Parquet de ejemplo.

   | Fuente | Anuncios | Precio medio |
   | --- | ---: | ---: |
   | `demo_a` | 6 | 13.266,83 € |
   | `demo_b` | 6 | 16.219,50 € |

3. Para reproducir la actividad con El Quijote, descarga
   [el texto de la actividad](https://aitor-medrano.github.io/iabd/spark/resources/el_quijote.txt)
   a `data/spark/el_quijote.txt` y ejecuta las celdas correspondientes.
   Conserva los conteos que dé el archivo descargado y la coincidencia literal
   sensible a mayúsculas de la columna `value`.

## Envío con spark-submit

```powershell
docker compose -f actividad_ingesta/spark/compose.yml exec spark spark-submit --master "local[2]" --conf spark.sql.shuffle.partitions=4 analisis.py anuncios /datos/anuncios.parquet --monitorizar
docker compose -f actividad_ingesta/spark/compose.yml exec spark spark-submit --master "local[2]" --conf spark.sql.shuffle.partitions=4 analisis.py quijote /datos/el_quijote.txt --monitorizar
```

Ejecuta los comandos uno tras otro. Usa el puerto que imprima cada aplicación,
normalmente 4040 si no hay un cuaderno con Spark abierto o 4041 si 4040 está
ocupado. Abre `http://127.0.0.1:4040` o `http://127.0.0.1:4041` en Windows.
Pulsa Intro después de capturar la interfaz. Cuando termines, ejecuta
`docker compose -f actividad_ingesta/spark/compose.yml down`.

## Qué explicar en Spark UI

El driver coordina la aplicación. `SparkSession` es la entrada para DataFrames
y SQL. En PySpark clásico, `spark.sparkContext` permite acceder al contexto
de ejecución y crear RDD. `local[2]` ejecuta el trabajo con dos hilos en un
solo contenedor. En producción, un gestor como Standalone, YARN o Kubernetes
asigna recursos y los ejecutores procesan las particiones en los workers.

Spark construye un plan al encadenar las transformaciones `filter` y
`select`. Acciones como `count` o `show` materializan el resultado.
Catalyst optimiza el plan SQL. En el ejemplo de anuncios, la lectura de
Parquet puede proyectar las columnas necesarias y aplicar filtros cerca de
la lectura. Busca `Exchange` en la agregación. Indica el intercambio de
datos requerido para reunir las filas de una misma fuente. Tungsten aporta
optimizaciones de ejecución como la generación de código. Spark y Hadoop
pueden convivir usando Spark como motor y HDFS como almacenamiento.

| Vista | Qué capturar y explicar |
| --- | --- |
| Jobs | Identifica la acción que originó cada grupo de trabajos. Puede haber trabajos auxiliares para leer el esquema o ejecutar partes del plan adaptativo. |
| Stages | Abre una etapa de la lectura y otra de la agregación. Relaciona el corte con el intercambio de particiones. |
| Tasks | Anota cuántas tareas completó cada etapa y relaciona la cifra con sus particiones. Compara los bytes de entrada y los del intercambio. |
| SQL / DataFrame | Guarda el DAG o plan de la consulta y señala `Scan`, el filtro y la agregación. Compara `EXPLAIN` con el plan adaptativo que quedó tras ejecutar. |
| Executors | Registra las tareas completadas y el tiempo de cómputo que muestra el ejecutor local. |

En El Quijote, `contains` filtra cada partición sin redistribuir las líneas.
Los conteos combinan resultados parciales para obtener un total. En anuncios,
`GROUP BY source` reúne filas de la misma fuente. El número de jobs, etapas
y tareas depende del archivo, de las particiones y del plan adaptativo.
Escribe los valores de tu ejecución junto a las capturas de Jupyter y
`spark-submit`.

## Databricks y Colab

Importa `actividad_ingesta/spark/practica.ipynb` en el workspace de Databricks.
Sube el Parquet sintético y el texto del Quijote a un volumen de Unity Catalog y
ajusta las dos rutas de la celda inicial con
`/Volumes/<catalogo>/<esquema>/<volumen>/<archivo>`. El cuaderno usa el objeto
`spark` del entorno. En el perfil de la consulta captura la duración, las
tareas y el DAG que ofrece la plataforma. Conserva por separado las capturas
del entorno, la ejecución y el perfil. Para Colab, instala Java 17 y
`pyspark==4.1.1`, reinicia el kernel y apunta a los archivos subidos a
`/content`.

La [presentación en ocho diapositivas](DATABRICKS_PRESENTACION.md) explica
cómo se relacionan Spark, Delta Lake, Unity Catalog y los servicios de
Databricks. Está en formato Marp para proyectarla o exportarla.

Fuentes: [temario de Spark](https://aitor-medrano.github.io/iabd/spark/spark.html),
[documentación de Spark 4.1.1](https://spark.apache.org/docs/4.1.1/),
[Lakehouse de Databricks](https://docs.databricks.com/aws/en/lakehouse/).
