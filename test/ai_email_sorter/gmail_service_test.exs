defmodule AiEmailSorter.GmailServiceTest do
  use ExUnit.Case
  import Mock
  alias AiEmailSorter.GmailService

  # Define module attributes at module level
  @test_gmail_account %{id: 1, email: "test@gmail.com", user_id: 1, access_token: "fake_token", refresh_token: "fake_refresh_token", token_expires_at: DateTime.utc_now()}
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

  describe "fetch_recent_unread_emails_with_token/2" do
    test "successfully fetches unread emails with token" do
      mock_response = %{
        "messages" => [@test_email_data]
      }

      with_mock HTTPoison, [
        get: fn _url, _headers, _opts ->
          {:ok, %HTTPoison.Response{status_code: 200, body: Jason.encode!(mock_response)}}
        end
      ] do
        result = GmailService.fetch_recent_unread_emails_with_token("fake_token", 5)
        assert {:ok, messages} = result
        assert length(messages) == 1
        assert Enum.at(messages, 0)["id"] == "msg123"
      end
    end

    test "handles HTTP errors" do
      with_mock HTTPoison, [
        get: fn _url, _headers, _opts ->
          {:error, %HTTPoison.Error{reason: :timeout}}
        end
      ] do
        result = GmailService.fetch_recent_unread_emails_with_token("fake_token", 5)
        assert {:error, "Failed to fetch emails"} = result
      end
    end

    test "handles malformed response" do
      with_mock HTTPoison, [
        get: fn _url, _headers, _opts ->
          {:ok, %HTTPoison.Response{status_code: 200, body: "invalid json"}}
        end
      ] do
        result = GmailService.fetch_recent_unread_emails_with_token("fake_token", 5)
        assert {:error, _} = result
      end
    end
  end

  describe "fetch_email_details_with_token/2" do
    test "successfully fetches email details with token" do
      with_mock HTTPoison, [
        get: fn _url, _headers ->
          {:ok, %HTTPoison.Response{status_code: 200, body: Jason.encode!(@test_email_data)}}
        end
      ] do
        result = GmailService.fetch_email_details_with_token("fake_token", "msg123")
        assert {:ok, email_data} = result
        assert email_data.id == "msg123"
        assert email_data.subject == "Test Email"
        assert email_data.from == "sender@example.com"
      end
    end

    test "handles fetch details errors" do
      with_mock HTTPoison, [
        get: fn _url, _headers ->
          {:error, %HTTPoison.Error{reason: :timeout}}
        end
      ] do
        result = GmailService.fetch_email_details_with_token("fake_token", "msg123")
        assert {:error, "Failed to fetch email details"} = result
      end
    end
  end

  describe "archive_email_with_token/2" do
    test "successfully archives email with token" do
      with_mock HTTPoison, [
        post: fn _url, _body, _headers ->
          {:ok, %HTTPoison.Response{status_code: 200, body: "{}"}}
        end
      ] do
        result = GmailService.archive_email_with_token("fake_token", "msg123")
        assert {:ok, "Email archived successfully"} = result
      end
    end

    test "handles archive errors" do
      with_mock HTTPoison, [
        post: fn _url, _body, _headers ->
          {:error, %HTTPoison.Error{reason: :timeout}}
        end
      ] do
        result = GmailService.archive_email_with_token("fake_token", "msg123")
        assert {:error, "Failed to archive email"} = result
      end
    end
  end

  describe "delete_email_with_token/2" do
    test "successfully deletes email with token" do
      with_mock HTTPoison, [
        delete: fn _url, _headers ->
          {:ok, %HTTPoison.Response{status_code: 204, body: ""}}
        end
      ] do
        result = GmailService.delete_email_with_token("fake_token", "msg123")
        assert {:ok, "Email deleted successfully"} = result
      end
    end

    test "handles delete errors" do
      with_mock HTTPoison, [
        delete: fn _url, _headers ->
          {:error, %HTTPoison.Error{reason: :timeout}}
        end
      ] do
        result = GmailService.delete_email_with_token("fake_token", "msg123")
        assert {:error, "Failed to delete email"} = result
      end
    end
  end
end
