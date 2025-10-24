defmodule Lrdock4ct.Repo.Migrations.CreateAdmins do
  use Ecto.Migration

  use Ecto.Migration

  def change do
    create table(:admins) do
      add :username, :string, null: false
      add :email, :string, null: false
      add :password, :string, null: false

      timestamps()
    end

    create unique_index(:admins, [:email])
    create unique_index(:admins, [:username])
  end

end
