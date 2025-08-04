ExUnit.start()

# Configure test environment
Application.put_env(:ai_email_sorter, :test_mode, true)

# Set up test database
{:ok, _} = Application.ensure_all_started(:ai_email_sorter)

# Configure test-specific settings
Application.put_env(:ai_email_sorter, :database_url, "postgresql://postgres:postgres@localhost/ai_email_sorter_test")

# Set up test data cleanup
ExUnit.configure(
  exclude: :pending,
  trace: false,
  seed: 0
)
