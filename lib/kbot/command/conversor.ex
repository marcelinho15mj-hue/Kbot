defmodule Kbot.Command.Conversor do
  # API gratuita para conversão simples
  @api_url "https://api.exchangerate-api.com/v4/latest/"

  def handle(msg) do
    partes = String.split(msg.content, " ")

    case partes do
      ["!conv", valor_str, de, para] ->
        processar_conversao(valor_str, String.upcase(de), String.upcase(para))

      _ ->
        "❌ Formato inválido! Use: `!conv [valor] [moeda_origem] [moeda_destino]`\nExemplo: `!conv 100 USD BRL`"
    end
  end

  defp processar_conversao(valor_str, de, para) do
    case Float.parse(valor_str) do
      {valor, _} ->
        buscar_taxa_e_converter(valor, de, para)
      :error ->
        "❌ O valor `#{valor_str}` não parece um número válido."
    end
  end

  defp buscar_taxa_e_converter(valor, de, para) do
    url = "#{@api_url}#{de}"

    case HTTPoison.get(url) do
      {:ok, %{status_code: 200, body: body}} ->
        dados = Jason.decode!(body)
        taxas = dados["rates"]

        if Map.has_key?(taxas, para) do
          taxa = taxas[para]
          resultado = valor * taxa

          formatar_resultado(valor, de, para, resultado, taxa)
        else
          "❌ Moeda de destino `#{para}` não encontrada."
        end

      {:ok, %{status_code: 404}} -> "❌ Moeda de origem `#{de}` não suportada."
      _ -> "❌ Erro ao conectar com o serviço de câmbio."
    end
  end

  defp formatar_resultado(v, de, para, res, taxa) do
    header = " DE (#{de})    | PARA (#{para})  | TAXA\n"
    separator = "------------|------------|-----------\n"

    v_formatado = :erlang.float_to_binary(v * 1.0, [decimals: 2]) |> String.pad_leading(10)
    res_formatado = :erlang.float_to_binary(res * 1.0, [decimals: 2]) |> String.pad_leading(10)
    taxa_formatada = :erlang.float_to_binary(taxa * 1.0, [decimals: 4]) |> String.pad_leading(9)

    "**💱 CONVERSÃO DE MOEDAS**\n```ml\n#{header}#{separator}#{v_formatado} | #{res_formatado} | #{taxa_formatada}\n```"
  end
end
