# Manual de usuario

## SINERGIA-INS — Sistema Interno de Estrategia, Riesgos, Gestión e Inteligencia Aplicada

**Versión de la aplicación:** V2.7  
**Revisión del manual:** 21 de diciembre de 2026  
**Institución:** Unidad de Planificación y Calidad del Instituto Nacional de Salud (INS), MINSAL

Este manual describe las pantallas, permisos y comportamientos implementados en la aplicación. La disponibilidad de botones y datos depende del rol del usuario, las responsabilidades asignadas, el ciclo PAO seleccionado y la información registrada.

SINERGIA-INS integra la planificación operativa y estratégica con la gestión de riesgos, tableros analíticos e inteligencia artificial aplicada. Su propósito es facilitar el seguimiento, hacer visibles brechas y prioridades y apoyar decisiones institucionales basadas en información verificable. La IA asiste en tareas como redacción y generación de propuestas; sus resultados deben revisarse y no sustituyen el criterio técnico ni la validación de los datos.

---

## 1. Propósito y conceptos básicos

SINERGIA-INS reúne la programación y el seguimiento anual de actividades del **PAO**, su alineación con el **PEI**, la documentación de avances, el registro de riesgos, el análisis FODA-CAME y la preparación de informes gerenciales. Sus tableros analíticos convierten estos registros en indicadores, tendencias y alertas para orientar el seguimiento operativo y estratégico.

Términos usados en la aplicación:

- **PAO:** ciclo anual de planificación operativa. La barra superior permite seleccionar el ciclo activo.
- **PEI:** plan estratégico institucional, organizado en ejes, estrategias y líneas de acción.
- **POI:** actividades que se reportan al MINSAL. Cada actividad puede indicar si pasa a POI.
- **T1–T4:** trimestres del año.
- **Programado (P):** meta prevista para el trimestre.
- **Realizado (R):** avance registrado para el trimestre.
- **Corte:** trimestre hasta el cual se calcula el seguimiento. Un corte T2, por ejemplo, considera T1 y T2.
- **Ciclo abierto/cerrado:** el estado del ciclo afecta qué cambios operativos se permiten.

## 2. Ingreso, navegación y contexto

1. Ingrese con el correo institucional y la contraseña asignada.
2. Confirme su nombre y rol principal en la barra superior. El aviso del Dashboard Anual muestra las unidades asignadas y su alcance cuando corresponde, sin indicar cargos.
3. Seleccione el **Ciclo PAO** que desea consultar o gestionar. Al iniciar, el sistema prefiere el ciclo del año actual si existe; de lo contrario, selecciona el ciclo más reciente.
4. Use la barra de navegación para abrir los ocho módulos principales.
5. Para salir, use el botón de cerrar sesión en la esquina superior.

Los íconos de información (ⓘ) y las ayudas emergentes explican cálculos y reglas específicas de cada pantalla. En pantallas táctiles, toque el control de ayuda cuando esté disponible.

Si se modifican sus responsabilidades mientras mantiene la sesión abierta, recargue la aplicación para actualizar el aviso y los permisos.

### 2.1 Roles y alcance

Los permisos se determinan por el rol base, las responsabilidades activas y la unidad de cada registro. Las restricciones del ciclo también se aplican.

| Rol mostrado en el sistema | Uso y alcance general |
|---|---|
| **Planificador INS (Control Total)** | Administra ciclos, catálogos, responsabilidades y parámetros institucionales. Puede gestionar el análisis FODA-CAME y realizar las operaciones de planificación disponibles. |
| **Referente Técnico de Unidad** | Gestiona información de su unidad y las unidades descendientes que le correspondan. Puede registrar avances, aportar al FODA y gestionar información operativa dentro del alcance autorizado. No tiene acceso a Parametrización, Consultas ni al Generador de Informes Gerenciales. |
| **Alta Dirección INS (Lectura)** | Consulta el sistema en modo ejecutivo. Si tiene responsabilidades asignadas, puede disponer de edición limitada a esas unidades mientras el ciclo lo permita; sin asignación, permanece en lectura. |
| **Auditor DIRPLAN MINSAL (POI)** | Consulta con alcance de auditoría. La vista de Consultas queda limitada a actividades marcadas como reportables a POI. No tiene acceso a Parametrización ni al Generador de Informes Gerenciales. |

