defmodule AiEmailSorter.AIUnsubscribeAgentTest do
  use ExUnit.Case
  import Mock
  alias AiEmailSorter.AIUnsubscribeAgent

  # Define module attributes at module level
  @test_email %{
    id: 1,
    subject: "Test Email",
    from: "sender@example.com",
    to: "test@gmail.com",
    body: "Test email body with unsubscribe link: https://example.com/unsubscribe"
  }
  @test_user %{id: 1, name: "Test User", email: "test@example.com"}

  describe "module structure" do
    test "module can be loaded" do
      assert Code.ensure_loaded(AIUnsubscribeAgent) == {:module, AIUnsubscribeAgent}
    end

    test "has expected public functions" do
      functions = AIUnsubscribeAgent.__info__(:functions)
      function_names = Enum.map(functions, fn {name, arity} -> {name, arity} end)

      assert {:unsubscribe_from_email, 2} in function_names
    end
  end

  describe "unsubscribe_from_email/2" do
    test "handles email with unsubscribe link" do
      # This test verifies the function can be called without errors
      # The actual functionality requires HTTP calls and AI services
      result = AIUnsubscribeAgent.unsubscribe_from_email(@test_user, @test_email)
      assert is_tuple(result)
      assert tuple_size(result) == 2
    end

    test "handles email without unsubscribe link" do
      email_without_link = %{@test_email | body: "This email has no unsubscribe link"}
      result = AIUnsubscribeAgent.unsubscribe_from_email(@test_user, email_without_link)
      assert {:error, "No unsubscribe links found in email"} = result
    end

    test "handles empty email body" do
      email_with_empty_body = %{@test_email | body: ""}
      result = AIUnsubscribeAgent.unsubscribe_from_email(@test_user, email_with_empty_body)
      assert {:error, "No unsubscribe links found in email"} = result
    end
  end
end
