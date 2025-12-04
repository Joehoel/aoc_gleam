import gleam/dict.{type Dict}
import gleam/list
import gleam/set.{type Set}
import gleam/string

pub fn parse(input: String) {
  string.trim(input)
  |> string.split("\n")
  |> list.map(fn(line) { string.split(line, "") })

  input
}

fn parse_grid(input: String) -> Set(#(Int, Int)) {
  input
  |> string.trim
  |> string.split("\n")
  |> list.index_map(fn(row, r) {
    row
    |> string.to_graphemes
    |> list.index_map(fn(char, c) {
      case char {
        "@" -> Ok(#(r, c))
        _ -> Error(Nil)
      }
    })
    |> list.filter_map(fn(x) { x })
  })
  |> list.flatten
  |> set.from_list
}

fn is_accessible(grid: Set(#(Int, Int)), pos: #(Int, Int)) -> Bool {
  let #(r, c) = pos

  let directions = [
    #(-1, -1),
    #(-1, 0),
    #(-1, 1),
    #(0, -1),
    #(0, 1),
    #(1, -1),
    #(1, 0),
    #(1, 1),
  ]

  let adjacent_count =
    directions
    |> list.map(fn(dir) {
      let #(dr, dc) = dir
      #(r + dr, c + dc)
    })
    |> list.filter(fn(neighbor) { set.contains(grid, neighbor) })
    |> list.length

  adjacent_count < 4
}

fn remove_all(grid: Set(#(Int, Int)), total_removed: Int) -> Int {
  // Find all currently accessible rolls
  let accessible =
    grid
    |> set.to_list
    |> list.filter(fn(pos) { is_accessible(grid, pos) })
    |> set.from_list

  let removed_count = set.size(accessible)

  case removed_count {
    // No more accessible rolls, we're done
    0 -> total_removed

    // Remove accessible rolls and continue
    _ -> {
      let new_grid = set.difference(grid, accessible)
      remove_all(new_grid, total_removed + removed_count)
    }
  }
}

pub fn pt_1(input: String) {
  let grid = parse_grid(input)

  grid
  |> set.to_list
  |> list.filter(fn(pos) { is_accessible(grid, pos) })
  |> list.length
}

pub fn pt_2(input: String) {
  let grid = parse_grid(input)

  let total_removed = remove_all(grid, 0)

  total_removed
}
