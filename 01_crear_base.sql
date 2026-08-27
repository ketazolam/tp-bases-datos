/* ============================================================
   TP Bases de Datos - Sistema de Turnos Médicos
   Motor: SQL Server (T-SQL)
   Script: creación de la base y todas las tablas
   ============================================================ */

-- Crear la base (comentado por si la crean desde el Management Studio)
-- CREATE DATABASE tp_turnos_medicos;
-- GO
-- USE tp_turnos_medicos;
-- GO

/* ------------------------------------------------------------
   Orden de creación: primero las tablas sin dependencias,
   luego las que tienen FK hacia las anteriores.
   ------------------------------------------------------------ */

-- 1) ROLES
CREATE TABLE ROLES (
    id_rol       INT IDENTITY(1,1) PRIMARY KEY,
    descripcion  NVARCHAR(100)   NOT NULL,
    estado       NVARCHAR(20)    NOT NULL DEFAULT 'ACTIVO'
);
GO

-- 2) ESPECIALIDAD
CREATE TABLE ESPECIALIDAD (
    id_especialidad  INT IDENTITY(1,1) PRIMARY KEY,
    nombre           NVARCHAR(100)  NOT NULL,
    descripcion      NVARCHAR(255)  NULL
);
GO

-- 3) PERSONA  (una persona puede tener una especialidad -> profesional)
CREATE TABLE PERSONA (
    id_persona        INT IDENTITY(1,1) PRIMARY KEY,
    nombre            NVARCHAR(100)  NOT NULL,
    apellido          NVARCHAR(100)  NOT NULL,
    dni               NVARCHAR(20)   NOT NULL,
    tipo_dni          NVARCHAR(20)   NULL,
    fecha_nacimiento  DATE           NULL,
    correo            NVARCHAR(150)  NULL,
    telefono          NVARCHAR(30)   NULL,
    domicilio         NVARCHAR(200)  NULL,
    categoria         NVARCHAR(50)   NULL,          -- paciente / profesional / etc.
    id_especialidad   INT            NULL,
    CONSTRAINT FK_persona_especialidad
        FOREIGN KEY (id_especialidad) REFERENCES ESPECIALIDAD(id_especialidad)
);
GO

-- 4) HISTORIA_CLINICA  (tabla agregada: el DER la referenciaba desde ATENCION
--    pero no estaba dibujada. Mínima, una por paciente)
CREATE TABLE HISTORIA_CLINICA (
    id_historia_clinica  INT IDENTITY(1,1) PRIMARY KEY,
    id_persona_paciente  INT            NOT NULL,
    fecha_apertura       DATE           NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    observaciones        NVARCHAR(500)  NULL,
    CONSTRAINT FK_historia_paciente
        FOREIGN KEY (id_persona_paciente) REFERENCES PERSONA(id_persona)
);
GO

-- 5) USUARIOS  (login del sistema, ligado a una persona y un rol)
CREATE TABLE USUARIOS (
    id_usuarios      INT IDENTITY(1,1) PRIMARY KEY,
    id_persona       INT            NOT NULL,
    id_rol           INT            NOT NULL,
    nombre_usuarios  NVARCHAR(60)   NOT NULL,
    contrasena       NVARCHAR(255)  NOT NULL,       -- guardar HASH, nunca texto plano
    estado           NVARCHAR(20)   NOT NULL DEFAULT 'ACTIVO',
    CONSTRAINT FK_usuarios_persona
        FOREIGN KEY (id_persona) REFERENCES PERSONA(id_persona),
    CONSTRAINT FK_usuarios_rol
        FOREIGN KEY (id_rol) REFERENCES ROLES(id_rol)
);
GO

-- 6) PERMISOS
CREATE TABLE PERMISOS (
    id_permiso      INT IDENTITY(1,1) PRIMARY KEY,
    nombre_permiso  NVARCHAR(100)  NOT NULL,
    estado          NVARCHAR(20)   NOT NULL DEFAULT 'ACTIVO',
    id_usuario      INT            NULL,
    id_rol          INT            NULL,
    CONSTRAINT FK_permisos_usuario
        FOREIGN KEY (id_usuario) REFERENCES USUARIOS(id_usuarios),
    CONSTRAINT FK_permisos_rol
        FOREIGN KEY (id_rol) REFERENCES ROLES(id_rol)
);
GO

