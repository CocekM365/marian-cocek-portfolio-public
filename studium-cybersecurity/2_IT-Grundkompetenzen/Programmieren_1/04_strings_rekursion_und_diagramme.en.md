# Strings, Recursion, and Charts

## Working with strings

A string is a sequence of characters. Strings are immutable: methods usually return a new string instead of changing the original directly.

```python
text = "Learn Python"
print(text[0])       # L
print(text[-1])      # n
print(text[0:6])     # Learn
print(text.lower())  # learn python
print(text.upper())  # LEARN PYTHON
```

### Slicing

`text[start:stop:step]` selects characters from `start` up to, but not including, `stop`. The step controls how many characters are skipped.

```python
word = "Security"
print(word[::2])
```

### Checking, searching, and replacing

```python
address = "test@example.org"
print("@" in address)            # True
print(address.endswith(".org"))  # True
print(address.find("@"))         # Position of the character
print(address.replace(".org", ".com"))
```

`find()` returns `-1` if the search text is not present. Basic string checks alone do not fully validate an email address.

## Recursion

A recursive function calls itself. It needs:

1. Base case: a state that can be answered directly.
2. Recursive step: a smaller subproblem that moves closer to the base case.

```python
def sum_to(n):
    if n <= 0:
        return 0
    return n + sum_to(n - 1)

print(sum_to(4))  # 10
```

For `sum_to(4)`, the subproblems are 4, 3, 2, 1, and 0. The base case ends the call chain.

### Common recursion mistakes

- No base case: calls do not terminate meaningfully.
- The problem does not get smaller: the base case is never reached.
- Too many calls: Python limits recursion depth.
- Using recursion unnecessarily when a loop would be simpler.

An iterative alternative:

```python
def sum_to_iterative(n):
    total = 0
    for number in range(1, n + 1):
        total += number
    return total
```

## Visualizing data

The `matplotlib` package can display data as charts. It must be installed in the Python environment being used.

```python
import matplotlib.pyplot as plt

months = ["Jan", "Feb", "Mar"]
tickets = [12, 18, 15]

plt.plot(months, tickets, marker="o")
plt.title("Tickets per month")
plt.xlabel("Month")
plt.ylabel("Count")
plt.grid(True)
plt.show()
```

- Line chart: trends and changes over time.
- Bar chart: comparison between categories.
- Pie chart: parts of a whole, when a small number of categories can be distinguished clearly.

Charts need understandable axes, units, and labels. Choose the chart type to fit the question.

## Combining the topics

A small program can store measurements in a list, process them with a loop, calculate metrics with functions, handle file and input errors, and display the results in a chart.
