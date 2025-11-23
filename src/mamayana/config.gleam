import gleam/erlang/process
import pog

pub type Config {
  Config(pool_name: process.Name(pog.Message), schedule_poll_interval_ms: Int)
}
