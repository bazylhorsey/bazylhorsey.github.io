module Main exposing (Model, Msg, main, page)

{-| My portfolio.

Built on JORN, the Elm virtual DOM with a diff and a patch protocol
(github.com/bazylhorsey/jorn). Nothing on this page is hand-written markup:
every node is a value here, Jorn diffs the tree, and the browser applies only
what changed.

Two pieces of real state so the patch pipeline has something to do: the theme,
and the filter on the work list. Both are plain Elm values.

This is the home page. The theme, the top bar and the footer are in
`Shell`, which every page shares, and each piece of writing is a program of
its own, so this page's script carries none of their text.

`src/Site.elm` builds each page's HTML from `page`, with the same
flags the page later starts this program with.

-}

import CaseStudy
import Essay
import Jorn
import Jorn.Attribute as Attr
import Jorn.Effect as Effect exposing (Effect)
import Jorn.Element as Element exposing (Element)
import Jorn.Element.Html as Html
import Jorn.Element.Svg as Svg
import Jorn.Event as Events
import Json.Encode as Encode exposing (Value)
import PhantomZone
import Shell
import Wheel



-- MODEL


type Category
    = Framework
    | Tool
    | Upstream
    | Experiment


type Filter
    = Everything
    | Only Category


type alias Model =
    { filter : Filter }


type Msg
    = PickFilter Filter
    | NudgeSaid Int


init : Model
init =
    { filter = Everything }


{-| Scrolling the testimonial strip belongs to the browser, not the tree, so
it goes out as a client effect the page registers.
-}
update : Msg -> Model -> ( Model, Effect Msg )
update msg model =
    case msg of
        PickFilter filter ->
            ( { model | filter = filter }, Effect.none )

        NudgeSaid direction ->
            ( model, Effect.client "nudgeSaid" (Encode.int direction) )



-- CONTENT
-- Kept as data so the view stays about layout and the diff stays small.


type alias Item =
    { name : String
    , tags : List String
    , blurb : String
    , links : List ( String, String )
    , category : Category
    }


type alias Metric =
    { figure : String
    , caption : String
    }


type alias Role =
    { span : String
    , place : String
    , org : String
    , title : String
    , body : List String
    , figures : List Metric
    }


type alias Post =
    { date : String
    , outlet : String
    , title : String
    , gist : String
    , href : String
    }


type alias Piece =
    { kind : String
    , heading : String
    , body : String
    , href : String
    , label : String
    }


metrics : List Metric
metrics =
    [ { figure = "20", caption = "customer deployments, first commit to running on site" }
    , { figure = "9", caption = "engineers on the team, grown from solo" }
    , { figure = "3×", caption = "team throughput, to about 300 merged PRs a quarter" }
    , { figure = "131", caption = "versioned releases in a single quarter" }
    , { figure = "10.9→3", caption = "days, median time to close a bug" }
    , { figure = "3 min", caption = "median first response to a customer" }
    , { figure = "400→26", caption = "ms per inference after a model swap" }
    , { figure = "6×", caption = "less GPT spend on one feature, same output" }
    ]


