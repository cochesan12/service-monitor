#!/usr/bin/env bash
# Uso: ./monitor.sh [servicio...]
set -u
command -v systemctl >/dev/null || { echo "Se requiere systemd" >&2; exit 1; }
services=("$@")
(( ${#services[@]} )) || services=(ssh cron)
log="${LOG_FILE:-services.log}"
status=0
for s in "${services[@]}"; do
  state=$(systemctl is-active "$s" 2>/dev/null)
  state=${state:-unknown}
  [[ $state == active ]] || status=1
  printf '%s | %s | %s\n' "$(date '+%F %T')" "$s" "$state" | tee -a "$log"
done
exit $status
