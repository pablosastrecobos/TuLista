defmodule TulistaWeb.Plugs.CargarUsuario do
  @moduledoc """
  Identifica al usuario mediante cookie de sesión firmada o crea uno automático en su primera visita.
  """
  import Plug.Conn
  alias Tulista.Cuentas

  def init(opts), do: opts

  def call(conn, _opts) do
    usuario_id = get_session(conn, :usuario_id)

    case Cuentas.obtener_usuario(usuario_id) do
      nil ->
        {:ok, nuevo_usuario} = Cuentas.crear_usuario_invitado()

        conn
        |> put_session(:usuario_id, nuevo_usuario.id)
        |> assign(:usuario_actual, nuevo_usuario)

      usuario ->
        assign(conn, :usuario_actual, usuario)
    end
  end
end
