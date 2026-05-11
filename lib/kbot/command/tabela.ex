defmodule Kbot.Command.Tabela do
  def handle(msg) do
    content = String.downcase(msg.content)

    cond do
      String.contains?(content, "ing") ->
        buscar_tabela("4328", "2025-2026", "PREMIER LEAGUE 🏴󠁧󠁢󠁥󠁮󠁧󠁿")

      String.contains?(content, "esp") or String.contains?(content, "espanha") ->
        buscar_tabela("4335", "2025-2026", "LA LIGA 🇪🇸")

      String.contains?(content, "ita") or String.contains?(content, "italia") ->
        buscar_tabela("4332", "2025-2026", "SERIE A 🇮🇹")

      true ->
        "Escolha a tabela 25/26: `!tabela ing`, `!tabela esp` ou `!tabela ita`"
    end
  end

  defp buscar_tabela(liga_id, temporada, nome_liga) do
    url = "https://www.thesportsdb.com/api/v1/json/3/lookuptable.php?l=#{liga_id}&s=#{temporada}"
    headers = [{"User-Agent", "Mozilla/5.0"}]

    case HTTPoison.get(url, headers) do
      {:ok, %{status_code: 200, body: body}} ->
        case Jason.decode(body) do
          {:ok, %{"table" => table}} when is_list(table) ->
            header = "#  | TIME            | PTS | PJ | V  | SG\n"
            separator = "---|-----------------|-----|----|----|----\n"

            linhas =
              table
              |> Enum.take(5)
              |> Enum.map(fn t ->
                rank = String.pad_trailing("#{t["intRank"] || ""}", 2)
                nome = String.slice("#{t["strTeam"] || "S/N"}", 0, 15) |> String.pad_trailing(15)
                pts  = String.pad_trailing("#{t["intPoints"] || "0"}", 3)
                pj   = String.pad_trailing("#{t["intPlayed"] || "0"}", 2)
                v    = String.pad_trailing("#{t["intWin"] || "0"}", 2)
                sg   = String.pad_trailing("#{t["intGoalDifference"] || "0"}", 2)

                "#{rank} | #{nome} | #{pts} | #{pj} | #{v} | #{sg}"
              end)
              |> Enum.join("\n")

            "**🏆 #{nome_liga} - TEMPORADA 25/26**\n```ml\n#{header}#{separator}#{linhas}\n```"

          _ ->
            "Ainda não há dados disponíveis para a temporada 25/26 nesta liga. Tente novamente em breve."
        end
      _ -> "Erro ao conectar com o servidor de esportes."
    end
  end
end
