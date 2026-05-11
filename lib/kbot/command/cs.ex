defmodule Kbot.Command.Cs do
  @token "Seu_Token_PANDASCORE_TOKEN"

  def handle(msg) do
    content = String.downcase(msg.content)

    cond do
      String.contains?(content, "camp") ->
        buscar_campeonatos()

      String.contains?(content, "partidas") ->
        buscar_partidas()

      true ->
        "🎮 **BOT CS2 PRO**\nUse `!cs camp` para ver torneios Elite ou `!cs partidas` para ver os jogos de hoje."
    end
  end

  defp buscar_campeonatos do
    url = "https://api.pandascore.co/csgo/leagues"
    params = [{"per_page", "50"}]
    fazer_requisicao(url, "🏆 TORNEIOS ELITE (TIER S e A)", :camps, params)
  end

  defp buscar_partidas do
    url = "https://api.pandascore.co/csgo/matches/upcoming"
    params = [{"per_page", "50"}, {"sort", "begin_at"}]
    fazer_requisicao(url, "🔫 PRÓXIMOS JOGOS (TIER S e A)", :partidas, params)
  end

  defp fazer_requisicao(url, titulo, tipo, params) do
    headers = [
      {"Authorization", "Bearer #{@token}"},
      {"Accept", "application/json"}
    ]

    options = [
      params: params,
      hackney: [:idna, ssl: [verify: :verify_none]]
    ]

    case HTTPoison.get(url, headers, options) do
      {:ok, %{status_code: 200, body: body}} ->
        case Jason.decode(body) do
          {:ok, json} ->
            if tipo == :camps, do: formatar_camps(json, titulo), else: formatar_partidas(json, titulo)
          {:error, _} -> "❌ Erro ao processar os dados."
        end

      {:ok, %{status_code: 401}} -> "❌ Erro 401: Token inválido."
      {:ok, %{status_code: code}} -> "❌ A API respondeu com erro #{code}."
      {:error, %{reason: reason}} -> "❌ Falha técnica: #{inspect(reason)}."
    end
  end

  defp formatar_camps(leagues, titulo) do
    header = "TIER | CAMPEONATO         \n"
    separator = "-----|--------------------\n"

    linhas =
      leagues
      |> Enum.filter(fn l -> l["tier"] == "s" or "a" end)
      |> Enum.take(5)
      |> Enum.map(fn l ->
        tier = String.upcase("#{l["tier"]}") |> String.pad_trailing(3)
        nome = String.slice(l["name"], 0, 18) |> String.pad_trailing(18)
        " #{tier} | #{nome}"
      end)
      |> Enum.join("\n")

    if linhas == "", do: "Nenhum torneio Tier S ou A no radar.", else: "**#{titulo}**\n```ml\n#{header}#{separator}#{linhas}```"
  end

  defp formatar_partidas(matches, titulo) do
    header = "DATA  | HORA  | CONFRONTO                | CAMP\n"
    separator = "------|-------|--------------------------|----------\n"

    linhas =
      matches
      |> Enum.filter(fn m -> m["league"]["tier"] == "s" or "a" end)
      |> Enum.take(8)
      |> Enum.map(fn m ->
        {data, hora} = formatar_data_hora_br(m["begin_at"])

        opponents = m["opponents"] || []
        time_a = if opponents != [], do: List.first(opponents)["opponent"]["name"], else: "TBD"
        time_b = if Enum.count(opponents) > 1, do: List.last(opponents)["opponent"]["name"], else: "TBD"

        confronto = "#{String.slice(time_a, 0, 10)} vs #{String.slice(time_b, 0, 10)}" |> String.pad_trailing(24)
        camp = String.slice(m["league"]["name"], 0, 10)

        "#{data} | #{hora} | #{confronto} | #{camp}"
      end)
      |> Enum.join("\n")

    if linhas == "", do: "Sem jogos Tier S ou A agendados.", else: "**#{titulo}**\n```ml\n#{header}#{separator}#{linhas}```"
  end

  defp formatar_data_hora_br(nil), do: {"--/--", "00:00"}
  defp formatar_data_hora_br(iso_date) do
    case String.split(iso_date, "T") do
      [data, tempo] ->
        [_, mes, dia] = String.split(data, "-")
        [h, m, _] = String.split(tempo, ":")
        h_int = String.to_integer(h)
        h_br = if h_int - 3 < 0, do: h_int + 21, else: h_int - 3
        {"#{dia}/#{mes}", "#{String.pad_leading("#{h_br}", 2, "0")}:#{m}"}
      _ -> {"--/--", "00:00"}
    end
  end
end
