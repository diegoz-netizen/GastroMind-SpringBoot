# Prueba de carga por restaurantes (JMeter)

Mide si GastroMind aguanta la **operación real** de varios restaurantes a la vez. No mide «N usuarios haciendo clic sin parar».

## Qué simula cada restaurante (15 personas)

Las frecuencias son las reales de la app y de la web:

| Rol | Cuántos | Qué hace | Frecuencia |
|---|---|---|---|
| Mozo | 8 | Ve el salón y los pedidos (como la app). A veces crea un pedido en una mesa libre, sirve un platillo listo (**descuenta stock**) o cierra una mesa | cada ~3 s (`INTERVALO_REFRESCO_MS`) |
| Cocina | 4 | Ve las comandas y pasa platillos a «en preparación» y a «listo» | cada ~3 s |
| Almacén | 2 | Revisa el stock y el kardex de un insumo; a veces registra una merma | cada ~20 s |
| Administrador | 1 | Pantalla «Hoy» (mesas, pedidos, compras, alertas); a veces abre reportes e ingeniería de menú | cada ~30 s |

Cada persona inicia sesión una vez (JWT) con una cuenta del seed. Con más de 5 restaurantes, las cuentas se reparten entre los 5 del seed. Cada uno recibe entonces más carga que un restaurante real, así que el resultado queda **del lado pesimista**.

## Escenarios

| Escenario | Restaurantes | Personas | Duración | Diferencia |
|---|---|---|---|---|
| `normal` | 5 | 75 | 5 min | Un día normal |
| `punta` | 5 | 75 | 5 min | Viernes en la noche: más del doble de pedidos y de movimiento en cocina |
| `capacidad` | 10, 20 y 40 | 150, 300 y 600 | 4 min cada uno | Hasta ver cuándo se degrada una t3.small |

**Criterio de aceptación:** p95 < 500 ms y menos de 1 % de errores.

Un **409** en una escritura no es un error: dos personas tocaron la misma mesa o el mismo platillo a la vez, y el bloqueo (`PESSIMISTIC_WRITE`) dejó pasar solo a una. El resumen los cuenta aparte.

## Cómo se corre

**Windows** (JMeter del Lab 15; busca solo un Java 17 o 21):
```powershell
.\correr_carga.ps1 -Servidor localhost -Escenarios normal -Duracion 60
.\correr_carga.ps1 -Servidor 18.189.125.95
```

**Linux** (por ejemplo Arch: `yay -S jmeter`, con `JAVA_HOME` en un JDK 17 o 21):
```bash
./correr_carga.sh localhost normal 60
./correr_carga.sh 18.189.125.95
```

- **Resultados:** se guardan en `resultados/<servidor>_<fecha>/`: un reporte HTML por escenario y `resumen.csv`.
- **Credenciales:** la clave de demo se lee de `docs/seed_demo.sql` y no queda en los resultados.
- **Después de correrla contra AWS:** la base queda con pedidos de prueba. Para dejarla limpia, ve a *Actions* → «CD - Despliegue en AWS» → *Run workflow*, con **recrear_base** marcado.

## Archivos

| Archivo | Para qué |
|---|---|
| `GastroMind_Restaurantes.jmx` | El plan de JMeter. Se puede abrir en la interfaz de JMeter para verlo |
| `generar_plan.py` | Genera el `.jmx` (`python generar_plan.py > GastroMind_Restaurantes.jmx`) |
| `mozos.csv`, `cocina.csv`, `almacen.csv`, `admin.csv` | Cuentas del seed por rol, intercaladas por restaurante |
| `correr_carga.ps1` / `correr_carga.sh` | Corren los escenarios y arman el resumen |
