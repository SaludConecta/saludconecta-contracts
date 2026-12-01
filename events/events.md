# Contratos de eventos: SaludConecta MVP

- **Broker:** RabbitMQ, con el exchange `saludconecta.events` (tipo `topic`, durable).
- **Routing key:** el nombre del evento en kebab-case sin el sufijo `Event`. Ejemplo: `ConsentGrantedEvent` → `consent-granted`.
- **Colas:** una por consumidor y evento, con el formato `<servicio>.<routing-key>` (ejemplo: `integration-service.consent-granted`). Son durables y tienen una cola de errores `<cola>.dlq`.
- **Publicación:** solo desde la Outbox, en la misma transacción que el cambio de estado.
- **Consumo:** idempotente; se registra el `eventId` en `inbox_messages`. Se reintenta 3 veces con backoff y luego el mensaje pasa a la DLQ.
- **Reglas del payload:** solo identificadores y metadatos. **Nunca datos clínicos**, nombres ni documentos.

## Sobre (envelope) común

```json
{
  "eventId": "8f0c2a6e-6c1f-4b1e-9d1a-1d2f3e4a5b6c",
  "eventType": "ConsentGrantedEvent",
  "version": 1,
  "occurredAt": "2026-12-01T15:00:00Z",
  "correlationId": "a1b2c3d4-0000-0000-0000-000000000000",
  "producer": "consent-service",
  "payload": { }
}
```

Para cambiar un payload se incrementa `version`. Los consumidores ignoran los campos que no conocen.

## Catálogo

| Evento | Productor | Consumidores |
|---|---|---|
| `PatientRegisteredEvent` | iam | (ninguno en el MVP) |
| `ProfessionalRegisteredEvent` | iam | (ninguno en el MVP) |
| `ProfessionalDeactivatedEvent` | iam | consent |
| `AccessRequestedEvent` | consent | consent (notificaciones) |
| `ConsentGrantedEvent` | consent | consent (notificaciones), integration |
| `ConsentDeniedEvent` | consent | consent (notificaciones) |
| `ConsentRevokedEvent` | consent | consent (notificaciones) |
| `ConsentExpiredEvent` | consent | (ninguno en el MVP) |
| `EmergencyAccessGrantedEvent` | consent | consent (notificaciones), integration |
| `AccessRecordedEvent` | consent | (ninguno en el MVP) |
| `ResourcesIntegratedEvent` | integration | consultation |
| `SourceUnavailableEvent` | integration | consultation |
| `IntegrityDiscrepancyDetectedEvent` | integration | consultation |
| `DocumentsLinkedEvent` | integration | consultation |
| `ClinicalSummaryUpdatedEvent` | consultation | alerts |
| `AlertGeneratedEvent` | alerts | consent (notificaciones, solo `HIGH`) |
| `AlertReviewedEvent` | alerts | (ninguno en el MVP) |

## Payloads

### IAM
```jsonc
// PatientRegisteredEvent
{ "accountId": "uuid", "patientId": "uuid" }
// ProfessionalRegisteredEvent
{ "accountId": "uuid", "establishmentId": "uuid" }
// ProfessionalDeactivatedEvent
{ "accountId": "uuid", "establishmentId": "uuid", "deactivatedAt": "date-time" }
```

### Consent & Traceability
```jsonc
// AccessRequestedEvent
{ "requestId": "uuid", "patientId": "uuid", "professionalId": "uuid", "establishmentId": "uuid", "purpose": "CONSULTATION|REFERRAL" }
// ConsentGrantedEvent
{ "consentId": "uuid", "requestId": "uuid", "patientId": "uuid", "professionalId": "uuid",
  "scope": ["ALLERGIES","CONDITIONS","MEDICATIONS","OBSERVATIONS","ENCOUNTERS","DOCUMENTS"], "validUntil": "date-time" }
// ConsentDeniedEvent
{ "requestId": "uuid", "patientId": "uuid", "professionalId": "uuid" }
// ConsentRevokedEvent
{ "consentId": "uuid", "patientId": "uuid", "professionalId": "uuid", "revokedAt": "date-time" }
// ConsentExpiredEvent
{ "consentId": "uuid", "patientId": "uuid", "professionalId": "uuid" }
// EmergencyAccessGrantedEvent
{ "emergencyAccessId": "uuid", "patientId": "uuid", "professionalId": "uuid", "establishmentId": "uuid",
  "endsAt": "date-time", "scope": ["ALLERGIES","CONDITIONS","MEDICATIONS","OBSERVATIONS"] }
// AccessRecordedEvent
{ "recordId": "uuid", "patientId": "uuid", "actorId": "uuid", "category": "ALLERGIES|…", "legalBasis": "CONSENT|EMERGENCY|OWNER" }
```

### Clinical Integration
```jsonc
// ResourcesIntegratedEvent
{ "patientId": "uuid", "runId": "uuid", "coverage": "COMPLETE|PARTIAL|NONE",
  "changes": [ { "resourceId": "uuid", "resourceType": "Observation", "change": "CREATED|UPDATED" } ] }
// SourceUnavailableEvent
{ "patientId": "uuid", "runId": "uuid", "sourceId": "fuente-b", "detectedAt": "date-time" }
// IntegrityDiscrepancyDetectedEvent
{ "patientId": "uuid", "resourceId": "uuid", "resourceType": "Condition", "detectedAt": "date-time" }
// DocumentsLinkedEvent
{ "patientId": "uuid", "referenceDocumentId": "uuid", "counterReferenceDocumentId": "uuid" }
```

### Clinical Consultation & Continuity
```jsonc
// ClinicalSummaryUpdatedEvent
{ "patientId": "uuid", "resourceIds": ["uuid"], "resourceTypes": ["AllergyIntolerance","MedicationStatement"] }
```

### Alerts & Inconsistencies
```jsonc
// AlertGeneratedEvent
{ "alertId": "uuid", "patientId": "uuid", "ruleId": "R1", "ruleVersion": 1, "priority": "HIGH|MEDIUM|LOW" }
// AlertReviewedEvent
{ "alertId": "uuid", "reviewId": "uuid", "decision": "CONFIRMED|DISMISSED|NEEDS_FOLLOW_UP" }
```
