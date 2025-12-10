defmodule Lrdock4ct.Ontology.Recurso do

  use Ecto.Schema
  import Ecto.Changeset

  schema "recursos" do
    field :title, :string
    field :l_objective, :string
    field :description, :string
    #field :type, :enum
    #field :category, :enum
    field :material, :string
    field :usage_rules, :string
    field :evaluation, :string
    field :age, :string
    field :duration, :string
    #has_many :subjects, Lrdock4ct.Ontology.Disciplina
    #has_many :language, Lrdock4ct.Ontology.Linguagem
    field :requirements, :string
    field :author, :string
    timestamps()
  end

  @doc false
  def changeset(linguagem, attrs) do
    linguagem
    |> cast(attrs, [:nome])
    |> validate_required([:nome])
  end
end
