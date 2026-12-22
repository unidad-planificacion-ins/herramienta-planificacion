# Manual de usuario ilustrado

## SINERGIA-INS — Sistema Interno de Estrategia, Riesgos, Gestión e Inteligencia Aplicada

> **Guía para usuarios del sistema**

- **Autor del sistema y del manual:** Ing. Roberto Iván Rodas Espinoza
- **Cargo:** Coordinador de la Unidad de Planificación y Calidad
- **Institución:** Instituto Nacional de Salud, Ministerio de Salud, El Salvador
- **Versión de la aplicación:** V2.7 · **Versión del manual:** 2 (ilustrada)
- **Revisión:** 21 de diciembre de 2026

---

## Presentación

Este manual orienta a los usuarios en la navegación, planificación, seguimiento y consulta de **SINERGIA-INS**, el Sistema Interno de Estrategia, Riesgos, Gestión e Inteligencia Aplicada del Instituto Nacional de Salud. La plataforma integra planificación operativa y estratégica, gestión de riesgos, tableros analíticos e inteligencia artificial aplicada para hacer visibles avances, brechas y prioridades, y apoyar decisiones institucionales basadas en información verificable.

La IA puede asistir en la redacción y en la generación de propuestas; sus resultados requieren revisión humana y no sustituyen la validación técnica ni la verificación de cifras y hechos.

El sistema y este manual fueron elaborados por el Ing. Roberto Iván Rodas Espinoza en su rol de Coordinador de la Unidad de Planificación y Calidad del Instituto Nacional de Salud, Ministerio de Salud, El Salvador.

**Sobre las figuras:** son esquemas de la interfaz, no capturas del sistema. Sus nombres, cifras, actividades y perfiles son ficticios.

## Índice

