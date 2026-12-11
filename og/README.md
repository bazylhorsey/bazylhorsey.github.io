# Share cards

The images a link preview shows, one per page that gets shared. `card.html`
draws every one of them from its address, in the site's display face and
colors, so a card looks like the page it stands for.

It is not part of the site. Nothing in `src/` or `public/` refers to this
folder and `jorn build` doesn't copy it. The finished images live in
`public/og/`, and `src/Site.elm` points each page at its own: `home.png` for
the home page, the writing index and the not-found page, and
`<last part of the path>.png` for a piece of writing.

## Redraw one

Serve the repo's root, since the card loads the font from `public/fonts`, and
screenshot the card at 1200 by 630:

```bash
python3 -m http.server 8000
chrome --headless --hide-scrollbars --window-size=1200,630 \
  --screenshot=public/og/home.png \
  "http://localhost:8000/og/card.html?kind=home"
```

Opening the address in a browser window of that size and taking a screenshot
works too.

## The five in use

| Image in `public/og/` | Address after `card.html` |
|---|---|
| `home.png` | `?kind=home` |
| `escapes-multiply.png` | `?kind=piece&eyebrow=analysis / 2026.08&title=Escapes Multiply&dek=How to analyze the ROI of computer vision working next to human inspectors in industrial quality control. With a model you can push on.` |
| `phantom-zone-for-ai.png` | `?kind=piece&eyebrow=deep dive / 2026.10&title=A Phantom Zone for AI&dek=How to boot an air-gapped GPU node so the model and the customer's data never touch memory until the machine proves what it is.` |
| `distracted-forward-deployed-officer.png` | `?kind=piece&eyebrow=essay / 2026.10&title=The Distracted Forward Deployed Officer&dek=A forward deployed engineer isn't defined by where they sit. They're defined by where their attention goes when nobody is directing it.` |
| `passion-of-the-wheel.png` | `?kind=piece&eyebrow=essay / 2026.11&title=The Passion of the Wheel&dek=On mathematicians, musicians, and the machine that took the part we wanted to keep.` |

A title is set as large as fits with its dek, so a new piece needs no
layout work: give it an eyebrow, a title and a dek, and save the image under
the last part of its path.

The home card's two lines of text are in `card.html` itself. Change them
there when the hero changes.

`public/og.png` is the home card from before these. No page points at it. It
stays so that an old message or post holding that address still gets an
image. Delete it once that stops mattering.

The sans and the mono are whatever the machine has (`system-ui`,
`ui-monospace`), as on the site. The five here were drawn with Inter and
JetBrains Mono.
