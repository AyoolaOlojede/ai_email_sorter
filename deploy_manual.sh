#!/bin/bash

# Manual deployment script for Gigalixir
echo "🚀 Manual Deployment to Gigalixir"
echo "=================================="

# Check if we have the necessary files
if [ ! -f "Procfile" ]; then
    echo "❌ Procfile not found!"
    exit 1
fi

if [ ! -f "gigalixir.yml" ]; then
    echo "❌ gigalixir.yml not found!"
    exit 1
fi

echo "✅ Deployment files found"

# Generate secret key base
echo "🔑 Generating secret key base..."
SECRET_KEY_BASE=$(mix phx.gen.secret)
echo "Secret key base generated: ${SECRET_KEY_BASE:0:20}..."

echo ""
echo "📋 Manual Deployment Steps:"
echo "==========================="
echo ""
echo "1. 📱 Create Gigalixir App:"
echo "   - Go to https://gigalixir.com"
echo "   - Sign up/login to your account"
echo "   - Create a new app"
echo "   - Note your app name (e.g., ai-email-sorter)"
echo ""
echo "2. 🔧 Install Gigalixir CLI:"
echo "   - Visit: https://gigalixir.com/docs/install"
echo "   - Follow the installation instructions"
echo ""
echo "3. 🔐 Login and Setup:"
echo "   gigalixir login"
echo "   gigalixir create"
echo ""
echo "4. 🔑 Set Environment Variables:"
echo "   source .env"
echo "   gigalixir config:set GOOGLE_OAUTH_CLIENT_ID=\"$GOOGLE_OAUTH_CLIENT_ID\""
echo "   gigalixir config:set GOOGLE_OAUTH_CLIENT_SECRET=\"$GOOGLE_OAUTH_CLIENT_SECRET\""
echo "   gigalixir config:set OPENAI_API_KEY=\"$OPENAI_API_KEY\""
echo "   gigalixir config:set GOOGLE_CLOUD_PROJECT_ID=\"$GOOGLE_CLOUD_PROJECT_ID\""
echo "   gigalixir config:set SECRET_KEY_BASE=\"$SECRET_KEY_BASE\""
echo "   gigalixir config:set PHX_HOST=\"your-app-name.gigalixirapp.com\""
echo "   gigalixir config:set PHX_SERVER=true"
echo ""
echo "5. 🚀 Deploy:"
echo "   git push gigalixir master"
echo ""
echo "6. 🔄 Update Google OAuth:"
echo "   - Go to Google Cloud Console"
echo "   - Update redirect URI to: https://your-app-name.gigalixirapp.com/auth/google/callback"
echo ""
echo "7. 🧪 Test:"
echo "   - Visit: https://your-app-name.gigalixirapp.com"
echo ""
echo "📚 For detailed instructions, see DEPLOYMENT.md" 