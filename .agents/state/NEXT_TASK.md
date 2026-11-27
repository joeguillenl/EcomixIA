# Próxima tarea

**Pendiente de autorización · H01-B2.** Completar las pruebas funcionales autenticadas (cierre de `B-05` sobre login/logout y catálogo autenticado, mezclas privadas, simulador ML según alcance autorizado, dashboard personal y administración/RBAC) en `https://localhost:44357/`.

Usa la [matriz de trazabilidad H05](../../docs/auditoria/Matriz_Trazabilidad_H05.md) como referencia y solicita al responsable ingresar las credenciales de ensayo directamente en el navegador local sin exponerlas.

## Criterios de aceptación

- Completar inicio y cierre de sesión con cuenta autorizada y lectura autenticada de `/Materiales` y `/Materiales/Details/1`.
- Validar mezclas privadas (`/Mezclas`), dashboard (`/Dashboard`), simulador (`/Mezclas/Simulador`, sin consumo Azure no autorizado) y administración (`/Admin`).
- Registrar cada caso con ID, resultado esperado/observado y estado (`PASS`, `FAIL`, `BLOCKED`) verificando respaldo recuperable previo si se autorizan pruebas con mutación.
