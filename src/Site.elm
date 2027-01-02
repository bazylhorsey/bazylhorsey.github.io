port module Site exposing (main)

{-| The portfolio as a static site, which `jorn build` writes to `build/`:

  - the home page, a page for each piece of writing, the writing index and
    the not-found page, each a whole document with the app's view already
    inside `#app`, so crawlers and link previews that never run JavaScript
    still get the whole page
  - the stylesheet, font, icons and crawler files from `public/`
  - each page's program, compiled to a script of its own (`/main.js` for
    the home page), next to Jorn's patcher at `/jorn.js`
  - a sitemap and an RSS feed, made from the same lists as the pages
  - Trustcore's landing page at `/trustcore/`, with a head of its own and
    none of the portfolio's frame, unlisted until it's ready to be found

`jorn build` adds a hash of each script and stylesheet to the URLs that
refer to it, so a returning visitor never gets new HTML with an old script.

In the browser, each page starts the app and Jorn adopts the page's HTML:
every node that fits the first view stays and gets its handlers, so nothing
on screen is rebuilt. The theme is the one flag the HTML can't know, so only
the nodes that show it change once the app starts.

The theme and the testimonial strip are Elm. The only JavaScript the site
writes is what Elm has no API for: reading and writing the saved theme in the
browser's storage, and the `start` call that hands the page to Jorn.

-}

import BridgeFund
import BridgeFundPage
import Card
import CaseStudy
import Essay
import EssayPage
import Feed
import Jorn.Attribute as Attr
import Jorn.Element as Element exposing (Element)
import Jorn.Element.Html as Html
import Jorn.Static as Static
import Json.Encode as Encode exposing (Value)
import Main
import NotFound
import PhantomZone
import Shell
import StormLake
import StormLakePage
import StudyPage
import Trustcore
import Url
import Wheel
import WheelPage
import WritingIndex
import ZonePage


port toJorn : Value -> Cmd msg


site : String
site =
    "https://bazylhorsey.github.io"


main : Static.Program
main =
    Static.site toJorn
        { url = site
        , pages = List.map render pages ++ [ trustcore ]
        , assets =
            [ Static.copy "public" "/"

            -- Older iOS asks for the -precomposed name first. Same image.
            , Static.copy "public/apple-touch-icon.png" "/apple-touch-icon-precomposed.png"
            , Static.compile "src/Main.elm" "/main.js"
            , Static.compile "src/EssayPage.elm" "/essay.js"
            , Static.compile "src/StudyPage.elm" "/study.js"
            , Static.compile "src/ZonePage.elm" "/zone.js"
            , Static.compile "src/WheelPage.elm" "/wheel.js"
            , Static.compile "src/BridgeFundPage.elm" "/bridgefund.js"
            , Static.compile "src/StormLakePage.elm" "/stormlake.js"
            , Static.compile "src/WritingIndex.elm" "/writing.js"
            , Static.compile "src/NotFound.elm" "/notfound.js"
            , Static.compile "src/TrustcorePage.elm" "/trustcore/app.js"
            , Static.compile "src/TrustcorePage.ts" "/trustcore/start.js"
            , Static.file "/sitemap.xml" sitemap
            , Static.file Feed.path feed
            ]
        }



-- PAGES


{-| One page: which program it holds, and what its head tells search
engines and link previews. `updated` is the last time its content changed,
for the sitemap. A page that isn't `listed` stays out of the sitemap and
asks not to be indexed, which is the not-found page. `image` is the page's
share card, one of those `src/Cards.elm` draws: the name card for the home
page, and a card with its own title for each piece of writing.
-}
type alias Page =
    { app : App
    , path : String
    , title : String
    , description : String
    , preview : String
    , image : String
    , imageAlt : String
    , kind : String
    , schema : String -> List Value
    , updated : String
    , listed : Bool
    }


{-| A piece of writing. `published` is the day it came out, for its JSON-LD and
the feed.
-}
type alias Piece =
    { app : App
    , title : String
    , path : String
    , published : String
    , updated : String
    , description : String
    }


{-| A page's program: what Elm calls it, the script it's compiled to, and
its first view with the given flags, which is the page's HTML.
-}
type alias App =
    { program : String
    , script : String
    , view : Value -> Element ()
    }


