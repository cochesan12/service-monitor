#!/usr/bin/env bash
# Uso: ./monitor.sh [--json] [servicio...]
set -u

command -v systemctl >/dev/null || { echo "Se requiere systemd" >&2; exit 1; }
json=0
if [[ ${1:-} == --json || ${1:-} == -j ]]; then
  json=1
  shift
fi
services=("$@")
(( ${#services[@]} )) || services=(ssh cron)
log="${LOG_FILE:-services.log}"
status=0
log_failed=0
names=()
states=()

json_string() {
  local value=${1//\\/\\\\}
  value=${value//\"/\\\"}
  value=${value//$'\n'/\\n}
  value=${value//$'\r'/\\r}
  value=${value//$'\t'/\\t}
  printf '"%s"' "$value"
}

for service in "${services[@]}"; do
  state=$(systemctl is-active "$service" 2>/dev/null) || true
  state=${state:-unknown}
  [[ $state == active ]] || status=1
  names+=("$service")
  states+=("$state")
  printf -v row '%s | %s | %s' "$(date '+%F %T')" "$service" "$state"
  if (( json )); then
    if ! printf '%s\n' "$row" >> "$log"; then
      printf 'No se pudo escribir el registro: %s\n' "$log" >&2
      log_failed=1
    fi
  else
    if ! printf '%s\n' "$row" | tee -a "$log"; then
      log_failed=1
    fi
  fi
done

if (( json )); then
  printf '{"services":['
  for i in "${!names[@]}"; do
    (( i == 0 )) || printf ','
    printf '{"name":'
    json_string "${names[i]}"
    printf ',"state":'
    json_string "${states[i]}"
    printf '}'
  done
  printf '],"all_active":%s}\n' "$([[ $status == 0 ]] && printf true || printf false)"
fi
(( log_failed == 0 )) || exit 2
exit "$status"
