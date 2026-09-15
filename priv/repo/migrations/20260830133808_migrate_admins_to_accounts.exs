defmodule Lrdock4ct.Repo.Migrations.MigrateAdminsToAccounts do
  use Ecto.Migration
  import Ecto.Query

  def up do
    # Copia todos os admins existentes para a tabela accounts com role "admin"
    execute("""
      INSERT INTO accounts (username, email, password, role, inserted_at, updated_at)
      SELECT username, email, password, 'admin', inserted_at, updated_at
      FROM admins
    """)
  end

  def down do
    # Reverte — apaga os accounts que vieram dos admins
    execute("""
      DELETE FROM accounts
      WHERE role = 'admin'
    """)
  end
end
