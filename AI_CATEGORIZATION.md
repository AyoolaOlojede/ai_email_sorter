# AI Email Categorization Guide

## 🤖 Overview

Your AI Email Sorter application uses **OpenAI's GPT-3.5-turbo** model to intelligently categorize emails into user-defined categories. The system provides both AI-powered categorization and a robust fallback mechanism.

## 🚀 How It Works

### 1. **AI-Powered Categorization**
- Uses OpenAI GPT-3.5-turbo for intelligent email analysis
- Analyzes email content, subject, sender, and context
- Assigns emails to the most appropriate user-defined category
- Generates concise summaries of email content

### 2. **Fallback System**
- Keyword-based categorization when AI is unavailable
- Ensures the system works even without OpenAI API access
- Maintains categorization accuracy through predefined keyword mappings

### 3. **Real-time Processing**
- Emails are categorized as they arrive
- Live updates through Phoenix LiveView
- Automatic archiving after categorization

## 📋 Setup Instructions

### 1. **Get OpenAI API Key**
```bash
# Visit https://platform.openai.com/api-keys
# Create a new API key
# Copy the key (starts with 'sk-')
```

### 2. **Set Environment Variable**
```bash
export OPENAI_API_KEY=your_api_key_here
```

### 3. **Add to Your Shell Profile**
```bash
# Add to ~/.bashrc, ~/.zshrc, or ~/.bash_profile
echo 'export OPENAI_API_KEY=your_api_key_here' >> ~/.bashrc
source ~/.bashrc
```

## 🧪 Testing the AI Categorization

### Run the Demo Script
```bash
elixir demo_ai_categorization.exs
```

### Run the Test Script
```bash
elixir test_ai_categorization.exs
```

### Run Unit Tests
```bash
mix test test/ai_service_test.exs
```

## 📧 Example Usage

### Creating Categories
```elixir
# In your application, create categories like:
categories = [
  %{name: "Work", description: "Professional emails, meetings, business communications"},
  %{name: "Shopping", description: "Online purchases, orders, retail emails"},
  %{name: "Personal", description: "Family, friends, personal communications"},
  %{name: "News", description: "News articles, updates, current events"},
  %{name: "Social Media", description: "Social media notifications, friend requests, updates"}
]
```

### Categorizing an Email
```elixir
email_content = """
Subject: Team Meeting Tomorrow
From: boss@company.com
To: team@company.com

Body:
Hi team, we have an important meeting tomorrow at 2 PM to discuss the Q4 strategy.
"""

case AIService.categorize_email(email_content, categories) do
  {:ok, category} ->
    IO.puts("Email categorized as: #{category.name}")
  {:error, error} ->
    IO.puts("Categorization failed: #{error}")
end
```

### Summarizing an Email
```elixir
case AIService.summarize_email(email_content) do
  {:ok, summary} ->
    IO.puts("Summary: #{summary}")
  {:error, error} ->
    IO.puts("Summarization failed: #{error}")
end
```

## 🔧 Configuration

### AI Service Configuration
The AI service is configured in `lib/ai_email_sorter/ai_service.ex`:

```elixir
# OpenAI API Configuration
model: "gpt-3.5-turbo"
max_tokens: 50
temperature: 0.1

# Summarization Configuration
max_tokens: 150
temperature: 0.3
```

### Customizing Categories
You can create custom categories with descriptions:

```elixir
# Example custom categories
custom_categories = [
  %{name: "Urgent", description: "Time-sensitive emails requiring immediate attention"},
  %{name: "Finance", description: "Banking, bills, financial statements"},
  %{name: "Travel", description: "Flight bookings, hotel reservations, travel plans"},
  %{name: "Health", description: "Medical appointments, health insurance, pharmacy"}
]
```

## 🛠️ Fallback System

When OpenAI is unavailable, the system uses keyword-based categorization:

