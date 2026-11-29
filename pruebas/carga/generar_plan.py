"""Genera GastroMind_Restaurantes.jmx (uso: python generar_plan.py > GastroMind_Restaurantes.jmx): la operación de N restaurantes (15 personas cada uno) contra GastroMind."""
import sys
from xml.sax.saxutils import escape

def x(s):
    return escape(s, {'"': "&quot;"})

def prop(name, value):
    return f'<stringProp name="{name}">{x(str(value))}</stringProp>'

def http(nombre, metodo, ruta, cuerpo=None, hijos=""):
    body = ""
    if cuerpo is not None:
        body = f"""<boolProp name="HTTPSampler.postBodyRaw">true</boolProp>
        <elementProp name="HTTPsampler.Arguments" elementType="Arguments"><collectionProp name="Arguments.arguments">
          <elementProp name="" elementType="HTTPArgument"><boolProp name="HTTPArgument.always_encode">false</boolProp>
            {prop('Argument.value', cuerpo)}{prop('Argument.metadata', '=')}</elementProp></collectionProp></elementProp>"""
    else:
        body = '<elementProp name="HTTPsampler.Arguments" elementType="Arguments"><collectionProp name="Arguments.arguments"/></elementProp>'
    return f"""<HTTPSamplerProxy guiclass="HttpTestSampleGui" testclass="HTTPSamplerProxy" testname="{x(nombre)}">
        {prop('HTTPSampler.path', ruta)}{prop('HTTPSampler.method', metodo)}
        <boolProp name="HTTPSampler.use_keepalive">true</boolProp>{body}
      </HTTPSamplerProxy>
      <hashTree>{hijos}</hashTree>"""

def groovy(tipo, nombre, script):
    clase = {"post": "JSR223PostProcessor", "pre": "JSR223PreProcessor"}[tipo]
    return f"""<{clase} guiclass="TestBeanGUI" testclass="{clase}" testname="{x(nombre)}">
        {prop('scriptLanguage', 'groovy')}{prop('cacheKey', 'true')}{prop('filename', '')}{prop('parameters', '')}
        {prop('script', script)}
      </{clase}><hashTree/>"""

def asercion(codigos):
    """codigos: regex de códigos aceptados. 409 = conflicto esperado (dos personas tocan lo mismo a la vez)."""
    return f"""<ResponseAssertion guiclass="AssertionGui" testclass="ResponseAssertion" testname="Código esperado">
        <collectionProp name="Asserion.test_strings">{prop('c', codigos)}</collectionProp>
        {prop('Assertion.test_field', 'Assertion.response_code')}
        <boolProp name="Assertion.assume_success">true</boolProp>
        <intProp name="Assertion.test_type">1</intProp>
      </ResponseAssertion><hashTree/>"""

def si(condicion, cuerpo):
    return f"""<IfController guiclass="IfControllerPanel" testclass="IfController" testname="Si {x(condicion)}">
        {prop('IfController.condition', '${' + condicion + '}')}
        <boolProp name="IfController.evaluateAll">false</boolProp><boolProp name="IfController.useExpression">true</boolProp>
      </IfController><hashTree>{cuerpo}</hashTree>"""

def pausa(media_prop, media, desvio):
    return f"""<TestAction guiclass="TestActionGui" testclass="TestAction" testname="Pausa (tiempo de uso real)">
        <intProp name="ActionProcessor.action">1</intProp><intProp name="ActionProcessor.target">0</intProp>
        {prop('ActionProcessor.duration', '0')}
      </TestAction>
      <hashTree><UniformRandomTimer guiclass="UniformRandomTimerGui" testclass="UniformRandomTimer" testname="Espera">
        {prop('ConstantTimer.delay', '${__P(' + media_prop + ',' + str(media) + ')}')}{prop('RandomTimer.range', str(desvio))}
      </UniformRandomTimer><hashTree/></hashTree>"""

