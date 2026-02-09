# config/config.exs
import Config

config :elixir_server, ElixirServer.Repo,
  username: "cocozip",     # MySQLのユーザー名
  password: "BB4-QerHVORyNIzr", # MySQLのパスワード
  database: "zipcode_db", # データベース名
  hostname: "127.0.0.1",
  show_sensitive_data_on_connection_error: true,
  pool_size: 10

config :elixir_server,
  ecto_repos: [ElixirServer.Repo]
