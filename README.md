# Kbot

## Aluno

* Marcelo Kalsovik Junior - 2413541

## Descrição

O Kbot é um assistente multifuncional desenvolvido em Elixir, utilizando a biblioteca Nostrum. Criado com foco em performance e escalabilidade (aproveitando o poder da BEAM), o bot integra diversas APIs externas para entregar dados em tempo real com uma interface técnica e organizada

## Funcionalidades

🎮 Gaming & Esports:

!cs camp e !cs partidas: Monitoramento de torneios e jogos de CS2 (Tier S/A) via PandaScore API.

!steam [nome]: Busca detalhada de preços e descontos na loja da Valve.

📊 Finanças & Gestão:

!dolar: Cotação instantânea de moedas (USD, EUR, BTC) em relação ao Real.

!conv [valor] [de] [para]: Conversor de câmbio dinâmico com processamento de múltiplos argumentos.

!roi [investimento] [receita]: Calculadora técnica de Retorno Sobre Investimento para campanhas de marketing.

📝 Utilidades & Conhecimento:

!lembrar [texto]: Sistema de persistência local utilizando JSON, permitindo salvar e listar notas pessoais.

!wiki [termo]: Resumos automáticos extraídos diretamente da Wikipedia.

!clima [cidade]: Dados meteorológicos precisos via OpenWeatherMap.

🖥️ Hardware & Dev:

!setup [item]: Analisador de hardware com dicas de ergonomia e performance.

## Como executar

Certifique-se de ter o Erlang/Elixir instalado.

Clone o repositório e configure seu token em config/config.exs.

Execute mix deps.get para instalar as dependências.

Inicie o bot com mix run --no-halt