work : List Item
work =
    [ { name = "Jorn"
      , tags = [ "elm", "1.0" ]
      , blurb =
            "Most web frameworks make you pick on day one where your app runs: "
                ++ "in the visitor's browser like React, on your server like Hotwire "
                ++ "or Livewire, or as a static site like Astro. Changing your mind "
                ++ "later means a rewrite. With Jorn the same app can do any of the "
                ++ "three, so that call waits until you deploy. Run it on a server "
                ++ "and there's no API to build, and private logic like pricing "
                ++ "never reaches the browser. This page runs on it."
      , links = [ ( "source on github", "https://github.com/bazylhorsey/jorn" ) ]
      , category = Framework
      }
    , { name = "memkv"
      , tags = [ "c", "postgres" ]
      , blurb =
            "A cache, counters, leaderboards and rate limits that live inside "
                ++ "Postgres, in shared memory, called from SQL. A cache sitting "
                ++ "next to your database can't commit with it, so a rollback "
                ++ "leaves behind a value that was never true. With memkv the "
                ++ "cache entry changes in the same transaction as the row, or "
                ++ "not at all. Runs on Postgres 17, 18 and 19 with no restart."
      , links = [ ( "source on github", "https://github.com/bazylhorsey/memkv" ) ]
      , category = Tool
      }
    , { name = "mcp-server-obsidian"
      , tags = [ "typescript", "22 stars" ]
      , blurb =
            "An MCP server that connects local and remote Obsidian vaults to "
                ++ "desktop AI tools: multi-vault switching, graph analysis, hybrid "
                ++ "search and backlinks."
      , links = [ ( "source on github", "https://github.com/bazylhorsey/mcp-server-obsidian" ) ]
      , category = Tool
      }
    , { name = "linear-to-github"
      , tags = [ "typescript" ]
      , blurb =
            "Moves a whole Linear workspace to GitHub Issues: comments, labels, "
                ++ "milestones, sub-issues, blocking relations and files. It plans "
                ++ "first like Terraform, and you can stop it anywhere and run it "
                ++ "again without duplicates."
      , links = [ ( "source on github", "https://github.com/bazylhorsey/linear-to-github" ) ]
      , category = Tool
      }
    , { name = "prompt-rust"
      , tags = [ "rust" ]
      , blurb =
            "Python's input() for Rust, on crates.io: print a prompt, read a "
                ++ "line, parse it into any type. It started as my feature request "
                ++ "in 2023 (rust-lang/rust#117852) and is now my API change "
                ++ "proposal to put it in the standard library, nominated for the "
                ++ "libs team to discuss."
      , links =
            [ ( "source on github", "https://github.com/bazylhorsey/prompt-rust" )
            , ( "the acp, libs-team #970", "https://github.com/rust-lang/libs-team/issues/970" )
            ]
      , category = Upstream
      }
    , { name = "Roboflow"
      , tags = [ "python" ]
      , blurb =
            "Roboflow's open-source inference server. Two QR code fixes: a "
                ++ "photo with no code in it no longer crashes the whole workflow, "
                ++ "and tilted codes get the right box. Then a v2 of the QR block "
                ++ "that enlarges the image first, so small codes get found. In "
                ++ "their Python SDK, long workflow definitions like ones with "
                ++ "custom Python blocks can be created again, instead of failing "
                ++ "on a URL that got too long."
      , links =
            [ ( "pr #3486, the two qr fixes", "https://github.com/roboflow/inference/pull/3486" )
            , ( "pr #3487, qr v2", "https://github.com/roboflow/inference/pull/3487" )
            , ( "pr #605, the sdk fix", "https://github.com/roboflow/roboflow-python/pull/605" )
            ]
      , category = Upstream
      }
    , { name = "iroh"
      , tags = [ "rust", "odin" ]
      , blurb =
            "n0's peer-to-peer library: dial a machine by its public key and "
                ++ "get a direct, encrypted connection. Moved its C binding up to "
                ++ "iroh 1.6.0 so it picks up the security fixes from 1.1.0, then "
                ++ "built an Odin SDK on top of that binding."
      , links =
            [ ( "pr #90 on iroh-c-ffi", "https://github.com/n0-computer/iroh-c-ffi/pull/90" )
            , ( "iroh-odin on github", "https://github.com/bazylhorsey/iroh-odin" )
            ]
      , category = Upstream
      }
    , { name = "Lustre"
      , tags = [ "gleam" ]
      , blurb =
            "Hayleigh Thompson's Gleam web framework. Two merged docs fixes, "
                ++ "and PRs that run the test suite on every push to main, make "
                ++ "the boolean attribute helper public, and check the Lustre "
                ++ "version when a server component mounts. Plus a server "
                ++ "component context fix that didn't land. Upkeep is hard. "
                ++ "Apparently I do it anyway."
      , links = [ ( "my prs on lustre", "https://github.com/lustre-labs/lustre/pulls?q=is%3Apr+author%3Abazylhorsey" ) ]
      , category = Upstream
      }
    , { name = "Frigate"
      , tags = [ "python" ]
      , blurb =
            "The open-source NVR. A merged fix to its auth cookie pattern, and "
                ++ "a fix for a shared-memory leak on skipped frames that wasn't "
                ++ "merged. Same class of bug as the day job, in someone else's "
                ++ "codebase."
      , links = [ ( "my prs on frigate", "https://github.com/blakeblackshear/frigate/pulls?q=is%3Apr+author%3Abazylhorsey" ) ]
      , category = Upstream
      }
    , { name = "FastAPI + SQLModel template"
      , tags = [ "python" ]
      , blurb =
            "An async FastAPI, SQLModel and Alembic project template with 1.2k "
                ++ "stars. Two merged PRs in 2022: ordering by any field in the "
                ++ "base CRUD, and a 409 for a duplicate key on create instead of "
                ++ "throwing a 500."
      , links = [ ( "my prs on the template", "https://github.com/vargasjona/fastapi-alembic-sqlmodel-async/pulls?q=is%3Apr+author%3Abazylhorsey" ) ]
      , category = Upstream
      }
    , { name = "astonish"
      , tags = [ "python" ]
      , blurb =
            "An early Lovable, built as a ChatGPT plugin: describe an app and "
                ++ "it writes the page, hosts it and hands back a URL. Demoed at "
                ++ "the 1871 OpenAI hackathon in Chicago in May 2023, while "
                ++ "plugins were still in developer preview."
      , links = [ ( "source on github", "https://github.com/bazylhorsey/astonish" ) ]
      , category = Experiment
      }
    ]


