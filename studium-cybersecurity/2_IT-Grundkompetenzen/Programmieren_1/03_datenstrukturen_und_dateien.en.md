# Lists, Tuples, Files, and Error Handling

## Lists

A list is ordered and mutable.

```python
values = [12, 7, 19, 4]
print(values[0])   # 12
print(values[-1])  # 4
values.append(15)
```

Indexes start at 0. `-1` refers to the last item. `append()` adds an item to the end.

### Iterating over lists

```python
values = [12, 7, 19, 4]
total = 0
for value in values:
    total += value
print(total)  # 42
```

### Slicing

```python
letters = ["a", "b", "c", "d", "e"]
print(letters[1:4])  # ['b', 'c', 'd']
print(letters[:2])   # ['a', 'b']
print(letters[::2])  # ['a', 'c', 'e']
```

The end of a slice is exclusive. Common operations include `len(list)`, `append(x)`, `remove(x)`, `pop()`, `x in list`, and `sum(list)` for numeric items.

Removing items while iterating over a list can cause values to be skipped. It is often safer to create a new filtered list.

## List comprehensions

```python
numbers = [1, 2, 3, 4, 5]
squares = [number * number for number in numbers]
evens = [number for number in numbers if number % 2 == 0]
```

The first line creates `[1, 4, 9, 16, 25]`. The second creates `[2, 4]`. For complicated logic, a regular loop is often easier to read.

## Tuples

A tuple is ordered, but its elements cannot be directly replaced or extended.

```python
coordinate = (10, 20)
x, y = coordinate
print(x, y)
```

Tuples are useful for treating related values as a single unit. A one-item tuple requires a comma: `single_value = (5,)`.

## Writing files

```python
with open("notes.txt", "w", encoding="utf-8") as file:
    file.write("First note\\n")
    file.write("Second note\\n")
```

`with open(...)` closes the file automatically after the block. Warning: mode `"w"` creates a file or overwrites existing content.

## Reading files

```python
with open("notes.txt", "r", encoding="utf-8") as file:
    for line in file:
        print(line.strip())
```

Processing a file line by line is useful when the file is large or each line must be handled separately.

## Handling exceptions

```python
try:
    with open("notes.txt", "r", encoding="utf-8") as file:
        content = file.read()
except FileNotFoundError:
    print("The file was not found.")
```

When converting text input to a number, `int()` can raise a `ValueError`:

```python
input_value = input("Please enter an integer: ")
try:
    number = int(input_value)
except ValueError:
    print("Not a valid integer.")
else:
    print(f"You entered {number}.")
```

Catch specific errors whenever possible. A blanket `except:` can hide real programming errors.

## Key takeaways

- Lists are mutable. Tuples are useful for immutable groupings.
- Indexes start at 0. Negative indexes count from the end.
- `with open` helps close files correctly.
- `"w"` overwrites existing content.
- Handle errors deliberately instead of silently swallowing them.
