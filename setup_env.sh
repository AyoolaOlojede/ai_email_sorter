#!/bin/bash

# Setup script for .env file with OAuth configuration
# Run with: bash setup_env.sh

echo "🔧 Setting up .env file for OAuth Configuration"
echo "==============================================="

# Check if .env file exists
if [ -f ".env" ]; then
    echo "⚠️ .env file already exists"
    echo "Do you want to overwrite it? (y/n)"
    read -r response
    if [[ "$response" =~ ^([yY][eE][sS]|[yY])$ ]]; then
        echo "Overwriting .env file..."
    else
        echo "Keeping existing .env file"
        exit 0
    fi
fi

echo ""
echo "📝 Creating .env file..."
echo ""

# Create .env file
cat > .env << 'EOF'
# Google OAuth Configuration
# Get these from https://console.cloud.google.com/
# Navigate to APIs & Services > Credentials > Create OAuth 2.0 Client ID
GOOGLE_OAUTH_CLIENT_ID=your_google_oauth_client_id_here
GOOGLE_OAUTH_CLIENT_SECRET=your_google_oauth_client_secret_here

# OpenAI API Configuration
# Get this from https://platform.openai.com/api-keys
OPENAI_API_KEY=your_openai_api_key_here

# Database Configuration (if needed)
DATABASE_URL=postgresql://postgres:postgres@localhost/ai_email_sorter_dev

# Application Configuration
SECRET_KEY_BASE=2U7YYNki9BWfp3B/uMbB3m5lUVysWHXa8mysq8zOMlkgvGm+vgmWLtrM7gNeaiyR
EOF

echo "✅ .env file created successfully!"
echo ""

echo "📋 Next Steps:"
echo "=============="
echo ""
echo "1. 🔑 Get Google OAuth Credentials:"
echo "   - Go to https://console.cloud.google.com/"
echo "   - Navigate to 'APIs & Services' > 'Credentials'"
echo "   - Click 'Create Credentials' > 'OAuth 2.0 Client IDs'"
echo "   - Choose 'Web application'"
echo "   - Add redirect URI: http://localhost:4000/auth/google/callback"
echo "   - Copy the Client ID and Client Secret"
echo ""
echo "2. 🤖 Get OpenAI API Key:"
echo "   - Go to https://platform.openai.com/api-keys"
echo "   - Create a new API key"
echo "   - Copy the key (starts with 'sk-')"
echo ""
echo "3. ⚙️ Update .env file:"
echo "   - Replace 'your_google_oauth_client_id_here' with your actual Client ID"
echo "   - Replace 'your_google_oauth_client_secret_here' with your actual Client Secret"
echo "   - Replace 'your_openai_api_key_here' with your actual OpenAI API key"
echo ""
echo "4. 🔧 Enable Gmail API:"
echo "   - In Google Cloud Console, go to 'APIs & Services' > 'Library'"
echo "   - Search for 'Gmail API' and enable it"
echo ""
echo "5. 🔐 Configure OAuth Consent Screen:"
echo "   - Go to 'APIs & Services' > 'OAuth consent screen'"
echo "   - Add these scopes:"
echo "     - https://www.googleapis.com/auth/gmail.modify"
echo "     - https://www.googleapis.com/auth/gmail.readonly"
echo "     - https://www.googleapis.com/auth/gmail.labels"
echo "     - https://www.googleapis.com/auth/userinfo.email"
echo "     - https://www.googleapis.com/auth/userinfo.profile"
echo ""
echo "6. 🔄 Load environment variables:"
echo "   source .env"
echo ""
echo "7. 🚀 Restart your application:"
echo "   mix phx.server"
echo ""

echo "💡 Example .env file content:"
echo "============================"
echo ""
echo "# Google OAuth Configuration"
echo "GOOGLE_OAUTH_CLIENT_ID=123456789-abcdefghijklmnop.apps.googleusercontent.com"
echo "GOOGLE_OAUTH_CLIENT_SECRET=GOCSPX-your_secret_here"
echo ""
echo "# OpenAI API Configuration"
echo "OPENAI_API_KEY=sk-your_openai_api_key_here"
echo ""

echo "✅ Setup complete! Edit the .env file with your actual credentials." 