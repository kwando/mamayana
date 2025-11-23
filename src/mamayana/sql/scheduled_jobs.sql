UPDATE mamayana_jobs
  SET state = 'available'
WHERE
  state = 'scheduled'
  AND schedule_at < current_timestamp
