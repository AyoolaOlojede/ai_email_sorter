# Deploying AI Email Sorter to Gigalixir

## Prerequisites

1. **Git repository** (already set up)
2. **Gigalixir account** - Sign up at https://gigalixir.com
3. **Gigalixir CLI** (installation instructions below)

## Step 1: Install Gigalixir CLI

### Option 1: Manual Installation
```bash
# Download the latest release from GitHub
curl -L https://github.com/gigalixir/gigalixir-cli/releases/latest/download/gigalixir-darwin-amd64 -o gigalixir
chmod +x gigalixir
sudo mv gigalixir /usr/local/bin/
```

### Option 2: Using Homebrew (if available)
```bash
brew install gigalixir/tap/gigalixir
```

## Step 2: Login to Gigalixir

```bash
gigalixir login
```

## Step 3: Create Gigalixir App

```bash
gigalixir create
```

This will create a new app and add the remote to your git repository.

## Step 4: Set Environment Variables

```bash
# Load your environment variables
source .env

# Set the environment variables in Gigalixir
gigalixir config:set GOOGLE_OAUTH_CLIENT_ID="$GOOGLE_OAUTH_CLIENT_ID"
gigalixir config:set GOOGLE_OAUTH_CLIENT_SECRET="$GOOGLE_OAUTH_CLIENT_SECRET"
gigalixir config:set OPENAI_API_KEY="$OPENAI_API_KEY"
gigalixir config:set GOOGLE_CLOUD_PROJECT_ID="$GOOGLE_CLOUD_PROJECT_ID"

# Generate and set secret key base
SECRET_KEY_BASE=$(mix phx.gen.secret)
gigalixir config:set SECRET_KEY_BASE="$SECRET_KEY_BASE"

# Set production environment
gigalixir config:set PHX_HOST="your-app-name.gigalixirapp.com"
gigalixir config:set PHX_SERVER=true
```

## Step 5: Deploy

```bash
git push gigalixir master
```

## Step 6: Update Google OAuth Configuration

After deployment, you need to update your Google OAuth redirect URI:

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Navigate to **APIs & Services** > **Credentials**
3. Click on your OAuth 2.0 Client ID
4. Add the new redirect URI: `https://your-app-name.gigalixirapp.com/auth/google/callback`
5. Save the changes

## Step 7: Test Your Application

Visit your deployed application at: `https://your-app-name.gigalixirapp.com`

## Troubleshooting

### Common Issues

1. **Build Failures**: Check the build logs with `gigalixir logs`
2. **Environment Variables**: Verify they're set with `gigalixir config`
3. **Database Issues**: Gigalixir provides PostgreSQL automatically
4. **OAuth Errors**: Make sure the redirect URI is updated in Google Cloud Console

### Useful Commands

```bash
# View logs
gigalixir logs

# Check app status
gigalixir ps

# View configuration
gigalixir config

# Restart the app
gigalixir restart

# Open the app in browser
gigalixir open
```

## Alternative Deployment Options

If Gigalixir CLI installation fails, you can also deploy using:

1. **Heroku** - Similar process, different CLI
2. **Railway** - Modern alternative
3. **Fly.io** - Another great option for Elixir apps

## Security Notes

- Never commit `.env` files to git
- Use environment variables for all secrets
- Keep your OAuth credentials secure
- Regularly rotate your API keys 