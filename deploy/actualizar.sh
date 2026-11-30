#!/usr/bin/env bash
# Actualiza GastroMind en el servidor con lo último de main (lo llama GitHub Actions: .github/workflows/deploy.yml).
# También se puede correr a mano por SSH: bash ~/gastromind/GastroMind-SpringBoot/deploy/actualizar.sh
# RECREAR_BASE=true fuerza una base limpia con el seed (después de una prueba de carga o antes de una demo).
#   1. Trae main de los dos repos (Spring y Django).
#   2. Si cambió el esquema o el seed, recrea la base (PostgreSQL solo los carga con el volumen vacío).
#      En el servidor de demo eso borra los datos de prueba; con datos reales, se usaría una migración.
#   3. Recompila lo que cambió y levanta los contenedores.
#   4. Comprueba que el sitio, Spring y Django respondan; si no, sale con error y el workflow queda en rojo.
set -euo pipefail

RAIZ="${GASTROMIND_DIR:-$HOME/gastromind}"
SPRING="$RAIZ/GastroMind-SpringBoot"
COMPOSE=(docker compose -f "$SPRING/docker-compose.prod.yml" --env-file "$SPRING/deploy/.env.prod" --project-directory "$SPRING")

# Un despliegue a la vez (los dos repos pueden mergear casi juntos)
exec 9>"$RAIZ/.despliegue.lock"
flock -w 900 9 || { echo "Otro despliegue no terminó en 15 minutos"; exit 1; }

echo "== 1/4 Código de main"
git -C "$SPRING" pull --ff-only
git -C "$RAIZ/GastroMind-Django" pull --ff-only
echo "Spring: $(git -C "$SPRING" log --oneline -1)"
echo "Django: $(git -C "$RAIZ/GastroMind-Django" log --oneline -1)"

echo "== 2/4 Base de datos"
HUELLA_ARCHIVO="$RAIZ/.huella_base"
HUELLA=$(cat "$SPRING/docs/script_database.sql" "$SPRING/docs/seed_demo.sql" | sha256sum | cut -d' ' -f1)
if [ "${RECREAR_BASE:-}" = "true" ]; then
  echo "Se pidió recrear la base (por ejemplo, después de una prueba de carga o antes de una demo)"
  "${COMPOSE[@]}" down -v
elif [ "$(cat "$HUELLA_ARCHIVO" 2>/dev/null)" != "$HUELLA" ]; then
  echo "Cambió el esquema o el seed: se recrea la base de demostración"
  "${COMPOSE[@]}" down -v
else
  echo "Sin cambios en el esquema ni en el seed: se conservan los datos"
fi

echo "== 3/4 Compilar y levantar"
"${COMPOSE[@]}" up -d --build --remove-orphans
# nginx resuelve spring y django una sola vez al arrancar: si se recrearon (nueva IP), el proxy seguiría
# apuntando a la vieja y respondería 502. Reiniciarlo hace que los vuelva a buscar.
"${COMPOSE[@]}" restart proxy
echo "$HUELLA" > "$HUELLA_ARCHIVO"
docker image prune -f >/dev/null

echo "== 4/4 Comprobar"
# Espera a Spring (/api/mesas) y a Django (/api/catalogo/productos/): si solo se reinició uno de los dos,
# comprobar antes de que gunicorn termine de arrancar daba un 502 y el CD salía en rojo con el servidor sano
for i in $(seq 1 60); do
  [ "$(curl -s -o /dev/null -w '%{http_code}' http://localhost/api/mesas)" = "401" ] \
    && [ "$(curl -s -o /dev/null -w '%{http_code}' http://localhost/api/catalogo/productos/)" = "401" ] && break
  sleep 5
done
ok=true
for ruta in /salud / /catalogo/ /api/mesas /api/catalogo/productos/; do
  codigo=$(curl -s -o /dev/null -w '%{http_code}' "http://localhost$ruta")
  case "$ruta:$codigo" in
    /api/*:401|/salud:200|/:200|/catalogo/:200) echo "  $ruta -> $codigo ok" ;;
    *) echo "  $ruta -> $codigo FALLA"; ok=false ;;
  esac
done
"${COMPOSE[@]}" ps --format "table {{.Service}}\t{{.Status}}"
$ok || { echo "El despliegue no quedó sano"; exit 1; }
echo "Despliegue listo: $(date '+%d/%m/%Y %H:%M')"
