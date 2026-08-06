/*
============================================================
SISTEMA DE GESTIÓN DE TORNEOS DEPORTIVOS
SCRIPT DE CREACIÓN DE TABLAS
============================================================

Archivo fuente:
    sistema_torneos_db_completa.sql

Contenido:
    - Creación de esquemas.
    - Creación de 59 tablas.
    - Restricciones CHECK.
    - Columnas IDENTITY.
    - Claves primarias.
    - Claves foráneas.
    - Restricciones UNIQUE.
    - Índices.

Distribución de tablas:
    - auditoria: 6 tablas
    - catalogo: 23 tablas
    - competencia: 18 tablas
    - finanzas: 4 tablas
    - participantes: 5 tablas
    - seguridad: 3 tablas
============================================================
*/

BEGIN;

CREATE SCHEMA auditoria;

CREATE SCHEMA catalogo;

CREATE SCHEMA competencia;

CREATE SCHEMA finanzas;

CREATE SCHEMA participantes;

CREATE SCHEMA reportes;

CREATE SCHEMA seguridad;

CREATE TABLE auditoria.auditoria_dml (
    id_auditoria bigint NOT NULL,
    esquema name NOT NULL,
    tabla name NOT NULL,
    operacion character varying(10) NOT NULL,
    identificador_registro jsonb NOT NULL,
    datos_anteriores jsonb,
    datos_nuevos jsonb,
    cambios jsonb,
    columnas_modificadas text[] DEFAULT ARRAY[]::text[] NOT NULL,
    usuario_aplicacion bigint,
    usuario_postgresql name DEFAULT CURRENT_USER NOT NULL,
    usuario_sesion name DEFAULT SESSION_USER NOT NULL,
    aplicacion character varying(150),
    ip_cliente character varying(64),
    id_solicitud character varying(120),
    id_transaccion bigint DEFAULT txid_current() NOT NULL,
    pid_backend integer DEFAULT pg_backend_pid() NOT NULL,
    fecha_evento timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT ck_auditoria_dml_datos_anteriores CHECK (((datos_anteriores IS NULL) OR (jsonb_typeof(datos_anteriores) = 'object'::text))),
    CONSTRAINT ck_auditoria_dml_datos_nuevos CHECK (((datos_nuevos IS NULL) OR (jsonb_typeof(datos_nuevos) = 'object'::text))),
    CONSTRAINT ck_auditoria_dml_identificador CHECK ((jsonb_typeof(identificador_registro) = 'object'::text)),
    CONSTRAINT ck_auditoria_dml_operacion CHECK (((operacion)::text = ANY ((ARRAY['INSERT'::character varying, 'UPDATE'::character varying, 'DELETE'::character varying])::text[])))
);

ALTER TABLE auditoria.auditoria_dml ALTER COLUMN id_auditoria ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME auditoria.auditoria_dml_id_auditoria_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE auditoria.configuracion_auditoria (
    id_configuracion bigint NOT NULL,
    esquema name NOT NULL,
    tabla name NOT NULL,
    columnas_pk text[] NOT NULL,
    columnas_excluidas text[] DEFAULT ARRAY[]::text[] NOT NULL,
    auditar_insert boolean DEFAULT true NOT NULL,
    auditar_update boolean DEFAULT true NOT NULL,
    auditar_delete boolean DEFAULT true NOT NULL,
    activo boolean DEFAULT true NOT NULL,
    descripcion character varying(300),
    fecha_registro timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT ck_configuracion_auditoria_pk CHECK ((cardinality(columnas_pk) > 0))
);

ALTER TABLE auditoria.configuracion_auditoria ALTER COLUMN id_configuracion ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME auditoria.configuracion_auditoria_id_configuracion_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE auditoria.historial_entrega_premio (
    id_historial_entrega bigint NOT NULL,
    id_entrega_premio bigint NOT NULL,
    id_estado_anterior smallint,
    id_estado_nuevo smallint NOT NULL,
    operacion character varying(20) NOT NULL,
    usuario_aplicacion bigint,
    usuario_postgresql name DEFAULT CURRENT_USER NOT NULL,
    fecha_cambio timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    detalle jsonb,
    CONSTRAINT ck_historial_entrega_operacion CHECK (((operacion)::text = ANY ((ARRAY['INSERT'::character varying, 'UPDATE'::character varying])::text[])))
);

ALTER TABLE auditoria.historial_entrega_premio ALTER COLUMN id_historial_entrega ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME auditoria.historial_entrega_premio_id_historial_entrega_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE auditoria.historial_estado_inscripcion (
    id_historial_inscripcion bigint NOT NULL,
    id_inscripcion bigint NOT NULL,
    id_estado_anterior smallint,
    id_estado_nuevo smallint NOT NULL,
    operacion character varying(20) NOT NULL,
    usuario_aplicacion bigint,
    usuario_postgresql name DEFAULT CURRENT_USER NOT NULL,
    fecha_cambio timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    detalle jsonb,
    CONSTRAINT ck_historial_inscripcion_operacion CHECK (((operacion)::text = ANY ((ARRAY['INSERT'::character varying, 'UPDATE'::character varying])::text[])))
);

ALTER TABLE auditoria.historial_estado_inscripcion ALTER COLUMN id_historial_inscripcion ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME auditoria.historial_estado_inscripcion_id_historial_inscripcion_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE auditoria.historial_estado_pago (
    id_historial_pago bigint NOT NULL,
    id_pago bigint NOT NULL,
    id_estado_anterior smallint,
    id_estado_nuevo smallint NOT NULL,
    operacion character varying(20) NOT NULL,
    usuario_aplicacion bigint,
    usuario_postgresql name DEFAULT CURRENT_USER NOT NULL,
    fecha_cambio timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    detalle jsonb,
    CONSTRAINT ck_historial_pago_operacion CHECK (((operacion)::text = ANY ((ARRAY['INSERT'::character varying, 'UPDATE'::character varying])::text[])))
);

ALTER TABLE auditoria.historial_estado_pago ALTER COLUMN id_historial_pago ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME auditoria.historial_estado_pago_id_historial_pago_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE auditoria.historial_estado_partido (
    id_historial_partido bigint NOT NULL,
    id_partido bigint NOT NULL,
    id_estado_anterior smallint,
    id_estado_nuevo smallint NOT NULL,
    operacion character varying(20) NOT NULL,
    usuario_aplicacion bigint,
    usuario_postgresql name DEFAULT CURRENT_USER NOT NULL,
    fecha_cambio timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    detalle jsonb,
    CONSTRAINT ck_historial_partido_operacion CHECK (((operacion)::text = ANY ((ARRAY['INSERT'::character varying, 'UPDATE'::character varying])::text[])))
);

ALTER TABLE auditoria.historial_estado_partido ALTER COLUMN id_historial_partido ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME auditoria.historial_estado_partido_id_historial_partido_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE catalogo.condicion_equipo_partido (
    id_condicion_equipo smallint NOT NULL,
    codigo character varying(30) NOT NULL,
    nombre character varying(80) NOT NULL,
    descripcion character varying(200),
    activo boolean DEFAULT true NOT NULL,
    CONSTRAINT ck_condicion_equipo_partido_codigo CHECK (((codigo)::text = upper((codigo)::text)))
);

ALTER TABLE catalogo.condicion_equipo_partido ALTER COLUMN id_condicion_equipo ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME catalogo.condicion_equipo_partido_id_condicion_equipo_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE catalogo.conflicto_rol_torneo (
    id_conflicto bigint NOT NULL,
    id_rol_torneo_a smallint NOT NULL,
    id_rol_torneo_b smallint NOT NULL,
    motivo character varying(300) NOT NULL,
    CONSTRAINT ck_conflicto_roles_diferentes CHECK ((id_rol_torneo_a <> id_rol_torneo_b)),
    CONSTRAINT ck_conflicto_roles_orden CHECK ((id_rol_torneo_a < id_rol_torneo_b))
);

ALTER TABLE catalogo.conflicto_rol_torneo ALTER COLUMN id_conflicto ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME catalogo.conflicto_rol_torneo_id_conflicto_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE catalogo.estado_deporte (
    id_estado_deporte smallint NOT NULL,
    codigo character varying(30) NOT NULL,
    nombre character varying(80) NOT NULL,
    descripcion character varying(200),
    activo boolean DEFAULT true NOT NULL,
    CONSTRAINT ck_estado_deporte_codigo CHECK (((codigo)::text = upper((codigo)::text)))
);

ALTER TABLE catalogo.estado_deporte ALTER COLUMN id_estado_deporte ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME catalogo.estado_deporte_id_estado_deporte_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE catalogo.estado_entrega_premio (
    id_estado_entrega_premio smallint NOT NULL,
    codigo character varying(40) NOT NULL,
    nombre character varying(100) NOT NULL,
    descripcion character varying(250),
    activo boolean DEFAULT true NOT NULL,
    CONSTRAINT ck_estado_entrega_premio_codigo CHECK (((codigo)::text = upper((codigo)::text)))
);

ALTER TABLE catalogo.estado_entrega_premio ALTER COLUMN id_estado_entrega_premio ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME catalogo.estado_entrega_premio_id_estado_entrega_premio_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE catalogo.estado_equipo (
    id_estado_equipo smallint NOT NULL,
    codigo character varying(30) NOT NULL,
    nombre character varying(80) NOT NULL,
    descripcion character varying(200),
    activo boolean DEFAULT true NOT NULL,
    CONSTRAINT ck_estado_equipo_codigo CHECK (((codigo)::text = upper((codigo)::text)))
);

ALTER TABLE catalogo.estado_equipo ALTER COLUMN id_estado_equipo ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME catalogo.estado_equipo_id_estado_equipo_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE catalogo.estado_fase (
    id_estado_fase smallint NOT NULL,
    codigo character varying(40) NOT NULL,
    nombre character varying(100) NOT NULL,
    descripcion character varying(250),
    activo boolean DEFAULT true NOT NULL,
    CONSTRAINT ck_estado_fase_codigo CHECK (((codigo)::text = upper((codigo)::text)))
);

ALTER TABLE catalogo.estado_fase ALTER COLUMN id_estado_fase ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME catalogo.estado_fase_id_estado_fase_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE catalogo.estado_inscripcion (
    id_estado_inscripcion smallint NOT NULL,
    codigo character varying(40) NOT NULL,
    nombre character varying(100) NOT NULL,
    descripcion character varying(250),
    activo boolean DEFAULT true NOT NULL,
    CONSTRAINT ck_estado_inscripcion_codigo CHECK (((codigo)::text = upper((codigo)::text)))
);

ALTER TABLE catalogo.estado_inscripcion ALTER COLUMN id_estado_inscripcion ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME catalogo.estado_inscripcion_id_estado_inscripcion_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE catalogo.estado_jornada (
    id_estado_jornada smallint NOT NULL,
    codigo character varying(40) NOT NULL,
    nombre character varying(100) NOT NULL,
    descripcion character varying(250),
    activo boolean DEFAULT true NOT NULL,
    CONSTRAINT ck_estado_jornada_codigo CHECK (((codigo)::text = upper((codigo)::text)))
);

ALTER TABLE catalogo.estado_jornada ALTER COLUMN id_estado_jornada ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME catalogo.estado_jornada_id_estado_jornada_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE catalogo.estado_jugador_inscripcion (
    id_estado_jugador_inscripcion smallint NOT NULL,
    codigo character varying(40) NOT NULL,
    nombre character varying(100) NOT NULL,
    descripcion character varying(250),
    activo boolean DEFAULT true NOT NULL,
    CONSTRAINT ck_estado_jugador_inscripcion_codigo CHECK (((codigo)::text = upper((codigo)::text)))
);

ALTER TABLE catalogo.estado_jugador_inscripcion ALTER COLUMN id_estado_jugador_inscripcion ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME catalogo.estado_jugador_inscripcion_id_estado_jugador_inscripcion_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE catalogo.estado_membresia (
    id_estado_membresia smallint NOT NULL,
    codigo character varying(30) NOT NULL,
    nombre character varying(80) NOT NULL,
    descripcion character varying(200),
    activo boolean DEFAULT true NOT NULL,
    CONSTRAINT ck_estado_membresia_codigo CHECK (((codigo)::text = upper((codigo)::text)))
);

