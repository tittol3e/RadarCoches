# Diagrama de la ingesta de RadarCoches y JuanCAR

[Explicación del proyecto](JUANCAR_INGESTA.md) · [Volver al inicio](../README.md)

Las dos API simulan portales de coches. En la ruta con Kafka, el productor publica las novedades y el consumidor las procesa. En la ruta por lotes, el consumidor lee la cola local directamente. Ambas rutas conservan el historial y generan un inventario consultable.

```mermaid
flowchart TD
    A["API demo_a · 5 anuncios iniciales"] --> D["dlt · lectura incremental de /changes"]
    B["API demo_b · 5 anuncios iniciales"] --> D
    D --> L[("DuckDB de entrada · landing.duckdb")]
    L --> Q["Cola persistente en SQLite"]
    Q -->|Con Kafka| P["Productor"]
    P --> K["Kafka · clave de fuente e ID"]
    K --> C["Consumidor · comprueba el identificador de evento"]
    Q -->|Por lotes| C
    C --> S[("SQLite · ficha actual e historial de versiones")]
    S --> T[("DuckDB · tablas anuncios e historial")]
    T --> F["anuncios.parquet · inventario vigente"]
    subgraph CLASE["Ampliación local de clase"]
        V{"¿Coinciden los datos con el origen?"}
        V -->|Sí| J["JuanCAR · publica la revisión validada"]
        V -->|No| U["Se mantiene la última revisión válida"]
        J --> M["Cálculo del margen e informe PDF"]
    end
    F --> V

    classDef entrada fill:#e9f1fb,stroke:#35628c,color:#143451
    classDef proceso fill:#e4f5ee,stroke:#227259,color:#143b32
    classDef aviso fill:#fff1df,stroke:#ac5917,color:#6d3511
    class A,B,D,L entrada
    class P,K,C,J,M proceso
    class V,U aviso
```

**¿Dónde entra Airflow?** En la demostración local, Airflow coordina las cinco tareas de la ruta con Kafka. Cada pulsación ejecuta una revisión del flujo `radar_juancar`.

| Orden | Tarea | Qué se puede comprobar |
|---|---|---|
| 1 | `preparar_fuentes` | Cada portal tiene preparadas las altas o modificaciones de esa revisión. |
| 2 | `extraer_dlt` | Cada fuente conserva su propio cursor y los eventos quedan guardados en DuckDB. |
| 3 | `publicar_kafka` | El productor espera la confirmación de Kafka antes de marcar el envío. |
| 4 | `consumir_duckdb_parquet` | El consumidor actualiza el historial y exporta los datos antes de confirmar la posición de lectura. |
| 5 | `validar_e_importar_juancar` | Se comparan los eventos de origen y los consumidos, el historial y el inventario exportado antes de publicar la ficha. |

## El mismo Peugeot en dos momentos

```mermaid
flowchart LR
    A["Peugeot 308 de Málaga"] --> B["Versión 1 · 8.032 €"]
    B -->|Baja 100 €| C["Versión 2 · 7.932 €"]
    B --> H["Historial · dos versiones"]
    C --> H
    C --> I["Inventario · una ficha vigente"]
```

La pareja `source` e `id` identifica la ficha. Cada versión tiene su propio `event_id`. Si vuelve a llegar el mismo evento, el consumidor lo reconoce. Si cambia el precio y llega una versión nueva, guarda el cambio.

**Código disponible en este repositorio** · [API](../actividad_ingesta/pipeline/apis.py) · [Extracción, Kafka y exportación](../actividad_ingesta/pipeline/distributed.py) · [Historial y control de duplicados](../actividad_ingesta/pipeline/storage.py)
