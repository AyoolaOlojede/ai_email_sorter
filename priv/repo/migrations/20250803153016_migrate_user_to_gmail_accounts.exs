defmodule AiEmailSorter.Repo.Migrations.MigrateUserToGmailAccounts do
  use Ecto.Migration

  def up do
    # Create GmailAccount records for existing users who have Gmail data
    execute """
    INSERT INTO gmail_accounts (email, google_id, access_token, refresh_token, token_expires_at, watch_setup_at, watch_topic, is_primary, user_id, inserted_at, updated_at)
    SELECT
      email,
      google_id,
      access_token,
      refresh_token,
      token_expires_at,
      watch_setup_at,
      watch_topic,
      true, -- Set as primary for existing users
      id,
      inserted_at,
      updated_at
    FROM users
    WHERE google_id IS NOT NULL
    AND access_token IS NOT NULL
    """
  end

  def down do
    # Remove all GmailAccount records
    execute "DELETE FROM gmail_accounts"
  end
end
