defmodule Lrdock4ct.Ontology.Entidade do


  use Ecto.Schema
  import Ecto.Changeset

  schema "entidades" do
    field :tipo, :string  # "conceito" ou "individuo"

    belongs_to :conceito, Lrdock4ct.Ontology.Conceito
    belongs_to :individuo, Lrdock4ct.Ontology.Individuo

    has_many :triplos_sujeito, Lrdock4ct.Ontology.Triplo,
      foreign_key: :sujeito_entidade_id

    has_many :triplos_objeto, Lrdock4ct.Ontology.Triplo,
      foreign_key: :objeto_entidade_id

    timestamps()
  end

  def changeset(entidade, attrs) do
    entidade
    |> cast(attrs, [:tipo, :conceito_id, :individuo_id])
    |> validate_required([:tipo])
    |> validate_tipo_valido()
    |> validate_exclusive_fields()
  end

  defp validate_tipo_valido(changeset) do
    tipo = get_field(changeset, :tipo)

    if tipo in ["conceito", "individuo"] do
      changeset
    else
      add_error(changeset, :tipo, "tipo inválido")
    end
  end

  defp validate_exclusive_fields(changeset) do
    conceito_id = get_field(changeset, :conceito_id)
    individuo_id = get_field(changeset, :individuo_id)

    cond do
      conceito_id && individuo_id ->
        add_error(changeset, :base, "Não pode ter conceito e ano escolar ao mesmo tempo")

      !conceito_id && !individuo_id ->
        add_error(changeset, :base, "Tem de ter conceito ou individuo")

      true ->
        changeset
    end
  end

end
