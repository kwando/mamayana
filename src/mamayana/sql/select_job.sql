WITH
available_jobs AS (
  SELECT id
  FROM mamayana_jobs
  WHERE
    state = 'available'
    AND queue = $1
  LIMIT 1
  FOR UPDATE SKIP LOCKED
)

UPDATE mamayana_jobs
  SET state = 'executing',
  attempt = attempt + 1,
  started_at = current_timestamp,
  timeout_at = $2,
  completed_at = NULL
WHERE
  id IN(SELECT id FROM available_jobs)
  AND attempt < max_attempts
RETURNING id, params
