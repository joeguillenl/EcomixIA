# Próxima tarea

**BREVO-H04 · Activación pública del correo real.** Pendiente de autorización. BREVO-H03-C certificó en Azure los flujos de cuenta con Brevo y quedó APTO CON CONDICIONES. [Dictamen H03-C](HANDOFF.md#brevo-h03-c--correo-real-desde-azure)

## Criterios de aceptación

- Antes de activar: aportar la evidencia MIME saneada, verificar el rechazo del token reutilizado y actualizar la credencial `ecomixia-demo-3-canadaeast`.
- Resolver o aceptar expresamente SEC-SIM-01 y el remitente bajo `brevosend.com`.
- Configurar Brevo de forma permanente en App Service con respaldo y huella de ajustes, y abrir registro y recuperación con monitoreo de la cuota.
- Presupuesto acumulado máximo de USD 17. Sin migraciones.

## Pendientes de continuidad

- **SEC-SIM-01 · Suspendido por prioridad del operador.** `Simulador` y `SimularAjax` admiten anónimos. Riesgo de inferencias con costo al publicar el MVP.
- **DB-SETUP-01:** `EcomixIA_Full_Setup.sql` no crea `Materials.DensidadRelativa` ni `Materials.Notas`. Revisarlo junto con EF6-MIG-01.
- **EF6-MIG-01 · Incidencia de migraciones.** `ApplicationDbContext.Database.Create()` informa cambios de modelo pendientes frente a las migraciones. Diagnosticar sin aplicar migraciones ni tocar bases existentes.
- **BREVO-H02-L1 · Limitación de la suite 09.** Usa un contexto mínimo de Identity, sin las tablas de la aplicación ni `AuditEvents`. Ampliarla al contexto completo cuando se resuelva EF6-MIG-01.
- **LLM-H01–H03:** recomendaciones inteligentes.
- **DEPLOY-H05 / H01-B3-B:** certificaciones pendientes.
- **H02-A4-C2:** retiro independiente de ACR.
- **H01-C2/C3:** mejoras generales y regresión.

Mantener el presupuesto acumulado máximo de USD 17. No repetir pruebas certificadas ni ejecutar operaciones externas sin autorización.