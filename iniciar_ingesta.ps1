param(
    [ValidateSet('local','datos','apis','batch','kafka','distributed')][string]$Modo = 'local',
    [ValidateRange(0,3)][int]$Revision = 0,
    [switch]$Volumen
)
$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot
$radarPython = '.\.venv\Scripts\python.exe'
$fuentes = if ($env:RADAR_LAB_DIR) { $env:RADAR_LAB_DIR } else { Join-Path $PSScriptRoot 'data/ingesta/fuentes' }
$batch = if ($env:RADAR_BATCH_DIR) { $env:RADAR_BATCH_DIR } else { Join-Path $PSScriptRoot 'data/ingesta/batch' }
switch ($Modo) {
    'local' {
        $ejercicio = if ($Volumen) { 'volume' } else { 'demo' }
        & $radarPython -m actividad_ingesta.pipeline $ejercicio --root data/laboratorio
    }
    'datos' {
        & $radarPython -m actividad_ingesta.pipeline simulate --root $fuentes --revision $Revision
    }
    'apis' {
        $directorioAnterior = $env:RADAR_LAB_DIR
        $env:RADAR_LAB_DIR = $fuentes
        Write-Host 'APIs DEMO en 127.0.0.1:8771 y :8772; Ctrl+C detiene ambas.'
        try { & $radarPython scripts/run_source_apis.py }
        finally { $env:RADAR_LAB_DIR = $directorioAnterior }
    }
    'batch' {
        & $radarPython -m actividad_ingesta.pipeline batch --root $batch
    }
    'kafka' { docker compose -f actividad_ingesta/docker-compose.yml up -d }
    'distributed' {
        if ($Volumen) { & $radarPython scripts/run_distributed.py --volume }
        else { & $radarPython scripts/run_distributed.py }
    }
}
exit $LASTEXITCODE