roles : List Role
roles =
    [ { span = "2023→2026"
      , place = "Chicago, IL"
      , org = "Arvist"
      , title = "CTO"
      , body =
            [ "Techstars '22, then a $4M seed led by Rackhouse. Took the "
                ++ "platform from first commit to about twenty customer "
                ++ "deployments across five product lines, including C.H. "
                ++ "Robinson, Nestlé, JTEKT and Neovia. Then led the "
                ++ "plug-and-play inspection product behind the pivot: installs "
                ++ "in a day, works with the cameras and systems a site already "
                ++ "has."
            , "Grew engineering from solo to nine across time zones and tripled "
                ++ "its throughput, to about 300 merged PRs a quarter. As CISO, "
                ++ "built the ISMS from nothing to ISO 27001:2022 and SOC 2 Type I "
                ++ "readiness."
            , "Designed and built the first claims agent (Claude over MCP), "
                ++ "which grew into Claims Management, its own product line. Still "
                ++ "hand-built core pieces that shipped: the encrypted edge OS "
                ++ "installer, direct WMS/ERP integrations and the alerting service. "
                ++ "Sole technical lead on a $1M+ DoD-funded MxD safety AI project."
            ]
      , figures = metrics
      }
    , { span = "2019→2022"
      , place = "Chicago, IL"
      , org = "Koloni"
      , title = "Software Manager → Application Manager → CTO"
      , body =
            [ "Smart-locker and mobility IoT, now Accessa, with a $1.3M seed led "
                ++ "by Jason Calacanis's Launch Fund. Part-time through college, CTO "
                ++ "from 2021, leading a team of five. Built the BLE SDKs and mobile "
                ++ "integrations behind the 2020 Smart Locker launch, which became "
                ++ "the core business."
            , "Led the hardware too: our own System on Module with BLE and LTE "
                ++ "for the lockers, and the APIs that wrapped it. The software "
                ++ "was the easy half."
            , "Also built a client's e-bike rental platform end to end: The Hub "
                ++ "NYC's iOS and Android app and its Stripe billing."
            ]
      , figures = []
      }
    , { span = "2020→2021"
      , place = "Storm Lake, IA"
      , org = "Levity"
      , title = "CEO"
      , body =
            [ "First startup out of Buena Vista's Foundry incubator. Sold and "
                ++ "scoped the client work, then led a team of six plus "
                ++ "contractors to build it, including Immersion Neuroscience's "
                ++ "customer frontend and the app for "
                ++ "Match-Learn-Launch, a $175,000 Google.org Impact Challenge "
                ++ "winner. Wound it down in 2021 and brought two of its engineers "
                ++ "to Koloni, which I count as the best outcome any of my "
                ++ "companies had."
            ]
      , figures = []
      }
    , { span = "2016→2020"
      , place = "Storm Lake, IA"
      , org = "Buena Vista University"
      , title = "BS Computer Science, minor in Communications"
      , body =
            [ "Dean's List. President of the Robotics Club. Collegiate wrestler, "
                ++ "which explains more about how I run engineering than any "
                ++ "conference talk does."
            ]
      , figures = []
      }
    ]


paper : Piece
paper =
    { kind = "peer reviewed / 2024 / second author"
    , heading = "Implementing concepts from green logistics in the turkey production supply chain"
    , body =
        "Frontiers in Sustainability 5:1416964. Modeled roughly 50% lower "
            ++ "emissions by rerouting livestock between brooders and "
            ++ "finishers with a Gurobi optimization over distance, "
            ++ "exclusivity, and capacity. The notebook is public, which is "
            ++ "the point of publishing."
    , href = "https://doi.org/10.3389/frsus.2024.1416964"
    , label = "read it in frontiers"
    }


podcasts : List Piece
podcasts =
    [ { kind = "signature spotlight / with mike whitmire"
      , heading = "From AI demo to production"
      , body =
            "Sonatafy's spotlight series, hosted by their CRO. Why AI pilots "
                ++ "stall before production, and the three groups that have to "
                ++ "say yes: executives who need KPIs that mean something, the "
                ++ "operators who use it every day, and the IT team behind a "
                ++ "thousand-question security review. Plus keeping edge "
                ++ "inference online when a forklift cuts the cable."
      , href = "https://youtu.be/VzDqFiSkzuU"
      , label = "watch on youtube"
      }
    , { kind = "bettertech / with colin mccarthy"
      , heading = "Are junior developers obsolete?"
      , body =
            "Where AI actually pays back, from admin work to writing code, and "
                ++ "the LLM unit economics most budgets miss. Open-weight and "
                ++ "on-prem models, why a demo only becomes a product once the "
                ++ "operators buy in, and what AI does to hiring junior developers "
                ++ "over the next few years. Plus the bus test I run before "
                ++ "handing AI more ownership."
      , href = "https://youtu.be/EaAD5_CzLFk"
      , label = "watch on youtube"
      }
    , { kind = "software leaders uncensored / with steve taplin"
      , heading = "Doesn't sugarcoat it"
      , body =
            "Academic burnout through to running engineering at Arvist. Why "
                ++ "scrappy beats flashy when you are building a team, and what "
                ++ "most CTOs get wrong about leadership. The episode title is the "
                ++ "whole review."
      , href = "https://youtu.be/mk7CKtatU8U"
      , label = "watch on youtube"
      }
    , { kind = "deep learning leaders / with eric landau"
      , heading = "Building Arvist, and what AI actually needs in a warehouse"
      , body =
            "Encord's show, hosted by their co-founder. Going deep on AI in "
                ++ "logistics: what it takes to get a model out of a notebook and "
                ++ "onto a dock, why the old boring methods still win more often "
                ++ "than the shiny new thing, and where quality assurance in "
                ++ "warehousing is heading."
      , href = "https://encord.com/deep-learning-leaders/"
      , label = "listen on encord"
      }
    ]


