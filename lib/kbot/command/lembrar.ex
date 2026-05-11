defmodule Kbot.Command.Lembrar do
  @arquivo "database.json"

  def handle(msg) do
    content = String.trim(msg.content)

    cond do
      String.starts_with?(content, "!lembrar ") ->
        nota = String.replace(content, "!lembrar ", "")
        salvar_nota(msg.author.username, nota)
        "✅ Entendido, **#{msg.author.username}**! Já anotei aqui."

      content == "!lembrar" ->
        listar_notas(msg.author.username)

      true ->
        "📝 Use `!lembrar [texto]` para salvar algo ou apenas `!lembrar` para ler."
    end
  end

  defp salvar_nota(usuario, texto) do
    dados = ler_arquivo()

    notas_usuario = Map.get(dados, usuario, [])
    novas_notas = [texto | notas_usuario]

    novo_mapa = Map.put(dados, usuario, novas_notas)

    File.write!(@arquivo, Jason.encode!(novo_mapa))
  end

  defp listar_notas(usuario) do
    dados = ler_arquivo()

    case Map.get(dados, usuario) do
      nil -> "📭 Você ainda não tem nada anotado."
      notas ->
        header = " SUAS ANOTAÇÕES SALVAS\n"
        separator = "------------------------------------------\n"

        lista =
          notas
          |> Enum.reverse()
          |> Enum.with_index(1)
          |> Enum.map(fn {n, i} -> "#{i}. #{n}" end)
          |> Enum.join("\n")

        "**📝 BLOCO DE NOTAS - #{String.upcase(usuario)}**\n```ml\n#{header}#{separator}#{lista}\n```"
    end
  end

  defp ler_arquivo do
    if File.exists?(@arquivo) do
      case File.read(@arquivo) do
        {:ok, ""} -> %{}
        {:ok, corpo} -> Jason.decode!(corpo)
        _ -> %{}
      end
    else
      %{}
    end
  end
end
