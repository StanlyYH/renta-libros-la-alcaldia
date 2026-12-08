# Acuerdos de implementación

Estado: versión inicial por revisar en el hito de diseño. Stanly mantiene este archivo; cambios coordinados con el equipo. Cuando se apruebe una revisión, esta versión del repositorio prevalece sobre los prompts originales.

## Acuerdo común del equipo: versión inicial de trabajo

Somos el grupo La Alcaldía: Darlan Mejía, Derik y Stanly Domínguez. Diseñamos una base de datos MariaDB para renta de libros e inventario. Es un proyecto de Fundamentos de Base de Datos y continúa una API y un frontend anteriores; conectar esos sistemas es un extra.

### Alcance y responsables

| Integrante | Fase 1 | Trabajo adicional |
|---|---|---|
| Darlan | Bloque 1: Catálogo | Normalización del comprobante hasta 3FN y ambos diagramas generales |
| Derik | Bloque 2: Clientes, usuarios y membresías | Diccionario, SQL y pruebas de su bloque |
| Stanly | Bloque 3: Rentas, pagos y envíos | Coordinación, acuerdos comunes, integración, revisión de PR y entrega |

Cada integrante documenta y programa su bloque. Stanly reúne los diccionarios y scripts; Darlan actualiza los diagramas con los cambios acordados. La responsabilidad de integrar no elimina la revisión entre los tres.

El PDF propone 36 tablas en fase 1 y 12 adicionales en fase 2; falta confirmar la aprobación del ingeniero. Antes de declarar terminada la entrega, confirmar si exige 36 o 48 tablas. La fase 1 no tendrá FK hacia la fase 2. Inventario de copias físicas sí existe en fase 1; compra de usados, depósitos, inspecciones y operación digital esperan la fase 2.

Si se activa fase 2, proponemos: Darlan: compras, detalle_compra, compras_usados y movimientos_inventario. Derik: tipos_movimiento, tarifas_envio, libros_digitales y dispositivos. Stanly: inspecciones, depositos_garantia, prestamos_digitales y contratos_dispositivo. Este reparto se registra antes de implementarlo.

### Reglas técnicas iguales para todos

1. Base canónica: renta_libros_la_alcaldia. Cada uno tiene su servidor o copia local: GitHub comparte archivos y versiones, no una base viva. Los datos se reproducen con scripts.
2. Antes del DDL, cada uno ejecuta SELECT VERSION(), @@sql_mode, @@time_zone, @@character_set_server, @@collation_server; Stanly registra resultados en docs/entorno.md y acuerdan la misma versión de MariaDB. Si devuelve MySQL, no asumir que es equivalente. No fijar una versión, puerto o contraseña sin comprobarlos.
3. Todas las tablas: ENGINE=InnoDB, DEFAULT CHARSET=utf8mb4, COLLATE=utf8mb4_unicode_ci. No usar utf8mb4_0900_ai_ci, características exclusivas de MySQL ni sintaxis de SQLite.
4. Tablas y columnas: español, minúsculas, snake_case, sin tildes ni ñ. Conservar exactamente los 36 nombres del PDF. No mezclar ClienteId, idCliente y cliente_id.
5. PK simples: INT UNSIGNED NOT NULL AUTO_INCREMENT. Toda FK que las referencia: INT UNSIGNED; NOT NULL o NULL según la relación acordada. Tablas puente libro_autor y libro_categoria: PK compuesta con las dos FK; no añadir otro ID sin justificarlo. No migrar los GUID antiguos a enteros por conversión directa: la API se analiza al final.
6. Importes: DECIMAL(10,2), moneda de trabajo HNL. No FLOAT ni DOUBLE. Las cantidades enteras no sustituyen precios; no guardar símbolos monetarios. Las tarifas, multas y precios no publicados son ejemplos identificados, no requisitos del negocio.
7. DATE para fechas de calendario. DATETIME para instantes operativos en UTC; SET time_zone = '+00:00' por sesión y también en la conexión de la API futura. CURRENT_TIMESTAMP depende de esa configuración. No usar nombres de zonas que requieran cargar tablas horarias. Documentar la conversión a hora de Honduras al mostrar datos.
8. Bandera activo: TINYINT(1) NOT NULL DEFAULT 1 y CHECK de 0 o 1 donde corresponda. No confundir activo con estado de renta, membresía, envío o copia. Vocabularios y transiciones se acuerdan antes de programar.
9. Convenciones: pk_<tabla>, fk_<tabla_hija>_<columna>, uq_<tabla>_<columnas>, ck_<tabla>_<regla>, idx_<tabla>_<columnas>, vw_<bloque>_<proposito>, trg_<bloque>_<tabla>_<evento>. Mantener nombres cortos, únicos en toda la base y dentro del límite de 64 caracteres. MariaDB expone la PK como PRIMARY aunque se escriba una etiqueta pk_ en la definición; documentarlo sin tratar de renombrar PRIMARY.
10. Declarar FK completas con CONSTRAINT ... FOREIGN KEY (...) REFERENCES ... (...). Todas usarán ON DELETE RESTRICT y ON UPDATE RESTRICT en esta versión. No borrar historial: rentas, pagos, multas, envíos y precios conservan registros y su bandera activo. Revertir o anular una operación es una regla de negocio; no basta con ocultarla.
11. Usar restricciones para reglas de una fila y triggers solo para reglas justificadas. No duplicar la misma automatización en dos bloques. Stanly controla cambios de disponibilidad derivados de rentas/devoluciones; Derik, auditoría de usuarios; Darlan, la automatización de precios que el modelo justifique.
12. No incluir contraseñas reales, tokens, archivos .env, rutas personales absolutas ni credenciales. No almacenar contraseñas de usuarios en texto plano. Si se incluyen hashes, serán ejemplos ficticios y se documentará que el hash lo produce la aplicación.
13. UTF-8 y LF en archivos. Los scripts llevan USE renta_libros_la_alcaldia; SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci; SET time_zone = '+00:00';. .gitattributes normaliza finales de línea en Windows y Mac.
14. No ocultar errores con INSERT IGNORE, REPLACE, FOREIGN_KEY_CHECKS=0 o CREATE TABLE IF NOT EXISTS para las tablas de dominio. No usar DROP DATABASE, DROP TABLE o TRUNCATE para actualizar a un compañero. El script inicial crea únicamente la base si no existe. La instalación se prueba en una base vacía y los errores se revisan.

