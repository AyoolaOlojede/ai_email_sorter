defmodule AiEmailSorter.GmailWatchManager do
  @moduledoc """
  Manages Gmail watch setup for users to enable push notifications.
  """

  alias AiEmailSorter.{Accounts, GmailWatchService}

  def setup_watch_for_user(user) do
    # Check if Google Cloud Project ID is configured
    project_id = Application.get_env(:ai_email_sorter, :google_cloud_project_id) ||
                 System.get_env("GOOGLE_CLOUD_PROJECT_ID")

    if is_nil(project_id) do
      {:error, "GOOGLE_CLOUD_PROJECT_ID not configured"}
    else
      topic_name = "gmail-notifications"

      case GmailWatchService.setup_watch(user, topic_name) do
        {:ok, response} ->
          # Update user with watch info
          Accounts.update_user(user, %{
            watch_setup_at: DateTime.utc_now(),
            watch_topic: topic_name
          })
          {:ok, "Watch setup successfully for user #{user.id}"}

        {:error, error} ->
          {:error, "Failed to setup watch: #{error}"}
      end
    end
  end

  def stop_watch_for_user(user) do
    case GmailWatchService.stop_watch(user) do
      {:ok, _} ->
        # Update user to remove watch info
        Accounts.update_user(user, %{
          watch_setup_at: nil,
          watch_topic: nil
        })
        {:ok, "Watch stopped successfully for user #{user.id}"}

      {:error, error} ->
        {:error, "Failed to stop watch: #{error}"}
    end
  end

  def refresh_watch_for_user(user) do
    # Gmail watches expire after 7 days, so we need to refresh them
    case should_refresh_watch?(user) do
      true ->
        setup_watch_for_user(user)
      false ->
        {:ok, "Watch is still valid"}
    end
  end

  defp should_refresh_watch?(user) do
    case user.watch_setup_at do
      nil -> true
      setup_at ->
        # Refresh if watch is older than 6 days (to be safe)
        DateTime.diff(DateTime.utc_now(), setup_at, :day) >= 6
    end
  end
end
