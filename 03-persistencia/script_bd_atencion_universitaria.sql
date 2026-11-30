-- Sistema Integral de Gestión de Atención Universitaria
-- Script para Microsoft SQL Server 2016 o superior: tablas, restricciones, datos ficticios y comprobaciones.
-- ADVERTENCIA: borra y vuelve a crear la base gestion_atencion_universitaria. Usar solo en un entorno de prueba.
USE master;
GO
DROP DATABASE IF EXISTS gestion_atencion_universitaria;
GO
CREATE DATABASE gestion_atencion_universitaria;
GO
USE gestion_atencion_universitaria;
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE rol (
    id_rol INT IDENTITY(1,1) NOT NULL,
    nombre_rol NVARCHAR(50) NOT NULL,
    PRIMARY KEY (id_rol),
    CONSTRAINT uq_rol_nombre_rol UNIQUE (nombre_rol)
);

CREATE TABLE permiso (
    id_permiso INT IDENTITY(1,1) NOT NULL,
    descripcion NVARCHAR(150) NOT NULL,
    PRIMARY KEY (id_permiso),
    CONSTRAINT uq_permiso_descripcion UNIQUE (descripcion)
);

CREATE TABLE rol_permiso (
    id_rol INT NOT NULL,
    id_permiso INT NOT NULL,
    PRIMARY KEY (id_rol, id_permiso),
    CONSTRAINT fk_rol_permiso_id_rol FOREIGN KEY (id_rol) REFERENCES rol (id_rol) ON DELETE CASCADE,
    CONSTRAINT fk_rol_permiso_id_permiso FOREIGN KEY (id_permiso) REFERENCES permiso (id_permiso) ON DELETE CASCADE
);

CREATE TABLE usuario (
    id_usuario INT IDENTITY(1,1) NOT NULL,
    id_rol INT NOT NULL,
    nombre NVARCHAR(100) NOT NULL,
    correo NVARCHAR(100) NOT NULL,
    contrasena NVARCHAR(255) NOT NULL,
    tipo_usuario NVARCHAR(30) NOT NULL CHECK (tipo_usuario IN (N'ESTUDIANTE',N'PERSONAL',N'COORDINADOR',N'ADMINISTRADOR')),
    PRIMARY KEY (id_usuario),
    CONSTRAINT uq_usuario_correo UNIQUE (correo),
    CONSTRAINT fk_usuario_id_rol FOREIGN KEY (id_rol) REFERENCES rol (id_rol) ON DELETE NO ACTION
);

CREATE TABLE estudiante (
    id_usuario INT NOT NULL,
    carnet NVARCHAR(20) NOT NULL,
    carrera NVARCHAR(100) NOT NULL,
    ciclo NVARCHAR(20) NOT NULL,
    PRIMARY KEY (id_usuario),
    CONSTRAINT uq_estudiante_carnet UNIQUE (carnet),
    CONSTRAINT fk_estudiante_id_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario) ON DELETE CASCADE
);

CREATE TABLE personal_atencion (
    id_usuario INT NOT NULL,
    codigo_empleado NVARCHAR(20) NOT NULL,
    especialidad NVARCHAR(100) NOT NULL,
    turno NVARCHAR(30) NOT NULL,
    PRIMARY KEY (id_usuario),
    CONSTRAINT uq_personal_atencion_codigo_empleado UNIQUE (codigo_empleado),
    CONSTRAINT fk_personal_atencion_id_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario) ON DELETE CASCADE
);

CREATE TABLE coordinador (
    id_usuario INT NOT NULL,
    area_asignada NVARCHAR(100) NOT NULL,
    telefono_ext NVARCHAR(15),
    PRIMARY KEY (id_usuario),
    CONSTRAINT fk_coordinador_id_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario) ON DELETE CASCADE
);

CREATE TABLE administrador (
    id_usuario INT NOT NULL,
    nivel_acceso NVARCHAR(30) NOT NULL,
    PRIMARY KEY (id_usuario),
    CONSTRAINT fk_administrador_id_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario) ON DELETE CASCADE
);

CREATE TABLE solicitud (
    id_solicitud INT IDENTITY(1,1) NOT NULL,
    id_estudiante INT NOT NULL,
    id_personal INT,
    fecha_registro DATE NOT NULL,
    descripcion NVARCHAR(MAX) NOT NULL,
    categoria NVARCHAR(50) NOT NULL,
    estado NVARCHAR(30) NOT NULL DEFAULT N'Registrada' CHECK (estado IN (N'Registrada',N'Asignada',N'Cita programada',N'En atención',N'Cerrada')),
    resultado NVARCHAR(MAX),
    fecha_cierre DATETIME2(0),
    PRIMARY KEY (id_solicitud),
    CONSTRAINT fk_solicitud_id_estudiante FOREIGN KEY (id_estudiante) REFERENCES estudiante (id_usuario) ON DELETE NO ACTION,
    CONSTRAINT fk_solicitud_id_personal FOREIGN KEY (id_personal) REFERENCES personal_atencion (id_usuario) ON DELETE NO ACTION
);

