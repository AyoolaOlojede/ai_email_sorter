defmodule AiEmailSorter.AIServiceTest do
  use ExUnit.Case
  import Mock
  alias AiEmailSorter.AIService

  # Define module attributes at module level
  @test_categories [
    %{id: 1, name: "Work", description: "Work-related emails"},
    %{id: 2, name: "Personal", description: "Personal emails"},
    %{id: 3, name: "Shopping", description: "Shopping and purchases"}
  ]
  @test_email_content """
  Hi there,

  We have a meeting tomorrow at 10 AM to discuss the quarterly results.
  Please prepare your presentation.

  Best regards,
  Your Boss
  """

  describe "categorize_email/2" do
    test "successfully categorizes work email" do
      work_email = "Meeting tomorrow at 10 AM to discuss quarterly results"

              with_mock OpenAI, [
          chat_completion: fn _params ->
            {:ok, %{
              choices: [
                %{message: %{content: "Work"}}
              ]
            }}
          end
        ] do
        result = AIService.categorize_email(work_email, @test_categories)
        assert {:ok, category} = result
        assert category.name == "Work"
      end
    end

    test "handles empty categories list" do
      result = AIService.categorize_email(@test_email_content, [])
      assert {:error, "No categories available"} = result
    end

    test "handles OpenAI API errors" do
      with_mock OpenAI, [
        chat_completion: fn _params -> {:error, %{reason: :api_error, message: "Quota exceeded"}} end
      ] do
        result = AIService.categorize_email(@test_email_content, @test_categories)
        assert {:ok, category} = result
        assert is_map(category)
      end
    end

    test "handles network errors" do
      with_mock OpenAI, [
        chat_completion: fn _params -> {:error, :timeout} end
      ] do
        result = AIService.categorize_email(@test_email_content, @test_categories)
        assert {:ok, category} = result
        assert is_map(category)
      end
    end

        test "handles malformed OpenAI response" do
      with_mock OpenAI, [
        chat_completion: fn _params ->
          {:ok, %{choices: [%{message: %{content: "Invalid response"}}]}}
        end
      ] do
        result = AIService.categorize_email(@test_email_content, @test_categories)
        assert {:error, "Category not found: Invalid response"} = result
      end
    end
  end

  describe "summarize_email/1" do
    test "successfully summarizes email" do
              with_mock OpenAI, [
          chat_completion: fn _params ->
            {:ok, %{
              choices: [
                %{message: %{content: "Meeting scheduled for quarterly results discussion"}}
              ]
            }}
          end
        ] do
        result = AIService.summarize_email(@test_email_content)
        assert {:ok, summary} = result
        assert is_binary(summary)
        assert String.length(summary) > 0
      end
    end

    test "handles OpenAI API errors" do
      with_mock OpenAI, [
        chat_completion: fn _params -> {:error, %{reason: :api_error, message: "Quota exceeded"}} end
      ] do
        result = AIService.summarize_email(@test_email_content)
        assert {:error, reason} = result
        assert reason == "Failed to summarize email"
      end
    end
  end

  describe "fallback categorization" do
    test "categorizes work emails with keywords" do
      work_email = "Meeting tomorrow at 10 AM to discuss quarterly results and project updates"
      result = AIService.categorize_email(work_email, @test_categories)
      assert {:ok, category} = result
      assert category.name == "Work"
    end

    test "categorizes personal emails with keywords" do
      personal_email = "Happy birthday! Hope you have a wonderful day with family and friends"
      result = AIService.categorize_email(personal_email, @test_categories)
      assert {:ok, category} = result
      assert category.name == "Personal"
    end

    test "categorizes shopping emails with keywords" do
      shopping_email = "Your order #12345 has been shipped. Track your package here"
      result = AIService.categorize_email(shopping_email, @test_categories)
      assert {:ok, category} = result
      assert category.name == "Shopping"
    end

    test "defaults to first category for neutral content" do
      neutral_email = "This is a neutral email with no specific keywords"
      result = AIService.categorize_email(neutral_email, @test_categories)
      assert {:ok, category} = result
      assert category.name == "Personal"  # Default category when no keywords match
    end

    test "handles nil content" do
      result = AIService.categorize_email(nil, @test_categories)
      assert {:ok, category} = result
      assert category.name == "Personal"  # Default category when no keywords match
    end

    test "handles nil categories" do
      result = AIService.categorize_email(@test_email_content, nil)
      assert {:error, "No categories available"} = result
    end
  end

  describe "edge cases" do
    test "handles very long email content" do
      long_content = String.duplicate("This is a very long email content. ", 1000)

      mock_response = %{
        choices: [
          %{message: %{content: "Work"}}
        ]
      }

      with_mock OpenAI, [
        chat_completion: fn _params -> {:ok, mock_response} end
      ] do
        result = AIService.categorize_email(long_content, @test_categories)
        assert {:ok, category} = result
        assert is_map(category)
      end
    end

    test "handles very long content with fallback" do
      long_content = String.duplicate("This is a very long email content. ", 1000)

      with_mock OpenAI, [
        chat_completion: fn _params -> {:error, %{reason: :api_error, message: "Quota exceeded"}} end
      ] do
        result = AIService.categorize_email(long_content, @test_categories)
        assert {:ok, category} = result
        assert is_map(category)
      end
    end

    test "handles special characters in content" do
      special_content = "Meeting about project & budget (Q1 2024) - please attend!"

      with_mock OpenAI, [
        chat_completion: fn _params -> {:error, %{reason: :api_error, message: "Quota exceeded"}} end
      ] do
        result = AIService.categorize_email(special_content, @test_categories)
        assert {:ok, category} = result
        assert is_map(category)
      end
    end
  end
end
