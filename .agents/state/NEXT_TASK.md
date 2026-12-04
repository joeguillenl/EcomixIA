# Próxima tarea

**Pendiente de autorización · H02-A4-C — Verificar condiciones para el retiro seguro de ACR.** El corte GHCR en la ACA original quedó certificado. ACR conserva la ruta de reversión. [Evidencia y procedimiento](HANDOFF.md)

## Criterios de aceptación

- Verificar estabilidad de GHCR por ARM y logs en la ventana acordada. Confirmar digest, 100 % de tráfico, vigencia del PAT y procedimiento de renovación.
- Inventariar consumidores, automatizaciones y referencias a ACR. Incluir `docker/azure-container-app-spec.yaml` del repositorio ML y resolver las dependencias antes de un retiro.
- Verificar la custodia de los manifiestos y la recuperación alternativa por digest desde el OCI privado antes de prescindir de ACR.
- Revalidar el techo de USD 17,00, impuestos, cargos pendientes y reserva de reversión. Mantener ACR hasta cumplir los controles y obtener autorización específica de eliminación.
