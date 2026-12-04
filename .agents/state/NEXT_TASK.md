# Próxima tarea

**SIM-H04 · Certificación final del simulador.**

Pendiente de autorización. Parte del checkpoint local de SIM-H03 en `feat/ecomix-simulador-refinement`, sobre `master` (`16f4d29`) con BREVO-H02 integrado mediante PR #14. [Traspaso SIM-H03](HANDOFF.md#sim-h03--refinamiento-visual-del-simulador)

## Criterios de aceptación

- **Escala.** Con predicciones o metas superiores a 50 MPa, el eje, el relleno y la línea de meta comparten escala y las marcas siguen legibles.
- **Redondeo SCM.** Decidir y documentar cómo conciliar la sustitución calculada en el formulario (54,5 %) con la del modelo (54,6 %).
- **Formato decimal.** Confirmar `es-ES` como formato único en la vista, el POST tradicional y el aviso técnico, y conservar 97,3 % y −0,85 MPa.
- **Apariencia.** Revisar escritorio, móvil y teclado con Bootstrap 5.3.3, Bootstrap Icons y la fuente Inter cargados como en producción.
- **Regresión.** Reutilizar los 17 PASS de SIM-H03 con mocks locales y sin inferencias reales. Conservar el contrato ML, los siete campos, los mensajes 400/422/504 y la auditoría.

## Pendientes de continuidad

- **SIM-H03 · Publicación de la rama.** Checkpoint local en `feat/ecomix-simulador-refinement`, sin push. Requiere revisión y autorización.
- **DB-SETUP-01:** `EcomixIA_Full_Setup.sql` no crea `Materials.DensidadRelativa` ni `Materials.Notas`. Revisarlo junto con EF6-MIG-01.
- **BREVO-H03/H04:** publicación controlada y activación pública. Requieren autenticar el dominio remitente, confirmar `From`, revisar las IP autorizadas de la API de Brevo y autorización propia.
- **EF6-MIG-01 · Incidencia de migraciones.** `ApplicationDbContext.Database.Create()` informa cambios de modelo pendientes frente a las migraciones. Diagnosticar sin aplicar migraciones ni tocar bases existentes.
- **BREVO-H02-L1 · Limitación de la suite 09.** Usa un contexto mínimo de Identity, sin las tablas de la aplicación ni `AuditEvents`. Ampliarla al contexto completo cuando se resuelva EF6-MIG-01.
- **LLM-H01–H03:** recomendaciones inteligentes.
- **DEPLOY-H05 / H01-B3-B:** certificaciones pendientes.
- **H02-A4-C2:** retiro independiente de ACR.
- **H01-C2/C3:** mejoras generales y regresión.

Mantener el presupuesto acumulado máximo de USD 17. No repetir pruebas certificadas ni ejecutar operaciones externas sin autorización.