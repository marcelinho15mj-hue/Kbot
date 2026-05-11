defmodule Kbot do
  use Nostrum.Consumer

  alias Nostrum.Api.Message
  alias Nostrum.Struct.Embed

  def handle_event({:MESSAGE_CREATE, msg, _ws}) do
    if msg.author.bot, do: :ignore, else: process_message(msg)
  end

  defp process_message(msg) do
    content = String.trim(msg.content)

    cond do
      String.starts_with?(content, "!ping") ->
        my_embed =
          %Embed{}
          |> Embed.put_title("Pong!")
          |> Embed.put_color(123456)
        Message.create(msg.channel_id, embeds: [my_embed])

      String.starts_with?(content, "!ppt") -> Message.create(msg.channel_id, Kbot.Command.Ppt.handle(msg))
      String.starts_with?(content, "!cep") -> Message.create(msg.channel_id, Kbot.Command.Cep.handle(msg))
      String.starts_with?(content, "!dog") -> Message.create(msg.channel_id, Kbot.Command.Dog.handle(msg))
      String.starts_with?(content, "!server") -> Message.create(msg.channel_id, Kbot.Command.Server.handle(msg))
      String.starts_with?(content, "!tabela") -> Message.create(msg.channel_id, Kbot.Command.Tabela.handle(msg))
      String.starts_with?(content, "!cs") -> Message.create(msg.channel_id, Kbot.Command.Cs.handle(msg))
      String.starts_with?(content, "!lembrar") -> Message.create(msg.channel_id, Kbot.Command.Lembrar.handle(msg))
      String.starts_with?(content, "!conv") -> Message.create(msg.channel_id, Kbot.Command.Conversor.handle(msg))
      String.starts_with?(content, "!roi") -> Message.create(msg.channel_id, Kbot.Command.Marketing.handle(msg))
      String.starts_with?(content, "!dolar") -> Message.create(msg.channel_id, Kbot.Command.Cotacao.handle(msg))
      String.starts_with?(content, "!steam") -> Message.create(msg.channel_id, Kbot.Command.Steam.handle(msg))
      true -> :ignore
    end
  end
end
