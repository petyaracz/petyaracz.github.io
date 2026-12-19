# petyaracz.github.io

Personal site, built with [Quarto](https://quarto.org), served by GitHub Pages from `main:/docs`.

## Layout

| path | what |
|---|---|
| `_quarto.yml` | site config: navbar, theme, output dir |
| `index.qmd` | About (home) |
| `publications.qmd` | publication lists |
| `software.qmd` | software cards |
| `blog.qmd` | blog listing (auto-built from `posts/`, also writes `blog.xml` RSS) |
| `posts/<yyyy-mm-dd-slug>/index.qmd` | one folder per post |
| `posts/_metadata.yml` | defaults shared by all posts |
| `games.qmd` | games page: one card per game |
| `games/<slug>/` | one self-contained game per folder (`index.html` plus its own README and licence), copied as-is, not rendered |
| `files/` | preprint PDFs |
| `img/` | photo, favicon |
| `styles.scss`, `styles-dark.scss` | light and dark themes |
| `_freeze/` | cached R output; commit it |
| `docs/` | rendered site; commit it, do not edit by hand |

## Write a post

1. Copy an existing post folder to `posts/2027-01-15-my-topic/`.
2. Edit the front matter (`title`, `description`, `date`, `categories`, `image`).
3. Write text and R chunks. Figures are embedded automatically.
4. `quarto preview` to see it live (drafts are visible in preview only).
5. Remove `draft: true`, then `quarto render`.
6. Commit and push, including `docs/` and `_freeze/`.

Old posts are not re-run unless their `.qmd` changes (`freeze: auto`).

## Add a game

1. Put the game in `games/<slug>/`, with `index.html` as the entry point. It keeps its own styling; Quarto does not touch it.
2. Add a card to `games.qmd` (copy the existing one, link `games/<slug>/`).
3. `quarto render`, then commit and push, including `docs/`.

## First-time setup

```sh
brew install --cask quarto                # install Quarto
sh fetch_assets.sh                        # copy photo + PDFs off wordpress.com
quarto preview                            # local preview
```

On GitHub: Settings > Pages > Source: Deploy from a branch > `main` / `/docs`.
