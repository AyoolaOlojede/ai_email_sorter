# Gmail Push Notifications Setup Guide

This guide will help you set up Gmail push notifications using Google Cloud Pub/Sub for real-time email processing.

## Prerequisites

1. **Google Cloud Project**: You need a Google Cloud project with billing enabled
2. **Gmail API**: Enable the Gmail API in your Google Cloud Console
3. **Pub/Sub API**: Enable the Cloud Pub/Sub API in your Google Cloud Console

## Step 1: Set up Google Cloud Project

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create a new project or select an existing one
3. Enable billing for the project
4. Note your **Project ID** (you'll need this later)

## Step 2: Enable Required APIs

1. Go to **APIs & Services** > **Library**
2. Search for and enable these APIs:
   - **Gmail API**
   - **Cloud Pub/Sub API**

## Step 3: Create a Pub/Sub Topic

1. Go to **Pub/Sub** > **Topics**
2. Click **Create Topic**
3. Enter a topic name: `gmail-notifications`
4. Click **Create**

## Step 4: Create a Pub/Sub Subscription

1. In your topic, click **Create Subscription**
2. Enter subscription name: `gmail-notifications-sub`
3. Set **Delivery type** to **Push**
4. Set **Endpoint URL** to: `https://your-domain.com/webhook/pubsub`
   - For local development: `https://your-ngrok-url.ngrok.io/webhook/pubsub`
5. Set **Acknowledgment deadline** to 10 seconds
6. Click **Create**

## Step 5: Set up Authentication

1. Go to **APIs & Services** > **Credentials**
2. Create a **Service Account** for Pub/Sub
3. Download the JSON key file
4. Set the environment variable:
   ```bash
   export GOOGLE_APPLICATION_CREDENTIALS="/path/to/your/service-account-key.json"
   ```

## Step 6: Configure Environment Variables

Add these to your `.env` file:

```bash
# Google Cloud Project ID
GOOGLE_CLOUD_PROJECT_ID=your-project-id

# Service Account Key (optional, for local development)
GOOGLE_APPLICATION_CREDENTIALS=/path/to/service-account-key.json
```

## Step 7: Set up ngrok for Local Development

For local development, you need a public URL for the webhook:

1. Install ngrok: `brew install ngrok` (macOS) or download from [ngrok.com](https://ngrok.com/)
2. Start ngrok: `ngrok http 4000`
3. Copy the HTTPS URL (e.g., `https://abc123.ngrok.io`)
4. Update your Pub/Sub subscription endpoint to: `https://abc123.ngrok.io/webhook/pubsub`

## Step 8: Test the Setup

1. Start your Phoenix server: `mix phx.server`
2. Visit `http://localhost:4000`
3. Sign in with Google
4. Create some categories
5. Send yourself a test email
6. Check if the email gets processed automatically

## How It Works

1. **User Signs In**: When a user signs in, the app automatically sets up a Gmail watch for their account
2. **Gmail Watch**: Gmail monitors the user's inbox for new messages
3. **Push Notification**: When a new email arrives, Gmail sends a notification to your Pub/Sub topic
4. **Webhook**: Your app receives the notification via the webhook endpoint
5. **Processing**: The app automatically processes the new email with AI categorization and summarization

## Troubleshooting

### 401 Unauthorized Errors
- Check that your OAuth credentials are correct
- Ensure the user has granted Gmail access permissions
- Verify that the Gmail API is enabled

### Webhook Not Receiving Notifications
- Check that your ngrok URL is correct and accessible
- Verify the Pub/Sub subscription endpoint URL
- Check the webhook logs in your Phoenix server

### Gmail Watch Expiration
- Gmail watches expire after 7 days
- The app automatically refreshes watches when users sign in
- You can manually refresh watches using the "Refresh Gmail Watch" button

## Production Deployment

For production deployment:

1. **Use a real domain** instead of ngrok
2. **Set up SSL certificates** for your webhook endpoint
3. **Configure proper authentication** for the webhook endpoint
4. **Set up monitoring** for webhook failures
5. **Use a service account** with minimal required permissions

## Security Considerations

1. **Webhook Authentication**: Consider adding authentication to your webhook endpoint
2. **Service Account Permissions**: Use the principle of least privilege
3. **HTTPS Only**: Always use HTTPS for webhook endpoints
4. **Input Validation**: Validate all incoming webhook data

## Monitoring

Monitor these metrics:
- Webhook request count and response times
- Email processing success/failure rates
- Gmail watch setup/refresh success rates
- Pub/Sub message delivery rates

## Benefits of Push Notifications

1. **Real-time Processing**: Emails are processed immediately when they arrive
2. **Reduced API Calls**: No need to poll Gmail API constantly
3. **Better User Experience**: Users see new emails appear instantly
4. **Cost Effective**: Reduces API quota usage
5. **Scalable**: Works efficiently with multiple users 