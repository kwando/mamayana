import gleam/otp/static_supervisor as supervisor
import mamayana/config
import mamayana/scheduler

pub fn start(config: config.Config) {
  supervisor.new(supervisor.OneForOne)
  |> supervisor.add(scheduler.supervised(config))
  |> supervisor.start()
}
