# Despliegue en AWS (EC2 t3.small)

GastroMind completo en una sola instancia EC2 con Docker Compose, accesible desde internet por la IP pública. Es el mismo código y los mismos contenedores que en local (`docker-compose.yml`); para producción se usa `docker-compose.prod.yml`.

## Arquitectura

```
                Internet (navegador, app Android)
                              │  http://IP  (puerto 80)
                    ┌─────────▼──────────┐
                    │  proxy  (nginx)     │  deploy/nginx/gastromind.conf
                    └─┬──────┬──────┬────┬┘
          /           │      │      │    │  /api/
   ┌──────────────────▼┐ ┌───▼────┐ │  ┌─▼───────────────┐
   │ web (Operación)   │ │catalogo│ │  │ spring :8080     │  Spring Boot 4.1, Java 21
   │ React + nginx     │ │ React  │ │  └────────┬─────────┘
   └───────────────────┘ └────────┘ │ /api/catalogo/
                       /catalogo/   │  ┌────────▼─────────┐
                                    └──► django :8000     │  Django 5.2 + gunicorn
                                       └────────┬─────────┘
                                       ┌────────▼─────────┐
                                       │ db  PostgreSQL 16 │  volumen db-data (no se expone)
                                       └──────────────────┘
                 Instancia EC2 t3.small · Ubuntu 24.04 · 2 vCPU · 2 GB RAM + 2 GB swap
```

- **Una sola puerta (puerto 80).** nginx reparte por ruta. Como todo sale del mismo dominio, el navegador no necesita CORS, y en el *security group* solo se abren el 22 y el 80.
- **La base no se expone.** PostgreSQL solo es visible dentro de la red de Docker.
- **Memoria acotada.** Spring usa hasta 512 MB de heap, Django corre 2 *workers* de gunicorn y PostgreSQL 384 MB. Con el swap de 2 GB alcanza para compilar y correr.

| Archivo | Para qué |
|---|---|
| `docker-compose.prod.yml` | Los 6 contenedores de producción: db, spring, django, web, catalogo y proxy |
| `deploy/nginx/gastromind.conf` | El proxy de entrada: rutas, cabeceras y `/salud` |
| `deploy/.env.prod.example` | Plantilla de variables. En el servidor se copia a `deploy/.env.prod`, que **no se sube** |
| `deploy/preparar_servidor.sh` | Instala Docker, crea el swap y clona los repos (una sola vez) |
| `GastroMind-Django/frontend/Dockerfile` | Compila el panel de Catálogo para publicarlo en `/catalogo/` |

## 1. Crear la instancia (consola de AWS)

1. Entrar a la consola, elegir la región **us-east-2 (Ohio)** o **us-east-1 (N. Virginia)** y abrir **EC2 → Launch instance**.
2. **Name:** `gastromind-prod`.
3. **AMI:** Ubuntu Server 24.04 LTS (64-bit x86).
4. **Instance type:** `t3.small`.
5. **Key pair:** *Create new key pair* → `gastromind-key`, tipo RSA, formato `.pem`. Guardar el archivo (no se sube a ningún repo).
6. **Network settings → Edit → Security group** `gastromind-sg`:
   - SSH (22): **My IP**.
   - HTTP (80): **Anywhere (0.0.0.0/0)**.
7. **Storage:** 20 GB gp3.
8. **Launch instance**.
9. **IP fija:** EC2 → *Elastic IPs* → *Allocate* → *Associate* con `gastromind-prod`. Esa IP es la que va en el `.env.prod` y en la app.

> **Costo:** la t3.small se cobra por hora mientras está encendida, y la IP elástica también. Revisar en *Billing* si la cuenta tiene capa gratuita o créditos, y crear una **alerta de presupuesto** (*Billing → Budgets*) de pocos dólares. **Después de la sustentación, detener o terminar la instancia y liberar la IP elástica.**

## 2. Preparar el servidor (una vez)

Desde PowerShell, en la carpeta donde está la llave:

```powershell
ssh -i gastromind-key.pem ubuntu@IP_ELASTICA
```

Si Windows reclama permisos de la llave: clic derecho en el `.pem` → Propiedades → Seguridad → dejar solo a tu usuario.

Ya en el servidor:

```bash
curl -fsSL https://raw.githubusercontent.com/diegoz-netizen/GastroMind-SpringBoot/main/deploy/preparar_servidor.sh -o preparar_servidor.sh
bash preparar_servidor.sh
exit
```

Volver a entrar por SSH para que el usuario pueda usar `docker` sin `sudo`.

## 3. Variables de producción

```bash
cd ~/gastromind/GastroMind-SpringBoot
nano deploy/.env.prod
```

- `PUBLIC_HOST=IP_ELASTICA` y `PUBLIC_URL=http://IP_ELASTICA`.
- `DB_PASSWORD`, `JWT_SECRET` y `DJANGO_SECRET_KEY`: una clave **nueva** para cada una, generada con `openssl rand -hex 32`. No reutilizar las de local.
- Correo: los mismos datos del Gmail del proyecto, si se quiere que lleguen las invitaciones. Vacío = no se envían.
- `SEED_DEMO`: dejarlo así para la sustentación (carga los datos de demostración). Para una base vacía, `SEED_DEMO=/dev/null`.