ALTER TABLE catalogo.estado_membresia ALTER COLUMN id_estado_membresia ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME catalogo.estado_membresia_id_estado_membresia_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE catalogo.estado_pago (
    id_estado_pago smallint NOT NULL,
    codigo character varying(40) NOT NULL,
    nombre character varying(100) NOT NULL,
    descripcion character varying(250),
    activo boolean DEFAULT true NOT NULL,
    CONSTRAINT ck_estado_pago_codigo CHECK (((codigo)::text = upper((codigo)::text)))
);

ALTER TABLE catalogo.estado_pago ALTER COLUMN id_estado_pago ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME catalogo.estado_pago_id_estado_pago_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE catalogo.estado_partido (
    id_estado_partido smallint NOT NULL,
    codigo character varying(40) NOT NULL,
    nombre character varying(100) NOT NULL,
    descripcion character varying(250),
    activo boolean DEFAULT true NOT NULL,
    CONSTRAINT ck_estado_partido_codigo CHECK (((codigo)::text = upper((codigo)::text)))
);

ALTER TABLE catalogo.estado_partido ALTER COLUMN id_estado_partido ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME catalogo.estado_partido_id_estado_partido_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE catalogo.estado_perfil_deportivo (
    id_estado_perfil smallint NOT NULL,
    codigo character varying(30) NOT NULL,
    nombre character varying(80) NOT NULL,
    descripcion character varying(200),
    activo boolean DEFAULT true NOT NULL,
    CONSTRAINT ck_estado_perfil_deportivo_codigo CHECK (((codigo)::text = upper((codigo)::text)))
);

ALTER TABLE catalogo.estado_perfil_deportivo ALTER COLUMN id_estado_perfil ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME catalogo.estado_perfil_deportivo_id_estado_perfil_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE catalogo.estado_torneo (
    id_estado_torneo smallint NOT NULL,
    codigo character varying(40) NOT NULL,
    nombre character varying(100) NOT NULL,
    descripcion character varying(250),
    activo boolean DEFAULT true NOT NULL,
    CONSTRAINT ck_estado_torneo_codigo CHECK (((codigo)::text = upper((codigo)::text)))
);

ALTER TABLE catalogo.estado_torneo ALTER COLUMN id_estado_torneo ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME catalogo.estado_torneo_id_estado_torneo_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE catalogo.estado_usuario (
    id_estado_usuario smallint NOT NULL,
    codigo character varying(30) NOT NULL,
    nombre character varying(80) NOT NULL,
    descripcion character varying(200),
    activo boolean DEFAULT true NOT NULL,
    CONSTRAINT ck_estado_usuario_codigo CHECK (((codigo)::text = upper((codigo)::text)))
);

ALTER TABLE catalogo.estado_usuario ALTER COLUMN id_estado_usuario ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME catalogo.estado_usuario_id_estado_usuario_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE catalogo.formato_torneo (
    id_formato_torneo smallint NOT NULL,
    codigo character varying(40) NOT NULL,
    nombre character varying(100) NOT NULL,
    descripcion character varying(250),
    activo boolean DEFAULT true NOT NULL,
    CONSTRAINT ck_formato_torneo_codigo CHECK (((codigo)::text = upper((codigo)::text)))
);

ALTER TABLE catalogo.formato_torneo ALTER COLUMN id_formato_torneo ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME catalogo.formato_torneo_id_formato_torneo_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE catalogo.metodo_pago (
    id_metodo_pago smallint NOT NULL,
    codigo character varying(40) NOT NULL,
    nombre character varying(100) NOT NULL,
    descripcion character varying(250),
    activo boolean DEFAULT true NOT NULL,
    CONSTRAINT ck_metodo_pago_codigo CHECK (((codigo)::text = upper((codigo)::text)))
);

ALTER TABLE catalogo.metodo_pago ALTER COLUMN id_metodo_pago ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME catalogo.metodo_pago_id_metodo_pago_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE catalogo.resultado_equipo_partido (
    id_resultado_equipo_partido smallint NOT NULL,
    codigo character varying(30) NOT NULL,
    nombre character varying(80) NOT NULL,
    descripcion character varying(200),
    activo boolean DEFAULT true NOT NULL,
    CONSTRAINT ck_resultado_equipo_partido_codigo CHECK (((codigo)::text = upper((codigo)::text)))
);

ALTER TABLE catalogo.resultado_equipo_partido ALTER COLUMN id_resultado_equipo_partido ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME catalogo.resultado_equipo_partido_id_resultado_equipo_partido_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE catalogo.rol_torneo (
    id_rol_torneo smallint NOT NULL,
    codigo character varying(40) NOT NULL,
    nombre character varying(100) NOT NULL,
    descripcion character varying(250),
    activo boolean DEFAULT true NOT NULL,
    CONSTRAINT ck_rol_torneo_codigo CHECK (((codigo)::text = upper((codigo)::text)))
);

ALTER TABLE catalogo.rol_torneo ALTER COLUMN id_rol_torneo ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME catalogo.rol_torneo_id_rol_torneo_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE catalogo.tipo_arbitro_partido (
    id_tipo_arbitro_partido smallint NOT NULL,
    codigo character varying(40) NOT NULL,
    nombre character varying(100) NOT NULL,
    descripcion character varying(250),
    activo boolean DEFAULT true NOT NULL,
    CONSTRAINT ck_tipo_arbitro_partido_codigo CHECK (((codigo)::text = upper((codigo)::text)))
);

ALTER TABLE catalogo.tipo_arbitro_partido ALTER COLUMN id_tipo_arbitro_partido ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME catalogo.tipo_arbitro_partido_id_tipo_arbitro_partido_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE catalogo.tipo_documento (
    id_tipo_documento smallint NOT NULL,
    codigo character varying(30) NOT NULL,
    nombre character varying(80) NOT NULL,
    descripcion character varying(200),
    activo boolean DEFAULT true NOT NULL,
    CONSTRAINT ck_tipo_documento_codigo CHECK (((codigo)::text = upper((codigo)::text))),
    CONSTRAINT ck_tipo_documento_nombre CHECK ((length(btrim((nombre)::text)) >= 2))
);

ALTER TABLE catalogo.tipo_documento ALTER COLUMN id_tipo_documento ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME catalogo.tipo_documento_id_tipo_documento_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE catalogo.tipo_fase (
    id_tipo_fase smallint NOT NULL,
    codigo character varying(40) NOT NULL,
    nombre character varying(100) NOT NULL,
    descripcion character varying(250),
    activo boolean DEFAULT true NOT NULL,
    CONSTRAINT ck_tipo_fase_codigo CHECK (((codigo)::text = upper((codigo)::text)))
);

ALTER TABLE catalogo.tipo_fase ALTER COLUMN id_tipo_fase ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME catalogo.tipo_fase_id_tipo_fase_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE catalogo.tipo_premio (
    id_tipo_premio smallint NOT NULL,
    codigo character varying(40) NOT NULL,
    nombre character varying(100) NOT NULL,
    descripcion character varying(250),
    activo boolean DEFAULT true NOT NULL,
    CONSTRAINT ck_tipo_premio_codigo CHECK (((codigo)::text = upper((codigo)::text)))
);

ALTER TABLE catalogo.tipo_premio ALTER COLUMN id_tipo_premio ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME catalogo.tipo_premio_id_tipo_premio_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE competencia.arbitro_partido (
    id_arbitro_partido bigint NOT NULL,
    id_partido bigint NOT NULL,
    id_arbitro bigint NOT NULL,
    id_tipo_arbitro_partido smallint NOT NULL,
    activo boolean DEFAULT true NOT NULL,
    asignado_por bigint NOT NULL,
    fecha_asignacion timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    fecha_fin timestamp with time zone,
    observaciones character varying(500),
    CONSTRAINT ck_arbitro_partido_activo CHECK (((activo = false) OR (fecha_fin IS NULL))),
    CONSTRAINT ck_arbitro_partido_fechas CHECK (((fecha_fin IS NULL) OR (fecha_fin >= fecha_asignacion)))
);

ALTER TABLE competencia.arbitro_partido ALTER COLUMN id_arbitro_partido ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME competencia.arbitro_partido_id_arbitro_partido_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE competencia.deporte (
    id_deporte bigint NOT NULL,
    codigo character varying(40) NOT NULL,
    nombre character varying(100) NOT NULL,
    descripcion character varying(500),
    cantidad_minima_jugadores smallint NOT NULL,
    cantidad_maxima_jugadores smallint NOT NULL,
    cantidad_titulares smallint NOT NULL,
    tipo_marcador character varying(30) NOT NULL,
    permite_empate boolean DEFAULT false NOT NULL,
    puntos_victoria smallint DEFAULT 3 NOT NULL,
    puntos_empate smallint DEFAULT 1 NOT NULL,
    puntos_derrota smallint DEFAULT 0 NOT NULL,
    id_estado_deporte smallint NOT NULL,
    fecha_registro timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT ck_deporte_cantidad_jugadores CHECK (((cantidad_minima_jugadores > 0) AND (cantidad_maxima_jugadores >= cantidad_minima_jugadores) AND (cantidad_titulares >= cantidad_minima_jugadores) AND (cantidad_titulares <= cantidad_maxima_jugadores))),
    CONSTRAINT ck_deporte_codigo CHECK (((codigo)::text = upper((codigo)::text))),
    CONSTRAINT ck_deporte_nombre CHECK ((length(btrim((nombre)::text)) >= 3)),
    CONSTRAINT ck_deporte_puntos CHECK (((puntos_victoria >= 0) AND (puntos_empate >= 0) AND (puntos_derrota >= 0))),
    CONSTRAINT ck_deporte_tipo_marcador CHECK (((tipo_marcador)::text = upper((tipo_marcador)::text)))
);

ALTER TABLE competencia.deporte ALTER COLUMN id_deporte ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME competencia.deporte_id_deporte_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE competencia.deporte_regla (
    id_deporte_regla bigint NOT NULL,
    id_deporte bigint NOT NULL,
    id_regla bigint NOT NULL,
    valor_configurado character varying(300),
    obligatorio boolean DEFAULT true NOT NULL,
    activo boolean DEFAULT true NOT NULL,
    fecha_inicio date DEFAULT CURRENT_DATE NOT NULL,
    fecha_fin date,
    CONSTRAINT ck_deporte_regla_fechas CHECK (((fecha_fin IS NULL) OR (fecha_fin >= fecha_inicio)))
);

ALTER TABLE competencia.deporte_regla ALTER COLUMN id_deporte_regla ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME competencia.deporte_regla_id_deporte_regla_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE competencia.equipo_grupo (
    id_equipo_grupo bigint NOT NULL,
    id_fase_torneo bigint NOT NULL,
    id_grupo_torneo bigint NOT NULL,
    id_inscripcion bigint NOT NULL,
    posicion_sorteo smallint,
    asignado_por bigint NOT NULL,
    fecha_asignacion timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    observaciones character varying(500),
    CONSTRAINT ck_equipo_grupo_posicion CHECK (((posicion_sorteo IS NULL) OR (posicion_sorteo > 0)))
);

ALTER TABLE competencia.equipo_grupo ALTER COLUMN id_equipo_grupo ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME competencia.equipo_grupo_id_equipo_grupo_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE competencia.fase_torneo (
    id_fase_torneo bigint NOT NULL,
    id_torneo bigint NOT NULL,
    id_tipo_fase smallint NOT NULL,
    id_estado_fase smallint NOT NULL,
    nombre character varying(120) NOT NULL,
    numero_orden smallint NOT NULL,
    cantidad_clasificados smallint,
    fecha_inicio date,
    fecha_fin date,
    descripcion character varying(500),
    CONSTRAINT ck_fase_torneo_clasificados CHECK (((cantidad_clasificados IS NULL) OR (cantidad_clasificados > 0))),
    CONSTRAINT ck_fase_torneo_fechas CHECK (((fecha_inicio IS NULL) OR (fecha_fin IS NULL) OR (fecha_fin >= fecha_inicio))),
    CONSTRAINT ck_fase_torneo_orden CHECK ((numero_orden > 0))
);