### Keyword Mappings
```elixir
keyword_mappings = [
  {"Work", ["work", "job", "career", "office", "meeting", "project", "client", "business"]},
  {"Shopping", ["shopping", "purchase", "buy", "order", "amazon", "ebay", "store"]},
  {"Personal", ["personal", "family", "birthday", "celebration", "friend", "love"]},
  {"News", ["news", "article", "report", "update", "breaking", "latest"]},
  {"Social Media", ["facebook", "twitter", "instagram", "social", "friend request"]}
]
```

## 📊 Performance Monitoring

### Logging
The system provides detailed logging for monitoring:

```elixir
# AI categorization logs
IO.inspect("✅ Email categorized as: #{category.name}")
IO.inspect("📝 AI Summary: #{summary}")

# Error handling logs
IO.inspect("❌ OpenAI API error: #{inspect(error)}")
IO.inspect("🔄 Falling back to keyword-based categorization")
```

### Error Handling
- Graceful degradation when OpenAI is unavailable
- Detailed error messages for debugging
- Automatic fallback to keyword-based categorization

## 🔒 Security Considerations

### API Key Security
- Store API keys in environment variables
- Never commit API keys to version control
- Use `.env` files for local development (not included in repo)

### Rate Limiting
- OpenAI API has rate limits
- The system handles rate limiting gracefully
- Consider implementing retry logic for production

## 🚀 Production Deployment

### Environment Variables
```bash
# Required
export OPENAI_API_KEY=your_production_api_key

# Optional (for monitoring)
export OPENAI_ORGANIZATION=your_org_id
export LOG_LEVEL=info
```

### Monitoring
- Monitor OpenAI API usage and costs
- Set up alerts for API failures
- Track categorization accuracy

## 📈 Advanced Features

### Custom Prompts
You can customize the AI prompts in `lib/ai_email_sorter/ai_service.ex`:

```elixir
defp build_categorization_prompt(email_content, categories) do
  """
  You are an expert email classifier. Analyze this email and categorize it into the most appropriate category.
  
  Available categories:
  #{format_categories(categories)}
  
  Email:
  #{email_content}
  
  Return only the category name.
  """
end
```

### Multi-language Support
The AI can handle emails in multiple languages:

```elixir
# The system automatically detects and processes emails in various languages
# Supported languages: English, Spanish, French, German, etc.
```

## 🐛 Troubleshooting

### Common Issues

1. **"OpenAI API key not found"**
   ```bash
   # Solution: Set the environment variable
   export OPENAI_API_KEY=your_api_key_here
   ```

2. **"API rate limit exceeded"**
   ```bash
   # Solution: Wait and retry, or upgrade your OpenAI plan
   ```

3. **"Categorization failed"**
   ```bash
   # Check: API key validity, network connectivity, OpenAI service status
   ```

### Debug Mode
Enable detailed logging:

```elixir
# In your application
IO.inspect("Processing email with AI...")
IO.inspect("Available categories: #{length(categories)}")
IO.inspect("Email content: #{String.slice(email_content, 0, 200)}...")
```

## 📚 API Reference

### AIService Functions

```elixir
# Categorize an email
AIService.categorize_email(email_content, categories) -> {:ok, category} | {:error, reason}

# Summarize an email
AIService.summarize_email(email_content) -> {:ok, summary} | {:error, reason}

# Analyze unsubscribe forms
AIService.analyze_unsubscribe_form(html_content) -> {:ok, form_data} | {:error, reason}
```

## 🎯 Best Practices

1. **Category Design**
   - Use clear, descriptive category names
   - Provide detailed descriptions for better AI understanding
   - Keep categories mutually exclusive

2. **Email Processing**
   - Process emails in batches for efficiency
   - Implement retry logic for failed API calls
   - Monitor API usage and costs

3. **User Experience**
   - Provide feedback during categorization
   - Allow users to override AI decisions
   - Show confidence scores when possible

## 🔮 Future Enhancements

- **Sentiment Analysis**: Detect email sentiment (positive, negative, neutral)
- **Priority Detection**: Automatically identify urgent emails
- **Spam Detection**: AI-powered spam filtering
- **Language Detection**: Automatic language identification
- **Entity Extraction**: Extract key information (dates, names, amounts)

---

**Your AI Email Sorter is now ready to intelligently categorize emails using OpenAI! 🚀** 