> Con el seed de demostración, las cuentas de prueba del repositorio (públicas) quedan activas en internet. Está bien para la demo, pero la instancia debe apagarse después.

## 4. Levantar GastroMind

```bash
docker compose -f docker-compose.prod.yml --env-file deploy/.env.prod up -d --build
```

La primera vez compila Spring, Django y las dos webs (10 a 15 minutos en una t3.small). Después:

```bash
docker compose -f docker-compose.prod.yml --env-file deploy/.env.prod ps      # los 6 en "running"/"healthy"
curl http://localhost/salud                                                    # ok
docker compose -f docker-compose.prod.yml --env-file deploy/.env.prod logs -f spring   # Ctrl+C para salir
```

## 5. Comprobar desde fuera

| URL | Qué debe salir |
|---|---|
| `http://IP_ELASTICA/` | Ingreso de la web de **Operación** |
| `http://IP_ELASTICA/catalogo/` | Ingreso del panel de **Catálogo y costos** |
| `http://IP_ELASTICA/api/mesas` | `401` (pide token): Spring responde |
| `http://IP_ELASTICA/api/catalogo/productos/` | `401`: Django responde |

Probarlo también desde el celular con datos móviles, fuera del wifi de casa.

## 6. App Android apuntando a AWS

En la PC, en `GastroMind-Kotlin`:

```powershell
.\gradlew.bat :app:assembleDebug -Pgastromind.apiUrl=http://IP_ELASTICA/ -Pgastromind.djangoUrl=http://IP_ELASTICA/
```

El APK queda en `app/build/outputs/apk/debug/app-debug.apk`. La versión *debug* permite HTTP sin cifrar; para HTTPS hace falta un dominio (paso 8).

## 7. Actualizar después de un cambio

```bash
cd ~/gastromind/GastroMind-SpringBoot && git pull
cd ../GastroMind-Django && git pull
cd ../GastroMind-SpringBoot
docker compose -f docker-compose.prod.yml --env-file deploy/.env.prod up -d --build
```

La base se conserva en el volumen `db-data`. Para empezar de cero, con el seed recién cargado: `docker compose -f docker-compose.prod.yml --env-file deploy/.env.prod down -v` y volver a levantarla.

## 7.1 Despliegue automático (CI/CD)

Desde el 28/11, actualizar es automático. El flujo completo es:

```
PR revisado → merge a main → CI en verde (pruebas, esquema y seed) → «CD - Despliegue en AWS» → servidor actualizado
```

- `.github/workflows/deploy.yml` (en Spring y en Django) se dispara cuando el CI de `main` termina **en verde**. Si una prueba falla, no se despliega.
- El workflow entra por SSH y corre `deploy/actualizar.sh`:
  - trae `main` de los dos repos;
  - si cambió el esquema o el seed, recrea la base; si no, conserva los datos;
  - recompila y levanta los contenedores;
  - comprueba que respondan `/`, `/catalogo/`, `/api/` y `/api/catalogo/`.
- También se puede lanzar a mano: pestaña **Actions** → «CD - Despliegue en AWS» → **Run workflow**.
- Cada despliegue queda registrado en **Deployments** → `produccion`.

**Configuración (una vez, la hace el dueño del repo):**
1. En **los dos repos** (GastroMind-SpringBoot y GastroMind-Django): *Settings* → *Secrets and variables* → *Actions* → *New repository secret*:
   - `EC2_HOST` = la IP elástica (por ejemplo `18.189.125.95`);
   - `EC2_SSH_KEY` = el contenido completo de `gastromind-key.pem`, incluidas las líneas `-----BEGIN…` y `-----END…`.
2. En AWS, *Security group* `gastromind-sg` → regla **SSH (22)** → *Source* `0.0.0.0/0`. GitHub Actions sale desde IPs que cambian en cada ejecución, así que no se puede limitar a una IP. El servidor solo acepta la llave (Ubuntu en EC2 trae desactivado el acceso por contraseña), y la llave vive solo en tu PC y en los secretos de GitHub.

## 8. Opcional: dominio y HTTPS

Con un dominio apuntando a la IP elástica, se agrega Certbot (Let's Encrypt) delante de nginx y se abre el 443 en el *security group*. No es necesario para la sustentación.

## Problemas comunes

| Síntoma | Causa y solución |
|---|---|
| La compilación se corta o la instancia se congela | Falta memoria: revisar que el swap esté activo (`free -h`). |
| `502 Bad Gateway` recién levantado | Spring tarda unos 40 s en arrancar; esperar y recargar. Si sigue: `logs spring`. |
| `400 Bad Request` en `/api/catalogo/` | `PUBLIC_HOST` no coincide con la IP o el dominio usado. Corregir el `.env.prod` y volver a levantar. |
| No carga desde el celular | El *security group* no tiene el 80 abierto a `0.0.0.0/0`. |
| `ssh: connection timed out` | Cambió tu IP pública: actualizar la regla SSH (22) a *My IP*. |

## Evidencias para el informe

Guardarlas en `INTEGRADOR/Evidencias/06_Despliegue_AWS`:
- la consola de EC2 con la instancia *running* y su tipo `t3.small`;
- el *security group* con las reglas 22 y 80;
- la salida de `docker compose ps` con los 6 contenedores;
- `free -h` con el swap;
- las dos webs abiertas con la IP pública;
- la app en el celular conectada a AWS.