ALTER TABLE competencia.fase_torneo ALTER COLUMN id_fase_torneo ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME competencia.fase_torneo_id_fase_torneo_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE competencia.grupo_torneo (
    id_grupo_torneo bigint NOT NULL,
    id_fase_torneo bigint NOT NULL,
    codigo character varying(20) NOT NULL,
    nombre character varying(100) NOT NULL,
    cantidad_maxima_equipos smallint NOT NULL,
    cantidad_clasificados smallint NOT NULL,
    CONSTRAINT ck_grupo_torneo_cantidades CHECK (((cantidad_maxima_equipos >= 2) AND (cantidad_clasificados > 0) AND (cantidad_clasificados <= cantidad_maxima_equipos))),
    CONSTRAINT ck_grupo_torneo_codigo CHECK (((codigo)::text = upper((codigo)::text)))
);

ALTER TABLE competencia.grupo_torneo ALTER COLUMN id_grupo_torneo ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME competencia.grupo_torneo_id_grupo_torneo_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE competencia.inscripcion (
    id_inscripcion bigint NOT NULL,
    id_torneo bigint NOT NULL,
    id_equipo bigint NOT NULL,
    id_estado_inscripcion smallint NOT NULL,
    monto_requerido numeric(12,2) NOT NULL,
    moneda character(3) NOT NULL,
    fecha_inscripcion timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    fecha_actualizacion timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    registrado_por bigint NOT NULL,
    observaciones character varying(500),
    CONSTRAINT ck_inscripcion_moneda CHECK ((((moneda)::text = upper((moneda)::text)) AND (length(moneda) = 3))),
    CONSTRAINT ck_inscripcion_monto CHECK ((monto_requerido >= (0)::numeric))
);

ALTER TABLE competencia.inscripcion ALTER COLUMN id_inscripcion ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME competencia.inscripcion_id_inscripcion_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE competencia.jornada (
    id_jornada bigint NOT NULL,
    id_fase_torneo bigint NOT NULL,
    id_estado_jornada smallint NOT NULL,
    numero_jornada smallint NOT NULL,
    nombre character varying(120),
    fecha_inicio timestamp with time zone,
    fecha_fin timestamp with time zone,
    observaciones character varying(500),
    CONSTRAINT ck_jornada_fechas CHECK (((fecha_inicio IS NULL) OR (fecha_fin IS NULL) OR (fecha_fin >= fecha_inicio))),
    CONSTRAINT ck_jornada_numero CHECK ((numero_jornada > 0))
);

ALTER TABLE competencia.jornada ALTER COLUMN id_jornada ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME competencia.jornada_id_jornada_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE competencia.jugador_inscripcion (
    id_jugador_inscripcion bigint NOT NULL,
    id_inscripcion bigint NOT NULL,
    id_jugador bigint NOT NULL,
    id_jugador_equipo bigint NOT NULL,
    id_estado_jugador_inscripcion smallint NOT NULL,
    numero_camiseta smallint,
    es_capitan boolean DEFAULT false NOT NULL,
    es_delegado boolean DEFAULT false NOT NULL,
    fecha_registro timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    fecha_baja timestamp with time zone,
    registrado_por bigint NOT NULL,
    observaciones character varying(500),
    CONSTRAINT ck_jugador_inscripcion_camiseta CHECK (((numero_camiseta IS NULL) OR ((numero_camiseta >= 0) AND (numero_camiseta <= 999)))),
    CONSTRAINT ck_jugador_inscripcion_fecha_baja CHECK (((fecha_baja IS NULL) OR (fecha_baja >= fecha_registro)))
);

ALTER TABLE competencia.jugador_inscripcion ALTER COLUMN id_jugador_inscripcion ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME competencia.jugador_inscripcion_id_jugador_inscripcion_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE competencia.jugador_partido (
    id_jugador_partido bigint NOT NULL,
    id_partido bigint NOT NULL,
    id_partido_equipo bigint NOT NULL,
    id_jugador_inscripcion bigint NOT NULL,
    convocado boolean DEFAULT true NOT NULL,
    asistio boolean DEFAULT false NOT NULL,
    titular boolean DEFAULT false NOT NULL,
    minutos_jugados smallint DEFAULT 0 NOT NULL,
    puntos_anotados integer DEFAULT 0 NOT NULL,
    faltas smallint DEFAULT 0 NOT NULL,
    amonestaciones smallint DEFAULT 0 NOT NULL,
    expulsado boolean DEFAULT false NOT NULL,
    lesionado boolean DEFAULT false NOT NULL,
    calificacion numeric(4,2),
    estadisticas jsonb DEFAULT '{}'::jsonb NOT NULL,
    registrado_por bigint NOT NULL,
    fecha_registro timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    fecha_actualizacion timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    observaciones character varying(500),
    CONSTRAINT ck_jugador_partido_amonestaciones CHECK ((amonestaciones >= 0)),
    CONSTRAINT ck_jugador_partido_asistencia CHECK (((asistio = false) OR (convocado = true))),
    CONSTRAINT ck_jugador_partido_calificacion CHECK (((calificacion IS NULL) OR ((calificacion >= (0)::numeric) AND (calificacion <= (10)::numeric)))),
    CONSTRAINT ck_jugador_partido_estadisticas CHECK ((jsonb_typeof(estadisticas) = 'object'::text)),
    CONSTRAINT ck_jugador_partido_faltas CHECK ((faltas >= 0)),
    CONSTRAINT ck_jugador_partido_minutos CHECK ((minutos_jugados >= 0)),
    CONSTRAINT ck_jugador_partido_puntos CHECK ((puntos_anotados >= 0)),
    CONSTRAINT ck_jugador_partido_sin_asistencia CHECK (((asistio = true) OR ((titular = false) AND (minutos_jugados = 0) AND (puntos_anotados = 0) AND (faltas = 0) AND (amonestaciones = 0) AND (expulsado = false) AND (lesionado = false)))),
    CONSTRAINT ck_jugador_partido_titular CHECK (((titular = false) OR ((convocado = true) AND (asistio = true))))
);

ALTER TABLE competencia.jugador_partido ALTER COLUMN id_jugador_partido ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME competencia.jugador_partido_id_jugador_partido_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE competencia.lugar (
    id_lugar bigint NOT NULL,
    nombre character varying(150) NOT NULL,
    direccion character varying(250) NOT NULL,
    zona character varying(100),
    ciudad character varying(100) DEFAULT 'La Paz'::character varying NOT NULL,
    capacidad integer,
    tipo_superficie character varying(100),
    activo boolean DEFAULT true NOT NULL,
    fecha_registro timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT ck_lugar_capacidad CHECK (((capacidad IS NULL) OR (capacidad >= 0))),
    CONSTRAINT ck_lugar_direccion CHECK ((length(btrim((direccion)::text)) >= 5)),
    CONSTRAINT ck_lugar_nombre CHECK ((length(btrim((nombre)::text)) >= 3))
);

ALTER TABLE competencia.lugar ALTER COLUMN id_lugar ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME competencia.lugar_id_lugar_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE competencia.partido (
    id_partido bigint NOT NULL,
    id_jornada bigint NOT NULL,
    id_grupo_torneo bigint,
    id_lugar bigint,
    id_estado_partido smallint NOT NULL,
    codigo character varying(50) NOT NULL,
    numero_partido smallint NOT NULL,
    nombre_ronda character varying(80),
    fecha_hora_inicio timestamp with time zone,
    fecha_hora_fin timestamp with time zone,
    id_partido_siguiente bigint,
    creado_por bigint NOT NULL,
    actualizado_por bigint,
    observaciones character varying(500),
    fecha_registro timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    fecha_actualizacion timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT ck_partido_codigo CHECK (((codigo)::text = upper((codigo)::text))),
    CONSTRAINT ck_partido_fechas CHECK (((fecha_hora_inicio IS NULL) OR (fecha_hora_fin IS NULL) OR (fecha_hora_fin > fecha_hora_inicio))),
    CONSTRAINT ck_partido_numero CHECK ((numero_partido > 0)),
    CONSTRAINT ck_partido_siguiente CHECK (((id_partido_siguiente IS NULL) OR (id_partido_siguiente <> id_partido)))
);

CREATE TABLE competencia.partido_equipo (
    id_partido_equipo bigint NOT NULL,
    id_partido bigint NOT NULL,
    id_inscripcion bigint NOT NULL,
    id_condicion_equipo smallint NOT NULL,
    id_resultado_equipo_partido smallint NOT NULL,
    marcador integer,
    marcador_desempate integer,
    puntos_tabla smallint DEFAULT 0 NOT NULL,
    clasificado boolean DEFAULT false NOT NULL,
    observaciones character varying(500),
    CONSTRAINT ck_partido_equipo_desempate CHECK (((marcador_desempate IS NULL) OR (marcador_desempate >= 0))),
    CONSTRAINT ck_partido_equipo_marcador CHECK (((marcador IS NULL) OR (marcador >= 0))),
    CONSTRAINT ck_partido_equipo_puntos CHECK ((puntos_tabla >= 0))
);

ALTER TABLE competencia.partido_equipo ALTER COLUMN id_partido_equipo ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME competencia.partido_equipo_id_partido_equipo_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

ALTER TABLE competencia.partido ALTER COLUMN id_partido ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME competencia.partido_id_partido_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE competencia.regla (
    id_regla bigint NOT NULL,
    codigo character varying(50) NOT NULL,
    nombre character varying(150) NOT NULL,
    descripcion text NOT NULL,
    categoria character varying(30) NOT NULL,
    activo boolean DEFAULT true NOT NULL,
    fecha_registro timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT ck_regla_categoria CHECK (((categoria)::text = ANY ((ARRAY['GENERAL'::character varying, 'INSCRIPCION'::character varying, 'DISCIPLINA'::character varying, 'PUNTUACION'::character varying, 'SEGURIDAD'::character varying, 'PARTIDO'::character varying])::text[]))),
    CONSTRAINT ck_regla_codigo CHECK (((codigo)::text = upper((codigo)::text))),
    CONSTRAINT ck_regla_nombre CHECK ((length(btrim((nombre)::text)) >= 3))
);

ALTER TABLE competencia.regla ALTER COLUMN id_regla ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME competencia.regla_id_regla_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE competencia.resultado_torneo (
    id_resultado_torneo bigint NOT NULL,
    id_torneo bigint NOT NULL,
    id_inscripcion bigint NOT NULL,
    posicion_final smallint NOT NULL,
    partidos_jugados smallint DEFAULT 0 NOT NULL,
    partidos_ganados smallint DEFAULT 0 NOT NULL,
    partidos_empatados smallint DEFAULT 0 NOT NULL,
    partidos_perdidos smallint DEFAULT 0 NOT NULL,
    marcador_favor integer DEFAULT 0 NOT NULL,
    marcador_contra integer DEFAULT 0 NOT NULL,
    diferencia_marcador integer DEFAULT 0 NOT NULL,
    puntos integer DEFAULT 0 NOT NULL,
    generado_por bigint NOT NULL,
    fecha_generacion timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    observaciones character varying(500),
    CONSTRAINT ck_resultado_torneo_marcadores CHECK (((marcador_favor >= 0) AND (marcador_contra >= 0))),
    CONSTRAINT ck_resultado_torneo_partidos CHECK (((partidos_jugados >= 0) AND (partidos_ganados >= 0) AND (partidos_empatados >= 0) AND (partidos_perdidos >= 0) AND (partidos_jugados = ((partidos_ganados + partidos_empatados) + partidos_perdidos)))),
    CONSTRAINT ck_resultado_torneo_posicion CHECK ((posicion_final > 0)),
    CONSTRAINT ck_resultado_torneo_puntos CHECK ((puntos >= 0))
);

