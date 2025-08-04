defmodule AiEmailSorter.Accounts do
  @moduledoc """
  The Accounts context.
  """

  import Ecto.Query, warn: false
  alias AiEmailSorter.Repo
  alias AiEmailSorter.Accounts.{User, GmailAccount}

  def list_users do
    Repo.all(User)
  end

  def get_user!(id), do: Repo.get!(User, id)

  def get_user_by_email(email) do
    Repo.get_by(User, email: email)
  end

  def get_user_by_google_id(google_id) do
    Repo.get_by(User, google_id: google_id)
  end

  def create_user(attrs \\ %{}) do
    %User{}
    |> User.changeset(attrs)
    |> Repo.insert()
  end

  def update_user(%User{} = user, attrs) do
    user
    |> User.changeset(attrs)
    |> Repo.update()
  end

  def delete_user(%User{} = user) do
    Repo.delete(user)
  end

  def change_user(%User{} = user, attrs \\ %{}) do
    User.changeset(user, attrs)
  end

  # Gmail Account functions
  def list_gmail_accounts_for_user(user_id) do
    GmailAccount.for_user(user_id)
    |> Repo.all()
  end

  def get_gmail_account!(id), do: Repo.get!(GmailAccount, id)

  def get_gmail_account_by_email(email, user_id) do
    Repo.get_by(GmailAccount, email: email, user_id: user_id)
  end

  def create_gmail_account(attrs \\ %{}) do
    %GmailAccount{}
    |> GmailAccount.changeset(attrs)
    |> Repo.insert()
  end

  def update_gmail_account(%GmailAccount{} = account, attrs) do
    account
    |> GmailAccount.changeset(attrs)
    |> Repo.update()
  end

  def delete_gmail_account(%GmailAccount{} = account) do
    Repo.delete(account)
  end

  def change_gmail_account(%GmailAccount{} = account, attrs \\ %{}) do
    GmailAccount.changeset(account, attrs)
  end

  def get_primary_gmail_account(user_id) do
    Repo.get_by(GmailAccount, user_id: user_id, is_primary: true)
  end

  def set_primary_gmail_account(account_id, user_id) do
    # First, unset all primary accounts for this user
    Repo.update_all(
      from(a in GmailAccount, where: a.user_id == ^user_id),
      set: [is_primary: false]
    )

    # Then set the specified account as primary
    get_gmail_account!(account_id)
    |> update_gmail_account(%{is_primary: true})
  end
end
