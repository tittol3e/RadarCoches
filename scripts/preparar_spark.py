"""Exporta una práctica sintética aislada para el laboratorio de Spark."""

from pathlib import Path
from tempfile import TemporaryDirectory

from actividad_ingesta.pipeline.distributed import export_analytics
from actividad_ingesta.pipeline.lab import Lab


def main():
    salida = Path("data/spark")
    salida.mkdir(parents=True, exist_ok=True)
    with TemporaryDirectory(dir=salida) as temporal:
        lab = Lab(Path(temporal), practice_seed=42)
        for revision in range(3):
            lab.run_revision(revision)
        exportacion = export_analytics(lab.root)
        destino = salida / "anuncios.parquet"
        Path(exportacion["parquet"]).replace(destino)
    print(f"{destino} | {exportacion['unique_ads']} anuncios")


if __name__ == "__main__":
    main()
