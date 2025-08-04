defmodule AiEmailSorterWeb.GmailWebhookController do
  use AiEmailSorterWeb, :controller

  def receive(conn, _params) do
    # Get the raw body
    {:ok, body, _conn} = read_body(conn)

    case Jason.decode(body) do
      {:ok, _} ->
        conn
        |> put_status(:ok)
        |> json(%{status: "success", message: "Gmail webhook working!"})

      {:error, _} ->
        conn
        |> put_status(:bad_request)
        |> json(%{status: "error", message: "Invalid JSON"})
    end
  end
end
