defmodule Kbot.Command.Cep do

  def handle(msg) do
    list = msg.content |> String.trim() |> String.split(" ")
    case list do
      ["!cep"] -> "Use o comando cep da seguinte forma: !cep <número>"
      ["!cep", number] -> get_cep_response(number)
      _ -> "Comando inválido, use: !cep <número>"
    end
  end

  defp get_cep_response(number) do
    IO.inspect(number)
    {:ok, response} = HTTPoison.get("https://viacep.com.br/ws/#{number}/json/")
    cond do
      String.contains?(response.body, "erro") or response.status_code == 400 ->
        "O cep informado é inválido, tente novamente."
      true ->
        {:ok, json} = Jason.decode(response.body)
        "#{json["logradouro"]}, #{json["bairro"]}, #{json["localidade"]}, #{json["estado"]} (#{json["uf"]})"
    end
  end

end
