-- Ejecutar desde la raíz del proyecto después de la carga batch.
SELECT source, count(*) AS anuncios
FROM read_parquet('data/ingesta/batch/anuncios.parquet')
GROUP BY source
ORDER BY source;

SELECT marca, modelo, count(*) AS anuncios,
       round(avg(precio_centimos) / 100, 2) AS precio_medio_eur
FROM read_parquet('data/ingesta/batch/anuncios.parquet')
GROUP BY marca, modelo
ORDER BY anuncios DESC, marca, modelo;