{-| Blog posts under my own byline, newest first.
-}
posts : List Post
posts =
    [ { date = Wheel.dateLabel
      , outlet = "essay"
      , title = Wheel.title
      , gist =
            "Nearly every wheel we built took a burden off somebody. This "
                ++ "one takes something we wanted to carry."
      , href = Wheel.slug
      }
    , { date = PhantomZone.dateLabel
      , outlet = "deep dive"
      , title = PhantomZone.title
      , gist =
            "How to boot an air-gapped GPU node so nothing touches memory until "
                ++ "the machine proves what it is. No match, no key."
      , href = PhantomZone.slug
      }
    , { date = Essay.dateLabel
      , outlet = "essay"
      , title = Essay.title
      , gist =
            "Distracted is what listening looks like when the person you're "
                ++ "listening to isn't in the room."
      , href = Essay.slug
      }
    , { date = CaseStudy.dateLabel
      , outlet = "analysis"
      , title = CaseStudy.title
      , gist =
            "How to analyze the ROI of computer vision next to human inspectors. "
                ++ "Escapes multiply, people get worse as defects get rarer, and the "
                ++ "model is yours to push on."
      , href = CaseStudy.slug
      }
    , { date = "2026.08"
      , outlet = "arvist blog"
      , title = "Why vertical monopoly doesn't work for warehouse software anymore"
      , gist =
            "Building software got cheap, so small niches pay now. The moat moves "
                ++ "from owning the platform to adapting fastest to each operation."
      , href = "https://arvist.ai/vertical-monopoly/"
      }
    , { date = "2026.08"
      , outlet = "arvist blog"
      , title = "Why your integration quote is wrong"
      , gist =
            "Quotes price the connection. The time and money go into mapping data "
                ++ "that doesn't line up and the scope nobody wrote down."
      , href = "https://arvist.ai/why-your-integration-quote-is-wrong/"
      }
    , { date = "2021.01"
      , outlet = "medium"
      , title = "Lessons learned in IoT product development"
      , gist =
            "Fresh out of school and building smart lockers at Koloni: hardware, "
                ++ "firmware and apps that all have to ship together."
      , href = "https://bazyl-25260.medium.com/lessons-learned-in-iot-product-development-405b569e5b4c"
      }
    , { date = "2020.11"
      , outlet = "medium"
      , title = "The future of sharing and micro-mobility"
      , gist = "Where shared lockers, scooters and bikes were headed, from inside the business."
      , href = "https://bazyl-25260.medium.com/the-future-of-sharing-and-micro-mobility-d63b26fa405"
      }
    ]


tracks : List String
tracks =
    [ "Pavement"
    , "916"
    , "Take the Wheel"
    , "360 No Scope"
    , "Statistically"
    , "Way You Aren't"
    ]



-- VIEW


view : Model -> List (Element Msg)
view model =
    [ hero
    , claim
    , said
    , shipped model
    , path
    , writing

    -- Off hours is hidden for now. To bring it back, uncomment this and its
    -- link in the top bar (in Shell), and number contact 06.
    -- , band
    , contact
    ]


hero : Element msg
hero =
    Html.section [ Attr.class "hero wrap" ]
        [ Html.div [ Attr.class "hero-copy" ] heroCopy
        , diagram
        ]


heroCopy : List (Element msg)
heroCopy =
    [ Html.div [ Attr.class "byline" ]
        [ Html.img
            [ Attr.class "portrait"
            , Attr.src "/img/headshot.webp"
            , Attr.alt "Bazyl Horsey"
            , Attr.width 100
            , Attr.height 100
            , Attr.attribute "decoding" "async"
            ]
        , Html.p [ Attr.class "status" ]
            [ Html.span [ Attr.class "dot" ] []
            , Element.text "Chicago, IL"
            ]
        ]
    , Html.h1 [ Attr.class "name" ]
        [ Element.text "Bazyl "
        , Html.br []
        , Element.text "Horsey"
        , Html.span [ Attr.class "caret" ] []
        ]
    , Html.p [ Attr.class "lede" ]
        [ Element.text
            ("Serial startup executive and two-time VC-backed CTO. Applied AI: agentic "
                ++ "systems and edge inference."
            )
        ]
    , Html.p [ Attr.class "claim-line" ]
        [ Element.text
            "I build AI that has to work in production, not in a notebook."
        ]
    , Html.div [ Attr.class "hero-actions" ]
        [ Html.a [ Attr.class "btn btn-solid", Attr.href "#work" ]
            [ Element.text "What I've shipped" ]
        , Html.a
            [ Attr.class "btn"
            , Attr.href "/Bazyl_Horsey_Resume.pdf"
            ]
            [ Element.text "Resume (PDF)" ]
        , Html.a
            [ Attr.class "btn"
            , Attr.href "mailto:bhorsey16@gmail.com"
            ]
            [ Element.text "bhorsey16@gmail.com" ]
        ]
    ]


