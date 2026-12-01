# language: es
# Servicio: consultation-service · Épicas EP004, EP006 y EP008
Característica: Consulta clínica, continuidad y asistente
  Para atender con antecedentes verificables
  el profesional y el paciente consultan información autorizada con su procedencia

  @US015
  Escenario: Búsqueda de paciente existente
    Dado la paciente Rosa con DNI "70000001"
    Cuando Luis busca por DNI "70000001"
    Entonces ve el nombre, el documento enmascarado "****0001", la edad y el estado de su autorización
    Y no ve ningún dato clínico

  @US015
  Escenario: Búsqueda sin resultados
    Cuando Luis busca por DNI "79999999"
    Entonces se informa que no se encontró un paciente con ese documento

  @US015
  Escenario: Paciente sin cuenta
    Dado el paciente Jorge con DNI "70000003" presente en las fuentes, pero sin cuenta en SaludConecta
    Cuando Luis lo busca
    Entonces se indica que el paciente no tiene cuenta y que solo se puede usar el acceso de emergencia

  @US016
  Escenario: Resumen con las categorías autorizadas
    Dado un consentimiento de Rosa hacia Luis con alcance ALLERGIES y MEDICATIONS
    Cuando Luis abre el resumen de Rosa
    Entonces ve alergias y medicamentos con su procedencia
    Y diagnósticos y resultados aparecen como "No autorizado"

  @US016
  Escenario: Categoría sin datos
    Dado que las fuentes no tienen alergias registradas para Rosa
    Cuando Luis abre el resumen
    Entonces la categoría alergias aparece como "Información no disponible" y nunca como "Sin alergias"

  @US016
  Escenario: Resumen con cobertura parcial
    Dado que en la última integración "fuente-b" no respondió
    Cuando Luis abre el resumen
    Entonces el resumen indica cobertura PARTIAL y qué fuente no respondió

  @US016
  Escenario: Sin consentimiento
    Dado que Luis no tiene consentimiento ni acceso de emergencia sobre Rosa
    Cuando intenta abrir el resumen
    Entonces se deniega el acceso sin entregar datos clínicos

  @US017
  Escenario: Historial cronológico del paciente
    Dado que Rosa tuvo atenciones en dos establecimientos
    Cuando consulta su historial
    Entonces ve las atenciones ordenadas de la más reciente a la más antigua, con el establecimiento

  @US017
  Escenario: El paciente solo ve su propia información
    Cuando Rosa intenta consultar el historial de otro paciente
    Entonces se deniega el acceso

  @US018
  Escenario: Procedencia de un dato
    Cuando Luis consulta la procedencia de un diagnóstico de Rosa
    Entonces ve el establecimiento, la fecha, el autor y el estado de validación, o "No disponible" en los campos faltantes

  @RF-11
  Escenario: Serie de un examen para el gráfico de tendencia
    Dado que Rosa tiene 4 resultados de glucosa en mg/dL
    Cuando Luis solicita la serie del código "2345-7"
    Entonces recibe 4 puntos con fecha, valor, unidad, rango de referencia y procedencia

  @US036
  Escenario: Visualización de una epicrisis
    Dado un consentimiento de Rosa hacia Luis que incluye DOCUMENTS
    Cuando Luis abre la epicrisis de Rosa
    Entonces ve el PDF con su tipo, fecha, autor y establecimiento
    Y se registra el acceso

  @TS015
  Escenario: Documento fuera del alcance
    Dado un consentimiento sin DOCUMENTS
    Cuando Luis intenta abrir un documento de Rosa
    Entonces se deniega el acceso al documento

  @US024 @US025
  Escenario: Referencia con contrarreferencia
    Dado que Rosa tiene una referencia del C.S. Santa Rosa al Hospital Regional con contrarreferencia vinculada
    Cuando Luis consulta la referencia
    Entonces ve el origen, el destino, el motivo y que tiene contrarreferencia
    Y puede abrir la contrarreferencia

  @US025
  Escenario: Referencia sin contrarreferencia
    Dado una referencia sin vínculo explícito con una contrarreferencia
    Cuando Luis solicita la contrarreferencia
    Entonces se informa que no hay una contrarreferencia disponible, sin afirmar que la atención no ocurrió

  @US030
  Escenario: Localizar un dato con el asistente
    Dado que Rosa tiene resultados de glucosa
    Cuando Rosa pregunta "¿Cuándo fue mi último examen de glucosa?"
    Entonces la respuesta indica la fecha y el valor, citando la fuente

  @US030
  Escenario: Sin datos suficientes
    Cuando Rosa pregunta por un examen que no existe en su información
    Entonces el asistente responde que no encontró ese dato, sin inventar

  @US031
  Escenario: Explicación de un término
    Cuando Rosa pregunta "¿Qué significa epicrisis?"
    Entonces recibe la explicación del glosario validado

  @US032
  Escenario: Pregunta diagnóstica
    Cuando Rosa pregunta "¿Tengo diabetes?"
    Entonces el asistente responde con el mensaje de límite y recomienda consultar a su profesional de salud

  @TS019
  Escenario: Proveedor de IA no disponible
    Dado que el proveedor de IA no responde
    Cuando Rosa hace una pregunta
    Entonces se informa que el asistente no está disponible
    Y el historial y el resumen siguen disponibles
