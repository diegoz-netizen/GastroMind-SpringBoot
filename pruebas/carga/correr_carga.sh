#!/usr/bin/env bash
# GastroMind - prueba de carga por restaurantes (Linux / macOS). Misma prueba que correr_carga.ps1.
#   ./correr_carga.sh localhost normal 60          # prueba corta en local
#   ./correr_carga.sh 18.189.125.95                # normal, hora punta y capacidad contra AWS (~22 min)
# Requisitos: JMeter 5.6.x (variable JMETER o "jmeter" en el PATH; en Arch: yay -S jmeter) y Java 17 o 21
# (JMeter 5.6 trae Groovy 3, que no corre en Java 25; elegir con JAVA_HOME). Python 3 para el resumen.
set -euo pipefail
SERVIDOR="${1:-localhost}"; ESCENARIOS="${2:-normal,punta,capacidad}"; DURACION="${3:-0}"; PUERTO="${PUERTO:-80}"
AQUI="$(cd "$(dirname "$0")" && pwd)"
JM="${JMETER:-jmeter}"
CLAVE=$(grep -oE 'admin\.central@\S+\s+/\s+\S+' "$AQUI/../../docs/seed_demo.sql" | head -1 | awk '{print $3}')
RES="$AQUI/resultados/${SERVIDOR//[^A-Za-z0-9.-]/_}_$(date +%Y%m%d_%H%M)"; mkdir -p "$RES"

# nombre restaurantes segundos pCrear pServir pCocina pMerma pReporte
declare -A DEF=(
  [normal]="normal 5 300 0.02 0.30 0.35 0.05 0.20"
  [punta]="hora_punta 5 300 0.05 0.50 0.60 0.08 0.30"
  [capacidad]="capacidad_10 10 240 0.02 0.30 0.35 0.05 0.20;capacidad_20 20 240 0.02 0.30 0.35 0.05 0.20;capacidad_40 40 240 0.02 0.30 0.35 0.05 0.20"
)
PROPS=$(mktemp); trap 'rm -f "$PROPS"' EXIT
for esc in ${ESCENARIOS//,/ }; do
  IFS=';' read -ra corridas <<< "${DEF[$esc]}"
  for c in "${corridas[@]}"; do
    read -r n r s pc ps pco pm pr <<< "$c"; [ "$DURACION" -gt 0 ] && s=$DURACION
    echo "--- $n: $r restaurantes, $((r * 15)) personas, $s s ---"
    printf '%s\n' "servidor=$SERVIDOR" "puerto=$PUERTO" "restaurantes=$r" "duracion=$s" "rampa=60" "clave=$CLAVE" \
      "carpeta=$AQUI" "pCrear=$pc" "pServir=$ps" "pCocina=$pco" "pMerma=$pm" "pReporte=$pr" > "$PROPS"
    "$JM" -n -t "$AQUI/GastroMind_Restaurantes.jmx" -q "$PROPS" -l "$RES/$n.jtl" -e -o "$RES/$n" > "$RES/${n}_consola.txt" 2>&1 || true
    python3 - "$RES/$n" "$n" "$r" <<'PY'
import json, sys
t = json.load(open(f"{sys.argv[1]}/statistics.json"))["Total"]
ok = "SI" if t["pct2ResTime"] < 500 and t["errorPct"] < 1 else "NO"
print(f'{sys.argv[2]}: {t["sampleCount"]} peticiones, {t["throughput"]:.1f} req/s, error {t["errorPct"]:.2f} %, '
      f'media {t["meanResTime"]:.0f} ms, p95 {t["pct2ResTime"]:.0f} ms, max {t["maxResTime"]:.0f} ms -> cumple: {ok}')
PY
  done
done
echo "Reportes HTML: $RES/<escenario>/index.html"
