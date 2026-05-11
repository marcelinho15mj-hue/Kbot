defmodule Kbot.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      # Starts a worker by calling: Kbot.Worker.start_link(arg)
      # {Kbot.Worker, arg}
      Kbot
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: Kbot.Supervisor]
    Supervisor.start_link(children, opts)
  end
end
