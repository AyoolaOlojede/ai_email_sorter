defmodule AiEmailSorterWeb.Live.UserLiveAuth do
import Phoenix.Component
  import Phoenix.LiveView
  alias AiEmailSorter.Accounts

  def on_mount(:default, _params,session, socket) do
    user_id = session["user_id"]
      assign_new(socket, :user, fn ->
        Accounts.get_user!(user_id)
      end)
  end

end
