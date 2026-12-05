#!/bin/bash
#
# doing this one in bash
# no external programs allowed (thank goodness 'echo' is a builtin...)
# wish me luck
set -eo pipefail

declare -a lines
while read -r line; do
  lines+=("$line")
  echo "adding line: $line"
done < "${1:-/dev/stdin}"

_permutations_helper() {
  local len="$1"
  local segment="$2"
  if [ $len = 0 ]; then
    # echo "generated permutation: $segment" >&2
    echo "$segment"
    return
  fi
  for letter in "r" "o" "y" "g" "b" "v"; do
    _permutations_helper "$((len-1))" "$letter""$segment"
  done
}
permutations() {
  # echo "permutations invoked: $1" >&2
  _permutations_helper "$1" ""
}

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
  local b="$2"
  local len=${#a}
  for ((i=0; i<len; i++)); do
    if ! char_match "${a:i:1}" "${b:i:1}"; then
      return 1
    fi
  done
  return 0
}

concrete_pattern_matches() {
  local pattern="$1"  # wildcards should have been converted before this
  local line="$2"
  # echo "-- building concrete pattern" >&2
  while [ "${#pattern}" -lt "${#line}" ]; do
    pattern+="$pattern"
  done
  pattern=${pattern:0:${#line}}

  # echo "-- line: $line" >&2
  # echo "-- pat: $pattern" >&2
  if str_match "$pattern" "$line"; then
    # echo "-- pass" >&2
    return 0
  else
    # echo "-- fail" >&2
    return 1
  fi
}

can_produce() {
  local i
  local chunk="$1"
  local line="$2"
  # echo "checking if $chunk can produce $line" >&2

  # find the wildcard slots and start filling them in...
  local chunklen="${#chunk}"
  local mutation_slots
  mutation_slots=()
  for ((i=0; i<chunklen; i++)); do
    if [ "${chunk:i:1}" = "?" ]; then
      mutation_slots+=("$i")
    fi
  done

  # if there are none, test the concrete chunk
  if [ "${#mutation_slots}" -eq 0 ]; then
    # echo "checking concrete pattern: $chunk $line" >&2
    if concrete_pattern_matches $chunk $line; then
      return 0
    else
      return 1
    fi
  fi

  # generate all permutations of 'roygbv' of length equal to len of mutation_slots
  # for each permutation, fill it in for the chunk
  # test the resulting chunk
  local perm="$(permutations "${#mutation_slots[@]}")"
  for p in $perm; do
    concrete_pattern="$chunk"
    for ((i=0; i<${#mutation_slots[@]}; i++)); do
      local key=${mutation_slots[i]}
      chunk="${chunk:0:key}${p:i:1}${chunk:((key+1))}"
    done
    # echo "testing chunk: $chunk" >&2
    if concrete_pattern_matches "$chunk" "$line"; then
      return 0
    fi
  done

  return 1
}

find_cyclic_chunk_offset() {
  local i
  local line="$1"
  local len=${#line}

  # echo "testing $line" >&2

  for ((i=1; i<=len; i++)); do
    local chunk=${line:0:i}
    # echo "will examine prefix chunk: $chunk" >&2
    if can_produce "$chunk" "$line"; then
      echo "$i"
      return 0
    fi
  done

  echo "error, no pattern ever found for '$line', should be impossible" >&2
  exit 1
}

total=0
num_lines=${#lines[@]}
echo "num lines: $num_lines"
# echo "lines: ${lines[@]}"
for ((i=0; i<num_lines; i++)); do
  soln=$(find_cyclic_chunk_offset "${lines[i]}")
  echo "solved line '${lines[i]}': $soln"
  total=$((total + soln))
done
echo "total: $total"