app : String -> String -> Shell.Page page msg -> App
app program script page =
    { program = program
    , script = script
    , view = \appFlags -> Element.map (\_ -> ()) (Shell.view page (Shell.init page appFlags))
    }


pages : List Page
pages =
    home
        :: List.map article pieces
        ++ [ plain (app "WritingIndex" "/writing.js" WritingIndex.page)
                { title = WritingIndex.title
                , path = WritingIndex.slug
                , description = WritingIndex.description
                , updated = "2027-01-02"
                , listed = True
                }
           , plain (app "NotFound" "/notfound.js" NotFound.page)
                { title = NotFound.title
                , path = NotFound.slug
                , description = NotFound.description
                , updated = "2026-12-11"
                , listed = False
                }
           ]


{-| The writing that lives on this site. Each piece gets a page and a place in
the feed at `/feed.xml`.
-}
pieces : List Piece
pieces =
    [ { app = app "EssayPage" "/essay.js" EssayPage.page
      , title = Essay.title
      , path = Essay.slug
      , published = Essay.date
      , updated = "2026-12-11"

      -- Words from the essay itself.
      , description =
            "A forward deployed engineer isn't defined by where they sit. They're "
                ++ "defined by where their attention goes when nobody is directing it."
      }
    , { app = app "StudyPage" "/study.js" StudyPage.page
      , title = CaseStudy.title
      , path = CaseStudy.slug
      , published = CaseStudy.date
      , updated = "2026-12-11"
      , description =
            "How to analyze the ROI of computer vision working next to human "
                ++ "inspectors in industrial quality control. With a model you can push on."
      }
    , { app = app "ZonePage" "/zone.js" ZonePage.page
      , title = PhantomZone.title
      , path = PhantomZone.slug
      , published = PhantomZone.date
      , updated = "2026-12-11"
      , description =
            "How to boot an air-gapped GPU node so the model and the customer's "
                ++ "data never touch memory until the machine proves what it is."
      }
    , { app = app "WheelPage" "/wheel.js" WheelPage.page
      , title = Wheel.title
      , path = Wheel.slug
      , published = Wheel.date
      , updated = "2026-12-11"

      -- Words from the essay itself.
      , description =
            "For about five thousand years nearly every wheel we built took a "
                ++ "burden off somebody. This one takes something we wanted to "
                ++ "carry."
      }
    , { app = app "BridgeFundPage" "/bridgefund.js" BridgeFundPage.page
      , title = BridgeFund.title
      , path = BridgeFund.slug
      , published = BridgeFund.date
      , updated = "2026-12-28"
      , description =
            "Storm Lake, Iowa suspended its nonprofit grants for a year. A one-time "
                ++ "$10,000 match from the city would start a drive for $25,000 from "
                ++ "donors to cover the gap."
      }
    , { app = app "StormLakePage" "/stormlake.js" StormLakePage.page
      , title = StormLake.title
      , path = StormLake.slug
      , published = StormLake.date
      , updated = "2026-12-28"
      , description =
            "A call for a two-year pilot in Storm Lake, Iowa: set aside $35,000 "
                ++ "a year and let residents decide what to do with it, including "
                ++ "whether to spend it at all."
      }
    ]


home : Page
home =
    { app = app "Main" "/main.js" Main.page
    , path = "/"
    , title = "Bazyl Horsey: applied AI, agentic systems, physical AI, edge inference"
    , description =
        "Bazyl Horsey, hands-on, two-time VC-backed CTO. Production "
            ++ "AI built from zero and deployed on customer sites: agentic "
            ++ "systems, physical AI and edge inference."
    , preview =
        "Hands-on, two-time VC-backed CTO. I build production AI from zero and "
            ++ "deploy it on customer sites that don't cooperate."
    , image = nameCard
    , imageAlt =
        "Bazyl Horsey. Hands-on, two-time VC-backed CTO. Production AI on "
            ++ "customer sites that don't cooperate."
    , kind = "website"
    , schema = \_ -> [ website, person ]
    , updated = "2026-12-29"
    , listed = True
    }


{-| The share card with my name on it, for every page that isn't a piece of
writing. It got a new address when it was redrawn in the site's display face,
so a preview fetches the new card where it would have shown a cached copy of
the old one. The old card stays at `/og.png`, where nothing here points any
more, so an old link to the image itself still resolves.
-}
nameCard : String
nameCard =
    Card.image "/"


