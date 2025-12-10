defmodule Lrdock4ct.Repo.Migrations.CreateDisciplinas do
  use Ecto.Migration

  def change do
    create table(:disciplinas) do
      add :nome, :string, null: false

      timestamps()
    end

    create unique_index(:disciplinas, [:nome])
  end
end
