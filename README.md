# AI Email Sorter

An intelligent email management application that uses AI to automatically categorize and summarize your emails, then archives them in Gmail.

## Features

- **Google OAuth Authentication**: Secure sign-in with your Google account
- **AI-Powered Email Categorization**: Automatically sorts emails into custom categories using OpenAI
- **Email Summarization**: AI-generated summaries of each email
- **Automatic Archiving**: Archives processed emails in Gmail
- **Bulk Actions**: Select and archive multiple emails at once
- **Category Management**: Create and manage custom email categories
- **Dashboard Overview**: View statistics and recent emails

## Prerequisites

- Elixir 1.14+ and Erlang/OTP 25+
- PostgreSQL
- Google Cloud Platform account with OAuth 2.0 credentials
- OpenAI API key

## Setup

### 1. Clone and Install Dependencies

```bash
git clone <repository-url>
cd ai_email_sorter
mix deps.get
```

### 2. Database Setup

```bash
mix ecto.setup
```

### 3. Environment Variables

Create a `.env` file in the project root:

```bash
# Google OAuth Configuration
export GOOGLE_OAUTH_CLIENT_ID="your-google-oauth-client-id"
export GOOGLE_OAUTH_CLIENT_SECRET="your-google-oauth-client-secret"

# OpenAI Configuration
export OPENAI_API_KEY="your-openai-api-key"
```

### 4. Google OAuth Setup

1. Go to the [Google Cloud Console](https://console.cloud.google.com/)
2. Create a new project or select an existing one
3. Enable the Gmail API and Google+ API
4. Create OAuth 2.0 credentials:
   - Application type: Web application
   - Authorized redirect URIs: `http://localhost:4000/auth/google/callback`
5. Copy the Client ID and Client Secret to your `.env` file

### 5. OpenAI API Setup

1. Sign up for an OpenAI account at [openai.com](https://openai.com)
2. Generate an API key in your account settings
3. Add the API key to your `.env` file

### 6. Start the Application

```bash
# Load environment variables
source .env

# Start the Phoenix server
mix phx.server
```

Visit [`localhost:4000`](http://localhost:4000) in your browser.

## Usage

### 1. Sign In

1. Visit the application homepage
2. Click "Sign in with Google"
3. Authorize the application to access your Gmail

### 2. Create Categories

1. Click "Add Category" on the dashboard
2. Enter a category name (e.g., "Work", "Personal", "Bills")
3. Provide a detailed description to help the AI categorize emails correctly
4. Click "Create Category"

### 3. Process Emails

1. Click "Process Emails" on the dashboard
2. The application will:
   - Fetch recent unread emails from Gmail
   - Use AI to categorize each email
   - Generate summaries
   - Archive the emails in Gmail
   - Store the results in the database

### 4. View Results

- **Dashboard**: Overview of categories, email counts, and recent emails
- **Category View**: Click on a category to see all emails in that category
- **Bulk Actions**: Select multiple emails and archive them together

## API Endpoints

### Authentication
- `GET /` - Homepage with login
- `GET /auth/google` - Initiate Google OAuth
- `GET /auth/google/callback` - OAuth callback
- `GET /auth/logout` - Logout

### Dashboard
- `GET /dashboard` - Main dashboard
- `GET /dashboard/category/:id` - View category emails

### Categories
- `GET /categories/new` - New category form
- `POST /categories` - Create category
- `GET /categories/:id/edit` - Edit category form
- `PUT /categories/:id` - Update category
- `DELETE /categories/:id` - Delete category

### Emails
- `POST /emails/process` - Process new emails
- `POST /emails/:id/archive` - Archive single email
- `POST /emails/bulk-archive` - Archive multiple emails

## Architecture

### Core Modules

- **`AiEmailSorter.Accounts`**: User management
- **`AiEmailSorter.EmailSorter`**: Category and email management
- **`AiEmailSorter.AIService`**: OpenAI integration for categorization and summarization
- **`AiEmailSorter.GmailService`**: Gmail API integration
- **`AiEmailSorter.EmailProcessor`**: Background email processing

### Database Schema

- **`users`**: User accounts with Google OAuth tokens
- **`categories`**: Email categories with descriptions
- **`emails`**: Processed emails with AI summaries and categorization

## Development

### Running Tests

```bash
mix test
```

### Database Reset

```bash
mix ecto.reset
```

### Code Formatting

```bash
mix format
```

## Deployment

### Environment Variables for Production

Ensure these environment variables are set in production:

```bash
GOOGLE_OAUTH_CLIENT_ID=your-production-client-id
GOOGLE_OAUTH_CLIENT_SECRET=your-production-client-secret
OPENAI_API_KEY=your-openai-api-key
DATABASE_URL=your-postgres-connection-string
SECRET_KEY_BASE=your-secret-key-base
```

### Build for Production

```bash
MIX_ENV=prod mix deps.get --only prod
MIX_ENV=prod mix compile
MIX_ENV=prod mix assets.deploy
MIX_ENV=prod mix release
```

## Security Considerations

- All OAuth tokens are encrypted in the database
- API keys are stored as environment variables
- HTTPS is required in production
- Session management with secure cookies

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.
