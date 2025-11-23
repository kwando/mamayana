INSERT INTO mamayana_jobs (queue, params, inserted_at, max_attempts, attempt, state, schedule_at)
VALUES ($1, $2, current_timestamp, $3, 0, 'scheduled', $4)