{-| Fig. 1 in the hero: the general architecture playbook, the one that
usually starts on a napkin, drawn with Jorn's SVG elements. Colors come from
CSS classes, so it follows the theme like everything else, and it is
prerendered with the page.
-}
diagram : Element msg
diagram =
    Svg.svg
        [ Attr.class "diagram"
        , Attr.attribute "viewBox" "0 0 400 480"
        , Attr.attribute "role" "img"
        , Attr.attribute "aria-labelledby" "dg-title"
        ]
        ([ Svg.title
            [ Attr.id "dg-title" ]
            [ Element.text
                ("An example day-0 napkin: the customer's site feeds edge inference, "
                    ++ "which feeds the platform, which feeds agents and the people "
                    ++ "who approve their work. Misses loop back into retraining."
                )
            ]
         , svgText "dg-cap" 1 14 "FIG. 1 / A DAY-0 NAPKIN, WRAPPED IN CSS"
         ]
            ++ dgNode 40 "THEIR SITE" [ plain "their systems, data and IT" ]
            ++ dgEdge 112 "raw data"
            ++ dgNode 160 "EDGE INFERENCE" [ plain "x86 · ARM · TensorRT · ", hot "26 ms" ]
            ++ dgEdge 232 "events, results"
            ++ dgNode 280 "PLATFORM" [ plain "model registry, pinned per customer" ]
            ++ dgEdge 352 "tasks, alerts"
            ++ dgNode 400 "AGENTS + PEOPLE" [ plain "agents draft, a human approves" ]
            ++ dgLoop
        )


num : Float -> String
num =
    String.fromFloat


svgText : String -> Float -> Float -> String -> Element msg
svgText cls x y label =
    Svg.text
        [ Attr.class cls, Attr.attribute "x" (num x), Attr.attribute "y" (num y) ]
        [ Element.text label ]


type Span
    = Plain String
    | Hot String


plain : String -> Span
plain =
    Plain


hot : String -> Span
hot =
    Hot


span : Span -> Element msg
span part =
    case part of
        Plain t ->
            Svg.tspan [] [ Element.text t ]

        Hot t ->
            Svg.tspan [ Attr.class "dg-hot" ] [ Element.text t ]


{-| A box with a hard offset shadow, the same move as the work cards.
-}
dgNode : Float -> String -> List Span -> List (Element msg)
dgNode y title sub =
    [ Svg.rect
        [ Attr.class "dg-shadow"
        , Attr.attribute "x" "6"
        , Attr.attribute "y" (num (y + 5))
        , Attr.attribute "width" "318"
        , Attr.attribute "height" "72"
        ]
        []
    , Svg.rect
        [ Attr.class "dg-box"
        , Attr.attribute "x" "1.5"
        , Attr.attribute "y" (num y)
        , Attr.attribute "width" "318"
        , Attr.attribute "height" "72"
        ]
        []
    , Svg.rect
        [ Attr.class "dg-tick"
        , Attr.attribute "x" "18"
        , Attr.attribute "y" (num (y + 21))
        , Attr.attribute "width" "8"
        , Attr.attribute "height" "8"
        ]
        []
    , svgText "dg-title" 34 (y + 30) title
    , Svg.text
        [ Attr.class "dg-sub", Attr.attribute "x" "18", Attr.attribute "y" (num (y + 54)) ]
        (List.map span sub)
    ]


{-| A down arrow between two boxes, with what flows along it.
-}
dgEdge : Float -> String -> List (Element msg)
dgEdge y label =
    [ Svg.line
        [ Attr.class "dg-edge"
        , Attr.attribute "x1" "160"
        , Attr.attribute "y1" (num y)
        , Attr.attribute "x2" "160"
        , Attr.attribute "y2" (num (y + 40))
        ]
        []
    , Svg.path
        [ Attr.class "dg-head"
        , Attr.attribute "d" ("M154 " ++ num (y + 38) ++ " L160 " ++ num (y + 47) ++ " L166 " ++ num (y + 38) ++ " Z")
        ]
        []
    , svgText "dg-label" 174 (y + 28) label
    ]


{-| Misses go back into training and come out as a new model, pinned per
customer. Dashed and orange: the part that keeps it working.
-}
dgLoop : List (Element msg)
dgLoop =
    [ Svg.path
        [ Attr.class "dg-loop"
        , Attr.attribute "d" "M320 436 H366 V196 H331"
        ]
        []
    , Svg.path
        [ Attr.class "dg-loop-head"
        , Attr.attribute "d" "M333 190 L324 196 L333 202 Z"
        ]
        []
    , Svg.text
        [ Attr.class "dg-loop-label"
        , Attr.attribute "transform" "translate(386 316) rotate(-90)"
        , Attr.attribute "text-anchor" "middle"
        ]
        [ Element.text "misses → retrain → re-pin" ]
    ]


