# Stadtwerke

DarkRP-Job mit Wartungsaufträgen, Kofferraum, Werkzeug und Absperrungen.

## Installation

Ordner `stadtwerke` nach `garrysmod/addons/` kopieren und den Server neu starten. Der Job und der Dienstwagen registrieren sich selbst.

## Verwaltung (Superadmin)

Prop spawnen, ausrichten, anschauen und `!stadtwerke` in den Chat schreiben, oder `stadtwerke_admin` in die Konsole. Dort legst du Anlagen an, springst hin, löst Störungen aus, behebst oder löschst sie. Außerdem stellst du Lohn, Dauer, Abstände und Stückzahlen ein.

Die Einstellungen werden gespeichert und gelten sofort für alle. Sie haben Vorrang vor den Startwerten in der `config.lua`.

Dasselbe geht auch direkt über die Konsole, immer für das, was du gerade anschaust:

| Befehl | Wirkung |
|---|---|
| `stadtwerke_add strom` | macht das Prop zum Stromkasten, ebenso `laterne` und `wasser` |
| `stadtwerke_remove` | löscht die Anlage |
| `stadtwerke_break` | löst sofort eine Störung aus |
| `stadtwerke_fix` | behebt die Störung ohne Lohn |

Die Anlagen werden pro Map gespeichert. Bewegliche und dynamische Props der Map gehen auch, statische Deko nicht.

## Spielablauf

1. Ans Heck eines Fahrzeugs stellen, das einem Stadtwerker gehört, und E drücken: Kofferraum.
2. Rechtsklick mit dem Werkzeug: Aufträge ansehen und unterschreiben.
3. Mit dem passenden Werkzeug die linke Maustaste halten, bis der Balken voll ist.
4. Absperrungen mit Linksklick aufstellen, mit E einsammeln.

Job, Modelle, Dienstwagen und Startwerte stehen in `lua/stadtwerke/config.lua`.

## Symbole

[Material Design Icons](https://github.com/Templarian/MaterialDesign) von Pictogrammers, Apache License 2.0.

## Test

`pip install lupa`, dann `python3 tools/test.py`
