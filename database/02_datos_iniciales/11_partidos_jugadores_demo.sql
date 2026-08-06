\set ON_ERROR_STOP on

BEGIN;

-- 1. Configuramos el contexto dinámicamente sin quemar el ID
DO $$
DECLARE
    v_admin_id TEXT;
BEGIN
    SELECT id_usuario::TEXT INTO v_admin_id FROM seguridad.usuario WHERE numero_documento = '90000001' LIMIT 1;
    PERFORM SET_CONFIG('app.request_id', 'PARTIDOS-DEMO-UMSA-2026', TRUE);
    PERFORM SET_CONFIG('app.ip_cliente', '127.0.0.1', TRUE);
    PERFORM SET_CONFIG('app.usuario_id', COALESCE(v_admin_id, '0'), TRUE);
END;
$$;

-- ============================================================
-- CERRAR INSCRIPCIONES DEL TORNEO
-- ============================================================
UPDATE competencia.torneo
SET
    id_estado_torneo = (SELECT id_estado_torneo FROM catalogo.estado_torneo WHERE codigo = 'INSCRIPCIONES_CERRADAS'),
    fecha_actualizacion = CURRENT_TIMESTAMP
WHERE codigo = 'UMSA-FUT-2026'
  AND id_estado_torneo = (SELECT id_estado_torneo FROM catalogo.estado_torneo WHERE codigo = 'INSCRIPCIONES_ABIERTAS');

-- ============================================================
-- PARTIDO 1: INGENIERÍA VS MEDICINA
-- ============================================================
DO $$
DECLARE
    v_id_jornada BIGINT;
    v_id_lugar BIGINT;
    v_id_insc_local BIGINT;
    v_id_insc_visit BIGINT;
    v_id_admin BIGINT;
    v_id_grupo BIGINT;
BEGIN
    SELECT id_usuario INTO v_id_admin FROM seguridad.usuario WHERE numero_documento = '90000001' LIMIT 1;
    SELECT id_jornada INTO v_id_jornada FROM competencia.jornada WHERE nombre = 'Primera fecha de grupos' LIMIT 1;
    SELECT id_lugar INTO v_id_lugar FROM competencia.lugar WHERE nombre = 'Cancha UMSA Cota Cota' LIMIT 1;
    SELECT id_grupo_torneo INTO v_id_grupo FROM competencia.grupo_torneo WHERE codigo = 'A' AND id_fase_torneo IN (SELECT id_fase_torneo FROM competencia.fase_torneo WHERE id_torneo = (SELECT id_torneo FROM competencia.torneo WHERE codigo = 'UMSA-FUT-2026')) LIMIT 1;

    -- Corrección: Aseguramos que sea la inscripción del torneo correcto
    SELECT i.id_inscripcion INTO v_id_insc_local FROM competencia.inscripcion i JOIN participantes.equipo e ON e.id_equipo = i.id_equipo JOIN competencia.torneo t ON t.id_torneo = i.id_torneo WHERE e.sigla = 'ING-UMSA' AND t.codigo = 'UMSA-FUT-2026' LIMIT 1;
    SELECT i.id_inscripcion INTO v_id_insc_visit FROM competencia.inscripcion i JOIN participantes.equipo e ON e.id_equipo = i.id_equipo JOIN competencia.torneo t ON t.id_torneo = i.id_torneo WHERE e.sigla = 'MED-UMSA' AND t.codigo = 'UMSA-FUT-2026' LIMIT 1;

    IF NOT EXISTS (SELECT 1 FROM competencia.partido WHERE codigo = 'UMSA-GA-F1-P01') THEN
        CALL competencia.sp_programar_partido(
            p_id_jornada := v_id_jornada,
            p_id_lugar := v_id_lugar,
            p_codigo := 'UMSA-GA-F1-P01',
            p_numero_partido := 1::SMALLINT,
            p_fecha_hora_inicio := TIMESTAMPTZ '2026-07-12 09:00:00-04',
            p_fecha_hora_fin := TIMESTAMPTZ '2026-07-12 10:30:00-04',
            p_id_inscripcion_local := v_id_insc_local,
            p_id_inscripcion_visitante := v_id_insc_visit,
            p_creado_por := v_id_admin,
            p_id_grupo_torneo := v_id_grupo,
            p_nombre_ronda := 'Primera fecha - Grupo A',
            p_observaciones := 'Partido demo entre Ingeniería y Medicina'
        );
    END IF;
END;
$$;

-- ============================================================
-- PARTIDO 2: CIENCIAS PURAS VS DERECHO
-- ============================================================
DO $$
DECLARE
    v_id_jornada BIGINT;
    v_id_lugar BIGINT;
    v_id_insc_local BIGINT;
    v_id_insc_visit BIGINT;
    v_id_admin BIGINT;
    v_id_grupo BIGINT;
