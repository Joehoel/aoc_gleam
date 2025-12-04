import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/string

pub fn parse(input: String) {
  input
  |> string.split("\n")
  |> list.map(fn(rotation) {
    let direction = string.slice(rotation, at_index: 0, length: 1)
    let amount =
      string.slice(rotation, at_index: 1, length: string.length(rotation) - 1)
      |> int.parse
      |> result.unwrap(or: 0)

    #(direction, amount)
  })
}

pub fn pt_1(rotations: List(#(String, Int))) {
  let res =
    list.fold(rotations, #(50, 0), fn(acc, rotation) {
      let current_dial = acc.0
      let zero_count = acc.1
      let direction = rotation.0

      let new = case direction {
        "L" -> current_dial - rotation.1
        "R" -> current_dial + rotation.1
        _ -> current_dial
      }

      // Handle wrapping: keep dial in range [0, 99]
      let mod = new % 100
      let wrapped = case mod < 0 {
        True -> mod + 100
        False -> mod
      }

      // Count if we landed on 0
      let new_count = case wrapped {
        0 -> zero_count + 1
        _ -> zero_count
      }

      #(wrapped, new_count)
    })

  res.1
}

pub fn pt_2(rotations: List(#(String, Int))) {
  let result =
    list.fold(rotations, #(50, 0), fn(acc, rotation) {
      let current = acc.0
      let count = acc.1
      let direction = rotation.0
      let amount = rotation.1

      let new_pos = case direction {
        "L" -> current - amount
        "R" -> current + amount
        _ -> current
      }

      let wrapped = wrap_position(new_pos)

      // Count all zeros crossed during this rotation (includes final position)
      let zeros_crossed = count_zeros_crossed(current, direction, amount)

      #(wrapped, count + zeros_crossed)
    })

  result.1
}

fn floor_div(n: Int, d: Int) -> Int {
  case n < 0 {
    True -> { n + 1 } / d - 1
    False -> n / d
  }
}

fn wrap_position(pos: Int) -> Int {
  let mod = pos % 100
  case mod < 0 {
    True -> mod + 100
    False -> mod
  }
}

fn count_zeros_crossed(current: Int, direction: String, amount: Int) -> Int {
  case direction {
    "R" -> {
      // Count multiples of 100 in range (current, current+amount]
      // Formula: floor(end/100) - floor(start/100)
      floor_div(current + amount, 100) - floor_div(current, 100)
    }
    "L" -> {
      // Count multiples of 100 in range [current-amount, current)
      // Formula: floor(end/100) - floor((start-1)/100)
      // We map the exclusive upper bound `current` to inclusive `current-1`
      let start = current - amount
      let end = current - 1
      floor_div(end, 100) - floor_div(start - 1, 100)
    }
    _ -> 0
  }
}
