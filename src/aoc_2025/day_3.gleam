import gleam/int
import gleam/io
import gleam/list
import gleam/order
import gleam/result
import gleam/string

pub fn parse(input: String) {
  let batteries = string.trim(input) |> string.split("\n")

  batteries
}

fn calculate_joltage(battery: String) -> Int {
  let digits = string.split(battery, "")

  let parsed = list.map(digits, int.parse)

  let values = result.values(parsed)

  let largest_pair = find_largest_combination(values, 12)

  let assert Ok(joltage) = largest_pair

  joltage
}

pub fn find_largest_combination(
  digits: List(Int),
  length: Int,
) -> Result(Int, Nil) {
  case length > list.length(digits) {
    True -> Error(Nil)
    False -> Ok(find_largest_greedy(digits, length))
  }
}

fn find_largest_greedy(digits: List(Int), length: Int) -> Int {
  find_largest_greedy_loop(digits, length, 0)
}

fn find_largest_greedy_loop(digits: List(Int), remaining: Int, acc: Int) -> Int {
  case remaining {
    0 -> acc
    _ -> {
      // We need to leave enough digits for the remaining picks
      let digits_to_consider = list.length(digits) - remaining + 1
      let candidates = list.take(digits, digits_to_consider)

      // Find the largest digit and its position
      let #(best_index, best_digit) = find_max_with_index(candidates)

      // Continue with digits after the chosen one
      let remaining_digits = list.drop(digits, best_index + 1)
      let new_acc = acc * 10 + best_digit

      find_largest_greedy_loop(remaining_digits, remaining - 1, new_acc)
    }
  }
}

fn find_max_with_index(digits: List(Int)) -> #(Int, Int) {
  digits
  |> list.index_map(fn(digit, index) { #(index, digit) })
  |> list.fold(#(0, 0), fn(best, current) {
    let #(_, best_digit) = best
    let #(_, current_digit) = current
    case current_digit > best_digit {
      True -> current
      False -> best
    }
  })
}

fn is_in_original_order(indexed_digits: List(#(Int, Int))) -> Bool {
  let indices = list.map(indexed_digits, fn(pair) { pair.0 })

  // Check if indices are strictly ascending
  indices == list.sort(indices, int.compare)
}

fn combine_as_number(indexed_digits: List(#(Int, Int))) -> Int {
  indexed_digits
  |> list.map(fn(pair) { pair.1 })
  |> list.fold(0, fn(acc, digit) { acc * 10 + digit })
}

pub fn pt_1(input: List(String)) {
  let result =
    list.fold(input, 0, fn(total, battery) {
      let joltage = calculate_joltage(battery)
      let new_total = total + joltage
      io.println("Running total: " <> int.to_string(new_total))
      new_total
    })

  result
}

pub fn pt_2(input: List(String)) {
  list.fold(input, 0, fn(total, battery) {
    let joltage = calculate_joltage(battery)
    let new_total = total + joltage
    new_total
  })
}
