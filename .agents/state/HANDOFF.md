# Traspaso de sesión

**3 de diciembre de 2026, hora de Lima · H02-SESSION-CLOSE.** **ACR recuperado y certificado. H02-A4 suspendido.**

- La ACA original sigue en Express `Single` con ACR al 100 %. H02-A4-B-REC-V confirmó un único `GET /health/ready` desde cero réplicas, HTTP `200`, modelo listo en 11,66 s y cero errores críticos en los logs revisados. El endpoint y la configuración ML se conservaron.
- La última proyección acumulada es de **USD 9,51** sobre el límite de USD 10, con USD 5,26 registrados antes de impuestos, reservas de operación e IGV estimado. Se reutilizó la medición de H02-A4-B-REC-V.
- Express rechazó los pesos de tráfico y los sufijos de revisión explícitos. Al cambiar la imagen, conservó solo la referencia del registro de destino. La identidad seguía asignada a la ACA, pero la reversión que cambió solo la imagen falló por autenticación. Identificar el destino por imagen y digest, configuración del registro y tráfico efectivo en ARM.
- Registrar los estados y motivos exactos de ACA y de la revisión antes de concluir que hubo un fallo. Confirmar el conteo de réplicas con el inventario de ARM. El apagado ordenado y el aviso de Plotly se observaron durante arranques correctos.
- Los respaldos privados de ACA de H02-A3 y H02-A4-B coincidieron con su SHA-256 y carecen de secretos en línea. Se verificaron sus ACL y las del layout OCI, cuyo índice coincide con el digest certificado y conserva sus 29 objetos. `Web.Secrets.config` está ignorado y fuera de Git. El cierre parte de `4b91c6d`.

#### Reversión compatible con Express

1. Confirmar por ARM que la ACA no tenga una operación pendiente. Verificar el respaldo, la identidad administrada y su permiso `AcrPull`. Comprobar que `:1.0.0` en ACR resuelva al digest certificado antes del cambio.
2. Aplicar un solo `PATCH` a la ACA original en `Single` con la entrada ACR que referencia la identidad y la plantilla original `:1.0.0` juntas. Omitir `revisionSuffix` y conservar FQDN, ingreso, puerto, recursos, escala 0–1 y referencias a secretos ML.
3. Comprobar `Succeeded`, `Provisioned`, la referencia ACR y el 100 % del tráfico antes de cualquier comprobación HTTP autorizada. Si la actualización falla, registrar el estado observado y detener los cambios.

El paso inmediato queda suspendido en [NEXT_TASK](NEXT_TASK.md).

**3 de diciembre de 2026, hora de Lima · H02-A4-B-REC-V.** **Servicio ML disponible en ACR** sobre `master` (`4b91c6d`).

- Cost Management respondió `200` a las `04:30:27 UTC` del 4 de diciembre. Registró USD 5,26 antes de impuestos. Proyección de **USD 9,51** con IGV estimado, reservas y USD 0,05 para la sonda.
- A las `04:32:21.466 UTC`, ARM confirmó ACA `Succeeded` y revisión `ca-ecomix-inference-api--latest` `Provisioned`, con ACR al 100 %. Estado inicial `ScaledToZero`, cero réplicas reportadas y cero en el inventario.
- Un único `GET /health/ready` sin reintentos devolvió HTTP `200` y `model_ready=true` en **11,660564 s**, por debajo del timeout MVC de 45 s. Log Analytics recuperó 23 líneas tras la restauración, con 4 mensajes de arranque, 2 avisos benignos de Plotly y cero errores críticos.
- La comprobación final de ARM confirmó la misma revisión, endpoint y ACR al 100 %. Los cambios de continuidad quedan locales. [Siguiente tarea](NEXT_TASK.md)

**3 de diciembre de 2026, hora de Lima · H02-A4-B-REC-R.** **ACR restaurado por ARM** sobre `master` (`4b91c6d`).