ALTER TABLE competencia.resultado_torneo ALTER COLUMN id_resultado_torneo ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME competencia.resultado_torneo_id_resultado_torneo_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE competencia.torneo (
    id_torneo bigint NOT NULL,
    id_deporte bigint NOT NULL,
    id_formato_torneo smallint NOT NULL,
    id_estado_torneo smallint NOT NULL,
    codigo character varying(40) NOT NULL,
    nombre character varying(150) NOT NULL,
    edicion character varying(50),
    categoria character varying(100),
    rama character varying(20) DEFAULT 'ABIERTO'::character varying NOT NULL,
    fecha_inicio_inscripcion date NOT NULL,
    fecha_fin_inscripcion date NOT NULL,
    fecha_inicio_torneo date NOT NULL,
    fecha_fin_torneo date NOT NULL,
    cantidad_maxima_equipos smallint NOT NULL,
    cantidad_minima_jugadores smallint NOT NULL,
    cantidad_maxima_jugadores smallint NOT NULL,
    costo_inscripcion numeric(12,2) DEFAULT 0 NOT NULL,
    moneda character(3) DEFAULT 'BOB'::bpchar NOT NULL,
    permite_empate boolean DEFAULT false NOT NULL,
    descripcion text,
    creado_por bigint NOT NULL,
    fecha_registro timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    fecha_actualizacion timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT ck_torneo_cantidad_equipos CHECK ((cantidad_maxima_equipos >= 2)),
    CONSTRAINT ck_torneo_cantidad_jugadores CHECK (((cantidad_minima_jugadores > 0) AND (cantidad_maxima_jugadores >= cantidad_minima_jugadores))),
    CONSTRAINT ck_torneo_codigo CHECK (((codigo)::text = upper((codigo)::text))),
    CONSTRAINT ck_torneo_costo CHECK ((costo_inscripcion >= (0)::numeric)),
    CONSTRAINT ck_torneo_fechas CHECK (((fecha_inicio_inscripcion <= fecha_fin_inscripcion) AND (fecha_fin_inscripcion <= fecha_inicio_torneo) AND (fecha_inicio_torneo <= fecha_fin_torneo))),
    CONSTRAINT ck_torneo_moneda CHECK (((moneda)::text = upper((moneda)::text))),
    CONSTRAINT ck_torneo_nombre CHECK ((length(btrim((nombre)::text)) >= 4)),
    CONSTRAINT ck_torneo_rama CHECK (((rama)::text = ANY ((ARRAY['MASCULINO'::character varying, 'FEMENINO'::character varying, 'MIXTO'::character varying, 'ABIERTO'::character varying])::text[])))
);

ALTER TABLE competencia.torneo ALTER COLUMN id_torneo ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME competencia.torneo_id_torneo_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE competencia.torneo_regla (
    id_torneo_regla bigint NOT NULL,
    id_torneo bigint NOT NULL,
    id_regla bigint NOT NULL,
    valor_configurado character varying(300),
    obligatorio boolean DEFAULT true NOT NULL,
    activo boolean DEFAULT true NOT NULL,
    fecha_registro timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);

ALTER TABLE competencia.torneo_regla ALTER COLUMN id_torneo_regla ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME competencia.torneo_regla_id_torneo_regla_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE competencia.usuario_torneo_rol (
    id_usuario_torneo_rol bigint NOT NULL,
    id_torneo bigint NOT NULL,
    id_usuario bigint NOT NULL,
    id_rol_torneo smallint NOT NULL,
    fecha_asignacion timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    fecha_fin timestamp with time zone,
    activo boolean DEFAULT true NOT NULL,
    asignado_por bigint,
    CONSTRAINT ck_usuario_torneo_rol_activo CHECK (((activo = false) OR (fecha_fin IS NULL))),
    CONSTRAINT ck_usuario_torneo_rol_fechas CHECK (((fecha_fin IS NULL) OR (fecha_fin >= fecha_asignacion)))
);

ALTER TABLE competencia.usuario_torneo_rol ALTER COLUMN id_usuario_torneo_rol ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME competencia.usuario_torneo_rol_id_usuario_torneo_rol_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE finanzas.entrega_premio (
    id_entrega_premio bigint NOT NULL,
    id_torneo_premio bigint NOT NULL,
    id_resultado_torneo bigint NOT NULL,
    id_estado_entrega_premio smallint NOT NULL,
    autorizado_por bigint,
    entregado_por bigint,
    fecha_autorizacion timestamp with time zone,
    fecha_entrega timestamp with time zone,
    fecha_registro timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    fecha_actualizacion timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    observaciones character varying(500),
    CONSTRAINT ck_entrega_premio_autorizacion CHECK ((((autorizado_por IS NULL) AND (fecha_autorizacion IS NULL)) OR ((autorizado_por IS NOT NULL) AND (fecha_autorizacion IS NOT NULL)))),
    CONSTRAINT ck_entrega_premio_entrega CHECK ((((entregado_por IS NULL) AND (fecha_entrega IS NULL)) OR ((entregado_por IS NOT NULL) AND (fecha_entrega IS NOT NULL))))
);

ALTER TABLE finanzas.entrega_premio ALTER COLUMN id_entrega_premio ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME finanzas.entrega_premio_id_entrega_premio_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE finanzas.pago (
    id_pago bigint NOT NULL,
    id_inscripcion bigint NOT NULL,
    id_metodo_pago smallint NOT NULL,
    id_estado_pago smallint NOT NULL,
    monto numeric(12,2) NOT NULL,
    moneda character(3) NOT NULL,
    referencia character varying(120),
    comprobante_url character varying(500),
    fecha_pago timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    fecha_verificacion timestamp with time zone,
    registrado_por bigint NOT NULL,
    verificado_por bigint,
    observaciones character varying(500),
    fecha_registro timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    fecha_actualizacion timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT ck_pago_moneda CHECK ((((moneda)::text = upper((moneda)::text)) AND (length(moneda) = 3))),
    CONSTRAINT ck_pago_monto CHECK ((monto > (0)::numeric)),
    CONSTRAINT ck_pago_verificacion CHECK ((((verificado_por IS NULL) AND (fecha_verificacion IS NULL)) OR ((verificado_por IS NOT NULL) AND (fecha_verificacion IS NOT NULL))))
);

ALTER TABLE finanzas.pago ALTER COLUMN id_pago ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME finanzas.pago_id_pago_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE finanzas.premio (
    id_premio bigint NOT NULL,
    id_tipo_premio smallint NOT NULL,
    codigo character varying(50) NOT NULL,
    nombre character varying(150) NOT NULL,
    descripcion character varying(500),
    activo boolean DEFAULT true NOT NULL,
    fecha_registro timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT ck_premio_codigo CHECK (((codigo)::text = upper((codigo)::text))),
    CONSTRAINT ck_premio_nombre CHECK ((length(btrim((nombre)::text)) >= 3))
);

ALTER TABLE finanzas.premio ALTER COLUMN id_premio ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME finanzas.premio_id_premio_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE finanzas.torneo_premio (
    id_torneo_premio bigint NOT NULL,
    id_torneo bigint NOT NULL,
    id_premio bigint NOT NULL,
    posicion_objetivo smallint NOT NULL,
    valor_economico numeric(12,2) DEFAULT 0 NOT NULL,
    moneda character(3) DEFAULT 'BOB'::bpchar NOT NULL,
    descripcion_entrega character varying(500),
    registrado_por bigint NOT NULL,
    fecha_registro timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT ck_torneo_premio_moneda CHECK ((((moneda)::text = upper((moneda)::text)) AND (length(moneda) = 3))),
    CONSTRAINT ck_torneo_premio_posicion CHECK ((posicion_objetivo > 0)),
    CONSTRAINT ck_torneo_premio_valor CHECK ((valor_economico >= (0)::numeric))
);

ALTER TABLE finanzas.torneo_premio ALTER COLUMN id_torneo_premio ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME finanzas.torneo_premio_id_torneo_premio_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE participantes.arbitro (
    id_usuario bigint NOT NULL,
    numero_licencia character varying(50),
    nivel character varying(50),
    anios_experiencia smallint DEFAULT 0 NOT NULL,
    id_estado_perfil smallint NOT NULL,
    fecha_registro timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    observaciones character varying(500),
    CONSTRAINT ck_arbitro_anios_experiencia CHECK ((anios_experiencia >= 0))
);

CREATE TABLE participantes.equipo (
    id_equipo bigint NOT NULL,
    nombre character varying(120) NOT NULL,
    sigla character varying(15),
    fecha_fundacion date,
    descripcion character varying(500),
    logo_url character varying(500),
    id_estado_equipo smallint NOT NULL,
    creado_por bigint,
    fecha_registro timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    fecha_actualizacion timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT ck_equipo_fecha_fundacion CHECK (((fecha_fundacion IS NULL) OR (fecha_fundacion >= '1900-01-01'::date))),
    CONSTRAINT ck_equipo_nombre CHECK ((length(btrim((nombre)::text)) >= 3)),
    CONSTRAINT ck_equipo_sigla CHECK (((sigla IS NULL) OR (((length(btrim((sigla)::text)) >= 2) AND (length(btrim((sigla)::text)) <= 15)) AND ((sigla)::text = upper((sigla)::text)))))
);

ALTER TABLE participantes.equipo ALTER COLUMN id_equipo ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME participantes.equipo_id_equipo_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE participantes.jugador (
    id_usuario bigint NOT NULL,
    alias_deportivo character varying(80),
    id_estado_perfil smallint NOT NULL,
    fecha_registro timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    observaciones character varying(500),
    CONSTRAINT ck_jugador_alias CHECK (((alias_deportivo IS NULL) OR (length(btrim((alias_deportivo)::text)) >= 2)))
);

CREATE TABLE participantes.jugador_equipo (
    id_jugador_equipo bigint NOT NULL,
    id_jugador bigint NOT NULL,
    id_equipo bigint NOT NULL,
    fecha_inicio date DEFAULT CURRENT_DATE NOT NULL,
    fecha_fin date,
    numero_camiseta smallint,
    posicion character varying(80),
    es_delegado boolean DEFAULT false NOT NULL,
    id_estado_membresia smallint NOT NULL,
    registrado_por bigint,
    fecha_registro timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    observaciones character varying(500),
    CONSTRAINT ck_jugador_equipo_camiseta CHECK (((numero_camiseta IS NULL) OR ((numero_camiseta >= 0) AND (numero_camiseta <= 999)))),
    CONSTRAINT ck_jugador_equipo_fechas CHECK (((fecha_fin IS NULL) OR (fecha_fin >= fecha_inicio)))
);

ALTER TABLE participantes.jugador_equipo ALTER COLUMN id_jugador_equipo ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME participantes.jugador_equipo_id_jugador_equipo_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE participantes.organizador (
    id_usuario bigint NOT NULL,
    institucion character varying(150),
    cargo character varying(100),
    anios_experiencia smallint DEFAULT 0 NOT NULL,
    id_estado_perfil smallint NOT NULL,
    fecha_registro timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    observaciones character varying(500),
    CONSTRAINT ck_organizador_anios_experiencia CHECK ((anios_experiencia >= 0))
);

CREATE TABLE seguridad.usuario (
    id_usuario bigint NOT NULL,
    id_tipo_documento smallint NOT NULL,
    numero_documento character varying(30) NOT NULL,
    nombres character varying(100) NOT NULL,
    apellido_paterno character varying(80),
    apellido_materno character varying(80),
    fecha_nacimiento date NOT NULL,
    sexo character(1),
    correo character varying(150) NOT NULL,
    telefono character varying(20),
    direccion character varying(200),
    zona character varying(100),
    contrasenia_hash character varying(255) NOT NULL,
    id_estado_usuario smallint NOT NULL,
    intentos_fallidos smallint DEFAULT 0 NOT NULL,
    ultimo_acceso timestamp with time zone,
    fecha_registro timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    fecha_actualizacion timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT ck_usuario_contrasenia_hash CHECK ((length(btrim((contrasenia_hash)::text)) >= 20)),
    CONSTRAINT ck_usuario_correo CHECK (((correo)::text ~* '^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$'::text)),
    CONSTRAINT ck_usuario_fecha_nacimiento CHECK ((fecha_nacimiento >= '1900-01-01'::date)),
    CONSTRAINT ck_usuario_intentos_fallidos CHECK ((intentos_fallidos >= 0)),
    CONSTRAINT ck_usuario_nombres CHECK ((length(btrim((nombres)::text)) >= 2)),
    CONSTRAINT ck_usuario_numero_documento CHECK ((length(btrim((numero_documento)::text)) >= 4)),
    CONSTRAINT ck_usuario_sexo CHECK (((sexo IS NULL) OR (sexo = ANY (ARRAY['M'::bpchar, 'F'::bpchar, 'O'::bpchar, 'N'::bpchar])))),
    CONSTRAINT ck_usuario_telefono CHECK (((telefono IS NULL) OR ((telefono)::text ~ '^\+?[0-9]{7,15}$'::text)))
);

