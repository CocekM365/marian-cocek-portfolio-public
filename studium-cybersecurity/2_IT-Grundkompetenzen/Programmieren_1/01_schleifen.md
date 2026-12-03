# Schleifen und Wiederholungen

Schleifen führen einen Codeblock mehrfach aus, ohne dass der Code wiederholt geschrieben werden muss.

## for und range()

```python
for zahl in range(1, 4):
    print(zahl)
```

Ausgabe: 1, 2, 3. Die Laufvariable `zahl` nimmt bei jedem Durchlauf den nächsten Wert an. `range(1, 4)` beginnt bei 1, schließt die obere Grenze 4 aber aus.

- `range(stop)`: startet bei 0 und endet vor `stop`.
- `range(start, stop)`: startet bei `start`, endet vor `stop`.
- `range(start, stop, step)`: verwendet eine Schrittweite.

```python
for zahl in range(2, 10, 2):
    print(zahl)  # 2, 4, 6, 8
```

## Was bedeutet „for i in Liste“?

```python
geraete = ["Laptop", "Tablet", "Smartphone"]

for geraet in geraete:
    print(geraet)
```

Python nimmt jedes Element der Liste der Reihe nach und legt es in der Laufvariable `geraet` ab. `for` läuft ebenso über Zahlen wie über Namen oder Dateien. Die Variable darf auch `i` heißen, aber ein aussagekräftiger Name ist oft verständlicher.

## Summen bilden: +=

```python
total = 0
for zahl in range(1, 5):
    total += zahl
print(total)  # 10
```

`total += zahl` bedeutet dasselbe wie `total = total + zahl`. Der Startwert muss vor der Schleife gesetzt sein.

| Schritt | zahl | total danach |
|---:|---:|---:|
| Start |, | 0 |
| 1 | 1 | 1 |
| 2 | 2 | 3 |
| 3 | 3 | 6 |
| 4 | 4 | 10 |

## while: solange eine Bedingung gilt

```python
versuch = 1
while versuch <= 3:
    print(f"Versuch {versuch}")
    versuch += 1
```

Die Schleife wird ausgeführt, solange die Bedingung wahr ist. Ändert sich die Bedingung nie, kann eine Endlosschleife entstehen.

## Eingaben validieren

```python
eingabe = ""
while eingabe not in ("ja", "nein"):
    eingabe = input("Bitte ja oder nein eingeben: ").strip().lower()
print(f"Auswahl: {eingabe}")
```

Die Schleife wiederholt die Eingabe, bis sie einem erlaubten Wert entspricht.

## Verschachtelte Schleifen

```python
for zeile in range(1, 4):
    for spalte in range(1, 3):
        print(f"Zeile {zeile}, Spalte {spalte}")
```

Für jeden Durchlauf der äußeren Schleife läuft die innere vollständig. Hier wird der innere Block insgesamt sechs Mal ausgeführt.

## Typische Fehler

- `range(1, 5)` enthält 1 bis 4, nicht 5.
- Der Schleifenrumpf muss eingerückt sein.
- Eine `while`-Schleife braucht einen Weg, die Bedingung irgendwann falsch werden zu lassen.
- `total` vor der Schleife initialisieren.
- `for element in liste` durchläuft Elemente direkt. `range(len(liste))` ist nur nötig, wenn Indizes tatsächlich gebraucht werden.

## Merksätze

- `for`: für jedes Element einer Folge.
- `while`: solange eine Bedingung wahr ist.
- Bei `range` ist das Ende exklusiv.
- `+=` addiert zum bisherigen Wert.
