# Loops and Repetition

Loops execute a block of code multiple times without requiring the code to be written repeatedly.

## `for` and `range()`

```python
for number in range(1, 4):
    print(number)
```

Output: 1, 2, 3. The loop variable `number` receives the next value on each iteration. `range(1, 4)` starts at 1 but excludes the upper bound 4.

- `range(stop)`: starts at 0 and stops before `stop`.
- `range(start, stop)`: starts at `start` and stops before `stop`.
- `range(start, stop, step)`: uses a step size.

```python
for number in range(2, 10, 2):
    print(number)  # 2, 4, 6, 8
```

## What does “for i in list” mean?

```python
devices = ["Laptop", "Tablet", "Smartphone"]

for device in devices:
    print(device)
```

Python takes each list item in order and places it in the loop variable `device`. A `for` loop is not limited to numbers. The variable may be named `i`, but a descriptive name is often easier to understand.

## Calculating totals: `+=`

```python
total = 0
for number in range(1, 5):
    total += number
print(total)  # 10
```

`total += number` means the same as `total = total + number`. Initialize the starting value before the loop.

| Step | number | total afterwards |
|---:|---:|---:|
| Start |, | 0 |
| 1 | 1 | 1 |
| 2 | 2 | 3 |
| 3 | 3 | 6 |
| 4 | 4 | 10 |

## `while`: as long as a condition is true

```python
attempt = 1
while attempt <= 3:
    print(f"Attempt {attempt}")
    attempt += 1
```

The loop runs while its condition is true. If the condition never changes, an infinite loop may occur.

## Validating input

```python
answer = ""
while answer not in ("yes", "no"):
    answer = input("Please enter yes or no: ").strip().lower()
print(f"Selection: {answer}")
```

The loop repeats the prompt until the input matches an allowed value.

## Nested loops

```python
for row in range(1, 4):
    for column in range(1, 3):
        print(f"Row {row}, column {column}")
```

The inner loop completes every iteration for each iteration of the outer loop. Here, the inner block runs six times in total.

## Common mistakes

- `range(1, 5)` includes 1 through 4, not 5.
- The loop body must be indented.
- A `while` loop needs a way for its condition to eventually become false.
- Initialize `total` before the loop.
- `for element in list` iterates directly over items. Use `range(len(list))` only when indexes are actually needed.

## Key takeaways

- `for`: for each item in a sequence.
- `while`: while a condition is true.
- The end of `range` is exclusive.
- `+=` adds to the current value.