CREATE TABLE seguridad.rol (
    id_rol smallint NOT NULL,
    codigo character varying(40) NOT NULL,
    nombre character varying(80) NOT NULL,
    descripcion character varying(250),
    activo boolean DEFAULT true NOT NULL,
    CONSTRAINT ck_rol_codigo CHECK (((codigo)::text = upper((codigo)::text))),
    CONSTRAINT ck_rol_nombre CHECK ((length(btrim((nombre)::text)) >= 2))
);

CREATE TABLE seguridad.usuario_rol (
    id_usuario_rol bigint NOT NULL,
    id_usuario bigint NOT NULL,
    id_rol smallint NOT NULL,
    fecha_inicio date DEFAULT CURRENT_DATE NOT NULL,
    fecha_fin date,
    activo boolean DEFAULT true NOT NULL,
    asignado_por bigint,
    fecha_asignacion timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT ck_usuario_rol_activo_fechas CHECK (((activo = false) OR (fecha_fin IS NULL))),
    CONSTRAINT ck_usuario_rol_fechas CHECK (((fecha_fin IS NULL) OR (fecha_fin >= fecha_inicio)))
);

ALTER TABLE seguridad.rol ALTER COLUMN id_rol ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME seguridad.rol_id_rol_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

ALTER TABLE seguridad.usuario ALTER COLUMN id_usuario ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME seguridad.usuario_id_usuario_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

ALTER TABLE seguridad.usuario_rol ALTER COLUMN id_usuario_rol ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME seguridad.usuario_rol_id_usuario_rol_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

ALTER TABLE ONLY auditoria.auditoria_dml
    ADD CONSTRAINT pk_auditoria_dml PRIMARY KEY (id_auditoria);

ALTER TABLE ONLY auditoria.configuracion_auditoria
    ADD CONSTRAINT pk_configuracion_auditoria PRIMARY KEY (id_configuracion);

ALTER TABLE ONLY auditoria.historial_entrega_premio
    ADD CONSTRAINT pk_historial_entrega_premio PRIMARY KEY (id_historial_entrega);

ALTER TABLE ONLY auditoria.historial_estado_inscripcion
    ADD CONSTRAINT pk_historial_estado_inscripcion PRIMARY KEY (id_historial_inscripcion);

ALTER TABLE ONLY auditoria.historial_estado_pago
    ADD CONSTRAINT pk_historial_estado_pago PRIMARY KEY (id_historial_pago);

ALTER TABLE ONLY auditoria.historial_estado_partido
    ADD CONSTRAINT pk_historial_estado_partido PRIMARY KEY (id_historial_partido);

ALTER TABLE ONLY auditoria.configuracion_auditoria
    ADD CONSTRAINT uq_configuracion_auditoria_tabla UNIQUE (esquema, tabla);

ALTER TABLE ONLY catalogo.condicion_equipo_partido
    ADD CONSTRAINT pk_condicion_equipo_partido PRIMARY KEY (id_condicion_equipo);

ALTER TABLE ONLY catalogo.conflicto_rol_torneo
    ADD CONSTRAINT pk_conflicto_rol_torneo PRIMARY KEY (id_conflicto);

ALTER TABLE ONLY catalogo.estado_deporte
    ADD CONSTRAINT pk_estado_deporte PRIMARY KEY (id_estado_deporte);

ALTER TABLE ONLY catalogo.estado_entrega_premio
    ADD CONSTRAINT pk_estado_entrega_premio PRIMARY KEY (id_estado_entrega_premio);

ALTER TABLE ONLY catalogo.estado_equipo
    ADD CONSTRAINT pk_estado_equipo PRIMARY KEY (id_estado_equipo);

ALTER TABLE ONLY catalogo.estado_fase
    ADD CONSTRAINT pk_estado_fase PRIMARY KEY (id_estado_fase);

ALTER TABLE ONLY catalogo.estado_inscripcion
    ADD CONSTRAINT pk_estado_inscripcion PRIMARY KEY (id_estado_inscripcion);

ALTER TABLE ONLY catalogo.estado_jornada
    ADD CONSTRAINT pk_estado_jornada PRIMARY KEY (id_estado_jornada);

ALTER TABLE ONLY catalogo.estado_jugador_inscripcion
    ADD CONSTRAINT pk_estado_jugador_inscripcion PRIMARY KEY (id_estado_jugador_inscripcion);

ALTER TABLE ONLY catalogo.estado_membresia
    ADD CONSTRAINT pk_estado_membresia PRIMARY KEY (id_estado_membresia);

ALTER TABLE ONLY catalogo.estado_pago
    ADD CONSTRAINT pk_estado_pago PRIMARY KEY (id_estado_pago);

ALTER TABLE ONLY catalogo.estado_partido
    ADD CONSTRAINT pk_estado_partido PRIMARY KEY (id_estado_partido);

ALTER TABLE ONLY catalogo.estado_perfil_deportivo
    ADD CONSTRAINT pk_estado_perfil_deportivo PRIMARY KEY (id_estado_perfil);

ALTER TABLE ONLY catalogo.estado_torneo
    ADD CONSTRAINT pk_estado_torneo PRIMARY KEY (id_estado_torneo);

ALTER TABLE ONLY catalogo.estado_usuario
    ADD CONSTRAINT pk_estado_usuario PRIMARY KEY (id_estado_usuario);

ALTER TABLE ONLY catalogo.formato_torneo
    ADD CONSTRAINT pk_formato_torneo PRIMARY KEY (id_formato_torneo);

ALTER TABLE ONLY catalogo.metodo_pago
    ADD CONSTRAINT pk_metodo_pago PRIMARY KEY (id_metodo_pago);

ALTER TABLE ONLY catalogo.resultado_equipo_partido
    ADD CONSTRAINT pk_resultado_equipo_partido PRIMARY KEY (id_resultado_equipo_partido);

ALTER TABLE ONLY catalogo.rol_torneo
    ADD CONSTRAINT pk_rol_torneo PRIMARY KEY (id_rol_torneo);

ALTER TABLE ONLY catalogo.tipo_arbitro_partido
    ADD CONSTRAINT pk_tipo_arbitro_partido PRIMARY KEY (id_tipo_arbitro_partido);

ALTER TABLE ONLY catalogo.tipo_documento
    ADD CONSTRAINT pk_tipo_documento PRIMARY KEY (id_tipo_documento);

ALTER TABLE ONLY catalogo.tipo_fase
    ADD CONSTRAINT pk_tipo_fase PRIMARY KEY (id_tipo_fase);

ALTER TABLE ONLY catalogo.tipo_premio
    ADD CONSTRAINT pk_tipo_premio PRIMARY KEY (id_tipo_premio);

ALTER TABLE ONLY catalogo.condicion_equipo_partido
    ADD CONSTRAINT uq_condicion_equipo_partido_codigo UNIQUE (codigo);

ALTER TABLE ONLY catalogo.conflicto_rol_torneo
    ADD CONSTRAINT uq_conflicto_rol_torneo UNIQUE (id_rol_torneo_a, id_rol_torneo_b);

ALTER TABLE ONLY catalogo.estado_deporte
    ADD CONSTRAINT uq_estado_deporte_codigo UNIQUE (codigo);

ALTER TABLE ONLY catalogo.estado_entrega_premio
    ADD CONSTRAINT uq_estado_entrega_premio_codigo UNIQUE (codigo);

ALTER TABLE ONLY catalogo.estado_equipo
    ADD CONSTRAINT uq_estado_equipo_codigo UNIQUE (codigo);

ALTER TABLE ONLY catalogo.estado_fase
    ADD CONSTRAINT uq_estado_fase_codigo UNIQUE (codigo);

ALTER TABLE ONLY catalogo.estado_inscripcion
    ADD CONSTRAINT uq_estado_inscripcion_codigo UNIQUE (codigo);

ALTER TABLE ONLY catalogo.estado_jornada
    ADD CONSTRAINT uq_estado_jornada_codigo UNIQUE (codigo);

ALTER TABLE ONLY catalogo.estado_jugador_inscripcion
    ADD CONSTRAINT uq_estado_jugador_inscripcion_codigo UNIQUE (codigo);

ALTER TABLE ONLY catalogo.estado_membresia
    ADD CONSTRAINT uq_estado_membresia_codigo UNIQUE (codigo);

ALTER TABLE ONLY catalogo.estado_pago
    ADD CONSTRAINT uq_estado_pago_codigo UNIQUE (codigo);

ALTER TABLE ONLY catalogo.estado_partido
    ADD CONSTRAINT uq_estado_partido_codigo UNIQUE (codigo);

ALTER TABLE ONLY catalogo.estado_perfil_deportivo
    ADD CONSTRAINT uq_estado_perfil_deportivo_codigo UNIQUE (codigo);

ALTER TABLE ONLY catalogo.estado_torneo
    ADD CONSTRAINT uq_estado_torneo_codigo UNIQUE (codigo);

ALTER TABLE ONLY catalogo.estado_usuario
    ADD CONSTRAINT uq_estado_usuario_codigo UNIQUE (codigo);

ALTER TABLE ONLY catalogo.formato_torneo
    ADD CONSTRAINT uq_formato_torneo_codigo UNIQUE (codigo);

ALTER TABLE ONLY catalogo.metodo_pago
    ADD CONSTRAINT uq_metodo_pago_codigo UNIQUE (codigo);

ALTER TABLE ONLY catalogo.resultado_equipo_partido
    ADD CONSTRAINT uq_resultado_equipo_partido_codigo UNIQUE (codigo);

ALTER TABLE ONLY catalogo.rol_torneo
    ADD CONSTRAINT uq_rol_torneo_codigo UNIQUE (codigo);

ALTER TABLE ONLY catalogo.tipo_arbitro_partido
    ADD CONSTRAINT uq_tipo_arbitro_partido_codigo UNIQUE (codigo);

ALTER TABLE ONLY catalogo.tipo_documento
    ADD CONSTRAINT uq_tipo_documento_codigo UNIQUE (codigo);

ALTER TABLE ONLY catalogo.tipo_fase
    ADD CONSTRAINT uq_tipo_fase_codigo UNIQUE (codigo);

ALTER TABLE ONLY catalogo.tipo_premio
    ADD CONSTRAINT uq_tipo_premio_codigo UNIQUE (codigo);

ALTER TABLE ONLY competencia.arbitro_partido
    ADD CONSTRAINT pk_arbitro_partido PRIMARY KEY (id_arbitro_partido);

ALTER TABLE ONLY competencia.deporte
    ADD CONSTRAINT pk_deporte PRIMARY KEY (id_deporte);

ALTER TABLE ONLY competencia.deporte_regla
    ADD CONSTRAINT pk_deporte_regla PRIMARY KEY (id_deporte_regla);

ALTER TABLE ONLY competencia.equipo_grupo
    ADD CONSTRAINT pk_equipo_grupo PRIMARY KEY (id_equipo_grupo);

ALTER TABLE ONLY competencia.fase_torneo
    ADD CONSTRAINT pk_fase_torneo PRIMARY KEY (id_fase_torneo);

ALTER TABLE ONLY competencia.grupo_torneo
    ADD CONSTRAINT pk_grupo_torneo PRIMARY KEY (id_grupo_torneo);

ALTER TABLE ONLY competencia.inscripcion
    ADD CONSTRAINT pk_inscripcion PRIMARY KEY (id_inscripcion);

ALTER TABLE ONLY competencia.jornada
    ADD CONSTRAINT pk_jornada PRIMARY KEY (id_jornada);

ALTER TABLE ONLY competencia.jugador_inscripcion
    ADD CONSTRAINT pk_jugador_inscripcion PRIMARY KEY (id_jugador_inscripcion);

ALTER TABLE ONLY competencia.jugador_partido
    ADD CONSTRAINT pk_jugador_partido PRIMARY KEY (id_jugador_partido);

ALTER TABLE ONLY competencia.lugar
    ADD CONSTRAINT pk_lugar PRIMARY KEY (id_lugar);

ALTER TABLE ONLY competencia.partido
    ADD CONSTRAINT pk_partido PRIMARY KEY (id_partido);

ALTER TABLE ONLY competencia.partido_equipo
    ADD CONSTRAINT pk_partido_equipo PRIMARY KEY (id_partido_equipo);

