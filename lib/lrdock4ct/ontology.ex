defmodule Lrdock4ct.Ontology do
  import Ecto.Query, warn: false
  alias Lrdock4ct.Repo
  alias Lrdock4ct.Ontology.Conceito
  alias Lrdock4ct.Ontology.Relacao
  alias Lrdock4ct.Ontology.Triplo
  alias Lrdock4ct.Ontology.Linguagem
  alias Lrdock4ct.Ontology.Disciplina
  alias Lrdock4ct.Ontology.Categoria
  alias Lrdock4ct.Ontology.Individuo
  alias Lrdock4ct.Ontology.Recurso
  alias Lrdock4ct.Ontology.Entidade

  #------------------- CONCEITOS ------------------------------
  def list_concepts do
    Repo.all(from c in Conceito, order_by: [asc: c.id])
  end

  def get_concept(id), do: Repo.get!(Conceito, id)

  # apagar conceito
  def delete_concept(%Conceito{} = conceito), do: Repo.delete(conceito)

  def delete_conceito(%Conceito{} = conceito) do
    Repo.transaction(fn ->
      entidade = Repo.get_by(Entidade, conceito_id: conceito.id)

      usada? =
        entidade &&
          Repo.exists?(
            from t in Triplo,
              where:
                t.sujeito_entidade_id == ^entidade.id or
                t.objeto_entidade_id == ^entidade.id
          )

      if usada? do
        Repo.rollback(:used_in_triples)
      else
        if entidade do
          entidade
          |> Ecto.Changeset.change()
          |> Repo.delete()
        end

        conceito
        |> Ecto.Changeset.change()
        |> Ecto.Changeset.foreign_key_constraint(:id, name: "resources_concepts_concept_id_fkey")
        |> Ecto.Changeset.foreign_key_constraint(:id, name: "resources_guidelines_guideline_id_fkey")
        |> Repo.delete()
      end
    end)
  end

  def update_concept(%Conceito{} = conceito, attrs) do
    conceito
    |> Conceito.changeset(attrs)
    |> Repo.update()
  end

  def create_conceito(attrs) do
    Repo.transaction(fn ->
      with {:ok, conceito} <- %Conceito{} |> Conceito.changeset(attrs) |> Repo.insert(),
          {:ok, _} <- create_entidade_for_conceito(conceito)
      do
        conceito
      else
        {:error, changeset} ->
          Repo.rollback(changeset)
      end
    end)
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

  def get_relacao_by_name(nome), do: Repo.get_by!(Relacao, nome: nome)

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

  def delete_linguagem(%Linguagem{} = linguagem) do
    linguagem
    |> Ecto.Changeset.change()
    |> Ecto.Changeset.foreign_key_constraint(:id, name: "resources_languages_language_id_fkey")
    |> Repo.delete()
  end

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


  def list_linguagem_paginated(page \\ 1, per_page \\ 10, search \\ nil) do
    import Ecto.Query

    base_query =
      from l in Linguagem


    base_query =
      if search && search != "" do
        from l in base_query,
          where: ilike(l.nome, ^"%#{search}%")
      else
        base_query
      end

    query =
      from l in base_query,
        order_by: l.nome,
        limit: ^per_page,
        offset: ^((page - 1) * per_page)


    linguagens = Repo.all(query)

    total =
      Repo.one(
        from l in base_query,
          select: count(l.id)
      )

    total_pages = ceil(total / per_page)

    {linguagens, total_pages}
  end

  #------------------- DISCIPLINAS ------------------------------
  def list_disciplina do
    Repo.all(from d in Disciplina, order_by: [asc: d.nome])
  end

  def get_disciplina(id), do: Repo.get!(Disciplina, id)

  def delete_disciplina(%Disciplina{} = disciplina) do
    disciplina
    |> Ecto.Changeset.change()
    |> Ecto.Changeset.foreign_key_constraint(:id, name: "resources_subjects_subject_id_fkey")
    |> Repo.delete()
  end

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

  def list_disciplina_paginated(page \\ 1, per_page \\ 10, search \\ nil) do
    import Ecto.Query

    base_query =
      from d in Disciplina


    base_query =
      if search && search != "" do
        from d in base_query,
          where: ilike(d.nome, ^"%#{search}%")
      else
        base_query
      end

    query =
      from d in base_query,
        order_by: d.nome,
        limit: ^per_page,
        offset: ^((page - 1) * per_page)


    disciplinas = Repo.all(query)

    total =
      Repo.one(
        from d in base_query,
          select: count(d.id)
      )

    total_pages = ceil(total / per_page)

    {disciplinas, total_pages}
  end

  #------------------- CATEGORIAS ---------------------------


  def list_categoria do
    Repo.all(from c in Categoria, order_by: [asc: c.nome])
  end

  def get_categoria(id), do: Repo.get!(Categoria, id)

  def delete_categoria(%Categoria{} = categoria) do
    categoria
    |> Ecto.Changeset.change()
    |> Ecto.Changeset.foreign_key_constraint(:category_id, name: :resources_category_id_fkey)
    |> Repo.delete()
  end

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

  def list_categoria_paginated(page \\ 1, per_page \\ 10, search \\ nil) do
    import Ecto.Query

    base_query =
      from c in Categoria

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


    categorias = Repo.all(query)

    total =
      Repo.one(
        from l in base_query,
          select: count(l.id)
      )

    total_pages = ceil(total / per_page)

    {categorias, total_pages}
  end

  #------------------- INDIVIDUOS ------------------------------

  def list_individuos do
    Repo.all(from i in Individuo, order_by: [asc: i.nome])
  end

  def get_individuo(id), do: Repo.get!(Individuo, id)


  def delete_individuo(%Individuo{} = individuo) do
    Repo.transaction(fn ->
      entidade = Repo.get_by(Entidade, individuo_id: individuo.id)

      usada? =
        entidade &&
          Repo.exists?(
            from t in Triplo,
              where:
                t.sujeito_entidade_id == ^entidade.id or
                t.objeto_entidade_id == ^entidade.id
          )

      if usada? do
        Repo.rollback({:error, :used_in_triples})
      else
        if entidade do
           entidade
          |> Ecto.Changeset.change()
          |> Repo.delete()
        end

        individuo
        |> Ecto.Changeset.change()
        |> Ecto.Changeset.foreign_key_constraint(:id, name: "resources_individuos_individuo_id_fkey")
        |> Repo.delete()
      end
    end)
  end

  def update_individuo(%Individuo{} = individuo, attrs) do
    individuo
    |> Individuo.changeset(attrs)
    |> Repo.update()
  end

  def create_individuo(attrs) do
    Repo.transaction(fn ->
      with {:ok, individuo} <- %Individuo{} |> Individuo.changeset(attrs) |> Repo.insert(),
          {:ok, _} <- create_entidade_for_individuo(individuo)
      do
        individuo
      else
        {:error, changeset} ->
          Repo.rollback(changeset)
      end
    end)
  end

  def create_individuo_for_recurso(recurso) do
    %Individuo{}
    |> Individuo.changeset(%{
      nome: recurso.title,
      camada: 4
    })
    |> Repo.insert()
  end

  def update_individuo_for_recurso(%Individuo{} = individuo, new_name) do
    individuo
    |> Individuo.changeset(%{
      nome: new_name,
      camada: 4
    })
    |> Repo.update()
  end

  def list_individuo_paginated(page \\ 1, per_page \\ 10, layer_filter \\ nil,search \\ nil) do
    import Ecto.Query

    base_query =
      from i in Individuo


    base_query =
      if layer_filter do
        from r in base_query,
          where: r.camada == ^layer_filter
      else
        base_query
      end

    base_query =
      if search && search != "" do
        from i in base_query,
          where: ilike(i.nome, ^"%#{search}%")
      else
        base_query
      end

    query =
      from i in base_query,
        order_by: i.nome,
        limit: ^per_page,
        offset: ^((page - 1) * per_page)


    individuos = Repo.all(query)

    total =
      Repo.one(
        from i in base_query,
          select: count(i.id)
      )

    total_pages = ceil(total / per_page)

    {individuos, total_pages}
  end

  #------------------- ENTIDADES ------------------------------

  def get_entidade(id) do
    Repo.get!(Entidade, id)
    |> Repo.preload([:conceito, :individuo, :recurso])
  end

  def get_entidade_by_recurso(recurso_id) do
    Repo.get_by(Entidade, recurso_id: recurso_id)
  end

  def get_entidade_by_recurso!(recurso_id) do
    Repo.get_by!(Entidade, recurso_id: recurso_id)
  end

  def list_entidades do
    import Ecto.Query

    from(e in Entidade,
      left_join: c in assoc(e, :conceito),
      left_join: i in assoc(e, :individuo),
      left_join: r in assoc(e, :recurso),
      preload: [conceito: c, individuo: i, recurso: r],
      order_by: [asc: c.nome, asc: i.nome, asc: r.title]
    )
    |> Repo.all()
  end

  def create_entidade_for_conceito(conceito) do
    %Entidade{}
    |> Entidade.changeset(%{
      tipo: "conceito",
      conceito_id: conceito.id
    })
    |> Repo.insert()
  end

  def create_entidade_for_recurso(recurso) do
    %Entidade{}
    |> Entidade.changeset(%{
      tipo: "recurso",
      recurso_id: recurso.id
    })
    |> Repo.insert()
  end

  def create_entidade_for_individuo(individuo) do
    %Entidade{}
    |> Entidade.changeset(%{
      tipo: "individuo",
      individuo_id: individuo.id
    })
    |> Repo.insert()
  end
  #------------------- TRIPLOS ------------------------------


  def get_triplo(id) do
    Repo.get!(Triplo, id)
    |> Repo.preload([
      :relacao,
      sujeito: [:conceito, :individuo],
      objeto: [:conceito, :individuo]
    ])
  end

  def delete_triplo(%Triplo{} = triplo), do: Repo.delete(triplo)

  def list_triplo_paginated(page \\ 1, per_page \\ 10, layer_filter \\ nil, search \\ nil) do
    import Ecto.Query

    base_query =
      from t in Triplo,
        join: s in assoc(t, :sujeito),
        join: r in assoc(t, :relacao),
        join: o in assoc(t, :objeto),

        left_join: sc in assoc(s, :conceito),
        left_join: sa in assoc(s, :individuo),
        left_join: sr in assoc(s, :recurso),

        left_join: oc in assoc(o, :conceito),
        left_join: oa in assoc(o, :individuo),
        left_join: ore in assoc(o, :recurso)

    base_query =
      if layer_filter do
        from [t, s, r, o, sc, sa, sr, oc, oa, ore] in base_query,
          where: t.camada == ^layer_filter
      else
        base_query
      end

    base_query =
      if search && search != "" do
        like = "%#{search}%"

        from [t, s, r, o, sc, sa, sr, oc, oa, ore] in base_query,
          where:
            ilike(fragment("COALESCE(?, ?, ?)", sc.nome, sa.nome, sr.title), ^like) or
            ilike(r.nome, ^like) or
            ilike(fragment("COALESCE(?, ?, ?)", oc.nome, oa.nome, ore.title), ^like)
      else
        base_query
      end

    paged_query =
      from [t, s, r, o, sc, sa, sr, oc, oa, ore] in base_query,
        select: %{
          id: t.id,
          subject: fragment("COALESCE(?, ?, ?)", sc.nome, sa.nome, sr.title),
          relation: r.nome,
          object: fragment("COALESCE(?, ?, ?)", oc.nome, oa.nome, ore.title),
          layer: t.camada
        },
        order_by: fragment("COALESCE(?, ?, ?)", sc.nome, sa.nome, sr.title),
        limit: ^per_page,
        offset: ^((page - 1) * per_page)

    triplos = Repo.all(paged_query)

    total =
      base_query
      |> exclude(:order_by)
      |> select([t, _s, _r, _o, _sc, _sa, _sr, _oc, _oa, _ore], count(t.id))
      |> Repo.one()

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
    Repo.transaction(fn ->
      with {:ok, recurso} <- %Recurso{} |> Recurso.changeset(attrs) |> Repo.insert(),
          {:ok, entidade} <- create_entidade_for_recurso(recurso),
          {:ok, _individuo} <- create_individuo_for_recurso(recurso),
          :ok <- create_triplos_concepts(entidade, attrs["concepts"], attrs["guidelines"], attrs["years"])
      do
        recurso
      else
        {:error, changeset} ->
          Repo.rollback(changeset)
      end
    end)
  end

  defp create_triplos_concepts(recurso_entidade, concept_ids, guide_ids, years_id) do
    treina = get_relacao_by_name("treina")
    promove = get_relacao_by_name("promove")
    recorre = get_relacao_by_name("recorre")
    conceito_entidades =
      Repo.all(
        from e in Entidade,
          where: e.conceito_id in ^concept_ids
      )
    guide_entidades =
      Repo.all(
        from e in Entidade,
          where: e.conceito_id in ^guide_ids
      )
    year_entidades =
      Repo.all(
        from e in Entidade,
          where: e.individuo_id in ^years_id
      )

    Enum.each(conceito_entidades, fn conceito_entidade ->
      %Triplo{}
      |> Triplo.changeset(%{
        sujeito_entidade_id: recurso_entidade.id,
        relacao_id: treina.id,
        objeto_entidade_id: conceito_entidade.id,
        camada: 3
      })
      |> Repo.insert!()
    end)

    Enum.each(year_entidades, fn year_entidade ->
      %Triplo{}
      |> Triplo.changeset(%{
        sujeito_entidade_id: year_entidade.id,
        relacao_id: recorre.id,
        objeto_entidade_id: recurso_entidade.id,
        camada: 3
      })
      |> Repo.insert!()
    end)

    Enum.each(guide_entidades, fn guide_entidade ->
      %Triplo{}
      |> Triplo.changeset(%{
        sujeito_entidade_id: recurso_entidade.id,
        relacao_id: promove.id,
        objeto_entidade_id: guide_entidade.id,
        camada: 4
      })
      |> Repo.insert!()
    end)

    :ok
  end

  def update_triplos_recurso(recurso_entidade, concept_ids, guide_ids, year_ids) do
    treina = get_relacao_by_name("treina")
    promove = get_relacao_by_name("promove")
    recorre = get_relacao_by_name("recorre")

    #TREINA
    existing_treina =
      Repo.all(
          from t in Triplo,
            where:
              t.sujeito_entidade_id == ^recurso_entidade.id and
              t.relacao_id == ^treina.id,
            select: t.objeto_entidade_id
        )
    to_add = concept_ids -- existing_treina
    to_remove = existing_treina -- concept_ids

    Repo.delete_all(
      from t in Triplo,
        where:
          t.sujeito_entidade_id == ^recurso_entidade.id and
          t.relacao_id == ^treina.id and
          t.objeto_entidade_id in ^to_remove
    )

    novos =
      Repo.all(
        from e in Entidade,
          where: e.conceito_id in ^to_add
      )
    Enum.each(novos, fn entidade ->
      %Triplo{}
      |> Triplo.changeset(%{
        sujeito_entidade_id: recurso_entidade.id,
        relacao_id: treina.id,
        objeto_entidade_id: entidade.id,
        camada: 3
      })
      |> Repo.insert!()
    end)

    #PROMOVE
    existing_promove =
      Repo.all(
          from t in Triplo,
            where:
              t.sujeito_entidade_id == ^recurso_entidade.id and
              t.relacao_id == ^promove.id,
            select: t.objeto_entidade_id
        )
    to_add_p = guide_ids -- existing_promove
    to_remove_p = existing_promove -- guide_ids

    Repo.delete_all(
      from t in Triplo,
        where:
          t.sujeito_entidade_id == ^recurso_entidade.id and
          t.relacao_id == ^promove.id and
          t.objeto_entidade_id in ^to_remove_p
    )

    novos_p =
      Repo.all(
        from e in Entidade,
          where: e.conceito_id in ^to_add_p
      )
    Enum.each(novos_p, fn entidade ->
      %Triplo{}
      |> Triplo.changeset(%{
        sujeito_entidade_id: recurso_entidade.id,
        relacao_id: promove.id,
        objeto_entidade_id: entidade.id,
        camada: 4
      })
      |> Repo.insert!()
    end)

    #RECORRE
    existing_recorre =
      Repo.all(
          from t in Triplo,
            where:
              t.objeto_entidade_id == ^recurso_entidade.id and
              t.relacao_id == ^recorre.id,
            select: t.sujeito_entidade_id
        )
    to_add_r = year_ids -- existing_recorre
    to_remove_r = existing_recorre -- year_ids

    Repo.delete_all(
      from t in Triplo,
        where:
          t.sujeito_entidade_id in ^to_remove_r and
          t.relacao_id == ^recorre.id and
          t.objeto_entidade_id == ^recurso_entidade.id
    )

    novos_r =
      Repo.all(
        from e in Entidade,
          where: e.individuo_id in ^to_add_r
      )
    Enum.each(novos_r, fn entidade ->
      %Triplo{}
      |> Triplo.changeset(%{
        sujeito_entidade_id: entidade.id,
        relacao_id: recorre.id,
        objeto_entidade_id: recurso_entidade.id,
        camada: 3
      })
      |> Repo.insert!()
    end)
  end

  def update_recurso(%Recurso{} = recurso, attrs) do
    individuo = Repo.get_by(Individuo, nome: recurso.title)
    Repo.transaction(fn ->
      case recurso
          |> Recurso.changeset(attrs)
          |> Repo.update() do

        {:ok, recurso} ->
          entidade = get_entidade_by_recurso!(recurso.id)
          update_individuo_for_recurso(individuo, recurso.title)

          update_triplos_recurso(
            entidade,
            attrs["concepts"] || [],
            attrs["guidelines"] || [],
            attrs["years"] || []
          )

          recurso

        {:error, changeset} ->
          Repo.rollback(changeset)
      end
    end)
  end

  def get_recurso(id), do: Repo.get!(Recurso, id)

  def get_recurso!(id) do
    Repo.get!(Recurso, id)
    |> Repo.preload([
      :category,
      :individuos,
      :subjects,
      :languages,
      :concepts,
      :guidelines
    ])
  end

  def list_recurso do
    Repo.all(Recurso) |> Repo.preload([:category, :years, :subjects])
  end

  def list_recurso_paginated(page \\ 1, per_page \\ 10, search \\ nil, category_id \\ nil, subject_ids \\ [], created_by_id \\ nil) do
    import Ecto.Query

    base_query =
      from r in Recurso


    base_query =
      if search && search != "" do
        from r in base_query,
          where: ilike(r.title, ^"%#{search}%")
      else
        base_query
      end

    base_query =
      if category_id && category_id != "" do
        from r in base_query,
          where: r.category_id == ^category_id
      else
        base_query
      end

    base_query =
      if subject_ids != [] do
        from r in base_query,
          join: s in assoc(r, :subjects),
          where: s.id in ^subject_ids
      else
        base_query
      end

    base_query =
      if created_by_id do
        from r in base_query,
          where: r.created_by_id == ^created_by_id
      else
        base_query
      end

    query =
      from r in base_query,
        order_by: r.title,
        preload: [:category, :individuos, :subjects],
        limit: ^per_page,
        offset: ^((page - 1) * per_page)


    recursos = Repo.all(query)

    total =
      Repo.one(
        from r in base_query,
          select: count(r.id)
      )

    total_pages = ceil(total / per_page)

    {recursos, total_pages}
  end

  def list_recurso_paginated_int(page \\ 1, per_page \\ 10, search \\ nil, category_id \\ nil, subject_ids \\ []) do
    import Ecto.Query

    # Parse da query em linguagem natural
    parsed_filters =
      if search && search != "" do
        case Lrdock4ct.Search.QueryParser.parse(search) do
          {:ok, filters} -> filters
          _ -> %{"texto_livre" => search, "anos" => [], "conceitos" => [], "disciplinas" => [], "categorias" => [], "guidelines" => []}
        end
      else
        %{"texto_livre" => "", "anos" => [], "conceitos" => [], "disciplinas" => [], "categorias" => [], "guidelines" => []}
      end

    base_query = from r in Recurso

    # Texto livre — pesquisa no título
    base_query =
      if parsed_filters["texto_livre"] && parsed_filters["texto_livre"] != "" do
        from r in base_query,
          where: ilike(r.title, ^"%#{parsed_filters["texto_livre"]}%")
      else
        base_query
      end

    # Filtro por anos escolares
    base_query =
      if parsed_filters["anos"] != [] do
        from r in base_query,
          join: i in assoc(r, :individuos),
          where: i.nome in ^parsed_filters["anos"]
      else
        base_query
      end


    base_query =
      if parsed_filters["tipo"] != nil and parsed_filters["tipo"] != [] do
        from r in base_query,
          where: r.type in ^parsed_filters["tipo"]
      else
        base_query
      end

    # Filtro por conceitos
    base_query =
      if parsed_filters["conceitos"] != [] do
        from r in base_query,
          join: c in assoc(r, :concepts),
          where: c.nome in ^parsed_filters["conceitos"]
      else
        base_query
      end

    # Filtro por disciplinas
    base_query =
      if parsed_filters["disciplinas"] != [] do
        from r in base_query,
          join: s in assoc(r, :subjects),
          where: s.nome in ^parsed_filters["disciplinas"]
      else
        base_query
      end

    # Filtro por categoria — do parser ou do filtro explícito
    base_query =
      cond do
        category_id && category_id != "" ->
          from r in base_query,
            join: cat in assoc(r, :category),
            where: cat.id == ^category_id

        parsed_filters["categorias"] != [] ->
          from r in base_query,
            join: cat in assoc(r, :category),
            where: cat.nome in ^parsed_filters["categorias"]

        true -> base_query
      end

    base_query =
      if parsed_filters["guidelines"] != [] do
        from r in base_query,
          join: g in assoc(r, :guidelines),
          where: g.nome in ^parsed_filters["guidelines"]
      else
        base_query
      end

    # Filtro por subjects explícitos (do filtro da UI)
    base_query =
      if subject_ids != [] do
        from r in base_query,
          join: s in assoc(r, :subjects),
          where: s.id in ^subject_ids
      else
        base_query
      end

    # Distinct para evitar duplicados dos múltiplos joins
    query =
      from r in base_query,
        distinct: true,
        order_by: r.title,
        preload: [:category, :individuos, :subjects],
        limit: ^per_page,
        offset: ^((page - 1) * per_page)

    recursos = Repo.all(query)

    total =
      Repo.one(
        from r in subquery(from r in base_query, distinct: true, select: %{id: r.id}),
          select: count(r.id)
      )

    total_pages = max(1, ceil(total / per_page))

    {recursos, total_pages}
  end

  def change_recurso(%Recurso{} = recurso, attrs \\ %{}) do
    Recurso.changeset(recurso, attrs)
  end

  def delete_recurso_triples(recurso_entidade) do
    existing_triples =
      Repo.all(
          from t in Triplo,
            where:
              t.sujeito_entidade_id == ^recurso_entidade.id or
              t.objeto_entidade_id == ^recurso_entidade.id,
            select: t.id
        )
    Repo.delete_all(
      from t in Triplo,
        where:
          t.id in ^existing_triples
    )
  end

  def delete_recurso(%Recurso{} = recurso) do
    Repo.transaction(fn ->
      if entidade = get_entidade_by_recurso(recurso.id) do
        delete_recurso_triples(entidade)
        individuo = Repo.get_by(Individuo, nome: recurso.title)

        with {:ok, _} <- Repo.delete(entidade),
            {:ok, _} <- Repo.delete(individuo),
            {:ok, deleted_recurso} <- Repo.delete(recurso) do
          deleted_recurso
        else
          {:error, changeset} ->
            Repo.rollback(changeset)
        end
      else
        case Repo.delete(recurso) do
          {:ok, deleted_recurso} ->
            deleted_recurso

          {:error, changeset} ->
            Repo.rollback(changeset)
        end
      end
    end)
  end
end
