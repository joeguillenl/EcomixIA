# Próxima tarea

**BREVO-H03-B · Publicación del MVP con correo simulado.** Pendiente de autorización. Requiere antes fusionar el PR de BREVO-H03-A2. [Dictamen A2](HANDOFF.md#brevo-h03-a2--correo-real-en-texto-plano) · [Procedimiento](HANDOFF.md#brevo-h03--diagnóstico-de-correo-real-y-publicación-del-mvp)

## Criterios de aceptación

- Compilar Release desde `master` con BREVO-H03-A2 integrado y revisar el paquete sin secretos.
- Descargar el `wwwroot` activo como ZIP de reversión con ACL restringida y SHA-256.
- Publicar por Kudu con Entra y verificar DLL, HTTPS, login, roles, rutas públicas cerradas y correo `Simulated`, como en EMAIL-H02-C.
- En H03-C, con autorización propia, configurar Brevo en App Service, abrir los flags solo durante la ventana y certificar registro, reenvío a una cuenta sin confirmar, confirmación y recuperación.
- **Pendientes de H03-C heredados de A2:** inspeccionar el MIME recibido en Gmail (`Mostrar original`) y certificar un reenvío real a una cuenta sin confirmar.
- Presupuesto acumulado máximo de USD 17. Sin migraciones.

## Pendientes de continuidad

- **SEC-SIM-01 · Suspendido por prioridad del operador.** `Simulador` y `SimularAjax` admiten anónimos. Riesgo de inferencias con costo al publicar el MVP.
- **DB-SETUP-01:** `EcomixIA_Full_Setup.sql` no crea `Materials.DensidadRelativa` ni `Materials.Notas`. Revisarlo junto con EF6-MIG-01.
- **BREVO-H03-A2 · PR hacia `master`.** Rama `feat/ecomix-brevo-plaintext` publicada. Requiere revisión y fusión antes de H03-B.
- **BREVO-H04:** activación pública tras certificar BREVO-H03-C.
- **EF6-MIG-01 · Incidencia de migraciones.** `ApplicationDbContext.Database.Create()` informa cambios de modelo pendientes frente a las migraciones. Diagnosticar sin aplicar migraciones ni tocar bases existentes.
- **BREVO-H02-L1 · Limitación de la suite 09.** Usa un contexto mínimo de Identity, sin las tablas de la aplicación ni `AuditEvents`. Ampliarla al contexto completo cuando se resuelva EF6-MIG-01.
- **LLM-H01–H03:** recomendaciones inteligentes.
- **DEPLOY-H05 / H01-B3-B:** certificaciones pendientes.
- **H02-A4-C2:** retiro independiente de ACR.
- **H01-C2/C3:** mejoras generales y regresión.

Mantener el presupuesto acumulado máximo de USD 17. No repetir pruebas certificadas ni ejecutar operaciones externas sin autorización.