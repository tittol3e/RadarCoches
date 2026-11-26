param([string]$Parquet)

$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot
$radarSparkData = Join-Path $PSScriptRoot 'data/spark'
New-Item -ItemType Directory -Force -Path $radarSparkData | Out-Null

if ($Parquet) {
    $destino = Join-Path $radarSparkData 'anuncios.parquet'
    $origen = Get-Item -LiteralPath $Parquet
    if ($origen.PSIsContainer) { throw 'Indica un archivo Parquet de la ingesta.' }
    if ($origen.FullName -ne $destino) {
        Copy-Item -LiteralPath $origen.FullName -Destination $destino -Force
    }
} else {
    $radarPython = Join-Path $PSScriptRoot '.venv/Scripts/python.exe'
    & $radarPython -m scripts.preparar_spark
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}

docker compose -f actividad_ingesta/spark/compose.yml up -d --build
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
Write-Host 'JupyterLab: http://127.0.0.1:8888'
Write-Host 'Token: docker compose -f actividad_ingesta/spark/compose.yml exec spark jupyter server list'