Las responsabilidades por unidad complementan el rol base:

- **Jefatura de unidad:** unidad asignada y sus descendientes.
- **Responsable de oficina:** oficina asignada y sus descendientes.
- **Responsable de área:** únicamente el área asignada.

El sistema puede ocultar módulos o deshabilitar acciones cuando el usuario no tiene permisos. Si necesita una función que no aparece, solicite a Planificación que verifique su perfil y responsabilidades.

### 2.2 Restricciones por estado del ciclo

- En ciclos **abiertos** o **en formulación** se permiten cambios en la estructura de actividades, sujeto al rol y unidad.
- En ciclos **abiertos**, **en formulación** o **en ejecución** se permite registrar avances, sujeto al rol y unidad.
- Al **cerrar el ciclo**, las unidades operativas dejan de poder modificar sus cifras. El ciclo queda archivado en la lista de Planificación.

## 3. Flujo de trabajo sugerido

1. **Seleccionar el ciclo PAO** correcto en la barra superior.
2. **Programar actividades** y relacionarlas con el PEI desde Matriz PAO y Productos.
3. **Registrar avances trimestrales** según la programación.
4. **Adjuntar evidencias, justificaciones o acciones correctivas** en el expediente documental.
5. **Revisar el Dashboard Anual** para detectar brechas, retrasos, falta de registro, riesgos o evidencia pendiente.
6. **Actualizar riesgos y seguimiento** en la Matriz de Riesgos.
7. **Consultar resultados estratégicos** en el Dashboard Plurianual y tabular información en Consultas.
8. **Preparar el informe gerencial** cuando el rol lo permita.
9. **Cerrar el ciclo** cuando Planificación haya concluido la revisión y ya no se requieran cambios operativos.

## 4. Módulos del sistema

### 4.1 Dashboard Anual — tablero operativo PAO

Presenta el avance del ciclo activo y permite priorizar acciones. El encabezado muestra el ciclo, el corte, las unidades incluidas, el número de actividades, la cobertura de registro y la última actualización considerada.

#### Filtros

- **Corte trimestral:** T1, T2, T3 o T4 anual. Los indicadores acumulados incluyen los trimestres desde T1 hasta el corte.
- **Unidades:** el selector jerárquico permite marcar unidades; seleccionar una unidad incluye sus descendientes. Los cambios se aplican inmediatamente.
- **Unidad del gráfico de semáforo:** permite observar la distribución del gráfico para una unidad o todas las unidades del conjunto visible.
- **Tendencia:** permite ver la evolución acumulada o seleccionar una unidad para ver su tendencia.

#### Indicadores principales

- **Índice de ejecución simple acotado:** calcula, por actividad, ejecución acumulada dividida entre programación acumulada al corte; limita cada resultado a un máximo de 100% y promedia las actividades evaluables. Así, una sobrejecución no oculta el retraso de otra actividad.
- **Actividades evaluadas:** actividades con programación al corte y al menos un dato real desde T1 hasta el corte.
- **En curso / en atención:** conteo de actividades clasificadas en esos estados.
- **Con retraso / sin registro:** separa las actividades atrasadas de las que tienen programación, pero no tienen datos reales registrados.
- **Índice de ejecución ponderada:** promedio de cumplimiento acotado, dando más influencia a las actividades con mayor ponderación gerencial.
- **Brecha acumulada:** diferencia promedio entre lo programado y lo ejecutado al corte, expresada como proporción del plan acumulado.
- **Actividades con alerta:** incluye alertas por retraso o falta de registro, fecha vencida, riesgo alto o falta de evidencia cuando hay avance válido.

