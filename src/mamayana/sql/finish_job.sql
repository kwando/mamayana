UPDATE mamayana_jobs
  SET state = 'completed', completed_at = current_timestamp
WHERE id = $1 AND state = 'executing';
