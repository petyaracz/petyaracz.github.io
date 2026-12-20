# Almaszedő szimulátor

A small browser game in Hungarian. A girl walks through an autumn forest, picks apples, and is reminded of a haiku by Bashō each time one falls on her head. With five apples she can go home.

The whole game is one HTML file. It has no build step and no dependencies.

## How to play

- Click or tap anywhere and the girl walks there. Hold to keep walking.
- Click an apple tree and she goes to see whether it has an apple for her. Each tree gives one.
- Collect five apples, then follow the path to the right.

Trees are placed at random and each gets its own poem, so every walk is different. No poem appears twice in a walk.

## How to run it

Open `almaszedo-szimulator.html` in a browser. To host it, for example on GitHub Pages, rename the file to `index.html` and upload it.

The typeface, Courier Prime, is loaded from Google Fonts. Without a connection the game falls back to Courier New.

## Poems

The game comes with ten placeholder haiku: new Hungarian versions of Bashō's autumn poems, written for this game. To use other poems, prepare a plain text file with one line of text per line of the poem and an empty line between poems:

```
first line
second line
third line

first line
second line
third line
```

The file needs at least as many different poems as there are trees (ten by default). There are three ways to load it:

| Method | How | Who sees the poems |
|---|---|---|
| Next to the page | Save it as `baso.txt` (UTF-8) in the same folder. Needs a web server; does not work if you open the page by double-clicking | Everyone |
| In the page | Paste the text into the `<script type="text/plain" id="poems">` block | Everyone |
| Drag and drop | Drop the file onto the open page | Only you, in that browser |

`AUTHOR` and `FILE_CREDIT` at the top of the script set the name and the credit shown with loaded poems. Change them if you change the poems.

### Rights in the poems

The game was designed around Ákos Fodor's Hungarian translations of Bashō, and `FILE_CREDIT` is set accordingly. **These translations are not covered by the licence.**

Credit as given in the source:

> Fodor Ákos fordításában. A verseket japán eredetiből válogatta, magyar prózára fordította Racskó Ferenc. Magyar Elektronikus Könyvtár.

## Settings

These are at the top of the script in the HTML file.

| Name | Default | Meaning |
|---|---|---|
| `TEXT` | | Everything the girl says, and the button labels in the text box |
| `TREE_COUNT` | 10 | Number of apple trees |
| `NEEDED` | 5 | Apples needed to go home |
| `SPACING` | 450 | Average distance between trees |
| `SPEED` | 240 | Walking speed |
| `TYPE_MS` | 48 | Typing speed, in milliseconds per letter |

If you change `NEEDED`, change the number in `TEXT` as well. The word "öt" is written out there.

## Citation

See `CITATION.cff`, or use:

> Rácz, Péter (2026). *Almaszedő szimulátor* (version 1.0.0) [Computer game].

## Licence

The code, the graphics and the placeholder poems are under the MIT License; see `LICENSE`. Courier Prime has its own licence, the SIL Open Font License.

## Acknowledgements

Design and concept by Péter Rácz. Code, graphics and placeholder poems were generated with Claude (Anthropic) to his specification.
