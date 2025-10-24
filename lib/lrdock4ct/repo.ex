defmodule Lrdock4ct.Repo do
  use Ecto.Repo,
    otp_app: :lrdock4ct,
    adapter: Ecto.Adapters.Postgres
end
