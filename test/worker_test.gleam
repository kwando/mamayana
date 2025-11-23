import gleam/dynamic/decode
import gleam/erlang/process
import gleam/int
import gleam/io
import gleam/json
import gleam/list
import gleam/time/duration
import gleam/time/timestamp
import mamayana
import mamayana/worker
import test_utils

pub fn worker_test() {
  use conn <- test_utils.with_connection()
  let assert Ok(_) =
    mamayana.start(mamayana.default_config(test_utils.db_conn()))

  let queue =
    mamayana.Queue(
      name: "default",
      decode: decode.string,
      encode: fn(x) { json.string(x) },
      process: fn(input) {
        process.sleep(100)
        io.println_error(input)
        Ok(Nil)
      },
      retries: 3,
      timeout: duration.hours(1),
    )

  let assert Ok(_) =
    mamayana.schedule_job_in(
      conn,
      queue,
      "scheduled job",
      duration.milliseconds(500),
    )
  let assert Ok(_) =
    mamayana.schedule_job_in(
      conn,
      queue,
      "scheduled job",
      duration.milliseconds(1000),
    )
  let assert Ok(_) =
    mamayana.schedule_job_in(
      conn,
      queue,
      "scheduled job",
      duration.milliseconds(3000),
    )

  {
    use _ <- list.each(list.range(1, 20))
    let assert Ok(_) = worker.start(queue, test_utils.db_conn())
  }

  let assert Ok(_) =
    mamayana.schedule_job_at(
      conn,
      queue,
      "scheduled job",
      timestamp.system_time(),
    )

  {
    use x <- list.each(list.range(1, 10))
    let assert Ok(_) =
      mamayana.add_job(conn, queue, "HELLO WORLD" <> int.to_string(x))
  }

  process.sleep(5000)
}
