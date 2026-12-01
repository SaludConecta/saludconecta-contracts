# Entorno local

## Requisitos
- Docker Desktop con **8 GB de RAM** asignados (los dos HAPI FHIR consumen unos 1.5 GB).
- Todos los repos clonados en la misma carpeta (ver `../README.md`).

## Levantar
```bash
cd saludconecta-contracts/local-env
docker compose up -d                       # postgres, rabbitmq, hapi-a, hapi-b, minio
../seed/fhir/load.sh                       # carga los pacientes ficticios (esperar ~1 min a que HAPI arranque)
docker compose --profile blockchain up -d  # nodo Hardhat + despliegue del contrato (requiere el repo del contrato)
```
Para desarrollar un servicio, lo normal es levantar solo la infraestructura y correr ese servicio con `dotnet run`, apuntando a `localhost`. Para la demo completa:
```bash
docker compose --profile apps --profile blockchain up -d --build
```

## Puertos
| Componente | URL local |
|---|---|
| API Gateway | http://localhost:8080 |
| IAM / Consent / Integration / Consultation / Alerts | :5101 / :5102 / :5103 / :5104 / :5105 |
| PostgreSQL | localhost:5432 (`<servicio>_db` / `<servicio>_user` / `<servicio>_local`) |
| RabbitMQ (consola) | http://localhost:15672 (saludconecta / saludconecta_local) |
| FHIR fuente A / B | http://localhost:8091/fhir · http://localhost:8092/fhir |
| MinIO (consola) | http://localhost:9001 |
| Hardhat RPC | http://localhost:8545 |
| Web app | http://localhost:4200 |

## Usuarios de la demo (`seed/users.json`, contraseña `Demo1234!`)
| Rol | Correo |
|---|---|
| ADMIN | admin@demo.saludconecta.pe |
| PROFESSIONAL | luis.mendoza@demo.saludconecta.pe (C.S. Santa Rosa), ana.salas@demo.saludconecta.pe (Hospital Regional) |
| PATIENT | rosa@demo.saludconecta.pe (caso completo), pedro@demo.saludconecta.pe (sin alertas) |
| Sin cuenta | Jorge Quispe, DNI 70000003 (acceso de emergencia) |

## Convención de configuración (.NET)
Todos los servicios leen la misma estructura (variables de entorno con `__`):

| Clave | Uso |
|---|---|
| `ConnectionStrings__Default` | Base de datos propia |
| `RabbitMq__Host/Username/Password` | Broker |
| `Auth__Issuer/Audience/JwksUrl` | Validación de JWT |
| `Services__Iam/Consent/Integration/Consultation/Alerts` | URLs internas de los otros servicios |
| `ServiceClient__ClientId/ClientSecret` | Credenciales para obtener el token de servicio en IAM |
| `Seed__Enabled/Path` | Solo IAM: carga de `seed/users.json` |
| `Fhir__Sources__N__Id/Name/BaseUrl/EstablishmentId` | Solo Integration |
| `Storage__Endpoint/AccessKey/SecretKey/Bucket` | Solo Integration (MinIO / S3) |
| `Anchoring__RpcUrl/DeploymentFile/PrivateKey`, `Evidence__SigningKeyPath`, `Firebase__CredentialsPath` | Solo Consent |
| `Assistant__Provider/MonthlyBudgetUsd` | Solo Consultation |

Cada repo de servicio debe incluir un `Dockerfile` (multi-stage, puerto 8080) para el perfil `apps`.

## Demostrar cobertura parcial
```bash
docker compose stop hapi-b    # luego "Actualizar resumen" de Rosa → cobertura PARTIAL
docker compose start hapi-b
```