{-| A piece of writing gets its own title in front of my name, its words as
the description, its own share card, and one Article block in JSON-LD.
-}
article : Piece -> Page
article piece =
    let
        full =
            piece.title ++ " | Bazyl Horsey"

        -- "/writing/escapes-multiply/" has its card at
        -- "/og/escapes-multiply.png".
        card =
            Card.image piece.path
    in
    { app = piece.app
    , path = piece.path
    , title = full
    , description = piece.description
    , preview = piece.description
    , image = card
    , imageAlt = full
    , kind = "article"
    , schema =
        \address ->
            [ Encode.object
                [ ( "@context", Encode.string "https://schema.org" )
                , ( "@type", Encode.string "Article" )
                , ( "headline", Encode.string piece.title )
                , ( "description", Encode.string piece.description )
                , ( "datePublished", Encode.string piece.published )
                , ( "url", Encode.string address )
                , ( "mainEntityOfPage", Encode.string address )
                , ( "image", Encode.string (site ++ card) )
                , ( "author", author )
                ]
            ]
    , updated = piece.updated
    , listed = True
    }


{-| A page that is neither the home page nor a piece of writing: the
writing index and the not-found page. Its title goes in front of my name,
and it has no structured data of its own.
-}
plain :
    App
    -> { title : String, path : String, description : String, updated : String, listed : Bool }
    -> Page
plain program piece =
    let
        full =
            piece.title ++ " | Bazyl Horsey"
    in
    { app = program
    , path = piece.path
    , title = full
    , description = piece.description
    , preview = piece.description
    , image = nameCard
    , imageAlt = full
    , kind = "website"
    , schema = \_ -> []
    , updated = piece.updated
    , listed = piece.listed
    }



-- JSON-LD


website : Value
website =
    Encode.object
        [ ( "@context", Encode.string "https://schema.org" )
        , ( "@type", Encode.string "WebSite" )
        , ( "name", Encode.string "Bazyl Horsey" )
        , ( "alternateName", Encode.list Encode.string [ "Bazyl Horsey portfolio", "bazylhorsey" ] )
        , ( "url", Encode.string (site ++ "/") )
        ]


person : Value
person =
    Encode.object
        [ ( "@context", Encode.string "https://schema.org" )
        , ( "@type", Encode.string "Person" )
        , ( "name", Encode.string "Bazyl Horsey" )
        , ( "url", Encode.string (site ++ "/") )
        , ( "image", Encode.string (site ++ "/img/headshot.jpg") )
        , ( "jobTitle", Encode.string "Startup CTO" )
        , ( "description"
          , Encode.string
                ("Hands-on, two-time VC-backed CTO. Applied AI: agentic systems, "
                    ++ "physical AI and edge inference."
                )
          )
        , ( "email", Encode.string "mailto:bhorsey16@gmail.com" )
        , ( "alumniOf"
          , Encode.object
                [ ( "@type", Encode.string "CollegeOrUniversity" )
                , ( "name", Encode.string "Buena Vista University" )
                ]
          )
        , ( "knowsAbout"
          , Encode.list Encode.string
                [ "Applied AI"
                , "Physical AI"
                , "Computer vision"
                , "Edge inference"
                , "Agentic systems"
                , "Elm"
                , "Gleam"
                , "Rust"
                , "ISO 27001"
                ]
          )
        , ( "sameAs"
          , Encode.list Encode.string
                [ "https://github.com/bazylhorsey"
                , "https://www.linkedin.com/in/bazyl-horsey-075506139"
                , "https://orcid.org/0009-0000-4566-0406"
                , "https://bazyl-25260.medium.com/"
                ]
          )
        ]


author : Value
author =
    Encode.object
        [ ( "@type", Encode.string "Person" )
        , ( "name", Encode.string "Bazyl Horsey" )
        , ( "url", Encode.string (site ++ "/") )
        ]



-- DOCUMENT


render : Page -> Static.Page
render page =
    Static.page page.path (\url -> document page (Url.toString url))