claim : Element msg
claim =
    Html.section [ Attr.class "section wrap split", Attr.id "claim" ]
        [ Html.div [ Attr.class "split-head" ]
            [ Html.p [ Attr.class "eyebrow" ] [ Element.text "01 / the claim" ]
            , Html.h2 [ Attr.class "h2" ]
                [ Element.text "Most AI dies in procurement and uptime, not in accuracy." ]
            ]
        , Html.ol [ Attr.class "claims split-body" ]
            (List.map claimItem
                [ ( "Ship the 0→1, then make it survive on site."
                  , "A platform is a demo on day one and an uptime problem "
                        ++ "on day ninety. I have taken one from the first commit "
                        ++ "to about twenty customer deployments, each on the "
                        ++ "customer's own cameras, network and IT. Over 90% of the "
                        ++ "incidents we chased traced to site power, network or "
                        ++ "hardware, so the job is their environment as much as "
                        ++ "our model."
                  )
                , ( "Match the model to the job."
                  , "Frontier models where reasoning is the product, small "
                        ++ "models where latency and unit cost are. Agents draft "
                        ++ "the tasks and alerts, and a human approves. On the hot "
                        ++ "path, detections that leaned on GPT moved to in-house "
                        ++ "models and one feature's spend dropped 6×. A new "
                        ++ "segmentation model took inference from 400 ms to 26 ms "
                        ++ "and GPU load at five stations from 100% to about 30%. "
                        ++ "Same accuracy requirement, different bill."
                  )
                , ( "Own the boring parts. They are what procurement reads."
                  , "ISO 27001:2022 from a standing start. SOC 2 Type I "
                        ++ "readiness. RLS multi-tenant Postgres. Hardened Linux on "
                        ++ "x86, micro-x86 and ARM. That is the security "
                        ++ "questionnaire answered before it arrives. Three-minute "
                        ++ "median first response. Upkeep is hard, and it is also "
                        ++ "most of the job."
                  )
                , ( "Grow the people, then get out of the way."
                  , "As the team went from solo to nine across time zones, its "
                        ++ "throughput tripled and my week went from 80% code to 20%. "
                        ++ "The job became getting "
                        ++ "other people to their best work, and owning my mistakes "
                        ++ "out loud so they could own theirs."
                  )
                ]
            )
        ]


type alias Testimonial =
    { quote : String
    , name : String
    , role : String
    , href : Maybe String
    }


testimonials : List Testimonial
testimonials =
    [ { quote =
            "He helped me design critical parts of Arvist’s MLOps pipeline. "
                ++ "… A single engineer can now keep the whole ML lifecycle "
                ++ "running across hundreds of clients and models with minimal "
                ++ "maintenance, where a less careful design would have needed a team."
      , name = "Luís Condados"
      , role = "ML Engineer"
      , href = Just "https://www.linkedin.com/in/luis-condados/"
      }
    , { quote =
            "Bazyl has a habit of making complicated things look suspiciously "
                ++ "easy. The kind of person you want around when things break, "
                ++ "ideas get weird, or someone says, “That’s probably "
                ++ "impossible.” He’ll either find a solution or make "
                ++ "the problem regret showing up."
      , name = "Sherif Okunade"
      , role = "Web Developer"
      , href = Just "https://www.linkedin.com/in/ACoAADlC9G4Bwlszm246aKubHcdIWI4ymrnp8Y4"
      }
    , { quote =
            "Passionate technology leader who is constantly geeking out over the "
                ++ "newest tech releases and figuring out how they can solve real "
                ++ "problems."
      , name = "Matthew Bronstein"
      , role = "Head of Engineering"
      , href = Just "https://www.linkedin.com/in/matthew-bronstein-a9230462/"
      }
    , { quote =
            "A natural mentor who empowers engineers. I started exploring "
                ++ "systems programming and Rust because of an impressive project "
                ++ "I saw on his GitHub."
      , name = "Jesse Onyekwelu"
      , role = "Web Developer"
      , href = Just "https://www.linkedin.com/in/ACoAAEM91EABQb_ji6dKGuFDCIYeRoTpS9Pbk_4"
      }
    , { quote =
            "His depth of knowledge, resourcefulness, and unwavering "
                ++ "commitment to excellence make him … someone you can "
                ++ "always count on."
      , name = "Oshoke Oyati"
      , role = "Web Development Lead"
      , href = Just "https://www.linkedin.com/in/oshoke-oyati/"
      }
    ]


{-| What people who worked with me say. One card per person, in a strip that
scrolls sideways: swipe, trackpad, or the arrows. No autoplay: it sits still
until you move it.
-}
said : Element Msg
said =
    Html.div [ Attr.class "said wrap" ]
        [ Html.div [ Attr.class "said-head" ]
            [ Html.p [ Attr.class "eyebrow" ] [ Element.text "said about working with me" ]
            , Html.div [ Attr.class "said-nav" ]
                [ nudge -1 "Previous" "←"
                , nudge 1 "Next" "→"
                ]
            ]
        , Html.ul
            [ Attr.class "said-track"
            , Attr.tabindex 0
            , Attr.ariaLabel "Testimonials"
            ]
            (List.map testimonial testimonials)
        ]


nudge : Int -> String -> String -> Element Msg
nudge direction label glyph =
    Html.button
        [ Attr.class "said-arrow"
        , Attr.type_ "button"
        , Attr.ariaLabel label
        , Events.onClick (NudgeSaid direction)
        ]
        [ Element.text glyph ]


testimonial : Testimonial -> Element msg
testimonial t =
    Html.li [ Attr.class "said-card" ]
        [ Html.blockquote [] [ Html.p [] [ Element.text t.quote ] ]
        , Html.p [ Attr.class "said-who" ]
            [ case t.href of
                Just href ->
                    Html.a [ Attr.href href ] [ Element.text t.name ]

                Nothing ->
                    Html.b [] [ Element.text t.name ]
            , Html.span [] [ Element.text t.role ]
            ]
        ]


