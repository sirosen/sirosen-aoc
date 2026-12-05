#!/bin/bash
#
# doing this one in bash
# no external programs allowed (thank goodness 'echo' is a builtin...)
# wish me luck
set -eo pipefail

data=""
while read -r line; do
  data+="$line"
  # echo "adding line: $line"
done < "${1:-/dev/stdin}"

data_arr=()
data_len=${#data}
for ((i=0; i<data_len; i++)); do
  data_arr[i]="${data:i:1}"
done

mutation_slots=()
for ((i=0; i<data_len; i++)); do
  if [ "${data_arr[$i]}" = "?" ]; then
    mutation_slots+=("$i")
  fi
done

echo "mut slots: ${mutation_slots[@]}"


char_match() {
  local a="$1"
  local b="$2"
  if [[ "$a" == "$b" || "$a" == "?" || "$b" == "?" ]]; then
    return 0
  fi
  return 1
}

str_match() {
  local i
  local a="$1"
  local offset="$2"
  local a_len=${#a}
  for ((i=0; i<a_len; i++)); do
    # if we run off the end of the data without issue, then it's a match
    if [ $((offset + i)) -ge $data_len ]; then
      return 0
    fi

    if ! char_match "${a:i:1}" "${data_arr[i + offset]}"; then
      return 1
    fi
  done
  return 0
}

pattern_matches() {
  local pattern="$1"
  local pattern_len=${#pattern}

  echo "-- testing pattern" >&2
  echo "-- pattern:  $pattern" >&2

  local offset=0
  while [ "$offset" -lt "$data_len" ]; do
    if ! str_match "$pattern" "$offset"; then
      echo "-- fail" >&2
      return 1
    fi
    offset=$((offset + pattern_len))
  done

  echo "-- pass" >&2
  return 0
}

can_produce() {
  local i
  local chunklen="$1"
  # echo "checking if $chunk can produce $line" >&2

  echo "testing a chunk of size $chunklen" >&2
  for ((i=0; i<chunklen; i++)); do
    local cur="${data_arr[i]}"
    # echo "test the $cur in position $i" >&2

    for ((offset=chunklen; offset + i < data_len; offset=offset+chunklen)); do
      local pos=$((offset + i))
      local value="${data_arr[$pos]}"
      # echo "compare against $value in position $pos" >&2
      if [ "$value" = "?" ]; then continue; fi

      if [ "$value" != "$cur" ]; then
        if [ "$cur" = "?" ]; then
          cur="$value"
        else
          return 1
        fi
      fi
    done
  done

  return 0
}

find_cyclic_chunk_offset() {
  local i

  for ((i=1; i<=data_len; i++)); do
    # echo "will examine prefix chunk: $chunk" >&2
    if can_produce "$i"; then
      echo "$i"
      return 0
    fi
  done

  echo "error, no pattern ever found for '$line', should be impossible" >&2
  exit 1
}

total=0
num_lines=${#lines[@]}
echo "-- data:     $data" >&2
soln=$(find_cyclic_chunk_offset)
echo "result: $soln"
