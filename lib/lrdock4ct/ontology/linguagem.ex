defmodule Lrdock4ct.Ontology.Linguagem do

  use Ecto.Schema
  import Ecto.Changeset

  schema "linguagens" do
    field :nome, :string

    timestamps()
  end

  @doc false
  def changeset(linguagem, attrs) do
    linguagem
    |> cast(attrs, [:nome])
    |> validate_required([:nome])
  end
end
