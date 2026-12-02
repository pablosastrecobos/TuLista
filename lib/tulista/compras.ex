defmodule Tulista.Compras do
  @moduledoc """
  Contexto para gestionar listas de la compra, productos y sincronización en tiempo real.
  """
  import Ecto.Query
  alias Tulista.Repo
  alias Tulista.Compras.{Lista, Producto}

  # --- TIEMPO REAL (PUBSUB) ---

  @doc "Suscribe el proceso actual (LiveView) a los cambios de una lista."
  def suscribirse_a_lista(lista_id) do
    Phoenix.PubSub.subscribe(Tulista.PubSub, "lista:#{lista_id}")
  end

  defp notificar_cambio(lista_id, evento) do
    Phoenix.PubSub.broadcast(Tulista.PubSub, "lista:#{lista_id}", evento)
  end

  # --- LISTAS ---

  @doc "Crea una lista nueva y vincula al usuario creador en listas_usuarios."
  def crear_lista(usuario, attrs) do
    Repo.transaction(fn ->
      with {:ok, lista} <- %Lista{} |> Lista.changeset(attrs) |> Repo.insert(),
           :ok <- unirse_a_lista(usuario.id, lista.id) do
        lista
      else
        {:error, cambios} -> Repo.rollback(cambios)
      end
    end)
  end

  def obtener_lista_por_codigo(codigo) do
    codigo_normalizado =
      codigo
      |> String.trim()
      |> String.upcase()
      |> then(fn c -> if String.starts_with?(c, "#"), do: c, else: "##{c}" end)

    Lista
    |> where([l], l.codigo_invitacion == ^codigo_normalizado)
    |> preload([
      :usuarios,
      productos: ^from(p in Producto, order_by: [asc: p.completado, desc: p.inserted_at], preload: [:anadido_por])
    ])
    |> Repo.one()
  end

  @doc "Devuelve todas las listas a las que pertenece un usuario."
  def listar_listas_de_usuario(usuario_id) do
    Lista
    |> join(:inner, [l], lu in "listas_usuarios", on: lu.lista_id == l.id)
    |> where([l, lu], lu.usuario_id == type(^usuario_id, :binary_id))
    |> preload([:productos, :usuarios])
    |> order_by([l], desc: l.updated_at)
    |> Repo.all()
  end

  @doc "Añade un usuario a la tabla puente listas_usuarios (ignora si ya estaba)."
  def unirse_a_lista(usuario_id, lista_id) do
    {:ok, u_bin} = Ecto.UUID.dump(usuario_id)
    {:ok, l_bin} = Ecto.UUID.dump(lista_id)
    ahora = DateTime.utc_now() |> DateTime.truncate(:second)

    Repo.insert_all(
      "listas_usuarios",
      [%{usuario_id: u_bin, lista_id: l_bin, inserted_at: ahora}],
      on_conflict: :nothing
    )

    :ok
  end

  # --- PRODUCTOS ---

  @doc "Añade un producto a la lista y avisa en tiempo real."
  def anadir_producto(lista_id, usuario_id, attrs) do
    attrs_completos =
      attrs
      |> Map.put("lista_id", lista_id)
      |> Map.put("anadido_por_id", usuario_id)

    case %Producto{} |> Producto.changeset(attrs_completos) |> Repo.insert() do
      {:ok, producto} ->
        producto = Repo.preload(producto, :anadido_por)
        notificar_cambio(lista_id, {:producto_anadido, producto})
        {:ok, producto}

      error ->
        error
    end
  end

  @doc "Alterna el estado completado (tachado / sin tachar) de un producto."
  def alternar_producto(producto_id) do
    producto = Repo.get!(Producto, producto_id) |> Repo.preload(:anadido_por)

    case producto |> Producto.changeset(%{completado: !producto.completado}) |> Repo.update() do
      {:ok, actualizado} ->
        notificar_cambio(actualizado.lista_id, {:producto_actualizado, actualizado})
        {:ok, actualizado}

      error ->
        error
    end
  end

  @doc "Elimina un producto individual de la lista."
  def eliminar_producto(producto_id) do
    producto = Repo.get!(Producto, producto_id)

    case Repo.delete(producto) do
      {:ok, borrado} ->
        notificar_cambio(borrado.lista_id, {:producto_eliminado, borrado.id})
        {:ok, borrado}

      error ->
        error
    end
  end

  @doc "Borra todos los productos que ya están tachados (completado: true)."
  def limpiar_completados(lista_id) do
    from(p in Producto, where: p.lista_id == ^lista_id and p.completado == true)
    |> Repo.delete_all()

    notificar_cambio(lista_id, :completados_limpiados)
    :ok
  end
end
