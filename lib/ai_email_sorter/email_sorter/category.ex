defmodule AiEmailSorter.EmailSorter.Category do
  use Ecto.Schema
  import Ecto.Changeset
  import Ecto.Query

  schema "categories" do
    field :name, :string
    field :description, :string

    belongs_to :user, AiEmailSorter.Accounts.User
    has_many :emails, AiEmailSorter.EmailSorter.Email

    timestamps()
  end

  def changeset(category, attrs) do
    category
    |> cast(attrs, [:name, :description, :user_id])
    |> validate_required([:name, :user_id])
    |> unique_constraint([:name, :user_id])
  end

  def for_user(user_id) do
    from(c in __MODULE__, where: c.user_id == ^user_id, order_by: c.name)
  end
end
