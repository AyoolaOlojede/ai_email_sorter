#!/usr/bin/env elixir

# Test script for AI email categorization
# Run with: elixir test_ai_categorization.exs

# Load the application
Application.ensure_all_started(:ai_email_sorter)

# Test AI email categorization
defmodule AICategorizationTest do
  alias AiEmailSorter.{AIService, EmailSorter, Accounts}

  def run_test do
    IO.puts("🤖 Testing AI Email Categorization with OpenAI")
    IO.puts("=" <> String.duplicate("=", 50))

    # Check if OpenAI API key is configured
    api_key = System.get_env("OPENAI_API_KEY")
    if is_nil(api_key) do
      IO.puts("❌ OPENAI_API_KEY not found in environment")
      IO.puts("Please set your OpenAI API key:")
      IO.puts("export OPENAI_API_KEY=your_api_key_here")
      return
    end

    IO.puts("✅ OpenAI API key found: #{String.slice(api_key, 0, 20)}...")

    # Test email categorization
    test_emails = [
      %{
        subject: "Meeting tomorrow at 2 PM",
        from: "boss@company.com",
        body: "Hi team, we have an important meeting tomorrow at 2 PM to discuss the Q4 strategy. Please prepare your reports."
      },
      %{
        subject: "Your Amazon order has shipped",
        from: "noreply@amazon.com",
        body: "Your order #12345 has been shipped and will arrive on Friday. Track your package here."
      },
      %{
        subject: "Happy Birthday!",
        from: "mom@family.com",
        body: "Happy birthday sweetheart! I hope you have a wonderful day. Love you!"
      },
      %{
        subject: "Breaking: Tech company announces new AI breakthrough",
        from: "news@techdaily.com",
        body: "A major tech company has announced a breakthrough in artificial intelligence that could revolutionize the industry."
      },
      %{
        subject: "New friend request on Facebook",
        from: "noreply@facebook.com",
        body: "You have a new friend request from John Doe. Click here to accept or decline."
      }
    ]

    # Create test categories
    categories = [
      %{name: "Work", description: "Professional emails, meetings, business communications"},
      %{name: "Shopping", description: "Online purchases, orders, retail emails"},
      %{name: "Personal", description: "Family, friends, personal communications"},
      %{name: "News", description: "News articles, updates, current events"},
      %{name: "Social Media", description: "Social media notifications, friend requests, updates"}
    ]

    IO.puts("\n📧 Testing AI categorization for #{length(test_emails)} emails...")
    IO.puts("Available categories: #{Enum.map(categories, & &1.name) |> Enum.join(", ")}")

    Enum.each(test_emails, fn email ->
      IO.puts("\n" <> String.duplicate("-", 60))
      IO.puts("📧 Email: #{email.subject}")
      IO.puts("From: #{email.from}")
      IO.puts("Content: #{String.slice(email.body, 0, 100)}...")

      # Test AI categorization
      case AIService.categorize_email(build_email_content(email), categories) do
        {:ok, category} ->
          IO.puts("✅ AI categorized as: #{category.name}")

          # Test AI summarization
          case AIService.summarize_email(build_email_content(email)) do
            {:ok, summary} ->
              IO.puts("📝 AI Summary: #{summary}")
            {:error, error} ->
              IO.puts("❌ Summarization failed: #{error}")
          end

        {:error, error} ->
          IO.puts("❌ Categorization failed: #{error}")
      end
    end)

    IO.puts("\n" <> String.duplicate("=", 60))
    IO.puts("🎉 AI categorization test completed!")
  end

  defp build_email_content(email) do
    """
    Subject: #{email.subject}
    From: #{email.from}
    To: user@example.com

    Body:
    #{email.body}
    """
  end
end

# Run the test
AICategorizationTest.run_test()
