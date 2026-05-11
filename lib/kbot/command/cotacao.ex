defmodule Kbot.Command.Cotacao do
  @url "https://economia.awesomeapi.com.br/json/last/USD-BRL,EUR-BRL,BTC-BRL"

  def handle(_msg) do
    case HTTPoison.get(@url) do
      {:ok, %{status_code: 200, body: body}} ->
        case Jason.decode(body) do
          {:ok, dados} -> formatar_tabela(dados)
          _ -> "❌ Erro ao processar os dados da cotação."
        end
      _ -> "❌ Erro ao conectar com o servidor de câmbio."
    end
  end

  defp formatar_tabela(dados) do
    usd = dados["USDBRL"]
    eur = dados["EURBRL"]
    btc = dados["BTCBRL"]

    header = " MOEDA       | VALOR (R$) | VARIAÇÃO\n"
    separator = "-------------|------------|-----------\n"

    l1 = formatar_linha("Dólar (USD)", usd)
    l2 = formatar_linha("Euro (EUR) ", eur)
    l3 = formatar_linha("Bitcoin    ", btc)

    "**💵 COTAÇÃO ATUAL (BR)**\n```ml\n#{header}#{separator}#{l1}\n#{l2}\n#{l3}\n```"
  end

  defp formatar_linha(nome, dados) do
    valor = String.slice(dados["bid"], 0, 5) |> String.pad_leading(10)
    var = dados["pctChange"] <> "%" |> String.pad_leading(9)
    "#{nome} | #{valor} | #{var}"
  end
end
