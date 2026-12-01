# Plan de implementación del MVP (sugerido)

Objetivo: una demo de punta a punta con los usuarios semilla. El orden busca que cada etapa deje algo demostrable y que los frontends no esperen al backend (usan modo mock).

| Etapa | Backend | Web | Móvil | Demostrable al final |
|---|---|---|---|---|
| **0. Base** | Repos creados; `local-env` arriba; esqueleto de cada servicio (capas, `/health`, `/swagger`, Dockerfile, Outbox) | Proyecto Angular + Tailwind con tokens, componentes base y modo mock | Proyecto Flutter con tema, widgets base y repositorios fake | Todo compila y arranca |
| **1. Identidad** | IAM completo + seed; Gateway con JWT y rutas | Login, shell, perfil; administración de personal | Bienvenida, registro, login, perfil | Iniciar sesión con los 3 roles |
| **2. Consentimiento** | C&T: solicitudes, otorgar, denegar, revocar, historial, `authorizations/check`, `access-records`, notificaciones (bandeja) | Búsqueda (CCC search mínimo), solicitar acceso, solicitudes enviadas | Solicitudes (pantalla de referencia), permisos | Luis solicita acceso → Rosa autoriza |
| **3. Datos clínicos** | Integration (FHIR, ODS, hash, documentos) + Consultation (resumen, historial, resultados, documentos, referencias) | Vista de paciente: Resumen (referencia), Historial, Resultados, Documentos, Fuentes | Historial, resultado + tendencia, documentos | Luis ve el resumen de dos fuentes con procedencia; cobertura parcial |
| **4. Alertas y emergencia** | Alerts (R1–R4) + acceso de emergencia en C&T | Alertas y revisión; acceso de emergencia; revisión del administrador | Accesos (con emergencia destacada) | Alertas de Rosa; emergencia con Jorge |
| **5. Integridad y asistente** | Cadena de hashes, anclaje (contrato + job), verificación; asistente (adaptador Fake → proveedor real si se define); push FCM | Asistente | Verificar integridad, asistente, push | Verificar un acceso: "Coincide · anclado" |

Recomendaciones:
- Cada etapa empieza por los escenarios de `features/` de esa etapa.
- Hay una persona responsable por servicio, que revisa los PR de los agentes en ese repo.
- El modo mock de los frontends se apaga por servicio a medida que el backend real está disponible.
