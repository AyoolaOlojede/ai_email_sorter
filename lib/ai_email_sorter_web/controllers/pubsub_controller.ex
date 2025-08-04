defmodule AiEmailSorterWeb.PubSubController do
  use AiEmailSorterWeb, :controller

  alias AiEmailSorter.PubSubHandler

  def push(conn, _params) do
    # Get the raw body
    {:ok, body, _conn} = read_body(conn)

    case Jason.decode(body) do
      {:ok, %{"message" => %{"data" => data, "messageId" => _message_id}}} ->
        # Process the message
        case PubSubHandler.handle_message(data) do
          {:ok, result} ->
            conn
            |> put_status(:ok)
            |> json(%{status: "success", message: result})

          {:error, error} ->
            conn
            |> put_status(:bad_request)
            |> json(%{status: "error", message: error})
        end

      {:ok, _} ->
        conn
        |> put_status(:ok)
        |> json(%{status: "success", message: "Webhook received (no message data)"})

      {:error, error} ->
        # Log the error for debugging
        IO.inspect("Webhook JSON parse error: #{inspect(error)}")
        IO.inspect("Body: #{body}")

        conn
        |> put_status(:bad_request)
        |> json(%{status: "error", message: "Invalid JSON"})
    end
  end
end
