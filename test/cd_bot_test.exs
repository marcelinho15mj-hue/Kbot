defmodule CDBotTest do
  use ExUnit.Case
  doctest CDBot

  test "greets the world" do
    assert CDBot.hello() == :world
  end
end