### Nombres canónicos de las PK

| Bloque | Tabla → PK |
|---|---|
| 1 | editoriales → editorial_id; autores → autor_id; categorias → categoria_id; idiomas → idioma_id; libros → libro_id |
| 1 | libro_autor → (libro_id, autor_id); libro_categoria → (libro_id, categoria_id) |
| 1 | estados_copia → estado_copia_id; copias_libro → copia_id; ubicaciones → ubicacion_id; proveedores → proveedor_id; historial_precios → historial_precio_id |
| 2 | departamentos → departamento_id; municipios → municipio_id; clientes → cliente_id; direcciones → direccion_id |
| 2 | tipos_membresia → tipo_membresia_id; membresias → membresia_id; roles → rol_id; usuarios → usuario_id |
| 2 | bitacora → bitacora_id; comentarios → comentario_id; incidencias_cliente → incidencia_cliente_id; metodos_pago → metodo_pago_id |
| 3 | rentas → renta_id; detalle_renta → detalle_renta_id; devoluciones → devolucion_id; reservas → reserva_id |
| 3 | tarifas → tarifa_id; pagos → pago_id; multas → multa_id; tipos_dano → tipo_dano_id |
| 3 | danos_reportados → dano_reportado_id; empresas_envio → empresa_envio_id; zonas_cobertura → zona_cobertura_id; envios → envio_id |

### Columnas compartidas entre bloques

Este es el contrato de nombres y tipos. Las relaciones opcionales y sus NULL, cardinalidades y reglas se cierran en el hito de diseño; no se cambian unilateralmente.

| Tabla hija y columna | Tabla padre y columna | Responsable de escribir la FK |
|---|---|---|
| rentas.usuario_id | usuarios.usuario_id | Stanly |
| rentas.membresia_id (NOT NULL) | membresias.membresia_id | Stanly |
| detalle_renta.copia_id | copias_libro.copia_id | Stanly |
| pagos.metodo_pago_id | metodos_pago.metodo_pago_id | Stanly |
| envios.direccion_id | direcciones.direccion_id | Stanly |
| reservas.cliente_id | clientes.cliente_id | Stanly |
| reservas.libro_id, reservando un título | libros.libro_id | Stanly |
| tarifas.tipo_membresia_id (NOT NULL) | tipos_membresia.tipo_membresia_id | Stanly |
| comentarios.libro_id | libros.libro_id | Derik |

