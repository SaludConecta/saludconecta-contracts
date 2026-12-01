# language: es
# Servicio: integration-service · Épica EP003
Característica: Integración de información clínica
  Para disponer de antecedentes de varios establecimientos
  el sistema lee FHIR de las fuentes, normaliza y protege la copia en el ODS

  Antecedentes:
    Dado las fuentes FHIR "fuente-a" (C.S. Santa Rosa) y "fuente-b" (Hospital Regional)
    Y la paciente Rosa con DNI "70000001" registrada en ambas fuentes

  @US013 @TS005
  Escenario: Actualización completa
    Dado que Luis tiene un consentimiento vigente sobre Rosa
    Cuando solicita actualizar la información de Rosa
    Entonces se consultan ambas fuentes y la cobertura es COMPLETE
    Y se publica ResourcesIntegratedEvent

  @US013 @US014
  Escenario: Una fuente no responde
    Dado que "fuente-b" no está disponible
    Cuando se actualiza la información de Rosa
    Entonces se conservan los datos de "fuente-a"
    Y la cobertura es PARTIAL e indica que "fuente-b" no respondió

  @TS005
  Escenario: Recurso no soportado
    Dado que una fuente devuelve un recurso Immunization
    Cuando se integra la información de Rosa
    Entonces ese recurso se omite sin interrumpir la integración

  @TS006
  Escenario: Identidad que no coincide
    Dado un recurso cuyo paciente tiene un DNI distinto de "70000001"
    Cuando se integra la información de Rosa
    Entonces el recurso se descarta y no se asocia a Rosa

  @TS008
  Escenario: Misma versión no se duplica
    Dado un recurso ya integrado con la versión "2"
    Cuando la fuente vuelve a entregar la versión "2"
    Entonces no se crea un registro nuevo

  @TS008
  Escenario: Nueva versión reemplaza a la vigente
    Dado un recurso integrado con la versión "2"
    Cuando la fuente entrega la versión "3"
    Entonces la versión "3" queda vigente y la "2" se conserva como histórica

  @TS022
  Escenario: Copia alterada en el ODS
    Dado un recurso integrado cuyo contenido fue modificado directamente en la base de datos
    Cuando un servicio solicita los recursos de Rosa
    Entonces ese recurso se excluye de la respuesta
    Y se publica IntegrityDiscrepancyDetectedEvent
    Y se vuelve a consultar la fuente

  @TS023
  Escenario: Documento con contrarreferencia vinculada
    Dado que "fuente-a" tiene una referencia de Rosa y "fuente-b" una contrarreferencia con relatesTo hacia esa referencia
    Cuando se integra la información de Rosa
    Entonces ambos documentos quedan integrados y vinculados
    Y se publica DocumentsLinkedEvent

  @TS023
  Escenario: Contenido de documento no disponible
    Dado un documento cuyo contenido no está en caché
    Y su fuente no responde
    Cuando se solicita el contenido
    Entonces se informa que el documento no está disponible

  Escenario: Precarga al otorgarse un consentimiento
    Cuando se recibe ConsentGrantedEvent para Rosa
    Entonces se ejecuta una integración de Rosa con el disparador CONSENT_GRANTED
