.DEFAULT_GOAL := ayuda
RADAR_PS ?= powershell.exe -NoProfile -ExecutionPolicy Bypass -File

.PHONY: ayuda datos datos-incremental up ingesta kafka-up kafka-demo test

ayuda:
	@echo "datos | datos-incremental | up | ingesta | kafka-up | kafka-demo | test"

datos:
	$(RADAR_PS) iniciar_ingesta.ps1 -Modo datos

datos-incremental:
	$(RADAR_PS) iniciar_ingesta.ps1 -Modo datos -Revision 1
	$(RADAR_PS) iniciar_ingesta.ps1 -Modo datos -Revision 2

up:
	$(RADAR_PS) iniciar_ingesta.ps1 -Modo apis

ingesta:
	$(RADAR_PS) iniciar_ingesta.ps1 -Modo batch

kafka-up:
	$(RADAR_PS) iniciar_ingesta.ps1 -Modo kafka

kafka-demo:
	$(RADAR_PS) iniciar_ingesta.ps1 -Modo distributed

test:
	$(RADAR_PS) probar_proyecto.ps1
