import gleam/erlang/process
import global_value
import mamayana/sql
import pog

pub fn with_connection(callback) {
  callback(pog.named_connection(db_conn()))
}

pub fn db_conn() {
  global_value.create_with_unique_name("db_conn", fn() {
    let name = process.new_name("mamayana_test")
    let assert Ok(_db) =
      pog.default_config(name)
      |> pog.database("mamayana_test")
      |> pog.start

    let assert Ok(_) = setup_mamayana(pog.named_connection(name))
    name
  })
}

fn setup_mamayana(conn: pog.Connection) {
  let assert Ok(_) =
    pog.query("DROP TABLE IF EXISTS mamayana_jobs")
    |> pog.execute(conn)

  let assert Ok(_) = sql.setup(conn)
}
