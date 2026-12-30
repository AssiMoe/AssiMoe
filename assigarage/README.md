# AssiGarage

Händler, Garage und Verwaltung für Garry's Mod. DarkRP ist optional, ohne DarkRP ist alles kostenlos.

## Einrichten

1. Ordner `assigarage` nach `garrysmod/addons/` kopieren und den Server neu starten.
2. Als Superadmin `!garage` in den Chat schreiben (oder `assigarage` in die Konsole), dann **Verwaltung** öffnen.
3. **Hinzufügen**: Fahrzeuge aus der Spawnliste anklicken, Preis eintragen, hinzufügen.
4. **Standorte**: an die gewünschte Stelle gehen, Namen eintragen, **Hier aufstellen**.
5. Auf den Parkplatz stellen, in Fahrtrichtung schauen, **Ausparkplatz hier anlegen**. Mit **Plätze einblenden** siehst du sie in der Welt.

Figuren und Plätze gehen auch mit der Toolgun (Kategorie **AssiGarage**): Linksklick setzt, Rechtsklick löscht den Ausparkplatz, `R` öffnet das Menü. Ein Platz gehört immer zur nächsten Figur.

## Fahrzeuge

| Basis | Schaden und Tank werden gemerkt |
|---|---|
| Source (TDMCars, LW), SligWolf | nur mit SVMod oder VCMod |
| simfphys | beides |
| LVS | beides, Tank nur bei Fahrzeugen mit Tank |
| LFS | Schaden |
| Glide | Schaden |
| WAC, SCars und jede andere Entity aus der Spawnliste | nein |

Farbe und Skin werden immer gemerkt. Stühle erscheinen nicht in der Liste.

## Verwaltung

| Bereich | Einstellungen |
|---|---|
| Angebot | Name, Kategorie, Preis, Vorschaumodell, Jobs, Ränge, Verkauf oder Dienstfahrzeug |
| Hinzufügen | alles, was auf dem Server installiert ist, auch bis zu 200 auf einmal |
| Standorte | Händler, Garage oder beides, Figur, Kategorien, Ausparkplätze |
| Spieler | Fahrzeuge ansehen, zurückholen, reparieren, löschen, schenken, auch offline über die SteamID64 |
| Regeln | Limits, Verkaufswert, Reparatur, Abschleppen, Abstand, Verhalten beim Verlassen, Handel, Schaden, Schloss |

Dienstfahrzeuge kosten nichts, gehören niemandem und verschwinden beim Jobwechsel.

## Schloss

`L` schließt das nächste eigene Fahrzeug auf oder zu, auch von innen. Andere Taste: `assigarage_key k` in die Konsole. Schlüssel und Dietrich von DarkRP funktionieren auch.

## Speicherung

Regeln, Angebot und Standorte liegen in `garrysmod/data/assigarage/config.json`, die Fahrzeuge der Spieler in der `sv.db`. Nach einem Absturz fehlt höchstens die letzte Minute an Schaden und Tank, kein Fahrzeug.

## Andere Addons

- **AssiCustoms** erkennt die Garage von selbst. Jedes Fahrzeug hat sein eigenes Tuning, beim Handel wandert es mit.
- **Stadtwerke**: Fahrzeug als Dienstfahrzeug mit dem Job Stadtwerke anlegen. In der `config.lua` von Stadtwerke dann `Vehicle = false` setzen.

Funktionen (Server):

| Funktion | Ergebnis |
|---|---|
| `AssiGarage.GetOwner(ent)` | Besitzer, auch für Sitze und Räder |
| `AssiGarage.GetVehicles(ply)` | alle ausgeparkten Fahrzeuge des Spielers, Position über `ent:GetPos()` |

Hooks (Server):

| Hook | Zeitpunkt |
|---|---|
| `AssiGarage_CanSpawn(ply, key, id)` | vor dem Ausparken, `false` verhindert es |
| `AssiGarage_VehicleBought(ply, id, key, preis)` | nach Kauf oder Geschenk, bei Offline-Spielern ist `ply` nil |
| `AssiGarage_VehicleSpawned(ent, ply, id)` | nach dem Ausparken |
| `AssiGarage_VehicleStored(ent, ply, id)` | beim Einparken, `ply` kann nil sein |
| `AssiGarage_VehicleDestroyed(ent, ply, id)` | bei Zerstörung, `ply` kann nil sein |
| `AssiGarage_VehicleSold(ply, id, key, preis)` | nach dem Verkauf |
| `AssiGarage_VehicleTransferred(alt, neu, id, preis)` | nach dem Handel |

Dienstfahrzeuge haben eine negative `id`.

## Design

Vorlage `ferrari` aus [awesome-design-md](https://github.com/VoltAgent/awesome-design-md), ohne Logos oder Marken. Schrift: Barlow, Copyright 2017 The Barlow Project Authors, [SIL Open Font License 1.1](http://scripts.sil.org/OFL), auf lateinische Zeichen gekürzt.

## Test

```bash
luajit tests/run.lua .
```

Benötigt LuaJIT und SQLite unter Linux.
