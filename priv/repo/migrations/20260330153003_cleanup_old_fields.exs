defmodule Lrdock4ct.Repo.Migrations.CleanupOldFields do
  use Ecto.Migration

  def change do
    alter table(:triplos) do
      remove :sujeito_id
      remove :objeto_id
    end

    alter table(:entidades) do
      remove :nome
    end
  end
end
