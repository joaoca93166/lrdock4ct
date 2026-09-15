defmodule Lrdock4ct.Ontology.Recurso do

  use Ecto.Schema
  import Ecto.Changeset
  import Ecto.Query
  alias Lrdock4ct.Repo

  schema "resources" do
    field :title, :string
    field :objective, :string
    field :description, :string
    field :type, :string
    field :materials, :string
    field :requirements, :string
    field :usage_rules, :string
    field :evaluation_method, :string
    field :min_age, :integer
    field :max_age, :integer
    field :duration, :string
    field :author, :string
    field :link, :string
    field :file_paths, {:array, :string}, default: []
    field :cover_image_path, :string

    belongs_to :category, Lrdock4ct.Ontology.Categoria
    belongs_to :created_by, Lrdock4ct.Accounts.Account, foreign_key: :created_by_id


    many_to_many :subjects, Lrdock4ct.Ontology.Disciplina,
      join_through: "resources_subjects",
      join_keys: [resource_id: :id, subject_id: :id],
      on_replace: :delete
    many_to_many :languages, Lrdock4ct.Ontology.Linguagem,
      join_through: "resources_languages",
      join_keys: [resource_id: :id, language_id: :id],
      on_replace: :delete
    many_to_many :individuos, Lrdock4ct.Ontology.Individuo,
      join_through: "resources_individuos",
      join_keys: [resource_id: :id, individuo_id: :id],
      on_replace: :delete
    many_to_many :concepts, Lrdock4ct.Ontology.Conceito,
      join_through: "resources_concepts",
      join_keys: [resource_id: :id, concept_id: :id],
      on_replace: :delete
    many_to_many :guidelines, Lrdock4ct.Ontology.Conceito,
      join_through: "resources_guidelines",
      join_keys: [resource_id: :id, guideline_id: :id],
      on_replace: :delete

    timestamps()
  end

  defp put_assoc_from_ids(changeset, _assoc, nil), do: changeset
  defp put_assoc_from_ids(changeset, _assoc, []), do: changeset

  defp put_assoc_from_ids(changeset, assoc, ids) do
    schema = assoc_schema(assoc)

    ids =
      ids
      |> Enum.map(fn
        id when is_binary(id) -> String.to_integer(id)
        id when is_integer(id) -> id
      end)

    records =
      Repo.all(
        from r in schema,
        where: r.id in ^ids
      )

    Ecto.Changeset.put_assoc(changeset, assoc, records)
  end

  defp assoc_schema(:subjects), do: Lrdock4ct.Ontology.Disciplina
  defp assoc_schema(:languages), do: Lrdock4ct.Ontology.Linguagem
  defp assoc_schema(:individuos), do: Lrdock4ct.Ontology.Individuo
  defp assoc_schema(:concepts), do: Lrdock4ct.Ontology.Conceito
  defp assoc_schema(:guidelines), do: Lrdock4ct.Ontology.Conceito

  @doc false
  def changeset(recurso, attrs) do
    recurso
    |> cast(attrs, [
      :title,
      :objective,
      :description,
      :type,
      :materials,
      :requirements,
      :usage_rules,
      :evaluation_method,
      :duration,
      :author,
      :min_age,
      :max_age,
      :link,
      :file_paths,
      :cover_image_path,
      :category_id,
      :created_by_id
    ])
    |> put_assoc_from_ids(:subjects, attrs["subjects"])
    |> unique_constraint(:title)
    |> put_assoc_from_ids(:languages, attrs["languages"])
    |> put_assoc_from_ids(:individuos, attrs["years"])
    |> put_assoc_from_ids(:concepts, attrs["concepts"])
    |> put_assoc_from_ids(:guidelines, attrs["guidelines"])
    |> validate_required([:title, :category_id])
  end
end
