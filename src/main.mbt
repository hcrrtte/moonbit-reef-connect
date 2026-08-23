///|
/// Entrypoint for MoonBit Coral Reef Larval Dispersal & MPA Network Connectivity Analysis
fn main {
  let args = @env.args()
  let mut command = "sim"
  for arg in args {
    match arg {
      "sim" | "run" | "json" | "geojson" | "csv" | "benchmark" | "bench" =>
        command = arg
      _ => ()
    }
  }
  @cli.execute_cli_command(command)
}