#### Distribución por semáforo

La dona mantiene los estados operativos individuales: **Finalizada**, **En curso**, **En atención**, **Con retraso**, **Sin registro** y **Sin programación al corte**.

Debajo de la dona hay tres tarjetas de resumen:

1. La primera identifica el grupo predominante entre **Finalizadas**, **Actividades en ejecución** y **Retraso o sin registro**.
2. Las otras dos muestran los dos grupos restantes. **Actividades en ejecución** agrupa En curso + En atención; **Retraso o sin registro** agrupa Con retraso + Sin registro.
3. Los porcentajes de esas tarjetas se calculan sobre esos tres grupos válidos. **Sin programación al corte** sigue apareciendo como estado de la dona, pero no forma parte del denominador de las tarjetas agrupadas.

Los límites se parametrizan por Planificación. Los valores predeterminados son:

- **Finalizada:** ejecución anual acumulada de al menos 99.95% de la meta anual (equivalente operativo a 100%).
- **En curso:** alcanza el límite configurado para el corte, por defecto 90%, sin haber alcanzado la meta anual.
- **En atención:** desde el límite configurado, por defecto 75%, y por debajo de En curso.
- **Con retraso:** por debajo del límite de En atención cuando existe programación al corte.
- **Sin registro:** existe programación al corte, pero no hay ejecución real registrada.
- **Sin programación al corte:** no hay programación evaluable para el corte.

Un estado de **Sin registro** no significa por sí solo que la actividad no se haya realizado; significa que el sistema no encuentra un dato real registrado. Revise el registro y la evidencia antes de concluir.

#### Otros gráficos y paneles

- **Cumplimiento promedio por unidad:** compara el avance entre unidades.
- **Evidencia documental:** cuenta registros que tienen archivo o enlace, distribuidos entre cumplimiento, justificación y acción correctiva.
- **Riesgos de la cartera:** muestra riesgos de exposición alta, riesgos materializados, los no materializados y los materializados sin acción.
- **Acciones prioritarias:** ordena actividades según una puntuación de prioridad de 0 a 100. Combina brecha (40%), importancia (25%), urgencia (20%) y riesgo/evidencia (15%). Es un puntaje para ordenar tareas, **no un porcentaje de avance**. La acción requerida (registrar, analizar, escalar, revisar, adjuntar o monitorear) es una indicación operativa.
- **Desempeño por unidad:** permite seleccionar una unidad para filtrar el tablero a esa organización.
- **Avance acumulado hacia la meta anual:** compara la programación anual acumulada (línea azul) con la ejecución acumulada (línea verde). Cada punto muestra el porcentaje de la meta anual acumulado hasta el trimestre; no representa por sí solo el cumplimiento del trimestre. El indicador “Ejecución vs. plan al corte” sí compara ejecución acumulada con programación acumulada.
- **Pareto de causas raíz:** agrupa causas tipificadas en evidencias, justificaciones, acciones correctivas y reprogramaciones. La participación y el acumulado ayudan a identificar las causas más frecuentes.

### 4.2 Dashboard Plurianual — tablero estratégico PEI

Permite revisar el cumplimiento de actividades vinculadas al plan estratégico:

- Seleccione un **Plan Estratégico Institucional**.
- Seleccione el **Año de corte**. Se preselecciona el año actual si existe para el plan; de lo contrario, se usa el más reciente disponible.
- Seleccione el período:
  - **Ciclos hasta el año de corte:** incluye las actividades de los ciclos hasta ese año.
  - **Solo el año seleccionado:** limita la vista principal a ese año.

Los gráficos y la tabla permiten explorar ejes, estrategias y líneas de acción. Use la ruta jerárquica o seleccione una barra/burbuja para entrar a un nivel inferior cuando haya desglose.

#### Cómo interpretar sus visualizaciones

