# Estado actual de EcoMix IA

**4 de diciembre de 2026, hora de Lima.** MVC `master` local en `e65a7f2`. El `master` remoto en `eab582d` ya contiene `86f9fd8` y coincide con su árbol. La certificación de Resend corresponde a `86f9fd8` y se documentó en `feat/ecomix-resend-email`. ML `main` en `e3397ea`, según la última comprobación remota. [Traspaso](HANDOFF.md#email-h02-a--certificación-real-restringida)

## Operación en Azure

- **MVC publicado.** DEPLOY-H04-REC acredita HTTPS en App Service Windows F1. AUTH-H01-C confirmó Azure SQL Free con `AutoPause` y devolvió el firewall a sus 32 reglas originales de App Service tras la certificación. [Certificación DEPLOY-H04-REC](HANDOFF.md#deploy-h04-rec) · [Cierre AUTH-H01-C](HANDOFF.md#auth-h01-c--alta-y-certificación-en-azure)
- **Correo y cuentas.** AUTH-H01-C certificó el inicio de sesión personal del administrador inicial y dio de alta dos cuentas demo habilitadas, confirmadas y con rol exclusivo `Registrado`. Ambas iniciaron sesión y superaron las pruebas de aislamiento y auditoría en Azure. El registro, la recuperación y el reenvío públicos siguen bloqueados en la configuración certificada de correo simulado. [Cierre AUTH-H01-C](HANDOFF.md#auth-h01-c--alta-y-certificación-en-azure)
- **ML y reversión.** Se conserva la certificación de GHCR por digest al 100 % y el PAT operativo vigente hasta el 2 de enero de 2027. H02-A4-C-R certificó el arranque y la inferencia local en Docker sin red desde el OCI privado. La segunda copia está en D: con ACL restringida. C: y D: comparten disco físico. ACR sigue disponible para reversión. [Ensayo y respaldo](HANDOFF.md#h02-a4-c-r--recuperación-local-certificada)
- **Presupuesto Azure acumulado máximo de USD 17,00.** La última lectura de Cost Management fue USD 5,157093 antes de impuestos. Se conserva la proyección anterior de USD 10,08 con el acumulado histórico más alto y las reservas. El ensayo local prescindió de infraestructura Azure y de la reserva adicional del ensayo con GitLab. [Evidencia presupuestal](HANDOFF.md#h02-a4-c--preparación-de-recuperación-independiente)

## Prioridades de continuidad

1. **AUTH-H01 · Completado.** Acceso personal del administrador y alta auditada de las dos cuentas demo certificados en Azure. Las credenciales individuales quedaron en Credential Manager para uso manual del operador. [Traspaso](HANDOFF.md#auth-h01-c--alta-y-certificación-en-azure)
2. **H02-A4-C-R · Recuperación local certificada.** GitLab queda descartado. La recuperación en Azure se reserva para contingencia bajo demanda. H02-A4-C2 sigue **NO APTO** mientras se completa la ventana de observación inicial de 24 horas de ACR, hasta el 5 de diciembre a las 00:31 de Lima. [Próxima tarea](NEXT_TASK.md)
3. **EMAIL-H02-A · Piloto real certificado.** Resend aceptó dos correos al único destinatario autorizado. La recepción y el uso de ambos enlaces se verificaron en HTTPS local tras reiniciar IIS Express. Se reutilizaron las 45 comprobaciones de EMAIL-H01-B. Queda pendiente prevenir el registro de URLs con tokens en los logs de diagnóstico. La habilitación pública requiere un dominio verificado, autorización y certificación propias. [Dictamen](HANDOFF.md#email-h02-a--certificación-real-restringida)
4. **DEPLOY-H05/H01-B3-B · Certificación funcional.** Reutilizar el cierre DEPLOY-H04 y las pruebas locales. Certificar roles, flujos y aislamiento por propietario con cuentas de ensayo autorizadas. La inferencia real requiere autorización expresa. [Certificación previa](HANDOFF.md#deploy-h04-rec)
5. **SIM-H01–H04 · Rediseño visual del simulador.** Partir de la vista actual y conservar el contrato ML y los comportamientos certificados. [Simulador](../../Views/Mezclas/Simulador.cshtml)
6. **LLM-H01–H03 · Recomendaciones inteligentes.** Definir el alcance y validar con datos de ensayo antes de integrar un proveedor o realizar llamadas con posible costo.
7. **H01-C2/C3 · Mejoras generales y regresión.** Retomar las cinco mejoras de UX pendientes y certificar los diez casos previstos sobre la base QA aislada. [Continuidad H01-C](HANDOFF.md#continuidad-local-h01-c)

La autorización de AUTH-H01-C quedó ejecutada. El retiro de recursos, los cambios de esquema y las operaciones con posible costo requieren autorización expresa.

Las certificaciones previas de H01 sobre `EcomixIA_QA_H01B2`, la regresión ML con mocks de H01-C0/C0-S, el cierre H01-C1 y las 80/80 pruebas archivadas de H05-R siguen disponibles para reutilización. [Traspaso histórico](HANDOFF.md) · [Resultado H05-R](../../tests/Test_Results_H05_Summary.json)

[README](../../README.md) · [SAD H05](../../docs/revisiones/SAD_v1.2_Revision_H05.md)
