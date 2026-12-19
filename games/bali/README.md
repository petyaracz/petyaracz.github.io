# Water temple simulator

An interactive version of Lansing and Kremer's (1993) model of rice farming and water temples in Bali.

172 farming groups (*subaks*) on the Oos and Petanu rivers each pick a planting calendar, see their harvest, and may copy a neighbour. Planting in step with the neighbours starves pests. Planting in step with everyone leaves too little water. Lansing and Kremer argued that subaks copying their best neighbour would arrive, without a planner, at patches of coordination that resemble the real network of water temples.

This page lets you change the ecology and the way farmers learn, and watch what happens.

## Running it

Open `index.html` in a browser. Everything is in that one file, with no build step and no libraries. Two typefaces load from Google Fonts, with fallbacks if they are unavailable. Settings are remembered in your own browser and are not sent anywhere.

## What you can do

- **Run the model** year by year or month by month, and colour the map by calendar, harvest, pest loss, water shortage or current crop.
- **Change the ecology:** pest growth, spread and damage, rain, base flow, and which crops are grown.
- **Change the learning:** copy the best neighbour, a random one, the most common calendar, or nobody; look at four neighbours, twelve, or the whole watershed; skip copying, or try something at random.
- **Change settings mid-run,** or strike with a plague and a drought.
- **Sweep** one setting across many runs, and compare calendars set by the whole watershed, each weir, each temple group or each subak.
- **Copy the results** of a run as CSV.

Five preset experiments are a good place to start.

## Where each part comes from

| Part | Source |
|---|---|
| The model and its argument | Lansing and Kremer 1993 |
| Equations for water demand, rice growth, pests and harvest | Janssen's NetLogo replication, which is based on code from Kremer |
| 172 subaks (position, area, temple group), 12 weirs, rainfall, 21 crop calendars, crop parameters | Data files and code distributed with Janssen's replication |
| Which subaks share pests | The same, with one subak's missing links added by Marshall Abrams |
| Default pest growth (2.2) and spread (1.0) | Janssen's replication |
| Pests reset to a trace level every January | Janssen's replication, not in the 1993 paper |
| Copying the best of the four closest neighbours | Lansing and Kremer 1993 |
| Traditional and two-crop high-yield calendars | Lansing and Kremer 1993; placing the vegetable crop last is a guess |
| Passing water from weir to weir; which weir supplies each subak | Changed here (see below) |
| Random, majority and no copying; wider views; skipping; random trials | Added here |
| Temple match score, parameter sweeps, coordination comparison | Added here |
| Map, charts and page | Added here |

Comments in `index.html` carry the same marks beside the code: `[LK]` for the paper, `[J]` for Janssen's code, `[new]` for anything added or changed.

### Changes to the replication

Read as written, the NetLogo code updates one randomly chosen weir a month and never passes water to the next weir downstream. It also treats each subak's upper weir as the one water returns to, and the lower one as its source. This version routes water downstream and exchanges the two weirs. That is a reading of the code and has not been confirmed by running the NetLogo original.

In an approximate emulation of the code as written, the repairs matter mostly at the start: the first year's harvest of traditional rice is about 2.3 tonnes per hectare without them and 4.9 with them, while yields after 30 years are similar.

## Fit to the paper

Mean harvest in tonnes of rice per hectare per year, first year to last, over 20 runs.

| | Lansing and Kremer | Here |
|---|---|---|
| Traditional rice | 4.9 to 8.57 | 4.92 to 8.56 |
| High-yield rice | 15.91 to 18.08 | 16.20 to 18.49 |
| High-yield rice, low rain, high pests | 13.67 to 17.66 | 13.58 to 17.70 |

"Last" is year 8 for traditional rice and year 30 for the others. The paper gives no pest rates for the third row. These runs use growth 2.4 and spread 1.5, the top of the range in Janssen's model, with rain at 80% of normal.

One experiment fits less well. When plague and drought strike an established network in the paper, yields drop from 18.5 to 15.3 and partly recover. Here they drop from about 18.5 to 17.9 and stay there.

## What to make of it

**Patches are weak evidence of adaptation.** The paper reads the likeness between its final map and the temple map as support. Farmers who copy a random neighbour and ignore the harvest also produce patches. These match the temple groups slightly better than copying the best does: 0.48 against 0.34 after 30 years (adjusted Rand index, traditional rice). What separates the two is the harvest, 5.6 against 8.6 tonnes.

**The traditional result rests on the January reset.** Without it, the traditional calendar yields nothing, even with every subak in step.

**Coordination at temple scale wins when water is scarce.** With traditional rice and normal rain, coordinating the whole watershed does about as well. With high-yield rice and 60% of normal rain and base flow, one calendar per temple group gives the best harvest.

## Limits

- The temple match is coarse. It rests on 14 temple groups and on a definition of touching neighbours chosen for this page, and it has not been tested against a proper null distribution.
- Fitting the paper's averages does not show that the model is right about Bali.
- The January reset is needed to reproduce the paper's figures, but the paper does not describe it.

## Sources

- Lansing, J. S. and Kremer, J. N. (1993). Emergent properties of Balinese water temple networks: coadaptation on a rugged fitness landscape. *American Anthropologist*, 95(1), 97-114. https://www.jstor.org/stable/681181
- Janssen, M. A. (2007). Coordination in irrigation systems: an analysis of the Lansing-Kremer model of Bali. *Agricultural Systems*, 93, 170-190. https://doi.org/10.1016/j.agsy.2006.05.004
- Janssen, M. A. Lansing-Kremer model of the Balinese irrigation system (NetLogo). CoMSES Computational Model Library. https://www.comses.net/codebases/2221/
- Abrams, M. bali: extended Lansing-Kremer model (NetLogo), the copy used here. https://github.com/mars0i/bali
- Lansing, J. S. (1991). *Priests and Programmers: Technologies of Power in the Engineered Landscape of Bali*. Princeton University Press.

## Licence

GNU General Public License, version 2 or later. See `LICENSE`.

This is a port of a GPL program, so the licence is inherited and anything built on this page must stay under it too.

- Copyright (C) 1993 J. S. Lansing and J. N. Kremer (original model)
- Copyright (C) 2006 M. A. Janssen (NetLogo replication)
- Copyright (C) 2026 Péter Rácz (port, changes and page)

Code written with Claude (Anthropic). This project is not affiliated with the authors of the original model or the replication.