- **Cumplimiento promedio simple:** cada actividad evaluable tiene el mismo peso.
- **Cumplimiento ponderado:** las actividades influyen según su ponderación gerencial. Si es menor que el promedio simple, las actividades de mayor peso tienden a mostrar más rezago. No es presupuesto, impacto ni porcentaje de aporte al MINSAL.
- **Evolución por ciclos:** cada punto vuelve a calcular el conjunto acumulado hasta ese año. La serie de tendencia siempre es acumulada, incluso si la gráfica principal está filtrada a un año. Puede bajar al incorporar nuevas actividades programadas que todavía no registran ejecución.
- **Distribución del cumplimiento ponderado:** la dona reparte los puntos de cumplimiento ponderado entre los elementos. Una porción grande significa mayor participación en los puntos registrados; no necesariamente mayor porcentaje propio de cumplimiento.
- **Mapa de prioridad gerencial:** cada burbuja representa un eje, estrategia o línea. El eje X es el cumplimiento ponderado de actividades INS planificadas; el eje Y es la participación del peso en el PEI MINSAL; el tamaño representa la cantidad de actividades. Un elemento alto y a la izquierda combina peso relativo alto con cumplimiento bajo y merece revisión.
- **Tabla de desglose:** presenta actividades, finalizadas, cumplimiento simple, ponderado y participación del peso estratégico.

Las actividades sin programación anual positiva se excluyen de los promedios de cumplimiento. Los valores individuales de cumplimiento se limitan entre 0% y 100%.

### 4.3 Matriz PAO y Productos INS

Es el módulo para programar, editar y dar seguimiento a actividades y entregables.

#### Controles de la matriz

- **Corte de evaluación:** sincroniza el trimestre de evaluación con el resto de la aplicación.
- **Ordenar / Filtrar:** permite organizar por orden de registro, alineación estratégica, unidad, persona responsable, tipo de producto o semáforo. Al elegir un criterio, el sistema ofrece los valores disponibles para filtrar cuando corresponda.
- **Nueva Actividad PAO:** abre el formulario de programación.
- **Exportar a Excel:** genera la matriz institucional de 25 columnas.
- **Versión imprimible:** prepara un anexo de impresión en formato Carta horizontal.

La tabla de pantalla es una vista operativa compacta; el archivo Excel incluye las columnas A–Y: eje, estrategia, línea de acción, actividad, indicador, meta anual, programación y realización por trimestre, porcentajes de ejecución trimestrales, acumulado, estado, responsable, fechas, supuestos externos y condición POI.

#### Registrar o editar una actividad

Complete los campos solicitados:

1. Eje estratégico, estrategia y línea de acción.
2. Unidad u oficina responsable y persona responsable.
3. Descripción clara de la actividad e indicador de medición.
4. Tipo de producto INS y, si aplica, la opción de consolidar desde productos hijos.
5. Programación trimestral. En una actividad programada directamente, distribuya la meta anual entre T1–T4 según corresponda; la matriz valida la programación contra la meta anual.
6. Ponderación gerencial.
7. Fechas de inicio y finalización.
8. Supuestos externos o condiciones habilitantes.
9. Indique si la actividad pasa a POI.

Los botones de IA pueden ayudar a mejorar la redacción SMART, proponer un indicador o sugerir supuestos. La sugerencia se coloca en el campo para que el usuario la revise; no sustituye la validación técnica.

#### Registrar avance y productos

- Para una actividad directa, ingrese el porcentaje **Realizado** por trimestre; deje vacío un trimestre que aún no ha sido evaluado.
- Para una actividad consolidada desde productos, agregue los entregables hijos, su tipo, nombre y programación trimestral. Corrija los valores programados o realizados en cada fila y guarde.
- La consolidación se basa en los productos realmente registrados. El sistema no deduce cantidades de entregables a partir de la descripción de una actividad.

Las acciones disponibles en cada fila dependen del rol y del estado del ciclo.

### 4.4 Evidencias y Justificaciones

Este módulo mantiene el expediente documental asociado a actividades PAO.

