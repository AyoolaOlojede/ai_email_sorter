#!/usr/bin/env elixir

# Simple debug script for email archiving issues
# Run with: elixir simple_archiving_debug.exs

defmodule SimpleArchivingDebug do
  def debug_archiving_issue do
    IO.puts("🔍 Simple Email Archiving Debug")
    IO.puts("=" <> String.duplicate("=", 50))

    # Test the archive function with a dummy token and message ID
    test_archive_with_dummy_data()

    # Show common archiving issues and solutions
    show_common_issues()
  end

  defp test_archive_with_dummy_data do
    IO.puts("\n🧪 Testing archive function with dummy data...")

    # This will fail but shows the API call structure
    dummy_token = "dummy_token_123"
    dummy_message_id = "dummy_message_456"

    url = "https://gmail.googleapis.com/gmail/v1/users/me/messages/#{dummy_message_id}/modify"
    headers = [
      {"Authorization", "Bearer #{dummy_token}"},
      {"Content-Type", "application/json"}
    ]
    body = Jason.encode!(%{removeLabelIds: ["INBOX"]})

    IO.puts("📤 Archive API call details:")
    IO.puts("   URL: #{url}")
    IO.puts("   Headers: #{inspect(headers)}")
    IO.puts("   Body: #{body}")

    case HTTPoison.post(url, body, headers) do
      {:ok, %{status_code: 401}} ->
        IO.puts("✅ API call structure is correct (401 expected for dummy token)")
      {:ok, %{status_code: status_code}} ->
        IO.puts("📊 Status code: #{status_code}")
      {:error, error} ->
        IO.puts("❌ Network error: #{inspect(error)}")
    end
  end

  defp show_common_issues do
    IO.puts("\n🔍 Common Email Archiving Issues:")
    IO.puts("=" <> String.duplicate("=", 50))

    IO.puts("\n1. ❌ 401 Unauthorized")
    IO.puts("   Cause: Invalid or expired access token")
    IO.puts("   Solution: Refresh the user's OAuth tokens")
    IO.puts("   Code: TokenService.refresh_access_token(user)")

    IO.puts("\n2. ❌ 403 Forbidden")
    IO.puts("   Cause: Insufficient Gmail API permissions")
    IO.puts("   Solution: Enable Gmail API and add required scopes")
    IO.puts("   Required scopes:")
    IO.puts("   - https://www.googleapis.com/auth/gmail.modify")
    IO.puts("   - https://www.googleapis.com/auth/gmail.readonly")

    IO.puts("\n3. ❌ 404 Not Found")
    IO.puts("   Cause: Message ID is invalid or message already archived")
    IO.puts("   Solution: Verify message ID or handle gracefully")

    IO.puts("\n4. ❌ Network Errors")
    IO.puts("   Cause: Internet connectivity or DNS issues")
    IO.puts("   Solution: Check network connection and firewall settings")

    IO.puts("\n5. ❌ OAuth Configuration Missing")
    IO.puts("   Cause: Missing Google OAuth client credentials")
    IO.puts("   Solution: Configure in config/dev.exs:")
    IO.puts("   config :ai_email_sorter, :google_oauth_client_id, \"your_client_id\"")
    IO.puts("   config :ai_email_sorter, :google_oauth_client_secret, \"your_client_secret\"")

    IO.puts("\n💡 Debugging Steps:")
    IO.puts("1. Check if user has valid OAuth tokens")
    IO.puts("2. Verify Gmail API is enabled in Google Cloud Console")
    IO.puts("3. Ensure OAuth consent screen has required scopes")
    IO.puts("4. Test with a real Gmail account")
    IO.puts("5. Check application logs for detailed error messages")
  end

  def check_oauth_configuration do
    IO.puts("\n⚙️ Checking OAuth Configuration...")

    client_id = Application.get_env(:ai_email_sorter, :google_oauth_client_id)
    client_secret = Application.get_env(:ai_email_sorter, :google_oauth_client_secret)

    IO.puts("Client ID: #{if client_id, do: "✅ Configured", else: "❌ Missing"}")
    IO.puts("Client Secret: #{if client_secret, do: "✅ Configured", else: "❌ Missing"}")

    if is_nil(client_id) or is_nil(client_secret) do
      IO.puts("\n💡 To configure OAuth:")
      IO.puts("1. Go to Google Cloud Console")
      IO.puts("2. Create OAuth 2.0 credentials")
      IO.puts("3. Add to config/dev.exs:")
      IO.puts("   config :ai_email_sorter, :google_oauth_client_id, \"your_client_id\"")
      IO.puts("   config :ai_email_sorter, :google_oauth_client_secret, \"your_client_secret\"")
    end
  end
end

# Run the debug
SimpleArchivingDebug.debug_archiving_issue()
SimpleArchivingDebug.check_oauth_configuration()
