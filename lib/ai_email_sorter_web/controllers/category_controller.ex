defmodule AiEmailSorterWeb.CategoryController do
  use AiEmailSorterWeb, :controller

  alias AiEmailSorter.Accounts
  alias AiEmailSorter.EmailSorter
  alias AiEmailSorter.EmailSorter.Category

  def new(conn, _params) do
    user = get_current_user(conn)
    changeset = EmailSorter.change_category(%Category{})

    render(conn, :new,
      changeset: changeset,
      user: user
    )
  end

  def create(conn, %{"category" => category_params}) do
    user = get_current_user(conn)
    category_params = Map.put(category_params, "user_id", user.id)

    case EmailSorter.create_category(category_params) do
      {:ok, _category} ->
        conn
        |> put_flash(:info, "Category created successfully.")
        |> redirect(to: ~p"/dashboard")

      {:error, %Ecto.Changeset{} = changeset} ->
        render(conn, :new,
          changeset: changeset,
          user: user
        )
    end
  end

  def edit(conn, %{"id" => id}) do
    user = get_current_user(conn)
    category = EmailSorter.get_category!(id)
    changeset = EmailSorter.change_category(category)

    render(conn, :edit,
      category: category,
      changeset: changeset,
      user: user
    )
  end

  def update(conn, %{"id" => id, "category" => category_params}) do
    user = get_current_user(conn)
    category = EmailSorter.get_category!(id)

    case EmailSorter.update_category(category, category_params) do
      {:ok, _category} ->
        conn
        |> put_flash(:info, "Category updated successfully.")
        |> redirect(to: ~p"/dashboard")

      {:error, %Ecto.Changeset{} = changeset} ->
        render(conn, :edit,
          category: category,
          changeset: changeset,
          user: user
        )
    end
  end

  def delete(conn, %{"id" => id}) do
    _user = get_current_user(conn)
    category = EmailSorter.get_category!(id)
    {:ok, _category} = EmailSorter.delete_category(category)

    conn
    |> put_flash(:info, "Category deleted successfully.")
    |> redirect(to: ~p"/dashboard")
  end

  defp get_current_user(conn) do
    user_id = get_session(conn, :user_id)
    Accounts.get_user!(user_id)
  end
end