CREATE TABLE cita (
    id_cita INT IDENTITY(1,1) NOT NULL,
    id_solicitud INT NOT NULL,
    id_personal INT NOT NULL,
    fecha_hora DATETIME2(0) NOT NULL,
    modalidad NVARCHAR(30) NOT NULL CHECK (modalidad IN (N'Presencial',N'Virtual')),
    estado NVARCHAR(30) NOT NULL DEFAULT N'Programada' CHECK (estado IN (N'Programada',N'Reprogramada',N'Cancelada',N'Realizada')),
    PRIMARY KEY (id_cita),
    CONSTRAINT ck_cita_bloque CHECK (DATEPART(MINUTE, fecha_hora) IN (0, 30) AND DATEPART(SECOND, fecha_hora) = 0),
    CONSTRAINT fk_cita_id_solicitud FOREIGN KEY (id_solicitud) REFERENCES solicitud (id_solicitud) ON DELETE NO ACTION,
    CONSTRAINT fk_cita_id_personal FOREIGN KEY (id_personal) REFERENCES personal_atencion (id_usuario) ON DELETE NO ACTION
);

-- Impide dos citas vigentes del mismo responsable en el mismo horario (una cancelada libera el bloque)
CREATE UNIQUE INDEX uq_cita_personal_horario ON cita (id_personal, fecha_hora) WHERE estado <> N'Cancelada';

CREATE TABLE historial (
    id_historial INT IDENTITY(1,1) NOT NULL,
    id_solicitud INT NOT NULL,
    id_usuario INT NOT NULL,
    fecha DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),
    accion_realizada NVARCHAR(100) NOT NULL,
    observaciones NVARCHAR(MAX),
    PRIMARY KEY (id_historial),
    CONSTRAINT fk_historial_id_solicitud FOREIGN KEY (id_solicitud) REFERENCES solicitud (id_solicitud) ON DELETE NO ACTION,
    CONSTRAINT fk_historial_id_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario) ON DELETE NO ACTION
);

CREATE TABLE notificacion (
    id_notificacion INT IDENTITY(1,1) NOT NULL,
    id_usuario INT NOT NULL,
    mensaje NVARCHAR(MAX) NOT NULL,
    fecha_envio DATETIME2(0),
    leida BIT NOT NULL DEFAULT 0,
    PRIMARY KEY (id_notificacion),
    CONSTRAINT fk_notificacion_id_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario) ON DELETE NO ACTION
);
GO

-- Datos ficticios de prueba
SET IDENTITY_INSERT rol ON;
INSERT INTO rol (id_rol, nombre_rol) VALUES (1,N'Estudiante'),(2,N'Personal de atención'),(3,N'Coordinador'),(4,N'Administrador');
SET IDENTITY_INSERT rol OFF;
SET IDENTITY_INSERT permiso ON;
INSERT INTO permiso (id_permiso, descripcion) VALUES (1,N'Registrar solicitud'),(2,N'Gestionar citas'),(3,N'Asignar solicitud'),(4,N'Reabrir solicitud'),(5,N'Administrar usuarios'),(6,N'Consultar historial');
SET IDENTITY_INSERT permiso OFF;
INSERT INTO rol_permiso (id_rol, id_permiso) VALUES (1,1),(1,6),(2,2),(2,6),(3,3),(3,4),(3,6),(4,5);
SET IDENTITY_INSERT usuario ON;
INSERT INTO usuario (id_usuario, id_rol, nombre, correo, contrasena, tipo_usuario) VALUES
 (1,1,N'Estudiante de Prueba',N'estudiante@example.edu',N'HASH_FICTICIO_NO_VALIDO',N'ESTUDIANTE'),
 (2,2,N'Personal de Prueba',N'personal@example.edu',N'HASH_FICTICIO_NO_VALIDO',N'PERSONAL'),
 (3,3,N'Coordinador de Prueba',N'coordinador@example.edu',N'HASH_FICTICIO_NO_VALIDO',N'COORDINADOR'),
 (4,4,N'Administrador de Prueba',N'admin@example.edu',N'HASH_FICTICIO_NO_VALIDO',N'ADMINISTRADOR');
