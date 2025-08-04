defmodule AiEmailSorter.Repo do
  use Ecto.Repo,
    otp_app: :ai_email_sorter,
    adapter: Ecto.Adapters.Postgres
end
