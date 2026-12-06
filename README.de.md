# PB Translation Hub für Cloudron

[English version](README.md)

Cloudron-Paket für den [PB Translation Hub](https://github.com/nodedropweb/pb_translation_hub): ein Server, der Drupal-Modulbeschreibungen von Menschen übersetzen und prüfen lässt und sie samt Suche und Store-Daten an die Drupal-Module PB Localizer und Project Store ausliefert.

| | |
|---|---|
| Basis-Image | `cloudron/base:5.0.0` (Ubuntu 24.04), Node.js 22 |
| Datenbank | Cloudron-Addon **MySQL** (der Hub selbst läuft sonst auf MariaDB; eine Anpassungsschicht schreibt die wenigen MariaDB-Anweisungen um) |
| Speicher | Addon **localstorage**: `/app/data` (Übersetzungsdateien, Uploads, Einstellungen, Geheimnisse) |
| Port | 9901, Gesundheitsprüfung `/api/health` |
| Arbeitsspeicher | Grenze 1,5 GB |
| Nicht enthalten | LanguageTool (Rechtschreibprüfung); optional, `LANGUAGETOOL_URL` auf einen eigenen Server setzen |

Ein Container: Der Node.js-Server liefert auch die Oberfläche aus (`SERVE_CLIENT_DIR`), ein nginx in der App ist nicht nötig.

## Auf dem eigenen Cloudron installieren

```bash
git clone --recurse-submodules https://github.com/nodedropweb/pb_translation_hub-cloudron.git
cd pb_translation_hub-cloudron
npm install -g cloudron-cli
cloudron login my.example.org
cloudron build                 # fragt nach der Registry für das Image
cloudron install --location pb.example.org
```

Danach der Nachricht nach der Installation folgen: im Dateimanager `/app/data/config.env` bearbeiten, `HUB_ADMIN_USER` und `HUB_ADMIN_PASSWORD` sowie `SYNC_CONTACT` setzen, neu starten, anmelden, einen Sync starten.

Aktualisieren: `git pull --recurse-submodules`, dann `cloudron build` und `cloudron update`.

## Einstellungen

Alle Einstellungen stehen in `/app/data/config.env` (Vorlage: [`config.env.example`](config.env.example)). Die Geheimnisse `JWT_SECRET` und `ENCRYPTION_KEY` werden beim ersten Start in `/app/data/secrets.env` erzeugt. Beide Dateien gehören zum Cloudron-Backup. Bewahren Sie eine Kopie von `secrets.env` zusätzlich getrennt auf: Ohne `ENCRYPTION_KEY` lassen sich gespeicherte KI-Schlüssel nach einer Wiederherstellung auf einem anderen System nicht mehr lesen.

## Unterschiede zum ursprünglichen Aufbau

| Ursprünglich (Docker Compose) | Cloudron |
|---|---|
| MariaDB-11.8-Container | MySQL-Addon (8.4). Die Migrationen werden zur Laufzeit angepasst (`server/lib/sqlCompat.js` im Hub) |
| nginx-Container mit der Oberfläche | der Node.js-Server liefert sie aus |
| `server/.env` | Umgebung aus `start.sh`, `config.env`, `secrets.env` |
| `server/data`, `server/uploads` | symbolische Links nach `/app/data` |
| LanguageTool-Container | optionaler externer Server |
| erster Administrator von Hand in der Datenbank | einmalig `HUB_ADMIN_USER` / `HUB_ADMIN_PASSWORD` |

## Aufbau des Repositorys

| Pfad | Inhalt |
|---|---|
| `CloudronManifest.json` | Paketbeschreibung |
| `Dockerfile`, `start.sh`, `config.env.example` | Image, Start, Vorlage der Einstellungen |
| `DESCRIPTION.md`, `POSTINSTALL.md`, `CHANGELOG.md` | Texte, die Cloudron anzeigt |
| `hub/` | Git-Submodul: der Quellcode des Hubs, auf einen Commit festgelegt |

Neue Hub-Version einbinden: `git -C hub pull origin master`, den neuen Verweis committen, `version` im Manifest erhöhen und eine Zeile in `CHANGELOG.md` ergänzen.

## Stand

Version 0.1.0 ist ein erstes Paket. Vor der Einreichung im Cloudron App Store muss die Kontaktadresse in `CloudronManifest.json` gesetzt werden.