#### Registrar un respaldo

1. Use **Nueva evidencia**.
2. Localice las actividades con el filtro por unidad, responsable, eje o palabra clave.
3. Seleccione una o varias actividades. El documento se carga una sola vez; el trimestre y tipo de registro se aplican a todas las seleccionadas.
4. Seleccione el trimestre y el tipo:
   - Evidencia de cumplimiento.
   - Justificación de retraso.
   - Acción correctiva / reprogramación.
5. Ingrese el título, descripción técnica y causa raíz cuando aplique.
6. Adjunte un archivo permitido de hasta 3 MB o ingrese un enlace HTTP/HTTPS.
7. Guarde en la bóveda documental.

El sistema muestra una vista previa del estado de la actividad al momento de registrar el respaldo. Revise que las actividades vinculadas y el trimestre sean correctos.

#### Consultar el expediente

Filtre por período acumulativo, tipo de registro y unidad. Desde los registros disponibles se puede revisar o gestionar el respaldo, según permisos. **Imprimir Historial del Período** prepara el historial para impresión o guardado en PDF. La bitácora de actividad también permite revisar la trazabilidad documental y acceder al registro de un respaldo.

Un enlace externo no se almacena como archivo en la bóveda: verifique que sus destinatarios tengan permiso para abrirlo.

### 4.5 Matriz de Riesgos

Registra y permite seguir riesgos operativos y riesgos de soborno (ISO 37001).

#### Filtros y ordenamiento

- Tipo: todos, operativos o soborno.
- Seguimiento: todos, materializados, sin materializar o materializados pendientes de documentación.
- Orden: registro, mayor/menor exposición o proceso alfabético.

#### Registrar o actualizar un riesgo

Ingrese proceso y unidad, tipo de riesgo, descripción, probabilidad **F** (1–3), impacto **I** (1–3), acciones de control y persona responsable. La exposición se calcula como **F × I**:

- 1–3: exposición baja.
- 4–6: exposición media.
- 7–9: exposición alta.

La matriz incluye seguimiento trimestral de materialización y acción tomada. Si el riesgo se materializa, gestione su evidencia desde la acción correspondiente. Ese respaldo queda vinculado al riesgo completo, no a un trimestre específico.

Use **Exportar Excel** para descargar la matriz y **Imprimir Riesgos** para preparar la matriz y ficha en papel o PDF. La disponibilidad de edición depende de la unidad y el rol.

### 4.6 FODA Consolidado y CAME

El módulo reúne aportes de las unidades y organiza el análisis en Fortalezas, Oportunidades, Debilidades y Amenazas:

- **F:** fortalezas internas.
- **O:** oportunidades externas.
- **D:** debilidades internas.
- **A:** amenazas externas.

#### Fases de trabajo

1. **Recepción abierta:** los referentes pueden ingresar aportes y administrar los propios mientras la recepción esté abierta. Planificación puede gestionar aportes según sus permisos.
2. **Cierre de recepción:** Planificación cierra el período de aportes para iniciar el análisis.
3. **Propuesta y borrador:** se genera una propuesta FODA-CAME a partir de los aportes. Revise los factores y estrategias; puede editar manualmente o pedir una nueva propuesta a la IA. La propuesta de IA no queda guardada hasta aceptarla o guardar el borrador.
4. **Validación y aprobación:** para oficializar se requieren entre 3 y 6 factores por cuadrante y exactamente 3 estrategias numeradas en cada cruce CAME: FO, DO, FA y DA. La aprobación de Dirección debe haberse realizado previamente.
5. **Oficialización:** Planificación registra la versión oficial del ciclo. La versión y los aportes quedan bloqueados.

Una versión oficial puede dar lugar a una nueva revisión. La versión anterior se conserva mientras se prepara y aprueba la siguiente. **Descartar borrador** elimina el borrador no oficial o restaura la versión oficial vigente; los aportes se conservan. **Limpiar Módulo** es una acción restringida y puede eliminar datos no oficializados; confirme cuidadosamente antes de usarla.

