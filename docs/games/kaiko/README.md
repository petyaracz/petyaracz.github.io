# Pigs for the Ancestors: the video game

A browser game and simulator about ritual, pigs and ecological collapse, after Roy Rappaport's *Pigs for the Ancestors* (1968).

Rappaport argued that the Tsembaga Maring of New Guinea kept their numbers within what the land could bear through a ritual cycle: raise pigs, hold a year-long pig festival (the *kaiko*), go to war, make a truce, start again. Several people have since turned that argument into formal models. This page runs three of them. The game asks you to break one as fast as you can.

## Running it

Open `index.html` in a browser. Everything is in that one file, with no build step and no libraries. Three typefaces load from Google Fonts, with fallbacks if they are unavailable.

Add `#simulator` to the address to skip the title screen.

## The game

- You start in year 0 with the published settings of Kampmann's 1991 model. The clock runs only when you press Run.
- Change what sets off a festival, how fast people multiply, how many die in war, how much trouble from pigs people put up with, and how much land they have. You can do this before you start or while the years go by.
- The ecosystem is ruined when soil fertility falls below 10% of untouched forest.
- The valley is supposed to last 500 years. Your score is how many of those you cost it, so ruin in 50 years scores -450. The lowest score tops the Hall of Shame.
- If everyone dies and the forest recovers, it does not count.

The ten starting names in the Hall of Shame are made up. Their scores are real runs of the model, with the settings given under each name.

Names and scores are kept in your own browser. They are not sent anywhere, and nobody else can see them.

## The simulator

"Just the simulator" on the title screen opens all three models, seven preset experiments, charts, shocks, and maps of which settings hold steady over 500 years.

| Model | What it is | Where this version comes from |
|---|---|---|
| Shantzis and Behrens 1973 | The original system dynamics model | Full listing in Kampmann 1991 |
| Kampmann 1991 | The same model, replicated and repaired | Full listing in Kampmann 1991 |
| Anderies 1998 | A simpler dynamical system | Equations in the paper, partly reconstructed (see below) |

### Fit to the published results

| | Published | Here |
|---|---|---|
| 1973, people in the cycle | 221 to 241 | 219 to 240 |
| 1973, better health: peak population | 425, year 119 | 423, year 120 |
| 1991, people in the cycle | 193 to 211 | 192 to 212 |
| 1991, better health: peak population | 367, year 275 | 369, year 276 |
| 1998, people per hectare | 0.41 to 0.49 | 0.40 to 0.47 |

The published values for 1973 and 1991 are read off Kampmann's graphs, so they are good to a few people either way.

## What the models suggest

**The 1973 cycle was an artefact of its time step.** This is Kampmann's finding. The original model computes one step a year. Compute it eight times a year and the eleven-year festival cycle disappears. His repaired version survives the finer step.

**Crowding does the regulating, not the ritual as such.** In Kampmann's model, garden raids rise with people times pigs, so they register how full the valley is. Pigs per person and a fixed calendar do not. The table counts how many of 273 combinations of population growth and war deaths hold steady for 500 years, with everything else at its default.

| What triggers the deaths | Combinations that hold |
|---|---|
| Trouble from pigs, as modelled | 28 |
| Workload only | 0 |
| Festivals on a fixed calendar | 0 |
| Disease that worsens with crowding, no war | 123 |

Anderies reached a matching result: war steadies his model only if it kills a larger share when people are crowded.

**The ritual could do the job, but nothing here shows that it was needed.** The disease rule is a null model added for this page and appears in none of the papers. It depends on density by construction, so its advantage is partly built in. The fair reading is that any mortality that rises with crowding will do.

## Limits

- All three models are tuned to one community, observed around one festival. They test whether Rappaport's argument is coherent. They are not evidence that it is true.
- Anderies does not report several constants or the exact shape of his festival and war functions. The shapes here follow code posted by Yu and Bozicevic at Arizona State University. Birth rate, work response and war strength were fitted to his Figure 14, and other values might fit as well.
- Population growth between and beyond the published health settings is interpolated.
- The calendar and disease rules are additions and were not proposed by any of the authors.

## The code

`index.html` holds the page, the models and the drawings, as plain unminified JavaScript. The models are in the script block with the id `models`. They do not touch the page, so they can be copied out and run elsewhere, for instance in Node.

The page was first made as a Claude artifact. The code that looks for `window.claude` connects to shared scores there, and does nothing on an ordinary web server.

## Sources

- Anderies, J. M. (1998). Culture and human agro-ecosystem dynamics: the Tsembaga of New Guinea. *Journal of Theoretical Biology*, 192, 515-530. https://doi.org/10.1006/jtbi.1998.0681
- Kampmann, C. (1991). Replication and revision of a classic system dynamics model: critique of "Population control mechanisms in a primitive agricultural society". *System Dynamics Review*, 7(2), 159-198. https://doi.org/10.1002/sdr.4260070205
- Rappaport, R. A. (1968). *Pigs for the Ancestors: Ritual in the Ecology of a New Guinea People*. Yale University Press.
- Shantzis, S. B. and Behrens, W. W. (1973). Population control mechanisms in a primitive agricultural society. In D. L. Meadows and D. H. Meadows (eds), *Toward Global Equilibrium*, 257-288. Wright-Allen Press.
- Yu, J. H. D. and Bozicevic, M. Culture and human agro-ecosystem dynamics: the Tsembaga of New Guinea (model code). SES Library, Arizona State University. https://seslibrary.asu.edu/node/784

## Licence

MIT, see `LICENSE`. Code written with Claude (Anthropic).

The licence covers this implementation, not the papers or the models as published. The two piecewise functions `gK` and `gW` in the 1998 model, with their constants, follow the code by Yu and Bozicevic, which carries no stated licence. They are credited here and are not covered by the MIT licence.

This project is not affiliated with Rappaport's estate, his publisher, or the authors of the models.
