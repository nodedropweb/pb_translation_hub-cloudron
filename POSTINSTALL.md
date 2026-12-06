The hub is installed. Two things to do:

1. **Create the first administrator.** Open the File Manager of this app, edit `/app/data/config.env`, set `HUB_ADMIN_USER` and `HUB_ADMIN_PASSWORD` (at least 10 characters), and restart the app. Afterwards remove the password line.
2. **Tell drupal.org who is asking.** In the same file set `SYNC_CONTACT` to a page or address where you can be reached. Then open the app, go to **Sync** and start a quick sync.

Your secrets (`JWT_SECRET`, `ENCRYPTION_KEY`) were generated into `/app/data/secrets.env` and are part of the Cloudron backup. Keep a copy of this file elsewhere, too: without `ENCRYPTION_KEY` the stored AI keys cannot be read after a restore on another system.
