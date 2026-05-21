defmodule Lrdock4ct.Search.QueryParser do

  @anos %{
    "1" => "Ano1", "primeiro" => "Ano1", "1º" => "Ano1",
    "2" => "Ano2", "segundo" => "Ano2", "2º" => "Ano2",
    "3" => "Ano3", "terceiro" => "Ano3", "3º" => "Ano3",
    "4" => "Ano4", "quarto" => "Ano4", "4º" => "Ano4",
    "5" => "Ano5", "quinto" => "Ano5", "5º" => "Ano5",
    "6" => "Ano6", "sexto" => "Ano6", "6º" => "Ano6",
    "7" => "Ano7", "sétimo" => "Ano7", "setimo" => "Ano7", "7º" => "Ano7",
    "8" => "Ano8", "oitavo" => "Ano8", "8º" => "Ano8",
    "9" => "Ano9", "nono" => "Ano9", "9º" => "Ano9",
    "10" => "Ano10", "decimo" => "Ano10", "décimo" => "Ano7", "10º" => "Ano10",
    "11" => "Ano11", "decimo primeiro" => "Ano11", "décimo primeiro" => "Ano11", "11º" => "Ano11",
    "12" => "Ano12", "decimo segundo" => "Ano12", "décimo segundo" => "Ano12", "12º" => "Ano12"
  }

  @categorias %{
    "video" => "Video", "vídeo" => "Video",
    "livro" => "Book", "book" => "Book",
    "jogo" => "Game", "game" => "Game", "games" => "Game"
  }

  def parse(query) when is_binary(query) and query != "" do
    words = query |> String.downcase() |> String.split(~r/\s+/)

    anos = extract_anos(words)
    categorias = extract_categorias(words)
    # Conceitos e disciplinas vêm directamente da BD
    {conceitos, disciplinas} = extract_from_db(words)

    texto_livre =
      if anos == [] and categorias == [] and conceitos == [] and disciplinas == [] do
        query
      else
        ""
      end

    {:ok, %{
      "anos" => anos,
      "conceitos" => conceitos,
      "disciplinas" => disciplinas,
      "categorias" => categorias,
      "texto_livre" => texto_livre
    }}
  end

  def parse(_), do: {:ok, %{"anos" => [], "conceitos" => [], "disciplinas" => [], "categorias" => [], "texto_livre" => ""}}

  defp extract_anos(words) do
    # Detecta padrões como "ano 3", "3 ano", "3º ano", "terceiro ano"
    words
    |> Enum.with_index()
    |> Enum.flat_map(fn {word, idx} ->
      cond do
        # "ano X" — palavra seguinte é o número
        word == "ano" ->
          next = Enum.at(words, idx + 1, "")
          case Map.get(@anos, next) do
            nil -> []
            ano -> [ano]
          end

        # "X ano" ou "Xº ano" — palavra anterior era número
        word == "ano" -> []

        # palavra sozinha que é número ou ordinal
        Map.has_key?(@anos, word) ->
          # verifica se a palavra anterior ou seguinte é "ano"
          prev = Enum.at(words, idx - 1, "")
          next = Enum.at(words, idx + 1, "")
          if prev == "ano" or next == "ano" do
            [Map.get(@anos, word)]
          else
            []
          end

        true -> []
      end
    end)
    |> Enum.uniq()
  end

  defp extract_categorias(words) do
    words
    |> Enum.flat_map(&[Map.get(@categorias, &1)])
    |> Enum.reject(&is_nil/1)
    |> Enum.uniq()
  end

  defp extract_from_db(words) do
    # Busca conceitos e disciplinas da BD e compara com as palavras da query
    query_text = Enum.join(words, " ")

    conceitos =
      Lrdock4ct.Ontology.list_concepts()
      |> Enum.filter(fn c ->
        String.contains?(query_text, String.downcase(c.nome))
      end)
      |> Enum.map(& &1.nome)

    disciplinas =
      Lrdock4ct.Ontology.list_disciplina()
      |> Enum.filter(fn d ->
        String.contains?(query_text, String.downcase(d.nome))
      end)
      |> Enum.map(& &1.nome)

    {conceitos, disciplinas}
  end
end
