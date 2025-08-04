#!/bin/bash

# Deployment script for AI Email Sorter to Gigalixir
echo "🚀 Deploying AI Email Sorter to Gigalixir..."

# Check if gigalixir CLI is installed
if ! command -v gigalixir &> /dev/null; then
    echo "❌ Gigalixir CLI not found. Please install it first:"
    echo "   Visit: https://gigalixir.com/docs/install"
    echo "   Or try: npm install -g gigalixir"
    exit 1
fi

# Login to Gigalixir
echo "🔐 Logging in to Gigalixir..."
gigalixir login

# Create app if it doesn't exist
echo "📱 Creating Gigalixir app..."
gigalixir create

# Set environment variables
echo "🔧 Setting environment variables..."
gigalixir config:set GOOGLE_OAUTH_CLIENT_ID="$GOOGLE_OAUTH_CLIENT_ID"
gigalixir config:set GOOGLE_OAUTH_CLIENT_SECRET="$GOOGLE_OAUTH_CLIENT_SECRET"
gigalixir config:set OPENAI_API_KEY="$OPENAI_API_KEY"
gigalixir config:set GOOGLE_CLOUD_PROJECT_ID="$GOOGLE_CLOUD_PROJECT_ID"

# Generate secret key base
SECRET_KEY_BASE=$(mix phx.gen.secret)
gigalixir config:set SECRET_KEY_BASE="$SECRET_KEY_BASE"

# Set production environment
gigalixir config:set PHX_HOST="your-app-name.gigalixirapp.com"
gigalixir config:set PHX_SERVER=true

# Deploy the application
echo "🚀 Deploying application..."
git push gigalixir master

echo "✅ Deployment complete!"
echo "🌐 Your app should be available at: https://your-app-name.gigalixirapp.com"
echo ""
echo "📋 Next steps:"
echo "1. Update your Google OAuth redirect URI to: https://your-app-name.gigalixirapp.com/auth/google/callback"
echo "2. Test the application"
echo "3. Set up your custom domain if needed" 