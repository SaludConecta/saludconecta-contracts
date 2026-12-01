# Inventario de pantallas: App del paciente (MVP)

Define **qué** contiene cada pantalla, no el layout exacto. El estilo sale de `docs/ui/design-tokens.md`. Todas las pantallas manejan cuatro estados: **cargando**, **vacío**, **error** y **sin conexión** (banner). Trato de "usted", lenguaje cotidiano y ningún texto menor a 16 sp.

## 1. Widgets base (`lib/core/widgets`), construir primero

| Widget | Uso |
|---|---|
| `ScButton` | Primario, secundario, texto y destructivo; con estado loading |
| `StatusChip` | Ícono + texto + color semántico (los mismos estados que la web) |
| `ClinicalItemTile` | Dato con su procedencia debajo; al tocarlo abre "Procedencia" |
| `InfoUnavailable` | "Todavía no tenemos esta información de su establecimiento." |
| `ConfirmSheet` | Hoja inferior de confirmación que describe la consecuencia |
| `OfflineBanner`, `EmptyState`, `LoadingList` | Estados sin conexión, vacío y de carga |
| `TrendChart` | Gráfico de línea (fl_chart) con unidad y rango de referencia |
| `DocumentViewer` | PDF (pdfrx) o imagen, con metadatos arriba |

**Pantalla de referencia:** se implementa primero **4.1 Detalle de solicitud**. Es el flujo crítico (US008) y define el patrón de "revisar antes de decidir".

## 2. Acceso

| Pantalla | Contenido | Acciones | Endpoints |
|---|---|---|---|
| **Bienvenida** | Logo, eslogan "Tu historia clínica te acompaña" | "Iniciar sesión", "Crear cuenta" | — |
| **Crear cuenta** | Tipo y número de documento, nombres, apellidos, correo, celular (opcional), contraseña y confirmación. Validación al salir de cada campo | "Crear cuenta" | `POST /patient-accounts` |
| **Iniciar sesión** | Correo y contraseña; mensaje de bloqueo | "Ingresar" | `POST /sessions`, luego `PUT /me/devices/{token}` |
| **Guía inicial** | 3 pasos (qué es SaludConecta, cómo autorizar, cómo ver quién accedió), omitible | "Siguiente", "Omitir" | — (estática) |

## 3. Navegación principal (barra inferior)
**Inicio · Historial · Permisos (contador de pendientes) · Accesos · Perfil**

## 4. Inicio
- **Contenido:**
  - tarjetas de **solicitudes pendientes** (profesional, establecimiento y finalidad);
  - aviso de **acceso de emergencia reciente**, si lo hay;
  - últimos resultados (3);
  - acceso al **Asistente**.
- **Endpoints:** `GET /me/access-requests?status=PENDING`, `GET /notifications?unread=true`, `GET /patients/{myId}/observations?size=3`.

### 4.1 Detalle de solicitud ⭐ (pantalla de referencia)
- **Contenido:**
  - **quién** la pide (profesional y establecimiento);
  - **para qué** (finalidad y justificación);
  - **qué datos** (lista de categorías en lenguaje cotidiano: "Sus alergias", "Sus resultados de laboratorio"…);
  - **por cuánto tiempo** ("Hasta el jueves 04/12/2026, 10:00").
- **Acciones:** "Autorizar acceso" (primario) y "Denegar" (destructivo secundario). Ambas abren una `ConfirmSheet`. Opcionalmente, el paciente puede desmarcar categorías antes de autorizar.
- **Resultado:** el chip de estado se actualiza y aparece un toast.
- **Endpoints:** `GET /access-requests/{id}`, `POST …/grant`, `POST …/deny`.

## 5. Historial
- **Contenido:**
  - filtros (chips): Todo · Atenciones · Resultados · Documentos;
  - selector de periodo;
  - lista agrupada por mes.
- **Subpantallas:**
  - **Detalle de atención** (fecha, establecimiento, motivo).
  - **Resultado**: valor, unidad, rango y "Ver evolución" (abre `TrendChart`).
  - **Documento**: metadatos y `DocumentViewer`. En una referencia se ve el origen → destino y, si existe, "Ver contrarreferencia".
  - **Procedencia** (hoja inferior).
- **Endpoints:** `GET /patients/{myId}/history`, `/observations`, `/observations/series`, `/documents`, `/documents/{id}/content`, `/references`, `/references/{id}/counter-reference`, `/clinical-records/{id}/provenance`.

## 6. Permisos
- **Pestañas:** Pendientes · Vigentes · Vencidos · Revocados. "Por vencer" aparece como chip de advertencia cuando faltan menos de 48 h.
- **Detalle del permiso:** profesional, establecimiento, datos incluidos, vigencia e **historial** (línea de tiempo de eventos, cada uno con "Verificar integridad").
- **Acción:** "Revocar permiso", con una confirmación del tipo "El Dr. Luis Mendoza ya no podrá ver su información".
- **Endpoints:** `GET /me/consents`, `/me/consents/{id}`, `/me/consents/{id}/history`, `POST /consents/{id}/revoke`, `POST /me/consent-events/{id}/verify`.

## 7. Accesos
- **Contenido:** lista de accesos (quién, establecimiento, qué consultó y cuándo) con filtro por periodo. Los accesos de emergencia van destacados con el chip crítico.
- **Detalle del acceso:**
  - permiso utilizado, con las condiciones vigentes en ese momento, o justificación de la emergencia;
  - "Verificar integridad", con estos resultados:
    - "Coincide · anclado el …";
    - "Coincide · pendiente de anclaje (se ancla cada día)";
    - "Discrepancia detectada";
    - "No se pudo verificar".
- **Endpoints:** `GET /me/access-records`, `/me/access-records/{id}`, `POST …/verify`.

## 8. Perfil
- **Contenido:** datos personales, correo y celular (editables), tamaño de texto (sigue el del sistema; vista previa), "Guía de uso" y "Cerrar sesión".
- **Endpoints:** `GET /me`, `PATCH /me/contact`, `DELETE /sessions/current`, `DELETE /me/devices/{token}`.

## 9. Asistente
- **Contenido:**
  - aviso: "Le ayudo a encontrar y entender su información. No doy diagnósticos.";
  - preguntas sugeridas;
  - conversación; cada respuesta lleva sus fuentes, que se pueden tocar y abren el registro.
- **Estados:** sin datos, fuera de alcance y no disponible ("Puede revisar su información desde Historial").
- **Endpoint:** `POST /clinical-assistant/questions`.

## 10. Notificaciones push
| Tipo | Texto de ejemplo | Al tocar |
|---|---|---|
| `ACCESS_REQUESTED` | "El Dr. Luis Mendoza solicita ver su información." | 4.1 Detalle de solicitud |
| `EMERGENCY_ACCESS` | "Se accedió a su información por una emergencia en el Hospital Regional." | 7 Detalle del acceso |
