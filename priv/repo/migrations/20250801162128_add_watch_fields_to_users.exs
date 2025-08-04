defmodule AiEmailSorter.Repo.Migrations.AddWatchFieldsToUsers do
  use Ecto.Migration

  def change do
    # Check if columns already exist before adding them
    execute """
    DO $$
    BEGIN
      IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'users' AND column_name = 'watch_setup_at') THEN
        ALTER TABLE users ADD COLUMN watch_setup_at timestamp;
      END IF;

      IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'users' AND column_name = 'watch_topic') THEN
        ALTER TABLE users ADD COLUMN watch_topic varchar;
      END IF;
    END $$;
    """
  end
end
