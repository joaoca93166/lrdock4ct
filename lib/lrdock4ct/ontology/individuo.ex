defmodule Lrdock4ct.Ontology.Individuo do
  use Ecto.Schema
  import Ecto.Changeset

  schema "individuos" do
    field :nome, :string
    field :camada, :integer

    timestamps()
  end

  def changeset(individuo, attrs) do
    individuo
    |> cast(attrs, [:nome, :camada])
    |> validate_required([:nome, :camada])
    |> unique_constraint(:nome)
    |> validate_number(:camada, greater_than_or_equal_to: 1, less_than_or_equal_to: 4)
    |> foreign_key_constraint(:id, name: "resources_individuos_individuo_id_fkey")
  end
end
