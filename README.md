# Service Monitor

**Requisitos:** Bash + systemd

## Uso

```bash
bash monitor.sh ssh cron
bash monitor.sh --json ssh cron
```

La salida JSON contiene el nombre y el estado de cada servicio, además del campo
`all_active`. En ambos formatos se sigue agregando una línea a `services.log`; puedes
cambiar el destino con `LOG_FILE=/ruta/archivo.log`. El comando devuelve `0` si todos
están activos, `1` si alguno no lo está y `2` si no pudo escribir el registro.

Proyecto educativo de administración de infraestructura. Autor: [cochesan12](https://github.com/cochesan12)
