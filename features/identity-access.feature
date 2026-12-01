# language: es
# Servicio: iam-service · Épica EP001
Característica: Identidad y acceso
  Para usar SaludConecta de forma segura
  los pacientes, profesionales y administradores necesitan cuentas y sesiones controladas

  @US001
  Escenario: Registro válido de paciente
    Dado que no existe una cuenta con el DNI "70000001" ni con el correo "rosa@demo.pe"
    Cuando un paciente se registra con DNI "70000001", sus nombres, el correo "rosa@demo.pe" y una contraseña válida
    Entonces se crea una cuenta con rol PATIENT y un identificador de paciente único
    Y se publica el evento PatientRegisteredEvent

  @US001
  Escenario: Registro con documento duplicado
    Dado que ya existe una cuenta con el DNI "70000001"
    Cuando otro registro usa el DNI "70000001"
    Entonces el registro se rechaza indicando que el documento ya está registrado

  @US001
  Escenario: Registro con DNI de formato inválido
    Cuando un paciente se registra con el DNI "12345"
    Entonces el registro se rechaza con el mensaje "Ingrese los 8 dígitos de su DNI"

  @US002
  Escenario: Inicio de sesión con credenciales válidas
    Dado un paciente registrado y activo
    Cuando inicia sesión con su correo y contraseña
    Entonces recibe un token de acceso con su rol y un token de renovación

  @US002
  Escenario: Bloqueo tras tres intentos fallidos
    Dado un usuario activo
    Cuando ingresa una contraseña incorrecta 3 veces seguidas
    Entonces su cuenta queda bloqueada durante 15 minutos
    Y un nuevo intento durante ese periodo se rechaza aunque la contraseña sea correcta

  @US002
  Escenario: Cierre de sesión
    Dado un usuario con sesión iniciada
    Cuando cierra sesión
    Entonces su token de renovación deja de ser válido

  @US004
  Escenario: Registro de profesional por un administrador
    Dado un administrador autenticado
    Cuando registra a un profesional con su documento, profesión y establecimiento
    Entonces se crea una cuenta con rol PROFESSIONAL vinculada a ese establecimiento

  @US004
  Escenario: Un profesional no puede registrar personal
    Dado un profesional autenticado
    Cuando intenta registrar a otro profesional
    Entonces la operación se rechaza por falta de permisos

  @US005
  Escenario: Desactivación de un profesional
    Dado un profesional activo con sesión iniciada
    Cuando un administrador desactiva su cuenta indicando el motivo
    Entonces la cuenta queda INACTIVE y todas sus sesiones se revocan
    Y se publica el evento ProfessionalDeactivatedEvent

  @US006
  Escenario: Actualización del contacto con un correo ya usado
    Dado un usuario autenticado
    Cuando cambia su correo por uno que pertenece a otra cuenta
    Entonces el cambio se rechaza y su correo anterior se mantiene
