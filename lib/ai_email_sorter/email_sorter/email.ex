defmodule AiEmailSorter.EmailSorter.Email do
  use Ecto.Schema
  import Ecto.Changeset
  import Ecto.Query

  schema "emails" do
    field :gmail_id, :string
    field :subject, :string
    field :from, :string
    field :to, :string
    field :body, :string
    field :ai_summary, :string
    field :processed_at, :utc_datetime
    field :archived_at, :utc_datetime
    field :unsubscribed_at, :utc_datetime

    belongs_to :user, AiEmailSorter.Accounts.User
    belongs_to :category, AiEmailSorter.EmailSorter.Category

    timestamps()
  end

  def changeset(email, attrs) do
    email
    |> cast(attrs, [:gmail_id, :subject, :from, :to, :body, :ai_summary, :category_id, :user_id, :processed_at, :archived_at, :unsubscribed_at])
    |> validate_required([:gmail_id, :user_id])
    |> unique_constraint([:gmail_id, :user_id])
  end

  def for_user(user_id) do
    from(e in __MODULE__,
      where: e.user_id == ^user_id,
      preload: [:category],
      order_by: [desc: e.inserted_at])
  end

  def for_category(category_id) do
    from(e in __MODULE__,
      where: e.category_id == ^category_id,
      order_by: [desc: e.inserted_at])
  end

  def unprocessed_for_user(user_id) do
    from(e in __MODULE__,
      where: e.user_id == ^user_id and is_nil(e.processed_at),
      order_by: [desc: e.inserted_at])
  end
end
