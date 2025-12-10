defmodule Lrdock4ct.Ontology.Conceito do
  use Ecto.Schema
  import Ecto.Changeset

  schema "conceitos" do
    field :nome, :string
    field :camada, :integer

    #timestamps()
  end

  @doc false
  def changeset(conceito, attrs) do
    conceito
    |> cast(attrs, [:nome, :camada])
    |> validate_required([:nome])
    |> validate_number(:camada, greater_than_or_equal_to: 1, less_than_or_equal_to: 4)
  end
end
