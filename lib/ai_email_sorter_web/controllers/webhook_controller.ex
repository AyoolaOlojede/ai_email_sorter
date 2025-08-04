defmodule AiEmailSorterWeb.WebhookController do
  use AiEmailSorterWeb, :controller

  def pubsub_push(conn, params) do
    # Debug: log the params
    IO.inspect("Params in pubsub_push: #{inspect(params)}")

    # Process the Pub/Sub message
    case AiEmailSorter.PubSubHandler.handle_message(params) do
      {:ok, result} ->
        conn
        |> put_status(:ok)
        |> json(%{status: "success", message: "Message processed", result: result})

      {:error, error} ->
        conn
        |> put_status(:internal_server_error)
        |> json(%{status: "error", message: "Failed to process message: #{inspect(error)}"})
    end
  end

  def test(conn, _params) do
    conn
    |> put_status(:ok)
    |> json(%{status: "success", message: "Test endpoint working!"})
  end

    def setup_watch(conn, _params) do
    # This is a test endpoint to manually trigger Gmail watch setup
    # In production, this should be removed or protected

    # Get the first user (for testing purposes)
    case AiEmailSorter.Accounts.list_users() do
      [user | _] ->
        IO.inspect("Testing Gmail watch setup for user: #{user.email}")
        case AiEmailSorter.GmailWatchManager.setup_watch_for_user(user) do
          {:ok, message} ->
            conn
            |> put_status(:ok)
            |> json(%{status: "success", message: message})

          {:error, error} ->
            conn
            |> put_status(:internal_server_error)
            |> json(%{status: "error", error: error, user_email: user.email})
        end

      [] ->
        conn
        |> put_status(:not_found)
        |> json(%{status: "error", error: "No users found. Please sign in first at http://localhost:4000"})
    end
  end

  def test_email_processing(conn, _params) do
    # This is a test endpoint to manually trigger email processing
    # In production, this should be removed or protected

    case AiEmailSorter.Accounts.list_users() do
      [user | _] ->
        Task.start(fn ->
          case AiEmailSorter.EmailProcessor.process_user_emails(user.id) do
            {:ok, results} ->
              # Broadcast to all connected LiveViews
              Phoenix.PubSub.broadcast(
                AiEmailSorter.PubSub,
                "user_#{user.id}_emails",
                {:emails_updated, user.id}
              )
              IO.inspect("Email processing complete: #{results.successful} successful, #{results.failed} failed")
            {:error, error} ->
              IO.inspect("Email processing failed: #{error}")
          end
        end)

        conn
        |> put_status(:ok)
        |> json(%{status: "success", message: "Email processing started for user: #{user.email}"})

      [] ->
        conn
        |> put_status(:not_found)
        |> json(%{status: "error", error: "No users found"})
    end
  end
end
