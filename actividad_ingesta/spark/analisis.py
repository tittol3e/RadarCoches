import argparse

from pyspark.sql import SparkSession, functions as F


def analizar_anuncios(spark, ruta):
    anuncios = spark.read.parquet(ruta)
    anuncios.printSchema()
    validos = anuncios.filter(F.col("precio_centimos") > 0).select(
        "source", "id", "version", "marca", "modelo", "precio_centimos"
    )
    validos.createOrReplaceTempView("anuncios_validos")
    resumen = spark.sql("""
        SELECT source, COUNT(*) AS anuncios,
               ROUND(AVG(precio_centimos) / 100, 2) AS precio_medio_eur
        FROM anuncios_validos
        GROUP BY source
    """)
    resumen.explain("formatted")
    resumen.show()
    return resumen


def analizar_quijote(spark, ruta):
    lineas = spark.read.text(ruta)
    menciones = lineas.filter(F.col("value").contains("Quijote"))
    menciones.explain("formatted")
    total = lineas.count()
    coincidencias = menciones.count()
    print(f"Líneas totales: {total}. Líneas con Quijote: {coincidencias}.")
    menciones.show(5, truncate=75)
    return total, coincidencias


def main():
    parser = argparse.ArgumentParser(description="Práctica PySpark de RadarCoches")
    parser.add_argument("ejercicio", choices=("anuncios", "quijote"))
    parser.add_argument("entrada")
    parser.add_argument("--monitorizar", action="store_true")
    args = parser.parse_args()
    spark = SparkSession.builder.appName(f"RadarCoches-{args.ejercicio}").getOrCreate()
    try:
        spark.sparkContext.setLogLevel("WARN")
        print(f"Spark {spark.version} | {spark.sparkContext.master}")
        print(f"Spark UI: {spark.sparkContext.uiWebUrl}", flush=True)
        if args.ejercicio == "anuncios":
            analizar_anuncios(spark, args.entrada)
        else:
            analizar_quijote(spark, args.entrada)
        if args.monitorizar:
            input("Pulsa Intro para cerrar Spark UI y terminar. ")
    finally:
        spark.stop()


if __name__ == "__main__":
    main()
