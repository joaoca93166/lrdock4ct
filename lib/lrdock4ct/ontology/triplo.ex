defmodule Lrdock4ct.Ontology.Triplo do


  use Ecto.Schema
  import Ecto.Changeset

  schema "triplos" do
    belongs_to :sujeito, Lrdock4ct.Ontology.Conceito
    belongs_to :relacao, Lrdock4ct.Ontology.Relacao
    belongs_to :objeto, Lrdock4ct.Ontology.Conceito
    field :camada, :integer

    #timestamps()
  end

  def changeset(triplo, attrs) do
    triplo
    |> cast(attrs, [:sujeito_id, :relacao_id, :objeto_id, :camada])
    |> validate_required([:sujeito_id, :relacao_id, :objeto_id])
    |> validate_number(:camada, greater_than_or_equal_to: 1, less_than_or_equal_to: 4)
  end
end
