# AssiGarage

Händler und Garage für Garry's Mod. DarkRP ist optional, ohne DarkRP ist alles kostenlos.

Voraussetzung: Nur die Addons der Fahrzeuge, die du anbieten willst.

## Fahrzeuge

Automatisch erkannt: Source (TDMCars, LW, ...), simfphys, LVS, LFS, Glide, WAC. Alles andere trägst du als eigene Entity-Klasse ein.

## Einrichten

1. Ordner `assigarage` nach `garrysmod/addons/` kopieren, Server neu starten.
2. Als Superadmin: Toolgun, Kategorie **AssiGarage**. Garage, Händler und Parkplätze setzen. Ohne Parkplatz kann niemand ausparken.
3. Mit `R` oder `!garage` die Verwaltung öffnen, Fahrzeuge ins Angebot nehmen, Preise, Jobs und Ränge festlegen.

## Befehle

| Befehl | Wirkung |
|---|---|
| `!garage` | eigene Fahrzeuge verwalten (Ausparken nur am Garagen-NPC) |
| `!lock` oder `bind k assigarage_lock` | auf- und abschließen |

## Anbindungen

- AssiCustoms: Tuning wird beim Ausparken geladen.
- Stadtwerke: Dienstwagen als Dienstfahrzeug mit Job `Stadtwerke` eintragen, der Kofferraum funktioniert.
- Eigene Addons: `AssiGarage.GetVehicles(ply)` liefert Fahrzeuge samt Position.

| Hook | Argumente |
|---|---|
| `AssiGarage_Bought` | ply, key, preis |
| `AssiGarage_Spawned` | ply, ent, id |
| `AssiGarage_Stored` | ply, ent, id |
| `AssiGarage_Sold` | ply, key, erlös |
| `AssiGarage_VehicleDestroyed` | ply, ent, id, pos |

## Daten

`data/assigarage/config.json`, `data/assigarage/map_<map>.json`, Fahrzeuge in `sv.db`.

## Test

```bash
luajit tests/run.lua .
```
