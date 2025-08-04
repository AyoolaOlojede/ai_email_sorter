#!/usr/bin/env elixir

# Debug script for email archiving issues
# Run with: elixir debug_archiving.exs

# Load the application
Application.ensure_all_started(:ai_email_sorter)

defmodule ArchivingDebug do
  alias AiEmailSorter.{GmailService, TokenService, Accounts}

  def debug_archiving_issue do
    IO.puts("🔍 Debugging Email Archiving Issues")
    IO.puts("=" <> String.duplicate("=", 50))

    # Check if we have any users
    users = Accounts.list_users()
    IO.puts("📊 Found #{length(users)} users")

    if length(users) == 0 do
      IO.puts("❌ No users found. Please create a user first.")
      :ok
    else
      user = List.first(users)
      IO.puts("👤 Testing with user: #{user.email}")

      # Check user's OAuth tokens
      IO.puts("\n🔑 Checking OAuth tokens...")
      IO.puts("Access token: #{if user.access_token, do: "✅ Present", else: "❌ Missing"}")
      IO.puts("Refresh token: #{if user.refresh_token, do: "✅ Present", else: "❌ Missing"}")
      IO.puts("Token expires at: #{user.token_expires_at}")

      # Test token validation
      IO.puts("\n🔄 Testing token validation...")
      case TokenService.get_valid_access_token(user) do
        {:ok, access_token} ->
          IO.puts("✅ Valid access token obtained: #{String.slice(access_token, 0, 20)}...")

          # Test Gmail API connectivity
          test_gmail_api_connectivity(access_token)

          # Test archiving with a sample message ID
          test_archiving_functionality(access_token)

        {:error, error} ->
          IO.puts("❌ Token validation failed: #{error}")
          IO.puts("\n💡 Possible solutions:")
          IO.puts("1. Re-authenticate the user with Gmail")
          IO.puts("2. Check if the refresh token is still valid")
          IO.puts("3. Verify Google OAuth configuration")
      end
    end
  end

  defp test_gmail_api_connectivity(access_token) do
    IO.puts("\n📧 Testing Gmail API connectivity...")

    url = "https://gmail.googleapis.com/gmail/v1/users/me/messages"
    headers = [
      {"Authorization", "Bearer #{access_token}"},
      {"Content-Type", "application/json"}
    ]
    params = [maxResults: 1]

    case HTTPoison.get(url, headers, params: params) do
      {:ok, %{status_code: 200, body: body}} ->
        IO.puts("✅ Gmail API connection successful")
        case Jason.decode(body) do
          {:ok, %{"messages" => messages}} ->
            IO.puts("📬 Found #{length(messages)} messages")
            if length(messages) > 0 do
              message_id = List.first(messages)["id"]
              IO.puts("📝 Sample message ID: #{message_id}")
              test_archive_specific_message(access_token, message_id)
            end
          {:ok, _} ->
            IO.puts("📭 No messages found")
          {:error, _} ->
            IO.puts("❌ Failed to parse Gmail response")
        end

      {:ok, %{status_code: 401}} ->
        IO.puts("❌ Unauthorized - Token may be invalid or expired")
        IO.puts("💡 Try refreshing the user's OAuth tokens")

      {:ok, %{status_code: 403}} ->
        IO.puts("❌ Forbidden - Missing Gmail API permissions")
        IO.puts("💡 Ensure the app has Gmail API access enabled")

      {:ok, %{status_code: status_code}} ->
        IO.puts("❌ Gmail API error: #{status_code}")

      {:error, error} ->
        IO.puts("❌ Network error: #{inspect(error)}")
    end
  end

  defp test_archiving_functionality(access_token) do
    IO.puts("\n🗂️ Testing archiving functionality...")

    # Test with a dummy message ID (this will fail but shows the API call structure)
    test_message_id = "test_message_123"

    url = "https://gmail.googleapis.com/gmail/v1/users/me/messages/#{test_message_id}/modify"
    headers = [
      {"Authorization", "Bearer #{access_token}"},
      {"Content-Type", "application/json"}
    ]
    body = Jason.encode!(%{removeLabelIds: ["INBOX"]})

    case HTTPoison.post(url, body, headers) do
      {:ok, %{status_code: 404}} ->
        IO.puts("✅ Archive API call structure is correct (404 expected for test message)")
        IO.puts("📋 Archive request details:")
        IO.puts("   URL: #{url}")
        IO.puts("   Headers: #{inspect(headers)}")
        IO.puts("   Body: #{body}")

      {:ok, %{status_code: status_code}} ->
        IO.puts("❌ Unexpected status code: #{status_code}")

      {:error, error} ->
        IO.puts("❌ Archive API call failed: #{inspect(error)}")
    end
  end

  defp test_archive_specific_message(access_token, message_id) do
    IO.puts("\n📤 Testing archive for message: #{message_id}")

    case GmailService.archive_email_with_token(access_token, message_id) do
      {:ok, result} ->
        IO.puts("✅ Archive successful: #{result}")

      {:error, error} ->
        IO.puts("❌ Archive failed: #{error}")
        IO.puts("\n🔍 Common archiving issues:")
        IO.puts("1. Message already archived")
        IO.puts("2. Insufficient Gmail API permissions")
        IO.puts("3. Message ID is invalid")
        IO.puts("4. Token has expired")
    end
  end

  def check_gmail_api_permissions do
    IO.puts("\n🔐 Checking Gmail API permissions...")
    IO.puts("Required scopes:")
    IO.puts("- https://www.googleapis.com/auth/gmail.modify")
    IO.puts("- https://www.googleapis.com/auth/gmail.readonly")
    IO.puts("- https://www.googleapis.com/auth/gmail.labels")

    IO.puts("\n💡 To fix permission issues:")
    IO.puts("1. Go to Google Cloud Console")
    IO.puts("2. Enable Gmail API for your project")
    IO.puts("3. Configure OAuth consent screen")
    IO.puts("4. Add required scopes to your OAuth configuration")
  end

  def check_oauth_configuration do
    IO.puts("\n⚙️ Checking OAuth configuration...")

    client_id = Application.get_env(:ai_email_sorter, :google_oauth_client_id)
    client_secret = Application.get_env(:ai_email_sorter, :google_oauth_client_secret)

    IO.puts("Client ID: #{if client_id, do: "✅ Configured", else: "❌ Missing"}")
    IO.puts("Client Secret: #{if client_secret, do: "✅ Configured", else: "❌ Missing"}")

    if is_nil(client_id) or is_nil(client_secret) do
      IO.puts("\n💡 To configure OAuth:")
      IO.puts("1. Add to config/dev.exs:")
      IO.puts("   config :ai_email_sorter, :google_oauth_client_id, \"your_client_id\"")
      IO.puts("   config :ai_email_sorter, :google_oauth_client_secret, \"your_client_secret\"")
    end
  end
end

# Run the debug
ArchivingDebug.debug_archiving_issue()
ArchivingDebug.check_gmail_api_permissions()
ArchivingDebug.check_oauth_configuration()
