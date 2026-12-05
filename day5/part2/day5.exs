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

  def safe_press(v, b) do
    new = press(v, b)
    if new > 9999, do: v, else: new
  end
  
  def step(seen, buttons) do
    seen
    |> Enum.flat_map(fn v -> Enum.map(buttons, fn b -> Day5.safe_press(v, b) end) end)
    |> MapSet.new()
    |> MapSet.union(seen)
  end

  def grow(seen, buttons) do
    prev = MapSet.size(seen)
    seen = step(seen, buttons)
    if MapSet.size(seen) == prev, do: seen, else: grow(seen, buttons)
  end
end

buttons = 
  File.read!("input.txt") 
  |> String.trim()
  |> String.split()
  |> Enum.map(fn s -> String.trim_leading(s, "[") |> String.trim_trailing("]") end)

Day5.grow(MapSet.new([0]), buttons)
|> Enum.sum()
|> IO.puts()
