#!/usr/bin/env elixir

# Script to verify OAuth setup and help diagnose 401 invalid_client errors
# Run with: source .env && elixir verify_oauth_setup.exs

defmodule OAuthSetupVerifier do
  defp read_env_file do
    case File.read(".env") do
      {:ok, content} ->
        lines = String.split(content, "\n")
        client_id = extract_value(lines, "GOOGLE_OAUTH_CLIENT_ID")
        client_secret = extract_value(lines, "GOOGLE_OAUTH_CLIENT_SECRET")
        {client_id, client_secret}
      {:error, _} ->
        {nil, nil}
    end
  end

  defp extract_value(lines, key) do
    lines
    |> Enum.find(fn line -> String.starts_with?(line, key <> "=") end)
    |> case do
      nil -> nil
      line ->
        [_, value] = String.split(line, "=", parts: 2)
        String.trim(value)
    end
  end

  def verify_setup do
    IO.puts("🔍 Verifying OAuth Setup")
    IO.puts("=" <> String.duplicate("=", 40))

    # Read credentials from .env file
    {client_id, client_secret} = read_env_file()

    IO.puts("\n📋 Current Configuration:")
    IO.puts("Client ID: #{client_id}")
    IO.puts("Client Secret: #{String.slice(client_secret || "", 0, 10)}...")

    if client_id && client_secret do
      verify_credentials_format(client_id, client_secret)
      verify_redirect_uri()
      check_common_issues()
    else
      IO.puts("\n❌ Missing OAuth credentials in environment")
      IO.puts("Make sure to run: source .env")
    end
  end

  defp verify_credentials_format(client_id, client_secret) do
    IO.puts("\n🔍 Verifying Credential Format:")

    # Check Client ID format
    if String.ends_with?(client_id, ".apps.googleusercontent.com") do
      IO.puts("✅ Client ID format is correct")
    else
      IO.puts("❌ Client ID format is incorrect")
      IO.puts("   Should end with: .apps.googleusercontent.com")
    end

    # Check Client Secret format
    if String.starts_with?(client_secret, "GOCSPX-") do
      IO.puts("✅ Client Secret format is correct")
    else
      IO.puts("❌ Client Secret format is incorrect")
      IO.puts("   Should start with: GOCSPX-")
    end
  end

  defp verify_redirect_uri do
    IO.puts("\n🔍 Redirect URI Configuration:")
    IO.puts("Expected redirect URI: http://localhost:4000/auth/google/callback")
    IO.puts("\n📋 In Google Cloud Console:")
    IO.puts("1. Go to APIs & Services > Credentials")
    IO.puts("2. Click on your OAuth 2.0 Client ID")
    IO.puts("3. Verify 'Authorized redirect URIs' contains:")
    IO.puts("   http://localhost:4000/auth/google/callback")
  end

  defp check_common_issues do
    IO.puts("\n🔍 Common Issues to Check:")
    IO.puts("1. Gmail API not enabled:")
    IO.puts("   - Go to APIs & Services > Library")
    IO.puts("   - Search for 'Gmail API' and enable it")

    IO.puts("\n2. OAuth Consent Screen not configured:")
    IO.puts("   - Go to APIs & Services > OAuth consent screen")
    IO.puts("   - Add these scopes:")
    IO.puts("     - https://www.googleapis.com/auth/gmail.modify")
    IO.puts("     - https://www.googleapis.com/auth/gmail.readonly")
    IO.puts("     - https://www.googleapis.com/auth/userinfo.email")
    IO.puts("     - https://www.googleapis.com/auth/userinfo.profile")

    IO.puts("\n3. Application type mismatch:")
    IO.puts("   - OAuth client should be 'Web application' type")
    IO.puts("   - Not 'Desktop app' or 'Android'")

    IO.puts("\n4. Project selection:")
    IO.puts("   - Make sure you're in the correct Google Cloud project")
    IO.puts("   - Check the project ID matches your credentials")
  end

  def test_oauth_flow do
    IO.puts("\n🧪 Testing OAuth Flow:")
    {client_id, _client_secret} = read_env_file()

    if client_id do
      redirect_uri = "http://localhost:4000/auth/google/callback"
      scope = "https://www.googleapis.com/auth/gmail.modify https://www.googleapis.com/auth/userinfo.email https://www.googleapis.com/auth/userinfo.profile"

      oauth_url = "https://accounts.google.com/o/oauth2/v2/auth?" <>
        URI.encode_query(%{
          client_id: client_id,
          redirect_uri: redirect_uri,
          response_type: "code",
          scope: scope,
          access_type: "offline",
          prompt: "consent"
        })

      IO.puts("✅ OAuth URL generated successfully")
      IO.puts("📋 Test URL preview: #{String.slice(oauth_url, 0, 100)}...")
      IO.puts("\n💡 To test:")
      IO.puts("1. Visit: http://localhost:4000")
      IO.puts("2. Click 'Sign in with Google'")
      IO.puts("3. Check for specific error messages")
    else
      IO.puts("❌ Cannot test OAuth flow - missing client ID")
    end
  end
end

# Run the verification
OAuthSetupVerifier.verify_setup()
OAuthSetupVerifier.test_oauth_flow()

IO.puts("\n" <> String.duplicate("=", 50))
IO.puts("🔧 If you're still getting 401 invalid_client:")
IO.puts("1. Double-check your Client ID and Secret")
IO.puts("2. Verify redirect URI in Google Cloud Console")
IO.puts("3. Make sure Gmail API is enabled")
IO.puts("4. Check OAuth consent screen configuration")
IO.puts("5. Try creating a new OAuth client if issues persist")
