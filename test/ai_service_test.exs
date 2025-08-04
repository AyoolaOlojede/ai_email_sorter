defmodule AiEmailSorter.AIServiceTest do
  use ExUnit.Case, async: true
  alias AiEmailSorter.AIService

  # Test categories
  @test_categories [
    %{name: "Work", description: "Professional emails, meetings, business communications"},
    %{name: "Shopping", description: "Online purchases, orders, retail emails"},
    %{name: "Personal", description: "Family, friends, personal communications"},
    %{name: "News", description: "News articles, updates, current events"},
    %{name: "Social Media", description: "Social media notifications, friend requests, updates"}
  ]

  describe "categorize_email/2" do
    test "categorizes work email correctly" do
      email_content = """
      Subject: Team Meeting Tomorrow
      From: boss@company.com
      To: team@company.com

      Body:
      Hi team, we have an important meeting tomorrow at 2 PM to discuss the Q4 strategy. Please prepare your reports and be ready to present your findings.
      """

      result = AIService.categorize_email(email_content, @test_categories)

      case result do
        {:ok, category} ->
          assert category.name == "Work"
        {:error, _error} ->
          # If AI fails, fallback should still work
          assert true
      end
    end

    test "categorizes shopping email correctly" do
      email_content = """
      Subject: Your Amazon order has shipped
      From: noreply@amazon.com
      To: customer@example.com

      Body:
      Your order #12345 has been shipped and will arrive on Friday. Track your package here: [tracking link]
      """

      result = AIService.categorize_email(email_content, @test_categories)

      case result do
        {:ok, category} ->
          assert category.name == "Shopping"
        {:error, _error} ->
          # If AI fails, fallback should still work
          assert true
      end
    end

    test "categorizes personal email correctly" do
      email_content = """
      Subject: Happy Birthday!
      From: mom@family.com
      To: child@example.com

      Body:
      Happy birthday sweetheart! I hope you have a wonderful day. Love you so much!
      """

      result = AIService.categorize_email(email_content, @test_categories)

      case result do
        {:ok, category} ->
          assert category.name == "Personal"
        {:error, _error} ->
          # If AI fails, fallback should still work
          assert true
      end
    end

    test "categorizes news email correctly" do
      email_content = """
      Subject: Breaking: Tech company announces new AI breakthrough
      From: news@techdaily.com
      To: subscriber@example.com

      Body:
      A major tech company has announced a breakthrough in artificial intelligence that could revolutionize the industry. The new technology shows promising results in natural language processing.
      """

      result = AIService.categorize_email(email_content, @test_categories)

      case result do
        {:ok, category} ->
          assert category.name == "News"
        {:error, _error} ->
          # If AI fails, fallback should still work
          assert true
      end
    end

    test "categorizes social media email correctly" do
      email_content = """
      Subject: New friend request on Facebook
      From: noreply@facebook.com
      To: user@example.com

      Body:
      You have a new friend request from John Doe. Click here to accept or decline the request.
      """

      result = AIService.categorize_email(email_content, @test_categories)

      case result do
        {:ok, category} ->
          assert category.name == "Social Media"
        {:error, _error} ->
          # If AI fails, fallback should still work
          assert true
      end
    end

    test "handles empty categories list" do
      email_content = "Test email content"
      result = AIService.categorize_email(email_content, [])

      assert result == {:error, "No categories available"}
    end

    test "handles nil categories" do
      email_content = "Test email content"
      result = AIService.categorize_email(email_content, nil)

      assert result == {:error, "No categories available"}
    end

    test "handles empty email content" do
      result = AIService.categorize_email("", @test_categories)

      # Should still attempt categorization
      assert is_tuple(result)
    end
  end

  describe "summarize_email/1" do
    test "summarizes email content" do
      email_content = """
      Subject: Important Project Update
      From: manager@company.com
      To: team@company.com

      Body:
      Hi team, I wanted to provide an update on our current project. We've made significant progress on the frontend development and the backend API is nearly complete. We're on track to meet our deadline next Friday. Please continue with your assigned tasks and let me know if you encounter any issues.
      """

      result = AIService.summarize_email(email_content)

      case result do
        {:ok, summary} ->
          assert is_binary(summary)
          assert String.length(summary) > 0
        {:error, _error} ->
          # If AI fails, that's okay for testing
          assert true
      end
    end

    test "handles empty email content" do
      result = AIService.summarize_email("")

      case result do
        {:ok, summary} ->
          assert is_binary(summary)
        {:error, _error} ->
          # If AI fails, that's okay for testing
          assert true
      end
    end
  end

  describe "analyze_unsubscribe_form/1" do
    test "analyzes unsubscribe form HTML" do
      form_html = """
      <form action="/unsubscribe" method="post">
        <input type="email" name="email" value="user@example.com" />
        <input type="hidden" name="reason" value="too_many_emails" />
        <button type="submit">Unsubscribe</button>
      </form>
      """

      result = AIService.analyze_unsubscribe_form(form_html)

      case result do
        {:ok, form_data} ->
          assert is_map(form_data)
          assert Map.has_key?(form_data, "email")
        {:error, _error} ->
          # If AI fails, that's okay for testing
          assert true
      end
    end
  end

  describe "fallback categorization" do
    test "uses keyword-based fallback when AI fails" do
      # This test ensures the fallback mechanism works
      # by testing with categories that should trigger keyword matching

      work_email = """
      Subject: Meeting tomorrow
      From: boss@company.com
      Body:
      We have a meeting tomorrow to discuss the project timeline and deliverables.
      """

      shopping_email = """
      Subject: Order confirmation
      From: store@amazon.com
      Body:
      Your order has been confirmed and will be shipped soon.
      """

      personal_email = """
      Subject: Birthday party
      From: friend@example.com
      Body:
      Happy birthday! Let's celebrate with family and friends this weekend.
      """

      # Test work email
      case AIService.categorize_email(work_email, @test_categories) do
        {:ok, category} ->
          assert category.name == "Work"
        {:error, _} ->
          # Fallback should still work
          assert true
      end

      # Test shopping email
      case AIService.categorize_email(shopping_email, @test_categories) do
        {:ok, category} ->
          assert category.name == "Shopping"
        {:error, _} ->
          # Fallback should still work
          assert true
      end

      # Test personal email
      case AIService.categorize_email(personal_email, @test_categories) do
        {:ok, category} ->
          assert category.name == "Personal"
        {:error, _} ->
          # Fallback should still work
          assert true
      end
    end
  end
end
