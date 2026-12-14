# Casos de prueba — dashboard anual

## Método

Los resultados esperados se derivan de `evaluarEstadoIrreversibleAlCorte()` en `index.html`. Los casos marcados como `pendiente` requieren una sesión autenticada con datos de prueba porque el navegador disponible actualmente muestra la pantalla de inicio de sesión.

## Reglas observadas en el código

- La meta anual corresponde a la suma de `prog_t1` a `prog_t4`.
- El corte acumula programación y ejecución desde T1 hasta el corte seleccionado.
- Una actividad se considera finalizada cuando la ejecución acumulada alcanza al menos `99.95%` de la meta anual.
- Si existe programación al corte y no hay ningún valor real, el estado es `Sin registro`.
- Si el cumplimiento del corte es `>= 90%`, el estado es `En curso`.
- Si el cumplimiento del corte es `>= 75%` y `< 90%`, el estado es `En atención`.
- Si el cumplimiento del corte es `< 75%`, el estado es `Con retraso`.
- Si no hay programación al corte y no hay ejecución, el estado es `Sin programación al corte`.

## Matriz de casos

| Caso | Datos de prueba | Resultado esperado actual | Evidencia live |
|---|---|---|---|
| Sin datos | Meta anual 100; T1 programado 25; T1 real vacío | `Sin registro` | Verificado con contrato |
| Sin programación al corte | T1 programado 0; T1 real vacío | `Sin programación al corte` | Verificado con contrato |
| 75% del corte | T1 programado 25; T1 real 18.75 | `En atención` | Verificado con contrato |
| 90% del corte | T1 programado 25; T1 real 22.50 | `En curso` | Verificado con contrato |
| 100% del corte | T1 programado 25; T1 real 25 | `En curso` | Verificado con contrato |
| Supera la meta del corte | T1 programado 25; T1 real 30 | `En curso` | Verificado con contrato |
| Meta anual liquidada | Meta anual 100; ejecución acumulada 100 | `Finalizada` | Verificado con contrato |
| Sobreejecución anual | Meta anual 100; ejecución acumulada 110 | `Finalizada` | Pendiente |
| Actividad consolidada por productos | `consolida_desde_productos = true`; productos hijos registrados | Debe consolidar ejecución y programación antes de clasificar | Verificado con contrato |
| Unidad sin actividades | Unidad seleccionada sin registros | Dashboard vacío; KPIs en cero | Pendiente |
| Usuario operativo | Perfil `operativo_referente` con `unidad_id` | Solo actividades de la unidad del usuario | Pendiente |
| Auditor | Perfil `auditor_minsal` | Solo actividades con `pasa_poi = true` | Pendiente |

## Datos de prueba recomendados

Para cada caso de porcentaje:

- `prog_t1 = 25`
- `prog_t2 = 25`
- `prog_t3 = 25`
- `prog_t4 = 25`
- Corte seleccionado: `T1`

Valores de `real_t1`:

- `18.75` para 75%.
- `22.50` para 90%.
- `25.00` para 100%.
- `30.00` para sobreejecución del corte.

## Condiciones de seguridad para las pruebas

No ejecutar los casos sobre actividades reales de producción. Usar:

- Un ciclo separado de pruebas.
- Una copia de la base de datos.
- Actividades de prueba que puedan eliminarse al finalizar.

Los casos de rol deben probarse con cuentas de prueba, nunca alterando el rol de una cuenta real.
