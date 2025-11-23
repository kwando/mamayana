import gleam/dynamic/decode
import gleam/json
import gleam/time/duration
import mamayana
import test_utils.{with_connection}

type TestJob {
  TestJob(to: String, subject: String)
}

pub fn queue_test() {
  use conn <- with_connection()
  let queue: mamayana.Queue(TestJob) =
    mamayana.Queue(
      "mail",
      encode: fn(x: TestJob) {
        json.object([
          #("to", json.string(x.to)),
          #("subject", json.string(x.subject)),
        ])
      },
      decode: {
        use to <- decode.field("to", decode.string)
        use subject <- decode.field("subject", decode.string)
        decode.success(TestJob(to:, subject:))
      },
      process: fn(testjobs) {
        echo testjobs as "running"
        Ok(Nil)
      },
      retries: 1,
      timeout: duration.hours(1),
    )

  let assert Ok(_) =
    mamayana.add_job(
      conn,
      queue,
      TestJob(to: "user@example.com", subject: "AWESOME WORK"),
    )

  let assert Ok(_) =
    mamayana.add_job(
      conn,
      queue,
      TestJob(to: "user@example.com", subject: "AWESOME WORK"),
    )

  assert Ok(2) == mamayana.job_count(conn)

  Nil
}
