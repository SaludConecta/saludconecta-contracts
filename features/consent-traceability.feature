# language: es
# Servicio: consent-service · Épicas EP002 y EP007
Característica: Consentimiento, acceso de emergencia y trazabilidad
  Para que el paciente controle quién ve su información
  y quede evidencia verificable de cada autorización y de cada acceso

  Antecedentes:
    Dado la paciente "Rosa Huamán" con cuenta activa
    Y el profesional "Luis Mendoza" activo en el "C.S. Santa Rosa"

  @US007
  Escenario: Solicitud de acceso con justificación
    Cuando Luis solicita acceso a Rosa para CONSULTATION, con alcance ALLERGIES, CONDITIONS, MEDICATIONS y OBSERVATIONS por 72 horas, con una justificación clínica
    Entonces la solicitud queda PENDING
    Y Rosa recibe una notificación de solicitud pendiente

  @US007
  Escenario: Solicitud sin justificación
    Cuando Luis solicita acceso a Rosa sin justificación clínica
    Entonces la solicitud se rechaza indicando que la justificación es obligatoria

  @US008
  Escenario: La paciente otorga el consentimiento
    Dado una solicitud PENDING de Luis
    Cuando Rosa revisa quién la solicita, para qué, qué datos y por cuánto tiempo, y autoriza
    Entonces se crea un consentimiento ACTIVE con ese alcance y esa vigencia
    Y se registra el evento de otorgamiento en el historial y en la cadena de evidencia
    Y Luis recibe una notificación de consentimiento otorgado

  @US008
  Escenario: La paciente deniega la solicitud
    Dado una solicitud PENDING de Luis
    Cuando Rosa la deniega
    Entonces la solicitud queda DENIED
    Y Luis no puede consultar la información clínica de Rosa

  @US009
  Escenario: Listado de consentimientos por estado
    Dado que Rosa tiene un consentimiento vigente, uno vencido y uno revocado
    Cuando filtra sus consentimientos por "vigentes"
    Entonces solo ve el consentimiento vigente

  @US010
  Escenario: Revocación de un consentimiento
    Dado un consentimiento ACTIVE de Rosa hacia Luis
    Cuando Rosa lo revoca
    Entonces el consentimiento queda REVOKED y su historial se conserva
    Y los accesos posteriores de Luis se deniegan

  @US010
  Escenario: Revocación repetida
    Dado un consentimiento ya REVOKED
    Cuando Rosa intenta revocarlo otra vez
    Entonces se informa que ya está revocado y no se genera un nuevo evento

  @US011
  Escenario: Historial de un consentimiento
    Dado un consentimiento otorgado y luego revocado
    Cuando Rosa consulta su historial
    Entonces ve los eventos REQUESTED, GRANTED y REVOKED en orden, con fecha y responsable

  @TS003
  Escenario: Autorización limitada al alcance
    Dado un consentimiento ACTIVE de Rosa hacia Luis con alcance ALLERGIES y MEDICATIONS
    Cuando se evalúa el acceso de Luis a la categoría OBSERVATIONS
    Entonces la decisión es DENIED con el motivo OUT_OF_SCOPE

  @TS003
  Escenario: Consentimiento vencido
    Dado un consentimiento cuya vigencia terminó
    Cuando se evalúa el acceso de Luis a una categoría incluida
    Entonces la decisión es DENIED con el motivo EXPIRED

  @TS003
  Escenario: Profesional desactivado
    Dado un consentimiento ACTIVE de Rosa hacia Luis
    Cuando la cuenta de Luis es desactivada
    Entonces cualquier evaluación de acceso de Luis es DENIED con el motivo ACCOUNT_INACTIVE

  @US035 @TS021
  Escenario: Acceso de emergencia válido
    Dado que el paciente "Jorge Quispe" no tiene consentimiento vigente con Luis
    Cuando Luis activa un acceso de emergencia con el motivo UNCONSCIOUS_PATIENT, una justificación y su contraseña correcta
    Entonces obtiene acceso durante 24 horas solo a ALLERGIES, CONDITIONS, MEDICATIONS y OBSERVATIONS
    Y el paciente y los administradores del establecimiento son notificados
    Y el acceso queda pendiente de revisión

  @US035
  Escenario: Acceso de emergencia sin reautenticación válida
    Cuando Luis activa un acceso de emergencia con una contraseña incorrecta
    Entonces el acceso se rechaza y no se registra ningún acceso de emergencia

  @US035
  Escenario: El acceso de emergencia no incluye documentos
    Dado un acceso de emergencia vigente de Luis sobre Jorge
    Cuando se evalúa el acceso de Luis a DOCUMENTS
    Entonces la decisión es DENIED con el motivo OUT_OF_SCOPE

  @TS021
  Escenario: Revisión posterior por el administrador
    Dado un acceso de emergencia PENDING de revisión
    Cuando un administrador lo marca como NOT_JUSTIFIED con una observación
    Entonces el acceso queda revisado con esa decisión y esa observación

  @TS021
  Escenario: Uso excesivo del acceso de emergencia
    Dado que Luis ya activó 3 accesos de emergencia en las últimas 24 horas
    Cuando activa un cuarto
    Entonces se concede según las reglas
    Y los administradores reciben una notificación de uso excesivo

  @TS016
  Escenario: Todo acceso clínico queda registrado
    Dado un consentimiento ACTIVE de Rosa hacia Luis
    Cuando Luis abre el resumen clínico de Rosa
    Entonces se registra un acceso con Luis, su establecimiento, la categoría, la fecha y el consentimiento usado

  @TS016
  Escenario: Fallo de auditoría bloquea la consulta
    Dado que el registro de accesos no está disponible
    Cuando Luis abre el resumen clínico de Rosa
    Entonces la consulta se rechaza y no se entregan datos clínicos

  @US027 @US028
  Escenario: La paciente ve quién accedió a su información
    Dado que Luis consultó el resumen de Rosa con un consentimiento
    Cuando Rosa revisa sus accesos y abre el detalle
    Entonces ve a Luis, su establecimiento, la fecha y las condiciones del consentimiento vigentes en ese momento

  @US027
  Escenario: Acceso de emergencia visible para el paciente
    Dado que Luis usó un acceso de emergencia sobre Jorge
    Cuando Jorge revisa sus accesos
    Entonces el acceso aparece marcado como "Acceso de emergencia" con su justificación

  @US029 @TS017
  Escenario: Verificación de un evento anclado
    Dado un evento de consentimiento incluido en un anclaje diario ya publicado
    Cuando Rosa verifica su integridad
    Entonces el resultado es MATCH_ANCHORED con la fecha de anclaje

  @US029 @TS017
  Escenario: Verificación de un evento aún no anclado
    Dado un evento de consentimiento del día actual
    Cuando Rosa verifica su integridad
    Entonces el resultado es MATCH_PENDING_ANCHOR

  @US029 @TS017
  Escenario: Detección de alteración
    Dado un registro de acceso cuya información fue modificada directamente en la base de datos
    Cuando Rosa verifica su integridad
    Entonces el resultado es MISMATCH

  @TS017
  Escenario: Anclaje diario
    Dado entradas de evidencia del día anterior
    Cuando se ejecuta el proceso de anclaje
    Entonces se publica en la red blockchain un único hash raíz para ese día
    Y ningún dato personal, clínico ni hash individual se publica

  @US012
  Escenario: Notificación de revocación al profesional
    Dado un consentimiento ACTIVE de Rosa hacia Luis
    Cuando Rosa lo revoca
    Entonces Luis tiene una notificación no leída de tipo CONSENT_REVOKED