- Se verificó el respaldo privado, SHA-256 `f7d0fb16e8d4…`. ARM mostraba `Failed` y cero réplicas, sin operaciones recientes pendientes. La identidad seguía asignada con `AcrPull`. La consulta de costo respondió `200` tras respetar `Retry-After`. Acumulado de USD 5,26 antes de impuestos y proyección de **USD 9,45**, incluidos impuestos estimados y USD 0,15 de reserva para la restauración.
- Se verificó `:1.0.0` contra `sha256:f50d37251430ad1e42d8df663554e0ea346a8dfffae8799393023d4afbb1d12a` y se restauró en el mismo `PATCH` la plantilla original y la entrada de registro ACR con la identidad administrada. Azure asignó el nombre a partir de una solicitud sin `revisionSuffix`. El intento anterior cambió solo la imagen de reversión y Azure registró un fallo de autenticación porque faltaba la referencia de ACR.
- Se aplicó un solo cambio a las `04:23:56.083 UTC` del 4 de diciembre. A las `04:24:19.097 UTC`, Azure reportó `Succeeded` para ACA y `Provisioned` para `ca-ecomix-inference-api--latest`, con `Running`, `healthState=None`, una réplica y ACR al 100 %. Azure asignó el nombre de revisión. Coinciden el FQDN, el puerto 8000, el transporte HTTP con ingreso HTTPS, los recursos, la configuración ML, las definiciones de secretos y la escala 0–1.
- La disponibilidad HTTP queda pendiente de autorización específica. H02-A4-C sigue bloqueado. Los tres cambios documentales quedan locales sobre `4b91c6d`. [Siguiente tarea](NEXT_TASK.md)

**3 de diciembre de 2026 · H02-A4-A.** Planificación y consultas de lectura sobre `master` (`4b91c6d`). **NO APTO para ejecutar H02-A4-B** hasta validar el PAT operativo.

