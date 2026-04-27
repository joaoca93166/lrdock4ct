defmodule Lrdock4ct.Ontology.Categoria do

  use Ecto.Schema
  import Ecto.Changeset

  schema "categorias" do
    field :nome, :string

    timestamps()
  end

  @doc false
  def changeset(categoria, attrs) do
    categoria
    |> cast(attrs, [:nome])
    |> validate_required([:nome])
    |> unique_constraint(:nome)
    |> foreign_key_constraint(:resources, name: :resources_category_id_fkey)
  end
end
