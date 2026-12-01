# Representación normalizada de recursos (Clinical Integration → consumidores)

Clinical Integration traduce cada recurso FHIR R4 a un JSON propio y estable. Este JSON va en el campo `content` de `IntegratedResource`. Los consumidores (Consultation y Alerts) **no leen FHIR crudo**.

Reglas generales:
- Los códigos se conservan tal como llegan (`code` + `system`). En el MVP no hay mapeo de terminologías.
- Si un campo no viene en la fuente, se deja en `null`. **Nunca se inventa un valor por defecto.**
- La procedencia (`provenance`) se arma con los datos del recurso (`recorder`, `asserter`, `performer`, `author`, `meta.lastUpdated`) y con el establecimiento configurado para cada fuente.

| FHIR | Campos normalizados (`content`) | Origen FHIR |
|---|---|---|
| `AllergyIntolerance` | `substance`, `code` (sustancia, `urn:saludconecta:substance`), `system`, `criticality`, `reaction`, `clinicalStatus`, `recordedAt` | `code.text \| code.coding[0].display`, `code.coding[0].code/system`, `criticality`, `reaction[0].manifestation[0].text`, `clinicalStatus.coding[0].code`, `recordedDate` |
| `Condition` | `description`, `code`, `system`, `clinicalStatus`, `onsetDate`, `recordedAt` | `code.text \| coding[0].display`, `code.coding[0]`, `clinicalStatus`, `onsetDateTime`, `recordedDate` |
| `MedicationStatement` | `name`, `code`, `system`, `dosage`, `status`, `effectiveFrom`, `ingredientCodes[]` | `medicationCodeableConcept`, `dosage[0].text`, `status`, `effectivePeriod.start \| effectiveDateTime`; `ingredientCodes` = las codings con `system = urn:saludconecta:substance` (para la regla R1) |
| `Observation` | `code`, `system`, `display`, `value`, `valueText`, `unit`, `referenceLow`, `referenceHigh`, `interpretation`, `effectiveAt` | `code.coding[0]` (LOINC), `valueQuantity.value/unit`, `valueString`, `referenceRange[0].low/high`, `interpretation[0].coding[0].code` (`N`, `L`, `H`, `LL`/`HH` → `CRITICAL`), `effectiveDateTime` |
| `Encounter` | `date`, `type`, `reason`, `practitioner`, `establishmentId` | `period.start`, `class.code` (`AMB` → OUTPATIENT, `EMER` → EMERGENCY, `IMP` → INPATIENT), `reasonCode[0].text`, `participant[0].individual.display`, `serviceProvider` |
| `DocumentReference` | `documentKey` (= `masterIdentifier.value`, id global del documento), `docType`, `title`, `date`, `contentType`, `attachmentUrl`, `relatesToFhirId`, `originEstablishmentId`, `destinationEstablishmentId`, `reason` | `type.coding[0].code` (ver la tabla siguiente), `description`, `date`, `content[0].attachment.contentType/url \| data`, `relatesTo[0].target.identifier.value` (se cruza con `masterIdentifier` de documentos de **cualquier** fuente), `custodian`, `context.related` o extensión, `description` |

Tipos de documento (`DocumentReference.type`):

| Codificación | `docType` |
|---|---|
| LOINC `18842-5` (Discharge summary) | `DISCHARGE_SUMMARY` |
| LOINC `57133-1` (Referral note) | `REFERRAL` |
| Sistema local `urn:saludconecta:doc-type`, código `counter-referral` | `COUNTER_REFERRAL` |

Para la contrarreferencia se usa un código local porque no hay un código estándar evidente; se acepta además un `REFERRAL` que tenga `relatesTo` hacia otra referencia.

Códigos LOINC de los exámenes usados en las tendencias del MVP: `2345-7` glucosa (mg/dL), `718-7` hemoglobina (g/dL), `4548-4` HbA1c (%), `2160-0` creatinina (mg/dL), `8480-6` presión sistólica (mm[Hg]).

Identidad del paciente: `Patient.identifier` con `system = "urn:pe:dni"` (DNI) o `"urn:pe:ce"` (carné de extranjería). El cruce con IAM se hace por tipo y número.

## Datos semilla (seed/fhir)

| Paciente | DNI | Cuenta | Fuentes | Para demostrar |
|---|---|---|---|---|
| Rosa Huamán | 70000001 | Sí | A y B | Flujo completo: consentimiento, resumen de dos fuentes, tendencia de glucosa (4 puntos), referencia → contrarreferencia, epicrisis, alertas R1 (penicilina vs. amoxicilina), R2 (DM2 duplicada), R3 (metformina duplicada) y R4 (glucosa 420 mg/dL) |
| Pedro Ramos | 70000002 | Sí | A | Caso sin alertas y cobertura de una sola fuente |
| Jorge Quispe | 70000003 | **No** | B | Acceso de emergencia (paciente sin cuenta) |

Para demostrar la cobertura parcial, se detiene el contenedor `hapi-b` y se actualiza el resumen de Rosa.