Todas esas columnas son INT UNSIGNED y referencias a PK simples. La obligatoriedad de comentarios por cliente o renta, incidencias ligadas a rentas, quién registra pagos y si una zona de cobertura se define por municipio deben cerrarse en diseño. Si se aprueban, añadirlas a esta tabla con nombre, tipo y nulabilidad exactos. Las relaciones internas también se documentan; esta tabla no pretende listar todo el DER.

Distinguir título de copia: libros es el título/ISBN de una edición; copias_libro identifica cada ejemplar físico con un código único. Una renta puede contener varias copias y una copia reaparece en rentas históricas. No poner UNIQUE(copia_id) permanente en detalle_renta: impediría volver a rentarla.

### Membresías y precios de renta

Cada renta requiere una membresía vigente al momento de registrarla y
guarda su `membresia_id`. A partir de esa membresía se obtienen el
cliente titular (`membresias.cliente_id`) y el tipo de plan
(`membresias.tipo_membresia_id`). La compra de libros está disponible
para cualquier cliente, incluso si carece de una membresía vigente.

El catálogo `tipos_membresia` contiene estos tres planes.

| Código | Nombre | Cuota mensual (HNL) | Libros al mes y beneficios | Envío a domicilio incluido |
|---|---|---:|---|---|
| `book_basica` | BookBásica | 300.00 | 2 libros físicos | Ninguno |
| `book_plus` | BookPlus | 600.00 | 5 libros físicos y acceso a la biblioteca digital | Solo ida |
| `book_premium` | BookPremium | 1000.00 | 10 libros físicos, lector digital y 10 libros digitales | Ida y vuelta |

- Darlan documenta en `historial_precios` el precio base de renta de
  cada libro y su vigencia. Cada cambio de precio conserva la versión
  anterior y registra la nueva.
- Stanly documenta en `tarifas` la cuota mensual de suscripción por
  tipo de membresía y fecha de inicio de vigencia. Se cobra por
  separado de la renta de libros.
- Cada ejemplar se cobra al precio de renta vigente de su libro,
  igual para los tres planes. `detalle_renta.precio_aplicado` conserva
  el importe cobrado aunque el precio cambie después.

El cupo mensual cuenta cada ejemplar físico de detalle_renta vinculado a
una renta activa. Se reinicia al comenzar cada aniversario mensual de
membresias.fecha_inicio. Las devoluciones anticipadas no reponen el cupo
consumido. El período usa [inicio, fin), limitado por fecha_fin. Si el día
de inicio no existe en algún mes, se usa el último día de ese mes, y el
siguiente límite se recalcula desde el inicio original.

Cada renovación crea una fila nueva en membresias con su propio ID y
vigencia; las rentas anteriores conservan la referencia a la membresía
original. Un cliente no puede tener vigencias superpuestas, incluso si
son planes distintos. Se puede registrar una renovación anticipada, pero
su fecha_inicio debe ser posterior a la fecha_fin de la membresía
anterior. La clave `uq_membresias_cliente_vigencia` bloquea los solapamientos
en la tabla. `sp_membresias_renovar` exige además que la fecha de inicio sea
estrictamente posterior. Las cuentas autorizadas para renovar deben usar
ese procedimiento para aplicar esta condición adicional.

### Decisiones que se cierran antes de escribir las tablas

- ¿El ingeniero aprueba 36 tablas o exige las 48? ¿Qué consultas, vistas o triggers pide exactamente? El PDF del grupo no reemplaza una rúbrica.
- ¿Una cuenta de usuario representa personal de la librería? No asumir que usuario y cliente son la misma entidad ni enlazarlos obligatoriamente.
- Cardinalidad y fechas de devoluciones: permitir devolver distintas copias de una renta en momentos diferentes.
- Definición de reservas: título o copia, vencimiento y momento en que bloquean disponibilidad.
- Cálculo de mora, daños, multas y anulación; pago parcial y cómo se determina el saldo. No inventar montos obligatorios.
- Envío de ida y devolución: cómo representar ambos y verificar que la dirección pertenece al cliente de la renta. Zona de cobertura por municipio o por área y su relación con direcciones.
- Vocabularios de estado, transiciones, código estable y valores de datos iniciales. Compartir el mapa de IDs de prueba; no adivinar IDs de otros bloques.

