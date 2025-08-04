defmodule AiEmailSorter.Repo.Migrations.CreateGmailAccounts do
  use Ecto.Migration

  def change do
    create table(:gmail_accounts) do
      add :email, :string, null: false
      add :google_id, :string, null: false
      add :access_token, :text, null: false
      add :refresh_token, :text, null: false
      add :token_expires_at, :utc_datetime
      add :watch_setup_at, :utc_datetime
      add :watch_topic, :string
      add :is_primary, :boolean, default: false, null: false
      add :user_id, references(:users, on_delete: :delete_all), null: false

      timestamps()
    end

    create unique_index(:gmail_accounts, [:email, :user_id])
    create unique_index(:gmail_accounts, [:google_id, :user_id])
    create index(:gmail_accounts, [:user_id])
    create index(:gmail_accounts, [:is_primary])
  end
end
