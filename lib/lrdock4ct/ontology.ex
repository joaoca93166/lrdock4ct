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
  alias Lrdock4ct.Ontology.Recurso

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

  def create_conceito(attrs) do
    %Conceito{}
    |> Conceito.changeset(attrs)
    |> Repo.insert()
  end

  def list_conceito_paginated(page \\ 1, per_page \\ 10, layer_filter \\ nil, search \\ nil) do
    import Ecto.Query

    base_query =
      from c in Conceito

    base_query =
      if layer_filter do
        from c in base_query,
          where: c.camada == ^layer_filter
      else
        base_query
      end

    base_query =
      if search && search != "" do
        from c in base_query,
          where: ilike(c.nome, ^"%#{search}%")
      else
        base_query
      end

    query =
      from c in base_query,
        order_by: c.nome,
        limit: ^per_page,
        offset: ^((page - 1) * per_page)


    conceitos = Repo.all(query)

    total =
      Repo.one(
        from c in base_query,
          select: count(c.id)
      )

    total_pages = ceil(total / per_page)

    {conceitos, total_pages}
  end


  def list_concepts_by_layer(layer) do
    from(c in Conceito, where: c.camada == ^layer)
    |> Repo.all()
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

  def create_relacao(attrs) do
    %Relacao{}
    |> Relacao.changeset(attrs)
    |> Repo.insert()
  end

  def list_relacao_paginated(page \\ 1, per_page \\ 10, layer_filter \\ nil, search \\ nil) do
    import Ecto.Query

    base_query =
      from r in Relacao

    base_query =
      if layer_filter do
        from r in base_query,
          where: r.camada == ^layer_filter
      else
        base_query
      end

    base_query =
      if search && search != "" do
        from r in base_query,
          where: ilike(r.nome, ^"%#{search}%")
      else
        base_query
      end

    query =
      from r in base_query,
        order_by: r.nome,
        limit: ^per_page,
        offset: ^((page - 1) * per_page)


    relacoes = Repo.all(query)

    total =
      Repo.one(
        from r in base_query,
          select: count(r.id)
      )

    total_pages = ceil(total / per_page)

    {relacoes, total_pages}
  end

  #------------------- LINGUAGEM ------------------------------

  def list_linguagem do
    Repo.all(from l in Linguagem, order_by: [asc: l.nome])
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
    Repo.all(from d in Disciplina, order_by: [asc: d.nome])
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
    Repo.all(from c in Categoria, order_by: [asc: c.nome])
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
    Repo.all(from a in AnoEscolar, order_by: [asc: a.nome])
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
        object: o.nome,
        layer: t.camada
      }
    )
    |> Lrdock4ct.Repo.all()
  end

  def get_triplo(id) do
    Repo.get!(Triplo, id)
    |> Repo.preload([:sujeito, :relacao, :objeto])
  end

  def delete_triplo(%Triplo{} = triplo), do: Repo.delete(triplo)

  def list_triplo_paginated(page \\ 1, per_page \\ 10, layer_filter \\ nil) do
    import Ecto.Query

    base_query =
      from t in Triplo,
        join: s in assoc(t, :sujeito),
        join: r in assoc(t, :relacao),
        join: o in assoc(t, :objeto),
        select: %{
          id: t.id,
          subject: s.nome,
          relation: r.nome,
          object: o.nome,
          layer: t.camada
        },
        order_by: s.nome

    query =
      if layer_filter do
        from t in base_query,
          where: t.camada == ^layer_filter,
          limit: ^per_page,
          offset: ^((page - 1) * per_page)
      else
        from t in base_query,
          limit: ^per_page,
          offset: ^((page - 1) * per_page)
      end
    triplos = Repo.all(query)

    total =
      if layer_filter do
        Repo.one(from t in Triplo, where: t.camada == ^layer_filter, select: count(t.id))
      else
        Repo.one(from t in Triplo, select: count(t.id))
      end

    total_pages = ceil(total / per_page)

    {triplos, total_pages}
  end

  def create_triplo(attrs) do
    %Triplo{}
    |> Triplo.changeset(attrs)
    |> Repo.insert()
  end

  def update_triplo(%Triplo{} = triplo, attrs) do
    triplo
    |> Triplo.changeset(attrs)
    |> Repo.update()
  end


#------------------- Recursos ------------------------------

  def create_recurso(attrs) do
    %Recurso{}
    |> Recurso.changeset(attrs)
    |> Repo.insert()
  end

  def get_recurso(id), do: Repo.get!(Recurso, id)

  def get_recurso!(id) do
    Repo.get!(Recurso, id)
    |> Repo.preload([
      :category,
      :years,
      :subjects,
      :languages,
      :concepts,
      :guidelines
    ])
  end

  def list_recurso do
    Repo.all(Recurso) |> Repo.preload([:category, :years, :subjects])
  end

  def delete_recurso(%Recurso{} = recurso), do: Repo.delete(recurso)
end
