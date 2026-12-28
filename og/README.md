# Share cards

The images a link preview shows, one per page that gets shared. Each one is
a screenshot of a small Jorn page, in the site's display face and colors, so
a card looks like the page it stands for.

| File | What it is |
|---|---|
| `src/Card.elm` | a card as a view: the one with my name on it, and one for a piece of writing |
| `src/Cards.elm` | the cards in use, and the static site that gives each a page |
| `og/card.css` | their stylesheet |
| `tests/CardsTest.elm` | that every piece of writing has a card, and what it says |

None of it is deployed. `jorn build` leaves this folder alone when it builds
the site, the finished images live in `public/og/`, and `src/Site.elm`
points each page at its own: `home.png` for the home page, the writing index
and the not-found page, and `<last part of the path>.png` for a piece of
writing.

## Redraw them

Build the cards' pages, then take a screenshot of each at 1200 by 630:

```bash
node jorn/cli/jorn.ts build src/Cards.elm --out og/build

for page in og/build/*.html; do
  chrome --headless --hide-scrollbars --window-size=1200,630 \
    --screenshot="public/og/$(basename "$page" .html).png" "$page"
done
```

A page is named like its image, so `og/build/home.html` draws
`public/og/home.png`, and one card is the same `chrome` command on one page.
`og/build/` is not committed.

It takes Chrome or Edge, 133 or newer. See "How a title fits".

To watch a card while changing it, serve the pages and open
http://localhost:1234/home.html. They reload on every save.

```bash
node jorn/cli/jorn.ts dev src/Cards.elm --out og/build
```

## The eight in use

| Image in `public/og/` | Card |
|---|---|
| `home.png` | my name, for the home page, the writing index and the not-found page |
| `escapes-multiply.png` | Escapes Multiply |
| `phantom-zone-for-ai.png` | A Phantom Zone for AI |
| `distracted-forward-deployed-officer.png` | The Distracted Forward Deployed Officer |
| `passion-of-the-wheel.png` | The Passion of the Wheel |
| `storm-lake-bridge-fund.png` | A one-year bridge fund for Storm Lake nonprofits |
| `let-storm-lake-decide.png` | Let Storm Lake decide $35,000 |
| `trustcore.png` | the Trustcore page, in Trustcore's colors and typefaces (`Trustcore.shareCard`, styled by `public/trustcore/trustcore.css`) |

A new piece of writing needs one entry in `cards` in `src/Cards.elm`: its
path, the eyebrow from its own page, its title and a dek. Draw it, and
commit the image. Until the entry is there, a test fails.

The words on the name card are in `src/Card.elm`. Change them there when the
hero on the home page changes.

## How a title fits

A title is set as large as fits with its dek, from 168px down to 72px, so a
new piece needs no layout work. No script measures it. The card holds its
words once at each size, and each copy fills the space above the rule. A copy
whose words run past the rule can be scrolled, a `scroll-state` container
query in `og/card.css` sees that and hides it, and the copies sit on top of
one another, so the largest that fits is the one that shows.

That query is why the browser matters. Chrome and Edge have had it since
133. Safari and Firefox don't have it yet, and the card says so there
instead of drawing a title at the wrong size.

## Fonts and the old card

The sans and the mono are whatever the machine has (`system-ui`,
`ui-monospace`), as on the site. The portfolio's seven were drawn with Inter
and JetBrains Mono. The Trustcore card brings its own fonts, from
`public/trustcore/fonts/`, so it looks the same on any machine.

`public/og.png` is the home card from before these. No page points at it. It
stays so that an old message or post holding that address still gets an
image. Delete it once that stops mattering.
