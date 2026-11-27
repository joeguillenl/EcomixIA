# Estado actual de EcoMix IA

Línea base verificada el 27 de noviembre de 2026, al iniciar H00.1. La rama `master` apuntaba a `1c751ee04bed616f89bd9c42814572c2197c415f`, con árbol limpio y 0 commits de diferencia respecto a la referencia local `origin/master`.

El [README](../../README.md) describe el producto y la operación local. El [SAD H05](../../docs/revisiones/SAD_v1.2_Revision_H05.md) documenta la arquitectura MVC y sus integraciones.

- El cliente HTTP de inferencia está en el código MVC. La implementación del modelo y la disponibilidad actual del servicio externo siguen pendientes de verificación.
- El correo tiene adaptadores simulado, SMTP y HTTP. Queda pendiente activar y validar un proveedor real.
- El [resultado archivado de H05-R](../../tests/Test_Results_H05_Summary.json) registra 80/80 pruebas en LocalDB el 20 de noviembre de 2026.
- La publicación web en Azure sigue pendiente. El [informe de preparación](../../docs/AZURE_DEPLOYMENT_READINESS.md) usa un presupuesto histórico de USD 20 al mes. La planificación futura debe evaluar el objetivo de USD 10 con una suscripción de estudiante.
