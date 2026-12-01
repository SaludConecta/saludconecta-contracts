# saludconecta-contracts

**Fuente única** de los contratos y del material compartido del MVP de SaludConecta. Ningún otro repo copia estos archivos: todos los leen desde aquí.

## Estructura del workspace
Clonar todos los repos lado a lado:
```
saludconecta/
  saludconecta-contracts/            ← este repo
  saludconecta-api-gateway/
  saludconecta-iam-service/
  saludconecta-consent-service/
  saludconecta-integration-service/
  saludconecta-consultation-service/
  saludconecta-alerts-service/
  saludconecta-anchoring-contract/
  saludconecta-web-app/
  saludconecta-mobile-app/
```
Desde cualquier repo, los contratos están en `../saludconecta-contracts/`.

## Contenido
| Ruta | Qué es | Quién lo usa |
|---|---|---|
| `openapi/<servicio>.yaml` | Contrato REST de cada servicio (OpenAPI 3.1) | El servicio dueño lo implementa; los demás servicios y los frontends lo consumen |
| `events/events.md` | Sobre común, catálogo y payloads de los eventos de RabbitMQ | Productores y consumidores |
| `features/*.feature` | Criterios de aceptación (Gherkin) por bounded context | Implementación y tests |
| `docs/normalized-resources.md` | Mapeo FHIR → modelo normalizado, y descripción de los datos semilla | Integration, Consultation, Alerts |
| `docs/ui/design-tokens.md` | Colores, tipografía, espaciado, estados (chips) y textos clave | Web y móvil |
| `docs/ui/web-screens.md`, `docs/ui/mobile-screens.md` | Inventario de pantallas: contenido, acciones, endpoints y estados | Web y móvil |
| `docs/plan-implementacion-mvp.md` | Orden de implementación sugerido | Todo el equipo |
| `seed/users.json` | Establecimientos, usuarios demo y clientes de servicio | IAM (seed) y demo |
| `seed/fhir/` | Pacientes ficticios para las dos fuentes FHIR y su script de carga | Entorno local |
| `local-env/` | Docker Compose del entorno completo y la convención de configuración | Todos |

## Regla de cambios
1. Los contratos **solo se cambian aquí**, mediante un PR revisado por al menos un integrante del equipo.
2. Si un cambio rompe a un consumidor (por ejemplo, se renombra o elimina un campo), se avisa en el PR qué repos deben ajustarse.
3. Agregar un campo opcional no rompe a nadie. Eliminar o renombrar sí.
4. Los agentes de los otros repos **no editan** este repo. Si necesitan un cambio, se detienen y lo proponen.