**Imprimir / Guardar PDF FODA-CAME** prepara el documento del análisis vigente. Las funciones de mantenimiento de versiones son exclusivas de Planificación y no forman parte del uso habitual.

### 4.7 Consultas y reportes PAO

Permite construir una vista analítica con filtros y columnas seleccionables.

1. Escoja cómo **Agrupar / Cruzar**: unidad, eje, estrategia, tipo de producto, persona responsable o estado.
2. Elija el formato:
   - **Resumen agrupado:** una fila por grupo.
   - **Detalle de actividades.**
   - **Detalle de productos registrados.**
3. Defina el corte de evaluación y los filtros de unidad, POI, eje, estrategia, línea de acción y estado.
4. Seleccione las columnas de la tabla y exportación. **Restablecer columnas** devuelve los campos predeterminados; **Restablecer Consulta** limpia los filtros, el corte, formato y agrupación, pero conserva las columnas elegidas.
5. Seleccione la métrica del gráfico: actividades, productos registrados, cumplimiento simple o ponderado.
6. Exporte el resultado actual como Excel (.xlsx) o CSV.

Los indicadores del conjunto incluyen actividades filtradas, productos registrados, avance, cumplimiento simple y ponderado. Solo cuentan como productos los entregables hijos registrados. En los detalles se muestran programado y ejecutado por registro; no combine cantidades de actividades con unidades de medida distintas como si fueran una sola magnitud.

El rol Auditor MINSAL tiene la consulta fijada a actividades POI.

### 4.8 Informes Gerenciales

Prepara un informe trimestral para revisión y descarga. Este módulo está disponible según el rol.

1. Seleccione T1, T2, T3 o T4.
2. Si desea, escriba un **Enfoque particular** o agregue uno de los temas sugeridos: panorama y decisiones, cumplimiento por unidad, datos y evidencia pendientes, riesgos y controles, tendencia T1–T4, o entregables y cierre.
3. En las opciones adicionales elija una gráfica disponible o solicite una visualización personalizada. El sistema solo incorpora una visualización si reconoce datos suficientes.
4. Seleccione los anexos que desea mencionar en el índice.
5. Use **Redactar con IA** y revise la vista previa editable. Corrija nombres, cifras y redacción antes de distribuir el documento.
6. Descargue como documento (.doc) o HTML.

Si la IA no está disponible, el sistema puede generar un informe determinista con los datos verificados e indicará que no se utilizó texto de IA. La selección de anexos solo los anuncia en el índice: no adjunta ni genera esos documentos. Los cambios en la vista previa se aplican al documento que se descarga, no a los registros de PAO.

### 4.9 Parametrización

Módulo de Planificación para configurar la estructura y reglas compartidas:

- **Planes estratégicos y ciclos anuales:** crear un ciclo PAO para un año y plan; los ciclos nuevos se crean abiertos. Se puede cerrar un ciclo; el cierre impide que las unidades operativas modifiquen cifras.
- **Responsabilidades por unidad:** asignar a un perfil una jefatura de unidad, responsabilidad de oficina o de área.
- **Tipos de Producto INS:** crear, clasificar, editar y activar/desactivar tipos con código, nombre y unidad de medida.
- **Directorio de Referentes INS:** agregar referentes para usarlos en los campos de responsable.
- **Límites del semáforo:** configurar el porcentaje de Finalizada, En curso y En atención. La configuración debe conservar el orden En atención < En curso < Finalizada.
- **Ponderación gerencial:** configurar los pesos permitidos (entre 1 y 5, hasta diez valores) y el texto de ayuda mostrado al registrar actividades.
- **Firmantes predeterminados:** proponer perfiles y cargos para impresiones. En el documento, Dirección aparece como “APROBADO” y otros firmantes como “VISTO BUENO”. La selección puede ajustarse para una impresión sin alterar el perfil.
- **Guía editorial de informes con IA:** define estructura, tono y prioridades institucionales. No autoriza inventar datos ni ocultar limitaciones.