SET IDENTITY_INSERT usuario OFF;
INSERT INTO estudiante (id_usuario, carnet, carrera, ciclo) VALUES (1,N'PRUEBA-0001',N'Carrera de prueba',N'02-2026');
INSERT INTO personal_atencion (id_usuario, codigo_empleado, especialidad, turno) VALUES (2,N'EMP-PRUEBA',N'Trámites académicos',N'Matutino');
INSERT INTO coordinador (id_usuario, area_asignada, telefono_ext) VALUES (3,N'Área de prueba',NULL);
INSERT INTO administrador (id_usuario, nivel_acceso) VALUES (4,N'Total');
SET IDENTITY_INSERT solicitud ON;
INSERT INTO solicitud (id_solicitud, id_estudiante, id_personal, fecha_registro, descripcion, categoria, estado) VALUES
 (1,1,2,N'2026-11-28',N'Revisión de equivalencia (dato ficticio).',N'Académico',N'Cita programada');
SET IDENTITY_INSERT solicitud OFF;
SET IDENTITY_INSERT cita ON;
INSERT INTO cita (id_cita, id_solicitud, id_personal, fecha_hora, modalidad, estado) VALUES (1,1,2,N'2026-12-02T09:30:00',N'Presencial',N'Programada');
SET IDENTITY_INSERT cita OFF;
INSERT INTO historial (id_solicitud, id_usuario, fecha, accion_realizada, observaciones) VALUES
 (1,1,N'2026-11-28T10:00:00',N'Registro de solicitud',NULL),(1,3,N'2026-11-28T10:15:00',N'Asignación de responsable',NULL),(1,2,N'2026-11-28T10:30:00',N'Programación de cita',NULL);
INSERT INTO notificacion (id_usuario, mensaje) VALUES (1,N'Su solicitud 1 tiene una cita programada (dato ficticio).');
GO

-- Comprobaciones de reglas (no dejan cambios: terminan con ROLLBACK)
BEGIN TRANSACTION;
BEGIN TRY
    INSERT INTO cita (id_solicitud, id_personal, fecha_hora, modalidad) VALUES (1,2,'2026-12-02T09:30:00',N'Virtual');
    PRINT N'FALLA 1: aceptó una cita duplicada';
END TRY
BEGIN CATCH
    PRINT N'OK 1: rechazó la cita duplicada';
END CATCH;
BEGIN TRY
    INSERT INTO cita (id_solicitud, id_personal, fecha_hora, modalidad) VALUES (1,2,'2026-12-02T10:15:00',N'Virtual');
    PRINT N'FALLA 2: aceptó un horario fuera de bloque';
END TRY
BEGIN CATCH
    PRINT N'OK 2: rechazó el horario fuera de bloque';
END CATCH;
BEGIN TRY
    UPDATE cita SET estado = N'Cancelada' WHERE id_cita = 1;
    INSERT INTO cita (id_solicitud, id_personal, fecha_hora, modalidad) VALUES (1,2,'2026-12-02T09:30:00',N'Virtual');
    PRINT N'OK 3: la cita cancelada liberó el horario';
END TRY
BEGIN CATCH
    PRINT N'FALLA 3: ' + ERROR_MESSAGE();
END CATCH;
ROLLBACK TRANSACTION;
GO

-- Filas por tabla
SELECT 'rol' AS tabla, COUNT(*) AS filas FROM rol
UNION ALL SELECT 'permiso' AS tabla, COUNT(*) AS filas FROM permiso
UNION ALL SELECT 'rol_permiso' AS tabla, COUNT(*) AS filas FROM rol_permiso
UNION ALL SELECT 'usuario' AS tabla, COUNT(*) AS filas FROM usuario
UNION ALL SELECT 'estudiante' AS tabla, COUNT(*) AS filas FROM estudiante
UNION ALL SELECT 'personal_atencion' AS tabla, COUNT(*) AS filas FROM personal_atencion
UNION ALL SELECT 'coordinador' AS tabla, COUNT(*) AS filas FROM coordinador
UNION ALL SELECT 'administrador' AS tabla, COUNT(*) AS filas FROM administrador
UNION ALL SELECT 'solicitud' AS tabla, COUNT(*) AS filas FROM solicitud
UNION ALL SELECT 'cita' AS tabla, COUNT(*) AS filas FROM cita
UNION ALL SELECT 'historial' AS tabla, COUNT(*) AS filas FROM historial
UNION ALL SELECT 'notificacion' AS tabla, COUNT(*) AS filas FROM notificacion;
