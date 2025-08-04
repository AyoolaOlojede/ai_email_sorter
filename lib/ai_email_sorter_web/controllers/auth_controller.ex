defmodule AiEmailSorterWeb.AuthController do
  use AiEmailSorterWeb, :controller

  alias AiEmailSorter.Accounts

  def index(conn, _params) do
    render(conn, :index, user: nil)
  end

  def google_oauth(conn, _params) do
    client_id = Application.get_env(:ai_email_sorter, :google_oauth_client_id)
    client_secret = Application.get_env(:ai_email_sorter, :google_oauth_client_secret)

    if is_nil(client_id) or is_nil(client_secret) do
      conn
      |> put_flash(:error, "Google OAuth not configured. Please set GOOGLE_OAUTH_CLIENT_ID and GOOGLE_OAUTH_CLIENT_SECRET environment variables.")
      |> redirect(to: ~p"/")
    else
      redirect_uri = url(~p"/auth/google/callback")
      scope = "https://www.googleapis.com/auth/gmail.modify https://www.googleapis.com/auth/userinfo.email https://www.googleapis.com/auth/userinfo.profile https://www.googleapis.com/auth/pubsub"

      oauth_url = "https://accounts.google.com/o/oauth2/v2/auth?" <>
        URI.encode_query(%{
          client_id: client_id,
          redirect_uri: redirect_uri,
          response_type: "code",
          scope: scope,
          access_type: "offline",
          prompt: "consent"
        })

      redirect(conn, external: oauth_url)
    end
  end

  def google_callback(conn, %{"code" => code} = params) do
    client_id = Application.get_env(:ai_email_sorter, :google_oauth_client_id)
    client_secret = Application.get_env(:ai_email_sorter, :google_oauth_client_secret)
    redirect_uri = url(~p"/auth/google/callback")

    # Get state parameter, default to nil for regular login
    state = Map.get(params, "state")

    IO.inspect("OAuth callback - State: #{state}")

    # Exchange code for tokens
    case exchange_code_for_tokens(code, client_id, client_secret, redirect_uri) do
      {:ok, tokens} ->
        IO.inspect("Token exchange successful")
        IO.inspect("Access token present: #{Map.has_key?(tokens, "access_token")}")

        # Get user info
        case get_user_info(tokens["access_token"]) do
          {:ok, user_info} ->
            IO.inspect("User info retrieved successfully")
            IO.inspect("User email: #{user_info["email"]}")

            # Create or update user
            case create_or_update_user(user_info, tokens, state) do
              {:ok, result} ->
                case parse_state(state) do
                  {:add_account, user_id} ->
                    # Adding a new Gmail account - no need to set up watch for individual accounts
                    IO.inspect("Gmail account added successfully")
                    conn
                    |> put_session(:user_id, user_id)
                    |> put_flash(:info, "Gmail account added successfully!")
                    |> redirect(to: ~p"/accounts")

                  {:login, _} ->
                    # Regular login flow - set up Gmail watch
                    IO.inspect("User created/updated successfully")
                    case AiEmailSorter.GmailWatchManager.setup_watch_for_user(result) do
                      {:ok, _} ->
                        conn
                        |> put_session(:user_id, result.id)
                        |> put_flash(:info, "Successfully signed in!")
                        |> redirect(to: ~p"/dashboard")

                      {:error, error} ->
                        # Log the error but don't fail the sign-in
                        IO.inspect("Gmail watch setup failed: #{error}")
                        conn
                        |> put_session(:user_id, result.id)
                        |> put_flash(:info, "Successfully signed in! (Gmail notifications not configured)")
                        |> redirect(to: ~p"/dashboard")
                    end
                end

              {:error, changeset} ->
                IO.inspect("Failed to create user account: #{inspect(changeset)}")
                conn
                |> put_flash(:error, "Failed to create user account")
                |> redirect(to: ~p"/")
            end

          {:error, error} ->
            IO.inspect("Failed to get user info: #{error}")
            conn
            |> put_flash(:error, "Failed to get user information")
            |> redirect(to: ~p"/")
        end

      {:error, error} ->
        IO.inspect("Token exchange failed: #{error}")
        conn
        |> put_flash(:error, "Failed to authenticate with Google")
        |> redirect(to: ~p"/")
    end
  end

  def google_callback(conn, _params) do
    conn
    |> put_flash(:error, "Authentication failed")
    |> redirect(to: ~p"/")
  end

  def logout(conn, _params) do
    conn
    |> clear_session()
    |> put_flash(:info, "Successfully logged out!")
    |> redirect(to: ~p"/")
  end

  defp exchange_code_for_tokens(code, client_id, client_secret, redirect_uri) do
    url = "https://oauth2.googleapis.com/token"

    body = URI.encode_query(%{
      code: code,
      client_id: client_id,
      client_secret: client_secret,
      redirect_uri: redirect_uri,
      grant_type: "authorization_code"
    })

    headers = [{"Content-Type", "application/x-www-form-urlencoded"}]

    case HTTPoison.post(url, body, headers) do
      {:ok, %HTTPoison.Response{status_code: 200, body: body}} ->
        case Jason.decode(body) do
          {:ok, tokens} -> {:ok, tokens}
          {:error, _} -> {:error, "Failed to parse token response"}
        end

      {:ok, %HTTPoison.Response{status_code: status_code}} ->
        {:error, "Token exchange failed: #{status_code}"}

      {:error, _} ->
        {:error, "Failed to exchange code for tokens"}
    end
  end

  defp get_user_info(access_token) do
    url = "https://www.googleapis.com/oauth2/v2/userinfo"
    headers = [{"Authorization", "Bearer #{access_token}"}]

    IO.inspect("Getting user info from: #{url}")
    IO.inspect("Access token length: #{String.length(access_token)}")

    case HTTPoison.get(url, headers) do
      {:ok, %HTTPoison.Response{status_code: 200, body: body}} ->
        IO.inspect("User info response received")
        case Jason.decode(body) do
          {:ok, user_info} ->
            IO.inspect("User info parsed successfully")
            {:ok, user_info}
          {:error, error} ->
            IO.inspect("Failed to parse user info: #{error}")
            {:error, "Failed to parse user info"}
        end

      {:ok, %HTTPoison.Response{status_code: status_code, body: body}} ->
        IO.inspect("User info request failed with status: #{status_code}")
        IO.inspect("Response body: #{body}")
        {:error, "Failed to get user info: #{status_code}"}

      {:error, error} ->
        IO.inspect("HTTP request failed: #{error}")
        {:error, "Failed to get user info"}
    end
  end

  defp create_or_update_user(user_info, tokens, state) do
    case parse_state(state) do
      {:add_account, user_id} ->
        # Adding a new Gmail account to existing user
        gmail_account_attrs = %{
          email: user_info["email"],
          google_id: user_info["id"],
          access_token: tokens["access_token"],
          refresh_token: tokens["refresh_token"],
          token_expires_at: calculate_token_expiry(tokens["expires_in"]),
          user_id: user_id
        }

        case Accounts.get_gmail_account_by_email(user_info["email"], user_id) do
          nil ->
            Accounts.create_gmail_account(gmail_account_attrs)

          account ->
            Accounts.update_gmail_account(account, gmail_account_attrs)
        end

      {:login, _} ->
        # Regular login flow
        attrs = %{
          email: user_info["email"],
          name: user_info["name"],
          google_id: user_info["id"],
          access_token: tokens["access_token"],
          refresh_token: tokens["refresh_token"],
          token_expires_at: calculate_token_expiry(tokens["expires_in"])
        }

        case Accounts.get_user_by_google_id(user_info["id"]) do
          nil ->
            Accounts.create_user(attrs)

          user ->
            Accounts.update_user(user, attrs)
        end
    end
  end

  defp parse_state(state) when is_nil(state) do
    # Default to login when no state is provided (regular OAuth flow)
    {:login, nil}
  end

  defp parse_state(state) do
    case String.split(state, ":") do
      [user_id, "add_account"] ->
        {:add_account, String.to_integer(user_id)}

      [user_id, "login"] ->
        {:login, String.to_integer(user_id)}

      _ ->
        # Default to login for backward compatibility
        {:login, nil}
    end
  end

  defp calculate_token_expiry(expires_in) when is_integer(expires_in) do
    DateTime.utc_now()
    |> DateTime.add(expires_in, :second)
  end

  defp calculate_token_expiry(_), do: nil
end