BEGIN
    SELECT id_usuario INTO v_id_admin FROM seguridad.usuario WHERE numero_documento = '90000001' LIMIT 1;
    SELECT id_jornada INTO v_id_jornada FROM competencia.jornada WHERE nombre = 'Primera fecha de grupos' LIMIT 1;
    SELECT id_lugar INTO v_id_lugar FROM competencia.lugar WHERE nombre = 'Cancha UMSA Cota Cota' LIMIT 1;
    SELECT id_grupo_torneo INTO v_id_grupo FROM competencia.grupo_torneo WHERE codigo = 'A' AND id_fase_torneo IN (SELECT id_fase_torneo FROM competencia.fase_torneo WHERE id_torneo = (SELECT id_torneo FROM competencia.torneo WHERE codigo = 'UMSA-FUT-2026')) LIMIT 1;

    -- Corrección: Aseguramos que sea la inscripción del torneo correcto
    SELECT i.id_inscripcion INTO v_id_insc_local FROM competencia.inscripcion i JOIN participantes.equipo e ON e.id_equipo = i.id_equipo JOIN competencia.torneo t ON t.id_torneo = i.id_torneo WHERE e.sigla = 'CPN-UMSA' AND t.codigo = 'UMSA-FUT-2026' LIMIT 1;
    SELECT i.id_inscripcion INTO v_id_insc_visit FROM competencia.inscripcion i JOIN participantes.equipo e ON e.id_equipo = i.id_equipo JOIN competencia.torneo t ON t.id_torneo = i.id_torneo WHERE e.sigla = 'DER-UMSA' AND t.codigo = 'UMSA-FUT-2026' LIMIT 1;

    IF NOT EXISTS (SELECT 1 FROM competencia.partido WHERE codigo = 'UMSA-GA-F1-P02') THEN
        CALL competencia.sp_programar_partido(
            p_id_jornada := v_id_jornada,
            p_id_lugar := v_id_lugar,
            p_codigo := 'UMSA-GA-F1-P02',
            p_numero_partido := 2::SMALLINT,
            p_fecha_hora_inicio := TIMESTAMPTZ '2026-07-12 11:00:00-04',
            p_fecha_hora_fin := TIMESTAMPTZ '2026-07-12 12:30:00-04',
            p_id_inscripcion_local := v_id_insc_local,
            p_id_inscripcion_visitante := v_id_insc_visit,
            p_creado_por := v_id_admin,
            p_id_grupo_torneo := v_id_grupo,
            p_nombre_ronda := 'Primera fecha - Grupo A',
            p_observaciones := 'Partido demo entre Ciencias Puras y Derecho'
        );
    END IF;
END;
$$;

-- ============================================================
-- PARTIDO 3: ARQUITECTURA VS ECONOMÍA
-- ============================================================
DO $$
DECLARE
    v_id_jornada BIGINT;
    v_id_lugar BIGINT;
    v_id_insc_local BIGINT;
    v_id_insc_visit BIGINT;
    v_id_admin BIGINT;
    v_id_grupo BIGINT;
BEGIN
    SELECT id_usuario INTO v_id_admin FROM seguridad.usuario WHERE numero_documento = '90000001' LIMIT 1;
    SELECT id_jornada INTO v_id_jornada FROM competencia.jornada WHERE nombre = 'Primera fecha de grupos' LIMIT 1;
    SELECT id_lugar INTO v_id_lugar FROM competencia.lugar WHERE nombre = 'Estadio Hernando Siles' LIMIT 1;
    SELECT id_grupo_torneo INTO v_id_grupo FROM competencia.grupo_torneo WHERE codigo = 'B' AND id_fase_torneo IN (SELECT id_fase_torneo FROM competencia.fase_torneo WHERE id_torneo = (SELECT id_torneo FROM competencia.torneo WHERE codigo = 'UMSA-FUT-2026')) LIMIT 1;

    -- Corrección: Aseguramos que sea la inscripción del torneo correcto
    SELECT i.id_inscripcion INTO v_id_insc_local FROM competencia.inscripcion i JOIN participantes.equipo e ON e.id_equipo = i.id_equipo JOIN competencia.torneo t ON t.id_torneo = i.id_torneo WHERE e.sigla = 'ARQ-UMSA' AND t.codigo = 'UMSA-FUT-2026' LIMIT 1;
    SELECT i.id_inscripcion INTO v_id_insc_visit FROM competencia.inscripcion i JOIN participantes.equipo e ON e.id_equipo = i.id_equipo JOIN competencia.torneo t ON t.id_torneo = i.id_torneo WHERE e.sigla = 'ECO-UMSA' AND t.codigo = 'UMSA-FUT-2026' LIMIT 1;

    IF NOT EXISTS (SELECT 1 FROM competencia.partido WHERE codigo = 'UMSA-GB-F1-P01') THEN
        CALL competencia.sp_programar_partido(
            p_id_jornada := v_id_jornada,
            p_id_lugar := v_id_lugar,
            p_codigo := 'UMSA-GB-F1-P01',
            p_numero_partido := 3::SMALLINT,
            p_fecha_hora_inicio := TIMESTAMPTZ '2026-07-12 14:00:00-04',
            p_fecha_hora_fin := TIMESTAMPTZ '2026-07-12 15:30:00-04',
            p_id_inscripcion_local := v_id_insc_local,
            p_id_inscripcion_visitante := v_id_insc_visit,
            p_creado_por := v_id_admin,
            p_id_grupo_torneo := v_id_grupo,
            p_nombre_ronda := 'Primera fecha - Grupo B',
            p_observaciones := 'Partido demo entre Arquitectura y Economía'
        );
    END IF;
