defmodule Kbot.Command.Dog do
  def handle(msg) do
    if msg.content == "!dog" do
      {:ok, response} = HTTPoison.get("https://dog.ceo/api/breeds/image/random")
      {:ok, json} = Jason.decode(response.body)
      json["message"]
    else
      "Comando inválido, use: !dog"
    end
  end
end
