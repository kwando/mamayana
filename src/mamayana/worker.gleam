import gleam/erlang/process.{type Subject}
import gleam/int
import gleam/json
import gleam/list
import gleam/otp/actor
import gleam/string
import gleam/time/timestamp
import logging
import mamayana.{type Queue}
import mamayana/sql
import pog

pub opaque type Message {
  Poll
}

type State(a) {
  State(
    self: Subject(Message),
    queue: Queue(a),
    pool_name: process.Name(pog.Message),
  )
}

pub fn start(queue: Queue(q), pool_name: process.Name(pog.Message)) {
  actor.new_with_initialiser(1000, fn(subject) {
    actor.send(subject, Poll)
    actor.initialised(State(self: subject, queue:, pool_name:))
    |> Ok
  })
  |> actor.on_message(handle_message)
  |> actor.start()
}

fn handle_message(state: State(a), value: Message) {
  case value {
    Poll -> {
      let conn =
        state.pool_name
        |> pog.named_connection()

      case
        sql.select_job(
          conn,
          state.queue.name,
          timestamp.system_time() |> timestamp.add(state.queue.timeout),
        )
      {
        Error(_) -> {
          Nil
        }
        Ok(pog.Returned(0, _)) -> {
          process.send_after(state.self, 1000, Poll)
          Nil
        }
        Ok(jobs) -> {
          list.each(jobs.rows, fn(job) {
            logging.log(
              logging.Debug,
              string.inspect(process.self())
                <> " running job "
                <> int.to_string(job.id)
                <> " ",
            )
            case perform_job(state.queue, job) {
              Error(err) -> {
                logging.log(logging.Warning, string.inspect(err))
              }
              Ok(_) -> {
                let assert Ok(_) = sql.finish_job(conn, job.id)
                Nil
              }
            }
          })

          actor.send(state.self, Poll)
        }
      }
      actor.continue(state)
    }
  }
}

type WorkerError {
  DecodeError(json.DecodeError)
  ProcessError
}

fn perform_job(queue: Queue(a), job: sql.SelectJobRow) {
  case json.parse(job.params, queue.decode) {
    Ok(params) -> {
      case queue.process(params) {
        Error(_) -> Error(ProcessError)
        Ok(_) -> Ok(Nil)
      }
    }
    Error(err) -> Error(DecodeError(err))
  }
}
