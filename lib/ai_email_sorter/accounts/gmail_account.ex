defmodule AiEmailSorter.Accounts.GmailAccount do
  use Ecto.Schema
  import Ecto.Changeset
  import Ecto.Query

  schema "gmail_accounts" do
    field :email, :string
    field :google_id, :string
    field :access_token, :string
    field :refresh_token, :string
    field :token_expires_at, :utc_datetime
    field :watch_setup_at, :utc_datetime
    field :watch_topic, :string
    field :is_primary, :boolean, default: false

    belongs_to :user, AiEmailSorter.Accounts.User

    timestamps()
  end

  def changeset(gmail_account, attrs) do
    gmail_account
    |> cast(attrs, [:email, :google_id, :access_token, :refresh_token, :token_expires_at, :watch_setup_at, :watch_topic, :is_primary, :user_id])
    |> validate_required([:email, :google_id, :access_token, :refresh_token, :user_id])
    |> unique_constraint([:email, :user_id])
    |> unique_constraint([:google_id, :user_id])
  end

  def for_user(user_id) do
    from(g in __MODULE__,
      where: g.user_id == ^user_id,
      order_by: [desc: g.is_primary, asc: g.email])
  end

  def primary_for_user(user_id) do
    from(g in __MODULE__,
      where: g.user_id == ^user_id and g.is_primary == true)
  end
end
