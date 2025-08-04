defmodule AiEmailSorter.Accounts.User do
  use Ecto.Schema
  import Ecto.Changeset
  import Ecto.Query

  schema "users" do
    field :email, :string
    field :name, :string
    field :google_id, :string
    field :access_token, :string
    field :refresh_token, :string
    field :token_expires_at, :utc_datetime
    field :watch_setup_at, :utc_datetime
    field :watch_topic, :string

    has_many :categories, AiEmailSorter.EmailSorter.Category
    has_many :emails, AiEmailSorter.EmailSorter.Email
    has_many :gmail_accounts, AiEmailSorter.Accounts.GmailAccount

    timestamps()
  end

  def changeset(user, attrs) do
    user
    |> cast(attrs, [:email, :name, :google_id, :access_token, :refresh_token, :token_expires_at, :watch_setup_at, :watch_topic])
    |> validate_required([:email, :google_id])
    |> unique_constraint(:email)
    |> unique_constraint(:google_id)
  end

  def by_google_id(google_id) do
    from(u in __MODULE__, where: u.google_id == ^google_id)
  end
end
