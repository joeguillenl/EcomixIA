# EcoMix IA · Instrucciones para agentes

## Inicio de sesión

1. Lee [CURRENT_STATE](.agents/state/CURRENT_STATE.md) y [NEXT_TASK](.agents/state/NEXT_TASK.md).
2. Consulta [HANDOFF](.agents/state/HANDOFF.md) si necesitas retomar el trabajo de la sesión anterior.
3. Comprueba rama, HEAD y cambios locales con `git status --short --branch` y `git rev-parse --short HEAD`.
4. Si el repositorio difiere del estado registrado, verifica solo lo que afecte a la tarea.

## Referencias del proyecto

- [README](README.md) para alcance, módulos, instalación y comandos de pruebas.
- [SAD H05](docs/revisiones/SAD_v1.2_Revision_H05.md) para arquitectura y decisiones técnicas.
- [Cierre H05-R](docs/auditoria/H05_R_Verificacion_PreMerge.md) para evidencia histórica del hito.
- Usa enlaces a estas fuentes para conservar un único lugar para cada dato estable.

## Alcance y eficiencia

- Mantén un objetivo principal por ejecución, dentro del alcance autorizado por el usuario.
- Identifica primero los archivos pertinentes y limita las lecturas a los fragmentos necesarios.
- Reutiliza la evidencia vigente y evita repetir auditorías generales.
- Divide cambios grandes en microincrementos con criterios de aceptación verificables.
- Resuelve tareas sencillas sin subagentes ni investigaciones paralelas.
- Reutiliza el código, los diagramas y la documentación existentes siempre que sirvan a la tarea.
- Contrasta con el código los detalles que condicionen el cambio y etiqueta lo que quede por verificar.
- Resume hallazgos, evidencia y pendientes. Reserva los registros completos para cuando se soliciten.

## Verificación

- Empieza por comprobaciones focalizadas y reserva la suite completa para cierres de hito.
- Consulta el README para los requisitos y comandos antes de ejecutar pruebas.
- Usa bases de ensayo autorizadas para pruebas que modifiquen datos.
- Distingue la ejecución de esta sesión de los resultados conservados de sesiones previas.
- Revisa el diff final y confirma que los cambios correspondan al alcance autorizado.

## Seguridad y control de cambios

- Preserva los cambios del usuario y comprueba el estado de Git antes de editar.
- Para una inspección, limita la verificación de archivos sensibles a su existencia cuando sea necesario.
- Mantén secretos, credenciales y configuraciones privadas fuera de diffs, informes y commits.
- Requieren autorización las migraciones, los cambios de bases de datos, los despliegues y las llamadas con posible costo.
- Crea commits locales por microincrementos significativos cuando estén autorizados. Publica solo tras la revisión correspondiente y con autorización.

## Cierre de sesión

- Actualiza `CURRENT_STATE.md` si cambia la línea base, una limitación o un hecho técnico relevante.
- Mantén en `NEXT_TASK.md` un solo paso con su estado de autorización y criterios de aceptación.
- Registra en `HANDOFF.md` la fecha, el alcance, los cambios, las comprobaciones, el último commit y el pendiente inmediato.
- Identifica en el traspaso los cambios locales que aún estén pendientes de revisión.
- Señala cualquier comprobación pendiente y deja el punto de recuperación en Git.
