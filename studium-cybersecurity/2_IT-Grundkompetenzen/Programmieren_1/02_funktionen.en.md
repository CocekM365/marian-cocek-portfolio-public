# Functions and Modularization

A function groups code under a name. It makes programs reusable and helps divide tasks into smaller steps.

## Define and call a function

```python
def greeting():
    print("Welcome to Python practice!")

greeting()
```

`def` begins the definition. The indented block belongs to the function. Defining a function does not execute its code. You must call it.

## Parameters and arguments

```python
def greet(name):
    print(f"Hello, {name}!")

greet("Marian")
greet("Alex")
```

`name` is the parameter in the definition. `"Marian"` is an argument passed during a call.

## Return values: `return` and `print`

```python
def add(a, b):
    return a + b

result = add(4, 6)
print(result)  # 10
```

`print()` displays something on the screen. `return` sends a result back to the calling code. The result can be stored and processed further.

```python
def square(number):
    return number * number

print(square(5) + 1)  # 26
```

## Local and global variables

```python
def calculate():
    intermediate = 3 * 4
    return intermediate

print(calculate())  # 12
```

`intermediate` is local and is not directly available outside the function. Global variables can create hard-to-follow dependencies in larger programs. It is often better to pass values as parameters and return results.

## Plan and test functions

A function should ideally perform one clearly defined task.

```python
def celsius_to_fahrenheit(celsius):
    return celsius * 9 / 5 + 32

print(celsius_to_fahrenheit(0))   # 32.0
print(celsius_to_fahrenheit(20))  # 68.0
```

Input, calculation, and output are separated. This makes the calculation reusable in different places.

## Boolean return values

```python
def is_valid_grade(grade):
    return 1 <= grade <= 6

print(is_valid_grade(2))  # True
print(is_valid_grade(8))  # False
```

The function returns `True` or `False`.

## Standard modules and your own modules

```python
import math
print(math.sqrt(81))  # 9.0
```

Your own functions can live in a separate file. If `calculator.py` defines a function named `add`, a file in the same directory can import it like this:

```python
from calculator import add
print(add(10, 5))
```

## Common mistakes

- Defining a function but never calling it.
- Confusing `print` with `return`.
- Not storing or using a return value.
- Trying to use a local variable outside its function.
- Making functions too large instead of dividing them into understandable steps.

## Key takeaways

- Parameters are placeholders. Arguments are the values passed in.
- `return` ends the current function call and returns a value.
- Small functions are easier to understand and test.
