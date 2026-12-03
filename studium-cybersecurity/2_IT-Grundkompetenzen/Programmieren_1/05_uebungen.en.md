# Original Practice Exercises: Programming 1

Try to solve the exercises yourself first. Compare your work with the example answers afterwards. The tasks and examples were written specifically for these notes.

## 1. Print numbers

Print the numbers 1 through 5 using a loop.

```python
for number in range(1, 6):
    print(number)
```

Important: The upper bound of `range()` is exclusive.

## 2. Calculate a sum

Calculate the sum of the numbers from 1 through 100.

```python
total = 0
for number in range(1, 101):
    total += number
print(total)  # 5050
```

## 3. Filter even numbers

Create a new list containing only the even numbers from an existing list.

```python
numbers = [3, 8, 11, 14, 20, 21]
evens = [number for number in numbers if number % 2 == 0]
print(evens)  # [8, 14, 20]
```

The modulo operator `%` returns the remainder after division. If `number % 2 == 0`, the number is even.

## 4. Function with a return value

Write a function that squares a number.

```python
def square(number):
    return number ** 2

print(square(6))  # 36
```

## 5. Prime number check

A prime number is an integer greater than 1 that is divisible without a remainder only by 1 and itself.

```python
def is_prime(n):
    if n < 2:
        return False

    divisor = 2
    while divisor * divisor <= n:
        if n % divisor == 0:
            return False
        divisor += 1

    return True

for test_value in [1, 2, 3, 4, 17, 21]:
    print(test_value, is_prime(test_value))
```

It is sufficient to check possible divisors up to the square root: if one factor is greater than the square root, the other factor must be smaller.

## 6. Calculate a factorial

The factorial of `n` is the product of the integers from 1 through `n`. By definition, `0! = 1`.

```python
def factorial(n):
    if n < 0:
        raise ValueError("n must not be negative")

    result = 1
    for number in range(2, n + 1):
        result *= number

    return result

print(factorial(5))  # 120
print(factorial(0))  # 1
```

`result *= number` is shorthand for `result = result * number`.

## 7. Read a file line by line

```python
try:
    with open("notes.txt", "r", encoding="utf-8") as file:
        for line in file:
            print(line.strip())
except FileNotFoundError:
    print("File not found.")
```

Explain why `with open` and `except FileNotFoundError` are useful here.

## 8. Understand recursion

Explain the base case and recursive step in your own words. Then trace the calls made by `sum_to(4)` in [Strings, Recursion, and Charts](04_strings_rekursion_und_diagramme.en.md).

## Self-check

- [ ] I can explain what a loop variable is.
- [ ] I can read `range(start, stop)` correctly.
- [ ] I can calculate a sum using `total += number`.
- [ ] I know the difference between `print` and `return`.
- [ ] I can iterate over and filter a list.
- [ ] I can read a file using `with open`.
- [ ] I can handle a specific error deliberately.
- [ ] I can identify the base case in recursion.
