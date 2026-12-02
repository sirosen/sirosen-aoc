#include <stdio.h>

/*
 * the puzzle input is a program for moves on an infinite tape denoted
 * by colors of the rainbow: roygbvroygbv...
 *
 * we're computing move distances across this tape, so given a current
 * position `r`, `o=1`, `y=2`, etc. And given a position `o`, `r=5`, etc.
 *
 * the puzzle also specifies that a move to the current color is 6, not 0
 */

int convert(char c) {
  switch (c) {
    case 'r': return 0;
    case 'o': return 1;
    case 'y': return 2;
    case 'g': return 3;
    case 'b': return 4;
    case 'v': return 5;
  }
  return -1;
}

int main() {
  printf("Give me the input: ");

  int c;
  int value;
  int current_position = 0;
  int distance = 0;
  while ((c = getchar()) != EOF) {
    if (c == '\n') continue;
    value = convert(c);
    if (value == -1) {
      printf("got a bad value: %c\n", c);
      return 1;
    }
    if (value > current_position) {
      distance += (value - current_position);
    } else { // value <= pos
      distance += 6 - (current_position - value);
    }
    current_position = value;
  }

  printf("moved %d units\n", distance);

  return 0;
}
