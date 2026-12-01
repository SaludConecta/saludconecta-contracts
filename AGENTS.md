# AGENTS.md: saludconecta-contracts

Repositorio de contratos compartidos del MVP de SaludConecta (ver `README.md`).

## Reglas para el agente
- Este repo es la **fuente de verdad**. Cualquier cambio aquí afecta a varios repos: antes de editar, enumera qué servicios y apps se ven afectados.
- OpenAPI 3.1 en YAML. Se reutilizan los esquemas comunes (`ProblemDetails`, `Provenance`, `Coverage`, `InformationStatus`, `ClinicalCategory`). Rutas en inglés y en plural; prefijo `/api/v1` (públicas) o `/internal/v1` (entre servicios).
- Eventos: sobre común + payload con **solo identificadores**. Para un cambio incompatible se crea una nueva `version`.
- Gherkin en español (`# language: es`): una conducta por escenario, sin detalles de UI ni códigos HTTP, etiquetado con el ID de la historia (`@US008`).
- Los datos semilla son **siempre ficticios**. Si se cambia `seed/fhir/generate_bundles.py`, se regeneran los `.bundle.json`.
- Validar YAML y JSON después de cada cambio:
  ```bash
  python3 -c "import yaml,glob;[yaml.safe_load(open(f)) for f in glob.glob('openapi/*.yaml')]"
  python3 -m json.tool seed/users.json > /dev/null
  docker compose -f local-env/docker-compose.yml config -q
  ```
