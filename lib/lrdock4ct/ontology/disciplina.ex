defmodule Lrdock4ct.Ontology.Disciplina do

  use Ecto.Schema
  import Ecto.Changeset

  schema "disciplinas" do
    field :nome, :string

    timestamps()
  end

  @doc false
  def changeset(disciplina, attrs) do
    disciplina
    |> cast(attrs, [:nome])
    |> validate_required([:nome])
    |> unique_constraint(:nome)
    |> foreign_key_constraint(:id, name: "resources_subjects_subject_id_fkey")
  end
end