claimItem : ( String, String ) -> Element msg
claimItem ( heading, body ) =
    Html.li []
        [ Html.h3 [] [ Element.text heading ]
        , Html.p [] [ Element.text body ]
        ]


metric : Metric -> Element msg
metric item =
    Html.div [ Attr.class "num" ]
        [ Html.b [] [ Element.text item.figure ]
        , Html.span [] [ Element.text item.caption ]
        ]


shipped : Model -> Element Msg
shipped model =
    Html.section [ Attr.class "section wrap", Attr.id "work" ]
        [ Html.p [ Attr.class "eyebrow" ] [ Element.text "02 / work" ]
        , Html.h2 [ Attr.class "h2" ] [ Element.text "Things that exist and run." ]
        , Html.div [ Attr.class "filters" ]
            (List.map (filterButton model.filter) filters)
        , Html.ul [ Attr.class "work" ]
            (List.map (itemCard model.filter) (visibleWork model.filter))
        ]


filters : List ( Filter, String )
filters =
    [ ( Everything, "everything" )
    , ( Only Framework, "frameworks" )
    , ( Only Tool, "tools" )
    , ( Only Upstream, "upstream" )
    , ( Only Experiment, "experiments" )
    ]


filterButton : Filter -> ( Filter, String ) -> Element Msg
filterButton current ( filter, label ) =
    Html.button
        [ Attr.class
            (if filter == current then
                "filter is-on"

             else
                "filter"
            )
        , Attr.type_ "button"
        , Attr.ariaPressed
            (if filter == current then
                "true"

             else
                "false"
            )
        , Events.onClick (PickFilter filter)
        ]
        [ Element.text label ]


visibleWork : Filter -> List Item
visibleWork filter =
    List.filter (\item -> kept filter item.category) work


kept : Filter -> Category -> Bool
kept filter category =
    case filter of
        Everything ->
            True

        Only wanted ->
            wanted == category


itemCard : Filter -> Item -> Element Msg
itemCard filter item =
    Html.li
        [ Attr.classes
            [ ( "card", True )
            , ( "card-feature", item.category == Framework && filter == Everything )
            ]
        ]
        [ Html.div [ Attr.class "card-head" ]
            (Html.h3 [] [ Element.text item.name ]
                :: List.map tag (item.tags ++ statusTag item.category)
            )
        , if item.category == Framework then
            Html.p [ Attr.class "card-quote" ] [ Element.text item.blurb ]

          else
            Html.p [] [ Element.text item.blurb ]
        , if List.isEmpty item.links then
            Html.span [] []

          else
            Html.div [ Attr.class "card-links" ]
                (List.map
                    (\( label, href ) ->
                        Html.a [ Attr.class "link", Attr.href href ]
                            [ Element.text label ]
                    )
                    item.links
                )
        ]


statusTag : Category -> List String
statusTag category =
    case category of
        Framework ->
            [ "current" ]

        Upstream ->
            [ "upstream" ]

        _ ->
            []


tag : String -> Element msg
tag label =
    Html.span [ Attr.class "tag" ] [ Element.text label ]


path : Element msg
path =
    section "path"
        "03 / path"
        "Where the scar tissue came from."
        [ Html.ol [ Attr.class "path" ] (List.map roleItem roles) ]


roleItem : Role -> Element msg
roleItem role =
    Html.li []
        [ Html.div [ Attr.class "path-when" ]
            [ Html.b [] [ Element.text role.span ]
            , Html.span [] [ Element.text role.place ]
            ]
        , Html.div [ Attr.class "path-what" ]
            (Html.h3 []
                -- The space keeps the heading's text "Arvist CTO", not
                -- "ArvistCTO", for crawlers and anything else that reads the
                -- text without the layout. The role is a block, so it never
                -- shows.
                [ Element.text (role.org ++ " ")
                , Html.span [ Attr.class "path-role" ] [ Element.text role.title ]
                ]
                :: List.map (\line -> Html.p [] [ Element.text line ]) role.body
                ++ figures role.figures
            )
        ]


{-| The numbers belong to the role that earned them, not to a section of
their own. Arvist carried the receipts; Koloni gets an empty list and no
heading.
-}
figures : List Metric -> List (Element msg)
figures items =
    if List.isEmpty items then
        []

    else
        [ Html.div [ Attr.class "nums nums--inline" ]
            (List.map metric items)
        ]


writing : Element msg
writing =
    section "writing"
        "04 / writing & talking"
        "Said out loud, on the record."
        [ groupLabel "Research"
        , paperCard
        , groupLabel "Podcasts"
        , Html.div [ Attr.class "writes" ] (List.map piece podcasts)
        , groupLabel "Posts"
        , Html.ul [ Attr.class "posts" ] (List.map postRow posts)
        ]


groupLabel : String -> Element msg
groupLabel label =
    Html.p [ Attr.class "group-label" ] [ Element.text label ]


