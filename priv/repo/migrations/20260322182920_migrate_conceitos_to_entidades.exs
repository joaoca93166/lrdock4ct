defmodule Lrdock4ct.Repo.Migrations.MigrateConceitosToEntidades do
  use Ecto.Migration

  def up do
    # 1. Copiar conceitos → entidades
    execute("""
    INSERT INTO entidades (id, nome, tipo, inserted_at, updated_at)
    SELECT id, nome, 'conceito', NOW(), NOW()
    FROM conceitos
    """)

    # 2. Atualizar sujeito nos triplos
    execute("""
    UPDATE triplos
    SET sujeito_entidade_id = sujeito_id
    """)

    # 3. Atualizar objeto nos triplos
    execute("""
    UPDATE triplos
    SET objeto_entidade_id = objeto_id
    """)
  end

  def down do
    # rollback simples (opcional)
    execute("DELETE FROM entidades WHERE tipo = 'conceito'")

    execute("""
    UPDATE triplos
    SET sujeito_entidade_id = NULL,
        objeto_entidade_id = NULL
    """)
  end
end
