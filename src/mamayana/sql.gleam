//// This module contains the code to run the sql queries defined in
//// `./src/mamayana/sql`.
//// > 🐿️ This module was generated automatically using v4.6.0 of
//// > the [squirrel package](https://github.com/giacomocavalieri/squirrel).
////

import gleam/dynamic/decode
import gleam/json.{type Json}
import gleam/time/timestamp.{type Timestamp}
import pog

/// A row you get from running the `count_jobs` query
/// defined in `./src/mamayana/sql/count_jobs.sql`.
///
/// > 🐿️ This type definition was generated automatically using v4.6.0 of the
/// > [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub type CountJobsRow {
  CountJobsRow(count: Int)
}

/// Runs the `count_jobs` query
/// defined in `./src/mamayana/sql/count_jobs.sql`.
///
/// > 🐿️ This function was generated automatically using v4.6.0 of
/// > the [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub fn count_jobs(
  db: pog.Connection,
) -> Result(pog.Returned(CountJobsRow), pog.QueryError) {
  let decoder = {
    use count <- decode.field(0, decode.int)
    decode.success(CountJobsRow(count:))
  }

  "SELECT COUNT(*) FROM mamayana_jobs;
"
  |> pog.query
  |> pog.returning(decoder)
  |> pog.execute(db)
}

/// Runs the `finish_job` query
/// defined in `./src/mamayana/sql/finish_job.sql`.
///
/// > 🐿️ This function was generated automatically using v4.6.0 of
/// > the [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub fn finish_job(
  db: pog.Connection,
  arg_1: Int,
) -> Result(pog.Returned(Nil), pog.QueryError) {
  let decoder = decode.map(decode.dynamic, fn(_) { Nil })

  "UPDATE mamayana_jobs
  SET state = 'completed', completed_at = current_timestamp
WHERE id = $1 AND state = 'executing';
"
  |> pog.query
  |> pog.parameter(pog.int(arg_1))
  |> pog.returning(decoder)
  |> pog.execute(db)
}

/// Runs the `insert_job` query
/// defined in `./src/mamayana/sql/insert_job.sql`.
///
/// > 🐿️ This function was generated automatically using v4.6.0 of
/// > the [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub fn insert_job(
  db: pog.Connection,
  arg_1: String,
  arg_2: Json,
  arg_3: Int,
) -> Result(pog.Returned(Nil), pog.QueryError) {
  let decoder = decode.map(decode.dynamic, fn(_) { Nil })

  "INSERT INTO mamayana_jobs (queue, params, inserted_at, max_attempts, attempt, state)
VALUES ($1, $2, current_timestamp, $3, 0, 'available')
"
  |> pog.query
  |> pog.parameter(pog.text(arg_1))
  |> pog.parameter(pog.text(json.to_string(arg_2)))
  |> pog.parameter(pog.int(arg_3))
  |> pog.returning(decoder)
  |> pog.execute(db)
}

/// A row you get from running the `next_job_to_schedule` query
/// defined in `./src/mamayana/sql/next_job_to_schedule.sql`.
///
/// > 🐿️ This type definition was generated automatically using v4.6.0 of the
/// > [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub type NextJobToScheduleRow {
  NextJobToScheduleRow(next_wakeup_at: Float)
}

/// Runs the `next_job_to_schedule` query
/// defined in `./src/mamayana/sql/next_job_to_schedule.sql`.
///
/// > 🐿️ This function was generated automatically using v4.6.0 of
/// > the [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub fn next_job_to_schedule(
  db: pog.Connection,
) -> Result(pog.Returned(NextJobToScheduleRow), pog.QueryError) {
  let decoder = {
    use next_wakeup_at <- decode.field(0, pog.numeric_decoder())
    decode.success(NextJobToScheduleRow(next_wakeup_at:))
  }

  "SELECT
  EXTRACT(EPOCH FROM schedule_at) AS next_wakeup_at
FROM mamayana_jobs
WHERE state = 'scheduled'
ORDER BY schedule_at ASC
LIMIT 1
"
  |> pog.query
  |> pog.returning(decoder)
  |> pog.execute(db)
}

/// Runs the `schedule_job` query
/// defined in `./src/mamayana/sql/schedule_job.sql`.
///
/// > 🐿️ This function was generated automatically using v4.6.0 of
/// > the [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub fn schedule_job(
  db: pog.Connection,
  arg_1: String,
  arg_2: Json,
  arg_3: Int,
  arg_4: Timestamp,
) -> Result(pog.Returned(Nil), pog.QueryError) {
  let decoder = decode.map(decode.dynamic, fn(_) { Nil })

  "INSERT INTO mamayana_jobs (queue, params, inserted_at, max_attempts, attempt, state, schedule_at)
VALUES ($1, $2, current_timestamp, $3, 0, 'scheduled', $4)
"
  |> pog.query
  |> pog.parameter(pog.text(arg_1))
  |> pog.parameter(pog.text(json.to_string(arg_2)))
  |> pog.parameter(pog.int(arg_3))
  |> pog.parameter(pog.timestamp(arg_4))
  |> pog.returning(decoder)
  |> pog.execute(db)
}

/// Runs the `scheduled_jobs` query
/// defined in `./src/mamayana/sql/scheduled_jobs.sql`.
///
/// > 🐿️ This function was generated automatically using v4.6.0 of
/// > the [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub fn scheduled_jobs(
  db: pog.Connection,
) -> Result(pog.Returned(Nil), pog.QueryError) {
  let decoder = decode.map(decode.dynamic, fn(_) { Nil })

  "UPDATE mamayana_jobs
  SET state = 'available'
WHERE
  state = 'scheduled'
  AND schedule_at < current_timestamp
"
  |> pog.query
  |> pog.returning(decoder)
  |> pog.execute(db)
}

/// A row you get from running the `select_job` query
/// defined in `./src/mamayana/sql/select_job.sql`.
///
/// > 🐿️ This type definition was generated automatically using v4.6.0 of the
/// > [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub type SelectJobRow {
  SelectJobRow(id: Int, params: String)
}

/// Runs the `select_job` query
/// defined in `./src/mamayana/sql/select_job.sql`.
///
/// > 🐿️ This function was generated automatically using v4.6.0 of
/// > the [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub fn select_job(
  db: pog.Connection,
  arg_1: String,
  arg_2: Timestamp,
) -> Result(pog.Returned(SelectJobRow), pog.QueryError) {
  let decoder = {
    use id <- decode.field(0, decode.int)
    use params <- decode.field(1, decode.string)
    decode.success(SelectJobRow(id:, params:))
  }

  "WITH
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
"
  |> pog.query
  |> pog.parameter(pog.text(arg_1))
  |> pog.parameter(pog.timestamp(arg_2))
  |> pog.returning(decoder)
  |> pog.execute(db)
}

/// Runs the `setup` query
/// defined in `./src/mamayana/sql/setup.sql`.
///
/// > 🐿️ This function was generated automatically using v4.6.0 of
/// > the [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub fn setup(db: pog.Connection) -> Result(pog.Returned(Nil), pog.QueryError) {
  let decoder = decode.map(decode.dynamic, fn(_) { Nil })

  "CREATE TABLE mamayana_jobs (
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
"
  |> pog.query
  |> pog.returning(decoder)
  |> pog.execute(db)
}
