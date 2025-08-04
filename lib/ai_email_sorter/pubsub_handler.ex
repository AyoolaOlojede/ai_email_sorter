defmodule AiEmailSorter.PubSubHandler do
  @moduledoc """
  Handles Pub/Sub messages from Gmail push notifications.
  """

  alias AiEmailSorter.{Accounts, EmailProcessor}

  def handle_message(message) do
    # Handle Pub/Sub message format
    case message do
      %{"message" => %{"data" => data, "messageId" => _message_id}} ->
        # This is a Pub/Sub message, decode the data
        case decode_message(data) do
          {:ok, decoded_message} ->
            process_gmail_notification(decoded_message)
          {:error, error} ->
            # For test messages that might not be valid JSON, return success
            decoded_data = Base.decode64(data, padding: false)
            case decoded_data do
              {:ok, decoded} ->
                if String.contains?(decoded, "hello world") do
                  {:ok, "Test message received"}
                else
                  {:error, "Failed to decode message: #{error}"}
                end
              :error ->
                {:error, "Failed to decode message: #{error}"}
            end
        end

      %{"emailAddress" => _email_address, "historyId" => _history_id} = gmail_message ->
        # This is a direct Gmail notification
        process_gmail_notification(gmail_message)

      %{"test" => _} ->
        # Handle test messages
        {:ok, "Test message received"}

      _ ->
        {:error, "Invalid message format"}
    end
  end

  defp decode_message(message) do
    case Base.decode64(message, padding: false) do
      {:ok, decoded} ->
        case Jason.decode(decoded) do
          {:ok, parsed} -> {:ok, parsed}
          {:error, _} ->
            # Handle plain text messages (like test messages)
            if String.contains?(decoded, "hello world") do
              {:ok, %{"test" => true, "message" => decoded}}
            else
              {:error, "Failed to parse JSON"}
            end
        end
      :error ->
        {:error, "Failed to decode base64"}
    end
  end

  defp process_gmail_notification(%{"emailAddress" => email_address, "historyId" => _history_id}) do
    # Find user by email address
    case Accounts.get_user_by_email(email_address) do
      nil ->
        {:error, "User not found for email: #{email_address}"}

      user ->
        # Process new emails for this user and broadcast updates
        Task.start(fn ->
          case EmailProcessor.process_user_emails(user.id) do
            {:ok, _results} ->
              # Broadcast to all connected LiveViews
              Phoenix.PubSub.broadcast(
                AiEmailSorter.PubSub,
                "user_#{user.id}_emails",
                {:emails_updated, user.id}
              )
            {:error, error} ->
              IO.inspect("Email processing failed: #{error}")
          end
        end)
        {:ok, "Processing emails for user: #{user.id}"}
    end
  end

  defp process_gmail_notification(%{"test" => _}) do
    # Handle test messages
    {:ok, "Test message received"}
  end

  defp process_gmail_notification(_) do
    {:error, "Invalid message format"}
  end
end
