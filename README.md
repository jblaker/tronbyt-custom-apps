# Tronbyt Custom Apps

Personal [Pixlet](https://github.com/tronbyt/pixlet) apps, served to Tronbyt Server
through its **Custom Apps Repository** setting (point it at this repo's Git URL).
Kept separate from [tronbyt/apps](https://github.com/tronbyt/apps) so these apps
don't need to go through the public app store.

## Layout

```
apps/<appname>/
  <app_name>.star          # the app
  manifest.yaml            # metadata; `category` must be in categories.yaml
  <appname>.webp           # 64x32 preview
  <appname>@2x.webp        # 128x64 preview (if 2x is supported)
  <appname>@64x64.webp     # square preview (optional)
```

See [AGENTS.md](AGENTS.md) for app-writing guidelines (2x, square panels,
config, broken apps).

## Checks

The same checks run in CI on every push to `main` and on pull requests:

```bash
python3 .github/scripts/check-categories.py
```

```bash
TARGETS="$(find apps -mindepth 1 -maxdepth 1 -type d | sort | tr '\n' ' ')" .github/scripts/check-apps.sh
```

While developing, `pixlet lint`, `pixlet format` and `pixlet check` on a single
app are quicker.

## Syncing tooling from upstream

Lint, CI and guideline files come from a local checkout of `tronbyt/apps`.
After pulling it, run:

```bash
scripts/sync-upstream.sh ~/git/tronbyt-apps
```

That copies the verbatim files and prints any upstream changes to files
adapted for this repo (`check-apps.sh`, the workflows, `.gitignore`,
`dependabot.yml`) so you can port them by hand. The last synced upstream commit
is kept in `.upstream-sync`.
