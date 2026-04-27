defmodule Lrdock4ct.Ontology.AnoEscolar do

  use Ecto.Schema
  import Ecto.Changeset

  schema "anos_escolares" do
    field :nome, :string

    timestamps()
  end

  @doc false
  def changeset(ano_escolar, attrs) do
    ano_escolar
    |> cast(attrs, [:nome])
    |> validate_required([:nome])
    |> unique_constraint(:nome)
    |> foreign_key_constraint(:id, name: "resources_years_year_id_fkey")
  end
end
