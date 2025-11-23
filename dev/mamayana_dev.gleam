import gleam/erlang/process
import mamayana
import mamayana/config
import pog

pub fn main() {
  let pool_name = process.new_name("mamayana_pool")

  let assert Ok(_db_pool) =
    pog.default_config(pool_name)
    |> pog.database("mamayana")
    |> pog.start()

  let assert Ok(_) =
    config.Config(pool_name:, schedule_poll_interval_ms: 10_000)
    |> mamayana.start()

  process.sleep_forever()
}
