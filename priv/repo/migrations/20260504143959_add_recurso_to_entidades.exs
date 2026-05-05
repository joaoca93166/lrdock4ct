defmodule Lrdock4ct.Repo.Migrations.AddRecursoToEntidades do
  use Ecto.Migration

  def change do
    alter table(:entidades) do
      add :recurso_id, references(:resources, on_delete: :delete_all)
    end
  end
end
