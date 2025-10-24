defmodule Lrdock4ct.Ontology.Conceito do
  use Ecto.Schema
  import Ecto.Changeset

  schema "conceitos" do
    field :nome, :string

    #timestamps()
  end

  @doc false
  def changeset(conceito, attrs) do
    conceito
    |> cast(attrs, [:nome])
    |> validate_required([:nome])
  end
end
