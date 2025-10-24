defmodule Lrdock4ct.Ontology.Concept do
  use Ecto.Schema
  import Ecto.Changeset

  schema "conceitos" do
    field :nome, :string
    timestamps()
  end

  def changeset(conceito, attrs) do
    conceito
    |> cast(attrs, [:nome])
    |> validate_required([:nome])
  end
end