- **Línea base:** Express `Single`, la revisión `ca-ecomix-inference-api--latest` al 100 % en ACR, puerto `8000`, transporte HTTP con ingreso HTTPS, 1 vCPU, 2 GiB, 4 GiB efímeros y escala 0–1. ACR Basic conserva `ecomix-ml-inference:1.0.0` con el digest certificado en H02-A3-R2, que también sirve de reversión por digest.
- **Dependencias de ACR:** Resource Graph halló una referencia visible, la ACA original, en la suscripción consultada. El registro tiene un repositorio, tres manifiestos (dos sin etiqueta) y una asignación `AcrPull`. Tareas, webhooks, replicaciones y conexiones privadas reportaron cero. Azure Monitor registró 16 pulls exitosos en siete días, sin categorías de diagnóstico habilitadas para atribuirlos. `docker/azure-container-app-spec.yaml` del repositorio ML sigue apuntando a ACR.
- **Costo:** Cost Management confirmó USD 5,12 antes de impuestos a las `10:46:31 UTC`. Reserva de USD 0,55 para 72 h de ACR, USD 1,00 por rezagos, USD 0,60 para los dos ensayos anteriores sin costo directo registrado al corte y USD 0,45 para cambio y reversión (USD 0,30 y 0,15). Total proyectado **USD 9,11** con IGV estimado de 18 % y margen de USD 0,89. Revalidar al ejecutar. [Facturación de GHCR](https://docs.github.com/en/billing/concepts/product-billing/github-packages)
- **Credencial operativa:** PAT clásico independiente con alcance exclusivo `read:packages` y acceso `Read` al paquete. La búsqueda exacta en Windows confirmó que la entrada propuesta `ecomixia-ghcr-operational-pull` está ausente. El PAT de certificación vence el 10 de diciembre. Validar cuenta, alcance, fecha de vencimiento y manifiesto certificado mediante lectura autenticada. Tras autorización, transferir directamente al secreto versionado de ACA y referenciarlo desde el registro. Proponer vigencia de 30 días y renovar siete días antes del vencimiento. Validar el PAT nuevo, aprovisionar una revisión `Single` con el nuevo secreto, comprobar la disponibilidad en frío y revocar el anterior una vez completado el cambio. [Autenticación de GHCR](https://docs.github.com/en/packages/working-with-a-github-packages-registry/working-with-the-container-registry)
- **Cambio previsto:** respaldar la configuración sin valores secretos y verificar el digest de ACR antes del corte. Conservar la misma ACA, su FQDN, ingreso, modo `Single`, entorno, recursos, escalado, variables y referencia `ECOMIX_API_KEY`. Añadir GHCR sin retirar la identidad de ACR y crear una revisión mediante actualización por digest `sha256:f50d37251430ad1e42d8df663554e0ea346a8dfffae8799393023d4afbb1d12a`. Seguir la activación por ARM y validar `GET /health/ready` en el endpoint existente. [Revisiones Single](https://learn.microsoft.com/en-us/azure/container-apps/revisions)
- **Reversión:** si GHCR no se activa, verificar que ACR sigue recibiendo el 100 %. Si GHCR llega a servir y falla la preparación, cambia la configuración o vence la ventana aprobada, actualizar la misma ACA en `Single` con la plantilla original y `crecomixprod.azurecr.io/ecomix-ml-inference` por el digest anterior. Restaurar la entrada ACR y su identidad junto con la plantilla en un solo cambio. Omitir el sufijo en Express según H02-A4-B-REC-R. Confirmar la revisión ACR activa al 100 %, el mismo FQDN y la preparación HTTP.
- **Retiro posterior de ACR:** verificar un arranque en frío desde GHCR en la ACA original y estabilidad durante la ventana acordada. Resolver la referencia de la especificación ML y confirmar consumidores, automatizaciones y pulls antes de retirar la referencia del registro. Confirmar que los manifiestos que deban conservarse están archivados y comprobar recuperación alternativa por digest a partir del OCI privado. Revalidar presupuesto y obtener autorización específica antes de eliminar el recurso.
- **Cierre local:** se actualizaron los tres documentos de continuidad. Las consultas de Azure fueron de solo lectura. Se reutilizó la certificación previa de GHCR. Último commit `4b91c6d`. [Siguiente tarea](NEXT_TASK.md)

**3 de diciembre de 2026 · H02-A3-R2.** Certificación final en Express sobre `master` (`4b91c6d`). **APTO para H02-A4.**

- **Presupuesto:** Cost Management respondió `200` a las `10:25:17 UTC`, con USD 5,12 registrados antes de impuestos. Proyección acumulada de **USD 8,58** con reserva ACR, contingencia, intento anterior, prueba y limpieza de R2 e IGV estimado.
- **Monitor:** 14 casos de estados y 7 de logs pasaron offline. El límite operativo fue de 15 minutos de ejecución y 3 de limpieza. El monitor distinguió transiciones temporales y fallos críticos. Los avisos de Plotly se contabilizaron por separado.
- **Configuración y estados:** una app temporal reutilizó el entorno Express y el digest privado certificado, con puerto `8000`, transporte `http` sobre ingreso HTTPS, 1 vCPU, 2 GiB, 4 GiB efímeros y escala 0–1. La revisión pasó de `Provisioning` a `Running` y `Healthy`, con una réplica y cero reinicios. Azure reportó `ScaledToZero`, `Provisioned`, activa y cero réplicas tanto en el estado como en el listado a las `10:38:01.299 UTC` y `10:38:15.422 UTC`. No hubo motivos de fallo en esas lecturas.
- **Sonda y logs previos a la limpieza:** un único `GET /health/ready` desde cero réplicas, HTTP `200` en **12,743542 s**. Se recuperaron 11 líneas de consola con 3 de arranque, un aviso opcional de Plotly y cero errores críticos. El HTTP y la latencia proceden del cliente de la sonda. La imagen ejecuta Uvicorn con `--no-access-log`.
- **Limpieza y cierre:** Azure confirmó la ausencia de la app y la conservación del entorno. Plantilla y configuración originales coinciden con la línea base. `ca-ecomix-inference-api--latest` conservó ACR al 100 %. Los tres documentos quedan como cambios locales pendientes de revisión sobre `4b91c6d`. [Siguiente tarea](NEXT_TASK.md)

**3 de diciembre de 2026 · H02-A3-D.** Diagnóstico de solo lectura sobre `master` (`4b91c6d`). **NO APTO para H02-A4.**

- **Aplicación:** el log exacto fue `prophet.plot: Importing plotly failed. Interactive plots will not work.` a las `09:59:41.134 UTC`. El modelo terminó de cargar y Uvicorn completó el arranque en **4,95 s**. El histórico de ACR también contiene ese mensaje en arranques completados. La muestra comparable de ACR tardó **5,75 s** dentro del proceso.
- **Plataforma y monitor:** Uvicorn empezó un cierre ordenado a las `10:04:41.489 UTC`, **297,04 s** después del arranque y **4,34 s** antes de que Azure registrara el inicio del borrado. Es compatible con la reducción por inactividad. El monitor reunió `Failed`, `Degraded` y `Deprovisioning` bajo un mensaje genérico. La consulta de logs de plataforma no devolvió evidencia utilizable, por lo que el estado exacto y la causa del escalado quedan sin confirmar. [Escalado de ACA](https://learn.microsoft.com/en-us/azure/container-apps/scale-app)
- **Configuración comparada:** las dos apps usaron el digest certificado, puerto `8000`, 1 vCPU, 2 GiB, escala 0–1 y el mismo comando Uvicorn de la imagen. Ambas carecían de probes ACA personalizados. El OCI incluye un `HEALTHCHECK` local a `/health/live`. Se copiaron las cuatro variables ML sin secretos y se inyectó `ECOMIX_API_KEY` desde un secreto propio en el ensayo. La original usó transporte `Http`, identidad administrada ACR y almacenamiento efímero mostrado de 4 GiB. El ensayo usó `auto`, secreto de registro GHCR y dejó el almacenamiento al valor predeterminado.
- **OCI local:** disponibles el índice certificado, el manifiesto Linux `amd64` y los 29 blobs archivados. El cliente Docker está instalado, pero el daemon no respondió y WSL no pudo enumerar un runtime utilizable. Queda pendiente una comprobación offline con importación local y `pull` desactivado.
- **Presupuesto:** Cost Management devolvió HTTP `429` al intentar actualizar el importe. Sobre el último acumulado confirmado de USD 5,12 antes de impuestos se mantienen USD 0,55 de ACR, USD 1,00 por rezagos y USD 0,30 por prueba y limpieza de Express. El total proyectado quedó en **USD 8,23** con 18 % de IGV estimado. Una repetición Express se proyecta en **USD 8,58**, o **USD 8,76** con la alternativa estándar y la reserva del intento anterior.
- **Cierre local:** diagnóstico registrado en los tres documentos de continuidad. La certificación siguiente requiere autorización y presupuesto actualizado. Último commit `4b91c6d`. [Siguiente tarea](NEXT_TASK.md)

**3 de diciembre de 2026 · H02-A3-R.** **NO APTO para H02-A4.** Base MVC `master` (`4b91c6d`).

- **Viabilidad y cuota:** se reutilizó `env-ecomix-prod` en modo `Express`. Chile Central registraba 1/1 entornos Express y 0/1 entornos estándar. Se creó únicamente la app temporal `ca-ecomix-h02a3r-00cc0a` con HTTPS, GHCR privado por digest, 1 vCPU, 2 GiB y escala 0–1.
- **Presupuesto:** USD 5,12 registrados antes de impuestos. Con USD 0,55 de reserva ACR, USD 1,00 por cargos rezagados, USD 0,20 de prueba, USD 0,10 de limpieza y 18 % de IGV estimado, el total proyectado fue **USD 8,23** sobre un techo de USD 10.
- **Resultado:** Azure llegó a reportar la revisión aprovisionada con una réplica. Marcó un estado de fallo antes de verificarse escala a cero. Se enviaron cero solicitudes a `/health/ready`. Los logs saneados registraron dos eventos de arranque y un error de consola sin causa confirmada.
- **Limpieza:** Azure confirmó la ausencia de la app temporal. Se conservaron el entorno y ACR. La plantilla y la configuración de la ACA original coincidieron con la línea base y la misma revisión ACR conservó el 100 %.
- **Pendiente inmediato:** evaluar una ACA estándar Consumption aislada, con autorización de infraestructura y presupuesto revalidado. Proyección de **USD 8,41** con IGV estimado, incluidos USD 0,30 de prueba y USD 0,15 de limpieza. Los documentos quedan pendientes de revisión local sobre `4b91c6d`. [Siguiente tarea](NEXT_TASK.md)

**3 de diciembre de 2026 · H02-A3 reanudado.** **NO APTO para H02-A4.** Base MVC `master` (`4b91c6d`).

- **GHCR:** autenticación válida con PAT clásico de alcance exclusivo `read:packages`, con vencimiento el 10 de diciembre de 2026. HTTP `200` al consultar `1.0.0`. El SHA-256 del manifiesto y la cabecera del registro coinciden con el digest certificado en H02-A2-L.
- **Costo:** Cost Management confirmó USD 5,12 antes de impuestos. La proyección de USD 6,77 incluye USD 0,55 de reserva ACR para 72 h, USD 1,00 para cargos rezagados y USD 0,10 estimados para la prueba.
- **ACA:** se guardó un respaldo privado sin valores secretos, SHA-256 `46c71bf982d9…`. Azure devolvió HTTP `400` (`ExpressTrafficWeightsNotSupported`) al intentar habilitar `Multiple` con ACR fijado por nombre. Se detuvo la certificación con cero llamadas a `/health/ready`.
- **Reversión verificada:** modo `Single`, plantilla original, revisión ACR `ca-ecomix-inference-api--latest` al 100 % y cero réplicas. Cero revisiones, etiquetas y referencias a credenciales GHCR de H02-A3 en ACA.
- **Cierre local:** cambios de estado, traspaso y próxima tarea pendientes de revisión. Último commit `4b91c6d`. [Siguiente tarea](NEXT_TASK.md)

**3 de diciembre de 2026 · H02-A3.** Prevalidación de la certificación GHCR sobre `master` (`4b91c6d`). **Bloqueado · NO APTO para H02-A4.**

- **Comprobaciones de esta sesión:** ausencia de la entrada privada prevista para el PAT clásico `read:packages`. Azure Cost Management mostró un cargo ACR de USD 0,1666 por día completo reciente. Se reutilizó el acumulado de H02-REC de USD 5,12 antes de impuestos y el digest certificado en H02-A2-L.
- **Presupuesto:** USD 0,55 de reserva ACR para 72 h, USD 1,00 de contingencia por cargos rezagados aún sin importe confirmado y USD 0,10 estimados para la prueba. Total proyectado de **USD 6,77** frente al límite de **USD 10,00**. Recalcular al retomar.
- **Ejecución:** cero llamadas al endpoint ML y cero cambios en ACA. El respaldo previo sigue como evidencia de H02-REC. Quedan pendientes un respaldo actualizado y la prueba aislada.
- **Cierre local:** `4b91c6d` es el último commit. Los cambios en `CURRENT_STATE.md`, `HANDOFF.md` y `NEXT_TASK.md` quedan pendientes de revisión. [Siguiente tarea](NEXT_TASK.md)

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
