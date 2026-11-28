-- AL FOLY phone uniqueness migration
-- REVIEW BEFORE RUNNING: inspect the duplicate report first; the unique index
-- intentionally refuses to install while duplicate normalized phone numbers exist.

-- Step 1: review normalized duplicates (do not delete records automatically).
WITH normalized AS (
  SELECT reservation_code, phone,
    CASE
      WHEN regexp_replace(phone, '\[^0-9]', '', 'g') LIKE '0020%' THEN substring(regexp_replace(phone, '\[^0-9]', '', 'g') FROM 5)
      WHEN regexp_replace(phone, '\[^0-9]', '', 'g') LIKE '20%' AND length(regexp_replace(phone, '\[^0-9]', '', 'g')) = 12 THEN substring(regexp_replace(phone, '\[^0-9]', '', 'g') FROM 3)
      WHEN regexp_replace(phone, '\[^0-9]', '', 'g') LIKE '0%' AND length(regexp_replace(phone, '\[^0-9]', '', 'g')) = 11 THEN substring(regexp_replace(phone, '\[^0-9]', '', 'g') FROM 2)
      ELSE regexp_replace(phone, '\[^0-9]', '', 'g')
    END AS normalized_phone
  FROM public.student_reservations
)
SELECT normalized_phone, count(*) AS record_count, array_agg(reservation_code ORDER BY reservation_code) AS reservation_codes
FROM normalized
GROUP BY normalized_phone
HAVING count(*) > 1;

-- Step 2: only after manually resolving any duplicates, run the index below.
CREATE UNIQUE INDEX IF NOT EXISTS student_reservations_phone_normalized_unique
ON public.student_reservations (
  (CASE
    WHEN regexp_replace(phone, '\[^0-9]', '', 'g') LIKE '0020%' THEN substring(regexp_replace(phone, '\[^0-9]', '', 'g') FROM 5)
    WHEN regexp_replace(phone, '\[^0-9]', '', 'g') LIKE '20%' AND length(regexp_replace(phone, '\[^0-9]', '', 'g')) = 12 THEN substring(regexp_replace(phone, '\[^0-9]', '', 'g') FROM 3)
    WHEN regexp_replace(phone, '\[^0-9]', '', 'g') LIKE '0%' AND length(regexp_replace(phone, '\[^0-9]', '', 'g')) = 11 THEN substring(regexp_replace(phone, '\[^0-9]', '', 'g') FROM 2)
    ELSE regexp_replace(phone, '\[^0-9]', '', 'g')
  END)
);
