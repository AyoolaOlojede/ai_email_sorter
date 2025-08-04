defmodule AiEmailSorterWeb.DashboardController do
  use AiEmailSorterWeb, :controller

  alias AiEmailSorter.Accounts
  alias AiEmailSorter.EmailSorter

  def index(conn, _params) do
    user = get_current_user(conn)
    categories = EmailSorter.list_categories_for_user(user)
    emails = EmailSorter.list_emails_for_user(user)

    render(conn, :index,
      user: user,
      categories: categories,
      emails: emails
    )
  end

  def category(conn, %{"id" => category_id}) do
    user = get_current_user(conn)
    category = EmailSorter.get_category!(category_id)
    emails = EmailSorter.list_emails_for_category(category_id)

    render(conn, :category,
      user: user,
      category: category,
      emails: emails
    )
  end

  defp get_current_user(conn) do
    user_id = get_session(conn, :user_id)
    Accounts.get_user!(user_id)
  end
end