document : Page -> String -> Element ()
document page address =
    Html.html [ Attr.lang "en" ]
        [ Html.head [] (head page address)
        , Html.body []
            [ Html.div [ Attr.id "app" ] [ page.app.view flags ]
            , Html.script [ Attr.src page.app.script ] []
            , Html.script [ Attr.type_ "module" ] [ Element.text (startScript page) ]
            ]
        ]


head : Page -> String -> List (Element msg)
head page address =
    [ Html.meta [ Attr.charset "utf-8" ]
    , named "viewport" "width=device-width, initial-scale=1"
    , Html.title [] [ Element.text page.title ]
    , named "description" page.description
    , named "author" "Bazyl Horsey"
    , named "google-site-verification" "pCBUs-DvRU_M1nsCISROveFNAPi69KRRPH-yuzxPv-k"
    , named "color-scheme" "light dark"
    , og "og:type" page.kind
    , og "og:site_name" "Bazyl Horsey"
    , og "og:title" page.title
    , og "og:description" page.preview
    , og "og:url" address
    , Html.link [ Attr.rel "canonical", Attr.href address ]

    -- How a feed reader finds the feed from any page's address.
    , Html.link
        [ Attr.rel "alternate"
        , Attr.type_ "application/rss+xml"
        , Attr.title Feed.title
        , Attr.href Feed.path
        ]
    , og "og:image" (site ++ page.image)
    , og "og:image:width" "1200"
    , og "og:image:height" "630"
    , og "og:image:alt" page.imageAlt
    , named "twitter:card" "summary_large_image"
    , chrome "light" "#ebe8df"
    , chrome "dark" "#141210"
    ]
        ++ robots page
        ++ List.map jsonLd (page.schema address)
        ++ [ Html.link [ Attr.rel "icon", Attr.href "/favicon.ico", Attr.sizes "48x48" ]
           , Html.link [ Attr.rel "icon", Attr.href "/favicon-192.png", Attr.type_ "image/png", Attr.sizes "192x192" ]
           , Html.link [ Attr.rel "icon", Attr.href "/favicon.svg", Attr.type_ "image/svg+xml" ]
           , Html.link [ Attr.rel "apple-touch-icon", Attr.href "/apple-touch-icon.png" ]
           , Html.link
                [ Attr.rel "preload"
                , Attr.href "/fonts/bigshoulders.woff2"
                , Attr.as_ "font"
                , Attr.type_ "font/woff2"
                , Attr.crossorigin "anonymous"
                ]
           , Html.link [ Attr.rel "stylesheet", Attr.href "/portfolio.css" ]
           , Html.script [] [ Element.text themeScript ]
           ]


named : String -> String -> Element msg
named key value =
    Html.meta [ Attr.name key, Attr.content value ]


{-| The browser chrome's color, in the OS's light or dark mode.
-}
chrome : String -> String -> Element msg
chrome scheme color =
    Html.meta
        [ Attr.name "theme-color"
        , Attr.attribute "media" ("(prefers-color-scheme: " ++ scheme ++ ")")
        , Attr.content color
        ]


{-| Only the not-found page says anything to crawlers: don't index it, but
follow its links.
-}
robots : Page -> List (Element msg)
robots page =
    if page.listed then
        []

    else
        [ named "robots" "noindex, follow" ]


og : String -> String -> Element msg
og key value =
    Html.meta [ Attr.attribute "property" key, Attr.content value ]


jsonLd : Value -> Element msg
jsonLd value =
    Html.script [ Attr.type_ "application/ld+json" ] [ Element.text (Encode.encode 2 value) ]


{-| What each page's HTML is built from. The only flags are about the theme,
which only the visitor's browser knows, so the HTML is `Shell.Unset`.
-}
flags : Value
flags =
    Encode.object []


{-| Runs in the head, before anything paints: put a saved pick on `<html>`,
so a visitor who chose against their OS never sees the other theme flash by
before the app starts. The stylesheet does the rest, and follows the OS
when nothing was saved.
-}
themeScript : String
themeScript =
    """
try {
  var saved = localStorage.getItem("theme");
  if (saved) document.documentElement.dataset.theme = saved;
} catch (e) {}
"""


