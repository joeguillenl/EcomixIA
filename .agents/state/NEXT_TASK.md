# Próxima tarea

**SEC-SIM-01 · Acceso anónimo al simulador.**

Pendiente de autorización. SIM-H03 y SIM-H04 están certificados en checkpoints locales de `feat/ecomix-simulador-refinement`. `MezclasController.Simulador` y `SimularAjax` admiten visitantes anónimos, pese a que el README declara una redirección a Login. [Traspaso SIM-H04](HANDOFF.md#sim-h04--certificación-final-del-simulador)

## Criterios de aceptación

- Confirmar con el operador la política de acceso esperada para el simulador.
- Si corresponde, exigir los roles `Registrado` o `Administrador` en el GET, el POST tradicional y `SimularAjax`, sin cambiar el contrato ML.
- Verificar con mocks la redirección anónima a Login, el `401` o la redirección en AJAX, y el acceso de los roles autorizados, reutilizando las certificaciones de SIM-H03 y SIM-H04.

## Pendientes de continuidad

- **SIM-H03/H04 · Publicación de la rama.** Los checkpoints locales están en `feat/ecomix-simulador-refinement`, sin push. Requiere revisión y autorización.
- **DB-SETUP-01:** `EcomixIA_Full_Setup.sql` no crea `Materials.DensidadRelativa` ni `Materials.Notas`. Revisarlo junto con EF6-MIG-01.
- **BREVO-H03/H04:** publicación controlada y activación pública. Requieren autenticar el dominio remitente, confirmar `From`, revisar las IP autorizadas de la API de Brevo y autorización propia.
- **EF6-MIG-01 · Incidencia de migraciones.** `ApplicationDbContext.Database.Create()` informa cambios de modelo pendientes frente a las migraciones. Diagnosticar sin aplicar migraciones ni tocar bases existentes.
- **BREVO-H02-L1 · Limitación de la suite 09.** Usa un contexto mínimo de Identity, sin las tablas de la aplicación ni `AuditEvents`. Ampliarla al contexto completo cuando se resuelva EF6-MIG-01.
- **LLM-H01–H03:** recomendaciones inteligentes.
- **DEPLOY-H05 / H01-B3-B:** certificaciones pendientes.
- **H02-A4-C2:** retiro independiente de ACR.
- **H01-C2/C3:** mejoras generales y regresión.

Mantener el presupuesto acumulado máximo de USD 17. No repetir pruebas certificadas ni ejecutar operaciones externas sin autorización.