### Orden de archivos y ejecución

La estructura del repositorio ya define un archivo por bloque en cada carpeta:

1. sql/00_crear_bd.sql.
2. Los tres archivos de sql/01_tablas/, en orden 01, 02, 03: CREATE TABLE con PK, UNIQUE, CHECK e índices, sin FK todavía.
3. Los tres archivos de sql/02_relaciones/, en orden 01, 02, 03: ALTER TABLE para TODAS las FK, internas y externas, una sola vez por FK.
4. Los tres archivos de sql/03_datos/, en orden 01, 02, 03: insertar padres antes que hijos; cada autor declara dependencias y IDs de ejemplo.
5. Los tres archivos de sql/05_vistas/.
6. Los tres archivos de sql/06_triggers/.
7. Consultas de sql/04_consultas/ y pruebas de sql/07_pruebas/.

Separar las FK permite crear primero todas las tablas, incluidas las de otros bloques. No resuelve datos mal ordenados: las FK permanecen activas al insertar. Los datos iniciales se cargan antes de instalar triggers; deben representar un estado final coherente. Las pruebas de operaciones se ejecutan después, con triggers instalados, para demostrar su comportamiento sin duplicar auditorías ni movimientos.

No ejecutar una carpeta por orden alfabético como si fuera instalador. La secuencia autorizada está en docs/orden_ejecucion.md. Los archivos vacíos de la base son marcadores pendientes, no una base terminada. Stanly prepara el instalador final cuando los tres bloques hayan pasado las pruebas.

Cada uno guarda su diccionario en docs/diccionario/<bloque>.md, resultados en docs/pruebas/<bloque>.md y avance en docs/seguimiento/<integrante>.md. Columnas del diccionario: tabla, columna, PK/FK/UQ, tipo completo, NULL, DEFAULT, descripción, referencia, restricciones y ejemplo.

### Git y cambios de esquema

- main la integra Stanly mediante PR. Ramas de trabajo permanentes: darlan, derik y stanly.
- Antes de trabajar, árbol limpio; actualizar la rama propia y traer origin/main. No editar archivos que correspondan a otro compañero.
- No hacer force push, reset --hard ni borrar ramas. No ejecutar stash a ciegas. Si hay cambios locales, revisarlos y hacer un commit propio antes de sincronizar.
- Commits pequeños, mensajes claros y git add de rutas concretas. PR hacia main con resumen, versión de MariaDB, pruebas, dependencias y cambios al contrato.
- Mantener las ramas durante el proyecto y usar Create a merge commit al integrar, para conservar el historial al reutilizarlas.
- Si cambia un nombre, tipo, FK, NULL, estado o precio compartido, proponer el cambio a Stanly y actualizar acuerdo, DER, diagrama relacional, diccionario, SQL, datos y pruebas. Preparar la propuesta completa antes de pedir la decisión.
- Antes de publicar la versión inicial, el DDL base puede corregirse coordinadamente y volver a validarse en una base vacía. Después de una versión instalada, los cambios nuevos se añaden como ALTER TABLE numerados en sql/08_cambios/; no modificar una migración ya aplicada ni suponer que git pull actualiza la base.
- No usar migraciones EF Core ni cambiar frontend/backend hasta la etapa extra. Primero revisar repositorio existente, proveedor MariaDB compatible, versiones .NET/ORM, GUID, defaults, bool, fechas y migraciones anteriores; planear copia de seguridad, tabla de correspondencia de IDs y validación de datos antes de pasar SQLite a MariaDB.

### Qué significa terminar

El diccionario y diagramas describen el SQL real; todas las FK se crean; los datos respetan las reglas; se pueden explicar las consultas, vistas y triggers. Las metas internas sugeridas son 3 consultas útiles y 1 vista por integrante, más triggers justificados por el reparto, ajustando cantidades a la rúbrica si aparece. No afirmar que un script fue probado si solo se leyó. Distinguir implementado, ejecutado correctamente y pendiente de integrar.

Fuentes técnicas para comprobar compatibilidad:
- https://mariadb.com/docs/server/server-usage/tables/create-table
- https://mariadb.com/docs/server/ha-and-performance/optimization-and-tuning/optimization-and-indexes/foreign-keys
- https://docs.github.com/en/pull-requests/how-tos/create-pull-requests/creating-a-pull-request
