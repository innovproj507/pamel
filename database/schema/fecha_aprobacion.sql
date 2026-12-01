-- ─────────────────────────────────────────────────────────────────────
-- Fecha de aprobación de la solicitud de admisión
--
-- El F-46 lleva, junto a la firma de aprobación, la fecha en que se
-- aprobó. Hasta ahora sólo se guardaba el estado y updated_at, que
-- cambia con cualquier edición, así que no servía.
--
-- approved_at se rellena al pasar la solicitud a «approved» y se borra si
-- vuelve a otro estado.
--
-- Las solicitudes ya aprobadas reciben su updated_at como fecha: es la
-- mejor aproximación disponible. Se puede corregir a mano si hace falta.
--
-- Es repetible: si la columna ya está, no la vuelve a crear ni toca las
-- fechas existentes.
-- ─────────────────────────────────────────────────────────────────────

SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;

SET @hay := (SELECT COUNT(*) FROM information_schema.COLUMNS
              WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'admission_requests'
                AND COLUMN_NAME = 'approved_at');
SET @sql := IF(@hay = 0,
    'ALTER TABLE admission_requests ADD COLUMN approved_at DATETIME NULL DEFAULT NULL AFTER status',
    'DO 0');
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;

UPDATE admission_requests
   SET approved_at = updated_at
 WHERE status = 'approved' AND approved_at IS NULL;

-- ── Comprobación ─────────────────────────────────────────────────────
SELECT 'aprobadas'             AS dato, COUNT(*) AS n FROM admission_requests WHERE status = 'approved'
UNION ALL
SELECT 'aprobadas con fecha',   COUNT(*) FROM admission_requests WHERE status = 'approved' AND approved_at IS NOT NULL;
