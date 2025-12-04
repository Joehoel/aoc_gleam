import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/string

type Input =
  #(List(Int), List(Int))

pub fn parse(input: String) -> Input {
  input
  |> string.split("\n")
  |> list.map(fn(line) {
    line
    |> string.trim
    |> string.split("   ")
    |> list.map(int.parse)
    |> result.values
  })
  |> list.filter_map(fn(row) {
    case row {
      [a, b] -> Ok(#(a, b))
      _ -> Error(Nil)
    }
  })
  |> list.unzip
}

pub fn pt_1(input: Input) {
  let #(left, right) = #(
    list.sort(input.0, int.compare),
    list.sort(input.1, int.compare),
  )

  // Get the diffs of both columns
  list.zip(left, right)
  |> list.map(fn(pair) { int.absolute_value(pair.0 - pair.1) })
  // Get sum of the diffs
  |> list.fold(0, fn(acc, val) { acc + val })
}

pub fn pt_2(input: Input) {
  io.println(string.inspect(input))
}