END;
$$;

-- ============================================================
-- ASIGNACIÓN DE ÁRBITROS
-- ============================================================
DO $$
DECLARE
    v_id_partido BIGINT;
    v_id_arbitro BIGINT;
    v_id_admin BIGINT;
BEGIN
    SELECT id_usuario INTO v_id_admin FROM seguridad.usuario WHERE numero_documento = '90000001' LIMIT 1;
    SELECT id_partido INTO v_id_partido FROM competencia.partido WHERE codigo = 'UMSA-GA-F1-P01';
    SELECT id_usuario INTO v_id_arbitro FROM seguridad.usuario WHERE numero_documento = '90000201' LIMIT 1; -- Carlos

    IF NOT EXISTS (SELECT 1 FROM competencia.arbitro_partido WHERE id_partido = v_id_partido AND id_arbitro = v_id_arbitro) THEN
        CALL competencia.sp_asignar_arbitro_partido(
            p_id_partido := v_id_partido,
            p_id_arbitro := v_id_arbitro,
            p_tipo_arbitro := 'PRINCIPAL',
            p_asignado_por := v_id_admin,
            p_observaciones := 'Árbitro principal del partido demo'
        );
    END IF;
END;
$$;

DO $$
DECLARE
    v_id_partido BIGINT;
    v_id_arbitro BIGINT;
    v_id_admin BIGINT;
BEGIN
    SELECT id_usuario INTO v_id_admin FROM seguridad.usuario WHERE numero_documento = '90000001' LIMIT 1;
    SELECT id_partido INTO v_id_partido FROM competencia.partido WHERE codigo = 'UMSA-GA-F1-P02';
    SELECT id_usuario INTO v_id_arbitro FROM seguridad.usuario WHERE numero_documento = '90000202' LIMIT 1; -- Lucía

    IF NOT EXISTS (SELECT 1 FROM competencia.arbitro_partido WHERE id_partido = v_id_partido AND id_arbitro = v_id_arbitro) THEN
        CALL competencia.sp_asignar_arbitro_partido(
            p_id_partido := v_id_partido,
            p_id_arbitro := v_id_arbitro,
            p_tipo_arbitro := 'PRINCIPAL',
            p_asignado_por := v_id_admin,
            p_observaciones := 'Árbitra principal del partido demo'
        );
    END IF;
END;
$$;

DO $$
DECLARE
    v_id_partido BIGINT;
    v_id_arbitro BIGINT;
    v_id_admin BIGINT;
BEGIN
    SELECT id_usuario INTO v_id_admin FROM seguridad.usuario WHERE numero_documento = '90000001' LIMIT 1;
    SELECT id_partido INTO v_id_partido FROM competencia.partido WHERE codigo = 'UMSA-GB-F1-P01';
    SELECT id_usuario INTO v_id_arbitro FROM seguridad.usuario WHERE numero_documento = '90000201' LIMIT 1; -- Carlos

    IF NOT EXISTS (SELECT 1 FROM competencia.arbitro_partido WHERE id_partido = v_id_partido AND id_arbitro = v_id_arbitro) THEN
        CALL competencia.sp_asignar_arbitro_partido(
            p_id_partido := v_id_partido,
            p_id_arbitro := v_id_arbitro,
            p_tipo_arbitro := 'PRINCIPAL',
            p_asignado_por := v_id_admin,
            p_observaciones := 'Árbitro principal del partido demo'
        );
    END IF;
END;
$$;

COMMIT;

-- ============================================================
-- RESULTADO DE LA CARGA
-- ============================================================
SELECT
    partido.codigo,
    partido.nombre_ronda,
    jornada.nombre AS jornada,
    grupo.codigo AS grupo,
    lugar.nombre AS lugar,
    partido.fecha_hora_inicio,
    estado.codigo AS estado
FROM competencia.partido partido
INNER JOIN competencia.jornada jornada
    ON jornada.id_jornada = partido.id_jornada
LEFT JOIN competencia.grupo_torneo grupo
    ON grupo.id_grupo_torneo =
       partido.id_grupo_torneo
INNER JOIN competencia.lugar lugar
    ON lugar.id_lugar = partido.id_lugar
INNER JOIN catalogo.estado_partido estado
    ON estado.id_estado_partido =
       partido.id_estado_partido
WHERE partido.codigo IN (
    'UMSA-GA-F1-P01',
    'UMSA-GA-F1-P02',
    'UMSA-GB-F1-P01'
)
ORDER BY partido.fecha_hora_inicio;