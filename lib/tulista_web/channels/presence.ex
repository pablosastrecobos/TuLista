defmodule TulistaWeb.Presence do
  use Phoenix.Presence,
    otp_app: :tulista,
    pubsub_server: Tulista.PubSub
end
