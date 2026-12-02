defmodule TulistaWeb.UsuarioAuth do
  @moduledoc """
  Inyecta @usuario_actual en el socket de LiveView leyendo la sesión firmada.
  """
  import Phoenix.Component
  alias Tulista.Cuentas

  def on_mount(:cargar_usuario, _params, session, socket) do
    usuario = Cuentas.obtener_usuario(session["usuario_id"])
    {:cont, assign(socket, :usuario_actual, usuario)}
  end
end
