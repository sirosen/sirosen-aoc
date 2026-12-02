#include <stdio.h>

/*
 * now we need to read the whole input and make the longest
 * possible set of moves
 * the order is therefore...
 * - all 'r's, then all 'v's, then all 'b's, etc
 *
 * so convert the program to
 * - count each letter, in order
 * - for each letter, if count > 0
 *   - move once
 *   - add 6 * (count - 1)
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
int dist(int cur, int next) {
  if (next > cur) {
    return next - cur;
  } else {
    return 6 - (cur - next);
  }
}

int main() {
  printf("Give me the input: ");

  int c;
  int value;
  //                r  o  y  g  b  v
  int counters[] = {0, 0, 0, 0, 0, 0};
  
  while ((c = getchar()) != EOF && c != '\n') {
    value = convert(c);
    if (value == -1) {
      printf("got a bad value: %c\n", c);
      return 1;
    }
    counters[value]++;
  }

  int current_position = 0;
  int distance = 0;

  int order[] = {0, 5, 4, 3, 2, 1};
  for (int i = 0; i < 6; i++) {
    int target = order[i];
    if (counters[target] == 0) continue;
    distance += dist(current_position, target) + 6 * (counters[target] - 1);
    current_position = target;
  }

  printf("moved %d units\n", distance);

  return 0;
}
