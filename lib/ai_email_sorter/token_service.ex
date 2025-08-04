defmodule AiEmailSorter.TokenService do
  @moduledoc """
  Service for handling OAuth token refresh and validation.
  """

  alias AiEmailSorter.Accounts

  def refresh_access_token(user) do
    client_id = Application.get_env(:ai_email_sorter, :google_oauth_client_id)
    client_secret = Application.get_env(:ai_email_sorter, :google_oauth_client_secret)

    url = "https://oauth2.googleapis.com/token"

    body = URI.encode_query(%{
      client_id: client_id,
      client_secret: client_secret,
      refresh_token: user.refresh_token,
      grant_type: "refresh_token"
    })

    headers = [{"Content-Type", "application/x-www-form-urlencoded"}]

    case HTTPoison.post(url, body, headers) do
      {:ok, %HTTPoison.Response{status_code: 200, body: body}} ->
        case Jason.decode(body) do
          {:ok, tokens} ->
            # Update user with new tokens
            attrs = %{
              access_token: tokens["access_token"],
              token_expires_at: calculate_token_expiry(tokens["expires_in"])
            }

            case Accounts.update_user(user, attrs) do
              {:ok, updated_user} -> {:ok, updated_user}
              {:error, _changeset} -> {:error, "Failed to update user tokens"}
            end

          {:error, _} ->
            {:error, "Failed to parse refresh token response"}
        end

      {:ok, %HTTPoison.Response{status_code: status_code}} ->
        {:error, "Token refresh failed: #{status_code}"}

      {:error, _} ->
        {:error, "Failed to refresh token"}
    end
  end

  def get_valid_access_token(user) do
    cond do
      is_nil(user.access_token) ->
        {:error, "No access token available"}

      is_nil(user.refresh_token) ->
        {:error, "No refresh token available"}

      token_expired?(user) ->
        case refresh_access_token(user) do
          {:ok, updated_user} -> {:ok, updated_user.access_token}
          {:error, error} -> {:error, error}
        end

      true ->
        {:ok, user.access_token}
    end
  end

  def get_valid_access_token_for_account(gmail_account) do
    cond do
      is_nil(gmail_account.access_token) ->
        {:error, "No access token available"}

      is_nil(gmail_account.refresh_token) ->
        {:error, "No refresh token available"}

      token_expired_for_account?(gmail_account) ->
        case refresh_access_token_for_account(gmail_account) do
          {:ok, updated_account} -> {:ok, updated_account.access_token}
          {:error, error} -> {:error, error}
        end

      true ->
        {:ok, gmail_account.access_token}
    end
  end

  defp token_expired?(user) do
    case user.token_expires_at do
      nil -> true
      expires_at -> DateTime.compare(DateTime.utc_now(), expires_at) == :gt
    end
  end

  defp token_expired_for_account?(gmail_account) do
    case gmail_account.token_expires_at do
      nil -> true
      expires_at -> DateTime.compare(DateTime.utc_now(), expires_at) == :gt
    end
  end

  defp refresh_access_token_for_account(gmail_account) do
    client_id = Application.get_env(:ai_email_sorter, :google_oauth_client_id)
    client_secret = Application.get_env(:ai_email_sorter, :google_oauth_client_secret)

    url = "https://oauth2.googleapis.com/token"

    body = URI.encode_query(%{
      client_id: client_id,
      client_secret: client_secret,
      refresh_token: gmail_account.refresh_token,
      grant_type: "refresh_token"
    })

    headers = [{"Content-Type", "application/x-www-form-urlencoded"}]

    case HTTPoison.post(url, body, headers) do
      {:ok, %HTTPoison.Response{status_code: 200, body: body}} ->
        case Jason.decode(body) do
          {:ok, tokens} ->
            # Update Gmail account with new tokens
            attrs = %{
              access_token: tokens["access_token"],
              token_expires_at: calculate_token_expiry(tokens["expires_in"])
            }

            case Accounts.update_gmail_account(gmail_account, attrs) do
              {:ok, updated_account} -> {:ok, updated_account}
              {:error, _changeset} -> {:error, "Failed to update Gmail account tokens"}
            end

          {:error, _} ->
            {:error, "Failed to parse refresh token response"}
        end

      {:ok, %HTTPoison.Response{status_code: status_code}} ->
        {:error, "Token refresh failed: #{status_code}"}

      {:error, _} ->
        {:error, "Failed to refresh token"}
    end
  end

  defp calculate_token_expiry(expires_in) when is_integer(expires_in) do
    DateTime.utc_now()
    |> DateTime.add(expires_in, :second)
  end

  defp calculate_token_expiry(_), do: nil
end
