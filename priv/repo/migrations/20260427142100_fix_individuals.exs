defmodule Lrdock4ct.Repo.Migrations.FixIndividuals do
  use Ecto.Migration

  def up do

    drop table(:individuos)

    rename table(:anos_escolares), to: table(:individuos)

    alter table(:individuos) do
      add :camada, :integer
    end

    execute "UPDATE individuos SET camada = 3"

    alter table(:individuos) do
      modify :camada, :integer, null: false
    end

    rename table(:entidades), :ano_escolar_id, to: :individuo_id

    rename table(:resources_years), to: table(:resources_individuos)
    rename table(:resources_individuos), :year_id, to: :individuo_id

    drop constraint(:resources_individuos, "resources_years_year_id_fkey")

    alter table(:resources_individuos) do
      modify :individuo_id,
        references(:individuos, on_delete: :nothing)
    end
  end

  def down do
    rename table(:individuos), to: table(:anos_escolares)

    alter table(:anos_escolares) do
      remove :camada
    end

    rename table(:entidades), :individuo_id, to: :ano_escolar_id

    rename table(:resources_individuos), to: table(:resources_years)
    rename table(:resources_years), :individuo_id, to: :year_id
  end
end
