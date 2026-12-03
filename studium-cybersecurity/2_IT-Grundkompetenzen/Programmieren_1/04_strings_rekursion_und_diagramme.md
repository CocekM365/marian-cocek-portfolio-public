# Strings, Rekursion und Diagramme

## Strings bearbeiten

Ein String ist eine Zeichenkette. Strings sind unveränderlich: Methoden liefern normalerweise einen neuen String, statt den vorhandenen direkt zu verändern.

```python
text = "Python lernen"
print(text[0])       # P
print(text[-1])      # n
print(text[0:6])     # Python
print(text.lower())  # python lernen
print(text.upper())  # PYTHON LERNEN
```

### Slicing

`text[start:stop:step]` wählt Zeichen ab `start` bis vor `stop`. Die Schrittweite bestimmt, wie viele Zeichen übersprungen werden.

```python
wort = "Sicherheit"
print(wort[::2])
```

### Prüfen, suchen und ersetzen

```python
adresse = "test@example.org"
print("@" in adresse)            # True
print(adresse.endswith(".org"))  # True
print(adresse.find("@"))         # Position des Zeichens
print(adresse.replace(".org", ".de"))
```

`find()` liefert `-1`, wenn der Suchtext nicht vorkommt. Einfache String-Prüfungen reichen für die Validierung einer E-Mail-Adresse nicht aus.

## Rekursion

Eine rekursive Funktion ruft sich selbst auf. Sie benötigt:

1. Basisfall: Ein Zustand, der direkt beantwortet wird.
2. Rekursionsschritt: Ein kleineres Teilproblem, das dem Basisfall näher kommt.

```python
def summe_bis(n):
    if n <= 0:
        return 0
    return n + summe_bis(n - 1)

print(summe_bis(4))  # 10
```

Bei `summe_bis(4)` entstehen Teilprobleme mit 4, 3, 2, 1 und 0. Der Basisfall beendet die Aufrufkette.

### Häufige Rekursionsfehler

- Kein Basisfall: Die Aufrufe enden nicht sinnvoll.
- Das Problem wird nicht kleiner: Der Basisfall wird nicht erreicht.
- Zu viele Aufrufe: Python begrenzt die Rekursionstiefe.
- Rekursion wird unnötig eingesetzt, obwohl eine Schleife einfacher wäre.

Eine iterative Variante:

```python
def summe_bis_iterativ(n):
    summe = 0
    for zahl in range(1, n + 1):
        summe += zahl
    return summe
```

## Daten visualisieren

Mit `matplotlib` können Daten grafisch dargestellt werden. Das Paket muss in der verwendeten Python-Umgebung installiert sein.

```python
import matplotlib.pyplot as plt

monate = ["Jan", "Feb", "Mär"]
tickets = [12, 18, 15]

plt.plot(monate, tickets, marker="o")
plt.title("Tickets pro Monat")
plt.xlabel("Monat")
plt.ylabel("Anzahl")
plt.grid(True)
plt.show()
```

- Liniendiagramm: Verlauf und Entwicklung.
- Balkendiagramm: Vergleich von Kategorien.
- Kreisdiagramm: Anteile eines Ganzen, wenn wenige Kategorien klar unterscheidbar sind.

Diagramme brauchen verständliche Achsen, Einheiten und Beschriftungen. Die Darstellungsform sollte zur Fragestellung passen.

## Themen verbinden

Ein kleines Programm kann eine Liste von Messwerten speichern, diese mit einer Schleife verarbeiten, Kennzahlen über Funktionen berechnen, Datei- und Eingabefehler behandeln und die Ergebnisse in einem Diagramm darstellen.
