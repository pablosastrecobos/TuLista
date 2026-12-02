defmodule Tulista.Repo do
  use Ecto.Repo,
    otp_app: :tulista,
    adapter: Ecto.Adapters.Postgres
end
