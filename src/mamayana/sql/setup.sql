CREATE TABLE mamayana_jobs (
  id SERIAL PRIMARY KEY,
  queue TEXT NOT NULL,
  params JSONB NOT NULL,
  state TEXT NOT NULL,

  inserted_at TIMESTAMP NOT NULL,
  timeout_at TIMESTAMP,
  max_attempts INT NOT NULL,
  attempt INT NOT NULL,

  started_at TIMESTAMP,
  schedule_at TIMESTAMP,
  completed_at TIMESTAMP
);
