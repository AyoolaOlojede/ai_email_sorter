defmodule AiEmailSorter.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      AiEmailSorterWeb.Telemetry,
      AiEmailSorter.Repo,
      {DNSCluster, query: Application.get_env(:ai_email_sorter, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: AiEmailSorter.PubSub},
      # Start the Finch HTTP client for sending emails
      {Finch, name: AiEmailSorter.Finch},
      # Start a worker by calling: AiEmailSorter.Worker.start_link(arg)
      # {AiEmailSorter.Worker, arg},
      # Start to serve requests, typically the last entry
      AiEmailSorterWeb.Endpoint
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: AiEmailSorter.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    AiEmailSorterWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
