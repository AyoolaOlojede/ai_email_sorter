#!/usr/bin/env elixir

# OAuth Client Not Found - Diagnostic and Fix Script
# Run with: source .env && elixir fix_oauth_client.exs

defmodule OAuthClientFix do
  def diagnose_oauth_issue do
    IO.puts("🔍 Diagnosing OAuth Client Not Found Issue")
    IO.puts("=" <> String.duplicate("=", 50))

    client_id = System.get_env("GOOGLE_OAUTH_CLIENT_ID")
    client_secret = System.get_env("GOOGLE_OAUTH_CLIENT_SECRET")

    IO.puts("\n📋 Current Configuration:")
    IO.puts("Client ID: #{client_id}")
    IO.puts("Client Secret: #{if client_secret, do: "✅ Set", else: "❌ Missing"}")

    IO.puts("\n🔧 Common Causes and Solutions:")
    IO.puts("=" <> String.duplicate("=", 40))

    IO.puts("\n1. 🚫 Gmail API Not Enabled")
    IO.puts("   - Go to https://console.cloud.google.com/")
    IO.puts("   - Navigate to 'APIs & Services' > 'Library'")
    IO.puts("   - Search for 'Gmail API' and click 'Enable'")
    IO.puts("   - Status should show 'API enabled'")

    IO.puts("\n2. 🔐 OAuth Consent Screen Not Configured")
    IO.puts("   - Go to 'APIs & Services' > 'OAuth consent screen'")
    IO.puts("   - Choose 'External' user type")
    IO.puts("   - Add your email as a test user")
    IO.puts("   - Add these scopes:")
    IO.puts("     • https://www.googleapis.com/auth/gmail.modify")
    IO.puts("     • https://www.googleapis.com/auth/gmail.readonly")
    IO.puts("     • https://www.googleapis.com/auth/userinfo.email")
    IO.puts("     • https://www.googleapis.com/auth/userinfo.profile")

    IO.puts("\n3. 🔑 OAuth Credentials Issue")
    IO.puts("   - Go to 'APIs & Services' > 'Credentials'")
    IO.puts("   - Find your OAuth 2.0 Client ID")
    IO.puts("   - Verify the Client ID matches: #{client_id}")
    IO.puts("   - Check that redirect URI is: http://localhost:4000/auth/google/callback")

    IO.puts("\n4. 🌐 Application Type Mismatch")
    IO.puts("   - Ensure your OAuth client is 'Web application' type")
    IO.puts("   - Not 'Desktop app' or 'Android'")

    IO.puts("\n5. 🔄 Project Selection")
    IO.puts("   - Make sure you're in the correct Google Cloud project")
    IO.puts("   - Check project ID: jump-467717")

    show_verification_steps()
    show_immediate_fixes()
  end

  def show_verification_steps do
    IO.puts("\n🔍 Verification Steps:")
    IO.puts("=====================")
    IO.puts("")
    IO.puts("1. ✅ Check Gmail API Status:")
    IO.puts("   - Visit: https://console.cloud.google.com/apis/library/gmail.googleapis.com")
    IO.puts("   - Should show 'API enabled'")
    IO.puts("")
    IO.puts("2. ✅ Check OAuth Consent Screen:")
    IO.puts("   - Visit: https://console.cloud.google.com/apis/credentials/consent")
    IO.puts("   - Should have required scopes listed")
    IO.puts("")
    IO.puts("3. ✅ Check OAuth Credentials:")
    IO.puts("   - Visit: https://console.cloud.google.com/apis/credentials")
    IO.puts("   - Should see your client ID listed")
    IO.puts("")
    IO.puts("4. ✅ Test OAuth Flow:")
    IO.puts("   - Visit: http://localhost:4000")
    IO.puts("   - Click 'Sign in with Google'")
    IO.puts("   - Should redirect to Google consent screen")
  end

  def show_immediate_fixes do
    IO.puts("\n🚀 Immediate Fixes to Try:")
    IO.puts("==========================")
    IO.puts("")
    IO.puts("1. 🔄 Restart the application with proper environment:")
    IO.puts("   source .env && export GOOGLE_OAUTH_CLIENT_ID GOOGLE_OAUTH_CLIENT_SECRET OPENAI_API_KEY && mix phx.server")
    IO.puts("")
    IO.puts("2. 🔧 Enable Gmail API (if not already):")
    IO.puts("   - Go to: https://console.cloud.google.com/apis/library/gmail.googleapis.com")
    IO.puts("   - Click 'Enable'")
    IO.puts("")
    IO.puts("3. 🔐 Add test user to OAuth consent screen:")
    IO.puts("   - Go to: https://console.cloud.google.com/apis/credentials/consent")
    IO.puts("   - Add your email address as a test user")
    IO.puts("")
    IO.puts("4. 🔑 Verify OAuth credentials:")
    IO.puts("   - Go to: https://console.cloud.google.com/apis/credentials")
    IO.puts("   - Check that your client ID matches: #{System.get_env("GOOGLE_OAUTH_CLIENT_ID")}")
    IO.puts("")
    IO.puts("5. 🌐 Test the OAuth flow:")
    IO.puts("   - Clear your browser cache")
    IO.puts("   - Visit: http://localhost:4000")
    IO.puts("   - Try signing in again")
  end

  def generate_test_url do
    client_id = System.get_env("GOOGLE_OAUTH_CLIENT_ID")

    if client_id do
      IO.puts("\n🔗 Test OAuth URL:")
      IO.puts("==================")

      base_url = "https://accounts.google.com/o/oauth2/v2/auth"
      params = [
        client_id: client_id,
        redirect_uri: "http://localhost:4000/auth/google/callback",
        scope: "https://www.googleapis.com/auth/gmail.modify https://www.googleapis.com/auth/userinfo.email https://www.googleapis.com/auth/userinfo.profile",
        response_type: "code",
        access_type: "offline",
        prompt: "consent"
      ]

      query_string = URI.encode_query(params)
      full_url = "#{base_url}?#{query_string}"

      IO.puts("Full OAuth URL:")
      IO.puts(full_url)
      IO.puts("")
      IO.puts("💡 Copy this URL and paste it in your browser to test the OAuth flow directly.")
    else
      IO.puts("\n❌ Client ID not found in environment variables")
    end
  end
end

# Run the diagnostic
OAuthClientFix.diagnose_oauth_issue()
OAuthClientFix.generate_test_url()
