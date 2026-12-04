# Estado actual de EcoMix IA

**4 de diciembre de 2026, hora de Lima.** MVC `master` en `16f4d29`, con SIM-H02 integrado mediante PR #13 y BREVO-H02 mediante PR #14. SIM-H03 está en checkpoint local en `feat/ecomix-simulador-refinement`, sin push. El Release de `d84f925` está verificado en Azure por EMAIL-H02-C. ML `main` en `e3397ea`, según la última comprobación remota. [SIM-H03](HANDOFF.md#sim-h03--refinamiento-visual-del-simulador) · [BREVO-H02](HANDOFF.md#brevo-h02--integración-local-del-correo-transaccional)

## Operación en Azure

- **MVC publicado.** EMAIL-H02-C verificó HTTPS en el App Service Windows F1, el ensamblado activo y la conservación de los ajustes de Azure SQL Free con `AutoPause`, ML y diagnósticos. [Cierre de publicación](HANDOFF.md#email-h02-c--publicación-controlada)
- **Correo y cuentas.** Correo `Simulated` y cinco rutas públicas bloqueadas. EMAIL-H02-C verificó el inicio de sesión y el control de acceso con una cuenta `Registrado` y la cuenta `Administrador`. Se conserva la evidencia de alta, aislamiento y auditoría de las dos cuentas demo de AUTH-H01-C. [Acceso pospublicación](HANDOFF.md#email-h02-c--publicación-controlada) · [Cierre AUTH-H01-C](HANDOFF.md#auth-h01-c--alta-y-certificación-en-azure)
- **BREVO-H02 · Integrado en `master` mediante PR #14.** Adaptador Brevo junto a Resend, seleccionable con `EcoMix:EmailProvider=Brevo`. 53 PASS y 0 FAIL con mocks y LocalDB desechable. El correo publicado sigue en `Simulated` y los flujos públicos en `false`. Quedan pendientes independientes EF6-MIG-01 y BREVO-H02-L1. [Dictamen BREVO-H02](HANDOFF.md#brevo-h02--integración-local-del-correo-transaccional)
- **BREVO-H01 · Piloto externo a MVC.** Dos envíos aceptados y entregados a los buzones demo. En Demo 1 el remitente visible llegó bajo `brevosend.com`. Queda pendiente validar el dominio institucional antes de publicar con esa identidad. [Dictamen BREVO-H01](HANDOFF.md#brevo-h01--piloto-transaccional-y-checkpoint-sim-h02)
- **ML y reversión.** Se conserva la certificación de GHCR por digest al 100 % y el PAT operativo vigente hasta el 2 de enero de 2027. H02-A4-C-R certificó el arranque y la inferencia local en Docker sin red desde el OCI privado. La segunda copia está en D: con ACL restringida. C: y D: comparten disco físico. ACR sigue disponible para reversión. [Ensayo y respaldo](HANDOFF.md#h02-a4-c-r--recuperación-local-certificada)
- **Presupuesto Azure acumulado máximo de USD 17,00.** Cost Management registró USD 5,184860 antes de impuestos al 4 de diciembre. La proyección conservadora permanece en USD 10,08 con las reservas y el IGV estimado. Margen proyectado de USD 6,92. [Corte presupuestal EMAIL-H02-C](HANDOFF.md#email-h02-c--publicación-controlada)

## Prioridades de continuidad

1. **AUTH-H01 · Completado.** Acceso personal del administrador y alta auditada de las dos cuentas demo certificados en Azure. Las credenciales individuales quedaron en Credential Manager para uso manual del operador. [Traspaso](HANDOFF.md#auth-h01-c--alta-y-certificación-en-azure)
2. **EMAIL-H02-C · Publicación certificada.** Release desplegado mediante Microsoft Entra y validado con correo simulado y guardas cerradas. La activación pública de Resend sigue **NO APTA** sin dominio verificado. [Dictamen](HANDOFF.md#email-h02-c--publicación-controlada)
3. **DEPLOY-H05/H01-B3-B · Evidencia consolidada.** Roles y aislamiento en Azure, CRUD en QA y dos inferencias reales históricas respaldan el inicio de SIM-H01. Los pendientes del App Service y la correlación operativa del simulador se mantienen en el traspaso. [Dictamen](HANDOFF.md#deploy-h05--cierre-documental-de-certificación-funcional)
4. **SIM-H02 · Implementación visual validada.** Meta, finalidad, prioridad y probetas incorporadas. Chrome e IIS Express verificaron D05, D06 y los estados de error con mocks locales. **APTO para SIM-H03** con 13 PASS y 0 FAIL. [Validación](HANDOFF.md#sim-h02--implementación-visual-validada-en-local) · [Próxima tarea](NEXT_TASK.md)
5. **SIM-H03 · Refinamiento visual en checkpoint local.** Distribución, probetas con eje común, formato `es-ES`, advertencias en español y foco en móvil. Pasaron 17 comprobaciones con mocks, sin fallos. SIM-H04 sigue pendiente. Los pendientes independientes son DB-SETUP-01, EF6-MIG-01 y BREVO-H02-L1. [Traspaso](HANDOFF.md#sim-h03--refinamiento-visual-del-simulador) · [Próxima tarea](NEXT_TASK.md)
6. **H02-A4-C2 · Infraestructura independiente.** H02-A4-C-R certificó la recuperación local. El retiro de ACR sigue **NO APTO** hasta evaluar Azure Monitor sobre la ventana completa, cuya primera lectura de cierre corresponde al 5 de diciembre a las 00:31 de Lima. El retiro requiere autorización propia. [Ensayo y criterios](HANDOFF.md#h02-a4-c-r--recuperación-local-certificada)
7. **LLM-H01–H03 · Recomendaciones inteligentes.** Definir el alcance y validar con datos de ensayo antes de integrar un proveedor o realizar llamadas con posible costo.
8. **H01-C2/C3 · Mejoras generales y regresión.** Retomar las cinco mejoras de UX pendientes y certificar los diez casos previstos sobre la base QA aislada. [Continuidad H01-C](HANDOFF.md#continuidad-local-h01-c)

La autorización de AUTH-H01-C quedó ejecutada. El retiro de recursos, los cambios de esquema y las operaciones con posible costo requieren autorización expresa.

Las certificaciones previas de H01 sobre `EcomixIA_QA_H01B2`, la regresión ML con mocks de H01-C0/C0-S, el cierre H01-C1 y las 80/80 pruebas archivadas de H05-R siguen disponibles para reutilización. [Traspaso histórico](HANDOFF.md) · [Resultado H05-R](../../tests/Test_Results_H05_Summary.json)

[README](../../README.md) · [SAD H05](../../docs/revisiones/SAD_v1.2_Revision_H05.md)
