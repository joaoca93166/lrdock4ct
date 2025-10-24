defmodule Lrdock4ct.Ontology.Relacao do


  use Ecto.Schema
  import Ecto.Changeset

  schema "relacoes" do
    field :nome, :string

    #timestamps()
  end

  @doc false
  def changeset(relacao, attrs) do
    relacao
    |> cast(attrs, [:nome])
    |> validate_required([:nome])
  end
end
