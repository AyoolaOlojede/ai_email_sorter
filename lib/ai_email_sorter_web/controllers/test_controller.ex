defmodule AiEmailSorterWeb.TestController do
  use AiEmailSorterWeb, :controller

  def webhook_test(conn, _params) do
    conn
    |> put_status(:ok)
    |> json(%{status: "success", message: "Test webhook working!"})
  end
end
