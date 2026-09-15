defmodule Lrdock4ct.Repo.Migrations.CreateAccounts do
  use Ecto.Migration

  def change do
    create table(:accounts) do
      add :username, :string, null: false
      add :email, :string, null: false
      add :password, :string, null: false
      add :role, :string, null: false, default: "user"
      timestamps()
    end

    create unique_index(:accounts, [:email])
    create unique_index(:accounts, [:username])
  end
end
