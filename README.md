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
├── jorn/             JORN, as a git submodule pinned to one commit
├── src/
│   ├── Shell.elm     what every page shares: theme, top bar, footer
│   ├── Main.elm      the home page: model, update, view, content
│   ├── EssayPage.elm, StudyPage.elm, ZonePage.elm, WheelPage.elm
│   │                 one program per piece of writing, each its own script
│   ├── Site.elm      the static site: every page's head and HTML, the sitemap
│   ├── Essay.elm     /writing/distracted-forward-deployed-officer/
│   ├── CaseStudy.elm /writing/escapes-multiply/
│   ├── PhantomZone.elm /writing/phantom-zone-for-ai/
│   └── Wheel.elm     /writing/passion-of-the-wheel/
├── public/           the stylesheet, font, icons and crawler files, copied as is
├── tests/            every page, started and clicked in elm-test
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
node jorn/cli/jorn.mjs build --minify
```

That is `jorn build`, from the same JORN commit as the Elm side. It runs
`src/Site.elm` in Node and writes `build/`:

- each page, with the app's view already in its HTML, so crawlers and link
  previews that never run JavaScript get the whole page
- everything in `public/`
- each page's program, compiled with `elm make --optimize`: `main.js` for
  the home page, and `essay.js`, `study.js`, `zone.js` and `wheel.js`. A
  page loads only its own, so the home page doesn't download every essay
- JORN's `client/jorn.js` as `jorn.js`, so the patcher and the Elm side always
  match
- with `--minify`, every one of those scripts minified with terser, to about
  a quarter of its size
- `sitemap.xml`, made from the same list as the pages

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
npx elm-test && node jorn/cli/jorn.mjs build
git add jorn && git commit -m "Bump Jorn"
```

## Check it still works

```bash
npx elm-test
```

Runs every page in `tests/PagesTest.elm` with `Jorn.Dev.Simulate`, without a
browser or a build. Each page starts in both themes and switches between
them. On the home page it clicks every filter and checks that only that
button is on and the work list narrows, and clicks the testimonial arrows,
which have to have handlers. `Jorn.Dev.Query` finds what to click and what to
check, by class, text and `aria-label`.

## Preview

```bash
node jorn/cli/jorn.mjs dev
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

## Rules for editing it

1. **Content lives in `src/Main.elm`, not in markup.** The lists at the top of
   the file (`metrics`, `work`, `roles`, `posts`, `podcasts`, `testimonials`,
   `tracks`) are plain data. Add a project, a role, a song there rather than
   building nodes by hand.
2. **Pages live in `src/Site.elm`.** Each page's title, description, Open Graph
   tags and JSON-LD are in `pages` there, and the sitemap is made from the same
   list. A new page is a module with its own `page` and `main`, like
   `src/WheelPage.elm`, an entry in `pages`, and a `Static.compile` for its
   script.
3. **One font file, the rest system.** Big Shoulders Display (OFL, self-hosted,
   29 KB) for headlines and big figures only. `system-ui` for prose,
   `ui-monospace` for metadata, dates, statuses and labels.
4. **No dependencies.** No npm packages, no CDN, no analytics. The only
   requests the deployed page makes are its own four files.
5. **No em dashes.** Sentence breaks, colons, commas, or parentheses. This
   applies to the copy in here too.
6. **Use the element helpers.** Since Jorn v0.1, `Jorn.Element.Html` has a
   function for every HTML element, so write `Html.blockquote`, not
   `Element.element "blockquote"`. Anything that belongs to the browser rather
   than the tree (the theme on `<html>`, scrolling the testimonial strip) goes
   out as an `Effect.client` that the page script in `src/Site.elm` registers.