def grupo(nombre, por_restaurante, csv, cuerpo_login, cuerpo_ciclo):
    return f"""<ThreadGroup guiclass="ThreadGroupGui" testclass="ThreadGroup" testname="{x(nombre)}">
        {prop('ThreadGroup.num_threads', '${__intSum(${__P(restaurantes,5)},0)}' if False else '${__jexl3(${__P(restaurantes,5)} * ' + str(por_restaurante) + ')}')}
        {prop('ThreadGroup.ramp_time', '${__P(rampa,60)}')}{prop('ThreadGroup.on_sample_error', 'continue')}
        <boolProp name="ThreadGroup.scheduler">true</boolProp>{prop('ThreadGroup.duration', '${__P(duracion,300)}')}{prop('ThreadGroup.delay', '0')}
        <boolProp name="ThreadGroup.same_user_on_next_iteration">true</boolProp>
        <elementProp name="ThreadGroup.main_controller" elementType="LoopController" guiclass="LoopControlPanel" testclass="LoopController">
          {prop('LoopController.loops', '-1')}<boolProp name="LoopController.continue_forever">false</boolProp>
        </elementProp>
      </ThreadGroup>
      <hashTree>
        <CSVDataSet guiclass="TestBeanGUI" testclass="CSVDataSet" testname="Cuentas ({csv})">
          {prop('filename', '${__P(carpeta,.)}/' + csv)}{prop('fileEncoding', 'UTF-8')}{prop('variableNames', 'correo,restaurante')}
          <boolProp name="ignoreFirstLine">true</boolProp>{prop('delimiter', ',')}<boolProp name="quotedData">false</boolProp>
          <boolProp name="recycle">true</boolProp><boolProp name="stopThread">false</boolProp>{prop('shareMode', 'shareMode.group')}
        </CSVDataSet><hashTree/>
        <HeaderManager guiclass="HeaderPanel" testclass="HeaderManager" testname="Cabeceras">
          <collectionProp name="HeaderManager.headers">
            <elementProp name="" elementType="Header">{prop('Header.name', 'Content-Type')}{prop('Header.value', 'application/json')}</elementProp>
            <elementProp name="" elementType="Header">{prop('Header.name', 'Authorization')}{prop('Header.value', 'Bearer ${token}')}</elementProp>
          </collectionProp>
        </HeaderManager><hashTree/>
        <OnceOnlyController guiclass="OnceOnlyControllerGui" testclass="OnceOnlyController" testname="Inicio del turno (una vez)"/>
        <hashTree>
          {http('Login', 'POST', '/api/auth/login', '{"correo":"${correo}","password":"${__P(clave)}"}',
                '''<JSONPostProcessor guiclass="JSONPostProcessorGui" testclass="JSONPostProcessor" testname="Token">
                  <stringProp name="JSONPostProcessor.referenceNames">token</stringProp><stringProp name="JSONPostProcessor.jsonPathExprs">$.token</stringProp>
                  <stringProp name="JSONPostProcessor.match_numbers">1</stringProp><stringProp name="JSONPostProcessor.defaultValues">SIN_TOKEN</stringProp>
                </JSONPostProcessor><hashTree/>''' + asercion('200'))}
          {cuerpo_login}
        </hashTree>
        {cuerpo_ciclo}
      </hashTree>"""

PARSE = "import groovy.json.*\ndef r = new Random()\ndef ok = prev.getResponseCode() == '200'\ndef datos = ok ? new JsonSlurper().parseText(prev.getResponseDataAsString()) : []\n"

