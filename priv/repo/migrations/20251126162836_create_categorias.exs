defmodule Lrdock4ct.Repo.Migrations.CreateCategorias do
  use Ecto.Migration

  def change do
    create table(:categorias) do
      add :nome, :string, null: false

      timestamps()
    end

    create unique_index(:categorias, [:nome])
  end
end