ALTER TABLE ONLY competencia.regla
    ADD CONSTRAINT pk_regla PRIMARY KEY (id_regla);

ALTER TABLE ONLY competencia.resultado_torneo
    ADD CONSTRAINT pk_resultado_torneo PRIMARY KEY (id_resultado_torneo);

ALTER TABLE ONLY competencia.torneo
    ADD CONSTRAINT pk_torneo PRIMARY KEY (id_torneo);

ALTER TABLE ONLY competencia.torneo_regla
    ADD CONSTRAINT pk_torneo_regla PRIMARY KEY (id_torneo_regla);

ALTER TABLE ONLY competencia.usuario_torneo_rol
    ADD CONSTRAINT pk_usuario_torneo_rol PRIMARY KEY (id_usuario_torneo_rol);

ALTER TABLE ONLY competencia.deporte
    ADD CONSTRAINT uq_deporte_codigo UNIQUE (codigo);

ALTER TABLE ONLY competencia.equipo_grupo
    ADD CONSTRAINT uq_equipo_grupo_fase_inscripcion UNIQUE (id_fase_torneo, id_inscripcion);

ALTER TABLE ONLY competencia.equipo_grupo
    ADD CONSTRAINT uq_equipo_grupo_grupo_inscripcion UNIQUE (id_grupo_torneo, id_inscripcion);

ALTER TABLE ONLY competencia.fase_torneo
    ADD CONSTRAINT uq_fase_torneo_nombre UNIQUE (id_torneo, nombre);

ALTER TABLE ONLY competencia.fase_torneo
    ADD CONSTRAINT uq_fase_torneo_orden UNIQUE (id_torneo, numero_orden);

ALTER TABLE ONLY competencia.grupo_torneo
    ADD CONSTRAINT uq_grupo_torneo_codigo UNIQUE (id_fase_torneo, codigo);

ALTER TABLE ONLY competencia.grupo_torneo
    ADD CONSTRAINT uq_grupo_torneo_nombre UNIQUE (id_fase_torneo, nombre);

ALTER TABLE ONLY competencia.inscripcion
    ADD CONSTRAINT uq_inscripcion_torneo_equipo UNIQUE (id_torneo, id_equipo);

ALTER TABLE ONLY competencia.jornada
    ADD CONSTRAINT uq_jornada_numero UNIQUE (id_fase_torneo, numero_jornada);

ALTER TABLE ONLY competencia.jugador_inscripcion
    ADD CONSTRAINT uq_jugador_inscripcion UNIQUE (id_inscripcion, id_jugador);

ALTER TABLE ONLY competencia.jugador_partido
    ADD CONSTRAINT uq_jugador_partido UNIQUE (id_partido, id_jugador_inscripcion);

ALTER TABLE ONLY competencia.partido
    ADD CONSTRAINT uq_partido_codigo UNIQUE (codigo);

ALTER TABLE ONLY competencia.partido_equipo
    ADD CONSTRAINT uq_partido_condicion UNIQUE (id_partido, id_condicion_equipo);

ALTER TABLE ONLY competencia.partido_equipo
    ADD CONSTRAINT uq_partido_equipo UNIQUE (id_partido, id_inscripcion);

ALTER TABLE ONLY competencia.partido
    ADD CONSTRAINT uq_partido_jornada_numero UNIQUE (id_jornada, numero_partido);

ALTER TABLE ONLY competencia.regla
    ADD CONSTRAINT uq_regla_codigo UNIQUE (codigo);

ALTER TABLE ONLY competencia.resultado_torneo
    ADD CONSTRAINT uq_resultado_torneo_inscripcion UNIQUE (id_torneo, id_inscripcion);

ALTER TABLE ONLY competencia.resultado_torneo
    ADD CONSTRAINT uq_resultado_torneo_posicion UNIQUE (id_torneo, posicion_final);

ALTER TABLE ONLY competencia.torneo
    ADD CONSTRAINT uq_torneo_codigo UNIQUE (codigo);

ALTER TABLE ONLY competencia.torneo_regla
    ADD CONSTRAINT uq_torneo_regla UNIQUE (id_torneo, id_regla);

ALTER TABLE ONLY finanzas.entrega_premio
    ADD CONSTRAINT pk_entrega_premio PRIMARY KEY (id_entrega_premio);

ALTER TABLE ONLY finanzas.pago
    ADD CONSTRAINT pk_pago PRIMARY KEY (id_pago);

ALTER TABLE ONLY finanzas.premio
    ADD CONSTRAINT pk_premio PRIMARY KEY (id_premio);

ALTER TABLE ONLY finanzas.torneo_premio
    ADD CONSTRAINT pk_torneo_premio PRIMARY KEY (id_torneo_premio);

ALTER TABLE ONLY finanzas.entrega_premio
    ADD CONSTRAINT uq_entrega_premio_torneo_premio UNIQUE (id_torneo_premio);

ALTER TABLE ONLY finanzas.premio
    ADD CONSTRAINT uq_premio_codigo UNIQUE (codigo);

ALTER TABLE ONLY finanzas.torneo_premio
    ADD CONSTRAINT uq_torneo_premio UNIQUE (id_torneo, id_premio, posicion_objetivo);

ALTER TABLE ONLY participantes.arbitro
    ADD CONSTRAINT pk_arbitro PRIMARY KEY (id_usuario);

ALTER TABLE ONLY participantes.equipo
    ADD CONSTRAINT pk_equipo PRIMARY KEY (id_equipo);

ALTER TABLE ONLY participantes.jugador
    ADD CONSTRAINT pk_jugador PRIMARY KEY (id_usuario);

ALTER TABLE ONLY participantes.jugador_equipo
    ADD CONSTRAINT pk_jugador_equipo PRIMARY KEY (id_jugador_equipo);

ALTER TABLE ONLY participantes.organizador
    ADD CONSTRAINT pk_organizador PRIMARY KEY (id_usuario);

ALTER TABLE ONLY participantes.arbitro
    ADD CONSTRAINT uq_arbitro_numero_licencia UNIQUE (numero_licencia);

ALTER TABLE ONLY participantes.equipo
    ADD CONSTRAINT uq_equipo_nombre UNIQUE (nombre);

ALTER TABLE ONLY participantes.equipo
    ADD CONSTRAINT uq_equipo_sigla UNIQUE (sigla);

ALTER TABLE ONLY seguridad.rol
    ADD CONSTRAINT pk_rol PRIMARY KEY (id_rol);

ALTER TABLE ONLY seguridad.usuario
    ADD CONSTRAINT pk_usuario PRIMARY KEY (id_usuario);

ALTER TABLE ONLY seguridad.usuario_rol
    ADD CONSTRAINT pk_usuario_rol PRIMARY KEY (id_usuario_rol);

ALTER TABLE ONLY seguridad.rol
    ADD CONSTRAINT uq_rol_codigo UNIQUE (codigo);

ALTER TABLE ONLY seguridad.usuario
    ADD CONSTRAINT uq_usuario_documento UNIQUE (id_tipo_documento, numero_documento);

CREATE INDEX ix_auditoria_dml_identificador_gin ON auditoria.auditoria_dml USING gin (identificador_registro);

CREATE INDEX ix_auditoria_dml_operacion ON auditoria.auditoria_dml USING btree (operacion, fecha_evento DESC);

CREATE INDEX ix_auditoria_dml_solicitud ON auditoria.auditoria_dml USING btree (id_solicitud) WHERE (id_solicitud IS NOT NULL);

CREATE INDEX ix_auditoria_dml_tabla ON auditoria.auditoria_dml USING btree (esquema, tabla, fecha_evento DESC);

CREATE INDEX ix_auditoria_dml_transaccion ON auditoria.auditoria_dml USING btree (id_transaccion);

CREATE INDEX ix_auditoria_dml_usuario ON auditoria.auditoria_dml USING btree (usuario_aplicacion, fecha_evento DESC);

CREATE INDEX ix_historial_entrega_premio ON auditoria.historial_entrega_premio USING btree (id_entrega_premio, fecha_cambio);

CREATE INDEX ix_historial_inscripcion ON auditoria.historial_estado_inscripcion USING btree (id_inscripcion, fecha_cambio);

CREATE INDEX ix_historial_pago ON auditoria.historial_estado_pago USING btree (id_pago, fecha_cambio);

CREATE INDEX ix_historial_partido ON auditoria.historial_estado_partido USING btree (id_partido, fecha_cambio);

CREATE INDEX ix_arbitro_partido_arbitro ON competencia.arbitro_partido USING btree (id_arbitro);

CREATE INDEX ix_equipo_grupo_grupo ON competencia.equipo_grupo USING btree (id_grupo_torneo);

CREATE INDEX ix_fase_torneo_torneo ON competencia.fase_torneo USING btree (id_torneo);

CREATE INDEX ix_grupo_torneo_fase ON competencia.grupo_torneo USING btree (id_fase_torneo);

CREATE INDEX ix_inscripcion_equipo ON competencia.inscripcion USING btree (id_equipo);

CREATE INDEX ix_inscripcion_torneo ON competencia.inscripcion USING btree (id_torneo);

CREATE INDEX ix_jornada_fase ON competencia.jornada USING btree (id_fase_torneo);

CREATE INDEX ix_jugador_inscripcion_jugador ON competencia.jugador_inscripcion USING btree (id_jugador);

CREATE INDEX ix_jugador_partido_partido ON competencia.jugador_partido USING btree (id_partido);

CREATE INDEX ix_partido_equipo_inscripcion ON competencia.partido_equipo USING btree (id_inscripcion);

CREATE INDEX ix_partido_equipo_partido ON competencia.partido_equipo USING btree (id_partido);

CREATE INDEX ix_partido_jornada ON competencia.partido USING btree (id_jornada);

CREATE INDEX ix_partido_lugar ON competencia.partido USING btree (id_lugar);

CREATE INDEX ix_resultado_torneo_torneo ON competencia.resultado_torneo USING btree (id_torneo);

CREATE INDEX ix_torneo_deporte ON competencia.torneo USING btree (id_deporte);

CREATE INDEX ix_usuario_torneo_rol_usuario ON competencia.usuario_torneo_rol USING btree (id_usuario);

CREATE UNIQUE INDEX uq_arbitro_partido_arbitro_activo ON competencia.arbitro_partido USING btree (id_partido, id_arbitro) WHERE ((activo = true) AND (fecha_fin IS NULL));

CREATE UNIQUE INDEX uq_arbitro_partido_tipo_activo ON competencia.arbitro_partido USING btree (id_partido, id_tipo_arbitro_partido) WHERE ((activo = true) AND (fecha_fin IS NULL));

CREATE UNIQUE INDEX uq_deporte_nombre_minuscula ON competencia.deporte USING btree (lower((nombre)::text));

CREATE UNIQUE INDEX uq_deporte_regla_activa ON competencia.deporte_regla USING btree (id_deporte, id_regla) WHERE ((activo = true) AND (fecha_fin IS NULL));

CREATE UNIQUE INDEX uq_equipo_grupo_posicion_sorteo ON competencia.equipo_grupo USING btree (id_grupo_torneo, posicion_sorteo) WHERE (posicion_sorteo IS NOT NULL);

CREATE UNIQUE INDEX uq_jugador_inscripcion_camiseta_activa ON competencia.jugador_inscripcion USING btree (id_inscripcion, numero_camiseta) WHERE ((fecha_baja IS NULL) AND (numero_camiseta IS NOT NULL));

CREATE UNIQUE INDEX uq_jugador_inscripcion_capitan_activo ON competencia.jugador_inscripcion USING btree (id_inscripcion) WHERE ((es_capitan = true) AND (fecha_baja IS NULL));

CREATE UNIQUE INDEX uq_jugador_inscripcion_delegado_activo ON competencia.jugador_inscripcion USING btree (id_inscripcion) WHERE ((es_delegado = true) AND (fecha_baja IS NULL));

CREATE UNIQUE INDEX uq_lugar_nombre_direccion ON competencia.lugar USING btree (lower((nombre)::text), lower((direccion)::text));

CREATE UNIQUE INDEX uq_usuario_torneo_rol_activo ON competencia.usuario_torneo_rol USING btree (id_torneo, id_usuario, id_rol_torneo) WHERE ((activo = true) AND (fecha_fin IS NULL));

