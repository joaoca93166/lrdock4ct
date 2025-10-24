defmodule Lrdock4ct.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      Lrdock4ctWeb.Telemetry,
      Lrdock4ct.Repo,
      {DNSCluster, query: Application.get_env(:lrdock4ct, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: Lrdock4ct.PubSub},
      # Start the Finch HTTP client for sending emails
      {Finch, name: Lrdock4ct.Finch},
      # Start a worker by calling: Lrdock4ct.Worker.start_link(arg)
      # {Lrdock4ct.Worker, arg},
      # Start to serve requests, typically the last entry
      Lrdock4ctWeb.Endpoint
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: Lrdock4ct.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    Lrdock4ctWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