# ---------- Mozo: salón cada ~3 s; crea pedidos, sirve lo listo y cierra mesas ----------
mozo_login = http('Mozo: carta (una vez)', 'GET', '/api/catalogo/productos/', hijos=groovy('post', 'Guardar platillos', PARSE + """
def ids = datos.findAll { (it.estado ?: 'ACTIVO') == 'ACTIVO' }.collect { it.id }
vars.putObject('productos', ids)
""") + asercion('200'))
mozo_ciclo = (
    http('Mozo: mesas', 'GET', '/api/mesas', hijos=groovy('post', 'Elegir mesa libre', PARSE + """
def libres = datos.findAll { it.estado == 'LIBRE' }
def prods = vars.getObject('productos') ?: []
def p = Double.parseDouble(props.getProperty('pCrear', '0.02'))
if (libres && prods && r.nextDouble() < p) {
  def mesa = libres[r.nextInt(libres.size())]
  def elegidos = (prods.clone() as List); Collections.shuffle(elegidos, r)
  def items = elegidos.take(1 + r.nextInt(3)).collect { [productoId: it, cantidad: 1 + r.nextInt(2)] }
  vars.put('cuerpoPedido', JsonOutput.toJson([mesaId: mesa.id, items: items])); vars.put('crear', 'true')
} else { vars.put('crear', 'false') }
""") + asercion('200'))
    + http('Mozo: pedidos en curso', 'GET', '/api/pedidos', hijos=groovy('post', 'Elegir qué servir o cerrar', PARSE + """
def listos = []
datos.each { p -> p.detalles.each { d -> if (d.estado == 'LISTO') listos << [p.id, d.id] } }
def pServir = Double.parseDouble(props.getProperty('pServir', '0.3'))
if (listos && r.nextDouble() < pServir) { def e = listos[r.nextInt(listos.size())]; vars.put('pedidoServir', e[0].toString()); vars.put('detalleServir', e[1].toString()); vars.put('servir', 'true') } else vars.put('servir', 'false')
def servidos = datos.findAll { it.estado == 'SERVIDO' }
if (servidos && r.nextDouble() < pServir) { vars.put('pedidoCerrar', servidos[r.nextInt(servidos.size())].id.toString()); vars.put('cerrar', 'true') } else vars.put('cerrar', 'false')
""") + asercion('200'))
    + si('crear', http('Mozo: crear pedido', 'POST', '/api/pedidos', '${cuerpoPedido}', asercion('201|200|409')))
    + si('servir', http('Mozo: servir platillo (descuenta stock)', 'PATCH', '/api/pedidos/${pedidoServir}/detalles/${detalleServir}/estado', '{"estado":"SERVIDO"}', asercion('200|409')))
    + si('cerrar', http('Mozo: cerrar mesa', 'POST', '/api/pedidos/${pedidoCerrar}/cerrar', '', asercion('200|409')))
    + pausa('pausaApp', 3000, 1000)
)

# ---------- Cocina: comandas cada ~3 s; pasa a «en preparación» y a «listo» ----------
cocina_ciclo = (
    http('Cocina: comandas', 'GET', '/api/pedidos', hijos=groovy('post', 'Elegir platillo a avanzar', PARSE + """
def pend = [], prep = []
datos.each { p -> p.detalles.each { d -> if (d.estado == 'PENDIENTE') pend << [p.id, d.id]; if (d.estado == 'EN_PREPARACION') prep << [p.id, d.id] } }
def pc = Double.parseDouble(props.getProperty('pCocina', '0.35'))
if (pend && r.nextDouble() < pc) { def e = pend[r.nextInt(pend.size())]; vars.put('pedPrep', e[0].toString()); vars.put('detPrep', e[1].toString()); vars.put('preparar', 'true') } else vars.put('preparar', 'false')
if (prep && r.nextDouble() < pc) { def e = prep[r.nextInt(prep.size())]; vars.put('pedListo', e[0].toString()); vars.put('detListo', e[1].toString()); vars.put('listo', 'true') } else vars.put('listo', 'false')
""") + asercion('200'))
    + si('preparar', http('Cocina: empezar platillo', 'PATCH', '/api/pedidos/${pedPrep}/detalles/${detPrep}/estado', '{"estado":"EN_PREPARACION"}', asercion('200|409')))
    + si('listo', http('Cocina: platillo listo', 'PATCH', '/api/pedidos/${pedListo}/detalles/${detListo}/estado', '{"estado":"LISTO"}', asercion('200|409')))
    + pausa('pausaApp', 3000, 1000)
)

# ---------- Almacén: stock y kardex cada ~20 s; a veces registra una merma ----------
almacen_login = http('Almacén: motivos de merma (una vez)', 'GET', '/api/mermas/motivos', hijos=groovy('post', 'Guardar motivo', PARSE + """
vars.put('motivoId', datos ? datos[0].id.toString() : '')
""") + asercion('200'))
almacen_ciclo = (
    http('Almacén: insumos', 'GET', '/api/catalogo/insumos/', hijos=groovy('post', 'Elegir insumo', PARSE + """
def ids = datos.collect { it.id }
if (ids) vars.put('insumoId', ids[r.nextInt(ids.size())].toString())
def pm = Double.parseDouble(props.getProperty('pMerma', '0.05'))
vars.put('merma', (ids && vars.get('motivoId') && r.nextDouble() < pm) ? 'true' : 'false')
""") + asercion('200'))
    + http('Almacén: kardex de un insumo', 'GET', '/api/catalogo/insumos/${insumoId}/kardex/', hijos=asercion('200'))
    + si('merma', http('Almacén: registrar merma', 'POST', '/api/mermas', '{"ingredienteId":${insumoId},"cantidad":0.050,"motivoId":${motivoId}}', asercion('201|200')))
    + pausa('pausaAlmacen', 20000, 6000)
)

