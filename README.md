# Sistema Integral de Gestión de Atención Universitaria

Proyecto integrador de análisis y diseño con UML para la materia Lenguaje Unificado de Modelado (AYDS-I). Grupo: **Equipo 04**. Docente: **Juan José Santos Escobar**.

## Descripción y objetivo
Las solicitudes estudiantiles llegan por varios canales, se registran a mano y es difícil saber quién responde, evitar cruces de citas y generar reportes. El objetivo es analizar y diseñar un sistema que centralice las solicitudes, asigne responsables, administre citas, permita consultar estados, conserve el historial y genere información para decidir. No incluye implementación.

## Alcance
- Registro y consulta de estudiantes.
- Registro, categorización, asignación y seguimiento de solicitudes.
- Programación, modificación y cancelación de citas.
- Resultados, observaciones, cierre y reapertura autorizada.
- Usuarios, roles y permisos.
- Notificaciones de cambios relevantes.
- Reportes de solicitudes, tiempos y carga de trabajo.

**Fuera del alcance (propuesta):** Programación e implementación del sistema: el encargo es de análisis y diseño. Gestión de pagos, aranceles o facturación. Matrícula, calificaciones y expediente académico. Aplicación móvil nativa. Videollamadas propias para citas virtuales. Migración de registros históricos manuales.

## Integrantes y roles
| Rol | Integrante |
|---|---|
| Arquitecto de Software y Modelador UML | Anderson Ernesto Castillo Navarrete |
| Analista de Sistemas y Requisitos | Anthony Enrique Alvarenga Rivas |
| Analista de Procesos e Interacciones | Carlos Daniel Rivas Garcia |
| Diseñador de Datos y Persistencia | Diego Enrique Vásquez Saracay |
| Scrum Master y Coordinador | No consignado en la documentación disponible |
| Responsable de Calidad, Integración y Documentación | José Fernando Díaz del Cid |

## Herramientas
- StarUML 5, requerida por las instrucciones.
- Microsoft SQL Server 2016 o superior.
- Procesador de textos y presentaciones; GitHub.

## Índice
1. [Análisis](../proyecto-integrador-uml-Equipo04-revisado/proyecto-integrador-uml-Equipo04-main/01-analisis/README.md)
2. [Modelo UML](../proyecto-integrador-uml-Equipo04-revisado/proyecto-integrador-uml-Equipo04-main/02-modelo-uml/README.md)
3. [Persistencia](../proyecto-integrador-uml-Equipo04-revisado/proyecto-integrador-uml-Equipo04-main/03-persistencia/README.md)
4. [Scrum](../proyecto-integrador-uml-Equipo04-revisado/proyecto-integrador-uml-Equipo04-main/04-scrum/README.md)
5. [Validación](05-validacion/README.md)
6. [Presentación](../proyecto-integrador-uml-Equipo04-revisado/proyecto-integrador-uml-Equipo04-main/07-presentacion/README.md)

## Cómo abrir el modelo
Instalar StarUML, elegir **File → Open** y seleccionar `../proyecto-integrador-uml-Equipo04-revisado/proyecto-integrador-uml-Equipo04-main/02-modelo-uml/atencion-universitaria.mdj`. Los diagramas aparecen en Model Explorer.

## Modelo de datos
Doce tablas: `usuario` con cuatro subclases (`estudiante`, `personal_atencion`, `coordinador`, `administrador`); `rol`, `permiso` y `rol_permiso`; `solicitud`, `cita`, `historial` y `notificacion`. Un índice único filtrado impide dos citas vigentes del mismo responsable en el mismo bloque. Detalle en [persistencia](../proyecto-integrador-uml-Equipo04-revisado/proyecto-integrador-uml-Equipo04-main/03-persistencia/README.md).

## Propuestas aprobadas por el equipo
| Código | Propuesta |
|---|---|
| P-01 | Estados de la solicitud: Registrada → Asignada → Cita programada → En atención → Cerrada; reapertura hacia Asignada. |
| P-02 | Cada usuario tiene un rol; un permiso puede pertenecer a varios roles. |
| P-03 | La operación reabrir() pertenece a Solicitud y la ejecuta el Coordinador. |
| P-04 | El Administrador registra estudiantes; Personal de atención y Coordinador los consultan. |
| P-05 | Citas en bloques fijos de 30 minutos; la cancelada libera el bloque. |
| P-06 | Valores meta de los requisitos no funcionales (3 s, 100 usuarios, 99 %, 5 min, 4 h). |
| P-07 | Alcance fuera del sistema (lista de la sección de alcance). |
| P-08 | Clases de control añadidas (GestorSolicitudes, GestorCitas, AgendaPersonal, ServicioNotificaciones) y atributos resultado, fechaCierre; historial con usuario. |
| P-09 | Artefactos servicio-autenticacion.jar y servicio-correo.jar desplegados en ambos servidores. |

## Video
No incluido en esta entrega.

## Scrum y conclusiones
El trabajo se organiza en cinco sprints: requisitos, comportamiento, estructura, persistencia e integración, y validación. La distribución de tareas está en [Scrum](../proyecto-integrador-uml-Equipo04-revisado/proyecto-integrador-uml-Equipo04-main/04-scrum/README.md).

**Conclusiones:** El diseño centraliza la atención desde el registro de la solicitud hasta su cierre o reapertura y relaciona los requisitos funcionales con casos de uso, reglas, clases y tablas. Los roles, el historial y la restricción única de citas responden a los problemas de permisos, seguimiento y cruces de horario. La implementación y las pruebas quedan fuera del alcance.
