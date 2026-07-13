defmodule Lrdock4ct.Search.QueryParser do

  @ignorar_conceitos ["ano"]

  def parse(query) when is_binary(query) and query != "" do
    query_normalized = normalize(query)

    anos = extract_anos(query_normalized)
    categorias = extract_categorias(query_normalized)
    tipo = extract_type(query_normalized)
    {conceitos, disciplinas, guidelines} = extract_from_db(query_normalized)
    texto_livre =
      if anos == [] and categorias == [] and conceitos == [] and tipo == [] and disciplinas == [] and guidelines == [] do
        query
      else
        ""
      end

    {:ok, %{
      "anos" => anos,
      "conceitos" => conceitos,
      "disciplinas" => disciplinas,
      "categorias" => categorias,
      "guidelines" => guidelines,
      "tipo" => tipo,
      "texto_livre" => texto_livre
    }}
  end


  defp normalize(text) do
    text
    |> String.downcase()
    |> :unicode.characters_to_nfd_binary()
    |> String.replace(~r/\p{M}/u, "")
  end

  defp extract_anos(query) do
    ordinals = [
      {"decimo segundo", "12"},
      {"decimo primeiro", "11"},
      {"decimo", "10"},
      {"nono", "9"},
      {"oitavo", "8"},
      {"setimo", "7"},
      {"sexto", "6"},
      {"quinto", "5"},
      {"quarto", "4"},
      {"terceiro", "3"},
      {"segundo", "2"},
      {"primeiro", "1"}
    ]

    {ordinal, remaining_query} =
      Enum.reduce(ordinals, {[], query}, fn {word, num}, {acc, q} ->
        if Regex.match?(~r/\b#{word}\b/, q) do
          {["Ano#{num}" | acc], String.replace(q, ~r/\b#{word}\b/, "")}
        else
          {acc, q}
        end
      end)

    # Padrões numéricos na query restante
    numeric =
      Regex.scan(~r/(?:ano\s*(\d+)|(\d+)\s*[ºo°]?\s*ano)/i, remaining_query)
      |> Enum.map(fn groups ->
        num = Enum.find(tl(groups), &(&1 != ""))
        "Ano#{num}"
      end)

    (numeric ++ ordinal) |> Enum.uniq()
  end

  defp extract_categorias(query) do
    [
      {~r/video/, "Video"},
      {~r/desafio/, "Desafio"},
      {~r/ficha|ficha de trabalho/, "Ficha de Trabalho"},
      {~r/livro|book/, "Book"},
      {~r/livro|book/, "Livro"},
      {~r/jogo|game/, "Games"},
      {~r/jogo|game|jogos|games/, "Jogo"}
    ]
    |> Enum.flat_map(fn {regex, categoria} ->
      if Regex.match?(regex, query) do [categoria] else [] end
    end)
  end

  defp extract_type(query) do
    tipos = [
      {~r/plugged and unplugged|both|online e offline/, "Both"},
      {~r/unplugged|fisico|papel|offline/, "Unplugged"},
      {~r/plugged|online/, "Plugged"}
    ]
    {result, _remaining} =
      Enum.reduce(tipos, {[], query}, fn {regex, tipo}, {acc, q} ->
        if Regex.match?(regex, q) do
          {[tipo | acc], Regex.replace(regex, q, "")}
        else
          {acc, q}
        end
      end)

    result
  end

  defp extract_from_db(query) do
    todos_conceitos = Lrdock4ct.Ontology.list_concepts()

    conceitos =
      todos_conceitos
      |> Enum.filter(fn c -> c.camada != 4 end)
      |> Enum.sort_by(fn c -> -String.length(c.nome) end)  # maior primeiro
      |> Enum.reduce({[], query}, fn c, {acc, remaining_query} ->
        normalized = normalize(c.nome)
        if normalized not in @ignorar_conceitos and String.contains?(remaining_query, normalized) do
          # Remove o conceito encontrado da query para não fazer match parcial
          {[c.nome | acc], String.replace(remaining_query, normalized, "")}
        else
          {acc, remaining_query}
        end
      end)
      |> elem(0)

    guidelines =
      todos_conceitos
      |> Enum.filter(fn c -> c.camada == 4 end)
      |> Enum.sort_by(fn c -> -String.length(c.nome) end)  # maior primeiro
      |> Enum.reduce({[], query}, fn c, {acc, remaining_query} ->
        normalized = normalize(c.nome)
        if normalized not in @ignorar_conceitos and String.contains?(remaining_query, normalized) do
          # Remove o conceito encontrado da query para não fazer match parcial
          {[c.nome | acc], String.replace(remaining_query, normalized, "")}
        else
          {acc, remaining_query}
        end
      end)
      |> elem(0)

    disciplinas =
      Lrdock4ct.Ontology.list_disciplina()
      |> Enum.filter(fn d ->
        String.contains?(query, normalize(d.nome))
      end)
      |> Enum.map(& &1.nome)

    {conceitos, disciplinas, guidelines}
  end
end
