defmodule Lrdock4ct.Repo.Migrations.CreateHomepage do
  use Ecto.Migration

  def change do
    create table(:homepage) do

      timestamps(type: :utc_datetime)
    end
  end
end
