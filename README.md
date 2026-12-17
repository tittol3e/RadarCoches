# RadarCoches

Aplicación local para registrar anuncios de coches, comparar precios y calcular costes de compraventa. Incluye una práctica de ingesta con dos fuentes de anuncios sintéticos y su propio almacenamiento.

## JuanCAR e ingesta de anuncios · Big Data Aplicado

[Diagrama de la ingesta](docs/DIAGRAMA_INGESTA.md) · [Cómo funciona JuanCAR y qué muestran las pruebas](docs/JUANCAR_INGESTA.md)

¿Por qué hay 14 eventos si solo hay 12 coches? El ejemplo del Peugeot 308 muestra cómo se conserva una bajada de precio sin duplicar la ficha. La documentación distingue la ingesta disponible en este repositorio de la ampliación local con Airflow y JuanCAR.

## 1. Arrancar

Abre esta carpeta y haz doble clic en `iniciar_radarcoches.bat`. La web se abre en **http://127.0.0.1:8765**.

Si falta el entorno Python, consulta la [instalación en Windows](docs/INSTALACION_WINDOWS.md). Para detener el servidor, ejecuta `detener_radarcoches.ps1`.

## 2. Hacer la práctica de ingesta

En la web, entra en **Laboratorio de datos → Nueva práctica limpia** y sigue la [guía de presentación](docs/GUIA_PRESENTACION_PROFESOR.md). El ejercicio empieza con 10 anuncios, añade 2, registra 2 cambios de precio y conserva 12 anuncios tras repetir la ingesta.

Desde PowerShell, en la raíz del proyecto:

```powershell
.\iniciar_ingesta.ps1
.\iniciar_ingesta.ps1 -Volumen
```

Estos comandos ejecutan el ejercicio local con SQLite. Para seguir el [ejemplo del profesor](https://github.com/IES-Rafael-Alberti/bda-ejemplo-ingesta-26-27), la guía separa la [carga batch con dlt](docs/GUIA_PRESENTACION_PROFESOR.md#carga-batch-con-dlt) del recorrido con Kafka. Ambos exportan a Parquet. Si tienes GNU Make en Windows, `make ayuda` muestra los mismos pasos como objetivos.

## 3. Analizar la ingesta con Spark

Con Docker Desktop abierto, ejecuta `./iniciar_spark.ps1` desde PowerShell.
Prepara 12 anuncios sintéticos en Parquet y arranca JupyterLab. Consulta la
[práctica de Spark](docs/PRACTICA_SPARK.md) para usar `spark-submit`, observar
el DAG en Spark UI y repetir el ejercicio en Databricks.

## 4. Comprobar el proyecto

```powershell
.\probar_proyecto.ps1
```

El comando ejecuta las pruebas locales, comprueba dependencias y compilación, y guarda los resultados en `docs/evidencias/`.

## Dónde está cada cosa

| Carpeta | Contenido |
|---|---|
| `actividad_ingesta/` | Fuentes sintéticas, extracción incremental y almacenamiento de la práctica. |
| `backend/` y `frontend/` | API y web de RadarCoches. |
| `tests/` y `scripts/` | Pruebas, instalación y utilidades. |
| `ejemplos/` | Plantillas CSV y JSON para importar anuncios. |
| `docs/` | [Manual de usuario](docs/MANUAL_USUARIO.md), [arquitectura](docs/ARQUITECTURA.md), [auditoría técnica](docs/INFORME_TECNICO_AUDITORIA.md) y evidencias. Los informes de fases anteriores están en `docs/historico/`. |

`data/` y `backups/` pueden contener datos personales. El laboratorio usa bases de datos separadas para sus anuncios sintéticos.