Los cambios en umbrales y ponderaciones afectan la clasificación y los cálculos de los módulos que los usan. Aplique cambios institucionales con autorización de Planificación.

## 5. Interpretación de indicadores: recordatorios

- **Cumplimiento al corte** compara lo ejecutado con lo programado hasta el trimestre elegido; no es necesariamente el porcentaje de la meta anual ya alcanzado.
- **Avance acumulado de la tendencia** expresa el porcentaje de la meta anual programado o ejecutado a cada trimestre. La línea de ejecución puede superar 100% de la meta anual.
- **Índices acotados** limitan el aporte de cada actividad a 100% para que la sobrejecución no compense el rezago de otras.
- **Promedio simple** da el mismo peso a cada actividad evaluable. **Promedio ponderado** da mayor influencia a las actividades con ponderación gerencial más alta.
- **Participación del peso** expresa una proporción del peso total del nivel, no el cumplimiento de la actividad, presupuesto ni impacto real.
- **Falta de registro** es una limitación de datos. No debe interpretarse automáticamente como evidencia de que no hubo trabajo.
- **Productos registrados** son entregables hijos capturados en el sistema; no se infieren del texto de la actividad.
- **Puntaje de prioridad** ordena acciones; no equivale a porcentaje de cumplimiento.

## 6. Recomendaciones de uso

- Confirme siempre el ciclo y el corte antes de interpretar una cifra o generar una exportación.
- Revise los filtros de unidad y POI: pueden cambiar la población y el denominador de un indicador.
- Mantenga actualizados programación, avances y responsables; deje sin dato un trimestre que aún no ha sido evaluado en vez de registrar un valor estimado.
- Vincule evidencias a las actividades y períodos correctos. Distinga evidencia de cumplimiento, justificación y acción correctiva.
- Revise las propuestas de IA y los informes antes de guardarlos o distribuirlos; la IA apoya la redacción, no valida por sí sola los hechos.
- Consulte los tooltips cuando una métrica se use para decisiones institucionales.
- Si un módulo, unidad o acción no está disponible, solicite revisar el rol, la responsabilidad asignada y el estado del ciclo.

## 7. Ayuda ante situaciones frecuentes

| Situación | Qué revisar |
|---|---|
| No aparecen actividades o cifras | Verifique el ciclo PAO, el corte y los filtros de unidad, eje, estado o POI. |
| No puedo editar una actividad | Compruebe que la unidad esté dentro de su alcance y que el ciclo permita ese tipo de cambio. La estructura y el avance tienen reglas de estado distintas. |
| Una actividad figura “Sin registro” | Compruebe que tenga programación al corte y que se haya guardado el avance real del trimestre. |
| Una actividad no aparece en la consulta del auditor | El filtro del auditor incluye solo actividades marcadas “¿Pasa a POI? Sí”. |
| El porcentaje de un promedio difiere del conteo | Puede haber actividades sin programación positiva, que se excluyen del promedio, o actividades sin programación al corte. Revise el tooltip y el denominador aplicable. |
| No se puede oficializar FODA-CAME | Cierre la recepción, guarde el borrador y corrija las validaciones de factores y estrategias. La aprobación de Dirección debe ocurrir antes de oficializar. |
| No se puede adjuntar un documento | Verifique el tamaño máximo (3 MB), el formato permitido y que el usuario tenga permiso sobre la unidad o riesgo. También puede usar un enlace HTTP/HTTPS accesible para sus destinatarios. |
| La IA no genera una propuesta | Revise la conexión y los campos requeridos; vuelva a intentarlo más tarde. En informes trimestrales puede quedar disponible el informe determinista. |

---

**Documento de referencia para usuarios.** Los permisos efectivos y los datos visibles los determina la configuración vigente de perfiles, responsabilidades, unidades y ciclos del sistema.