CREATE INDEX ix_entrega_premio_resultado ON finanzas.entrega_premio USING btree (id_resultado_torneo);

CREATE INDEX ix_pago_inscripcion ON finanzas.pago USING btree (id_inscripcion);

CREATE INDEX ix_torneo_premio_torneo ON finanzas.torneo_premio USING btree (id_torneo);

CREATE UNIQUE INDEX uq_pago_referencia ON finanzas.pago USING btree (referencia) WHERE (referencia IS NOT NULL);

CREATE INDEX ix_jugador_equipo_equipo ON participantes.jugador_equipo USING btree (id_equipo);

CREATE INDEX ix_jugador_equipo_jugador ON participantes.jugador_equipo USING btree (id_jugador);

CREATE UNIQUE INDEX uq_equipo_delegado_activo ON participantes.jugador_equipo USING btree (id_equipo) WHERE ((es_delegado = true) AND (fecha_fin IS NULL));

CREATE UNIQUE INDEX uq_jugador_equipo_membresia_activa ON participantes.jugador_equipo USING btree (id_jugador, id_equipo) WHERE (fecha_fin IS NULL);

CREATE UNIQUE INDEX uq_usuario_correo_minuscula ON seguridad.usuario USING btree (lower((correo)::text));

CREATE UNIQUE INDEX uq_usuario_rol_activo ON seguridad.usuario_rol USING btree (id_usuario, id_rol) WHERE ((activo = true) AND (fecha_fin IS NULL));

ALTER TABLE ONLY auditoria.historial_entrega_premio
    ADD CONSTRAINT fk_historial_entrega FOREIGN KEY (id_entrega_premio) REFERENCES finanzas.entrega_premio(id_entrega_premio);

ALTER TABLE ONLY auditoria.historial_entrega_premio
    ADD CONSTRAINT fk_historial_entrega_estado_anterior FOREIGN KEY (id_estado_anterior) REFERENCES catalogo.estado_entrega_premio(id_estado_entrega_premio);

ALTER TABLE ONLY auditoria.historial_entrega_premio
    ADD CONSTRAINT fk_historial_entrega_estado_nuevo FOREIGN KEY (id_estado_nuevo) REFERENCES catalogo.estado_entrega_premio(id_estado_entrega_premio);

ALTER TABLE ONLY auditoria.historial_entrega_premio
    ADD CONSTRAINT fk_historial_entrega_usuario FOREIGN KEY (usuario_aplicacion) REFERENCES seguridad.usuario(id_usuario);

ALTER TABLE ONLY auditoria.historial_estado_inscripcion
    ADD CONSTRAINT fk_historial_inscripcion FOREIGN KEY (id_inscripcion) REFERENCES competencia.inscripcion(id_inscripcion);

ALTER TABLE ONLY auditoria.historial_estado_inscripcion
    ADD CONSTRAINT fk_historial_inscripcion_estado_anterior FOREIGN KEY (id_estado_anterior) REFERENCES catalogo.estado_inscripcion(id_estado_inscripcion);

ALTER TABLE ONLY auditoria.historial_estado_inscripcion
    ADD CONSTRAINT fk_historial_inscripcion_estado_nuevo FOREIGN KEY (id_estado_nuevo) REFERENCES catalogo.estado_inscripcion(id_estado_inscripcion);

ALTER TABLE ONLY auditoria.historial_estado_inscripcion
    ADD CONSTRAINT fk_historial_inscripcion_usuario FOREIGN KEY (usuario_aplicacion) REFERENCES seguridad.usuario(id_usuario);

ALTER TABLE ONLY auditoria.historial_estado_pago
    ADD CONSTRAINT fk_historial_pago FOREIGN KEY (id_pago) REFERENCES finanzas.pago(id_pago);

ALTER TABLE ONLY auditoria.historial_estado_pago
    ADD CONSTRAINT fk_historial_pago_estado_anterior FOREIGN KEY (id_estado_anterior) REFERENCES catalogo.estado_pago(id_estado_pago);

ALTER TABLE ONLY auditoria.historial_estado_pago
    ADD CONSTRAINT fk_historial_pago_estado_nuevo FOREIGN KEY (id_estado_nuevo) REFERENCES catalogo.estado_pago(id_estado_pago);

ALTER TABLE ONLY auditoria.historial_estado_pago
    ADD CONSTRAINT fk_historial_pago_usuario FOREIGN KEY (usuario_aplicacion) REFERENCES seguridad.usuario(id_usuario);

ALTER TABLE ONLY auditoria.historial_estado_partido
    ADD CONSTRAINT fk_historial_partido FOREIGN KEY (id_partido) REFERENCES competencia.partido(id_partido);

ALTER TABLE ONLY auditoria.historial_estado_partido
    ADD CONSTRAINT fk_historial_partido_estado_anterior FOREIGN KEY (id_estado_anterior) REFERENCES catalogo.estado_partido(id_estado_partido);

ALTER TABLE ONLY auditoria.historial_estado_partido
    ADD CONSTRAINT fk_historial_partido_estado_nuevo FOREIGN KEY (id_estado_nuevo) REFERENCES catalogo.estado_partido(id_estado_partido);

ALTER TABLE ONLY auditoria.historial_estado_partido
    ADD CONSTRAINT fk_historial_partido_usuario FOREIGN KEY (usuario_aplicacion) REFERENCES seguridad.usuario(id_usuario);

ALTER TABLE ONLY catalogo.conflicto_rol_torneo
    ADD CONSTRAINT fk_conflicto_rol_a FOREIGN KEY (id_rol_torneo_a) REFERENCES catalogo.rol_torneo(id_rol_torneo);

ALTER TABLE ONLY catalogo.conflicto_rol_torneo
    ADD CONSTRAINT fk_conflicto_rol_b FOREIGN KEY (id_rol_torneo_b) REFERENCES catalogo.rol_torneo(id_rol_torneo);

ALTER TABLE ONLY competencia.arbitro_partido
    ADD CONSTRAINT fk_arbitro_partido_arbitro FOREIGN KEY (id_arbitro) REFERENCES participantes.arbitro(id_usuario);

ALTER TABLE ONLY competencia.arbitro_partido
    ADD CONSTRAINT fk_arbitro_partido_asignado_por FOREIGN KEY (asignado_por) REFERENCES seguridad.usuario(id_usuario);

ALTER TABLE ONLY competencia.arbitro_partido
    ADD CONSTRAINT fk_arbitro_partido_partido FOREIGN KEY (id_partido) REFERENCES competencia.partido(id_partido);

ALTER TABLE ONLY competencia.arbitro_partido
    ADD CONSTRAINT fk_arbitro_partido_tipo FOREIGN KEY (id_tipo_arbitro_partido) REFERENCES catalogo.tipo_arbitro_partido(id_tipo_arbitro_partido);

ALTER TABLE ONLY competencia.deporte
    ADD CONSTRAINT fk_deporte_estado FOREIGN KEY (id_estado_deporte) REFERENCES catalogo.estado_deporte(id_estado_deporte);

ALTER TABLE ONLY competencia.deporte_regla
    ADD CONSTRAINT fk_deporte_regla_deporte FOREIGN KEY (id_deporte) REFERENCES competencia.deporte(id_deporte);

ALTER TABLE ONLY competencia.deporte_regla
    ADD CONSTRAINT fk_deporte_regla_regla FOREIGN KEY (id_regla) REFERENCES competencia.regla(id_regla);

ALTER TABLE ONLY competencia.equipo_grupo
    ADD CONSTRAINT fk_equipo_grupo_asignado_por FOREIGN KEY (asignado_por) REFERENCES seguridad.usuario(id_usuario);

ALTER TABLE ONLY competencia.equipo_grupo
    ADD CONSTRAINT fk_equipo_grupo_fase FOREIGN KEY (id_fase_torneo) REFERENCES competencia.fase_torneo(id_fase_torneo);

ALTER TABLE ONLY competencia.equipo_grupo
    ADD CONSTRAINT fk_equipo_grupo_grupo FOREIGN KEY (id_grupo_torneo) REFERENCES competencia.grupo_torneo(id_grupo_torneo);

ALTER TABLE ONLY competencia.equipo_grupo
    ADD CONSTRAINT fk_equipo_grupo_inscripcion FOREIGN KEY (id_inscripcion) REFERENCES competencia.inscripcion(id_inscripcion);

ALTER TABLE ONLY competencia.fase_torneo
    ADD CONSTRAINT fk_fase_torneo_estado FOREIGN KEY (id_estado_fase) REFERENCES catalogo.estado_fase(id_estado_fase);

ALTER TABLE ONLY competencia.fase_torneo
    ADD CONSTRAINT fk_fase_torneo_tipo FOREIGN KEY (id_tipo_fase) REFERENCES catalogo.tipo_fase(id_tipo_fase);

ALTER TABLE ONLY competencia.fase_torneo
    ADD CONSTRAINT fk_fase_torneo_torneo FOREIGN KEY (id_torneo) REFERENCES competencia.torneo(id_torneo);

ALTER TABLE ONLY competencia.grupo_torneo
    ADD CONSTRAINT fk_grupo_torneo_fase FOREIGN KEY (id_fase_torneo) REFERENCES competencia.fase_torneo(id_fase_torneo);

ALTER TABLE ONLY competencia.inscripcion
    ADD CONSTRAINT fk_inscripcion_equipo FOREIGN KEY (id_equipo) REFERENCES participantes.equipo(id_equipo);

ALTER TABLE ONLY competencia.inscripcion
    ADD CONSTRAINT fk_inscripcion_estado FOREIGN KEY (id_estado_inscripcion) REFERENCES catalogo.estado_inscripcion(id_estado_inscripcion);

ALTER TABLE ONLY competencia.inscripcion
    ADD CONSTRAINT fk_inscripcion_registrado_por FOREIGN KEY (registrado_por) REFERENCES seguridad.usuario(id_usuario);

ALTER TABLE ONLY competencia.inscripcion
    ADD CONSTRAINT fk_inscripcion_torneo FOREIGN KEY (id_torneo) REFERENCES competencia.torneo(id_torneo);

ALTER TABLE ONLY competencia.jornada
    ADD CONSTRAINT fk_jornada_estado FOREIGN KEY (id_estado_jornada) REFERENCES catalogo.estado_jornada(id_estado_jornada);

ALTER TABLE ONLY competencia.jornada
    ADD CONSTRAINT fk_jornada_fase FOREIGN KEY (id_fase_torneo) REFERENCES competencia.fase_torneo(id_fase_torneo);

ALTER TABLE ONLY competencia.jugador_inscripcion
    ADD CONSTRAINT fk_jugador_inscripcion_estado FOREIGN KEY (id_estado_jugador_inscripcion) REFERENCES catalogo.estado_jugador_inscripcion(id_estado_jugador_inscripcion);

ALTER TABLE ONLY competencia.jugador_inscripcion
    ADD CONSTRAINT fk_jugador_inscripcion_inscripcion FOREIGN KEY (id_inscripcion) REFERENCES competencia.inscripcion(id_inscripcion);

ALTER TABLE ONLY competencia.jugador_inscripcion
    ADD CONSTRAINT fk_jugador_inscripcion_jugador FOREIGN KEY (id_jugador) REFERENCES participantes.jugador(id_usuario);

ALTER TABLE ONLY competencia.jugador_inscripcion
    ADD CONSTRAINT fk_jugador_inscripcion_membresia FOREIGN KEY (id_jugador_equipo) REFERENCES participantes.jugador_equipo(id_jugador_equipo);

ALTER TABLE ONLY competencia.jugador_inscripcion
    ADD CONSTRAINT fk_jugador_inscripcion_registrado_por FOREIGN KEY (registrado_por) REFERENCES seguridad.usuario(id_usuario);

ALTER TABLE ONLY competencia.jugador_partido
    ADD CONSTRAINT fk_jugador_partido_equipo FOREIGN KEY (id_partido_equipo) REFERENCES competencia.partido_equipo(id_partido_equipo);

ALTER TABLE ONLY competencia.jugador_partido
    ADD CONSTRAINT fk_jugador_partido_inscripcion FOREIGN KEY (id_jugador_inscripcion) REFERENCES competencia.jugador_inscripcion(id_jugador_inscripcion);

ALTER TABLE ONLY competencia.jugador_partido
    ADD CONSTRAINT fk_jugador_partido_partido FOREIGN KEY (id_partido) REFERENCES competencia.partido(id_partido);

