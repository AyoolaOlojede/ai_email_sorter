defmodule AiEmailSorter.EmailSorter do
  @moduledoc """
  The EmailSorter context.
  """

  import Ecto.Query, warn: false
  alias AiEmailSorter.Repo
  alias AiEmailSorter.EmailSorter.{Category, Email}
  alias AiEmailSorter.Accounts.User

  # Category functions
  def list_categories_for_user(%User{} = user) do
    Category.for_user(user.id)
    |> Repo.all()
  end

  def get_category!(id), do: Repo.get!(Category, id)

  def create_category(attrs \\ %{}) do
    %Category{}
    |> Category.changeset(attrs)
    |> Repo.insert()
  end

  def update_category(%Category{} = category, attrs) do
    category
    |> Category.changeset(attrs)
    |> Repo.update()
  end

  def delete_category(%Category{} = category) do
    Repo.delete(category)
  end

  def change_category(%Category{} = category, attrs \\ %{}) do
    Category.changeset(category, attrs)
  end

  # Email functions
  def list_emails_for_user(%User{} = user) do
    Email.for_user(user.id)
    |> Repo.all()
  end

  def list_emails_for_category(%User{} = user, category_id) do
    Email.for_user(user.id)
    |> where([e], e.category_id == ^category_id)
    |> order_by([e], desc: e.processed_at)
    |> Repo.all()
  end

  def get_email!(id), do: Repo.get!(Email, id)

  def create_email(attrs \\ %{}) do
    %Email{}
    |> Email.changeset(attrs)
    |> Repo.insert()
  end

  def update_email(%Email{} = email, attrs) do
    email
    |> Email.changeset(attrs)
    |> Repo.update()
  end

  def delete_email(%Email{} = email) do
    Repo.delete(email)
  end

  def change_email(%Email{} = email, attrs \\ %{}) do
    Email.changeset(email, attrs)
  end

  def get_unprocessed_emails_for_user(%User{} = user) do
    Email.unprocessed_for_user(user.id)
    |> Repo.all()
  end

  def get_email_by_gmail_id(gmail_id, user_id) do
    Repo.get_by(Email, gmail_id: gmail_id, user_id: user_id)
  end

  def preload_categories(query) do
    Repo.preload(query, :category)
  end

  # Bulk action functions
  def archive_selected_emails(email_ids, user_id) do
    Repo.update_all(
      from(e in Email, where: e.id in ^email_ids and e.user_id == ^user_id),
      set: [archived_at: DateTime.utc_now()]
    )
  end

  def delete_selected_emails(email_ids, user_id) do
    Repo.delete_all(
      from(e in Email, where: e.id in ^email_ids and e.user_id == ^user_id)
    )
  end

  def unsubscribe_from_selected_emails(email_ids, user_id) do
    Repo.update_all(
      from(e in Email, where: e.id in ^email_ids and e.user_id == ^user_id),
      set: [unsubscribed_at: DateTime.utc_now()]
    )
  end
end
