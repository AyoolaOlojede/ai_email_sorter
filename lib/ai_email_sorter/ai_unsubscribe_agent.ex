defmodule AiEmailSorter.AIUnsubscribeAgent do
  @moduledoc """
  AI agent that automatically unsubscribes from emails by finding unsubscribe links
  and intelligently filling out forms.
  """

  alias AiEmailSorter.TokenService

  def unsubscribe_from_email(user, email) do
    # Extract unsubscribe links from email body
    unsubscribe_links = extract_unsubscribe_links(email.body)

    if length(unsubscribe_links) > 0 do
      # Process each unsubscribe link
      results = Enum.map(unsubscribe_links, fn link ->
        process_unsubscribe_link(link, email)
      end)

      # Return success if any unsubscribe was successful
      if Enum.any?(results, fn {status, _} -> status == :ok end) do
        {:ok, "Successfully unsubscribed from #{email.from}"}
      else
        {:error, "Failed to unsubscribe from all links"}
      end
    else
      {:error, "No unsubscribe links found in email"}
    end
  end

  defp extract_unsubscribe_links(email_body) do
    # Common unsubscribe link patterns
    patterns = [
      ~r/unsubscribe/i,
      ~r/opt.?out/i,
      ~r/remove.?subscription/i,
      ~r/cancel.?subscription/i,
      ~r/stop.?receiving/i,
      ~r/click.?here.?to.?unsubscribe/i
    ]

    # Find all links in the email body
    links = extract_links(email_body)

    # Filter links that match unsubscribe patterns
    Enum.filter(links, fn link ->
      Enum.any?(patterns, fn pattern ->
        String.match?(link, pattern)
      end)
    end)
  end

  defp extract_links(text) do
    # Extract URLs from text using regex
    url_pattern = ~r/https?:\/\/[^\s<>"]+/

    case Regex.scan(url_pattern, text) do
      [] -> []
      matches -> Enum.map(matches, fn [url] -> url end)
    end
  end

  defp process_unsubscribe_link(url, email) do
    # Use AI to analyze the unsubscribe page and fill out forms
    case analyze_unsubscribe_page(url, email) do
      {:ok, form_data} ->
        submit_unsubscribe_form(url, form_data)

      {:error, reason} ->
        {:error, "Failed to analyze unsubscribe page: #{reason}"}
    end
  end

  defp analyze_unsubscribe_page(url, email) do
    # Fetch the unsubscribe page
    case HTTPoison.get(url) do
      {:ok, %HTTPoison.Response{status_code: 200, body: html}} ->
        # Use AI to analyze the page and determine what needs to be filled out
        analyze_page_with_ai(html, email)

      {:ok, %HTTPoison.Response{status_code: status_code}} ->
        {:error, "HTTP #{status_code}"}

      {:error, _} ->
        {:error, "Failed to fetch page"}
    end
  end

  defp analyze_page_with_ai(html, email) do
    # Extract email from the original email
    email_address = extract_email_from_text(email.from)

    prompt = """
    Analyze this unsubscribe page HTML and determine what form fields need to be filled out.
    The user's email address is: #{email_address}

    HTML:
    #{html}

    Return a JSON object with the form data that should be submitted. Include:
    - email field (if present)
    - any checkboxes that should be checked
    - any radio buttons that should be selected
    - any other required fields

    Example response:
    {
      "email": "user@example.com",
      "unsubscribe_reason": "no_longer_interested",
      "confirm_unsubscribe": true
    }
    """

    case AiEmailSorter.AIService.analyze_unsubscribe_form(prompt) do
      {:ok, form_data} ->
        {:ok, form_data}

      {:error, _} ->
        # Fallback: try to find email field and submit
        {:ok, %{"email" => email_address}}
    end
  end

  defp submit_unsubscribe_form(url, form_data) do
    headers = [
      {"Content-Type", "application/x-www-form-urlencoded"},
      {"User-Agent", "Mozilla/5.0 (compatible; AI Email Sorter)"}
    ]

    # Convert form data to URL-encoded format
    body = URI.encode_query(form_data)

    case HTTPoison.post(url, body, headers) do
      {:ok, %HTTPoison.Response{status_code: 200}} ->
        {:ok, "Successfully unsubscribed"}

      {:ok, %HTTPoison.Response{status_code: status_code}} ->
        {:error, "HTTP #{status_code}"}

      {:error, _} ->
        {:error, "Failed to submit form"}
    end
  end

  defp extract_email_from_text(text) do
    # Extract email address from text like "John Doe <john@example.com>"
    email_pattern = ~r/[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}/

    case Regex.run(email_pattern, text) do
      [email] -> email
      _ -> "unknown@example.com"
    end
  end
end
