defmodule Lrdock4ct.Repo.Migrations.CreateAnosEscolares do
  use Ecto.Migration

  def change do
    create table(:anos_escolares) do
      add :nome, :string, null: false

      timestamps()
    end

    create unique_index(:anos_escolares, [:nome])
  end
end