ALTER TABLE ONLY competencia.jugador_partido
    ADD CONSTRAINT fk_jugador_partido_registrado_por FOREIGN KEY (registrado_por) REFERENCES seguridad.usuario(id_usuario);

ALTER TABLE ONLY competencia.partido
    ADD CONSTRAINT fk_partido_actualizado_por FOREIGN KEY (actualizado_por) REFERENCES seguridad.usuario(id_usuario);

ALTER TABLE ONLY competencia.partido
    ADD CONSTRAINT fk_partido_creado_por FOREIGN KEY (creado_por) REFERENCES seguridad.usuario(id_usuario);

ALTER TABLE ONLY competencia.partido_equipo
    ADD CONSTRAINT fk_partido_equipo_condicion FOREIGN KEY (id_condicion_equipo) REFERENCES catalogo.condicion_equipo_partido(id_condicion_equipo);

ALTER TABLE ONLY competencia.partido_equipo
    ADD CONSTRAINT fk_partido_equipo_inscripcion FOREIGN KEY (id_inscripcion) REFERENCES competencia.inscripcion(id_inscripcion);

ALTER TABLE ONLY competencia.partido_equipo
    ADD CONSTRAINT fk_partido_equipo_partido FOREIGN KEY (id_partido) REFERENCES competencia.partido(id_partido);

ALTER TABLE ONLY competencia.partido_equipo
    ADD CONSTRAINT fk_partido_equipo_resultado FOREIGN KEY (id_resultado_equipo_partido) REFERENCES catalogo.resultado_equipo_partido(id_resultado_equipo_partido);

ALTER TABLE ONLY competencia.partido
    ADD CONSTRAINT fk_partido_estado FOREIGN KEY (id_estado_partido) REFERENCES catalogo.estado_partido(id_estado_partido);

ALTER TABLE ONLY competencia.partido
    ADD CONSTRAINT fk_partido_grupo FOREIGN KEY (id_grupo_torneo) REFERENCES competencia.grupo_torneo(id_grupo_torneo);

ALTER TABLE ONLY competencia.partido
    ADD CONSTRAINT fk_partido_jornada FOREIGN KEY (id_jornada) REFERENCES competencia.jornada(id_jornada);

ALTER TABLE ONLY competencia.partido
    ADD CONSTRAINT fk_partido_lugar FOREIGN KEY (id_lugar) REFERENCES competencia.lugar(id_lugar);

ALTER TABLE ONLY competencia.partido
    ADD CONSTRAINT fk_partido_siguiente FOREIGN KEY (id_partido_siguiente) REFERENCES competencia.partido(id_partido) ON DELETE SET NULL;

ALTER TABLE ONLY competencia.resultado_torneo
    ADD CONSTRAINT fk_resultado_torneo_generado_por FOREIGN KEY (generado_por) REFERENCES seguridad.usuario(id_usuario);

ALTER TABLE ONLY competencia.resultado_torneo
    ADD CONSTRAINT fk_resultado_torneo_inscripcion FOREIGN KEY (id_inscripcion) REFERENCES competencia.inscripcion(id_inscripcion);

ALTER TABLE ONLY competencia.resultado_torneo
    ADD CONSTRAINT fk_resultado_torneo_torneo FOREIGN KEY (id_torneo) REFERENCES competencia.torneo(id_torneo);

ALTER TABLE ONLY competencia.torneo
    ADD CONSTRAINT fk_torneo_creado_por FOREIGN KEY (creado_por) REFERENCES seguridad.usuario(id_usuario);

ALTER TABLE ONLY competencia.torneo
    ADD CONSTRAINT fk_torneo_deporte FOREIGN KEY (id_deporte) REFERENCES competencia.deporte(id_deporte);

ALTER TABLE ONLY competencia.torneo
    ADD CONSTRAINT fk_torneo_estado FOREIGN KEY (id_estado_torneo) REFERENCES catalogo.estado_torneo(id_estado_torneo);

ALTER TABLE ONLY competencia.torneo
    ADD CONSTRAINT fk_torneo_formato FOREIGN KEY (id_formato_torneo) REFERENCES catalogo.formato_torneo(id_formato_torneo);

ALTER TABLE ONLY competencia.torneo_regla
    ADD CONSTRAINT fk_torneo_regla_regla FOREIGN KEY (id_regla) REFERENCES competencia.regla(id_regla);

ALTER TABLE ONLY competencia.torneo_regla
    ADD CONSTRAINT fk_torneo_regla_torneo FOREIGN KEY (id_torneo) REFERENCES competencia.torneo(id_torneo);

ALTER TABLE ONLY competencia.usuario_torneo_rol
    ADD CONSTRAINT fk_usuario_torneo_rol_asignado_por FOREIGN KEY (asignado_por) REFERENCES seguridad.usuario(id_usuario);

ALTER TABLE ONLY competencia.usuario_torneo_rol
    ADD CONSTRAINT fk_usuario_torneo_rol_rol FOREIGN KEY (id_rol_torneo) REFERENCES catalogo.rol_torneo(id_rol_torneo);

ALTER TABLE ONLY competencia.usuario_torneo_rol
    ADD CONSTRAINT fk_usuario_torneo_rol_torneo FOREIGN KEY (id_torneo) REFERENCES competencia.torneo(id_torneo);

ALTER TABLE ONLY competencia.usuario_torneo_rol
    ADD CONSTRAINT fk_usuario_torneo_rol_usuario FOREIGN KEY (id_usuario) REFERENCES seguridad.usuario(id_usuario);

ALTER TABLE ONLY finanzas.entrega_premio
    ADD CONSTRAINT fk_entrega_premio_autorizado_por FOREIGN KEY (autorizado_por) REFERENCES seguridad.usuario(id_usuario);

ALTER TABLE ONLY finanzas.entrega_premio
    ADD CONSTRAINT fk_entrega_premio_entregado_por FOREIGN KEY (entregado_por) REFERENCES seguridad.usuario(id_usuario);

ALTER TABLE ONLY finanzas.entrega_premio
    ADD CONSTRAINT fk_entrega_premio_estado FOREIGN KEY (id_estado_entrega_premio) REFERENCES catalogo.estado_entrega_premio(id_estado_entrega_premio);

ALTER TABLE ONLY finanzas.entrega_premio
    ADD CONSTRAINT fk_entrega_premio_resultado FOREIGN KEY (id_resultado_torneo) REFERENCES competencia.resultado_torneo(id_resultado_torneo);

ALTER TABLE ONLY finanzas.entrega_premio
    ADD CONSTRAINT fk_entrega_premio_torneo_premio FOREIGN KEY (id_torneo_premio) REFERENCES finanzas.torneo_premio(id_torneo_premio);

ALTER TABLE ONLY finanzas.pago
    ADD CONSTRAINT fk_pago_estado FOREIGN KEY (id_estado_pago) REFERENCES catalogo.estado_pago(id_estado_pago);

ALTER TABLE ONLY finanzas.pago
    ADD CONSTRAINT fk_pago_inscripcion FOREIGN KEY (id_inscripcion) REFERENCES competencia.inscripcion(id_inscripcion);

ALTER TABLE ONLY finanzas.pago
    ADD CONSTRAINT fk_pago_metodo FOREIGN KEY (id_metodo_pago) REFERENCES catalogo.metodo_pago(id_metodo_pago);

ALTER TABLE ONLY finanzas.pago
    ADD CONSTRAINT fk_pago_registrado_por FOREIGN KEY (registrado_por) REFERENCES seguridad.usuario(id_usuario);

ALTER TABLE ONLY finanzas.pago
    ADD CONSTRAINT fk_pago_verificado_por FOREIGN KEY (verificado_por) REFERENCES seguridad.usuario(id_usuario);

ALTER TABLE ONLY finanzas.premio
    ADD CONSTRAINT fk_premio_tipo FOREIGN KEY (id_tipo_premio) REFERENCES catalogo.tipo_premio(id_tipo_premio);

ALTER TABLE ONLY finanzas.torneo_premio
    ADD CONSTRAINT fk_torneo_premio_premio FOREIGN KEY (id_premio) REFERENCES finanzas.premio(id_premio);

ALTER TABLE ONLY finanzas.torneo_premio
    ADD CONSTRAINT fk_torneo_premio_registrado_por FOREIGN KEY (registrado_por) REFERENCES seguridad.usuario(id_usuario);

ALTER TABLE ONLY finanzas.torneo_premio
    ADD CONSTRAINT fk_torneo_premio_torneo FOREIGN KEY (id_torneo) REFERENCES competencia.torneo(id_torneo);

ALTER TABLE ONLY participantes.arbitro
    ADD CONSTRAINT fk_arbitro_estado_perfil FOREIGN KEY (id_estado_perfil) REFERENCES catalogo.estado_perfil_deportivo(id_estado_perfil);

ALTER TABLE ONLY participantes.arbitro
    ADD CONSTRAINT fk_arbitro_usuario FOREIGN KEY (id_usuario) REFERENCES seguridad.usuario(id_usuario);

ALTER TABLE ONLY participantes.equipo
    ADD CONSTRAINT fk_equipo_creado_por FOREIGN KEY (creado_por) REFERENCES seguridad.usuario(id_usuario);

ALTER TABLE ONLY participantes.equipo
    ADD CONSTRAINT fk_equipo_estado FOREIGN KEY (id_estado_equipo) REFERENCES catalogo.estado_equipo(id_estado_equipo);

ALTER TABLE ONLY participantes.jugador_equipo
    ADD CONSTRAINT fk_jugador_equipo_equipo FOREIGN KEY (id_equipo) REFERENCES participantes.equipo(id_equipo);

ALTER TABLE ONLY participantes.jugador_equipo
    ADD CONSTRAINT fk_jugador_equipo_estado FOREIGN KEY (id_estado_membresia) REFERENCES catalogo.estado_membresia(id_estado_membresia);

ALTER TABLE ONLY participantes.jugador_equipo
    ADD CONSTRAINT fk_jugador_equipo_jugador FOREIGN KEY (id_jugador) REFERENCES participantes.jugador(id_usuario);

ALTER TABLE ONLY participantes.jugador_equipo
    ADD CONSTRAINT fk_jugador_equipo_registrado_por FOREIGN KEY (registrado_por) REFERENCES seguridad.usuario(id_usuario);

ALTER TABLE ONLY participantes.jugador
    ADD CONSTRAINT fk_jugador_estado_perfil FOREIGN KEY (id_estado_perfil) REFERENCES catalogo.estado_perfil_deportivo(id_estado_perfil);

ALTER TABLE ONLY participantes.jugador
    ADD CONSTRAINT fk_jugador_usuario FOREIGN KEY (id_usuario) REFERENCES seguridad.usuario(id_usuario);

ALTER TABLE ONLY participantes.organizador
    ADD CONSTRAINT fk_organizador_estado_perfil FOREIGN KEY (id_estado_perfil) REFERENCES catalogo.estado_perfil_deportivo(id_estado_perfil);

ALTER TABLE ONLY participantes.organizador
    ADD CONSTRAINT fk_organizador_usuario FOREIGN KEY (id_usuario) REFERENCES seguridad.usuario(id_usuario);

ALTER TABLE ONLY seguridad.usuario
    ADD CONSTRAINT fk_usuario_estado FOREIGN KEY (id_estado_usuario) REFERENCES catalogo.estado_usuario(id_estado_usuario);

ALTER TABLE ONLY seguridad.usuario_rol
    ADD CONSTRAINT fk_usuario_rol_asignado_por FOREIGN KEY (asignado_por) REFERENCES seguridad.usuario(id_usuario);

ALTER TABLE ONLY seguridad.usuario_rol
    ADD CONSTRAINT fk_usuario_rol_rol FOREIGN KEY (id_rol) REFERENCES seguridad.rol(id_rol);

ALTER TABLE ONLY seguridad.usuario_rol
    ADD CONSTRAINT fk_usuario_rol_usuario FOREIGN KEY (id_usuario) REFERENCES seguridad.usuario(id_usuario);

ALTER TABLE ONLY seguridad.usuario
    ADD CONSTRAINT fk_usuario_tipo_documento FOREIGN KEY (id_tipo_documento) REFERENCES catalogo.tipo_documento(id_tipo_documento);

COMMIT;
