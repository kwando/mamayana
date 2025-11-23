SELECT
  EXTRACT(EPOCH FROM schedule_at) AS next_wakeup_at
FROM mamayana_jobs
WHERE state = 'scheduled'
ORDER BY schedule_at ASC
LIMIT 1
