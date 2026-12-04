# Estado actual de EcoMix IA

**4 de diciembre de 2026, hora de Lima.** Checkpoint AUTH-H01 sobre MVC `master` en `34ea440`, con base funcional `4a50e26`. Línea base ML `main` en `e3397ea` según el cierre de integración con CI 4/4. [Traspaso](HANDOFF.md#auth-h01--checkpoint)

## Operación en Azure

- **MVC publicado.** DEPLOY-H04-REC acredita HTTPS en App Service Windows F1. AUTH-H01-C confirmó Azure SQL Free con `AutoPause` y devolvió el firewall a sus 32 reglas originales de App Service tras la certificación. [Certificación DEPLOY-H04-REC](HANDOFF.md#deploy-h04-rec) · [Cierre AUTH-H01-C](HANDOFF.md#auth-h01-c--alta-y-certificación-en-azure)
- **Correo y cuentas.** AUTH-H01-C certificó el inicio de sesión personal del administrador inicial y dio de alta dos cuentas demo habilitadas, confirmadas y con rol exclusivo `Registrado`. Ambas iniciaron sesión y superaron las pruebas de aislamiento y auditoría en Azure. El registro, la recuperación y el reenvío públicos siguen bloqueados en la configuración certificada de correo simulado. [Cierre AUTH-H01-C](HANDOFF.md#auth-h01-c--alta-y-certificación-en-azure)
- **ML y reversión.** La última certificación de la ACA original en Express `Single` registra el 100 % del tráfico con GHCR por digest y `/health/ready` en HTTP 200 desde cero réplicas en 12,83 s. Se conservan ACR y el OCI privado verificado. La homologación del manifiesto ML ya se integró y queda pendiente ensayar la restauración independiente. [Retiro de ACR](HANDOFF.md#procedimiento-de-retiro-de-acr)
- **Presupuesto Azure acumulado máximo de USD 17,00.** AUTH-H01-C revalidó USD 5,157093 antes de impuestos y USD 9,94 proyectados con la reserva previa e IGV estimado. Con el acumulado histórico más alto, la proyección conservadora es USD 10,08, con margen de USD 6,92. [Evidencia presupuestal](HANDOFF.md#auth-h01-c--alta-y-certificación-en-azure)

## Prioridades de continuidad

1. **AUTH-H01 · Completado.** Acceso personal del administrador y alta auditada de las dos cuentas demo certificados en Azure. Las credenciales individuales quedaron en Credential Manager para uso manual del operador. [Traspaso](HANDOFF.md#auth-h01-c--alta-y-certificación-en-azure)
2. **H02-A4-C · Retiro seguro de ACR.** H02-A4-C2 sigue **NO APTO**. Reutilizar la certificación de GHCR y el OCI, revalidar dependencias y costos, y certificar la recuperación independiente antes de solicitar autorización de retiro. [Controles y reversión](HANDOFF.md#procedimiento-de-retiro-de-acr)
3. **EMAIL-H01/H02 · Resend, registro y recuperación real.** Reutilizar la infraestructura de correo transaccional y las acciones de Identity. El registro en Azure requiere una habilitación explícita en código y configuración. Validar entrega real, confirmación y restablecimiento en ensayo autorizado antes de habilitar los flujos públicos. [Adaptadores](../../Services/TransactionalEmailSenderFactory.cs) · [Guardas](../../Services/RegistrationSafetyGate.cs)
4. **DEPLOY-H05/H01-B3-B · Certificación funcional.** Reutilizar el cierre DEPLOY-H04 y las pruebas locales. Certificar roles, flujos y aislamiento por propietario con cuentas de ensayo autorizadas. La inferencia real requiere autorización expresa. [Certificación previa](HANDOFF.md#deploy-h04-rec)
5. **SIM-H01–H04 · Rediseño visual del simulador.** Partir de la vista actual y conservar el contrato ML y los comportamientos certificados. [Simulador](../../Views/Mezclas/Simulador.cshtml)
6. **LLM-H01–H03 · Recomendaciones inteligentes.** Definir el alcance y validar con datos de ensayo antes de integrar un proveedor o realizar llamadas con posible costo.
7. **H01-C2/C3 · Mejoras generales y regresión.** Retomar las cinco mejoras de UX pendientes y certificar los diez casos previstos sobre la base QA aislada. [Continuidad H01-C](HANDOFF.md#continuidad-local-h01-c)

La autorización de AUTH-H01-C quedó ejecutada. El retiro de recursos, los cambios de esquema y las operaciones con posible costo requieren autorización expresa.

Las certificaciones previas de H01 sobre `EcomixIA_QA_H01B2`, la regresión ML con mocks de H01-C0/C0-S, el cierre H01-C1 y las 80/80 pruebas archivadas de H05-R siguen disponibles para reutilización. [Traspaso histórico](HANDOFF.md) · [Resultado H05-R](../../tests/Test_Results_H05_Summary.json)

[README](../../README.md) · [SAD H05](../../docs/revisiones/SAD_v1.2_Revision_H05.md)
