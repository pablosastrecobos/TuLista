defmodule Tulista.Cuentas.Usuario do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  schema "usuarios" do
    field :nombre, :string
    field :color, :string

    many_to_many :listas, Tulista.Compras.Lista, join_through: "listas_usuarios"
    has_many :productos, Tulista.Compras.Producto, foreign_key: :anadido_por_id

    timestamps(type: :utc_datetime)
  end

  def changeset(usuario, attrs) do
    usuario
    |> cast(attrs, [:nombre, :color])
    |> validate_required([:nombre, :color])
  end
end