{-| The paper gets the full width and two links: the article, and the notebook
that produced it, because the notebook being public is the point.
-}
paperCard : Element msg
paperCard =
    Html.article [ Attr.class "write write--paper" ]
        [ Html.p [ Attr.class "write-meta" ] [ Element.text paper.kind ]
        , Html.h3 [] [ Element.text paper.heading ]
        , Html.p [] [ Element.text paper.body ]
        , Html.div [ Attr.class "write-links" ]
            [ Html.a [ Attr.class "link", Attr.href paper.href ] [ Element.text paper.label ]
            , Html.a
                [ Attr.class "link"
                , Attr.href "https://github.com/bazylhorsey/livestock-logistic-optimizer"
                ]
                [ Element.text "the notebook, gurobi MIP" ]
            ]
        ]


postRow : Post -> Element msg
postRow post =
    Html.li []
        [ Html.a [ Attr.class "post", Attr.href post.href ]
            [ Html.span [ Attr.class "post-meta" ]
                [ Html.b [] [ Element.text post.date ]
                , Html.span [] [ Element.text post.outlet ]
                ]
            , Html.span [ Attr.class "post-body" ]
                [ Html.b [ Attr.class "post-title" ] [ Element.text post.title ]
                , Html.span [ Attr.class "post-gist" ] [ Element.text post.gist ]
                ]
            , Html.span [ Attr.class "post-go" ] [ Element.text "→" ]
            ]
        ]


piece : Piece -> Element msg
piece item =
    Html.article [ Attr.class "write" ]
        [ Html.p [ Attr.class "write-meta" ] [ Element.text item.kind ]
        , Html.h3 [] [ Element.text item.heading ]
        , Html.p [] [ Element.text item.body ]
        , Html.a [ Attr.class "link", Attr.href item.href ] [ Element.text item.label ]
        ]


{-| The band, off the clock. Commented out of `view` and the topbar for now,
so it isn't on the page. The data and the styles are still here.
-}
band : Element msg
band =
    Html.section [ Attr.class "band", Attr.id "band" ]
        [ Html.div [ Attr.class "wrap band-in" ]
            [ Html.p [ Attr.class "eyebrow" ] [ Element.text "05 / off the clock" ]
            , Html.h2 [ Attr.class "band-name" ] [ Element.text "The Comedowns" ]
            , Html.p [ Attr.class "band-sub" ]
                [ Element.text
                    "Chicago punk / midwest emo. Somewhere between loud and sincere."
                ]
            , Html.ol
                [ Attr.class "tracks"

                -- Rows for the two-column layout, so the list fills down
                -- the first column before the second, like a record sleeve.
                , Attr.attribute "style"
                    ("--track-rows: " ++ String.fromInt trackRows)
                ]
                (List.indexedMap track tracks)
            , Html.p [ Attr.class "band-note" ]
                [ Element.text
                    ("The rest of this site is the day job. This is the night one. "
                        ++ "The other off-hours constant: four years as a Big with "
                        ++ "Big Brothers Big Sisters."
                    )
                ]
            ]
        ]


trackRows : Int
trackRows =
    (List.length tracks + 1) // 2


{-| The first track in each column gets the top rule, so in the two-column
layout the line breaks at the gap instead of running across it.
-}
track : Int -> String -> Element msg
track index title =
    Html.li
        [ Attr.classes [ ( "col-top", index == 0 || index == trackRows ) ] ]
        [ Html.b [] [ Element.text title ] ]


contact : Element msg
contact =
    Html.section [ Attr.class "section wrap", Attr.id "contact" ]
        [ Html.p [ Attr.class "eyebrow" ] [ Element.text "05 / contact" ]
        , Html.h2 [ Attr.class "h2" ] [ Element.text "Got something worth breaking?" ]
        , Html.p [ Attr.class "contact-lede" ]
            [ Element.text
                ("Hard applied AI problems, a deployment that will not stay up, or "
                    ++ "a good argument about either. I read all of it and I answer."
                )
            ]
        , Html.ul [ Attr.class "links" ]
            [ contactLine "email" "bhorsey16@gmail.com" "mailto:bhorsey16@gmail.com"
            , contactLine "resume" "Bazyl_Horsey_Resume.pdf" "/Bazyl_Horsey_Resume.pdf"
            , contactLine "github" "github.com/bazylhorsey" "https://github.com/bazylhorsey"
            , contactLine "linkedin" "in/bazyl-horsey" "https://www.linkedin.com/in/bazyl-horsey-075506139"
            , contactLine "orcid" "0009-0000-4566-0406" "https://orcid.org/0009-0000-4566-0406"
            ]
        ]


contactLine : String -> String -> String -> Element msg
contactLine key label href =
    Html.li []
        [ Html.span [ Attr.class "links-k" ] [ Element.text key ]
        , Html.a [ Attr.href href ] [ Element.text label ]
        ]


section : String -> String -> String -> List (Element msg) -> Element msg
section anchor eyebrow heading children =
    Html.section [ Attr.class "section wrap", Attr.id anchor ]
        [ Html.p [ Attr.class "eyebrow" ] [ Element.text eyebrow ]
        , Html.h2 [ Attr.class "h2" ] [ Element.text heading ]
        , Html.div [] children
        ]



-- MAIN


page : Shell.Page Model Msg
page =
    { home = True
    , init = init
    , update = update
    , view = view
    }


main : Jorn.Program Value (Shell.Model Model) (Shell.Msg Msg)
main =
    Shell.program page
