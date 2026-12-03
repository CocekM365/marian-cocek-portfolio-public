# Funktionen und Modularisierung

Eine Funktion bündelt Code unter einem Namen. Sie macht Programme wiederverwendbar und hilft, Aufgaben in kleine Schritte aufzuteilen.

## Definieren und aufrufen

```python
def begruessung():
    print("Willkommen zum Python-Training!")

begruessung()
```

`def` leitet die Definition ein. Der eingerückte Block gehört zur Funktion. Die Definition führt den Code noch nicht aus. Dazu ist der Aufruf nötig.

## Parameter und Argumente

```python
def begruesse(name):
    print(f"Hallo, {name}!")

begruesse("Marian")
begruesse("Alex")
```

`name` ist der Parameter in der Definition. `"Marian"` ist ein Argument beim Aufruf.

## Rückgabewerte: return und print

```python
def addiere(a, b):
    return a + b

ergebnis = addiere(4, 6)
print(ergebnis)  # 10
```

`print()` zeigt etwas auf dem Bildschirm an. `return` gibt ein Ergebnis an den aufrufenden Code zurück. Das Ergebnis kann gespeichert und weiterverarbeitet werden.

```python
def quadrat(zahl):
    return zahl * zahl

print(quadrat(5) + 1)  # 26
```

## Lokale und globale Variablen

```python
def berechne():
    zwischenwert = 3 * 4
    return zwischenwert

print(berechne())  # 12
```

`zwischenwert` ist lokal und außerhalb der Funktion nicht direkt verfügbar. Globale Variablen können in größeren Programmen schwer nachvollziehbare Abhängigkeiten erzeugen. Oft ist es besser, Werte als Parameter zu übergeben und Ergebnisse zurückzugeben.

## Funktionen planen und testen

Eine Funktion sollte möglichst eine klar umrissene Aufgabe erfüllen.

```python
def celsius_zu_fahrenheit(celsius):
    return celsius * 9 / 5 + 32

print(celsius_zu_fahrenheit(0))   # 32.0
print(celsius_zu_fahrenheit(20))  # 68.0
```

Eingabe, Berechnung und Ausgabe sind getrennt. Dadurch lässt sich die Berechnung an verschiedenen Stellen wiederverwenden.

## Boolesche Rückgabewerte

```python
def ist_gueltige_note(note):
    return 1 <= note <= 6

print(ist_gueltige_note(2))  # True
print(ist_gueltige_note(8))  # False
```

Die Funktion gibt `True` oder `False` zurück.

## Standardmodule und eigene Module

```python
import math
print(math.sqrt(81))  # 9.0
```

Eigene Funktionen können in einer separaten Datei liegen. Definiert `rechner.py` die Funktion `addiere`, kann eine Datei im selben Verzeichnis sie so importieren:

```python
from rechner import addiere
print(addiere(10, 5))
```

## Typische Fehler

- Eine Funktion definieren, aber nie aufrufen.
- `print` und `return` verwechseln.
- Den Rückgabewert nicht speichern oder verwenden.
- Eine lokale Variable außerhalb der Funktion verwenden.
- Funktionen zu groß machen, statt sie in verständliche Schritte aufzuteilen.

## Merksätze

- Parameter sind Platzhalter, Argumente die übergebenen Werte.
- `return` beendet den aktuellen Funktionsaufruf und liefert einen Wert zurück.
- Kleine Funktionen lassen sich leichter verstehen und testen.
