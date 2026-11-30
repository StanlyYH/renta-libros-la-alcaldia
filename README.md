# Renta de libros — La Alcaldía

Integrantes: Darlan Mejía, Derik y Stanly Domínguez. Motor: MariaDB.

Esta es una estructura inicial. Las tablas y demás objetos aún deben implementarse; los SQL con comentarios PENDIENTE son marcadores, no entregables completados.

Leer primero docs/acuerdos.md, docs/requisitos.md, docs/entorno.md y docs/orden_ejecucion.md. Las especificaciones y el diseño deben revisarse antes del DDL definitivo.

| Integrante | Bloque | Rama |
|---|---|---|
| Darlan | 1. Catálogo, normalización y diagramas | darlan |
| Derik | 2. Clientes, usuarios y membresías | derik |
| Stanly | 3. Rentas, pagos y envíos; integración | stanly |
| Stanly | Revisión e integración de PR | main |

Alcance propuesto: 36 tablas en fase 1 y 12 más en fase 2, sujeto a aprobación del ingeniero. API/frontend son un extra.

GitHub guarda archivos; cada integrante usa su base local. No subir credenciales ni bases con datos personales. No usar force push ni mezclar cambios de otros bloques sin revisión.

Estado inicial: planificación y estructura preparadas; no se ha ejecutado ni validado el esquema de dominio.
