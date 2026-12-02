defmodule Tulista.Compras.Lista do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  schema "listas" do
    field :nombre, :string
    field :icono, :string, default: "🛒"
    field :codigo_invitacion, :string

    has_many :productos, Tulista.Compras.Producto
    many_to_many :usuarios, Tulista.Cuentas.Usuario, join_through: "listas_usuarios"

    timestamps(type: :utc_datetime)
  end

  def changeset(lista, attrs) do
    lista
    |> cast(attrs, [:nombre, :icono])
    |> validate_required([:nombre, :icono])
    |> poner_codigo_invitacion()
    |> unique_constraint(:codigo_invitacion)
  end

  defp poner_codigo_invitacion(changeset) do
    if get_field(changeset, :codigo_invitacion) do
      changeset
    else
      put_change(changeset, :codigo_invitacion, generar_codigo())
    end
  end

  defp generar_codigo do
    chars = ~c"ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
    p1 = for _ <- 1..3, into: "", do: <<Enum.random(chars)>>
    p2 = for _ <- 1..3, into: "", do: <<Enum.random(chars)>>
    "##{p1}-#{p2}"
  end
end
