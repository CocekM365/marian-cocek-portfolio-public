# Eigene Übungsaufgaben: Programmieren 1

Versuche zuerst, die Aufgaben selbst zu lösen. Vergleiche erst danach mit den Beispielantworten. Die Aufgaben und Beispiele sind eigens formuliert.

## 1. Zahlen ausgeben

Gib die Zahlen 1 bis 5 mit einer Schleife aus.

```python
for zahl in range(1, 6):
    print(zahl)
```

Wichtig: Die obere Grenze von `range()` ist exklusiv.

## 2. Summe berechnen

Berechne die Summe der Zahlen von 1 bis 100.

```python
summe = 0
for zahl in range(1, 101):
    summe += zahl
print(summe)  # 5050
```

## 3. Gerade Zahlen filtern

Erzeuge aus einer Liste eine neue Liste, die nur gerade Zahlen enthält.

```python
zahlen = [3, 8, 11, 14, 20, 21]
gerade = [zahl for zahl in zahlen if zahl % 2 == 0]
print(gerade)  # [8, 14, 20]
```

Der Modulo-Operator `%` liefert den Divisionsrest. Ist `zahl % 2 == 0`, ist die Zahl gerade.

## 4. Funktion mit Rückgabewert

Schreibe eine Funktion, die eine Zahl quadriert.

```python
def quadrat(zahl):
    return zahl ** 2

print(quadrat(6))  # 36
```

## 5. Primzahlprüfung

Eine Primzahl ist eine ganze Zahl größer als 1, die nur durch 1 und sich selbst ohne Rest teilbar ist.

```python
def ist_primzahl(n):
    if n < 2:
        return False

    teiler = 2
    while teiler * teiler <= n:
        if n % teiler == 0:
            return False
        teiler += 1

    return True

for testwert in [1, 2, 3, 4, 17, 21]:
    print(testwert, ist_primzahl(testwert))
```

Es reicht, mögliche Teiler bis zur Quadratwurzel zu prüfen: Wenn ein Faktor größer als die Quadratwurzel ist, muss der andere Faktor kleiner sein.

## 6. Fakultät berechnen

Die Fakultät von `n` ist das Produkt der ganzen Zahlen von 1 bis `n`. Es gilt `0! = 1`.

```python
def fakultaet(n):
    if n < 0:
        raise ValueError("n darf nicht negativ sein")

    ergebnis = 1
    for zahl in range(2, n + 1):
        ergebnis *= zahl

    return ergebnis

print(fakultaet(5))  # 120
print(fakultaet(0))  # 1
```

`ergebnis *= zahl` ist die Kurzform von `ergebnis = ergebnis * zahl`.

## 7. Datei zeilenweise lesen

```python
try:
    with open("notizen.txt", "r", encoding="utf-8") as datei:
        for zeile in datei:
            print(zeile.strip())
except FileNotFoundError:
    print("Datei nicht gefunden.")
```

Erkläre, warum hier `with open` und `except FileNotFoundError` sinnvoll sind.

## 8. Rekursion verstehen

Erkläre in eigenen Worten den Basisfall und den Rekursionsschritt. Verfolge danach die Aufrufe von `summe_bis(4)` in [Strings, Rekursion und Diagramme](04_strings_rekursion_und_diagramme.md).

## Selbstcheck

- [ ] Ich kann erklären, was eine Laufvariable ist.
- [ ] Ich kann `range(start, stop)` korrekt lesen.
- [ ] Ich kann eine Summe mit `total += zahl` bilden.
- [ ] Ich kenne den Unterschied zwischen `print` und `return`.
- [ ] Ich kann eine Liste iterieren und filtern.
- [ ] Ich kann eine Datei mit `with open` lesen.
- [ ] Ich kann einen Fehler gezielt behandeln.
- [ ] Ich kann den Basisfall einer Rekursion erkennen.
