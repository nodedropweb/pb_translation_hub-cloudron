The PB Translation Hub is a server that reads public information about Drupal modules from drupal.org, has the texts **translated and reviewed by people**, and adds data that drupal.org does not provide: multilingual search, use cases, ratings, trends, information on maintainers and supporters.

Two Drupal modules use it:

* **PB Localizer**: an extension of Project Browser that shows translated module descriptions and categories.
* **Project Store**: a store-style interface for finding modules.

### Features

* Editor with the English original beside the translation, glossary, review queue
* AI pre-translation with each person's own key (Google Gemini or DeepL)
* Audit of approved texts
* Search index with synonyms, use cases, picks, maintainers, organizations, ratings
* Public read API for the Drupal modules

### Notes

* After the first start, run a sync on the "Sync" page. A full sync is about 1,300 requests to drupal.org; please be considerate.
* Spell checking needs a LanguageTool server (optional, see `/app/data/config.env`).
