defmodule ElixirServer.Router do
  use Plug.Router
  import EEx

  @template_path Path.expand("templates/index.eex", __DIR__)

  plug Plug.Parsers, parsers: [:urlencoded], pass: ["*/*"]
  plug :match
  plug :dispatch

  get "/" do
    conn = fetch_query_params(conn)
    q_zip = conn.params["q"] || ""
    q_addr = conn.params["addr"] || ""

    # テーブル名を zipcode に修正
    {sql, params} = cond do
      q_zip != "" ->
        search_term = q_zip <> "%"
        {"SELECT zipcode, prefectures, city, town FROM zipcode WHERE zipcode LIKE ? LIMIT 100", [search_term]}
      
      q_addr != "" ->
        search_term = "%" <> q_addr <> "%"
        {"SELECT zipcode, prefectures, city, town FROM zipcode WHERE CONCAT(prefectures, city, town) LIKE ? LIMIT 100", [search_term]}
      
      true ->
        {nil, []}
    end

    rows = if sql do
      case Ecto.Adapters.SQL.query(ElixirServer.Repo, sql, params) do
        {:ok, result} -> result.rows
        _ -> []
      end
    else
      []
    end

    vars = [q_zip: q_zip, q_addr: q_addr, rows: rows]
    html = EEx.eval_file(@template_path, vars)

    conn
    |> put_resp_content_type("text/html")
    |> send_resp(200, html)
  end

  match _ do
    send_resp(conn, 404, "Not Found")
  end
end
