# AssiCustoms

Fahrzeug-Tuning als Rollenspiel-Auftrag für Garry's Mod. DarkRP ist optional, ohne DarkRP ist alles kostenlos.

## Unterstützt

| Basis | Optionen |
|---|---|
| Source (TDMCars, LW) | alles, Boote nur Farbe, Skin und Anbauteile |
| Glide | alles, soweit das Fahrzeug es hat |
| simfphys | alles |
| LVS Autos und Motorräder | alles außer Bremsen |
| LVS Panzer | alles außer Anbauteilen und Bremsen |
| LVS und LFS Flugzeuge, LVS Boote | Farbe, Skin, Anbauteile, Motor |
| LVS und LFS Helikopter | Farbe, Skin, Motor |
| LVS Anhänger | Farbe, Skin |
| SligWolf Autos | wie Source |
| SligWolf Züge und Anhänger | Farbe, Skin, Anbauteile |
| WAC Helikopter | Farbe, Skin, Anbauteile, Motor |
| WAC Flugzeuge | Farbe, Skin, Motor |

| Zusatz | Weitere Optionen für Source-Fahrzeuge |
|---|---|
| SVMod | größerer Tank (höchstens 300 Liter, nur bei aktivem Verbrauch), verstärkte Karosserie |
| VCMod Main ab 1.7823 | größerer Tank, nur wenn `VC_fuelSetMax` in der installierten Version fehlerfrei läuft |

| Garage | Fahrzeug-ID |
|---|---|
| ONX's Car Dealer | Fahrzeugname aus ONX |
| William's Car Dealer | Fahrzeug-ID aus WCD, auch mit SVMod |
| alle anderen, auch Realistic Car Dealer | Basis und Modell |

## Einrichten

1. Ordner `assicustoms` nach `garrysmod/addons/` kopieren und den Server neu starten.
2. Als Superadmin `!tuning` in den Chat schreiben (oder `assicustoms` in die Konsole).
3. Reiter **Admin**: Tuner-Jobs wählen, Preise prüfen, speichern.
4. In die Werkstatt stellen, Name und Radius eintragen, **Zone hier anlegen**.

Ohne DarkRP und ohne gewählten Job darf jeder tunen.

## Dateien in `garrysmod/data/assicustoms/`

| Datei | Inhalt |
|---|---|
| `config.json` | Preise, Provision, Einbauzeit, Jobs, Zonen, Sprache des Webhooks (`"lang": "de"` oder `"en"`) |
| `webhook.txt` | nur die Adresse des Discord-Webhooks |

Tuning und offene Beträge liegen in der `sv.db`.

## Schnittstelle für eigene Garagen (Server)

Nach dem Ausparken aufrufen, sobald die Garage ihre eigenen Werte gesetzt hat:

```lua
if AssiCustoms then AssiCustoms.VehicleSpawned(ply, ent, fahrzeugId) end
```

`fahrzeugId` ist optional. Ohne sie teilen sich gleiche Modelle eines Spielers das Tuning.

| Hook | Zweck |
|---|---|
| `AssiCustoms_GetOwner(ent)` | Besitzer zurückgeben |
| `AssiCustoms_GetVehicleId(ent, ply)` | eindeutige Fahrzeug-ID zurückgeben |
| `AssiCustoms_TuningApplied(ent, ply, cfg)` | gespeichertes Tuning wurde angewendet |
| `AssiCustoms_PartInstalled(ent, kunde, tuner, key, value)` | ein Teil wurde eingebaut |

## Design

Oberfläche nach der Vorlage `ferrari` aus [awesome-design-md](https://github.com/VoltAgent/awesome-design-md), ohne Logos oder Marken. Schrift: Barlow, Copyright 2017 The Barlow Project Authors, [SIL Open Font License 1.1](http://scripts.sil.org/OFL), auf lateinische Zeichen gekürzt.

## Test

```bash
luajit tests/run.lua .
```

Benötigt LuaJIT und SQLite unter Linux.
