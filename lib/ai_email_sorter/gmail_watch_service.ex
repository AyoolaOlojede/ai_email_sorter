defmodule AiEmailSorter.GmailWatchService do
  @moduledoc """
  Service for setting up Gmail push notifications using Google Cloud Pub/Sub.
  """

  alias AiEmailSorter.TokenService

  @gmail_api_base_url "https://gmail.googleapis.com/gmail/v1/users/me"

  def setup_watch(user, topic_name) do
    case TokenService.get_valid_access_token(user) do
      {:ok, access_token} ->
        # Skip topic creation for now - let Gmail handle it
        setup_watch_with_token(access_token, user.email, topic_name)
      {:error, error} ->
        {:error, "Token error: #{error}"}
    end
  end

  def setup_watch_with_token(access_token, user_email, topic_name) do
    url = "https://gmail.googleapis.com/gmail/v1/users/me/watch"

    headers = [
      {"Authorization", "Bearer #{access_token}"},
      {"Content-Type", "application/json"}
    ]

    body = Jason.encode!(%{
      topicName: "projects/#{get_project_id()}/topics/#{topic_name}",
      labelIds: ["INBOX"],
      labelFilterAction: "include"
    })

    IO.inspect("Request body: #{body}")

    # Debug: log the request
    IO.inspect("Setting up Gmail watch with URL: #{url}")
    IO.inspect("Project ID: #{get_project_id()}")
    IO.inspect("Topic name: #{topic_name}")

    case HTTPoison.post(url, body, headers) do
      {:ok, %HTTPoison.Response{status_code: 200, body: body}} ->
        case Jason.decode(body) do
          {:ok, response} ->
            {:ok, response}
          {:error, _} ->
            {:error, "Failed to parse watch response"}
        end

      {:ok, %HTTPoison.Response{status_code: status_code, body: body}} ->
        IO.inspect("Gmail watch setup failed with status #{status_code}: #{body}")
        {:error, "Gmail watch setup failed: #{status_code}"}

      {:error, error} ->
        IO.inspect("HTTP error: #{inspect(error)}")
        {:error, "Failed to setup Gmail watch"}
    end
  end

  defp ensure_topic_exists(topic_name, access_token) do
    project_id = get_project_id()
    topic_path = "projects/#{project_id}/topics/#{topic_name}"

    url = "https://pubsub.googleapis.com/v1/#{topic_path}"

    headers = [
      {"Authorization", "Bearer #{access_token}"},
      {"Content-Type", "application/json"}
    ]

    # Try to create the topic
    case HTTPoison.put(url, "{}", headers) do
      {:ok, %HTTPoison.Response{status_code: 200}} ->
        {:ok, "Topic created successfully"}

      {:ok, %HTTPoison.Response{status_code: 409}} ->
        # Topic already exists, which is fine
        {:ok, "Topic already exists"}

      {:ok, %HTTPoison.Response{status_code: status_code, body: body}} ->
        IO.inspect("Failed to create topic with status #{status_code}: #{body}")
        {:error, "Failed to create topic: #{status_code}"}

      {:error, error} ->
        IO.inspect("HTTP error creating topic: #{inspect(error)}")
        {:error, "Failed to create topic"}
    end
  end

  def stop_watch(user) do
    case TokenService.get_valid_access_token(user) do
      {:ok, access_token} ->
        stop_watch_with_token(access_token)
      {:error, error} ->
        {:error, "Token error: #{error}"}
    end
  end

  def stop_watch_with_token(access_token) do
    url = "#{@gmail_api_base_url}/stop"

    headers = [
      {"Authorization", "Bearer #{access_token}"},
      {"Content-Type", "application/json"}
    ]

    case HTTPoison.post(url, "", headers) do
      {:ok, %HTTPoison.Response{status_code: 200}} ->
        {:ok, "Watch stopped successfully"}

      {:ok, %HTTPoison.Response{status_code: status_code}} ->
        {:error, "Failed to stop watch: #{status_code}"}

      {:error, _} ->
        {:error, "Failed to stop Gmail watch"}
    end
  end

  defp get_project_id do
    Application.get_env(:ai_email_sorter, :google_cloud_project_id) ||
      System.get_env("GOOGLE_CLOUD_PROJECT_ID") ||
      raise "GOOGLE_CLOUD_PROJECT_ID not configured"
  end
end
