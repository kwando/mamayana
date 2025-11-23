INSERT INTO mamayana_jobs (queue, params, inserted_at, max_attempts, attempt, state)
VALUES ($1, $2, current_timestamp, $3, 0, 'available')
