import gleam/dynamic/decode.{type Decoder}
import gleam/erlang/process
import gleam/int
import gleam/json
import gleam/option
import gleam/result
import gleam/time/duration
import gleam/time/timestamp.{type Timestamp}
import logging
import mamayana/config.{type Config, Config}
import mamayana/sql
import mamayana/supervisor
import pog

pub type MamayanaError {
  DecodeError(json.DecodeError)
  RunError
  DatabaseError(pog.QueryError)
  GenericError(String)
}

pub type Queue(job_kind) {
  Queue(
    name: String,
    decode: Decoder(job_kind),
    encode: fn(job_kind) -> json.Json,
    process: fn(job_kind) -> Result(Nil, Nil),
    retries: Int,
    timeout: duration.Duration,
  )
}

pub fn default_config(pool_name) {
  Config(pool_name:, schedule_poll_interval_ms: 2000)
}

pub fn add_job(conn: pog.Connection, queue: Queue(a), job: a) {
  logging.log(logging.Debug, "adding new job")
  let params = queue.encode(job)

  use _ <- result.try(
    sql.insert_job(conn, queue.name, params, int.min(queue.retries, 1))
    |> result.map_error(DatabaseError),
  )
  Ok(Nil)
}

pub fn schedule_job_at(
  conn: pog.Connection,
  queue: Queue(a),
  job: a,
  schedule_at: Timestamp,
) {
  logging.log(logging.Debug, "adding new job")
  let params = queue.encode(job)

  use _ <- result.try(
    sql.schedule_job(
      conn,
      queue.name,
      params,
      int.min(queue.retries, 1),
      schedule_at,
    )
    |> result.map_error(DatabaseError),
  )
  Ok(Nil)
}

pub fn schedule_job_in(
  conn: pog.Connection,
  queue: Queue(a),
  job: a,
  delay: duration.Duration,
) {
  schedule_job_at(
    conn,
    queue,
    job,
    timestamp.system_time()
      |> timestamp.add(delay),
  )
}

pub fn job_count(conn: pog.Connection) {
  case sql.count_jobs(conn) {
    Error(err) -> Error(DatabaseError(err))
    Ok(pog.Returned(count: 1, rows: [sql.CountJobsRow(count)])) -> Ok(count)
    _ -> Error(GenericError("unexpected number of rows returned"))
  }
}

pub fn start(config: Config) {
  logging.configure()
  logging.set_level(logging.Debug)
  supervisor.start(config)
}
