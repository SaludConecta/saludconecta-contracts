# Inventario de pantallas: Portal Clínico Web (MVP)

Define **qué** contiene cada pantalla, no el layout exacto. El estilo sale de `docs/ui/design-tokens.md`, y la consistencia, de los componentes base. Todas las pantallas manejan cuatro estados: **cargando** (skeleton), **vacío** (mensaje + acción), **error** (causa + "Reintentar") y, cuando aplica, **parcial** (banner de cobertura).

## 1. Componentes base (`src/app/shared/ui`), construir primero

| Componente | Uso |
|---|---|
| `sc-button` | Variantes primary, secondary, tertiary y destructive; estados loading y disabled (con motivo) |
| `sc-status-chip` | Estados de solicitud, consentimiento, alerta, fuente, dato, referencia y emergencia. Ícono + texto + color semántico (ver la tabla de estados en `design-tokens.md`) |
| `sc-clinical-item` | Un dato clínico con su línea de procedencia debajo (establecimiento · fecha · autor · validación) |
| `sc-category-card` | Tarjeta de una categoría del resumen: título, contador, "actualizado el" y lista de `sc-clinical-item`. Maneja los estados `NOT_AVAILABLE` y `NOT_AUTHORIZED` |
| `sc-coverage-banner` | Banner de cobertura parcial: "No disponible: Hospital Regional no respondió (09/10/2026 10:42) · Ver fuentes" |
| `sc-data-table` | Tabla con encabezado fijo, ordenamiento y fila expandible |
| `sc-confirm-dialog` | Confirmación que describe la consecuencia; variante destructiva |
| `sc-empty-state`, `sc-skeleton`, `sc-toast` | Estados vacío y de carga, y mensajes temporales (4 s) |
| `sc-patient-header` | Cabecera fija del paciente (ver 3.1) |
| `sc-trend-chart` | Gráfico de línea con unidad, fechas, banda de rango de referencia y tooltip (valor, fecha, establecimiento) |
| `sc-document-viewer` | Visor de PDF o imagen, con los metadatos del documento |

**Pantalla de referencia:** se implementa primero **3.2 Resumen**. Las demás pantallas de paciente copian su patrón: cabecera, tarjetas y procedencia.

## 2. Comunes

| Pantalla | Contenido | Acciones | Endpoints |
|---|---|---|---|
| **Login** | Correo y contraseña; mensaje de bloqueo temporal | "Ingresar" | `POST /sessions` |
| **Shell** (todas las pantallas autenticadas) | Barra superior: logo, buscador de pacientes (solo PROFESSIONAL; atajo `/`), campana con contador y menú de usuario (nombre, rol, establecimiento). Menú lateral según el rol | "Cerrar sesión" | `GET /notifications/unread-count` (cada 30 s), `DELETE /sessions/current` |
| **Notificaciones** (panel desplegable) | Lista de notificaciones con tipo, mensaje y fecha | Abrir el destino; "Marcar como leída" | `GET /notifications`, `POST /notifications/{id}/read` |
| **Perfil** | Datos personales (solo lectura); correo y celular editables | "Guardar cambios" | `GET /me`, `PATCH /me/contact` |
| **Aviso de sesión** (modal) | Aparece 2 min antes de que expire la sesión | "Seguir conectado", "Cerrar sesión" | `POST /sessions/refresh` |

## 3. Rol PROFESSIONAL

### 3.0 Inicio
- **Contenido:**
  - buscador grande (tipo y número de documento);
  - pacientes consultados recientemente (los últimos 10 de la sesión, guardados solo en memoria);
  - resumen de solicitudes enviadas (pendientes y autorizadas recientes).
- **Resultado de búsqueda** (tarjeta): nombre, documento enmascarado, edad y chip de autorización. La acción depende de la autorización:
  - `AUTHORIZED` → "Abrir resumen";
  - `PENDING` → "Solicitud pendiente" (deshabilitado);
  - `NONE` → "Solicitar acceso" y "Acceso de emergencia";
  - `EMERGENCY_ACTIVE` → "Abrir resumen" con un chip rojo.
  
  Si el paciente no tiene cuenta, solo se ofrece "Acceso de emergencia", con una explicación.
- **Endpoints:** `GET /patients/search`, `GET /access-requests?status=PENDING`.

### 3.0.1 Solicitar acceso (modal o página)
- **Campos:** finalidad (Consulta / Referencia), datos solicitados (casillas por categoría), vigencia (24 h, 72 h, 7 días, 30 días) y justificación clínica (obligatoria, mínimo 10 caracteres).
- **Acciones:** "Enviar solicitud" y "Cancelar".
- **Endpoint:** `POST /access-requests`.

### 3.0.2 Acceso de emergencia (modal destructivo)
- **Contenido:**
  - advertencia: "Este acceso queda registrado, se notifica al paciente y será revisado";
  - motivo (selector);
  - justificación (mínimo 20 caracteres);
  - contraseña.
- **Acción:** "Activar acceso de emergencia". Al activarse aparece un banner rojo persistente con la hora de fin.
- **Endpoint:** `POST /emergency-accesses`.

