-- Sistema Integral de Gestión de Atención Universitaria
-- Script de respaldo para MySQL 8.0.16 o superior (aplica CHECK). Pendiente de ejecutar en MySQL.
-- ADVERTENCIA: la primera instrucción borra la base de datos del mismo nombre. Usar solo en un entorno de prueba.
DROP DATABASE IF EXISTS gestion_atencion_universitaria;
CREATE DATABASE gestion_atencion_universitaria CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE gestion_atencion_universitaria;

CREATE TABLE rol (
    id_rol INT NOT NULL AUTO_INCREMENT,
    nombre_rol VARCHAR(50) NOT NULL,
    PRIMARY KEY (id_rol),
    CONSTRAINT uq_rol_nombre_rol UNIQUE (nombre_rol)
) ENGINE=InnoDB;

CREATE TABLE permiso (
    id_permiso INT NOT NULL AUTO_INCREMENT,
    descripcion VARCHAR(150) NOT NULL,
    PRIMARY KEY (id_permiso),
    CONSTRAINT uq_permiso_descripcion UNIQUE (descripcion)
) ENGINE=InnoDB;

CREATE TABLE rol_permiso (
    id_rol INT NOT NULL,
    id_permiso INT NOT NULL,
    PRIMARY KEY (id_rol, id_permiso),
    CONSTRAINT fk_rol_permiso_id_rol FOREIGN KEY (id_rol) REFERENCES rol (id_rol) ON DELETE CASCADE,
    CONSTRAINT fk_rol_permiso_id_permiso FOREIGN KEY (id_permiso) REFERENCES permiso (id_permiso) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE usuario (
    id_usuario INT NOT NULL AUTO_INCREMENT,
    id_rol INT NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    correo VARCHAR(100) NOT NULL,
    contrasena VARCHAR(255) NOT NULL,
    tipo_usuario ENUM('ESTUDIANTE','PERSONAL','COORDINADOR','ADMINISTRADOR') NOT NULL,
    PRIMARY KEY (id_usuario),
    CONSTRAINT uq_usuario_correo UNIQUE (correo),
    CONSTRAINT fk_usuario_id_rol FOREIGN KEY (id_rol) REFERENCES rol (id_rol) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE estudiante (
    id_usuario INT NOT NULL,
    carnet VARCHAR(20) NOT NULL,
    carrera VARCHAR(100) NOT NULL,
    ciclo VARCHAR(20) NOT NULL,
    PRIMARY KEY (id_usuario),
    CONSTRAINT uq_estudiante_carnet UNIQUE (carnet),
    CONSTRAINT fk_estudiante_id_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE personal_atencion (
    id_usuario INT NOT NULL,
    codigo_empleado VARCHAR(20) NOT NULL,
    especialidad VARCHAR(100) NOT NULL,
    turno VARCHAR(30) NOT NULL,
    PRIMARY KEY (id_usuario),
    CONSTRAINT uq_personal_atencion_codigo_empleado UNIQUE (codigo_empleado),
    CONSTRAINT fk_personal_atencion_id_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE coordinador (
    id_usuario INT NOT NULL,
    area_asignada VARCHAR(100) NOT NULL,
    telefono_ext VARCHAR(15),
    PRIMARY KEY (id_usuario),
    CONSTRAINT fk_coordinador_id_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE administrador (
    id_usuario INT NOT NULL,
    nivel_acceso VARCHAR(30) NOT NULL,
    PRIMARY KEY (id_usuario),
    CONSTRAINT fk_administrador_id_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE solicitud (
    id_solicitud INT NOT NULL AUTO_INCREMENT,
    id_estudiante INT NOT NULL,
    id_personal INT,
    fecha_registro DATE NOT NULL,
    descripcion TEXT NOT NULL,
    categoria VARCHAR(50) NOT NULL,
    estado ENUM('Registrada','Asignada','Cita programada','En atención','Cerrada') NOT NULL DEFAULT 'Registrada',
    resultado TEXT,
    fecha_cierre DATETIME,
    PRIMARY KEY (id_solicitud),
    CONSTRAINT fk_solicitud_id_estudiante FOREIGN KEY (id_estudiante) REFERENCES estudiante (id_usuario) ON DELETE RESTRICT,
    CONSTRAINT fk_solicitud_id_personal FOREIGN KEY (id_personal) REFERENCES personal_atencion (id_usuario) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE cita (
    id_cita INT NOT NULL AUTO_INCREMENT,
    id_solicitud INT NOT NULL,
    id_personal INT NOT NULL,
    fecha_hora DATETIME NOT NULL,
    modalidad ENUM('Presencial','Virtual') NOT NULL,
    estado ENUM('Programada','Reprogramada','Cancelada','Realizada') NOT NULL DEFAULT 'Programada',
    horario_activo DATETIME GENERATED ALWAYS AS (CASE WHEN estado = 'Cancelada' THEN NULL ELSE fecha_hora END) STORED,
    PRIMARY KEY (id_cita),
    CONSTRAINT uq_cita_personal_horario UNIQUE (id_personal, horario_activo),
    CONSTRAINT ck_cita_bloque CHECK (MINUTE(fecha_hora) IN (0, 30) AND SECOND(fecha_hora) = 0),
    CONSTRAINT fk_cita_id_solicitud FOREIGN KEY (id_solicitud) REFERENCES solicitud (id_solicitud) ON DELETE RESTRICT,
    CONSTRAINT fk_cita_id_personal FOREIGN KEY (id_personal) REFERENCES personal_atencion (id_usuario) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE historial (
    id_historial INT NOT NULL AUTO_INCREMENT,
    id_solicitud INT NOT NULL,
    id_usuario INT NOT NULL,
    fecha DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    accion_realizada VARCHAR(100) NOT NULL,
    observaciones TEXT,
    PRIMARY KEY (id_historial),
    CONSTRAINT fk_historial_id_solicitud FOREIGN KEY (id_solicitud) REFERENCES solicitud (id_solicitud) ON DELETE RESTRICT,
    CONSTRAINT fk_historial_id_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE notificacion (
    id_notificacion INT NOT NULL AUTO_INCREMENT,
    id_usuario INT NOT NULL,
    mensaje TEXT NOT NULL,
    fecha_envio DATETIME,
    leida BOOLEAN NOT NULL DEFAULT FALSE,
    PRIMARY KEY (id_notificacion),
    CONSTRAINT fk_notificacion_id_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Datos ficticios de prueba
INSERT INTO rol (id_rol, nombre_rol) VALUES (1,'Estudiante'),(2,'Personal de atención'),(3,'Coordinador'),(4,'Administrador');
INSERT INTO permiso (id_permiso, descripcion) VALUES (1,'Registrar solicitud'),(2,'Gestionar citas'),(3,'Asignar solicitud'),(4,'Reabrir solicitud'),(5,'Administrar usuarios'),(6,'Consultar historial');
INSERT INTO rol_permiso (id_rol, id_permiso) VALUES (1,1),(1,6),(2,2),(2,6),(3,3),(3,4),(3,6),(4,5);
INSERT INTO usuario (id_usuario, id_rol, nombre, correo, contrasena, tipo_usuario) VALUES
 (1,1,'Estudiante de Prueba','estudiante@example.edu','HASH_FICTICIO_NO_VALIDO','ESTUDIANTE'),
 (2,2,'Personal de Prueba','personal@example.edu','HASH_FICTICIO_NO_VALIDO','PERSONAL'),
 (3,3,'Coordinador de Prueba','coordinador@example.edu','HASH_FICTICIO_NO_VALIDO','COORDINADOR'),
 (4,4,'Administrador de Prueba','admin@example.edu','HASH_FICTICIO_NO_VALIDO','ADMINISTRADOR');
INSERT INTO estudiante (id_usuario, carnet, carrera, ciclo) VALUES (1,'PRUEBA-0001','Carrera de prueba','02-2026');
INSERT INTO personal_atencion (id_usuario, codigo_empleado, especialidad, turno) VALUES (2,'EMP-PRUEBA','Trámites académicos','Matutino');
INSERT INTO coordinador (id_usuario, area_asignada, telefono_ext) VALUES (3,'Área de prueba',NULL);
INSERT INTO administrador (id_usuario, nivel_acceso) VALUES (4,'Total');
INSERT INTO solicitud (id_solicitud, id_estudiante, id_personal, fecha_registro, descripcion, categoria, estado) VALUES
 (1,1,2,'2026-11-28','Revisión de equivalencia (dato ficticio).','Académico','Cita programada');
INSERT INTO cita (id_cita, id_solicitud, id_personal, fecha_hora, modalidad, estado) VALUES (1,1,2,'2026-12-02 09:30:00','Presencial','Programada');
INSERT INTO historial (id_solicitud, id_usuario, fecha, accion_realizada, observaciones) VALUES
 (1,1,'2026-11-28 10:00:00','Registro de solicitud',NULL),(1,3,'2026-11-28 10:15:00','Asignación de responsable',NULL),(1,2,'2026-11-28 10:30:00','Programación de cita',NULL);
INSERT INTO notificacion (id_usuario, mensaje) VALUES (1,'Su solicitud 1 tiene una cita programada (dato ficticio).');
