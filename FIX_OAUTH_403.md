# Fix Google OAuth 403 Error

## The Problem
You're getting this error:
```
ai_email_sorter has not completed the Google verification process. The app is currently being tested and can only be accessed by developer-approved testers.
Error 403: access_denied
```

This happens because your Google OAuth app is in testing mode and your Google account isn't added as a test user.

## The Solution

### Step 1: Go to Google Cloud Console
1. Visit [Google Cloud Console](https://console.cloud.google.com/)
2. Sign in with the same Google account you're trying to use for OAuth

### Step 2: Navigate to OAuth Consent Screen
1. Go to "APIs & Services" > "OAuth consent screen"
2. You should see your app "ai_email_sorter" listed

### Step 3: Add Test Users
1. Scroll down to the "Test users" section
2. Click "Add Users"
3. **Add your own email address** (the one you're trying to sign in with)
4. Click "Save"

### Step 4: Alternative - Make App Public (For Development)
If you want to skip the verification process entirely for development:

1. In the OAuth consent screen, change:
   - **Publishing status**: From "Testing" to "In production"
   - **User Type**: From "External" to "Internal" (if you have a Google Workspace account)

2. **Note**: This will show a warning about unverified apps, but users can still proceed by clicking "Advanced" > "Go to [app name] (unsafe)"

### Step 5: Test Again
1. Go back to `http://localhost:4000`
2. Try signing in with Google again
3. You should now be able to proceed

## Quick Fix for Development

If you just want to get it working quickly for development:

1. **Add yourself as a test user** (Step 3 above)
2. **OR** change the publishing status to "In production" (Step 4 above)
3. When you see the "unverified app" warning, click "Advanced" > "Go to ai_email_sorter (unsafe)"

## Why This Happens
- Google requires apps to be verified before they can be used by the general public
- During development, apps are in "testing" mode
- Only explicitly added test users can access testing apps
- This is a security feature to prevent unauthorized apps from accessing user data

## For Production
When you're ready to deploy:
1. Complete Google's verification process
2. Or keep it as an internal app if you're using Google Workspace 