defmodule Lrdock4ct.Repo.Migrations.AddPasswordHashToAccounts do
  use Ecto.Migration

  def up do
    alter table(:accounts) do
      add :password_hash, :string
    end
  end

  def down do
    alter table(:accounts) do
      remove :password_hash
    end
  end
end
