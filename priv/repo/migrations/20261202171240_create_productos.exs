defmodule Tulista.Repo.Migrations.CreateProductos do
  use Ecto.Migration

  def change do
    create table(:productos, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :nombre, :string
      add :cantidad, :string
      add :completado, :boolean, default: false, null: false
      add :lista_id, references(:listas, on_delete: :nothing, type: :binary_id)
      add :anadido_por_id, references(:usuarios, on_delete: :nothing, type: :binary_id)

      timestamps(type: :utc_datetime)
    end

    create index(:productos, [:lista_id])
    create index(:productos, [:anadido_por_id])
  end
end
