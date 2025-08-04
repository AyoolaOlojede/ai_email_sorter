# AI Email Sorter Setup Guide

## Quick Start

1. **Set up environment variables**:
   ```bash
   # Create .env file
   cp .env.example .env
   # Edit .env with your credentials
   nano .env
   ```

2. **Load environment variables**:
   ```bash
   source .env
   ```

3. **Start the application**:
   ```bash
   mix phx.server
   ```

4. **Visit** `http://localhost:4000`

## Detailed Setup

### 1. Google OAuth Setup

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create a new project or select an existing one
3. Enable the following APIs:
   - Gmail API
   - Google+ API
4. Create OAuth 2.0 credentials:
   - Go to "APIs & Services" > "Credentials"
   - Click "Create Credentials" > "OAuth 2.0 Client IDs"
   - Application type: "Web application"
   - Name: "AI Email Sorter"
   - Authorized redirect URIs: `http://localhost:4000/auth/google/callback`
5. Copy the Client ID and Client Secret

### 2. OpenAI API Setup

1. Go to [OpenAI Platform](https://platform.openai.com/)
2. Sign up or log in to your account
3. Go to "API Keys" in your account settings
4. Create a new API key
5. Copy the API key (starts with `sk-`)

### 3. Environment Variables

Create a `.env` file in the project root:

```bash
# Google OAuth Configuration
export GOOGLE_OAUTH_CLIENT_ID="your-client-id.apps.googleusercontent.com"
export GOOGLE_OAUTH_CLIENT_SECRET="your-client-secret"

# OpenAI Configuration
export OPENAI_API_KEY="sk-your-openai-api-key"
```

### 4. Database Setup

```bash
# Create and migrate the database
mix ecto.setup
```

### 5. Start the Application

```bash
# Load environment variables
source .env

# Start the Phoenix server
mix phx.server
```

## Troubleshooting

### "400: invalid_request" Error

This error occurs when:
1. **Environment variables not set**: Make sure `GOOGLE_OAUTH_CLIENT_ID` and `GOOGLE_OAUTH_CLIENT_SECRET` are set
2. **Wrong redirect URI**: Ensure the redirect URI in Google Cloud Console matches `http://localhost:4000/auth/google/callback`
3. **Client ID format**: Make sure the Client ID ends with `.apps.googleusercontent.com`

### Check Environment Variables

Run the setup script to verify your configuration:

```bash
./setup_env.sh
```

### Common Issues

1. **"Client ID: nil" in logs**: Environment variables not loaded
   - Solution: Run `source .env` before starting the server

2. **"redirect_uri_mismatch"**: Wrong redirect URI in Google Cloud Console
   - Solution: Update the redirect URI to `http://localhost:4000/auth/google/callback`

3. **"invalid_client"**: Wrong client ID or secret
   - Solution: Double-check your Google OAuth credentials

## Production Deployment

For production deployment, set these additional environment variables:

```bash
export SECRET_KEY_BASE="your-secret-key-base"
export DATABASE_URL="your-production-database-url"
export PORT="4000"
```

Generate a secret key base:

```bash
mix phx.gen.secret
```

## Security Notes

- Never commit your `.env` file to version control
- Use strong, unique API keys
- Enable HTTPS in production
- Regularly rotate your API keys 