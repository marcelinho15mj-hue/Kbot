defmodule Kbot.Command.Steam do
  @search_url "https://store.steampowered.com/api/storesearch/?term="
  @detail_url "https://store.steampowered.com/api/appdetails?appids="

  def handle(msg) do
    case String.split(msg.content, " ", parts: 2) do
      ["!steam", nome_jogo] ->
        buscar_pelo_nome(String.trim(nome_jogo))

      _ ->
        "🎮 Use: `!steam [nome do jogo]`\nExemplo: `!steam Counter-Strike`"
    end
  end

  defp buscar_pelo_nome(nome) do
    url = "#{@search_url}#{URI.encode(nome)}&l=portuguese&cc=br"

    case HTTPoison.get(url) do
      {:ok, %{status_code: 200, body: body}} ->
        case Jason.decode!(body) do
          %{"total" => 0} -> "❌ Nenhum jogo encontrado com o nome `#{nome}`."
          %{"items" => [primeiro_resultado | _]} ->
            id_encontrado = to_string(primeiro_resultado["id"])
            buscar_detalhes_finais(id_encontrado)
          _ -> "❌ Erro na busca."
        end
      _ -> "❌ Erro ao conectar com a Steam."
    end
  end

  defp buscar_detalhes_finais(id) do
    url = "#{@detail_url}#{id}&cc=br&l=portuguese"

    case HTTPoison.get(url) do
      {:ok, %{status_code: 200, body: body}} ->
        dados = Jason.decode!(body)
        if dados[id]["success"], do: formatar_resposta(dados[id]["data"]), else: "❌ Erro nos detalhes."
      _ -> "❌ Erro ao buscar preço."
    end
  end

  defp formatar_resposta(jogo) do
    nome = String.slice(jogo["name"], 0, 18) |> String.pad_trailing(18)

    preco = if jogo["is_free"], do: "GRÁTIS", else: get_in(jogo, ["price_overview", "final_formatted"]) || "N/A"
    preco_formatado = String.pad_leading(preco, 10)

    desc_perc = get_in(jogo, ["price_overview", "discount_percent"]) || 0
    desconto = if desc_perc > 0, do: "-#{desc_perc}%", else: "  0%"

    header = " JOGO               | PREÇO (BR) | DESC.\n"
    separator = "--------------------|------------|--------\n"

    "**🕹️ RESULTADO DA BUSCA STEAM**\n```ml\n#{header}#{separator}#{nome} | #{preco_formatado} | #{desconto}\n```"
  end
end
