# /home/coco/src/elixir_server/lib/elixir_server/application.ex

defmodule ElixirServer.Application do
  use Application

  @impl true
  def start(_type, _args) do
    children = [
      # 1. DB接続を最初に起動
      ElixirServer.Repo,
      # 2. Webサーバーを起動
      {Plug.Cowboy, scheme: :http, plug: ElixirServer.Router, options: [port: 8094]}
    ]

    # 戦略を :one_for_one に設定
    opts = [strategy: :one_for_one, name: ElixirServer.Supervisor]
    Supervisor.start_link(children, opts)
  end
end