-- 7) URL  (rutas del sistema, cada una asociada a un permiso)
CREATE TABLE URL (
    id_url      INT IDENTITY(1,1) PRIMARY KEY,
    ruta        NVARCHAR(255)  NOT NULL,
    estado      NVARCHAR(20)   NOT NULL DEFAULT 'ACTIVO',
    id_permiso  INT            NULL,
    CONSTRAINT FK_url_permiso
        FOREIGN KEY (id_permiso) REFERENCES PERMISOS(id_permiso)
);
GO

-- 8) MATRICULA  (habilitación profesional de una persona)
CREATE TABLE MATRICULA (
    id_matricula   INT IDENTITY(1,1) PRIMARY KEY,
    id_persona     INT            NOT NULL,
    nro_matricula  NVARCHAR(50)   NOT NULL,
    jurisdiccion   NVARCHAR(100)  NULL,
    estado         NVARCHAR(20)   NOT NULL DEFAULT 'ACTIVO',
    CONSTRAINT FK_matricula_persona
        FOREIGN KEY (id_persona) REFERENCES PERSONA(id_persona)
);
GO

-- 9) AGENDA  (disponibilidad del profesional)
CREATE TABLE AGENDA (
    id_agenda              INT IDENTITY(1,1) PRIMARY KEY,
    id_persona_profesional INT            NOT NULL,
    dia_atencion           NVARCHAR(20)   NULL,     -- Lunes, Martes, ...
    hora_inicio            TIME           NULL,
    hora_fin               TIME           NULL,
    estado                 NVARCHAR(20)   NOT NULL DEFAULT 'ACTIVO',
    observaciones          NVARCHAR(255)  NULL,
    CONSTRAINT FK_agenda_profesional
        FOREIGN KEY (id_persona_profesional) REFERENCES PERSONA(id_persona)
);
GO

-- 10) TURNO  (turno reservado por un paciente sobre una agenda)
CREATE TABLE TURNO (
    id_turno            INT IDENTITY(1,1) PRIMARY KEY,
    id_agenda           INT            NOT NULL,
    id_persona_paciente INT            NOT NULL,
    fecha_turno         DATE           NOT NULL,
    hora_turno          TIME           NULL,
    estado              NVARCHAR(30)   NOT NULL DEFAULT 'PENDIENTE',
    observaciones       NVARCHAR(255)  NULL,
    CONSTRAINT FK_turno_agenda
        FOREIGN KEY (id_agenda) REFERENCES AGENDA(id_agenda),
    CONSTRAINT FK_turno_paciente
        FOREIGN KEY (id_persona_paciente) REFERENCES PERSONA(id_persona)
);
GO

-- 11) ATENCION  (la consulta efectiva; puede surgir de un turno)
CREATE TABLE ATENCION (
    id_atencion            INT IDENTITY(1,1) PRIMARY KEY,
    id_historia_clinica    INT            NULL,
    id_persona_profesional INT            NOT NULL,
    id_persona_paciente    INT            NOT NULL,
    fecha_atencion         DATE           NOT NULL,
    hora_atencion          TIME           NULL,
    motivo_consulta        NVARCHAR(255)  NULL,
    observaciones          NVARCHAR(500)  NULL,
    tratamiento            NVARCHAR(500)  NULL,
    diagnostico            NVARCHAR(500)  NULL,
    estudio_solicitado     NVARCHAR(500)  NULL,
    CONSTRAINT FK_atencion_historia
        FOREIGN KEY (id_historia_clinica) REFERENCES HISTORIA_CLINICA(id_historia_clinica),
    CONSTRAINT FK_atencion_profesional
        FOREIGN KEY (id_persona_profesional) REFERENCES PERSONA(id_persona),
    CONSTRAINT FK_atencion_paciente
        FOREIGN KEY (id_persona_paciente) REFERENCES PERSONA(id_persona)
);
GO

-- 12) LOGS  (bitácora de acciones de los usuarios)
CREATE TABLE LOGS (
    id_log      INT IDENTITY(1,1) PRIMARY KEY,
    id_usuario  INT            NOT NULL,
    fecha_hora  DATETIME2      NOT NULL DEFAULT SYSDATETIME(),
    accion      NVARCHAR(255)  NOT NULL,
    CONSTRAINT FK_logs_usuario
        FOREIGN KEY (id_usuario) REFERENCES USUARIOS(id_usuarios)
);
GO
