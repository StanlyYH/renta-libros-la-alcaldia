# Entorno común

Estado: pendiente de comprobar; no hay una versión de MariaDB fijada.

En cada máquina ejecutar:
~~~sql
SELECT VERSION() AS version_servidor,
       @@sql_mode AS modo_sql,
       @@time_zone AS zona_sesion,
       @@character_set_server AS charset_servidor,
       @@collation_server AS collation_servidor;
~~~

| Integrante | Sistema | Cliente SQL | Versión MariaDB | Puerto local | Observaciones |
|---|---|---|---|---|---|
| Darlan | Windows, por confirmar | Pendiente | Pendiente | Pendiente | |
| Derik | Windows, por confirmar | Pendiente | Pendiente | Pendiente | |
| Stanly | macOS, por confirmar | Pendiente | Pendiente | Pendiente | |

Acordar la misma versión antes del DDL. Puerto y usuario de conexión pueden variar localmente; no van dentro de los scripts ni se publican contraseñas. Registrar modo SQL y decisiones de compatibilidad. En cada sesión operativa establecer SET time_zone = '+00:00'.
