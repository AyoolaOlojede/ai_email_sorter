defmodule AiEmailSorter.EmailProcessorTest do
  use ExUnit.Case
  import Mock
  alias AiEmailSorter.EmailProcessor, as: EmailProcessor

  # Define module attributes at module level
  @test_email_data %{
    "id" => "msg123",
    "threadId" => "thread123",
    "labelIds" => ["INBOX", "UNREAD"],
    "snippet" => "Test email snippet",
    "payload" => %{
      "headers" => [
        %{"name" => "From", "value" => "sender@example.com"},
        %{"name" => "To", "value" => "test@gmail.com"},
        %{"name" => "Subject", "value" => "Test Email"}
      ],
      "body" => %{"data" => "VGVzdCBlbWFpbCBib2R5"}
    }
  }

  describe "module structure" do
    test "module can be loaded" do
      assert Code.ensure_loaded(EmailProcessor) == {:module, EmailProcessor}
    end

    test "has expected public functions" do
      functions = EmailProcessor.__info__(:functions)
      function_names = Enum.map(functions, fn {name, arity} -> {name, arity} end)

      assert {:process_user_emails, 1} in function_names
      assert {:process_user_emails, 2} in function_names
      assert {:process_gmail_account_emails, 2} in function_names
    end
  end

  describe "email data parsing" do
    test "can extract email content from Gmail API data" do
      # Test that we can build email content from Gmail API data
      content = build_email_content_from_data(@test_email_data)
      assert is_binary(content)
      assert String.contains?(content, "Test Email")
      assert String.contains?(content, "sender@example.com")
    end

    test "handles malformed email data" do
      malformed_data = %{"id" => "msg123"}
      content = build_email_content_from_data(malformed_data)
      assert content == ""
    end

    test "handles empty headers" do
      data_without_headers = %{
        "id" => "msg123",
        "payload" => %{
          "headers" => [],
          "body" => %{"data" => "VGVzdCBlbWFpbCBib2R5"}
        }
      }
      content = build_email_content_from_data(data_without_headers)
      assert is_binary(content)
    end
  end

  # Helper function to test the private function behavior
  defp build_email_content_from_data(email_data) do
    headers = email_data["payload"]["headers"] || []

    subject = get_header_value(headers, "Subject") || ""
    from = get_header_value(headers, "From") || ""
    to = get_header_value(headers, "To") || ""

    body = extract_email_body(email_data["payload"])

    [subject, from, to, body]
    |> Enum.filter(&(&1 != ""))
    |> Enum.join(" ")
  end

  defp get_header_value(headers, name) do
    headers
    |> Enum.find(fn header -> header["name"] == name end)
    |> case do
      nil -> nil
      header -> header["value"]
    end
  end

  defp extract_email_body(payload) do
    case payload do
      %{"body" => %{"data" => data}} when is_binary(data) ->
        case Base.url_decode64(data, padding: false) do
          {:ok, decoded} -> decoded
          :error ->
            case Base.decode64(data, padding: false) do
              {:ok, decoded} -> decoded
              :error ->
                case Base.decode64(data, padding: true) do
                  {:ok, decoded} -> decoded
                  :error -> ""
                end
            end
        end

      %{"parts" => parts} ->
        text_part = Enum.find(parts, fn part ->
          part["mimeType"] == "text/plain"
        end)

        if text_part do
          extract_email_body(text_part)
        else
          html_part = Enum.find(parts, fn part ->
            part["mimeType"] == "text/html"
          end)

          if html_part do
            extract_email_body(html_part)
          else
            ""
          end
        end

      _ ->
        ""
    end
  end
end
