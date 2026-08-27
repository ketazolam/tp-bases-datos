# TP Bases de Datos — Sistema de Turnos Médicos

Modelo de datos y script de creación para el trabajo práctico.

## Contenido

| Archivo | Qué es |
|---|---|
| `modelo-der.drawio` | Diagrama Entidad-Relación (abrir en [diagrams.net](https://app.diagrams.net)) |
| `01_crear_base.sql` | Script de creación de tablas — **SQL Server (T-SQL)** |

## Cómo levantar la base

1. Abrir SQL Server Management Studio (o Azure Data Studio).
2. Crear la base: `CREATE DATABASE tp_turnos_medicos;` y seleccionarla.
3. Ejecutar `01_crear_base.sql` completo.

## Entidades (12)

- **PERSONA** — datos comunes de pacientes y profesionales
- **ESPECIALIDAD** — especialidades médicas
- **MATRICULA** — habilitación profesional de una persona
- **USUARIOS / ROLES / PERMISOS / URL** — módulo de seguridad y accesos
- **AGENDA** — disponibilidad horaria del profesional
- **TURNO** — turno reservado por un paciente
- **ATENCION** — la consulta médica efectiva
- **HISTORIA_CLINICA** — historia por paciente
- **LOGS** — bitácora de acciones de los usuarios

## Notas del modelo

- `HISTORIA_CLINICA` se agregó al pasar a SQL porque `ATENCION` la referenciaba pero no estaba dibujada en el DER. Es mínima (una por paciente); ajústenla si la cátedra pide más campos.
- `contrasena` en `USUARIOS`: guardar siempre el **hash**, nunca texto plano.
- Los `estado` se modelaron como texto (`'ACTIVO'`, `'PENDIENTE'`, etc.). Se pueden cambiar a `BIT` si prefieren activo/inactivo.

## Próximos pasos

- [ ] Datos de prueba (`02_inserts.sql`)
- [ ] Consultas del TP (`03_consultas.sql`)
- [ ] Revisar cardinalidades finas con la cátedra
