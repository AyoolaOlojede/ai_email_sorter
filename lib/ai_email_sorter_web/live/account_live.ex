defmodule AiEmailSorterWeb.AccountLive do
  use AiEmailSorterWeb, :live_view

  alias AiEmailSorter.Accounts
  alias AiEmailSorter.Accounts.{User, GmailAccount}

  def mount(_params, session, socket) do
    user_id = session["user_id"]
    user = Accounts.get_user!(user_id)
    gmail_accounts = Accounts.list_gmail_accounts_for_user(user.id)

    {:ok,
     socket
     |> assign(:user, user)
     |> assign(:gmail_accounts, gmail_accounts)
     |> assign(:gmail_account, %GmailAccount{})
     |> assign(:page_title, "Manage Gmail Accounts")}
  end

  def handle_params(%{"id" => id}, _url, socket) do
    gmail_account = Accounts.get_gmail_account!(id)
    {:noreply, assign(socket, :gmail_account, gmail_account)}
  end

  def handle_params(_params, _url, socket) do
    {:noreply, socket}
  end

  def handle_event("add-gmail-account", _params, socket) do
    # Redirect to Google OAuth with account addition flag
    oauth_url = build_oauth_url(socket.assigns.user, "add_account")

    {:noreply, redirect(socket, external: oauth_url)}
  end

  def handle_event("set-primary", %{"id" => account_id}, socket) do
    case Accounts.set_primary_gmail_account(account_id, socket.assigns.user.id) do
      {:ok, _account} ->
        gmail_accounts = Accounts.list_gmail_accounts_for_user(socket.assigns.user.id)

        {:noreply,
         socket
         |> assign(:gmail_accounts, gmail_accounts)
         |> put_flash(:info, "Primary account updated successfully")}

      {:error, _changeset} ->
        {:noreply, put_flash(socket, :error, "Failed to update primary account")}
    end
  end

  def handle_event("delete-account", %{"id" => account_id}, socket) do
    account = Accounts.get_gmail_account!(account_id)

    case Accounts.delete_gmail_account(account) do
      {:ok, _} ->
        gmail_accounts = Accounts.list_gmail_accounts_for_user(socket.assigns.user.id)

        {:noreply,
         socket
         |> assign(:gmail_accounts, gmail_accounts)
         |> put_flash(:info, "Gmail account removed successfully")}

      {:error, _} ->
        {:noreply, put_flash(socket, :error, "Failed to remove Gmail account")}
    end
  end

  def handle_event("switch-account", %{"id" => account_id}, socket) do
    account = Accounts.get_gmail_account!(account_id)

    {:noreply,
     socket
     |> put_flash(:info, "Switched to #{account.email}")
     |> push_navigate(to: ~p"/dashboard?account_id=#{account.id}")}
  end

  defp build_oauth_url(user, action) do
    client_id = System.get_env("GOOGLE_OAUTH_CLIENT_ID")
    redirect_uri = "#{AiEmailSorterWeb.Endpoint.url()}/auth/google/callback"
    scope = "https://www.googleapis.com/auth/gmail.modify https://www.googleapis.com/auth/userinfo.email https://www.googleapis.com/auth/userinfo.profile https://www.googleapis.com/auth/pubsub"

    params = URI.encode_query(%{
      client_id: client_id,
      redirect_uri: redirect_uri,
      scope: scope,
      response_type: "code",
      access_type: "offline",
      prompt: "consent",
      state: "#{user.id}:#{action}"
    })

    "https://accounts.google.com/o/oauth2/v2/auth?#{params}"
  end
end
