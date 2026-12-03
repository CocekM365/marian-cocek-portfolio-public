# Listen, Tupel, Dateien und Fehlerbehandlung

## Listen

Eine Liste ist geordnet und veränderbar.

```python
werte = [12, 7, 19, 4]
print(werte[0])   # 12
print(werte[-1])  # 4
werte.append(15)
```

Indizes beginnen bei 0. `-1` bezeichnet das letzte Element. `append()` hängt ein Element an.

### Über Listen iterieren

```python
werte = [12, 7, 19, 4]
summe = 0
for wert in werte:
    summe += wert
print(summe)  # 42
```

### Slicing

```python
buchstaben = ["a", "b", "c", "d", "e"]
print(buchstaben[1:4])  # ['b', 'c', 'd']
print(buchstaben[:2])   # ['a', 'b']
print(buchstaben[::2])  # ['a', 'c', 'e']
```

Das Ende eines Slices ist exklusiv. Häufige Operationen: `len(liste)`, `append(x)`, `remove(x)`, `pop()`, `x in liste` und `sum(liste)` für numerische Elemente.

Beim Entfernen von Elementen während einer Iteration können Werte übersprungen werden. Häufig ist es sicherer, eine neue gefilterte Liste zu erzeugen.

## List Comprehension

```python
zahlen = [1, 2, 3, 4, 5]
quadrate = [zahl * zahl for zahl in zahlen]
gerade = [zahl for zahl in zahlen if zahl % 2 == 0]
```

Die erste Zeile erzeugt `[1, 4, 9, 16, 25]`, die zweite `[2, 4]`. Für komplizierte Logik ist eine normale Schleife oft besser lesbar.

## Tupel

Ein Tupel ist geordnet, seine Elemente können aber nicht direkt ersetzt oder ergänzt werden.

```python
koordinate = (10, 20)
x, y = koordinate
print(x, y)
```

Tupel sind nützlich, um zusammengehörige Werte als Einheit zu behandeln. Ein Tupel mit nur einem Element benötigt ein Komma: `einzelwert = (5,)`.

## Dateien schreiben

```python
with open("notizen.txt", "w", encoding="utf-8") as datei:
    datei.write("Erste Notiz\\n")
    datei.write("Zweite Notiz\\n")
```

`with open(...)` schließt die Datei nach dem Block automatisch. Achtung: Der Modus `"w"` erstellt eine Datei oder überschreibt bestehende Inhalte.

## Dateien lesen

```python
with open("notizen.txt", "r", encoding="utf-8") as datei:
    for zeile in datei:
        print(zeile.strip())
```

Die zeilenweise Verarbeitung ist hilfreich, wenn die Datei groß ist oder jede Zeile separat ausgewertet werden soll.

## Exceptions behandeln

```python
try:
    with open("notizen.txt", "r", encoding="utf-8") as datei:
        inhalt = datei.read()
except FileNotFoundError:
    print("Die Datei wurde nicht gefunden.")
```

Bei einer Zahleneingabe kann `int()` einen `ValueError` auslösen:

```python
eingabe = input("Bitte eine ganze Zahl eingeben: ")
try:
    zahl = int(eingabe)
except ValueError:
    print("Keine gültige ganze Zahl.")
else:
    print(f"Du hast {zahl} eingegeben.")
```

Fange möglichst konkrete Fehler ab. Ein pauschales `except:` kann echte Programmfehler verbergen.

## Merksätze

- Listen sind veränderbar, Tupel eignen sich für unveränderliche Gruppierungen.
- Indizes beginnen bei 0, negative Indizes zählen vom Ende.
- `with open` hilft, Dateien korrekt zu schließen.
- `"w"` überschreibt bestehende Inhalte.
- Fehler gezielt behandeln und nicht einfach verschlucken.