- [Propósito y conceptos básicos](#1-proposito-y-conceptos-basicos)
- [Ingreso, navegación y perfiles](#2-ingreso-navegacion-y-perfiles)
- [Flujo de trabajo sugerido](#3-flujo-de-trabajo-sugerido)
- [Módulos](#4-modulos)
- [Dashboard Anual](#41-dashboard-anual-seguimiento-operativo-pao)
- [Dashboard Plurianual](#42-dashboard-plurianual-seguimiento-estrategico-pei)
- [Matriz PAO y Productos INS](#43-matriz-pao-y-productos-ins)
- [Evidencias y Justificaciones](#44-evidencias-y-justificaciones)
- [Matriz de Riesgos](#45-matriz-de-riesgos)
- [FODA Consolidado y CAME](#46-foda-consolidado-y-came)
- [Consultas y reportes PAO](#47-consultas-y-reportes-pao)
- [Informes Gerenciales](#48-informes-gerenciales)
- [Parametrización](#49-parametrizacion)
- [Interpretación de indicadores](#5-interpretacion-de-indicadores)
- [Recomendaciones de uso](#6-recomendaciones-de-uso)
- [Ayuda ante situaciones frecuentes](#7-ayuda-ante-situaciones-frecuentes)

---

<a id="1-proposito-y-conceptos-basicos"></a>
## 1. Propósito y conceptos básicos

SINERGIA-INS reúne la programación y el seguimiento anual de actividades del **PAO**, su alineación con el **PEI**, la documentación de avances, el registro de riesgos, el análisis FODA-CAME y la preparación de informes gerenciales. Sus tableros analíticos convierten estos registros en indicadores, tendencias y alertas para orientar el seguimiento operativo y estratégico.

| Término | Significado |
|---|---|
| **SINERGIA-INS** | Sistema Interno de Estrategia, Riesgos, Gestión e Inteligencia Aplicada del Instituto Nacional de Salud. |
| **PAO** | Ciclo anual de planificación operativa. |
| **PEI** | Plan estratégico institucional, organizado en ejes, estrategias y líneas de acción. |
| **POI** | Actividades que se reportan al MINSAL. Cada actividad puede indicar si pasa a POI. |
| **T1–T4** | Trimestres del año. |
| **Programado (P)** | Meta prevista para el trimestre. |
| **Realizado (R)** | Avance registrado para el trimestre. |
| **Corte** | Trimestre hasta el cual se calcula el seguimiento; un corte T2 considera T1 y T2. |

<a id="2-ingreso-navegacion-y-perfiles"></a>
## 2. Ingreso, navegación y perfiles

1. Ingrese con su correo institucional y contraseña asignada.
2. Confirme su nombre y rol principal en la barra superior. El aviso del Dashboard Anual muestra las unidades asignadas y su alcance cuando corresponde, sin indicar cargos.
3. Seleccione el **Ciclo PAO** que desea consultar o gestionar. Al iniciar, el sistema prefiere el ciclo del año actual si existe; de lo contrario, usa el más reciente.
4. Abra uno de los módulos del menú. Los íconos ⓘ y ayudas emergentes explican cálculos y reglas.
5. Para consultar este manual, seleccione el icono del libro en la barra superior. En el panel puede leerlo o elegir **Imprimir / Guardar como PDF** y seleccionar la opción de PDF de su navegador.
6. Use el botón de cerrar sesión para salir.

Si se modifican sus responsabilidades mientras mantiene la sesión abierta, recargue la aplicación para actualizar el aviso y los permisos.

![Esquema de navegación, ciclo activo y perfiles](../manual/figuras/01_navegacion.svg)

### Perfiles y permisos

Los permisos combinan el rol base, las responsabilidades activas, la unidad del registro y el estado del ciclo.

| Perfil | Alcance general |
|---|---|
| **Planificador INS (Control Total)** | Administra ciclos, catálogos, responsabilidades y parámetros institucionales. Gestiona el análisis FODA-CAME y las operaciones de planificación disponibles. |
| **Referente Técnico de Unidad** | Registra información y avances dentro de su unidad y las unidades descendientes autorizadas. Puede aportar al FODA y gestionar información operativa de su alcance. No tiene acceso a Parametrización, Consultas ni al Generador de Informes Gerenciales. |
| **Alta Dirección INS (Lectura)** | Consulta el sistema en modo ejecutivo. Si tiene responsabilidades asignadas, puede tener edición limitada a esas unidades mientras el ciclo lo permita; sin asignación, permanece en lectura. |
| **Auditor DIRPLAN MINSAL (POI)** | Consulta con alcance de auditoría. Consultas queda fijada a actividades reportables a POI. No tiene acceso a Parametrización ni al Generador de Informes Gerenciales. |

Responsabilidades que pueden complementar el rol:

- **Jefatura de unidad:** unidad asignada y sus descendientes.
- **Responsable de oficina:** oficina asignada y sus descendientes.
- **Responsable de área:** solo el área asignada.

Si un módulo o botón no aparece, solicite a Planificación que verifique su perfil y responsabilidades.

### Rutas rápidas por perfil

- **Planificador INS:** revise [Parametrización](#49-parametrizacion), [Matriz PAO](#43-matriz-pao-y-productos-ins) y [FODA-CAME](#46-foda-consolidado-y-came).
- **Referente Técnico:** comience por [Matriz PAO](#43-matriz-pao-y-productos-ins), [Evidencias](#44-evidencias-y-justificaciones) y [Riesgos](#45-matriz-de-riesgos).
- **Alta Dirección:** consulte los dashboards [Anual](#41-dashboard-anual-seguimiento-operativo-pao) y [Plurianual](#42-dashboard-plurianual-seguimiento-estrategico-pei) y la [interpretación de indicadores](#5-interpretacion-de-indicadores).
- **Auditor DIRPLAN MINSAL:** revise [Consultas](#47-consultas-y-reportes-pao), el [Dashboard Anual](#41-dashboard-anual-seguimiento-operativo-pao) y las condiciones del filtro POI.

### Ciclo PAO y permisos de edición

- En estado **abierto** o **en formulación**, los usuarios habilitados pueden modificar la estructura de actividades.
- En estado **abierto**, **en formulación** o **en ejecución**, los usuarios habilitados pueden registrar avances.
- Al **cerrar el ciclo**, las unidades operativas dejan de poder modificar sus cifras y el ciclo se muestra como archivado.

<a id="3-flujo-de-trabajo-sugerido"></a>
## 3. Flujo de trabajo sugerido

1. Seleccionar el ciclo PAO correcto.
2. Programar actividades y relacionarlas con el PEI.
3. Registrar el avance trimestral.
4. Adjuntar evidencias, justificaciones o acciones correctivas.
5. Revisar brechas y alertas en el Dashboard Anual.
6. Dar seguimiento a los riesgos.
7. Explorar el avance estratégico y preparar consultas.
8. Preparar el informe gerencial si su rol tiene acceso.
9. Cerrar el ciclo cuando Planificación haya concluido la revisión y no se necesiten más cambios.

---

<a id="4-modulos"></a>
## 4. Módulos

<a id="41-dashboard-anual-seguimiento-operativo-pao"></a>
### 4.1 Dashboard Anual — seguimiento operativo PAO

![Esquema del Dashboard Anual, filtros, indicadores, dona y acciones prioritarias](../manual/figuras/02_dashboard_anual.svg)

#### Filtros y contexto

- El **corte** puede ser T1, T2, T3 o T4 anual. Los indicadores acumulados incluyen los trimestres desde T1 hasta el corte.
- El selector jerárquico de **unidades** permite marcar una o varias; seleccionar una incluye sus descendientes. El filtro se aplica inmediatamente.
- El selector del gráfico de semáforo filtra la distribución por unidad.
- La tendencia admite vista acumulada o por unidad.
- El encabezado muestra ciclo, corte, unidades incluidas, actividades, cobertura de datos y última actualización considerada.

#### Indicadores

- **Ejecución simple acotada:** para cada actividad evaluable, ejecución acumulada ÷ programación acumulada al corte, con máximo de 100%; luego se promedian las actividades. Una sobrejecución no oculta el rezago de otras.
- **Actividades evaluadas:** tienen programación al corte y al menos un dato real entre T1 y el corte.
- **En curso / en atención:** conteo conjunto de actividades clasificadas en esos estados.
- **Con retraso / sin registro:** indicador del conteo de actividades atrasadas y actividades con programación, pero sin datos reales capturados.
- **Ejecución ponderada:** promedio acotado que da mayor influencia a actividades con más ponderación gerencial.
- **Brecha acumulada:** diferencia promedio entre plan y ejecución al corte respecto al plan acumulado.
- **Actividades con alerta:** incluye retraso o falta de registro, fecha vencida, riesgo alto o falta de evidencia cuando hay avance válido.

#### Semáforo y tarjetas resumen

La dona conserva sus estados individuales: **Finalizada**, **En curso**, **En atención**, **Con retraso**, **Sin registro** y **Sin programación al corte**.

Las tres tarjetas bajo la dona resumen solo tres grupos válidos:

1. **Estado predominante:** el grupo con mayor porcentaje entre Finalizadas, Actividades en ejecución y Retraso o sin registro.
2. Las otras dos tarjetas muestran los grupos restantes y sus porcentajes.
3. **Actividades en ejecución** agrupa En curso + En atención. **Retraso o sin registro** agrupa Con retraso + Sin registro. Los porcentajes se calculan sobre esos tres grupos; **Sin programación al corte** no entra en ese denominador, aunque sí aparece en la dona.

Los umbrales son configurables por Planificación. Valores predeterminados: Finalizada ≥99.95% de la meta anual; En curso ≥90% al corte sin completar la meta anual; En atención ≥75% y por debajo del límite de En curso; Con retraso por debajo del límite de En atención con programación; Sin registro cuando hay programación pero no dato real. Sin programación al corte es un estado aparte.

**Sin registro** describe la información capturada, no demuestra que la actividad no se haya realizado. Verifique el avance y el respaldo antes de concluir.

**Ejemplo de las tarjetas agrupadas:** si hay 10 actividades finalizadas, 3 en curso, 2 en atención, 2 con retraso, 1 sin registro y 2 sin programación, los tres grupos válidos son 10 finalizadas, 5 en ejecución y 3 con retraso o sin registro. El denominador es 18, por lo que los porcentajes aproximados son 55.6%, 27.8% y 16.7%. Las dos sin programación siguen en la dona, pero no participan en esos porcentajes. La tarjeta predominante muestra Finalizadas.

#### Otros paneles

- **Cumplimiento promedio y desempeño por unidad:** comparación del avance y brechas entre unidades; la tabla de desempeño permite filtrar el tablero por una unidad.
- **Evidencia documental:** cuenta registros con archivo o enlace, por cumplimiento, justificación y acción correctiva.
- **Riesgos de la cartera:** exposición alta, materializados, no materializados y materializados sin acción.
- **Acciones prioritarias:** puntaje de orden de 0–100 que combina brecha (40%), importancia (25%), urgencia (20%) y riesgo/evidencia (15%). **No es un porcentaje de avance**. La acción requerida orienta el siguiente paso.
- **Tendencia hacia la meta anual:** la línea azul representa plan acumulado y la verde ejecución acumulada, ambos como porcentaje de la meta anual. No confunda ese valor con el ritmo ejecución ÷ plan al corte.
- **Pareto de causas raíz:** agrupa causas tipificadas en evidencias, justificaciones, acciones correctivas y reprogramaciones. La participación y el acumulado ayudan a identificar las causas más frecuentes.

<a id="42-dashboard-plurianual-seguimiento-estrategico-pei"></a>
### 4.2 Dashboard Plurianual — seguimiento estratégico PEI

![Esquema de los filtros, promedios, tendencia, distribución y mapa de prioridad](../manual/figuras/03_dashboard_pei.svg)

1. Seleccione el plan estratégico.
2. Seleccione el año de corte. El sistema preselecciona el año actual si existe para el plan; si no, el más reciente disponible.
3. Elija **Ciclos hasta el año de corte** o **Solo el año seleccionado**.
4. Explore ejes, estrategias y líneas mediante la ruta jerárquica o haciendo clic en barras y burbujas que tengan desglose.

**Interpretación:**

- **Simple:** cada actividad evaluable tiene el mismo peso.
- **Ponderado:** las actividades influyen según su ponderación gerencial. Si el ponderado es menor que el simple, las actividades de mayor peso tienden a mostrar más rezago. No es presupuesto, impacto ni porcentaje de aporte al MINSAL.
- **Evolución por ciclos:** cada punto vuelve a calcular el conjunto acumulado hasta ese año. La tendencia siempre es acumulada, aunque la gráfica principal esté en “Solo el año seleccionado”. Puede bajar al incluir nuevas actividades programadas sin ejecución.
- **Distribución ponderada:** muestra la participación de cada elemento en los puntos de cumplimiento positivo. No equivale al cumplimiento propio del elemento.
- **Mapa de prioridad:** X = cumplimiento ponderado de actividades INS planificadas; Y = participación del peso en el PEI MINSAL; tamaño = cantidad de actividades. Alto y a la izquierda significa peso relativo alto y cumplimiento bajo.
- **Tabla:** actividades, finalizadas, cumplimiento simple, ponderado y participación del peso estratégico.

Las actividades sin programación anual positiva se excluyen de los promedios. El cumplimiento de cada actividad se limita a 0–100%.

**Ejemplo:** dos actividades tienen programación acumulada de 40% al corte. Si registran 32% y 52% realizado, sus cumplimientos al corte son 80% y 130%. Para promedios, el segundo se limita a 100%; el promedio simple es 90%. La tendencia hacia la meta anual, en cambio, muestra el realizado acumulado respecto a la meta anual y puede superar 100% si la ejecución excede esa meta.

<a id="43-matriz-pao-y-productos-ins"></a>
### 4.3 Matriz PAO y Productos INS

![Esquema de la matriz PAO y sus columnas trimestrales](../manual/figuras/04_matriz_pao.svg)

En esta pantalla se programan y mantienen actividades y entregables.

- Use **Corte de evaluación** para elegir el trimestre.
- **Ordenar / Filtrar** organiza por registro, alineación, unidad, responsable, tipo de producto o semáforo.
- **Nueva Actividad PAO** abre el formulario.
- **Exportar a Excel** genera la matriz oficial de 25 columnas; **Versión imprimible** prepara un anexo Carta horizontal.

El formulario solicita eje, estrategia, línea, unidad, persona responsable, descripción, indicador, tipo de producto, programación trimestral, ponderación, fechas, supuestos externos y condición POI. La programación se distribuye entre T1–T4 de acuerdo con la meta anual.

La matriz valida la programación trimestral contra la meta anual. La tabla de pantalla es una vista operativa compacta; el archivo Excel incluye 25 columnas con alineación, actividad, indicador, meta, programación y realización trimestral, porcentajes de ejecución, acumulado, estado, responsable, fechas, supuestos externos y condición POI. **Versión imprimible** prepara un anexo en formato Carta horizontal.

Los botones de IA pueden mejorar la redacción SMART, proponer un indicador o sugerir supuestos. La sugerencia aparece en el campo para que la revise; no sustituye la validación técnica.

Para registrar avance directo, ingrese el porcentaje **Realizado** por trimestre; deje vacío un trimestre aún no evaluado. En actividades consolidadas, agregue los productos hijos con su tipo, nombre y programación; luego corrija P/R en cada fila y guarde. Solo se cuentan los entregables que se registraron: no se deducen del texto de la actividad. Las acciones de edición dependen del rol, unidad y estado del ciclo.

<a id="44-evidencias-y-justificaciones"></a>
### 4.4 Evidencias y Justificaciones

![Esquema del formulario y del expediente documental](../manual/figuras/05_evidencias.svg)

Para registrar un respaldo:

1. Use **Nueva evidencia** y localice las actividades por unidad, responsable, eje o palabra clave.
2. Seleccione una o varias actividades. El documento se carga una sola vez; trimestre y tipo aplican a todas las seleccionadas.
3. Elija trimestre y tipo: **Evidencia de cumplimiento**, **Justificación de retraso** o **Acción correctiva / reprogramación**.
4. Ingrese título, causa raíz cuando aplique y descripción técnica.
5. Adjunte un archivo permitido de hasta 3 MB o un enlace HTTP/HTTPS.
6. Guarde en la bóveda documental.

El expediente se filtra por período acumulativo, tipo y unidad. **Imprimir Historial del Período** prepara el historial para impresión/PDF. La bitácora de actividad ofrece trazabilidad documental. Verifique que el enlace externo sea accesible para sus destinatarios.

El sistema muestra una vista previa del estado de la actividad al momento de registrar el respaldo. Revise las actividades vinculadas y el trimestre antes de guardar. Un enlace externo no se almacena como archivo en la bóveda: confirme que sus destinatarios tengan permiso para abrirlo.

<a id="45-matriz-de-riesgos"></a>
### 4.5 Matriz de Riesgos

![Esquema de la evaluación F por I y del seguimiento trimestral](../manual/figuras/06_riesgos.svg)

Registra riesgos operativos y de soborno (ISO 37001). Se puede filtrar por tipo y seguimiento (todos, materializados, no materializados o materializados pendientes de documentación) y ordenar por registro, exposición o proceso.

Al registrar un riesgo, complete proceso, unidad, tipo, descripción, probabilidad **F** de 1–3, impacto **I** de 1–3, controles y responsable. La exposición es **F × I**: 1–3 baja, 4–6 media, 7–9 alta.

La tabla permite registrar materialización por trimestre y acción tomada. Si se materializa, gestione evidencia desde la acción de la fila. El respaldo se vincula al riesgo completo, no a un trimestre específico. **Exportar Excel** descarga la matriz; **Imprimir Riesgos** prepara matriz y ficha.

<a id="46-foda-consolidado-y-came"></a>
### 4.6 FODA Consolidado y CAME

![Esquema de recepción, cuadrantes FODA, estrategias CAME y validación](../manual/figuras/07_foda_came.svg)

FODA recoge **Fortalezas internas (F)**, **Oportunidades externas (O)**, **Debilidades internas (D)** y **Amenazas externas (A)**.

1. Con recepción abierta, los referentes ingresan y gestionan sus propios aportes.
2. Planificación cierra la recepción para iniciar el análisis.
3. Se prepara una propuesta FODA-CAME desde los aportes. Revise y edite los factores y estrategias; una propuesta de IA no queda guardada hasta aceptarla o guardar el borrador.
4. Para oficializar se requieren 3–6 factores en cada cuadrante y exactamente 3 estrategias numeradas en cada cruce: FO, DO, FA y DA. La aprobación de Dirección debe realizarse previamente.
5. Planificación oficializa la versión del ciclo; al hacerlo, quedan bloqueadas la versión y los aportes.

Una versión oficial se conserva al iniciar una nueva revisión. **Descartar borrador** elimina el borrador o restaura la versión oficial vigente; conserva los aportes. **Limpiar Módulo** puede eliminar información no oficializada: úselo solo con autorización y confirmación. El análisis vigente puede imprimirse o guardarse como PDF.

<a id="47-consultas-y-reportes-pao"></a>
### 4.7 Consultas y reportes PAO

![Esquema del constructor de consultas, resultados y gráfico](../manual/figuras/08_consultas.svg)

1. Agrupe por unidad, eje, estrategia, tipo de producto, responsable o estado.
2. Seleccione **Resumen agrupado**, **Detalle de actividades** o **Detalle de productos**.
3. Configure corte, unidad, POI, eje, estrategia, línea y estado.
4. Elija las columnas de la tabla y exportación.
5. Elija la métrica del gráfico: actividades, productos, cumplimiento simple o ponderado.
6. Exporte el resultado como Excel (.xlsx) o CSV.

**Restablecer Consulta** limpia filtros, corte, formato y agrupación, pero conserva las columnas elegidas. **Restablecer columnas** devuelve los campos predeterminados. Productos significa entregables hijos registrados; en los detalles, P/R permanece por registro, porque las actividades pueden tener unidades distintas. No combine cantidades de actividades con unidades de medida distintas como si fueran una sola magnitud. La consulta del Auditor MINSAL queda limitada a actividades POI.

Los indicadores del conjunto incluyen actividades filtradas, productos registrados, avance, cumplimiento simple y ponderado.

<a id="48-informes-gerenciales"></a>
### 4.8 Informes Gerenciales

![Esquema de la configuración y vista previa editable del informe](../manual/figuras/09_informe.svg)

1. Seleccione el trimestre.
2. Opcionalmente, indique un enfoque o use los temas sugeridos: panorama y decisiones, cumplimiento por unidad, datos y evidencia pendientes, riesgos y controles, tendencia T1–T4, entregables y cierre.
3. Elija una visualización disponible o describa una personalizada. Solo se incorpora si hay datos reconocibles.
4. Seleccione anexos para mencionar en el índice.
5. Use **Redactar con IA**, revise y edite la vista previa.
6. Descargue como documento (.doc) o HTML.

Si la IA falla, la respuesta queda incompleta o no supera las comprobaciones, el sistema puede generar un borrador de respaldo sin IA a partir de los datos disponibles y lo indica en pantalla. El respaldo adapta los apartados conocidos de la guía; si no puede hacerlo, conserva el texto anterior e informa el motivo. Revise las cifras, la evidencia y las recomendaciones antes de presentar cualquier informe. Los anexos seleccionados se mencionan, pero no se adjuntan ni generan automáticamente. Editar la vista previa no modifica los registros PAO.

<a id="49-parametrizacion"></a>
### 4.9 Parametrización

![Esquema de las áreas de configuración institucional](../manual/figuras/10_parametrizacion.svg)

Disponible para Planificación:

- **Planes y ciclos:** crear un ciclo PAO para un año y plan; los ciclos nuevos quedan abiertos. Se puede cerrar un ciclo, lo que impide cambios operativos.
- **Responsabilidades:** asignar perfil, tipo y unidad.
- **Tipos de Producto INS:** crear, clasificar, editar y activar/desactivar tipos con código, nombre y unidad de medida.
- **Directorio de referentes:** agregar referentes disponibles en los formularios.
- **Límites del semáforo:** definir los límites de Finalizada, En curso y En atención. Debe cumplirse En atención < En curso < Finalizada. Valores predeterminados: 99.95%, 90% y 75%.
- **Ponderación gerencial:** definir valores de 1 a 5 (hasta diez opciones) y el texto de ayuda. Los valores predeterminados son 1, 1.5 y 2.
- **Firmantes predeterminados:** proponer perfiles para impresiones. Dirección figura como “APROBADO”; otros firmantes, “VISTO BUENO”. Puede ajustar los datos para una impresión sin alterar el perfil.
- **Guía editorial de informes con IA:** establece estructura, tono y prioridades; no permite inventar datos ni ocultar limitaciones.

Los cambios de umbrales y ponderaciones afectan los cálculos de los módulos que los usan. Aplique cambios institucionales con autorización.

---

<a id="5-interpretacion-de-indicadores"></a>
## 5. Interpretación de indicadores

- **Cumplimiento al corte:** compara lo ejecutado con lo programado hasta el trimestre elegido; no equivale necesariamente al porcentaje de la meta anual ya alcanzado.
- **Avance acumulado:** es el porcentaje de la meta anual programado o ejecutado a cada trimestre. La ejecución puede superar 100%.
- **Índice acotado:** limita a 100% el aporte de cada actividad al promedio para evitar que una sobrejecución compense el rezago de otra.
- **Promedio simple:** igual peso por actividad evaluable.
- **Promedio ponderado:** mayor influencia para actividades con ponderación gerencial superior.
- **Participación del peso:** proporción del peso total del nivel; no es cumplimiento, presupuesto ni impacto real.
- **Sin registro:** ausencia de dato capturado; no prueba que la actividad no se realizó.
- **Productos registrados:** son entregables hijos capturados en el sistema; no se infieren del texto de la actividad.
- **Puntaje de prioridad:** ordena las acciones; no equivale a porcentaje de cumplimiento.

<a id="6-recomendaciones-de-uso"></a>
## 6. Recomendaciones de uso

- Confirme ciclo, corte, unidad y filtro POI antes de interpretar una cifra o exportar.
- Mantenga actualizados programación, avances y responsables. Registre avances verificados y deje sin dato un trimestre que aún no ha sido evaluado en vez de estimarlo.
- Vincule las evidencias a las actividades y períodos correctos; distinga cumplimiento, justificación y acción correctiva.
- Revise las propuestas de IA y los informes antes de guardarlos o distribuirlos.
- Consulte las ayudas emergentes cuando una métrica se use para tomar decisiones.
- Si no puede ver o editar algo, verifique el rol, la responsabilidad asignada y el estado del ciclo con Planificación.

<a id="7-ayuda-ante-situaciones-frecuentes"></a>
## 7. Ayuda ante situaciones frecuentes

| Situación | Qué revisar |
|---|---|
| No aparecen actividades o cifras | Ciclo, corte, unidad, eje, estado y filtro POI. |
| No puedo editar | Unidad dentro del alcance y estado del ciclo; estructura y avance tienen reglas distintas. |
| Actividad “Sin registro” | Programación al corte y avance real guardado entre T1 y el corte. |
| Actividad ausente para Auditoría | La consulta del auditor incluye solo actividades marcadas “¿Pasa a POI? Sí”. |
| Promedio distinto del conteo | Actividades sin programación positiva se excluyen del promedio; revise el denominador indicado. |
| FODA-CAME no se oficializa | Recepción cerrada, borrador guardado, factores y estrategias válidos, aprobación de Dirección previa. |
| No se adjunta un respaldo | Tamaño ≤3 MB, formato permitido y permisos sobre unidad/riesgo; también puede usar enlace HTTP/HTTPS. |
| La IA no responde | Revise conexión y campos requeridos; para informes trimestrales puede estar disponible la alternativa determinista. |

---

**Nota sobre las figuras:** son recreaciones esquemáticas de la interfaz a partir de la aplicación actual. No representan datos productivos ni sustituyen los valores que aparecen en una sesión real.

Para dudas o para reportar una diferencia entre el manual y el sistema, consulte a la Unidad de Planificación y Calidad.

---

**Referencia de autoría:** Ing. Roberto Iván Rodas Espinoza, Coordinador de la Unidad de Planificación y Calidad del Instituto Nacional de Salud, Ministerio de Salud, El Salvador. Autor del sistema y de este manual.
