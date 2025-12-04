import gleam/int
import gleam/list
import gleam/string

type Report =
  List(Int)

fn is_safe(report: Report) -> Bool {
  let diffs =
    report
    |> list.window_by_2
    |> list.map(fn(pair) { pair.0 - pair.1 })

  let all_increasing = list.all(diffs, fn(d) { d >= 1 && d <= 3 })
  let all_decreasing = list.all(diffs, fn(d) { d >= -3 && d <= -1 })

  all_increasing || all_decreasing
}

fn is_safe_dampener(report: Report) -> Bool {
  case is_safe(report) {
    True -> True
    False -> {
      let indices = list.range(0, list.length(report) - 1)
      list.any(indices, fn(index) {
        let modified = remove_at(report, index)
        is_safe(modified)
      })
    }
  }
}

fn remove_at(report: Report, index: Int) -> Report {
  report
  // Map over the report and return a tuple with the index of the item as the first item
  |> list.index_map(fn(level, i) { #(i, level) })
  // Return all values except the one where the index is equal to the given index
  |> list.filter(fn(pair) { pair.0 != index })
  // Return the actual value and discard the index
  |> list.map(fn(pair) { pair.1 })
}

fn lines(string: String) -> List(String) {
  string.split(string, "\n")
}

pub fn pt_1(input: String) {
  let reports =
    lines(input)
    |> list.map(string.trim)
    |> list.filter(fn(line) { line != "" })
    |> list.map(fn(line) {
      line |> string.split(" ") |> list.filter_map(int.parse)
    })

  reports
  |> list.filter(is_safe)
  |> list.length
}

pub fn pt_2(input: String) {
  let reports =
    lines(input)
    |> list.map(string.trim)
    |> list.filter(fn(line) { line != "" })
    |> list.map(fn(line) {
      line |> string.split(" ") |> list.filter_map(int.parse)
    })

  reports
  |> list.filter(is_safe_dampener)
  |> list.length
}
