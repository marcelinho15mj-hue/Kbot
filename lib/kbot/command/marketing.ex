defmodule Kbot.Command.Marketing do
  def handle(msg) do
    partes = String.split(msg.content, " ")

    case partes do
      ["!roi", investimento_str, receita_str] ->
        calcular_roi(investimento_str, receita_str)

      _ ->
        "❌ Use: `!roi [investimento] [receita]`\nExemplo: `!roi 500 2500`"
    end
  end

  defp calcular_roi(inv_str, rec_str) do
    with {inv, _} <- Float.parse(inv_str),
         {rec, _} <- Float.parse(rec_str) do

      roi = ((rec - inv) / inv) * 100
      lucro = rec - inv

      formatar_tabela(inv, rec, lucro, roi)
    else
      :error -> "❌ Certifique-se de usar apenas números. Ex: `!roi 1000 3500`"
    end
  end

  defp formatar_tabela(inv, rec, lucro, roi) do
    status = if roi > 0, do: "LUCRO 🟢", else: "PREJUÍZO 🔴"

    header = " INV. (R$)  | REC. (R$)  | LUCRO (R$) | ROI (%)\n"
    separator = "------------|------------|------------|-----------\n"

    i = :erlang.float_to_binary(inv * 1.0, [decimals: 2]) |> String.pad_leading(10)
    r = :erlang.float_to_binary(rec * 1.0, [decimals: 2]) |> String.pad_leading(10)
    l = :erlang.float_to_binary(lucro * 1.0, [decimals: 2]) |> String.pad_leading(10)
    p = :erlang.float_to_binary(roi * 1.0, [decimals: 2]) |> String.pad_leading(8)

    "**📊 ANÁLISE DE RESULTADO - #{status}**\n```ml\n#{header}#{separator}#{i} | #{r} | #{l} | #{p}%\n```"
  end
end
