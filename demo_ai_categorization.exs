#!/usr/bin/env elixir

# AI Email Categorization Demo
# This script demonstrates how to use OpenAI for email categorization

# Load the application
Application.ensure_all_started(:ai_email_sorter)

defmodule AICategorizationDemo do
  alias AiEmailSorter.AIService

  def run_demo do
    IO.puts("🤖 AI Email Categorization Demo")
    IO.puts("=" <> String.duplicate("=", 50))

    # Check OpenAI API key
    api_key = System.get_env("OPENAI_API_KEY")
    if is_nil(api_key) do
      IO.puts("❌ OPENAI_API_KEY not found in environment")
      IO.puts("\n📝 To set up OpenAI API key:")
      IO.puts("1. Get your API key from https://platform.openai.com/api-keys")
      IO.puts("2. Set the environment variable:")
      IO.puts("   export OPENAI_API_KEY=your_api_key_here")
      IO.puts("3. Run this demo again")
      return
    end

    IO.puts("✅ OpenAI API key found: #{String.slice(api_key, 0, 20)}...")

    # Demo categories
    categories = [
      %{name: "Work", description: "Professional emails, meetings, business communications"},
      %{name: "Shopping", description: "Online purchases, orders, retail emails"},
      %{name: "Personal", description: "Family, friends, personal communications"},
      %{name: "News", description: "News articles, updates, current events"},
      %{name: "Social Media", description: "Social media notifications, friend requests, updates"}
    ]

    # Demo emails
    demo_emails = [
      %{
        name: "Work Meeting",
        content: """
        Subject: Q4 Strategy Meeting
        From: ceo@company.com
        To: team@company.com

        Body:
        Hi team, we have a critical meeting tomorrow at 2 PM to discuss our Q4 strategy and budget planning. Please prepare your department reports and be ready to present your findings. This meeting will determine our roadmap for the next quarter.
        """
      },
      %{
        name: "Amazon Order",
        content: """
        Subject: Your order has shipped!
        From: noreply@amazon.com
        To: customer@example.com

        Body:
        Great news! Your order #12345 has been shipped and is on its way. Expected delivery: Friday, Dec 15. Track your package: [tracking link]. Thank you for shopping with Amazon!
        """
      },
      %{
        name: "Birthday Wish",
        content: """
        Subject: Happy Birthday Sweetheart!
        From: mom@family.com
        To: child@example.com

        Body:
        Happy birthday my dear! I hope you have the most wonderful day filled with love and joy. I'm so proud of the person you've become. Love you so much! ❤️
        """
      },
      %{
        name: "Tech News",
        content: """
        Subject: Breaking: AI Breakthrough Announced
        From: news@techdaily.com
        To: subscriber@example.com

        Body:
        A major tech company has announced a revolutionary breakthrough in artificial intelligence. The new technology shows unprecedented results in natural language processing and could transform how we interact with computers. Industry experts are calling it a game-changer.
        """
      },
      %{
        name: "Facebook Notification",
        content: """
        Subject: New friend request
        From: noreply@facebook.com
        To: user@example.com

        Body:
        You have a new friend request from John Doe. John is a mutual friend with 5 of your friends. Click here to accept or decline the request.
        """
      }
    ]

    IO.puts("\n📧 Processing #{length(demo_emails)} demo emails with AI...")
    IO.puts("Available categories: #{Enum.map(categories, & &1.name) |> Enum.join(", ")}")

    Enum.each(demo_emails, fn email ->
      IO.puts("\n" <> String.duplicate("-", 60))
      IO.puts("📧 #{email.name}")
      IO.puts("Content: #{String.slice(email.content, 0, 80)}...")

      # Test AI categorization
      case AIService.categorize_email(email.content, categories) do
        {:ok, category} ->
          IO.puts("✅ AI categorized as: #{category.name}")

          # Test AI summarization
          case AIService.summarize_email(email.content) do
            {:ok, summary} ->
              IO.puts("📝 AI Summary: #{summary}")
            {:error, error} ->
              IO.puts("❌ Summarization failed: #{error}")
          end

        {:error, error} ->
          IO.puts("❌ Categorization failed: #{error}")
          IO.puts("🔄 Falling back to keyword-based categorization...")

          # Test fallback categorization
          case test_fallback_categorization(email.content, categories) do
            {:ok, category} ->
              IO.puts("✅ Fallback categorized as: #{category.name}")
            {:error, fallback_error} ->
              IO.puts("❌ Fallback also failed: #{fallback_error}")
          end
      end
    end)

    IO.puts("\n" <> String.duplicate("=", 60))
    IO.puts("🎉 Demo completed!")
    IO.puts("\n💡 Key Features Demonstrated:")
    IO.puts("• AI-powered email categorization using OpenAI GPT-3.5-turbo")
    IO.puts("• Intelligent email summarization")
    IO.puts("• Fallback keyword-based categorization when AI is unavailable")
    IO.puts("• Support for custom user-defined categories")
  end

  defp test_fallback_categorization(email_content, categories) do
    email_lower = String.downcase(email_content)

    # Define keyword mappings for each category
    keyword_mappings = [
      {"Work", ["work", "job", "career", "office", "meeting", "project", "client", "business", "professional", "resume", "interview", "employment", "salary", "promotion", "pip", "accenture", "company", "team", "strategy", "budget", "quarter", "department"]},
      {"Personal", ["personal", "family", "birthday", "celebration", "party", "friend", "love", "relationship", "home", "family", "mother", "father", "sister", "brother", "wife", "husband", "sweetheart", "dear", "love you"]},
      {"Shopping", ["shopping", "purchase", "buy", "order", "amazon", "ebay", "store", "retail", "discount", "sale", "deal", "price", "cost", "payment", "transaction", "shipped", "delivery", "tracking"]},
      {"Social Media", ["facebook", "twitter", "instagram", "linkedin", "social", "post", "comment", "like", "share", "friend", "follow", "profile", "notification", "update", "friend request"]},
      {"News", ["news", "article", "report", "update", "breaking", "latest", "headline", "journal", "media", "press", "announcement", "statement", "breakthrough", "technology", "revolutionary"]}
    ]

    # Find the category with the most keyword matches
    best_match = keyword_mappings
    |> Enum.map(fn {category_name, keywords} ->
      match_count = keywords
      |> Enum.count(fn keyword ->
        String.contains?(email_lower, keyword)
      end)
      {category_name, match_count}
    end)
    |> Enum.max_by(fn {_category_name, count} -> count end, fn -> {"Personal", 0} end)

    case best_match do
      {category_name, count} when count > 0 ->
        find_category_by_name(categories, category_name)
      _ ->
        find_category_by_name(categories, "Personal")
    end
  end

  defp find_category_by_name(categories, category_name) do
    case Enum.find(categories, fn category ->
      String.downcase(category.name) == String.downcase(category_name)
    end) do
      nil -> {:error, "Category not found: #{category_name}"}
      category -> {:ok, category}
    end
  end
end

# Run the demo
AICategorizationDemo.run_demo()
