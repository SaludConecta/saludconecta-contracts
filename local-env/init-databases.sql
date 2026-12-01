-- Una base de datos y un usuario por microservicio (Database per Service).
-- En local comparten contenedor; en producción son instancias separadas.
CREATE USER iam_user WITH PASSWORD 'iam_local';                   CREATE DATABASE iam_db OWNER iam_user;
CREATE USER consent_user WITH PASSWORD 'consent_local';           CREATE DATABASE consent_db OWNER consent_user;
CREATE USER integration_user WITH PASSWORD 'integration_local';   CREATE DATABASE integration_db OWNER integration_user;
CREATE USER consultation_user WITH PASSWORD 'consultation_local'; CREATE DATABASE consultation_db OWNER consultation_user;
CREATE USER alerts_user WITH PASSWORD 'alerts_local';             CREATE DATABASE alerts_db OWNER alerts_user;
