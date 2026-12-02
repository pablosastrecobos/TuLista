defmodule Tulista.Cuentas do
  @moduledoc """
  Contexto para la gestión de usuarios y sesiones sin contraseña (Zero-Auth).
  """
  alias Tulista.Repo
  alias Tulista.Cuentas.Usuario

  @colores ~w(#EF4444 #F97316 #EAB308 #22C55E #06B6D4 #3B82F6 #8B5CF6 #EC4899)

  @doc "Busca un usuario por su UUID. Devuelve nil si no existe."
  def obtener_usuario(id) when is_binary(id), do: Repo.get(Usuario, id)
  def obtener_usuario(_), do: nil

  @doc "Crea un usuario automático para la primera visita."
  def crear_usuario_invitado do
    attrs = %{
      nombre: "Invitado ##{Enum.random(100..999)}",
      color: Enum.random(@colores)
    }

    %Usuario{}
    |> Usuario.changeset(attrs)
    |> Repo.insert()
  end

  @doc "Actualiza el nombre o color del usuario."
  def actualizar_usuario(%Usuario{} = usuario, attrs) do
    usuario
    |> Usuario.changeset(attrs)
    |> Repo.update()
  end

  def cambiar_usuario(%Usuario{} = usuario, attrs \\ %{}) do
    Usuario.changeset(usuario, attrs)
  end
end
