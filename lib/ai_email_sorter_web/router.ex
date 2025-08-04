defmodule AiEmailSorterWeb.Router do
  use AiEmailSorterWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {AiEmailSorterWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  pipeline :require_auth do
    plug :ensure_authenticated
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/", AiEmailSorterWeb do
    pipe_through :browser

    get "/", AuthController, :index
    get "/auth/google", AuthController, :google_oauth
    get "/auth/google/callback", AuthController, :google_callback
    get "/auth/logout", AuthController, :logout
  end


  scope "/dashboard", AiEmailSorterWeb do
    pipe_through [:browser, :require_auth]

    live "/", DashboardLive, :index
    live "/category/new", DashboardLive, :new
  end

  scope "/accounts", AiEmailSorterWeb do
    pipe_through [:browser, :require_auth]

    live "/", AccountLive, :index
  end

  scope "/categories", AiEmailSorterWeb do
    pipe_through [:browser, :require_auth]

    live "/", CategoryLive.Index, :index
    live "/new", CategoryLive.Index, :new
    live "/:id", CategoryLive.Show, :show
    live "/:id/edit", CategoryLive.Show, :edit
  end
  scope "/emails", AiEmailSorterWeb do
    pipe_through [:browser, :require_auth]

    post "/process", EmailController, :process
    post "/:id/archive", EmailController, :archive
    post "/bulk-archive", EmailController, :bulk_archive
  end

  # Webhook for Pub/Sub push notifications (no authentication required)
  scope "/webhook", AiEmailSorterWeb do
    pipe_through :api

    post "/pubsub", WebhookController, :pubsub_push
    get "/test", WebhookController, :test
    get "/force", WebhookController, :force_recompile
    get "/setup-watch", WebhookController, :setup_watch
    get "/test-email-processing", WebhookController, :test_email_processing
    post "/test", TestController, :webhook_test
    post "/new", PubSubController, :push
    post "/gmail", GmailWebhookController, :receive
  end

  # Other scopes may use custom stacks.
  # scope "/api", AiEmailSorterWeb do
  #   pipe_through :api
  # end

  # Enable LiveDashboard and Swoosh mailbox preview in development
  if Application.compile_env(:ai_email_sorter, :dev_routes) do
    # If you want to use the LiveDashboard in production, you should put
    # it behind authentication and allow only admins to access it.
    # If your application does not have an admins-only section yet,
    # you can use Plug.BasicAuth to set up some basic authentication
    # as long as you are also using SSL (which you should anyway).
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: AiEmailSorterWeb.Telemetry
      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end
  end

  defp ensure_authenticated(conn, _opts) do
    if get_session(conn, :user_id) do
      conn
    else
      conn
      |> put_flash(:error, "You must be logged in to access this page.")
      |> redirect(to: "/")
      |> halt()
    end
  end
end
