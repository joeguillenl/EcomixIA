# Traspaso de sesión

**4 de diciembre de 2026, hora de Lima · CHECKPOINT H02-A4-C1-R1.** ML publicó `cbf24ff` en `fix/ml-ghcr-deployment`, desde `main` en `fb92a39`. El [PR #6](https://github.com/JMedina255/EcoMix-IA-AzureML/pull/6) quedó en borrador para revisión.

- El commit ML reúne los seis archivos homologados. Se revisaron diffs, alcance y exclusión de secretos. Se reutilizaron las 15 pruebas focalizadas aprobadas.
- El commit MVC que añade este registro consolida solo `CURRENT_STATE.md`, `HANDOFF.md` y `NEXT_TASK.md` sobre `master` en `df86770`, preservando la evidencia de H02-A4-C1 y H02-A4-C1-R1.
- H02-A4-C2 sigue bloqueado. ACR conserva la ruta de reversión. [Siguiente tarea](NEXT_TASK.md)

**4 de diciembre de 2026, hora de Lima · H02-A4-C1-R1.** Homologación local de ML completada en `fix/ml-ghcr-deployment`, desde `main` en `fb92a39`. MVC conserva `master` en `df86770`.

- `docker/azure-container-app-spec.yaml` describe el PATCH ARM de la ACA existente en Express `Single`. Usa GHCR privado por el digest H02-A4-B-R, referencias `ghcr-pull-v1` y `api-key`, ingreso HTTPS/HTTP al puerto 8000 y la plantilla certificada con escala 0–1. Se conservan el FQDN, el entorno y la identidad asignada. El manifiesto omite sufijo, pesos, etiquetas y sondas ACA personalizadas.
- `README.md` y `docs/INFERENCE_OPERATIONAL_RUNBOOK.md` reflejan GHCR, renovación y reversión. `config/project_status.json` y `scripts/sync_state.py` generan el estado vigente en `docs/PROJECT_STATE.md`. Los informes históricos de ACR quedaron intactos.
- **PASS.** Validación offline del YAML, JSON y paridad con el respaldo certificado, `sync_state.py --check`, 15 pruebas de sincronización y diagnóstico, y `git diff --check` en ML. El árbol de trabajo queda local, sin commit ni push.
- **Pendiente.** Revisar e integrar la rama ML. H02-A4-C2 queda **NO APTO** hasta integrar y verificar dependencias y estabilidad, ensayar la restauración desde el OCI en un destino independiente y conseguir una lectura válida del costo acumulado con techo de USD 17. ACR sigue como reversión. [Siguiente tarea](NEXT_TASK.md)

**4 de diciembre de 2026, hora de Lima · H02-A4-C1.** **NO APTO para ejecutar H02-A4-C2.** Consultas de solo lectura sobre `master` local y remoto en `df86770`.

- **GHCR.** ARM confirmó a las 00:42:29 una revisión activa al 100 % en Express `Single`, con ACA `Succeeded`, revisión `Provisioned`, estado `ScaledToZero` y escala 0–1. La imagen y el registro efectivo coincidieron con el digest certificado. Log Analytics registró 37 líneas y cero errores críticos desde el corte. Se reutilizó el HTTP `200` en 12,83 s de H02-A4-B-R.
- **PAT.** GitHub confirmó el alcance exclusivo `read:packages` y vigencia hasta el 2 de enero de 2027 a las 05:53:41 de Lima. GHCR devolvió HTTP `200` y coincidieron la cabecera y el SHA-256 del índice descargado como manifiesto. Renovar para el 26 de diciembre. Validar primero el nuevo PAT y digest, cambiar la referencia a un secreto versionado en Express `Single` previa autorización, comprobar disponibilidad en frío y luego revocar el PAT anterior. [Autenticación de GHCR](https://docs.github.com/en/packages/working-with-a-github-packages-registry/working-with-the-container-registry)
- **Azure.** Resource Graph halló cero referencias de recursos al registro en la suscripción visible. ACR Basic sigue en `Succeeded` con una asignación directa `AcrPull` a la identidad de la ACA para reversión. Tareas, webhooks, réplicas, endpoints privados y tokens reportaron cero. Azure Monitor contabilizó cero pulls entre 00:20 y 00:44 de Lima. La ventana inaugural y la ausencia de logs diagnósticos de ACR limitan la atribución de los pulls previos.
- **Repositorios.** MVC mantiene referencias de evidencia y reversión en documentación. El código y las automatizaciones revisados carecen de referencias a ACR. ML `main` remoto en `fb92a39` conserva una dependencia operativa en el servidor y la imagen del manifiesto de ACA. README, runbook y el generador de estado contienen referencias que deben actualizarse según su uso. El workflow `validate.yml` revisado carece de llamadas a ACR. [Especificación ML observada](https://github.com/JMedina255/EcoMix-IA-AzureML/blob/fb92a395b63341fab43749fd392ba09defcec46d/docker/azure-container-app-spec.yaml)
- **Respaldo.** La verificación offline comprobó tamaño y SHA-256 de los 29 blobs del OCI, cierre completo del índice, plataforma `linux/amd64` y presencia de los tres manifiestos listados por ACR. Las ACL del layout son restringidas y coincide la huella del respaldo de ACA. El motor Docker local no respondió. La restauración en un destino independiente queda pendiente de prueba.
- **Presupuesto.** Cost Management devolvió HTTP `429` en tres intentos, respetando `Retry-After`. La última lectura `200` del mismo día a las 00:14:32 registró USD 5,258196 antes de impuestos. **USD 10,04** sigue como referencia estimada frente a **USD 17,00**, con IGV del 18 %, reservas para cargos pendientes, ACR por 72 h y USD 0,15 de reversión. El acumulado actual requiere una respuesta válida antes del retiro.
- Solo se actualizan los tres documentos de continuidad. Los pendientes de H01-C se conservan. [Siguiente tarea](NEXT_TASK.md)

#### Procedimiento de retiro de ACR

1. Corregir en ML la especificación y las instrucciones activas para GHCR por digest. Mantener Express `Single`, transporte HTTP/8000, HTTPS, FQDN, secretos por referencia y escala 0–1. Omitir sufijos, pesos y etiquetas. Verificar que MVC y ML integren los cambios aplicables y conservar sus evidencias históricas.
2. Acordar una ventana que cubra los ciclos de los consumidores y el rezago de métricas. Confirmar GHCR estable al 100 %, PAT vigente, cero consumidores de ACR y costo bajo USD 17 con impuestos, cargos pendientes y reservas. Si falla algún control, conservar ACR y su ruta de reversión.
3. Conservar copia privada independiente del OCI y respaldos sanitizados de ACA y ACR. Con autorización, ensayar restauración del índice y blobs en un registro alternativo, preservar el digest y demostrar que puede usarse con Express sin depender de ACR ni del PAT actual. Antes de retirar ACR todavía aplica el `PATCH` conjunto de H02-A4-B-R. Después se necesitarán el registro alternativo, su credencial y un único `PATCH` de plantilla y registro.
4. Solo con autorización explícita para eliminar y los controles aprobados, identificar por ARM el ACR exacto `crecomixprod` del grupo `EcomixIA` y retirar únicamente ese recurso. Conservar la identidad y la ACA. Tratar la eliminación del registro como irreversible. [Alcance de la recuperación de artefactos](https://learn.microsoft.com/en-us/azure/container-registry/container-registry-soft-delete-policy)
5. Confirmar por ARM que el registro ya no existe y que la ACA conserva el digest, el registro GHCR, el tráfico al 100 % y los estados `Succeeded` y `Provisioned`. Realizar una única sonda de disponibilidad si se autoriza, desde cero réplicas y con límite de 45 s. Cerrar con evidencia de costos y la referencia a la ruta de recuperación probada.

**4 de diciembre de 2026, hora de Lima · CHECKPOINT H01-C1 y H02-A4-B-R.** El commit funcional `4af5fb3` sobre `61a8496` contiene solo la corrección local. El commit documental que añade este registro conserva ambas certificaciones. Se revisaron el alcance, la exclusión de secretos y temporales, y `git diff --check`. La integración a `master` queda para revisión. [Pendiente inmediato](NEXT_TASK.md)

**4 de diciembre de 2026, hora de Lima · H02-A4-B-R.** **APTO para H02-A4-C.** Rama `fix/ecomix-h01-c1-defectos` sobre `61a8496`.

- Cost Management respondió HTTP `200` a las 00:14:32. USD 5,258196 contabilizados antes de impuestos y proyección acumulada de **USD 10,04** con IGV estimado del 18 %, USD 0,30 para corte y sonda y USD 0,15 reservados para revertir. Techo autorizado de **USD 17,00** y margen proyectado de **USD 6,96**. ACR sigue devengando su cargo recurrente.
- PAT operativo clásico de alcance `read:packages` validado hasta el 2 de enero de 2027. GHCR y ACR `:1.0.0` confirmaron `sha256:f50d37251430ad1e42d8df663554e0ea346a8dfffae8799393023d4afbb1d12a`. Respaldo privado verificado por SHA-256 `62CC7CFFD7D10D46B59C713F51B1D5CE4EA7E4C87D7E55B3DC5BC69AFF49F27C`, con ACL restringida y sin valores de secretos.
- Azure aceptó un solo `PATCH` de corte a las 00:19:25. La revisión quedó en `ca-ecomix-inference-api--latest`, Express `Single`, registro efectivo `ghcr.io` y 100 % de tráfico. Se conservaron FQDN, HTTPS, transporte HTTP en el puerto 8000, recursos, secretos y configuración ML, escala 0–1 e identidad de ACR. Se omitieron sufijo, pesos y etiquetas.
- El monitor comprobó el registro del destino. La sesión ARM caducó durante la espera y se renovó el acceso para continuar las lecturas. El primer intento de iniciar la contingencia se detuvo en la lectura ARM por HTTP `401`, antes de enviar un `PATCH` o una sonda. Conviene renovar el token en lecturas ante expiración y confirmar el estado real antes de decidir una reversión.
- ARM registró `Succeeded`, `Provisioned` y `ScaledToZero` a las 00:29:03 y 00:29:20, con cero réplicas reportadas y listadas. El único `GET /health/ready`, sin reintentos, devolvió HTTP `200`, modelo listo y **12,825487 s** frente a 45 s. A las 00:30:35 ARM confirmó `Running`, `Healthy` y GHCR al 100 %. Log Analytics registró 37 líneas, 6 eventos de inicio, 3 avisos de Plotly y 0 errores críticos en la ventana del corte.
- ACR quedó en `Succeeded`, con la imagen y la identidad `AcrPull` para reversión. Si se requiere, aplicar un único `PATCH` conjunto con registro ACR, referencia a su identidad y plantilla original `:1.0.0` revalidada por digest. Omitir el sufijo y comprobar `Succeeded`, `Provisioned` y ACR al 100 % por ARM. La reserva se conserva.
- Los tres documentos quedan locales y se conservaron los cinco cambios funcionales de H01-C1. H01-C2 mantiene pendientes la edición en línea, las vistas 403/404, el resumen de validación, el navbar y el footer con enlace de privacidad. Verificar en QA aislada y guardar evidencia para H01-C3 cuando se autorice. [Siguiente tarea](NEXT_TASK.md) · [Plan H01-C](#continuidad-local-h01-c)

**4 de diciembre de 2026, hora de Lima · H01-C1.** **APTO para H01-C2.** Rama `fix/ecomix-h01-c1-defectos`, sobre `61a8496`.

- `Web.config` declara lectura UTF-8 para Razor y el MIME `image/webp`. En Materiales, la vista muestra Editar solo a Administrador. El GET usa la comprobación de rol ya existente para responder 403 al usuario autenticado sin ese permiso. El POST conserva la autorización por rol y el antiforgery.
- En Mezclas, el layout es el único renderizador del aviso de éxito. Los dos badges de snapshot pueden envolver el texto dentro de sus tarjetas.

| Caso | Resultado | Evidencia en Chrome |
| --- | --- | --- |
| C1-01 WebP | PASS | HTTP 200, `image/webp` e imagen decodificada de 1672 px. La primera ejecución tuvo un selector inválido en el arnés y se repitió solo este caso. |
| C1-02 UTF-8 | PASS | Dashboard y las tres páginas de Admin mostraron acentos sin mojibake. |
| C1-03 permisos de Editar | PASS | Para Registrado, enlace ausente y GET directo en 403. Para Administrador, enlace presente y GET en 200. El visitante anónimo volvió a Login. |
| C1-04 aviso único | PASS | Un aviso al duplicar y uno al eliminar. La copia preservó el snapshot y su eliminación se verificó en QA. |
| C1-05 badge a 1280 px | PASS | Dos badges completos dentro de las tarjetas y sin desborde horizontal. |
| Aislamiento por propietario | PASS | Listas separadas, tres lecturas ajenas en 403 y dos operaciones ajenas de escritura en 403. |

- Compilación `Debug|Any CPU` exitosa. Las pruebas se realizaron en Chrome 158 e IIS Express con un sitio temporal conectado solo a `EcomixIA_QA_H01B2`. Se retiraron las cuentas y mezclas de prueba, y los conteos y checksums volvieron a coincidir con el estado previo. Se detuvieron los procesos y se retiraron los archivos temporales. Las bases originales y Azure quedaron fuera de la prueba.
- Los cinco archivos funcionales y los tres documentos quedan locales sobre `61a8496`. Se conservó el plan de H02-A4-P. [Siguiente tarea](NEXT_TASK.md)

**3 de diciembre de 2026, hora de Lima · H02-A4-P.** Planificación sobre `master` (`61a8496`). Se mantiene ACR y se prioriza H01-C1. H02-A4 continúa suspendido.

#### Evidencia del intento H02-A4-B

- Azure rechazó el primer cambio con `ExpressRevisionSuffixNotSupported`. Tras omitir el sufijo, aceptó la actualización y reutilizó `--latest`. Durante el aprovisionamiento quedó configurado GHCR y la identidad administrada de ACR siguió asignada a la app. El monitor trató la desaparición de la referencia ACR como fallo y abortó antes de la sonda de GHCR.
- La primera reversión cambió solo la imagen a ACR y falló con `BuildFailed` por autenticación. H02-A4-B-REC-R restauró juntos registro, referencia de identidad y plantilla. H02-A4-B-REC-V certificó ACR al 100 % y HTTP `200` desde cero réplicas en 11,66 s. GHCR sigue certificado en aislamiento por H02-A3-R2. El corte GHCR en la ACA original queda sin certificación.

#### Migración corregida en Express Single

1. Antes del cambio, confirmar presupuesto para corte y reversión, ausencia de operaciones pendientes, PAT operativo `read:packages` vigente, digest en GHCR y respaldo de ACA sin valores secretos. Verificar que `:1.0.0` en ACR conserve el mismo digest y que la identidad siga asignada con `AcrPull`.
2. Actualizar la misma ACA en un `PATCH` con el registro efectivo GHCR, la referencia de su secreto operativo y la plantilla con la imagen por digest. Preservar FQDN, ingreso HTTPS, puerto 8000, recursos, escala 0–1 y configuración y secretos ML. Mantener `Single` y omitir `revisionSuffix`, pesos y etiquetas. Mantener ACR y su identidad asignada para restaurarlos cuando proceda. [SKU Express](https://learn.microsoft.com/en-us/azure/container-apps/express-overview)
3. Verificar por ARM imagen, registro y tráfico efectivo, con estados `Succeeded` y `Provisioned`. Registrar el motivo y las réplicas. Tras confirmar cero réplicas, realizar una única sonda autorizada con HTTP `200`, modelo listo y latencia inferior a 45 s. Ante fallo terminal, cambio de configuración protegida o vencimiento de la ventana aprobada, comprobar la operación en curso y restaurar ACR.
4. Revertir en un `PATCH` con la entrada ACR y su identidad junto con la plantilla `:1.0.0` verificada por digest. Conservar el modo y el endpoint, y dejar que Azure asigne el nombre. Verificar `Succeeded`, `Provisioned` y ACR al 100 % antes de certificar disponibilidad. Mantener el registro hasta certificar GHCR y resolver las dependencias de retiro.

#### Costos y viabilidad

La proyección de cierre de USD 9,51 parte de USD 5,26 registrados antes de impuestos e incluye IGV estimado y USD 0,55 de reserva para 72 h de ACR. El cargo observado de ACR fue de aproximadamente USD 0,17 al día antes de impuestos. Al agotar la ventana reservada, el margen nominal de USD 0,49 cubre aproximadamente dos días completos más a ese ritmo. Revalidar los cargos antes de ampliar la ventana. [Precio de ACR](https://azure.microsoft.com/en-us/pricing/details/container-registry/)

| Alternativa | Costo adicional antes de IGV | Total acumulado estimado |
| --- | ---: | ---: |
| ACR y trabajo MVC local | USD 0 de Azure adicional dentro de la reserva | USD 9,51 |
| Corte GHCR en la ACA original, incluida reversión | USD 0,45 | USD 10,04 |
| Otra prueba Express aislada | USD 0,30 | USD 9,87 para la prueba. USD 10,40 si se suma el corte |
| Prueba aislada en ACA estándar | USD 0,45 | USD 10,04 antes del corte |

Para completar la migración, el corte en la misma ACA es la opción de menor costo evaluada. GHCR mantiene gratuitos el almacenamiento y la transferencia del registro. Con las reservas actuales, el corte queda fuera del techo de USD 10. La continuidad local cabe durante la ventana reservada de ACR. [Facturación de GHCR](https://docs.github.com/en/billing/concepts/product-billing/github-packages)

#### Continuidad local H01-C

| Etapa | Hallazgo | Aceptación |
| --- | --- | --- |
| H01-C1 | Imagen WebP con 404.3 | El recurso del carrusel devuelve 200 con `image/webp` y se renderiza. El archivo existe en Git. La asignación MIME efectiva queda por verificar. |
| H01-C1 | Mojibake en Dashboard y Admin | Tildes y ñ se muestran correctamente en Dashboard y las vistas de Admin revisadas. |
| H01-C1 | Enlace Editar de materiales visible a Registrado | El enlace se muestra a Administrador. Registrado sigue recibiendo 403 por acceso directo. Los métodos Edit ya exigen Administrador. |
| H01-C1 | Alerta duplicada en Mezclas | Aparece un solo aviso al duplicar y al eliminar. La vista y el layout leen `TempData["Mensaje"]`. |
| H01-C1 | Desborde del badge de snapshot | El badge completo cabe a 1280 px y no provoca desplazamiento horizontal. |
| H01-C2 | Edición en línea de cantidades | La cantidad se guarda desde la fila, con validación, aislamiento por propietario y snapshot conservado. |
| H01-C2 | Vistas 403 y 404 | Las vistas orientan al usuario y conservan el código HTTP correspondiente. |
| H01-C2 | Resumen de validación vacío | El resumen aparece al haber errores y se oculta cuando está vacío. |
| H01-C2 | Navbar autenticado a 1280 px | La navegación de Registrado y Administrador sigue visible, usable y sin desborde. |
| H01-C2 | Footer y privacidad en portada | La portada muestra un footer con un enlace de privacidad que resuelve. |

H01-C3 certificará los diez casos en navegador local con los roles y tamaños afectados, usando la base aislada `EcomixIA_QA_H01B2` y mocks si corresponde. Registrará resultados y regresiones focalizadas. H01-C1 queda como único paso inmediato, pendiente de autorización. [Siguiente tarea](NEXT_TASK.md)

El análisis reutilizó evidencias de Azure y consultó solo fuentes públicas de precios y soporte. Las comprobaciones de esta sesión fueron documentales y de lectura focalizada de código. El diff de continuidad queda local sobre `61a8496`.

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
