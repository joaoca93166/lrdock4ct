defmodule Lrdock4ct.Repo.Migrations.AddCreatedByToRecursos do
  use Ecto.Migration

  def change do
    alter table(:resources) do
      add :created_by_id, references(:accounts, on_delete: :nilify_all), null: true
    end
  end
end
