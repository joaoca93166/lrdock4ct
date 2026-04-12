defmodule Lrdock4ct.Repo.Migrations.ChangeTriplos do
  use Ecto.Migration

  def change do
    create table(:entidades) do
      add :nome, :string
      add :tipo, :string  # "conceito" ou "individuo"

      timestamps()
    end

    alter table(:triplos) do
      add :sujeito_entidade_id, references(:entidades)
      add :objeto_entidade_id, references(:entidades)
    end
  end
end
