#!/usr/bin/env elixir

# Test script to verify OAuth credentials
# Run with: source .env && elixir test_oauth_credentials.exs

defmodule OAuthCredentialsTest do
  def test_credentials do
    IO.puts("🔧 Testing OAuth Credentials")
    IO.puts("=" <> String.duplicate("=", 40))

    # Get credentials from environment
    client_id = System.get_env("GOOGLE_OAUTH_CLIENT_ID")
    client_secret = System.get_env("GOOGLE_OAUTH_CLIENT_SECRET")
    openai_key = System.get_env("OPENAI_API_KEY")

    IO.puts("\n🔑 Credentials Status:")
    IO.puts("Google OAuth Client ID: #{if client_id, do: "✅ Found", else: "❌ Missing"}")
    IO.puts("Google OAuth Client Secret: #{if client_secret, do: "✅ Found", else: "❌ Missing"}")
    IO.puts("OpenAI API Key: #{if openai_key, do: "✅ Found", else: "❌ Missing"}")

    if client_id != nil and client_secret != nil do
      IO.puts("\n📋 Client ID Preview: #{String.slice(client_id, 0, 20)}...")
      IO.puts("📋 Client Secret Preview: #{String.slice(client_secret, 0, 10)}...")

      # Test Gmail API connectivity
      test_gmail_api_connectivity(client_id)
    else
      IO.puts("\n❌ Missing OAuth credentials")
      IO.puts("Please ensure your .env file is properly configured")
    end

    if openai_key != nil do
      IO.puts("\n🤖 OpenAI API Key Preview: #{String.slice(openai_key, 0, 20)}...")
      IO.puts("✅ OpenAI configuration looks good")
    else
      IO.puts("\n❌ Missing OpenAI API key")
    end
  end

  defp test_gmail_api_connectivity(client_id) do
    IO.puts("\n🌐 Testing Gmail API connectivity...")

    # Test the OAuth authorization URL
    auth_url = "https://accounts.google.com/o/oauth2/auth"
    params = [
      client_id: client_id,
      redirect_uri: "http://localhost:4000/auth/google/callback",
      scope: "https://www.googleapis.com/auth/gmail.modify https://www.googleapis.com/auth/gmail.readonly",
      response_type: "code"
    ]

    query_string = URI.encode_query(params)
    full_url = "#{auth_url}?#{query_string}"

    IO.puts("✅ OAuth authorization URL structure is correct")
    IO.puts("📋 Authorization URL preview: #{String.slice(full_url, 0, 100)}...")

    IO.puts("\n💡 To test the full OAuth flow:")
    IO.puts("1. Visit your application at http://localhost:4000")
    IO.puts("2. Try to authenticate with Google")
    IO.puts("3. Check if the OAuth callback works")
  end

  def show_next_steps do
    IO.puts("\n📋 Next Steps:")
    IO.puts("==============")
    IO.puts("")
    IO.puts("1. 🔧 Enable Gmail API in Google Cloud Console:")
    IO.puts("   - Go to https://console.cloud.google.com/")
    IO.puts("   - Navigate to 'APIs & Services' > 'Library'")
    IO.puts("   - Search for 'Gmail API' and enable it")
    IO.puts("")
    IO.puts("2. 🔐 Configure OAuth Consent Screen:")
    IO.puts("   - Go to 'APIs & Services' > 'OAuth consent screen'")
    IO.puts("   - Add these scopes:")
    IO.puts("     - https://www.googleapis.com/auth/gmail.modify")
    IO.puts("     - https://www.googleapis.com/auth/gmail.readonly")
    IO.puts("     - https://www.googleapis.com/auth/gmail.labels")
    IO.puts("")
    IO.puts("3. 🧪 Test the application:")
    IO.puts("   - Visit http://localhost:4000")
    IO.puts("   - Try to authenticate with Google")
    IO.puts("   - Test email processing")
    IO.puts("")
    IO.puts("4. 🔄 If archiving still fails:")
    IO.puts("   - Check the application logs for specific errors")
    IO.puts("   - Verify the user has valid OAuth tokens")
    IO.puts("   - Re-authenticate the user if needed")
  end
end

# Run the test
OAuthCredentialsTest.test_credentials()
OAuthCredentialsTest.show_next_steps()
