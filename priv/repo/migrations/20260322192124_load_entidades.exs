defmodule Lrdock4ct.Repo.Migrations.LoadEntidades do
  use Ecto.Migration

  def up do
    # Mapear conceitos existentes para entidades do tipo conceito
    execute("""
    UPDATE entidades e
    SET conceito_id = c.id
    FROM conceitos c
    WHERE e.tipo = 'conceito' AND e.nome = c.nome
    """)

    execute("""
    UPDATE entidades e
    SET ano_escolar_id = a.id
    FROM anos_escolares a
    WHERE e.tipo = 'individuo' AND e.nome = a.nome
    """)
  end

  def down do
    execute("""
    UPDATE entidades
    SET conceito_id = NULL,
      ano_escolar_id = NULL
    """)
  end
end
