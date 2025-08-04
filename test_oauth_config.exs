#!/usr/bin/env elixir

# Test script for OAuth configuration
# Run with: elixir test_oauth_config.exs

defmodule OAuthConfigTest do
  def test_configuration do
    IO.puts("🔧 Testing OAuth Configuration")
    IO.puts("=" <> String.duplicate("=", 40))

    # Test environment variables
    test_environment_variables()
    
    # Test application configuration
    test_application_config()
    
    # Test OAuth endpoints
    test_oauth_endpoints()
  end

  defp test_environment_variables do
    IO.puts("\n🔑 Environment Variables:")
    
    client_id = System.get_env("GOOGLE_OAUTH_CLIENT_ID")
    client_secret = System.get_env("GOOGLE_OAUTH_CLIENT_SECRET")
    openai_key = System.get_env("OPENAI_API_KEY")
    
    IO.puts("GOOGLE_OAUTH_CLIENT_ID: #{if client_id, do: "✅ Set", else: "❌ Missing"}")
    IO.puts("GOOGLE_OAUTH_CLIENT_SECRET: #{if client_secret, do: "✅ Set", else: "❌ Missing"}")
    IO.puts("OPENAI_API_KEY: #{if openai_key, do: "✅ Set", else: "❌ Missing"}")
    
    if is_nil(client_id) or is_nil(client_secret) do
      IO.puts("\n💡 To set environment variables:")
      IO.puts("export GOOGLE_OAUTH_CLIENT_ID=\"your_client_id\"")
      IO.puts("export GOOGLE_OAUTH_CLIENT_SECRET=\"your_client_secret\"")
    end
  end

  defp test_application_config do
    IO.puts("\n⚙️ Application Configuration:")
    
    # Load the application to access configuration
    Application.ensure_all_started(:ai_email_sorter)
    
    client_id = Application.get_env(:ai_email_sorter, :google_oauth_client_id)
    client_secret = Application.get_env(:ai_email_sorter, :google_oauth_client_secret)
    
    IO.puts("Google OAuth Client ID: #{if client_id, do: "✅ Configured", else: "❌ Missing"}")
    IO.puts("Google OAuth Client Secret: #{if client_secret, do: "✅ Configured", else: "❌ Missing"}")
    
    if client_id == "your_google_oauth_client_id_here" or client_secret == "your_google_oauth_client_secret_here" do
      IO.puts("\n⚠️ Using placeholder values. Please set real OAuth credentials.")
    end
  end

  defp test_oauth_endpoints do
    IO.puts("\n🌐 OAuth Endpoints:")
    IO.puts("Authorization URL: https://accounts.google.com/o/oauth2/auth")
    IO.puts("Token URL: https://oauth2.googleapis.com/token")
    IO.puts("Gmail API Base: https://gmail.googleapis.com/gmail/v1/users/me")
    
    IO.puts("\n📋 Required Scopes:")
    IO.puts("- https://www.googleapis.com/auth/gmail.modify")
    IO.puts("- https://www.googleapis.com/auth/gmail.readonly")
    IO.puts("- https://www.googleapis.com/auth/gmail.labels")
    IO.puts("- https://www.googleapis.com/auth/userinfo.email")
    IO.puts("- https://www.googleapis.com/auth/userinfo.profile")
  end

  def show_setup_instructions do
    IO.puts("\n📝 Setup Instructions:")
    IO.puts("=" <> String.duplicate("=", 40))
    
    IO.puts("\n1. 🚀 Create Google OAuth Credentials:")
    IO.puts("   - Go to https://console.cloud.google.com/")
    IO.puts("   - Navigate to 'APIs & Services' > 'Credentials'")
    IO.puts("   - Create OAuth 2.0 Client ID")
    IO.puts("   - Add redirect URI: http://localhost:4000/auth/google/callback")
    
    IO.puts("\n2. 🔧 Enable Gmail API:")
    IO.puts("   - Go to 'APIs & Services' > 'Library'")
    IO.puts("   - Search for 'Gmail API' and enable it")
    
    IO.puts("\n3. 🔐 Configure OAuth Consent Screen:")
    IO.puts("   - Add required scopes (see above)")
    IO.puts("   - Set up external user type")
    
    IO.puts("\n4. ⚙️ Set Environment Variables:")
    IO.puts("   export GOOGLE_OAUTH_CLIENT_ID=\"your_client_id\"")
    IO.puts("   export GOOGLE_OAUTH_CLIENT_SECRET=\"your_client_secret\"")
    
    IO.puts("\n5. 🔄 Restart Application:")
    IO.puts("   mix phx.server")
  end
end

# Run the tests
OAuthConfigTest.test_configuration()
OAuthConfigTest.show_setup_instructions() 