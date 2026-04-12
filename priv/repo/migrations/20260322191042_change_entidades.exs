defmodule Lrdock4ct.Repo.Migrations.ChangeEntidades do
  use Ecto.Migration

  def change do
    alter table(:entidades) do
      add :conceito_id, references(:conceitos)
      add :ano_escolar_id, references(:anos_escolares)
    end
  end
end
