# Próxima tarea

**BREVO-H02 · Integración local del correo transaccional.**

Pendiente de autorización sobre `master` actualizado (`0491222`). BREVO-H01 certificado con dos correos entregados sin dominio propio.

## Criterios de aceptación

- Reutilizar la arquitectura de correo existente e incorporar Brevo sin eliminar Resend.
- Preservar Identity, roles, confirmación, recuperación y seguridad de tokens.
- Validar mediante mocks y una base aislada.
- Mantener desactivados los flujos públicos en Azure hasta certificar su funcionamiento y aprobar el remitente visible.

## Pendientes de continuidad

- **SIM-H03:** refinamiento visual del simulador, reutilizando los 13 casos aprobados de SIM-H02.
- **SIM-H04:** certificación final del simulador.
- **BREVO-H03/H04:** publicación controlada y activación pública.
- **LLM-H01–H03:** recomendaciones inteligentes.
- **DEPLOY-H05 / H01-B3-B:** certificaciones pendientes.
- **H02-A4-C2:** retiro independiente de ACR.
- **H01-C2/C3:** mejoras generales y regresión.

Mantener el presupuesto acumulado máximo de USD 17. No repetir pruebas certificadas ni ejecutar operaciones externas sin autorización.