### 3.0.3 Solicitudes enviadas
- **Contenido:** tabla con paciente (enmascarado), fecha, finalidad, alcance y estado (chip). Filtro por estado.
- **Acción:** "Abrir resumen" si está autorizada.
- **Endpoint:** `GET /access-requests`.

### 3.1 Vista de paciente (contenedor)
- **Cabecera fija:**
  - nombre, documento enmascarado y edad;
  - chip de autorización con su vigencia ("Vigente hasta 04/12/2026 10:00") o "Acceso de emergencia hasta …";
  - alergias, solo si están autorizadas; si no, "No autorizado".
- **Pestañas:** Resumen · Historial · Resultados · Documentos · Alertas (con el contador de nuevas) · Fuentes.
- **Botones globales:** "Actualizar resumen" (secundario) y "Preguntar al asistente" (abre un panel lateral).

### 3.2 Resumen ⭐ (pantalla de referencia)
- **Contenido:**
  - `sc-coverage-banner` si la cobertura no es completa;
  - 4 `sc-category-card`: Alergias, Diagnósticos, Medicamentos y Últimos resultados;
  - cada ítem muestra su procedencia;
  - las alertas HIGH aparecen como un aviso arriba, que enlaza a la pestaña Alertas.
- **Acciones:** "Ver procedencia" (panel lateral con `ProvenanceDetail`).
- **Endpoints:** `GET /summary`, `GET /clinical-records/{id}/provenance`, `GET /patients/{id}/alerts?status=NEW&priority=HIGH`.

### 3.3 Historial
- **Contenido:** línea de tiempo de atenciones (fecha, tipo, establecimiento, motivo y profesional). Filtros por rango de fechas y por establecimiento.
- **Endpoint:** `GET /history`.

### 3.4 Resultados y tendencias
- **Contenido:**
  - tabla de resultados (examen, valor + unidad, rango, interpretación y fecha);
  - al seleccionar un examen, `sc-trend-chart`.
- **Endpoints:** `GET /observations`, `GET /observations/series?code=`.

### 3.5 Documentos
- **Contenido:**
  - lista filtrable por tipo (Epicrisis / Referencia / Contrarreferencia), con fecha, establecimiento y autor;
  - en las referencias: origen → destino, motivo y chip "Con / Sin contrarreferencia".
- **Acciones:** "Ver documento" (abre `sc-document-viewer`) y "Ver contrarreferencia".
- **Endpoints:** `GET /documents`, `/documents/{id}/content`, `/references`, `/references/{id}/counter-reference`.
- Si la autorización no incluye DOCUMENTS (como en una emergencia), la pestaña muestra "No autorizado".

### 3.6 Alertas
- **Contenido:**
  - lista ordenada por prioridad (chip), con título, regla y fecha;
  - filtros por prioridad y por estado;
  - panel de detalle con la evidencia (lista de `sc-clinical-item`), el historial de revisiones y el formulario de revisión (decisión + observación obligatoria).
- **Acción:** "Marcar como revisada".
- **Endpoints:** `GET /patients/{id}/alerts`, `/alerts/{id}`, `/alerts/{id}/evidence`, `POST|GET /alerts/{id}/reviews`.

### 3.7 Fuentes
- **Contenido:** tabla de fuentes (nombre, estado y última actualización) y estado de la última integración.
- **Acción:** "Actualizar resumen". Muestra el progreso por fuente consultando el run cada 2 s hasta que termina.
- **Endpoints:** `GET /integration-status`, `POST /integration-runs`, `GET /integration-runs/{id}` y `/sources`.

### 3.8 Asistente (panel lateral)
- **Contenido:**
  - aviso fijo: "Informa y localiza datos; no da diagnósticos";
  - preguntas sugeridas;
  - conversación; cada respuesta lleva sus fuentes como enlaces al registro.
- **Estados:** `INSUFFICIENT_DATA`, `OUT_OF_SCOPE` (mensaje de límite) y 503 ("El asistente no está disponible…").
- **Endpoint:** `POST /clinical-assistant/questions`.

## 4. Rol ADMIN

| Pantalla | Contenido | Acciones | Endpoints |
|---|---|---|---|
| **Personal de salud** | Tabla: nombre, documento, profesión, establecimiento y estado. Filtros por documento, establecimiento, profesión y estado | "Registrar profesional", "Ver detalle" | `GET /professional-accounts`, `GET /establishments` |
| **Registrar profesional** | Tipo y número de documento, nombres, apellidos, correo institucional, profesión, establecimiento y contraseña temporal | "Registrar profesional" | `POST /professional-accounts` |
| **Detalle de profesional** | Datos y estado | "Desactivar cuenta" (confirmación destructiva con motivo) | `GET /professional-accounts/{id}`, `PATCH …/deactivation` |
| **Accesos de emergencia** | Tabla: profesional, paciente (enmascarado), motivo, inicio y fin, y estado de revisión. Filtro por estado. Detalle con la justificación | "Marcar como justificado / no justificado" (con observación) | `GET /emergency-accesses`, `POST …/review` |

El administrador **no** tiene buscador de pacientes ni vista de paciente.
