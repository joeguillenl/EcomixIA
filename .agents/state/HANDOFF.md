# Traspaso de sesión

**27 de noviembre de 2026 · H01-C0-S.** Sobre `4dfcb07`, [MezclasController.cs](../../Controllers/MezclasController.cs) pasó a generar mensajes HTTP 422 con una lista blanca de campos y texto local.

- **Comprobaciones** `SEC-01` a `SEC-08` con el controlador y el cliente MVC compilados, transporte simulado y ejecución del script de la vista sobre un DOM simulado. `8 PASS`, `0 FAIL`, `0 BLOCKED`. Compilación `Debug|Any CPU` correcta. La prueba no contactó Azure ni abrió conexiones a bases de datos.
- **Cierre local** `fix(ml): whitelist provider validation errors`. Queda pendiente la autorización de [H01-B3-B](NEXT_TASK.md).

**27 de noviembre de 2026 · H01-C0.** Corrección de timeout `HTTP 504`, correlación `requestId` y saneamiento seguro de errores en el simulador ML sobre la rama local `fix/ecomix-h01c0-ml-timeout-errors`.

- **Alcance y cambios** Modificados [EcoMixMlClientService.cs](../../Services/EcoMixMlClientService.cs), [MezclasController.cs](../../Controllers/MezclasController.cs) y [Simulador.cshtml](../../Views/Mezclas/Simulador.cshtml) tras diagnosticar en `H01-B3-A` (`5 PASS`, `1 FAIL`) que devolver `HTTP 408` inducía reintento automático del navegador y que `SimularAjax` ocultaba/filtraba detalles externos no saneados.
- **Comprobaciones** Compilación `Debug|Any CPU` limpia (`0` errores); regresión en navegador contra mock local (`6 PASS`, `0 FAIL`, `0 BLOCKED`: `ML-A02`..`ML-A06` y `ML-C0-01` con exactamente `1` petición al mock en timeout `504` y correlación `requestId` en `AuditEvents`); `Web.config` revertido (`SHA256` verificado), servidores detenidos y bases `EcomixIA`/`EcomixIA_Trial` intactas.
- **Próximo paso** Revisar la rama `fix/ecomix-h01c0-ml-timeout-errors` y autorizar [H01-B3-B](NEXT_TASK.md) (inferencia controlada en Azure ML) o la integración de la rama en `master`.

**27 de noviembre de 2026 · H01-B2-B.** Validación funcional CRUD de mezclas privadas en navegador real (`http://localhost:58086/`) sobre la base QA aislada `EcomixIA_QA_H01B2`.

- **Alcance y cambios** Pruebas `B2-B01` a `B2-B06` con `qa.registrado@upt.pe` y cruce de aislamiento con `joamedina2@upt.pe` sobre mezclas temporales `QA-H01B2B-*` (`Id=1015`, `1016`), sin modificar código ni alterar las `16` mezclas preexistentes. Respaldo previo verificado en `database/backups/` (excluido de Git).
- **Comprobaciones** `6 PASS`, `0 FAIL`, `0 BLOCKED`. Evidencia real en navegador (`0` errores JS) y SQL (`session_id=52` en `EcomixIA_QA_H01B2`; snapshots `decimal(18,6)` `CAPTURADO` con `FechaSnapshotUtc` preservado al duplicar). Tras `B2-B06`, `RemainingQaMixes=0`, `OrphanComponentes=0`, IIS Express (`PID 14612`) detenido y `Web.config` restaurado byte a byte (`SHA256` verificado). `EcomixIA` y `EcomixIA_Trial` intactas.
- **Recuperación** Leer [AGENTS.md](../../AGENTS.md), [CURRENT_STATE.md](CURRENT_STATE.md), [NEXT_TASK.md](NEXT_TASK.md), [README](../../README.md), [SAD H05](../../docs/revisiones/SAD_v1.2_Revision_H05.md) y la [matriz H05](../../docs/auditoria/Matriz_Trazabilidad_H05.md).
- **Próximo paso** Solicitar autorización para [H01-B3-A](NEXT_TASK.md) (validación local del simulador ML sin consumir Azure).

**27 de noviembre de 2026 · H01-B2-A.** Validación funcional autenticada, RBAC y aislamiento de datos en navegador real (`http://localhost:58086/`) sobre `EcomixIA_QA_H01B2`.

