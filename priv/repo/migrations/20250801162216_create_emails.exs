defmodule AiEmailSorter.Repo.Migrations.CreateEmails do
  use Ecto.Migration

  def change do
    create table(:emails) do
      add :gmail_id, :string, null: false
      add :subject, :string
      add :from, :string
      add :to, :string
      add :body, :text
      add :ai_summary, :text
      add :category_id, references(:categories, on_delete: :nilify_all)
      add :user_id, references(:users, on_delete: :delete_all), null: false
      add :processed_at, :utc_datetime
      add :archived_at, :utc_datetime

      timestamps()
    end

    create index(:emails, [:user_id])
    create index(:emails, [:category_id])
    create unique_index(:emails, [:gmail_id, :user_id])
  end
end
