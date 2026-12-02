defmodule Tulista.Repo.Migrations.CreateListasUsuarios do
  use Ecto.Migration

  def change do
    create table(:listas_usuarios, primary_key: false) do
      add :usuario_id, references(:usuarios, type: :binary_id, on_delete: :delete_all), null: false
      add :lista_id, references(:listas, type: :binary_id, on_delete: :delete_all), null: false

      timestamps(type: :utc_datetime, updated_at: false)
    end

    create unique_index(:listas_usuarios, [:usuario_id, :lista_id])
  end
end
