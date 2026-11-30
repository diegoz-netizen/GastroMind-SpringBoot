# =====================================================================
#  GastroMind - prueba de carga por restaurantes (JMeter, solo consola)
# =====================================================================
#  Escenarios (ver README.md):
#    normal     5 restaurantes, un día normal                      (5 min)
#    punta      5 restaurantes, viernes en la noche (más pedidos)  (5 min)
#    capacidad  10, 20 y 40 restaurantes, hasta ver dónde se degrada (4 min cada uno)
#
#  Ejemplos:
#    .\correr_carga.ps1 -Servidor localhost -Escenarios normal -Duracion 60      # prueba corta en local
#    .\correr_carga.ps1 -Servidor 18.189.125.95                                  # todo contra AWS (~22 min)
#
#  La clave de demo se lee del seed (docs/seed_demo.sql), va a JMeter en un archivo temporal que se borra y
#  no queda en los resultados.
# =====================================================================
param(
    [string]$Servidor = "localhost",
    [int]$Puerto = 80,
    [string]$Escenarios = "normal,punta,capacidad",
    [int]$Duracion = 0,
    [string]$JMeter = "$env:USERPROFILE\Desktop\Ciclo_4\Construccion_De_Pruebas_Software\Lab15_JMeter\apache-jmeter-5.6.3\bin\jmeter.bat",
    # JMeter 5.6.3 trae Groovy 3, que no corre en Java 25: se usa un Java 17 o 21 (el primero que encuentre)
    [string]$Java = ""
)
$ErrorActionPreference = "Stop"
$aqui = $PSScriptRoot
$seed = Join-Path $aqui "..\..\docs\seed_demo.sql"
if (-not (Test-Path $JMeter)) { throw "No encontré JMeter en $JMeter (usa -JMeter <ruta a jmeter.bat>)" }
if (-not $Java) {
    $Java = Get-ChildItem "$env:USERPROFILE\.jdks\*21*\bin\java.exe", "$env:USERPROFILE\.jdks\*17*\bin\java.exe",
        "$env:ProgramFiles\Eclipse Adoptium\jdk-21*\bin\java.exe", "$env:ProgramFiles\Java\jdk-21*\bin\java.exe" -ErrorAction SilentlyContinue |
        Select-Object -First 1 -ExpandProperty FullName
}
if (-not $Java) { throw "JMeter necesita Java 17 o 21 (con Java 25 fallan los scripts Groovy). Instala uno o pásalo con -Java <ruta a java.exe>" }
$env:JM_LAUNCH = $Java
Write-Host "Java para JMeter: $Java"
$linea = Select-String -Path $seed -Pattern 'admin\.central@\S+\s+/\s+\S+' | Select-Object -First 1
$clave = ($linea.Matches[0].Value -split '\s+/\s+')[1]
$resultados = Join-Path $aqui ("resultados\" + ($Servidor -replace '[^\w.-]', '_') + "_" + (Get-Date -Format "yyyyMMdd_HHmm"))
New-Item -ItemType Directory -Force -Path $resultados | Out-Null

# Nombre, restaurantes, segundos, probabilidades (crear pedido, servir/cerrar, cocina, merma, reporte)
$definicion = @{
    normal    = @(@{ n = "normal";       r = 5;  s = 300; pCrear = 0.02; pServir = 0.30; pCocina = 0.35; pMerma = 0.05; pReporte = 0.20 })
    punta     = @(@{ n = "hora_punta";   r = 5;  s = 300; pCrear = 0.05; pServir = 0.50; pCocina = 0.60; pMerma = 0.08; pReporte = 0.30 })
    capacidad = @(10, 20, 40 | ForEach-Object { @{ n = "capacidad_$_"; r = $_; s = 240; pCrear = 0.02; pServir = 0.30; pCocina = 0.35; pMerma = 0.05; pReporte = 0.20 } })
}
$corridas = $Escenarios.Split(",") | ForEach-Object { $definicion[$_.Trim()] }

Write-Host "`n=== GastroMind: carga por restaurantes contra http://$Servidor`:$Puerto ===" -ForegroundColor Yellow
$filas = @()
foreach ($c in $corridas) {
    $seg = if ($Duracion -gt 0) { $Duracion } else { $c.s }
    $personas = $c.r * 15
    Write-Host ("`n--- {0}: {1} restaurantes, {2} personas, {3} s ---" -f $c.n, $c.r, $personas, $seg) -ForegroundColor Cyan
    $prop = Join-Path $env:TEMP "gastromind_carga_$PID.properties"
    @("servidor=$Servidor", "puerto=$Puerto", "restaurantes=$($c.r)", "duracion=$seg", "rampa=60", "clave=$clave",
      "carpeta=$($aqui -replace '\\','/')", "pCrear=$($c.pCrear)", "pServir=$($c.pServir)", "pCocina=$($c.pCocina)",
      "pMerma=$($c.pMerma)", "pReporte=$($c.pReporte)") | Set-Content -Path $prop -Encoding ASCII
    $jtl = Join-Path $resultados "$($c.n).jtl"; $rep = Join-Path $resultados $c.n; $log = Join-Path $resultados "$($c.n)_consola.txt"
    try { & cmd.exe /c "`"$JMeter`" -n -t `"$aqui\GastroMind_Restaurantes.jmx`" -q `"$prop`" -l `"$jtl`" -e -o `"$rep`" > `"$log`" 2>&1" | Out-Null }
    finally { Remove-Item $prop -Force -ErrorAction SilentlyContinue }
    if (-not (Test-Path "$rep\statistics.json")) { Write-Host "  No se generó el reporte: revisa $log" -ForegroundColor Red; continue }

    $t = (Get-Content "$rep\statistics.json" -Raw -Encoding UTF8 | ConvertFrom-Json).Total
    $muestras = Import-Csv $jtl
    $escrituras = $muestras | Where-Object { $_.label -match 'crear pedido|servir|cerrar mesa|empezar|platillo listo|registrar merma' }
    $conflictos = ($muestras | Where-Object { $_.responseCode -eq '409' }).Count
    $p95esc = if ($escrituras) { ($escrituras | ForEach-Object { [int]$_.elapsed } | Sort-Object)[[math]::Floor(0.95 * ($escrituras.Count - 1))] } else { 0 }
    $fila = [pscustomobject]@{
        Escenario = $c.n; Restaurantes = $c.r; Personas = $personas; Peticiones = $t.sampleCount
        "Req/s" = [math]::Round($t.throughput, 1); "%Error" = [math]::Round($t.errorPct, 2)
        "Media(ms)" = [math]::Round($t.meanResTime, 0); "p90(ms)" = [math]::Round($t.pct1ResTime, 0)
        "p95(ms)" = [math]::Round($t.pct2ResTime, 0); "Max(ms)" = [math]::Round($t.maxResTime, 0)
        Escrituras = $escrituras.Count; "p95 escrit.(ms)" = $p95esc; "409 (concurrencia)" = $conflictos
        "Cumple (p95<500, err<1%)" = if ($t.pct2ResTime -lt 500 -and $t.errorPct -lt 1) { "SI" } else { "NO" }
    }
    $filas += $fila
    $fila | Format-List | Out-String | Write-Host
}
if ($filas) {
    Write-Host "=== RESUMEN ===" -ForegroundColor Yellow
    $filas | Format-Table -AutoSize | Out-String -Width 220 | Write-Host
    $filas | Export-Csv "$resultados\resumen.csv" -NoTypeInformation -Encoding UTF8
    Write-Host "Resumen: $resultados\resumen.csv"
    Write-Host "Reportes HTML: $resultados\<escenario>\index.html"
}
