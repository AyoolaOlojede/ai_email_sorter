defmodule AiEmailSorterWeb.EmailController do
  use AiEmailSorterWeb, :controller

  alias AiEmailSorter.{Accounts, EmailSorter, EmailProcessor, GmailService}

  def process(conn, _params) do
    user = get_current_user(conn)

    case EmailProcessor.process_user_emails(user.id) do
      {:ok, results} ->
        conn
        |> put_flash(:info, "Processed #{results.successful} emails successfully. #{results.failed} failed.")
        |> redirect(to: ~p"/dashboard")

      {:error, error} ->
        conn
        |> put_flash(:error, "Failed to process emails: #{error}")
        |> redirect(to: ~p"/dashboard")
    end
  end

  def archive(conn, %{"id" => email_id}) do
    user = get_current_user(conn)
    email = EmailSorter.get_email!(email_id)

    case GmailService.archive_email(user, email.gmail_id) do
      {:ok, _} ->
        EmailSorter.update_email(email, %{archived_at: DateTime.utc_now()})

        conn
        |> put_flash(:info, "Email archived successfully")
        |> redirect(to: ~p"/dashboard")

      {:error, error} ->
        conn
        |> put_flash(:error, "Failed to archive email: #{error}")
        |> redirect(to: ~p"/dashboard")
    end
  end

  def bulk_archive(conn, %{"email_ids" => email_ids}) do
    user = get_current_user(conn)

    results = Enum.map(email_ids, fn email_id ->
      email = EmailSorter.get_email!(email_id)

      case GmailService.archive_email(user, email.gmail_id) do
        {:ok, _} ->
          EmailSorter.update_email(email, %{archived_at: DateTime.utc_now()})
          {:ok, email_id}

        {:error, error} ->
          {:error, {email_id, error}}
      end
    end)

    successful = Enum.count(results, fn {status, _} -> status == :ok end)
    failed = Enum.count(results, fn {status, _} -> status == :error end)

    conn
    |> put_flash(:info, "Archived #{successful} emails successfully. #{failed} failed.")
    |> redirect(to: ~p"/dashboard")
  end

  defp get_current_user(conn) do
    user_id = get_session(conn, :user_id)
    Accounts.get_user!(user_id)
  end
end
