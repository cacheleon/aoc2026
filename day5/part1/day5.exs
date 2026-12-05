defmodule Day5 do
  def press(v, "oct"), do: v |> Integer.to_string(8) |> String.to_integer()
  def press(v, "bksp"), do: div(v, 10)
  def press(v, "*" <> n), do: v * String.to_integer(n)
  def press(v, "/" <> n), do: div(v, String.to_integer(n))

  def press(v, b) do
    case String.split(b, "->") do
      [from, to] -> Integer.to_string(v) |> String.replace(from, to) |> String.to_integer()
      [digits] -> if v == 0, do: String.to_integer(digits), else: Integer.to_string(v) <> digits |> String.to_integer()
    end
  end
end

buttons = 
  File.read!("input.txt") 
  |> String.trim()
  |> String.split()
  |> Enum.map(fn s -> String.trim_leading(s, "[") |> String.trim_trailing("]") end)
  # |> IO.inspect() IO.puts je pretty cout

Enum.reduce(1..3, MapSet.new([0]), fn _, seen ->
  seen
  |> Enum.flat_map(fn v -> Enum.map(buttons, fn b -> Day5.press(v, b) end) end)
  |> MapSet.new()
  |> MapSet.union(seen)
end)
|> Enum.sum()
|> IO.puts()
