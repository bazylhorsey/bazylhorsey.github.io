# bazylhorsey.github.io

https://bazylhorsey.github.io/

My portfolio. Written in Elm, rendered by [JORN](https://github.com/bazylhorsey/jorn).

There is no HTML in here. Each page is a small Elm program that returns a
`Jorn.Element`, and `src/Main.elm` is the home page. Jorn sends
that tree to the browser once to mount, and sends only the diff every time
state changes. `src/Site.elm` describes the static site with `Jorn.Static`:
every page is a whole document, `<head>` included, with the app's view already
inside it, and `jorn build` writes them all to `build/`.

## Layout

```
.
├── elm.json          points at the JORN submodule in jorn/src
├── tsconfig.json     checks the TypeScript against JORN's own types
├── jorn/             JORN, as a git submodule pinned to one commit
├── src/
│   ├── Shell.elm     what every page shares: theme, top bar, footer
│   ├── Main.elm      the home page: model, update, view, content
│   ├── Writing.elm   every written piece and podcast as data, and how they show
│   ├── EssayPage.elm, StudyPage.elm, ZonePage.elm, WheelPage.elm,
│   │   BridgeFundPage.elm, StormLakePage.elm
│   │                 one program per piece of writing, each its own script
│   ├── WritingIndex.elm  /writing/, every piece on one page
│   ├── NotFound.elm  /404.html, what GitHub Pages serves for a bad address
│   ├── Site.elm      the static site: every page's head and HTML, the sitemap
│   ├── Feed.elm     /feed.xml, the RSS feed
│   ├── Essay.elm     /writing/distracted-forward-deployed-officer/
│   ├── CaseStudy.elm /writing/escapes-multiply/
│   ├── PhantomZone.elm /writing/phantom-zone-for-ai/
│   ├── Wheel.elm     /writing/passion-of-the-wheel/
│   ├── BridgeFund.elm /writing/storm-lake-bridge-fund/
│   ├── StormLake.elm /writing/let-storm-lake-decide/
│   ├── Trustcore.elm /trustcore/, my company's landing page (unlisted)
│   ├── TrustcorePage.elm  its program, its own script
│   ├── TrustcorePage.ts   the call that starts it, in TypeScript
│   ├── Card.elm      a share card as a view
│   └── Cards.elm     the share cards in use, as a small site of their own
├── public/           the stylesheet, font, icons, share cards and crawler
│                     files, copied as is; public/trustcore/ is the
│                     Trustcore page's own stylesheet, fonts and icons
├── og/               how the share cards in public/og/ are drawn, and their
│                     stylesheet (not deployed)
├── tests/            every page, started and clicked in elm-test, and the
│                     share cards
├── TESTIMONIALS.md   the original quotes the site cuts down from
├── build/            the deployable folder (generated, not committed)
└── .github/workflows/pages.yml   builds, tests and deploys on push to main
```

## Build

JORN is not on the Elm package registry yet, so it comes in as a git submodule
at `jorn/`. Clone with it, or fetch it after cloning:

```bash
git clone --recurse-submodules https://github.com/bazylhorsey/bazylhorsey.github.io
# or, in an existing clone
git submodule update --init
```

Then:

```bash
npm install --no-save elm elm-test terser
node jorn/cli/jorn.ts build --minify
```

That is `jorn build`, from the same JORN commit as the Elm side. It runs
`src/Site.elm` in Node and writes `build/`:

- each page, with the app's view already in its HTML, so crawlers and link
  previews that never run JavaScript get the whole page
- everything in `public/`
- each page's program, compiled with `elm make --optimize`: `main.js` for
  the home page, `essay.js`, `study.js`, `zone.js`, `wheel.js`,
  `bridgefund.js` and `stormlake.js` for the writing, `writing.js` and `notfound.js` for the index and the 404, and
  `trustcore/app.js` for the Trustcore page. A page loads only its own, so
  the home page doesn't download every essay
- JORN's `client/jorn.js` as `jorn.js`, so the patcher and the Elm side always
  match
- with `--minify`, every one of those scripts minified with terser, to about
  a quarter of its size
- `sitemap.xml`, made from the same list as the pages
- `feed.xml`, the RSS feed, made from the list of pieces that live on this site.
  A piece in `pieces` in `src/Site.elm` gets its page and its feed entry together

Every URL a page loads a script or the stylesheet from gets a hash of that
file's contents. GitHub Pages caches files for ten minutes, so without it a
returning visitor could get new HTML with an old `main.js`. It checks every
path before it writes anything, and only replaces `build/` once the new one is
whole.

It compiles with the `elm` and `terser` that npm installed in `node_modules`,
or else the ones on your PATH.

In the browser, `start` adopts each page's HTML: every node of the prebuilt
page stays and only gets its handlers, so nothing is rebuilt on load.

## Upgrade JORN

The submodule is pinned, so a new JORN release only lands when you move it:

```bash
git -C jorn fetch origin
git -C jorn checkout <tag or commit>
npx elm-test && node jorn/cli/jorn.ts build
git add jorn && git commit -m "Bump Jorn"
```

## Check it still works

```bash
npx elm-test
```

Runs every page in `tests/PagesTest.elm` with `Jorn.Dev.Simulate`, without a
browser or a build. Each page starts in both themes and switches between
them. On the home page it clicks every filter and checks that only that
button is on and the work list narrows, clicks the testimonial arrows, which
have to have handlers, and checks that every link in the top bar has a
section to land on. It also checks the links between pages: each piece to
the index, the index to each piece, the not-found page back home.
`Jorn.Dev.Query` finds what to click and what to check, by class, text and
`aria-label`.

`tests/TrustcoreTest.elm` does the same for the Trustcore page: the request
in its hero, every step of the demo, the log check passing and failing, and
the kinds of office. It also checks that no page of the portfolio links to
it.

## Preview

```bash
node jorn/cli/jorn.ts dev
```

Builds the site, serves `build/` on http://localhost:1234, and builds it
again and reloads the page whenever a file in the project or in JORN changes.
A change that doesn't compile is reported there, and the last good build
stays up.

## Deploy

Push to `main`. The `pages` workflow checks out the JORN submodule, runs the
tests and `jorn build --minify`, and deploys `build/` to GitHub Pages. Pull
requests get the same tests and build, without the deploy.

`build/` is a static folder with no server requirements, so it can also be
uploaded anywhere by hand. Nothing in it needs API keys or fetches fonts from
anywhere.

## The Trustcore page

https://bazylhorsey.github.io/trustcore/ is the landing page for Trustcore,
my company. It is unlisted for now: it isn't in `pages`, so it isn't in the
sitemap or `llms.txt`, it tells search engines not to index it, and nothing
on the portfolio links to it (a test checks that). Link it by adding it to
the top bar or the work list once it should be found.

It wears Trustcore's brand, not the portfolio's, so it is the one exception
to rule 4 below: its own stylesheet and three self-hosted typefaces
(Instrument Serif, Inter Tight, JetBrains Mono, all OFL) in
`public/trustcore/`. Everything it does is Elm with no effects. Its only
script of its own is the `start` call, in TypeScript: `src/TrustcorePage.ts`,
which `jorn build` compiles to `/trustcore/start.js` by taking its types
out. `tsconfig.json` points `/jorn.js` at JORN's `client/jorn.ts`, so an
editor or `tsc` checks it. The command that runs the demo has no copy
button, since that would need a script of its own: one click selects it,
in CSS. Its demo is the
output of `go run ./examples/demo` in
[trustcore-open](https://github.com/bazylhorsey/trustcore-open), shortened;
change it there first. Its share card is `public/og/trustcore.png`.

## Rules for editing it

1. **Content lives in `src/Main.elm`, not in markup.** The lists at the top of
   the file (`proof`, `cases`, `work`, `roles`, `testimonials`, `tracks`) are
   plain data. Add a project, a role, a song there rather than building nodes
   by hand. The written pieces and the podcasts are the same kind of list in
   `src/Writing.elm`, because more than one page shows them. `featured` there
   picks what the home page lists.
2. **The page is in the order a reader needs it.** Who and four numbers, what
   shipped, the writing, the claim, who vouches for it, then the record: the
   path and open source. Every number in `proof` and `cases` agrees with the
   resume, the claim section and `roles`. Change one and change the others.
3. **Pages live in `src/Site.elm`.** Each page's title, description, Open Graph
   tags, share card and JSON-LD are in `pages` there, and the sitemap is made
   from the same list. A new page is a module with its own `page` and `main`,
   like `src/WheelPage.elm`, an entry in `pages`, and a `Static.compile` for
   its script. A new piece of writing goes in `pieces` instead, which also
   puts it in the feed, and gets a row in `src/Writing.elm` and a share card
   (see `og/README.md`).
4. **One font file, the rest system.** Big Shoulders Display (OFL, self-hosted,
   29 KB) for headlines and big figures only. `system-ui` for prose,
   `ui-monospace` for metadata, dates, statuses and labels.
5. **Nothing under 12px.** Labels are `0.75rem` at the smallest. Text inside a
   drawing is sized in the drawing's own units, so it's set a step up
   wherever the drawing is shown smaller than it's drawn. The bright orange
   is for big figures and fills only; small text in orange uses the darker
   `--accent-text`.
6. **No dependencies.** No npm packages, no CDN, no analytics. The only
   requests the deployed page makes are its own files.
7. **No em dashes.** Sentence breaks, colons, commas, or parentheses. This
   applies to the copy in here too.
8. **Use the element helpers.** Since Jorn v0.1, `Jorn.Element.Html` has a
   function for every HTML element, so write `Html.blockquote`, not
   `Element.element "blockquote"`.
9. **Elm first.** The theme and the testimonial strip are Elm: the stylesheet
   colors `<html>` from the page's theme class, and the strip scrolls with
   `Browser.Dom`. The only JavaScript, in `src/Site.elm`, is what Elm has no
   API for: reading and saving the theme in the browser's storage (one line
   in the head, so a saved pick shows from the first paint), and the
   `start` call that hands the page to Jorn.