# ---------- Administrador: «Hoy» cada ~30 s; a veces abre reportes ----------
admin_ciclo = (
    http('Admin: mesas', 'GET', '/api/mesas', hijos=asercion('200'))
    + http('Admin: pedidos', 'GET', '/api/pedidos', hijos=asercion('200'))
    + http('Admin: compras', 'GET', '/api/compras', hijos=asercion('200'))
    + http('Admin: alertas (Django)', 'GET', '/api/catalogo/alertas/', hijos=groovy('post', '¿Abre reportes?', """
vars.put('reportes', new Random().nextDouble() < Double.parseDouble(props.getProperty('pReporte', '0.2')) ? 'true' : 'false')
""") + asercion('200'))
    + si('reportes', http('Admin: reporte panel (Django)', 'GET', '/api/catalogo/reportes/panel/', hijos=asercion('200'))
                     + http('Admin: ingeniería de menú (Django)', 'GET', '/api/catalogo/reportes/menu/', hijos=asercion('200')))
    + pausa('pausaAdmin', 30000, 8000)
)

plan = f"""<?xml version="1.0" encoding="UTF-8"?>
<!--
  GastroMind: prueba de carga POR RESTAURANTES (Construcción y Pruebas de Software).
  Cada restaurante simulado tiene 15 personas con la frecuencia real de la app y la web:
    8 mozos (salón cada ~3 s, crean pedidos, sirven y cierran mesas), 4 cocineros (comandas cada ~3 s, avanzan platillos),
    2 almaceneros (stock y kardex cada ~20 s, alguna merma) y 1 administrador («Hoy» cada ~30 s, algún reporte).
  Propiedades (-J): servidor, puerto, restaurantes, duracion, rampa, clave, carpeta, pCrear, pServir, pCocina, pMerma, pReporte.
  Con más de 5 restaurantes, las cuentas se reparten en los 5 del seed: cada uno recibe más carga que en la realidad (pesimista).
  409 en escrituras = control de concurrencia funcionando (dos personas tocaron la misma mesa o platillo): no es un error.
  Generado por pruebas/carga/generar_plan.py.
-->
<jmeterTestPlan version="1.2" properties="5.0" jmeter="5.6.3">
  <hashTree>
    <TestPlan guiclass="TestPlanGui" testclass="TestPlan" testname="GastroMind - operación por restaurantes">
      <boolProp name="TestPlan.serialize_threadgroups">false</boolProp>
      <elementProp name="TestPlan.user_defined_variables" elementType="Arguments"><collectionProp name="Arguments.arguments"/></elementProp>
    </TestPlan>
    <hashTree>
      <ConfigTestElement guiclass="HttpDefaultsGui" testclass="ConfigTestElement" testname="Servidor">
        {prop('HTTPSampler.domain', '${__P(servidor,localhost)}')}{prop('HTTPSampler.port', '${__P(puerto,80)}')}{prop('HTTPSampler.protocol', 'http')}
        {prop('HTTPSampler.connect_timeout', '10000')}{prop('HTTPSampler.response_timeout', '30000')}
        <elementProp name="HTTPsampler.Arguments" elementType="Arguments"><collectionProp name="Arguments.arguments"/></elementProp>
      </ConfigTestElement><hashTree/>
      {grupo('Mozos (8 por restaurante)', 8, 'mozos.csv', mozo_login, mozo_ciclo)}
      {grupo('Cocina (4 por restaurante)', 4, 'cocina.csv', '', cocina_ciclo)}
      {grupo('Almacén (2 por restaurante)', 2, 'almacen.csv', almacen_login, almacen_ciclo)}
      {grupo('Administrador (1 por restaurante)', 1, 'admin.csv', '', admin_ciclo)}
    </hashTree>
  </hashTree>
</jmeterTestPlan>
"""
sys.stdout.reconfigure(encoding="utf-8")
print(plan)
