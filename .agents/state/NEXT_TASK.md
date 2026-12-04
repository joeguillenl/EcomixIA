# Próxima tarea

**H02-A4-C2 · Cerrar la observación de ACR y emitir dictamen de retiro.** La ventana inicial termina el **5 de diciembre de 2026 a las 00:31 de Lima**. La eliminación de ACR requiere autorización específica. [Recuperación local certificada](HANDOFF.md#h02-a4-c-r--recuperación-local-certificada)

## Criterios de aceptación

- Verificar los pulls totales y exitosos en Azure Monitor para la ventana completa. Ampliarla si hay actividad, huecos de datos o ciclos de consumo más largos.
- Revalidar la estabilidad de GHCR, la vigencia del PAT, el acceso a las dos copias que comparten disco y el presupuesto acumulado frente al tope de USD 17,00.
- Emitir el dictamen con la ruta de reversión disponible. Mantener ACR y la identidad de la ACA hasta una autorización específica. [Recuperación bajo demanda](HANDOFF.md#recuperación-en-azure-bajo-demanda)
