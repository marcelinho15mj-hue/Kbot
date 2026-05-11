defmodule Kbot.Command.Server do
  alias Nostrum.Struct.Guild

  def handle(msg) do
    case Nostrum.Cache.GuildCache.get(msg.guild_id) do
      {:ok, %Guild{name: name, member_count: count}} ->
        "Este servidor se chama **#{name}** e tem **#{count}** membros!"

      _ ->
        "Não consegui obter as informações do servidor."
    end
  end
end
