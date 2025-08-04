defmodule AiEmailSorter.AIService do
  @moduledoc """
  Service for AI-powered email processing using OpenAI.
  """



  def categorize_email(email_content, categories) do
    prompt = build_categorization_prompt(email_content, categories)

    IO.inspect("Categorizing email with #{if categories, do: length(categories), else: 0} categories")
    IO.inspect("Available categories: #{if categories, do: Enum.map(categories, & &1.name), else: []}")
    if email_content do
      IO.inspect("Email content preview: #{String.slice(email_content, 0, 200)}...")
    else
      IO.inspect("Email content preview: nil")
    end

    # Check if we have categories
    if is_nil(categories) or length(categories) == 0 do
      IO.inspect("No categories found - skipping AI categorization")
      {:error, "No categories available"}
    else
      # Get API key from environment
      api_key = System.get_env("OPENAI_API_KEY")
    if is_nil(api_key) do
      IO.inspect("❌ OpenAI API key not found in environment")
      {:error, "OpenAI API key not configured"}
    else
      IO.inspect("✅ OpenAI API key found: #{String.slice(api_key, 0, 20)}...")

      case OpenAI.chat_completion(
        api_key: api_key,
        model: "gpt-3.5-turbo",
        messages: [
          %{
            role: "system",
            content: "You are an email categorization assistant. Analyze the email content and categorize it into the most appropriate category. Return only the category name, nothing else."
          },
          %{
            role: "user",
            content: prompt
          }
        ],
        max_tokens: 50,
        temperature: 0.1
      ) do
      {:ok, %{choices: [%{message: %{content: category_name}}]}} ->
        category_name = String.trim(category_name)
        IO.inspect("AI returned category: #{category_name}")
        result = find_category_by_name(categories, category_name)
        IO.inspect("Category match result: #{inspect(result)}")
        result

      {:error, error} ->
        IO.inspect("OpenAI API error: #{inspect(error)}")
        IO.inspect("🔄 Falling back to keyword-based categorization")
        fallback_categorize_email(email_content, categories)
      end
    end
  end
  end

  defp fallback_categorize_email(email_content, categories) do
    email_lower = if email_content, do: String.downcase(email_content), else: ""

    # Define keyword mappings for each category
    keyword_mappings = [
      {"Work", ["work", "job", "career", "office", "meeting", "project", "client", "business", "professional", "resume", "interview", "employment", "salary", "promotion", "pip", "accenture"]},
      {"Personal", ["personal", "family", "birthday", "celebration", "party", "friend", "love", "relationship", "home", "family", "mother", "father", "sister", "brother", "wife", "husband"]},
      {"Shopping", ["shopping", "purchase", "buy", "order", "amazon", "ebay", "store", "retail", "discount", "sale", "deal", "price", "cost", "payment", "transaction"]},
      {"Social Media", ["facebook", "twitter", "instagram", "linkedin", "social", "post", "comment", "like", "share", "friend", "follow", "profile", "notification", "update"]},
      {"News", ["news", "article", "report", "update", "breaking", "latest", "headline", "journal", "media", "press", "announcement", "statement"]},
      {"News Letters", ["newsletter", "subscription", "newsletter", "digest", "weekly", "monthly", "update", "newsletter"]},
      {"Game", ["game", "gaming", "play", "player", "score", "level", "achievement", "tournament", "match", "gaming", "game"]}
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
        IO.inspect("🔍 Keyword-based categorization found: #{category_name} (#{count} matches)")
        find_category_by_name(categories, category_name)
      _ ->
        IO.inspect("🔍 No keyword matches found, defaulting to Personal")
        find_category_by_name(categories, "Personal")
    end
  end

  def summarize_email(email_content) do
    prompt = """
    Please provide a concise summary of this email in 2-3 sentences:

    #{email_content}
    """

    # Get API key from environment
    api_key = System.get_env("OPENAI_API_KEY")
    if is_nil(api_key) do
      IO.inspect("❌ OpenAI API key not found in environment")
      {:error, "OpenAI API key not configured"}
    else
      IO.inspect("✅ OpenAI API key found for summarization: #{String.slice(api_key, 0, 20)}...")

      case OpenAI.chat_completion(
        api_key: api_key,
        model: "gpt-3.5-turbo",
        messages: [
          %{
            role: "system",
            content: "You are an email summarization assistant. Provide clear, concise summaries of emails."
          },
          %{
            role: "user",
            content: prompt
          }
        ],
        max_tokens: 150,
        temperature: 0.3
      ) do
      {:ok, %{choices: [%{message: %{content: summary}}]}} ->
        {:ok, String.trim(summary)}

      {:error, _error} ->
        {:error, "Failed to summarize email"}
      end
    end
  end

  defp build_categorization_prompt(email_content, categories) do
    category_descriptions =
      if categories do
        categories
        |> Enum.map(fn category ->
          "- #{category.name}: #{category.description}"
        end)
        |> Enum.join("\n")
      else
        ""
      end

    """
    Please categorize this email into one of the following categories:

    #{category_descriptions}

    Email content:
    #{email_content}

    Return only the category name, nothing else.
    """
  end

  defp find_category_by_name(categories, category_name) do
    case Enum.find(categories, fn category ->
      String.downcase(category.name) == String.downcase(category_name)
    end) do
      nil -> {:error, "Category not found: #{category_name}"}
      category -> {:ok, category}
    end
  end

  def analyze_unsubscribe_form(prompt) do
    # Get API key from environment
    api_key = System.get_env("OPENAI_API_KEY")
    if is_nil(api_key) do
      IO.inspect("❌ OpenAI API key not found in environment")
      {:error, "OpenAI API key not configured"}
    else
      IO.inspect("✅ OpenAI API key found for form analysis: #{String.slice(api_key, 0, 20)}...")

      case OpenAI.chat_completion(
        api_key: api_key,
        model: "gpt-4",
        messages: [
          %{
            role: "system",
            content: "You are an AI assistant that analyzes unsubscribe forms and determines what data should be submitted. Return only valid JSON, no other text."
          },
          %{
            role: "user",
            content: prompt
          }
        ],
        max_tokens: 500,
        temperature: 0.1
      ) do
        {:ok, %{choices: [%{message: %{content: response}}]}} ->
          case Jason.decode(String.trim(response)) do
            {:ok, form_data} -> {:ok, form_data}
            {:error, _} -> {:error, "Failed to parse AI response as JSON"}
          end

        {:error, error} ->
          IO.inspect("OpenAI API error: #{inspect(error)}")
          {:error, "Failed to analyze unsubscribe form"}
      end
    end
  end
end