- **Alcance y cambios** Provisión de `4` perfiles QA y credenciales de ensayo exclusivamente dentro de `EcomixIA_QA_H01B2` (sin exponer secretos); pruebas de login/logout, catálogo autenticado, aislamiento de mezclas (incluyendo bloqueo `403` al administrador sobre recetas ajenas), dashboard personal y `/Admin/*` con `joamedina2@upt.pe`, `joamedina@upt.pe`, `qa.unconfirmed@upt.pe` y `qa.disabled@upt.pe`.
- **Comprobaciones** `12 PASS`, `0 FAIL`, `0 BLOCKED`. Aislamiento confirmado en SQL (`session_id=60`, `PID 2536` en `EcomixIA_QA_H01B2`); IIS Express detenido y `Web.config` revertido byte a byte (`SHA256` verificado). Bases `EcomixIA` y `EcomixIA_Trial` intactas.

**27 de noviembre de 2026 · H01-B1.** Se ejecutaron en navegador real (`https://localhost:44357/`) las pruebas funcionales iniciales de catálogo público y autenticación, sin modificar código ni alterar registros en LocalDB.

- **Alcance y cambios** Validación de portada, navegación, restricciones anónimas sobre `/Materiales`, mensajes de error/redirección, formulario y validaciones de `/Account/Login` y protección de `/Dashboard`, `/Admin/Users` y `/Mezclas`. Actualización documental en [CURRENT_STATE.md](CURRENT_STATE.md), [NEXT_TASK.md](NEXT_TASK.md) y este traspaso (cambios locales pendientes de revisión y commit).
- **Comprobaciones** `10 PASS`, `0 FAIL`, `1 BLOCKED` (`B-05`: inicio/cierre de sesión y vista autenticada de `/Materiales` por ausencia de credenciales en local). Conteos intactos en `EcomixIA` (`4` usuarios, `2` roles, `10` materiales, `16` mezclas, `60` componentes, `10` auditorías); respaldos `.bak` previos verificados en `database/backups/`.
- **Último commit** `05d5f51` en `master` (sin `push`).
- **Próximo paso** Revisar los cambios documentales de H01-A/H01-B1 y autorizar [H01-B2](NEXT_TASK.md) junto con el ingreso directo de credenciales de ensayo en el entorno local.

**27 de noviembre de 2026 · H01-A.** Se completó la preparación y verificación local de EcoMix IA sin modificar código ni alterar datos.

- **Alcance y cambios** Validación del entorno (VS 2022, MSBuild, .NET Framework 4.7.2, IIS Express 10, LocalDB `MSSQLLocalDB`), compilación `Debug`, arranque temporal en `https://localhost:44357/` y revisión de configuración no sensible de correo (`SimulatedEmailService`) y cliente ML.
- **Comprobaciones** `GET /` y `GET /Materiales` devolvieron `200 OK`; DB `EcomixIA` `ONLINE` (`10` materiales, `16` mezclas, `10` auditorías, `2` roles, `4` usuarios). Sin llamadas a Azure ML ni pruebas mutantes.
- **Último commit** `05d5f51` en `master` (`docs(agents): establish shared context for Codex and Antigravity`, sin `push`).
- **Próximo paso** Ejecutar [H01-B1](NEXT_TASK.md) (validación funcional de catálogo público y autenticación en navegador real).

**27 de noviembre de 2026 · H00.2.** Antigravity recuperó correctamente el contexto de Codex a partir de [AGENTS.md](../../AGENTS.md), [CURRENT_STATE.md](CURRENT_STATE.md), [NEXT_TASK.md](NEXT_TASK.md) y este traspaso, completando el cierre documental y la consolidación en Git.

- **Alcance y cambios** Revisión de los cuatro documentos persistentes, conservación de enlaces al [README](../../README.md) y al [SAD H05](../../docs/revisiones/SAD_v1.2_Revision_H05.md) sin duplicar contenido, y registro del cierre H00.2 en `HANDOFF.md`.
- **Verificación** Confirmación del workspace, repositorio `joeguillenl/EcomixIA`, rama `master` en `1c751ee`, existencia de los destinos de enlaces relativos y ausencia de secretos o cambios fuera de alcance. Sin ejecución de pruebas funcionales.
- **Último commit base** `1c751ee` en `master`, consolidado a continuación en el commit local `docs(agents): establish shared context for Codex and Antigravity` (sin `push` al remoto).
- **Próximo paso** Obtener autorización expresa para iniciar H01 ([pruebas manuales del cierre H05-R](NEXT_TASK.md)).

**27 de noviembre de 2026 · H00.1.** Se añadió el índice operativo [AGENTS.md](../../AGENTS.md) y se registraron la línea base, la próxima tarea y este traspaso. El índice enlaza al README y al SAD existentes.

- **Último commit** `1c751ee` en `master`. Los cuatro archivos de H00.1 quedan como cambios locales para revisión.
- **Verificación** Diff documental y destinos de enlaces relativos. Las pruebas de aplicación quedan pendientes de una sesión autorizada.
- **Próximo paso** Obtener autorización para el alcance de [las pruebas manuales](NEXT_TASK.md).
