defmodule Lrdock4ct.Repo.Migrations.CreateLinguagens do
  use Ecto.Migration

  def change do
    create table(:linguagens) do
      add :nome, :string, null: false

      timestamps()
    end

    create unique_index(:linguagens, [:nome])
  end
end
