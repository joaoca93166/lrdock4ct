defmodule Lrdock4ct.Ontology.Entidade do


  use Ecto.Schema
  import Ecto.Changeset

  schema "entidades" do
    field :tipo, :string  # "conceito" ou "individuo"

    belongs_to :conceito, Lrdock4ct.Ontology.Conceito
    belongs_to :individuo, Lrdock4ct.Ontology.Individuo
    belongs_to :recurso, Lrdock4ct.Ontology.Recurso

    has_many :triplos_sujeito, Lrdock4ct.Ontology.Triplo,
      foreign_key: :sujeito_entidade_id

    has_many :triplos_objeto, Lrdock4ct.Ontology.Triplo,
      foreign_key: :objeto_entidade_id

    timestamps()
  end

  def changeset(entidade, attrs) do
    entidade
    |> cast(attrs, [:tipo, :conceito_id, :individuo_id, :recurso_id])
    |> validate_required([:tipo])
    |> validate_tipo_valido()
    |> validate_one_fk()
  end

  defp validate_tipo_valido(changeset) do
    tipo = get_field(changeset, :tipo)

    if tipo in ["conceito", "individuo", "recurso"] do
      changeset
    else
      add_error(changeset, :tipo, "tipo inválido")
    end
  end

  defp validate_one_fk(changeset) do
    fks = [
      get_field(changeset, :conceito_id),
      get_field(changeset, :individuo_id),
      get_field(changeset, :recurso_id)
    ]

    if Enum.count(fks, & &1) == 1 do
      changeset
    else
      add_error(changeset, :base, "Exactly one association must be set")
    end
  end

end
