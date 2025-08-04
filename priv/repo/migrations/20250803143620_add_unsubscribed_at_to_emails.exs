defmodule AiEmailSorter.Repo.Migrations.AddUnsubscribedAtToEmails do
  use Ecto.Migration

  def change do
    alter table(:emails) do
      add :unsubscribed_at, :utc_datetime
    end
  end
end
