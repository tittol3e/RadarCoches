---
marp: true
theme: gaia
paginate: true
style: |
  section { background: #f5f9f8; color: #15263a; }
  h1, h2 { color: #00695c; }
---

<!-- _class: lead -->
<!-- _paginate: false -->

# Spark y Databricks

**RadarCoches · Ingeniería de datos**

Cómo los anuncios de coches se convierten en datos para análisis

---

## Un inventario que cambia

- Dos APIs publican altas de anuncios y cambios de precio.
- La ingesta lee los cambios desde el último cursor y actualiza el inventario.
- El archivo Parquet permite que Spark calcule el número de coches y el precio medio por fuente.

---

## Spark como motor de procesamiento

- Spark SQL convierte las operaciones de un DataFrame en un plan de ejecución.
- El driver coordina el trabajo. Los ejecutores procesan las particiones.
- Structured Streaming permite procesar datos incrementales y MLlib añade herramientas de aprendizaje automático.

<!-- Fuente https://spark.apache.org/docs/4.1.1/ -->

---

## Arquitectura Data Lakehouse

- El almacenamiento de objetos conserva archivos y tablas.
- Una capa de tablas aporta transacciones, control del esquema y versiones.
- La ingeniería de datos, las consultas SQL y el aprendizaje automático pueden usar los mismos datos gobernados.

<!-- Fuente https://docs.databricks.com/aws/en/lakehouse/ -->

---

## Delta Lake e historial de precios

- Delta Lake añade un registro de transacciones a los archivos Parquet de una tabla.
- Una adaptación de RadarCoches podría aplicar altas y cambios de precio con `MERGE` por fuente e ID, comprobando la versión del cambio.
- El historial de versiones de la tabla permite consultar instantáneas anteriores mientras se conserven los archivos necesarios.

<!-- Fuente https://docs.databricks.com/aws/en/delta/ -->

---

## Unity Catalog y acceso a los datos

- Los catálogos y esquemas organizan tablas y volúmenes.
- Unity Catalog gestiona permisos y registra el linaje de operaciones compatibles.
- En la práctica, el cuaderno lee el Parquet sintético desde un volumen. Una versión de producción podría publicar tablas de inventario y precios con permisos separados.

<!-- Fuente https://docs.databricks.com/aws/en/data-governance/unity-catalog/ -->

---

## Cuadernos, trabajos y SQL

| Componente | Papel en RadarCoches |
| --- | --- |
| Cuaderno PySpark | Explorar anuncios, revisar el esquema y probar consultas |
| Lakeflow Jobs | Programar la actualización del inventario y sus agregados |
| Databricks SQL | Consultar los precios y alimentar un cuadro de mandos |

<!-- Fuentes https://docs.databricks.com/aws/en/jobs/ y https://docs.databricks.com/aws/en/sql/ -->

---

## Demostración y monitorización

- Leer el Parquet y filtrar precios con PySpark.
- Agrupar por fuente y comprobar el recuento y el precio medio.
- Seguir la lectura, el filtro y la agregación en Spark UI o en el perfil de la consulta de Databricks.

[Temario de Spark](https://aitor-medrano.github.io/iabd/spark/spark.html) · [Apache Spark](https://spark.apache.org/docs/4.1.1/) · [Databricks Lakehouse](https://docs.databricks.com/aws/en/lakehouse/)
