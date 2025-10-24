defmodule Lrdock4ct.Ontology do
  import Ecto.Query, warn: false
  alias Lrdock4ct.Repo
  alias Lrdock4ct.Ontology.Conceito
  alias Lrdock4ct.Ontology.Relacao
  alias Lrdock4ct.Ontology.Triplo
  # Listar conceitos
  def list_concepts do
    Repo.all(Conceito)
  end

  def get_concept(id), do: Repo.get!(Conceito, id)

  # apagar conceito
  def delete_concept(%Conceito{} = conceito), do: Repo.delete(conceito)

  def list_relacao do
    Repo.all(Relacao)
  end

  def get_relacao(id), do: Repo.get!(Relacao, id)

  # apagar conceito
  def delete_relacao(%Relacao{} = relacao), do: Repo.delete(relacao)


  def list_triples do
    from(t in Triplo,
      join: s in assoc(t, :sujeito),
      join: r in assoc(t, :relacao),
      join: o in assoc(t, :objeto),
      select: %{
        id: t.id,
        subject: s.nome,
        relation: r.nome,
        object: o.nome
      }
    )
    |> Lrdock4ct.Repo.all()
  end
end
