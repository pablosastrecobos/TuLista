defmodule Tulista.Compras.Producto do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  schema "productos" do
    field :nombre, :string
    field :cantidad, :string
    field :completado, :boolean, default: false

    belongs_to :lista, Tulista.Compras.Lista
    belongs_to :anadido_por, Tulista.Cuentas.Usuario

    timestamps(type: :utc_datetime)
  end

  def changeset(producto, attrs) do
    producto
    |> cast(attrs, [:nombre, :cantidad, :completado, :lista_id, :anadido_por_id])
    |> validate_required([:nombre, :lista_id])
  end
end
