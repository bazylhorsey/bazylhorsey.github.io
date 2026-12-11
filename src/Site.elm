port module Site exposing (main)

{-| The portfolio as a static site, which `jorn build` writes to `build/`:

  - the home page, a page for each piece of writing, the writing index and
    the not-found page, each a whole document with the app's view already
    inside `#app`, so crawlers and link previews that never run JavaScript
    still get the whole page
  - the stylesheet, font, icons and crawler files from `public/`
  - each page's program, compiled to a script of its own (`/main.js` for
    the home page), next to Jorn's patcher at `/jorn.js`
  - a sitemap, made from the same list as the pages

`jorn build` adds a hash of each script and stylesheet to the URLs that
refer to it, so a returning visitor never gets new HTML with an old script.

In the browser, each page starts the app with the same flags its HTML was
built from, and Jorn adopts the page's HTML: every node that fits the first
view stays and gets its handlers, so nothing on screen is rebuilt. The theme
is the one flag the HTML can't know, so only the nodes that show it change
for a night-mode visitor.

-}

import CaseStudy
import Essay
import EssayPage
import Jorn.Attribute as Attr
import Jorn.Element as Element exposing (Element)
import Jorn.Element.Html as Html
import Jorn.Static as Static
import Json.Encode as Encode exposing (Value)
import Main
import NotFound
import PhantomZone
import Shell
import StudyPage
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
        , pages = List.map render pages
        , assets =
            [ Static.copy "public" "/"

            -- Older iOS asks for the -precomposed name first. Same image.
            , Static.copy "public/apple-touch-icon.png" "/apple-touch-icon-precomposed.png"
            , Static.compile "src/Main.elm" "/main.js"
            , Static.compile "src/EssayPage.elm" "/essay.js"
            , Static.compile "src/StudyPage.elm" "/study.js"
            , Static.compile "src/ZonePage.elm" "/zone.js"
            , Static.compile "src/WheelPage.elm" "/wheel.js"
            , Static.compile "src/WritingIndex.elm" "/writing.js"
            , Static.compile "src/NotFound.elm" "/notfound.js"
            , Static.file "/sitemap.xml" sitemap
            ]
        }



-- PAGES


