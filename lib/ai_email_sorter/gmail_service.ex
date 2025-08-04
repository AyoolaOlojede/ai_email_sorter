defmodule AiEmailSorter.GmailService do
  @moduledoc """
  Service for interacting with Gmail API.
  """

  alias AiEmailSorter.TokenService

  @gmail_api_base_url "https://gmail.googleapis.com/gmail/v1/users/me"

  def fetch_recent_emails(user, max_results \\ 5) do
    case TokenService.get_valid_access_token(user) do
      {:ok, access_token} ->
        fetch_recent_emails_with_token(access_token, max_results)
      {:error, error} ->
        {:error, "Token error: #{error}"}
    end
  end

  def fetch_recent_emails_with_token(access_token, max_results \\ 5) do
    url = "#{@gmail_api_base_url}/messages"

    headers = [
      {"Authorization", "Bearer #{access_token}"},
      {"Content-Type", "application/json"}
    ]

    params = [
      maxResults: max_results,
      q: "is:unread"
    ]

    case HTTPoison.get(url, headers, params: params) do
      {:ok, %HTTPoison.Response{status_code: 200, body: body}} ->
        case Jason.decode(body) do
          {:ok, %{"messages" => messages}} ->
            {:ok, messages}
          {:ok, _} ->
            {:ok, []}
          {:error, _} ->
            {:error, "Failed to parse Gmail response"}
        end

      {:ok, %HTTPoison.Response{status_code: status_code}} ->
        {:error, "Gmail API error: #{status_code}"}

      {:error, _} ->
        {:error, "Failed to fetch emails"}
    end
  end

  def fetch_unread_emails_with_token(access_token, max_results \\ 5) do
    url = "#{@gmail_api_base_url}/messages"

    headers = [
      {"Authorization", "Bearer #{access_token}"},
      {"Content-Type", "application/json"}
    ]

    params = [
      maxResults: max_results,
      q: "is:unread"
    ]

    case HTTPoison.get(url, headers, params: params) do
      {:ok, %HTTPoison.Response{status_code: 200, body: body}} ->
        case Jason.decode(body) do
          {:ok, %{"messages" => messages}} ->
            {:ok, messages}
          {:ok, _} ->
            {:ok, []}
          {:error, _} ->
            {:error, "Failed to parse Gmail response"}
        end

      {:ok, %HTTPoison.Response{status_code: status_code}} ->
        {:error, "Gmail API error: #{status_code}"}

      {:error, _} ->
        {:error, "Failed to fetch emails"}
    end
  end

  def fetch_recent_unread_emails_with_token(access_token, max_results \\ 5) do
    url = "#{@gmail_api_base_url}/messages"

    headers = [
      {"Authorization", "Bearer #{access_token}"},
      {"Content-Type", "application/json"}
    ]

    params = [
      maxResults: max_results,
      q: "is:unread"
    ]

    IO.inspect("🔍 Fetching unread emails with max_results: #{max_results}")
    IO.inspect("🔍 Gmail API URL: #{url}")
    IO.inspect("🔍 Gmail API params: #{inspect(params)}")

    case HTTPoison.get(url, headers, params: params) do
      {:ok, %HTTPoison.Response{status_code: 200, body: body}} ->
        case Jason.decode(body) do
          {:ok, %{"messages" => messages}} ->
            IO.inspect("✅ Gmail API returned #{length(messages)} messages")
            {:ok, messages}
          {:ok, _} ->
            IO.inspect("✅ Gmail API returned no messages")
            {:ok, []}
          {:error, _} ->
            {:error, "Failed to parse Gmail response"}
        end

      {:ok, %HTTPoison.Response{status_code: status_code}} ->
        {:error, "Gmail API error: #{status_code}"}

      {:error, _} ->
        {:error, "Failed to fetch emails"}
    end
  end

  def fetch_email_details(user, message_id) do
    case TokenService.get_valid_access_token(user) do
      {:ok, access_token} ->
        fetch_email_details_with_token(access_token, message_id)
      {:error, error} ->
        {:error, "Token error: #{error}"}
    end
  end

  def fetch_email_details_with_token(access_token, message_id) do
    url = "#{@gmail_api_base_url}/messages/#{message_id}?format=full"

    headers = [
      {"Authorization", "Bearer #{access_token}"},
      {"Content-Type", "application/json"}
    ]

    case HTTPoison.get(url, headers) do
      {:ok, %HTTPoison.Response{status_code: 200, body: body}} ->
        case Jason.decode(body) do
          {:ok, message_data} ->
            {:ok, parse_email_data(message_data)}
          {:error, _} ->
            {:error, "Failed to parse email data"}
        end

      {:ok, %HTTPoison.Response{status_code: status_code}} ->
        {:error, "Gmail API error: #{status_code}"}

      {:error, _} ->
        {:error, "Failed to fetch email details"}
    end
  end

  def archive_email(user, message_id) do
    case TokenService.get_valid_access_token(user) do
      {:ok, access_token} ->
        archive_email_with_token(access_token, message_id)
      {:error, error} ->
        {:error, "Token error: #{error}"}
    end
  end

  def fetch_recent_emails_for_account(gmail_account, max_results \\ 5) do
    case TokenService.get_valid_access_token_for_account(gmail_account) do
      {:ok, access_token} ->
        fetch_recent_emails_with_token(access_token, max_results)
      {:error, error} ->
        {:error, "Token error: #{error}"}
    end
  end

  def fetch_unread_emails_for_account(gmail_account, max_results \\ 5) do
    case TokenService.get_valid_access_token_for_account(gmail_account) do
      {:ok, access_token} ->
        fetch_unread_emails_with_token(access_token, max_results)
      {:error, error} ->
        {:error, "Token error: #{error}"}
    end
  end

  def fetch_recent_unread_emails_for_account(gmail_account, max_results \\ 5) do
    case TokenService.get_valid_access_token_for_account(gmail_account) do
      {:ok, access_token} ->
        fetch_recent_unread_emails_with_token(access_token, max_results)
      {:error, error} ->
        {:error, "Token error: #{error}"}
    end
  end

  def fetch_email_details_for_account(gmail_account, message_id) do
    case TokenService.get_valid_access_token_for_account(gmail_account) do
      {:ok, access_token} ->
        fetch_email_details_with_token(access_token, message_id)
      {:error, error} ->
        {:error, "Token error: #{error}"}
    end
  end

  def archive_email_for_account(gmail_account, message_id) do
    case TokenService.get_valid_access_token_for_account(gmail_account) do
      {:ok, access_token} ->
        archive_email_with_token(access_token, message_id)
      {:error, error} ->
        {:error, "Token error: #{error}"}
    end
  end

  def archive_email_with_token(access_token, message_id) do
    url = "#{@gmail_api_base_url}/messages/#{message_id}/modify"

    headers = [
      {"Authorization", "Bearer #{access_token}"},
      {"Content-Type", "application/json"}
    ]

    body = Jason.encode!(%{
      removeLabelIds: ["INBOX"]
    })

    IO.inspect("🗂️ Attempting to archive email: #{message_id}")
    IO.inspect("📤 Archive URL: #{url}")
    IO.inspect("📋 Archive body: #{body}")

    case HTTPoison.post(url, body, headers) do
      {:ok, %HTTPoison.Response{status_code: 200}} ->
        IO.inspect("✅ Email archived successfully")
        {:ok, "Email archived successfully"}

      {:ok, %HTTPoison.Response{status_code: 404}} ->
        IO.inspect("❌ Message not found (may already be archived)")
        {:error, "Message not found - may already be archived"}

      {:ok, %HTTPoison.Response{status_code: 401}} ->
        IO.inspect("❌ Unauthorized - token may be invalid or expired")
        {:error, "Unauthorized - token may be invalid or expired"}

      {:ok, %HTTPoison.Response{status_code: 403}} ->
        IO.inspect("❌ Forbidden - insufficient Gmail API permissions")
        {:error, "Forbidden - insufficient Gmail API permissions"}

      {:ok, %HTTPoison.Response{status_code: status_code, body: response_body}} ->
        IO.inspect("❌ Gmail API error: #{status_code}")
        IO.inspect("📄 Response body: #{response_body}")
        {:error, "Failed to archive email: #{status_code}"}

      {:error, %HTTPoison.Error{reason: reason}} ->
        IO.inspect("❌ Network error: #{inspect(reason)}")
        {:error, "Failed to archive email: #{inspect(reason)}"}

      {:error, error} ->
        IO.inspect("❌ Unknown error: #{inspect(error)}")
        {:error, "Failed to archive email: #{inspect(error)}"}
    end
  end

  defp parse_email_data(message_data) do
    headers = message_data["payload"]["headers"] || []

    subject = get_header_value(headers, "Subject") || "No Subject"
    from = get_header_value(headers, "From") || "Unknown"
    to = get_header_value(headers, "To") || ""

    body = extract_email_body(message_data["payload"])

    %{
      id: message_data["id"],
      subject: subject,
      from: from,
      to: to,
      body: body,
      snippet: message_data["snippet"] || ""
    }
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
        # Try URL-safe Base64 first (Gmail's preferred format)
        case Base.url_decode64(data, padding: false) do
          {:ok, decoded} -> decoded
          :error ->
            # Try regular Base64 without padding
            case Base.decode64(data, padding: false) do
              {:ok, decoded} -> decoded
              :error ->
                # Try with padding
                case Base.decode64(data, padding: true) do
                  {:ok, decoded} -> decoded
                  :error -> ""
                end
            end
        end

      %{"parts" => parts} ->
        # First try to find text/plain
        text_part = Enum.find(parts, fn part ->
          part["mimeType"] == "text/plain"
        end)

        if text_part do
          extract_email_body(text_part)
        else
          # Then try text/html
          html_part = Enum.find(parts, fn part ->
            part["mimeType"] == "text/html"
          end)

          if html_part do
            extract_email_body(html_part)
          else
            # Try multipart/alternative
            multipart_part = Enum.find(parts, fn part ->
              part["mimeType"] == "multipart/alternative"
            end)

            if multipart_part do
              extract_email_body(multipart_part)
            else
              ""
            end
          end
        end

      _ ->
        ""
    end
  end

  def delete_email(user, message_id) do
    case TokenService.get_valid_access_token(user) do
      {:ok, access_token} ->
        delete_email_with_token(access_token, message_id)
      {:error, error} ->
        {:error, "Token error: #{error}"}
    end
  end

  def delete_email_with_token(access_token, message_id) do
    url = "#{@gmail_api_base_url}/messages/#{message_id}"

    headers = [
      {"Authorization", "Bearer #{access_token}"},
      {"Content-Type", "application/json"}
    ]

    case HTTPoison.delete(url, headers) do
      {:ok, %HTTPoison.Response{status_code: 204}} ->
        {:ok, "Email deleted successfully"}

      {:ok, %HTTPoison.Response{status_code: status_code}} ->
        {:error, "Failed to delete email: #{status_code}"}

      {:error, _} ->
        {:error, "Failed to delete email"}
    end
  end

  def unsubscribe_from_sender(user, sender_domain) do
    case TokenService.get_valid_access_token(user) do
      {:ok, access_token} ->
        unsubscribe_from_sender_with_token(access_token, sender_domain)
      {:error, error} ->
        {:error, "Token error: #{error}"}
    end
  end

  def unsubscribe_from_sender_with_token(access_token, sender_domain) do
    # Create a filter to automatically archive emails from this sender
    url = "#{@gmail_api_base_url}/settings/filters"

    headers = [
      {"Authorization", "Bearer #{access_token}"},
      {"Content-Type", "application/json"}
    ]

    body = Jason.encode!(%{
      criteria: %{
        from: sender_domain
      },
      action: %{
        removeLabelIds: ["INBOX"],
        addLabelIds: ["TRASH"]
      }
    })

    case HTTPoison.post(url, body, headers) do
      {:ok, %HTTPoison.Response{status_code: 200}} ->
        {:ok, "Unsubscribed from #{sender_domain}"}

      {:ok, %HTTPoison.Response{status_code: status_code}} ->
        {:error, "Failed to unsubscribe: #{status_code}"}

      {:error, _} ->
        {:error, "Failed to unsubscribe"}
    end
  end
end
