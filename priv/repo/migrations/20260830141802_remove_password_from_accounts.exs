defmodule Lrdock4ct.Repo.Migrations.RemovePasswordFromAccounts do
  use Ecto.Migration

  def up do
    alter table(:accounts) do
      remove :password
    end
  end

  def down do
    alter table(:accounts) do
      add :password, :string
    end
  end
end