{-| Starts the app over the page with what only the browser knows, and
registers `save`, which `Shell.update` sends to remember the theme.
-}
startScript : Page -> String
startScript page =
    """
import { start } from "/jorn.js";

start(Elm."""
        ++ page.app.program
        ++ """, document.getElementById("app"), {
  flags: {
    saved: document.documentElement.dataset.theme || null,
    dark: matchMedia("(prefers-color-scheme: dark)").matches,
  },
  effects: {
    save: ({ key, value }) => {
      try {
        localStorage.setItem(key, value);
      } catch (e) {}
    },
  },
});
"""



-- TRUSTCORE


{-| Trustcore's landing page. It is the company's page, not a piece of mine,
so it has its own head, stylesheet, icon and share card, and none of the
portfolio's frame or theme script. Everything it does is Elm. Its one
script of its own, the call that starts it, is TypeScript, in
`src/TrustcorePage.ts`, which `jorn build` compiles to `/trustcore/start.js`.

It is unlisted until it's ready to be found: it isn't one of `pages`, so
it stays out of the sitemap, it asks search engines not to index it, and
nothing else on the site links to it (`tests/TrustcoreTest.elm` checks).

-}
trustcore : Static.Page
trustcore =
    Static.page Trustcore.path
        (\url ->
            Html.html [ Attr.lang "en" ]
                [ Html.head [] (trustcoreHead (Url.toString url))
                , Html.body []
                    [ Html.div [ Attr.id "app" ] [ Element.map (\_ -> ()) (Trustcore.view Trustcore.init) ]
                    , Html.script [ Attr.src "/trustcore/app.js" ] []
                    , Html.script [ Attr.type_ "module", Attr.src "/trustcore/start.js" ] []
                    ]
                ]
        )


trustcoreHead : String -> List (Element msg)
trustcoreHead address =
    [ Html.meta [ Attr.charset "utf-8" ]
    , named "viewport" "width=device-width, initial-scale=1"
    , Html.title [] [ Element.text Trustcore.title ]
    , named "description" Trustcore.description
    , named "robots" "noindex, nofollow"
    , named "color-scheme" "light"
    , named "theme-color" "#0A1F35"
    , og "og:type" "website"
    , og "og:site_name" "Trustcore"
    , og "og:title" Trustcore.title
    , og "og:description" Trustcore.description
    , og "og:url" address
    , og "og:image" (site ++ "/og/trustcore.png")
    , og "og:image:width" "1200"
    , og "og:image:height" "630"
    , og "og:image:alt" "Trustcore. AI that stays in the office. Proof anyone can check."
    , named "twitter:card" "summary_large_image"
    , Html.link [ Attr.rel "icon", Attr.href "/trustcore/favicon.svg", Attr.type_ "image/svg+xml" ]
    , Html.link [ Attr.rel "icon", Attr.href "/trustcore/favicon-48.png", Attr.type_ "image/png", Attr.sizes "48x48" ]
    , Html.link [ Attr.rel "apple-touch-icon", Attr.href "/trustcore/apple-touch-icon.png" ]
    , font "/trustcore/fonts/instrument-serif.woff2"
    , font "/trustcore/fonts/inter-tight.woff2"
    , Html.link [ Attr.rel "stylesheet", Attr.href "/trustcore/trustcore.css" ]
    ]


font : String -> Element msg
font href =
    Html.link
        [ Attr.rel "preload"
        , Attr.href href
        , Attr.as_ "font"
        , Attr.type_ "font/woff2"
        , Attr.crossorigin "anonymous"
        ]



-- SITEMAP


sitemap : String
sitemap =
    "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n"
        ++ "<urlset xmlns=\"http://www.sitemaps.org/schemas/sitemap/0.9\">\n"
        ++ String.concat (List.map sitemapEntry (List.filter .listed pages))
        ++ "</urlset>\n"


sitemapEntry : Page -> String
sitemapEntry page =
    "  <url>\n"
        ++ ("    <loc>" ++ site ++ page.path ++ "</loc>\n")
        ++ ("    <lastmod>" ++ page.updated ++ "</lastmod>\n")
        ++ "  </url>\n"



-- FEED


feed : String
feed =
    Feed.rss
        { site = site, home = WritingIndex.slug, description = WritingIndex.description }
        (List.map
            (\piece ->
                { title = piece.title
                , path = piece.path
                , description = piece.description
                , published = piece.published
                }
            )
            pieces
        )
