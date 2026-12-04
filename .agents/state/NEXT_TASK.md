# Próxima tarea

**SIM-H03 · Refinamiento visual del simulador.**

Pendiente de autorización sobre `master` (`c4ed00d`), donde SIM-H02 quedó integrado mediante PR #13. BREVO-H02 queda como checkpoint local independiente en `feat/ecomix-brevo-email`. [Diseño SIM-H01](HANDOFF.md#sim-h01--diseño-del-simulador) · [Validación SIM-H02](HANDOFF.md#sim-h02--implementación-visual-validada-en-local)

## Criterios de aceptación

- Partir de una rama nueva desde `master` y limitar el cambio a [Simulador.cshtml](../../Views/Mezclas/Simulador.cshtml) salvo justificación.
- Reutilizar los 13 casos aprobados de SIM-H02 como regresión, con mocks locales y sin inferencias reales en Azure.
- Conservar el contrato ML, los siete campos, los mensajes saneados 400/422/504 y la referencia de auditoría.
- Verificar escritorio, móvil y teclado, y registrar capturas fuera de Git.

## Pendientes de continuidad

- **SIM-H04:** certificación final del simulador.
- **BREVO-H02 · Publicación de la rama.** Checkpoint local en `feat/ecomix-brevo-email`, sin push. Requiere revisión y autorización.
- **BREVO-H03/H04:** publicación controlada y activación pública. Requieren autenticar el dominio remitente, confirmar `From`, revisar las IP autorizadas de la API de Brevo y autorización propia.
- **EF6-MIG-01 · Incidencia de migraciones.** `ApplicationDbContext.Database.Create()` informa cambios de modelo pendientes frente a las migraciones. Diagnosticar sin aplicar migraciones ni tocar bases existentes.
- **BREVO-H02-L1 · Limitación de la suite 09.** Usa un contexto mínimo de Identity, sin las tablas de la aplicación ni `AuditEvents`. Ampliarla al contexto completo cuando se resuelva EF6-MIG-01.
- **LLM-H01–H03:** recomendaciones inteligentes.
- **DEPLOY-H05 / H01-B3-B:** certificaciones pendientes.
- **H02-A4-C2:** retiro independiente de ACR.
- **H01-C2/C3:** mejoras generales y regresión.

Mantener el presupuesto acumulado máximo de USD 17. No repetir pruebas certificadas ni ejecutar operaciones externas sin autorización.