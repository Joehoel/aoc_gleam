import gleam/int
import gleam/io
import gleam/list
import gleam/order
import gleam/string

pub type Range {
  Range(start: Int, end: Int)
}

pub fn parse(input: String) -> List(Range) {
  let pairs = string.split(string.trim(input), ",")

  // Parse ranges
  let ranges =
    list.map(pairs, fn(pair) {
      let trimmed = string.trim(pair)
      let assert Ok(#(start_str, end_str)) = string.split_once(trimmed, "-")
      let assert Ok(start) = int.parse(start_str)
      let assert Ok(end) = int.parse(end_str)
      // Ensure start <= end
      case start <= end {
        True -> Range(start, end)
        False -> Range(end, start)
      }
    })

  // Sort and merge overlapping ranges to prevent double counting
  merge_ranges(ranges)
}

fn merge_ranges(ranges: List(Range)) -> List(Range) {
  // Sort by start time
  let sorted = list.sort(ranges, fn(a, b) { int.compare(a.start, b.start) })

  case sorted {
    [] -> []
    [first, ..rest] -> {
      do_merge(rest, [first])
    }
  }
}

fn do_merge(ranges: List(Range), acc: List(Range)) -> List(Range) {
  case ranges, acc {
    [], _ -> list.reverse(acc)
    [curr, ..rest_ranges], [last, ..rest_acc] -> {
      case curr.start <= last.end + 1 {
        // Overlapping or adjacent
        True -> {
          // Merge them: use min start and max end
          let new_end = int.max(last.end, curr.end)
          let merged = Range(last.start, new_end)
          do_merge(rest_ranges, [merged, ..rest_acc])
        }
        False -> {
          // No overlap, add current to accumulator
          do_merge(rest_ranges, [curr, last, ..rest_acc])
        }
      }
    }
    _, [] -> []
    // Should not happen
  }
}

fn is_invalid_pt2(n: Int) -> Bool {
  let s = int.to_string(n)
  let len = string.length(s)

  // FIX: Single digits (len < 2) cannot have a repeating pattern of at least 2 parts
  case len < 2 {
    True -> False
    False -> {
      // Check patterns. range(1, len/2) covers at least 2 repetitions
      list.range(1, len / 2)
      |> list.any(fn(pattern_len) {
        case len % pattern_len == 0 {
          True -> {
            let pattern = string.slice(s, 0, pattern_len)
            // Verify all chunks match the pattern
            list.range(0, len / pattern_len - 1)
            |> list.all(fn(i) {
              string.slice(s, i * pattern_len, pattern_len) == pattern
            })
          }
          False -> False
        }
      })
    }
  }
}

pub fn find_invalid_ids_pt2(start: Int, end: Int) -> List(Int) {
  list.range(start, end)
  |> list.filter(is_invalid_pt2)
}

pub fn pt_1(ranges: List(Range)) -> Int {
  // Process merged ranges
  list.fold(ranges, 0, fn(total, range) {
    let invalid_sum =
      find_invalid_ids_pt2(range.start, range.end)
      |> int.sum()

    total + invalid_sum
  })
}

pub fn pt_2(ranges: List(Range)) -> Int {
  // Process merged ranges
  list.fold(ranges, 0, fn(total, range) {
    let invalid_sum =
      find_invalid_ids_pt2(range.start, range.end)
      |> int.sum()

    total + invalid_sum
  })
}
