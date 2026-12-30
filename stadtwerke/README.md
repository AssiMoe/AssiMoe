# Stadtwerke

DarkRP-Job mit Wartungsaufträgen, Kofferraum, Werkzeug und Absperrungen.

## Installation

Ordner `stadtwerke` nach `garrysmod/addons/` kopieren und den Server neu starten. Der Job und der Dienstwagen registrieren sich selbst.

## Wartungsobjekte platzieren (Superadmin)

Prop spawnen, ausrichten, anschauen und in die Konsole:

| Befehl | Wirkung |
|---|---|
| `stadtwerke_add strom` | macht das Prop zum Stromkasten, ebenso `laterne` und `wasser` |
| `stadtwerke_remove` | löscht das angeschaute Objekt |
| `stadtwerke_break` | löst am angeschauten Objekt sofort eine Störung aus |

Die Objekte werden pro Map gespeichert. Bewegliche und dynamische Props der Map gehen auch, statische Deko nicht.

## Spielablauf

1. Ans Heck eines Fahrzeugs stellen, das einem Stadtwerker gehört, und E drücken: Kofferraum.
2. Rechtsklick mit dem Werkzeug: Aufträge ansehen und annehmen.
3. Mit dem passenden Werkzeug die linke Maustaste halten, bis der Balken voll ist.
4. Absperrungen mit Linksklick aufstellen, mit E einsammeln.

Preise, Zeiten, Stückzahlen, Modelle und Dienstwagen stehen in `lua/stadtwerke/config.lua`.

## Test

`pip install lupa`, dann `python3 tools/test.py`
