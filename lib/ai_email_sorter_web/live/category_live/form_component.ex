defmodule AiEmailSorterWeb.CategoryLive.FormComponent do
  use AiEmailSorterWeb, :live_component

  alias AiEmailSorter.EmailSorter
   alias AiEmailSorter.{Accounts, EmailSorter}
   on_mount AiEmailSorterWeb.Live.UserLiveAuth


def mount(_params, %{"user_id" => user_id} = _session, socket) do
  socket = assign(socket, current_user: Accounts.get_user!(user_id))

  socket =
    if socket.assigns.current_user.confirmed_at do
      socket
    else
      redirect(socket, to: "/login")
    end

  {:ok, socket}
end

  @impl true
  def render(assigns) do
    ~H"""
    <div>
      <.header>
        {@title}

      </.header>

      <.simple_form
        for={@form}
        id="category-form"
        phx-target={@myself}
        phx-change="validate"
        phx-submit="save"
      >
        <.input field={@form[:name]} type="text" label="Name" />
        <.input field={@form[:description]} type="textarea" label="Description" />
        <.input field={@form[:user_id]} type="hidden" value={@user_id} />
        <:actions>
          <.button phx-disable-with="Saving...">Save Category</.button>
        </:actions>
      </.simple_form>
    </div>
    """
  end

  @impl true
  def update(%{category: category} = assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:form, fn ->
       to_form(EmailSorter.change_category(category))
     end)}
  end

  @impl true
  def handle_event("validate", %{"category" => category_params}, socket) do
    changeset = EmailSorter.change_category(socket.assigns.category, category_params)
    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  def handle_event("save", %{"category" => category_params}, socket) do
    save_category(socket,category_params)
  end
"""

  defp save_category(socket, :edit, category_params) do
     user = socket.assigns.user
    category_params = Map.put(category_params, "user_id", user.id)
    IO.inspect(category_params)
    case EmailSorter.update_category(socket.assigns.category, category_params) do
      {:ok, category} ->
        notify_parent({:saved, category})

        {:noreply,
         socket
         |> put_flash(:info, "Category updated successfully")
         |> push_patch(to: socket.assigns.patch)}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end
"""
  defp save_category(socket,category_params) do
    #IO.inspect(socket.assigns)
    #user = socket.assigns.user
   # category_params = Map.put(category_params, "user_id", user.id)

    case EmailSorter.create_category(category_params) do
      {:ok, category} ->
        notify_parent({:saved, category})

        {:noreply,
         socket
         |> put_flash(:info, "Category created successfully")
         |> push_patch(to: socket.assigns.patch)}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp notify_parent(msg), do: send(self(), {__MODULE__, msg})
end
