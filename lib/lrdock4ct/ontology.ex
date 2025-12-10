defmodule Lrdock4ct.Ontology do
  import Ecto.Query, warn: false
  alias Lrdock4ct.Repo
  alias Lrdock4ct.Ontology.Conceito
  alias Lrdock4ct.Ontology.Relacao
  alias Lrdock4ct.Ontology.Triplo
  alias Lrdock4ct.Ontology.Linguagem
  alias Lrdock4ct.Ontology.Disciplina
  alias Lrdock4ct.Ontology.Categoria
  alias Lrdock4ct.Ontology.AnoEscolar

  #------------------- CONCEITOS ------------------------------
  def list_concepts do
    Repo.all(from c in Conceito, order_by: [asc: c.id])
  end

  def get_concept(id), do: Repo.get!(Conceito, id)

  # apagar conceito
  def delete_concept(%Conceito{} = conceito), do: Repo.delete(conceito)

  def update_concept(%Conceito{} = conceito, attrs) do
    conceito
    |> Conceito.changeset(attrs)
    |> Repo.update()
  end

  #------------------- RELACOES ---------------------------------

  def list_relacao do
    Repo.all(from r in Relacao, order_by: [asc: r.id])
  end

  def get_relacao(id), do: Repo.get!(Relacao, id)

  def delete_relacao(%Relacao{} = relacao), do: Repo.delete(relacao)

  def update_relacao(%Relacao{} = relacao, attrs) do
    relacao
    |> Relacao.changeset(attrs)
    |> Repo.update()
  end

  #------------------- LINGUAGEM ------------------------------

  def list_linguagem do
    Repo.all(from l in Linguagem, order_by: [asc: l.id])
  end

  def get_linguagem(id), do: Repo.get!(Linguagem, id)

  def delete_linguagem(%Linguagem{} = linguagem), do: Repo.delete(linguagem)

  def update_linguagem(%Linguagem{} = linguagem, attrs) do
    linguagem
    |> Linguagem.changeset(attrs)
    |> Repo.update()
  end

  def create_linguagem(attrs) do
    %Linguagem{}
    |> Linguagem.changeset(attrs)
    |> Repo.insert()
  end

  #------------------- DISCIPLINAS ------------------------------
  def list_disciplina do
    Repo.all(from d in Disciplina, order_by: [asc: d.id])
  end

  def get_disciplina(id), do: Repo.get!(Disciplina, id)

  def delete_disciplina(%Disciplina{} = disciplina), do: Repo.delete(disciplina)

  def update_disciplina(%Disciplina{} = disciplina, attrs) do
    disciplina
    |> Disciplina.changeset(attrs)
    |> Repo.update()
  end

  def create_disciplina(attrs) do
    %Disciplina{}
    |> Disciplina.changeset(attrs)
    |> Repo.insert()
  end

  #------------------- CATEGORIAS ---------------------------


  def list_categoria do
    Repo.all(from c in Categoria, order_by: [asc: c.id])
  end

  def get_categoria(id), do: Repo.get!(Categoria, id)

  def delete_categoria(%Categoria{} = categoria), do: Repo.delete(categoria)

  def update_categoria(%Categoria{} = categoria, attrs) do
    categoria
    |> Categoria.changeset(attrs)
    |> Repo.update()
  end

  def create_categoria(attrs) do
    %Categoria{}
    |> Categoria.changeset(attrs)
    |> Repo.insert()
  end

  #------------------- Ano Escolar ------------------------------

  def list_anoescolar do
    Repo.all(from a in AnoEscolar, order_by: [asc: a.id])
  end

  def get_anoescolar(id), do: Repo.get!(AnoEscolar, id)

  def delete_anoescolar(%AnoEscolar{} = ano_escolar), do: Repo.delete(ano_escolar)

  def update_anoescolar(%AnoEscolar{} = ano_escolar, attrs) do
    ano_escolar
    |> AnoEscolar.changeset(attrs)
    |> Repo.update()
  end

  def create_anoescolar(attrs) do
    %AnoEscolar{}
    |> AnoEscolar.changeset(attrs)
    |> Repo.insert()
  end

  #------------------- TRIPLOS ------------------------------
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
