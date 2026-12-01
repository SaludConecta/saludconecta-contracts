# language: es
# Servicio: alerts-service · Épica EP005
Característica: Alertas e inconsistencias
  Para revisar primero lo crítico sin confiar en conclusiones automáticas
  el profesional ve alertas priorizadas con su evidencia y deja constancia de su revisión

  @TS011
  Escenario: R1, alergia a un medicamento activo
    Dado que Rosa tiene una alergia a "Penicilina" y un medicamento activo con el mismo código de sustancia
    Cuando se actualiza el resumen de Rosa
    Entonces se genera una alerta HIGH de la regla R1
    Y se publica AlertGeneratedEvent

  @TS011
  Escenario: Caso negativo
    Dado que Rosa no tiene alergias que coincidan con sus medicamentos activos
    Cuando se actualiza el resumen
    Entonces no se genera una alerta R1

  @TS011
  Escenario: R4, resultado crítico
    Dado un resultado de glucosa de 420 mg/dL con interpretación crítica
    Cuando se actualiza el resumen
    Entonces se genera una alerta HIGH de la regla R4

  @TS012
  Escenario: Reevaluación sin duplicados
    Dado una alerta R1 generada para las mismas versiones de los registros
    Cuando se vuelve a evaluar el resumen sin cambios
    Entonces no se crea otra alerta

  @US021
  Escenario: Alertas ordenadas por prioridad
    Dado que Rosa tiene alertas HIGH, MEDIUM y LOW
    Cuando Luis abre las alertas
    Entonces las ve ordenadas HIGH, MEDIUM, LOW y, dentro de cada prioridad, de la más reciente a la más antigua

  @US021
  Escenario: Sin alertas
    Dado que Rosa no tiene alertas
    Cuando Luis abre las alertas
    Entonces se informa que no hay alertas con las reglas actuales, sin afirmar la ausencia de riesgos

  @US022
  Escenario: Evidencia de una alerta
    Cuando Luis abre la evidencia de una alerta R1
    Entonces ve la alergia y el medicamento involucrados, con sus valores, fechas y fuentes
    Y se registra el acceso

  @US023 @TS013
  Escenario: Revisión de una alerta
    Cuando Luis marca una alerta como revisada con la decisión DISMISSED y una observación
    Entonces la alerta queda REVIEWED con su revisión
    Y los registros clínicos de origen no se modifican

  @US023
  Escenario: Revisión sin observación
    Cuando Luis intenta marcar una alerta como revisada sin observación
    Entonces la revisión se rechaza indicando que la observación es obligatoria
