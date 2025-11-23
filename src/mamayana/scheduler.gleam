import gleam/erlang/process
import gleam/float
import gleam/int
import gleam/otp/actor
import gleam/otp/supervision
import gleam/string
import gleam/time/timestamp
import logging
import mamayana/config
import mamayana/sql
import pog

pub fn supervised(config: config.Config) {
  supervision.worker(fn() { start(config) })
}

pub type Msg {
  MakeScheduledJobsAvailable
}

pub fn start(config: config.Config) {
  actor.new_with_initialiser(1000, fn(subject) {
    actor.send(subject, MakeScheduledJobsAvailable)
    actor.initialised(subject)
    |> Ok
  })
  |> actor.on_message(fn(state, msg: Msg) {
    case msg {
      MakeScheduledJobsAvailable -> {
        logging.log(logging.Debug, "looking for jobs to schedule")
        let conn = pog.named_connection(config.pool_name)
        let assert Ok(pog.Returned(affected_jobs, _)) = sql.scheduled_jobs(conn)

        case affected_jobs > 0 {
          True ->
            logging.log(
              logging.Debug,
              int.to_string(affected_jobs) <> " jobs made available",
            )
          False -> Nil
        }

        let sleep_time = case sql.next_job_to_schedule(conn) {
          Error(err) -> {
            logging.log(
              logging.Error,
              "database when trying to find timeout for next job to schedule\n"
                <> string.inspect(err),
            )
            config.schedule_poll_interval_ms
          }
          Ok(pog.Returned(1, [ts])) -> {
            echo ts
            {
              ts.next_wakeup_at
              -. {
                timestamp.system_time()
                |> timestamp.to_unix_seconds()
              }
            }
            |> echo
            |> float.multiply(1000.0)
            |> float.round
            |> int.clamp(0, config.schedule_poll_interval_ms)
            |> echo as "sleep time"
          }
          Ok(pog.Returned(0, _)) -> config.schedule_poll_interval_ms
          _ -> config.schedule_poll_interval_ms
        }

        process.send_after(state, sleep_time, MakeScheduledJobsAvailable)
        actor.continue(state)
      }
    }
  })
  |> actor.start()
}