{-| One page: which program it holds, and what its head tells search
engines and link previews. `updated` is the last time its content changed,
for the sitemap. A page that isn't `listed` stays out of the sitemap and
asks not to be indexed, which is the not-found page. `image` is the page's
share card, from `og/card.html`: the name card for the home page, and a card
with its own title for each piece of writing.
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
    [ home
    , article (app "EssayPage" "/essay.js" EssayPage.page)
        { title = Essay.title
        , path = Essay.slug
        , published = Essay.date
        , updated = "2026-12-11"

        -- Words from the essay itself.
        , description =
            "A forward deployed engineer isn't defined by where they sit. They're "
                ++ "defined by where their attention goes when nobody is directing it."
        }
    , article (app "StudyPage" "/study.js" StudyPage.page)
        { title = CaseStudy.title
        , path = CaseStudy.slug
        , published = CaseStudy.date
        , updated = "2026-12-11"
        , description =
            "How to analyze the ROI of computer vision working next to human "
                ++ "inspectors in industrial quality control. With a model you can push on."
        }
    , article (app "ZonePage" "/zone.js" ZonePage.page)
        { title = PhantomZone.title
        , path = PhantomZone.slug
        , published = PhantomZone.date
        , updated = "2026-12-11"
        , description =
            "How to boot an air-gapped GPU node so the model and the customer's "
                ++ "data never touch memory until the machine proves what it is."
        }
    , article (app "WheelPage" "/wheel.js" WheelPage.page)
        { title = Wheel.title
        , path = Wheel.slug
        , published = Wheel.date
        , updated = "2026-12-11"

        -- Words from the essay itself.
        , description =
            "For about five thousand years nearly every wheel we built took a "
                ++ "burden off somebody. This one takes something we wanted to "
                ++ "carry."
        }
    , plain (app "WritingIndex" "/writing.js" WritingIndex.page)
        { title = WritingIndex.title
        , path = WritingIndex.slug
        , description = WritingIndex.description
        , updated = "2026-12-11"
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


home : Page
home =
    { app = app "Main" "/main.js" Main.page
    , path = "/"
    , title = "Bazyl Horsey: applied AI, agentic systems, edge inference"
    , description =
        "Bazyl Horsey, hands-on, two-time VC-backed CTO in Chicago. Production "
            ++ "AI built from zero and deployed on customer sites: agentic "
            ++ "systems and edge inference."
    , preview =
        "Hands-on, two-time VC-backed CTO. I build production AI from zero and "
            ++ "deploy it on customer sites that don't cooperate. Chicago, IL."
    , image = nameCard
    , imageAlt =
        "Bazyl Horsey. Hands-on, two-time VC-backed CTO. Production AI on "
            ++ "customer sites that don't cooperate."
    , kind = "website"
    , schema = \_ -> [ website, person ]
    , updated = "2026-12-11"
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
    "/og/home.png"


{-| A piece of writing gets its own title in front of my name, its words as
the description, its own share card, and one Article block in JSON-LD.
-}
article :
    App
    -> { title : String, path : String, published : String, updated : String, description : String }
    -> Page
article program piece =
    let
        full =
            piece.title ++ " | Bazyl Horsey"

        -- "/writing/escapes-multiply/" has its card at
        -- "/og/escapes-multiply.png".
        card =
            "/og/"
                ++ (piece.path
                        |> String.split "/"
                        |> List.filter (\part -> part /= "" && part /= "writing")
                        |> String.join "-"
                   )
                ++ ".png"
    in
    { app = program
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
                ("Hands-on, two-time VC-backed CTO. Applied AI: agentic systems "
                    ++ "and edge inference."
                )
          )
        , ( "email", Encode.string "mailto:bhorsey16@gmail.com" )
        , ( "address"
          , Encode.object
                [ ( "@type", Encode.string "PostalAddress" )
                , ( "addressLocality", Encode.string "Chicago" )
                , ( "addressRegion", Encode.string "IL" )
                , ( "addressCountry", Encode.string "US" )
                ]
          )
        , ( "alumniOf"
          , Encode.object
                [ ( "@type", Encode.string "CollegeOrUniversity" )
                , ( "name", Encode.string "Buena Vista University" )
                ]
          )
        , ( "knowsAbout"
          , Encode.list Encode.string
                [ "Applied AI"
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
    , og "og:image" (site ++ page.image)
    , og "og:image:width" "1200"
    , og "og:image:height" "630"
    , og "og:image:alt" page.imageAlt
    , named "twitter:card" "summary_large_image"
    , named "theme-color" "#ebe8df"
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


{-| What each page's HTML is built from. The only flag is the theme, which
only the visitor's browser knows, so the HTML is on paper.
-}
flags : Value
flags =
    Encode.object []


{-| Runs in the head, before anything paints, so the page is already in the
right theme when the body shows up.
-}
themeScript : String
themeScript =
    """
// Pick the theme before anything paints, so a dark-mode visitor never
// sees a flash of paper. A stored choice wins; otherwise follow the OS.
(function () {
  var stored = null;
  try {
    stored = localStorage.getItem("theme");
  } catch (e) {}
  var dark =
    stored === "night" ||
    (stored === null &&
      window.matchMedia &&
      matchMedia("(prefers-color-scheme: dark)").matches);
  document.documentElement.dataset.theme = dark ? "night" : "paper";
})();
"""


{-| Starts the app over the page, and registers the two client effects
`Shell.update` and `Main.update` send: the theme on `<html>`, and scrolling
the testimonials.
-}
startScript : Page -> String
startScript page =
    """
// Client mode: the Elm program runs right here in the page, and the same
// patcher a server component would use applies the diffs to the DOM.
// `start` is Jorn's runtime glue: mount, events, one render per frame.
import { start } from "/jorn.js";

const root = document.documentElement;
const themeColor = document.querySelector('meta[name="theme-color"]');
const paintChrome = (theme) => {
  root.dataset.theme = theme;
  themeColor.content = theme === "night" ? "#141210" : "#ebe8df";
};
paintChrome(root.dataset.theme === "night" ? "night" : "paper");

start(Elm."""
        ++ page.app.program
        ++ """, document.getElementById("app"), {
  flags: { dark: root.dataset.theme === "night" },
  effects: {
    // The theme lives in Elm. Mirror it onto <html> so the body
    // background, overscroll and browser chrome match, and remember
    // the visitor's choice.
    theme: (theme) => {
      paintChrome(theme);
      try {
        localStorage.setItem("theme", theme);
      } catch (e) {}
    },
    // Scrolling is the browser's job, not the tree's: move the
    // testimonial strip one card in the direction Elm asked for.
    nudgeSaid: (direction, { container }) => {
      const track = container.querySelector(".said-track");
      const card = track && track.querySelector(".said-card");
      if (!card) return;
      const step = card.getBoundingClientRect().width + parseFloat(getComputedStyle(track).columnGap || 0);
      const still = matchMedia("(prefers-reduced-motion: reduce)").matches;
      track.scrollBy({ left: direction * step, behavior: still ? "auto" : "smooth" });
    },
  },
});
"""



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
