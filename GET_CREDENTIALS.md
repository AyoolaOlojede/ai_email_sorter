# How to Get Google OAuth Credentials

## Step 1: Go to Google Cloud Console

1. Visit [Google Cloud Console](https://console.cloud.google.com/)
2. Sign in with your Google account

## Step 2: Create or Select a Project

1. Click on the project dropdown at the top
2. Click "New Project" or select an existing project
3. Give it a name like "AI Email Sorter"
4. Click "Create"

## Step 3: Enable Required APIs

1. Go to "APIs & Services" > "Library"
2. Search for and enable these APIs:
   - **Gmail API**
   - **Google+ API** (or Google Identity API)

## Step 4: Create OAuth 2.0 Credentials

1. Go to "APIs & Services" > "Credentials"
2. Click "Create Credentials" > "OAuth 2.0 Client IDs"
3. If prompted, configure the OAuth consent screen:
   - User Type: External
   - App name: "AI Email Sorter"
   - User support email: your email
   - Developer contact information: your email
   - Save and continue through the steps

4. Create the OAuth 2.0 Client ID:
   - Application type: **Web application**
   - Name: "AI Email Sorter"
   - **Authorized redirect URIs**: `http://localhost:4000/auth/google/callback`
   - Click "Create"

## Step 5: Copy Your Credentials

You'll see a popup with your credentials:
- **Client ID**: Something like `123456789-abcdef.apps.googleusercontent.com`
- **Client Secret**: A long string

## Step 6: Update Your .env File

Replace the placeholder values in your `.env` file:

```bash
# Replace these with your actual credentials
export GOOGLE_OAUTH_CLIENT_ID="your-actual-client-id.apps.googleusercontent.com"
export GOOGLE_OAUTH_CLIENT_SECRET="your-actual-client-secret"
export OPENAI_API_KEY="sk-your-actual-openai-key"
```

## Step 7: Test the Setup

```bash
# Load the environment variables
source .env

# Start the server
mix phx.server

# Visit http://localhost:4000
```

## Troubleshooting

### "redirect_uri_mismatch" Error
- Make sure the redirect URI in Google Cloud Console is exactly: `http://localhost:4000/auth/google/callback`

### "invalid_client" Error
- Double-check your Client ID and Client Secret
- Make sure they're copied correctly without extra spaces

### "400: invalid_request" Error
- Ensure all environment variables are loaded: `source .env`
- Check that the Client ID ends with `.apps.googleusercontent.com` 