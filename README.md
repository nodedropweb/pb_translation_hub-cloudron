# PB Translation Hub for Cloudron

[Deutsche Fassung](README.de.md)

Cloudron package for the [PB Translation Hub](https://github.com/nodedropweb/pb_translation_hub): a server that has Drupal module descriptions translated and reviewed by people and serves them, together with search and store data, to the Drupal modules PB Localizer and Project Store.

| | |
|---|---|
| Image base | `cloudron/base:5.0.0` (Ubuntu 24.04), Node.js 22 |
| Database | Cloudron **MySQL** addon (the hub itself runs on MariaDB elsewhere; a compatibility layer rewrites the few MariaDB-only statements) |
| Storage | **localstorage** addon: `/app/data` (translation files, uploads, settings, secrets) |
| Port | 9901, health check `/api/health` |
| Memory | 1.5 GB limit |
| Not included | LanguageTool (spell check); optional, point `LANGUAGETOOL_URL` to your own server |

One container: the Node.js server also serves the interface (`SERVE_CLIENT_DIR`), so no nginx is needed inside the app.

## Install on your own Cloudron

```bash
git clone --recurse-submodules https://github.com/nodedropweb/pb_translation_hub-cloudron.git
cd pb_translation_hub-cloudron
npm install -g cloudron-cli
cloudron login my.example.org
cloudron build                 # asks for the registry to push the image to
cloudron install --location pb.example.org
```

Then follow the post-install message: in the File Manager edit `/app/data/config.env`, set `HUB_ADMIN_USER` and `HUB_ADMIN_PASSWORD`, set `SYNC_CONTACT`, restart, sign in, and start a sync.

Update: `git pull --recurse-submodules`, then `cloudron build` and `cloudron update`.

## Install from the published image

No build is needed: install the prebuilt image from ghcr.io.

```bash
cloudron install --location pb.example.org --image ghcr.io/nodedropweb/pb-translation-hub-cloudron:0.1.0
```

## Resources

With the data of a large hub (about 63,000 projects, about 21,900 translations): about 125 MB memory when idle (limit 1.5 GB, plan at least 1 GB), about 1 GB database, about 860 MB of files in `/app/data`, and a 2.7 GB image. Plan about 2 GB for the data and 3 GB for the image. Moving an existing hub is described in chapter 11 of the hub documentation.

## Settings

All settings live in `/app/data/config.env` (template: [`config.env.example`](config.env.example)). The secrets `JWT_SECRET` and `ENCRYPTION_KEY` are generated into `/app/data/secrets.env` on first start. Both files are part of the Cloudron backup. Keep a copy of `secrets.env` elsewhere as well: without `ENCRYPTION_KEY`, stored AI keys cannot be read after a restore on another system.

## How the package differs from the original setup

| Original (Docker Compose) | Cloudron |
|---|---|
| MariaDB 11.8 container | MySQL addon (8.4). Migrations are adapted at run time (`server/lib/sqlCompat.js` in the hub) |
| nginx container with the interface | the Node.js server serves it |
| `server/.env` | environment from `start.sh`, `config.env`, `secrets.env` |
| `server/data`, `server/uploads` | symbolic links into `/app/data` |
| LanguageTool container | optional external server |
| first administrator set by hand in the database | `HUB_ADMIN_USER` / `HUB_ADMIN_PASSWORD` once |

## Repository layout

| Path | Content |
|---|---|
| `CloudronManifest.json` | package description |
| `Dockerfile`, `start.sh`, `config.env.example` | image, start, settings template |
| `DESCRIPTION.md`, `POSTINSTALL.md`, `CHANGELOG.md` | texts shown by Cloudron |
| `hub/` | Git submodule: the hub's source code, pinned to a commit |

To bring in a newer hub version: `git -C hub pull origin master`, commit the new pointer, bump `version` in the manifest and add a line to `CHANGELOG.md`.

## Status

Version 0.1.0 is a first package. See the open points in the [README of the hub](https://github.com/nodedropweb/pb_translation_hub#readme) and the list in this repository's issues. Before submitting to the Cloudron App Store the contact address in `CloudronManifest.json` has to be set.
