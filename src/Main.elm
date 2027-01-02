module Main exposing (Model, Msg, main, page)

{-| My portfolio.

Built on JORN, the Elm virtual DOM with a diff and a patch protocol
(github.com/bazylhorsey/jorn). Nothing on this page is hand-written markup:
every node is a value here, Jorn diffs the tree, and the browser applies only
what changed.

Two pieces of real state so the patch pipeline has something to do: the theme,
and the filter on the open source list. Both are plain Elm values.

The page is in the order a reader needs it: who I am and four numbers, the
work that shipped, how I think about it, who vouches for it, where I did it,
then open source and writing.

This is the home page. The theme, the top bar and the footer are in
`Shell`, which every page shares, and each piece of writing is a program of
its own, so this page's script carries none of their text.

`src/Site.elm` builds each page's HTML from `page`, with the same
flags the page later starts this program with.

-}

import BridgeFund
import Browser.Dom as Dom
import Jorn
import Jorn.Attribute as Attr
import Jorn.Effect as Effect exposing (Effect)
import Jorn.Element as Element exposing (Element)
import Jorn.Element.Html as Html
import Jorn.Element.Svg as Svg
import Jorn.Event as Events
import Json.Encode as Encode exposing (Value)
import Shell
import StormLake
import Task
import Writing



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
    { filter : Filter
    , said : Maybe Nudge
    }


{-| Where the last arrow press sent the testimonial strip. The view sets the
strip's `scrollLeft` to `target`. `count` only makes each press's value a
half pixel different from the last, so a press always reaches the page, even
one that asks for the same place as the one before because the visitor
swiped back in between. Snapping lands the strip on the card either way.
-}
type alias Nudge =
    { target : Float
    , count : Int
    }


type Msg
    = PickFilter Filter
    | NudgeSaid Int
    | Nudged (Result Dom.Error Float)


init : Model
init =
    { filter = Everything, said = Nothing }


{-| An arrow moves the testimonial strip one card along. Elm measures the
strip with `Browser.Dom`, and the view sets its `scrollLeft`; the stylesheet
makes the move smooth, unless the visitor asked for less motion, and snaps
it to a card. (`Browser.Dom.setViewportOf` would set `scrollTop` too, which
cancels a smooth scroll in Chrome.)
-}
update : Msg -> Model -> ( Model, Effect Msg )
update msg model =
    case msg of
        PickFilter filter ->
            ( { model | filter = filter }, Effect.none )

        NudgeSaid direction ->
            ( model, Effect.fromCmd (Task.attempt Nudged (nudgeStrip direction)) )

        Nudged (Ok target) ->
            let
                count =
                    Maybe.map .count model.said |> Maybe.withDefault 0
            in
            ( { model | said = Just { target = target, count = count + 1 } }, Effect.none )

        Nudged (Err _) ->
            ( model, Effect.none )


{-| One card's step is the distance from the first card to the second, so it
counts the gap between them, at whatever width the layout gives a card.
-}
nudgeStrip : Int -> Task.Task Dom.Error Float
nudgeStrip direction =
    Task.map3
        (\strip first second ->
            strip.viewport.x + toFloat direction * (second.element.x - first.element.x)
        )
        (Dom.getViewportOf "said-track")
        (Dom.getElement "said-card-0")
        (Dom.getElement "said-card-1")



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


type alias Piece =
    { kind : String
    , heading : String
    , body : String
    , href : String
    , label : String
    }


{-| One thing that shipped: who did what, what it is, and what it changed,
under a small figure of how it fits together.
-}
type alias Case =
    { drawing : Drawing
    , label : String
    , heading : String
    , body : String
    , result : String
    }


type Drawing
    = Inspection
    | Claims
    | EdgeBox


{-| The four numbers a visitor should have before they scroll. Each one is
in the resume, and in the role that earned it further down.
-}
proof : List Metric
proof =
    [ { figure = "~20", caption = "customer deployments, including C.H. Robinson and Nestlé" }
    , { figure = "$1.5M", caption = "what halving one shipper's error rate was worth" }
    , { figure = "400→26", caption = "ms per inference after a model swap" }
    , { figure = "1→9", caption = "engineers, with throughput tripled" }
    ]


{-| The Arvist receipts, outcomes first: what it did for customers, what it
cost to run, then the team that built it.
-}
metrics : List Metric
metrics =
    [ { figure = "~20", caption = "customer deployments, first commit to running on site" }
    , { figure = "$1.5M", caption = "what halving one shipper's error rate was worth" }
    , { figure = "~96%", caption = "recall at about one second an item" }
    , { figure = "400→26", caption = "ms per inference after a model swap" }
    , { figure = "6×", caption = "less GPT spend on one feature, same output" }
    , { figure = "9", caption = "engineers on the team, grown from solo" }
    , { figure = "3 min", caption = "median first response to a customer" }
    , { figure = "10.9→3", caption = "days, median time to close a bug" }
    ]


{-| What shipped at Arvist, as three cases. Every claim here is also in the
resume or in `claim` further down, so the three never disagree.
-}
cases : List Case
cases =
    [ { drawing = Inspection
      , label = "arvist qc / led"
      , heading = "Inspection that installs in a day."
      , body =
            "The inspection system behind Arvist's pivot to quality. "
                ++ "Camera-agnostic, WMS optional, and new SKUs go in without "
                ++ "retraining. It works with the cameras and systems a site "
                ++ "already has."
      , result =
            "Halved a shipper's error rate, worth $1.5M. About 96% recall at "
                ++ "about one second an item."
      }
    , { drawing = Claims
      , label = "claims agent / designed and built"
      , heading = "Inspection evidence in, carrier claim out."
      , body =
            "The first claims agent, Claude over MCP. Agents turn inspection "
                ++ "evidence into carrier claims and run the disputes on SLA "
                ++ "timers."
      , result = "It grew into Claims Management, its own product line."
      }
    , { drawing = EdgeBox
      , label = "edge fleet / drove and hand-built"
      , heading = "Fast models on minimal hardware."
      , body =
            "In-house models took over from GPT on the hot path, and a new "
                ++ "segmentation model replaced the old one. I also hand-built "
                ++ "the encrypted edge OS installer: LUKS2, Zero Trust tunnels, "
                ++ "no open ports."
      , result =
            "Inference from 400 ms to 26 ms. GPU load at five stations from "
                ++ "100% to about 30%. One feature's GPT spend down 6×."
      }
    ]


{-| What makes each deep dive more than an article, for its card under the
cases. In the same order as `Writing.deepDives`.
-}
diveNotes : List String
diveNotes =
    [ "six figures you can drag"
    , "a boot chain you can tamper with"
    ]


{-| Open source, in the order someone hiring for applied AI should meet it:
the accepted Rust std API first as proof of depth, then vision and agent
tooling, then the rest. A blurb is two or three
sentences, and a link to a pull request says whether it's merged.
-}
work : List Item
work =
    [ { name = "std::io::parse_line"
      , tags = [ "rust", "std" ]
      , blurb =
            "Python's input() for Rust's standard library: read a line, parse "
                ++ "it into any type. Three years after my 2023 feature request, "
                ++ "the Rust libs team accepted my proposal in December 2026, and "
                ++ "I'm writing the implementation. I also proposed a follow-up for "
                ++ "any reader, co-authored the RFC for input! macros on top, and "
                ++ "ship the same API on stable as prompt-rust."
      , links =
            [ ( "acp #970, accepted", "https://github.com/rust-lang/libs-team/issues/970" )
            , ( "pr #167662, in review", "https://github.com/rust-lang/rust/pull/167662" )
            , ( "follow-up, acp #979", "https://github.com/rust-lang/libs-team/issues/979" )
            , ( "rfc 3799, co-author", "https://github.com/rust-lang/rfcs/pull/3799" )
            , ( "prompt-rust on crates.io", "https://crates.io/crates/prompt-rust" )
            ]
      , category = Upstream
      }
    , { name = "Roboflow"
      , tags = [ "python" ]
      , blurb =
            "Roboflow's open-source inference server. Merged: two QR code "
                ++ "fixes, so a photo with no code in it no longer crashes the "
                ++ "whole workflow and tilted codes get the right box. Open: a "
                ++ "v2 of the QR block that enlarges the image first so small "
                ++ "codes get found, and an SDK fix so long workflow "
                ++ "definitions stop failing on a URL that got too long."
      , links =
            [ ( "pr #3486, merged", "https://github.com/roboflow/inference/pull/3486" )
            , ( "pr #3487, open", "https://github.com/roboflow/inference/pull/3487" )
            , ( "sdk pr #605, open", "https://github.com/roboflow/roboflow-python/pull/605" )
            ]
      , category = Upstream
      }
    , { name = "Lustre"
      , tags = [ "gleam" ]
      , blurb =
            "Hayleigh Thompson's Gleam web framework. Two merged, in its docs "
                ++ "and examples. Four in review: a server component fix so "
                ++ "deregistered subjects get demonitored, a version check when a "
                ++ "server component mounts, a public boolean_attribute, and tests "
                ++ "on every push to main."
      , links =
            [ ( "my prs on lustre", "https://github.com/lustre-labs/lustre/pulls?q=is%3Apr+author%3Abazylhorsey" ) ]
      , category = Upstream
      }
    , { name = "Jorn"
      , tags = [ "elm", "1.0" ]
      , blurb =
            "A web framework where the same Elm app runs in the visitor's "
                ++ "browser like React, on your server like Hotwire, or as a "
                ++ "static site like Astro, and that call waits until you "
                ++ "deploy. Run it on a server and there's no API to build, and "
                ++ "private logic never reaches the browser. This page runs on it."
      , links = [ ( "source on github", "https://github.com/bazylhorsey/jorn" ) ]
      , category = Framework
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
    , { name = "memkv"
      , tags = [ "c", "postgres" ]
      , blurb =
            "A cache, counters, leaderboards and rate limits that live inside "
                ++ "Postgres, in shared memory, called from SQL. The cache entry "
                ++ "changes in the same transaction as the row, or not at all, "
                ++ "so a rollback can't leave behind a value that was never "
                ++ "true. Runs on Postgres 17, 18 and 19 with no restart."
      , links = [ ( "source on github", "https://github.com/bazylhorsey/memkv" ) ]
      , category = Tool
      }
    , { name = "iroh"
      , tags = [ "rust", "odin" ]
      , blurb =
            "n0's peer-to-peer library: dial a machine by its public key and "
                ++ "get a direct, encrypted connection. Moved its C binding up to "
                ++ "iroh 1.6.0 so it picks up the security fixes from 1.1.0, then "
                ++ "built an Odin SDK on top of that binding."
      , links =
            [ ( "pr #90 on iroh-c-ffi, merged", "https://github.com/n0-computer/iroh-c-ffi/pull/90" )
            , ( "iroh-odin on github", "https://github.com/bazylhorsey/iroh-odin" )
            ]
      , category = Upstream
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
    , { name = "Frigate + FastAPI"
      , tags = [ "python" ]
      , blurb =
            "One merged in Frigate, the open-source NVR, for its auth "
                ++ "cookie pattern. Two merged in an async FastAPI + SQLModel "
                ++ "template: ordering in its base CRUD and a 409 on duplicate "
                ++ "keys. Upkeep is hard. Apparently I do it anyway."
      , links =
            [ ( "my prs on frigate", "https://github.com/blakeblackshear/frigate/pulls?q=is%3Apr+author%3Abazylhorsey" )
            , ( "my prs on the template", "https://github.com/vargasjona/fastapi-alembic-sqlmodel-async/pulls?q=is%3Apr+author%3Abazylhorsey" )
            ]
      , category = Upstream
      }
    , { name = "astonish"
      , tags = [ "python" ]
      , blurb =
            "An early Lovable, built as a ChatGPT plugin: describe an app and "
                ++ "it writes the page, hosts it and hands back a URL. Demoed at "
                ++ "1871's ChatGPT plugin hackathon in May 2023, while "
                ++ "plugins were still in developer preview."
      , links = [ ( "source on github", "https://github.com/bazylhorsey/astonish" ) ]
      , category = Experiment
      }
    ]


roles : List Role
roles =
    [ { span = "2026→now"
      , place = "Remote"
      , org = "Okoboji Glacier"
      , title = "AI and Business Systems Lead (contract)"
      , body =
            [ "The Spirit of Okoboji: a planned nonprofit campus with a hotel, "
                ++ "sports complex, family entertainment and an academy. Hired by "
                ++ "the CEO and founder to design the connected systems blueprint, "
                ++ "with HR, donors and security first. Leading discovery across "
                ++ "all eight operations toward seven deliverables and a live "
                ++ "pilot by February 2027."
            ]
      , figures = []
      }
    , { span = "2023→2026"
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
                ++ "its throughput, to about 300 merged PRs a quarter, with 131 "
                ++ "releases in a single quarter. As CISO, led ISO 27001:2022 "
                ++ "certification and SOC 2 Type I readiness from zero and owned "
                ++ "every security review. Led validation of a Fortune 500 OEM's "
                ++ "edge AI platform."
            , "Designed and built the first claims agent (Claude over MCP), "
                ++ "which grew into Claims Management, its own product line. Still "
                ++ "hand-built core pieces that shipped: the encrypted edge OS "
                ++ "installer, direct WMS/ERP integrations, the alerting service "
                ++ "and the original CI/CD."
            , "Sole technical lead on a $1M+ DoD-funded MxD ergonomic-safety AI "
                ++ "project: built the pose prototype, fixed University at "
                ++ "Buffalo's scoring algorithms and rolled it out at PPC Flex, "
                ++ "which came back for a paid pilot."
            ]
      , figures = metrics
      }
    , { span = "2019→2022"
      , place = "Chicago, IL"
      , org = "Koloni"
      , title = "Software Manager → Application Manager → CTO"
      , body =
            [ "Smart-locker and mobility IoT, now Accessa, with a $1.3M seed led "
                ++ "by Jason Calacanis's Launch Fund. Part-time until 2021, then "
                ++ "CTO, leading a team of five. Built the BLE SDKs and mobile "
                ++ "integrations behind the 2020 Smart Locker launch, which became "
                ++ "the core business."
            , "Led the hardware too: our own System on Module with BLE and LTE "
                ++ "for the lockers, and the APIs that wrapped it. The software "
                ++ "was the easy half."
            , "With the team of five, rebuilt the legacy PHP application as "
                ++ "FastAPI and React microservices on AWS. Also built a client's "
                ++ "e-bike rental platform end to end: The Hub NYC's iOS and "
                ++ "Android app and its Stripe billing."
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
                ++ "winner that launched statewide. It is now BizBaton, managed "
                ++ "by the University of Northern Iowa. Wound Levity down in 2021 "
                ++ "and brought two of its engineers to Koloni."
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
      , href = "https://open.spotify.com/episode/6QmMWWnai1BvhuPMoR4RlV"
      , label = "listen on spotify"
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
    , shipped
    , claim
    , said model.said
    , path
    , code model
    , writing

    -- Off hours is hidden for now. To bring it back, uncomment this and its
    -- link in the top bar (in Shell), and number contact 07.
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
        ]
    , Html.h1 [ Attr.class "name" ]
        [ Element.text "Bazyl "
        , Html.br []
        , Element.text "Horsey"
        , Html.span [ Attr.class "caret" ] []
        ]
    , Html.p [ Attr.class "lede" ]
        [ Element.text
            ("Hands-on, two-time VC-backed CTO. Applied AI: agentic systems, "
                ++ "physical AI and edge inference."
            )
        ]
    , Html.p [ Attr.class "claim-line" ]
        [ Element.text
            ("I build production AI from zero and deploy it on customer "
                ++ "sites that don't cooperate."
            )
        ]
    , Html.ul [ Attr.class "proof" ] (List.map proofItem proof)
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


{-| One number and what it counts, in the hero's proof strip.
-}
proofItem : Metric -> Element msg
proofItem item =
    Html.li []
        [ Html.b [] [ Element.text item.figure ]
        , Html.span [] [ Element.text item.caption ]
        ]


{-| What shipped, straight after the hero: three cases, each under a small
figure, then the two public write-ups that go deeper.
-}
shipped : Element msg
shipped =
    Html.section [ Attr.class "section wrap", Attr.id "work" ]
        [ Html.p [ Attr.class "eyebrow" ] [ Element.text "01 / work" ]
        , Html.h2 [ Attr.class "h2" ] [ Element.text "Things that exist and run." ]
        , Html.ul [ Attr.class "cases" ] (List.indexedMap caseCard cases)
        , groupLabel "Public deep dives"
        , Html.div [ Attr.class "dives" ] (List.map2 dive Writing.deepDives diveNotes)
        ]


caseCard : Int -> Case -> Element msg
caseCard index item =
    Html.li [ Attr.class "case" ]
        [ drawing (index + 2) item.drawing
        , Html.p [ Attr.class "case-meta" ] [ Element.text item.label ]
        , Html.h3 [] [ Element.text item.heading ]
        , Html.p [] [ Element.text item.body ]
        , Html.p [ Attr.class "case-result" ] [ Element.text item.result ]
        ]


{-| A deep dive as a card. The whole card is the link.
-}
dive : Writing.Post -> String -> Element msg
dive post note =
    Html.a [ Attr.class "dive", Attr.href post.href ]
        [ Html.span [ Attr.class "dive-meta" ]
            [ Element.text (post.outlet ++ " / " ++ note) ]
        , Html.b [ Attr.class "dive-title" ] [ Element.text post.title ]
        , Html.span [ Attr.class "dive-gist" ] [ Element.text post.gist ]
        , Html.span [ Attr.class "dive-go" ] [ Element.text "read it →" ]
        ]


{-| Figs. 2 to 4: each case as a few boxes, drawn like Fig. 1 so they read
as one set. Arrows mean something flows; boxes that only stack are layers of
one machine. The dashed box is optional.
-}
drawing : Int -> Drawing -> Element msg
drawing number kind =
    case kind of
        Inspection ->
            caseFigure number
                "INSTALLED IN A DAY"
                ("Their cameras feed Arvist QC, which takes about one second "
                    ++ "an item at about 96% recall. Results can go to their "
                    ++ "WMS, which is optional."
                )
                (figNode Solid 22 "THEIR CAMERAS" [ plain "whatever the site already has" ]
                    ++ figEdge 78 "video"
                    ++ figNode Solid 102 "ARVIST QC" [ plain "~1 s an item · ", hot "~96% recall" ]
                    ++ figEdge 158 "results"
                    ++ figNode Dashed 182 "THEIR WMS" [ plain "optional" ]
                )

        Claims ->
            caseFigure number
                "EVIDENCE TO CLAIM"
                ("Inspection evidence goes to the claims agent, Claude over "
                    ++ "MCP, which turns it into a carrier claim and runs "
                    ++ "disputes on SLA timers."
                )
                (figNode Solid 22 "INSPECTION EVIDENCE" [ plain "from inspections" ]
                    ++ figEdge 78 "evidence"
                    ++ figNode Solid 102 "CLAIMS AGENT" [ hot "Claude over MCP" ]
                    ++ figEdge 158 "claim"
                    ++ figNode Solid 182 "THE CARRIER" [ plain "disputes run on SLA timers" ]
                )

        EdgeBox ->
            caseFigure number
                "ONE EDGE BOX"
                ("One edge box, as three layers. A segmentation model at 26 ms "
                    ++ "an inference, down from 400. An encrypted OS with LUKS2, "
                    ++ "Zero Trust tunnels and no open ports. A GPU at about "
                    ++ "30% load, down from 100%."
                )
                (figNode Solid 22 "SEGMENTATION MODEL" [ hot "26 ms", plain " an inference, was 400" ]
                    ++ figNode Solid 96 "ENCRYPTED EDGE OS" [ plain "LUKS2 · Zero Trust · no open ports" ]
                    ++ figNode Solid 170 "THE GPU" [ hot "~30%", plain " load, was 100%" ]
                )


caseFigure : Int -> String -> String -> List (Element msg) -> Element msg
caseFigure number caption description marks =
    let
        titleId =
            "fig-" ++ String.fromInt number
    in
    Svg.svg
        [ Attr.class "diagram diagram--case"
        , Attr.attribute "viewBox" "0 0 280 240"
        , Attr.attribute "role" "img"
        , Attr.attribute "aria-labelledby" titleId
        ]
        (Svg.title [ Attr.id titleId ] [ Element.text description ]
            :: svgText "dg-cap" 1 12 ("FIG. " ++ String.fromInt number ++ " / " ++ caption)
            :: marks
        )


type Outline
    = Solid
    | Dashed


{-| A case figure's box: Fig. 1's, a little shorter and the figure's full
width. A dashed one has no shadow, so it reads as not always there.
-}
figNode : Outline -> Float -> String -> List Span -> List (Element msg)
figNode outline y title sub =
    (case outline of
        Solid ->
            [ Svg.rect
                [ Attr.class "dg-shadow"
                , Attr.attribute "x" "5.5"
                , Attr.attribute "y" (num (y + 4))
                , Attr.attribute "width" "273"
                , Attr.attribute "height" "52"
                ]
                []
            ]

        Dashed ->
            []
    )
        ++ [ Svg.rect
                [ Attr.classes [ ( "dg-box", True ), ( "dg-box--dashed", outline == Dashed ) ]
                , Attr.attribute "x" "1.5"
                , Attr.attribute "y" (num y)
                , Attr.attribute "width" "273"
                , Attr.attribute "height" "52"
                ]
                []
           , Svg.rect
                [ Attr.class "dg-tick"
                , Attr.attribute "x" "14"
                , Attr.attribute "y" (num (y + 12))
                , Attr.attribute "width" "8"
                , Attr.attribute "height" "8"
                ]
                []
           , svgText "dg-title" 30 (y + 21) title
           , Svg.text
                [ Attr.class "dg-sub", Attr.attribute "x" "14", Attr.attribute "y" (num (y + 41)) ]
                (List.map span sub)
           ]


{-| A short down arrow between two of a case figure's boxes.
-}
figEdge : Float -> String -> List (Element msg)
figEdge y label =
    [ Svg.line
        [ Attr.class "dg-edge"
        , Attr.attribute "x1" "138"
        , Attr.attribute "y1" (num y)
        , Attr.attribute "x2" "138"
        , Attr.attribute "y2" (num (y + 16))
        ]
        []
    , Svg.path
        [ Attr.class "dg-head"
        , Attr.attribute "d" ("M132 " ++ num (y + 14) ++ " L138 " ++ num (y + 23) ++ " L144 " ++ num (y + 14) ++ " Z")
        ]
        []
    , svgText "dg-label" 152 (y + 15) label
    ]


claim : Element msg
claim =
    Html.section [ Attr.class "section wrap split", Attr.id "claim" ]
        [ Html.div [ Attr.class "split-head" ]
            [ Html.p [ Attr.class "eyebrow" ] [ Element.text "02 / the claim" ]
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
                        ++ "MLOps on Prefect, DVC and Triton replaced days of "
                        ++ "manual retraining. Same accuracy requirement, "
                        ++ "different bill."
                  )
                , ( "Own the boring parts. They are what procurement reads."
                  , "ISO 27001:2022 certification from a standing start. SOC 2 "
                        ++ "Type I readiness. RLS multi-tenant Postgres. Hardened Linux on "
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


{-| Cut down from the originals in `TESTIMONIALS.md`, which also logs every
cut. Words are only ever removed, never changed. The role says where we
worked together, because a title alone doesn't.
-}
testimonials : List Testimonial
testimonials =
    [ { quote =
            "He pairs a dreamer’s creativity with a doer’s pragmatism. "
                ++ "He’s a true problem solver who tackles issues before they "
                ++ "surface … he’s always several moves ahead. As a leader, "
                ++ "he is fiercely loyal to his coworkers."
      , name = "Matthew Bronstein"
      , role = "Head of Platform and Technology, Arvist"
      , href = Just "https://www.linkedin.com/in/matthew-bronstein-a9230462/"
      }
    , { quote =
            "He helped me design critical parts of Arvist’s MLOps pipeline. "
                ++ "… A single engineer can now keep the whole ML lifecycle "
                ++ "running … with minimal maintenance, where a less careful "
                ++ "design would have needed a team."
      , name = "Luís Condados"
      , role = "ML Engineer, Arvist"
      , href = Just "https://www.linkedin.com/in/luis-condados/"
      }
    , { quote =
            "I was lucky as a Sales Professional to be able to work with a "
                ++ "CTO early on of his caliber and mindset. His healthy “sales "
                ++ "skepticism” … helped me hone my craft … I trust him as an "
                ++ "individual. What you see is what you get & I couldn’t "
                ++ "respect that more."
      , name = "Aaron Hatfield"
      , role = "Sales Director, Arvist"
      , href = Just "https://www.linkedin.com/in/aaron-hatfield-943981116/"
      }
    , { quote =
            "Some people spot problems. Bazyl finds the way through them. As a "
                ++ "CTO, he pairs strong technical skills with real curiosity. "
                ++ "When the obvious answer doesn’t work, he keeps digging until "
                ++ "he finds one that does, and he often starts before anyone "
                ++ "has to ask."
      , name = "Alan Neves"
      , role = "Senior ML and Computer Vision Engineer, Arvist"
      , href = Just "https://www.linkedin.com/in/alancneves/"
      }
    , { quote =
            "Bazyl has a habit of making complicated things look suspiciously "
                ++ "easy. The kind of person you want around when things break, "
                ++ "ideas get weird, or someone says, “That’s probably "
                ++ "impossible.” He’ll either find a solution or make "
                ++ "the problem regret showing up."
      , name = "Sherif Okunade"
      , role = "Web Developer, Arvist"
      , href = Just "https://www.linkedin.com/in/ACoAADlC9G4Bwlszm246aKubHcdIWI4ymrnp8Y4"
      }
    , { quote =
            "A natural mentor who empowers engineers. I started exploring "
                ++ "systems programming and Rust because of an impressive project "
                ++ "I saw on his GitHub."
      , name = "Jesse Onyekwelu"
      , role = "Web Developer, Arvist"
      , href = Just "https://www.linkedin.com/in/ACoAAEM91EABQb_ji6dKGuFDCIYeRoTpS9Pbk_4"
      }
    , { quote =
            "His depth of knowledge, resourcefulness, and unwavering "
                ++ "commitment to excellence make him … someone you can "
                ++ "always count on."
      , name = "Oshoke Oyati"
      , role = "Web Development Lead, Arvist"
      , href = Just "https://www.linkedin.com/in/oshoke-oyati/"
      }
    ]


{-| What people who worked with me say. One card per person, in a strip that
scrolls sideways: swipe, trackpad, or the arrows. No autoplay: it sits still
until you move it.
-}
said : Maybe Nudge -> Element Msg
said moved =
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
            , Attr.id "said-track"
            , case moved of
                Just { target, count } ->
                    Attr.property "scrollLeft" (Encode.float (target + toFloat (modBy 2 count) / 2))

                Nothing ->
                    Attr.none
            , Attr.tabindex 0
            , Attr.ariaLabel "Testimonials"
            ]
            (List.indexedMap testimonial testimonials)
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


testimonial : Int -> Testimonial -> Element msg
testimonial index t =
    Html.li [ Attr.class "said-card", Attr.id ("said-card-" ++ String.fromInt index) ]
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


{-| Open source, after the work it supports. The filter is this page's one
piece of state besides the theme.
-}
code : Model -> Element Msg
code model =
    Html.section [ Attr.class "section wrap", Attr.id "code" ]
        [ Html.p [ Attr.class "eyebrow" ] [ Element.text "04 / code" ]
        , Html.h2 [ Attr.class "h2" ] [ Element.text "Built in the open." ]
        , Html.p [ Attr.class "code-lede" ]
            [ Element.text
                ("From an API accepted for Rust's standard library to fixes in "
                    ++ "the frameworks and inference servers I run."
                )
            ]
        , Html.div [ Attr.class "filters" ]
            (List.map (filterButton model.filter) filters)
        , Html.ul [ Attr.class "work" ]
            (List.map itemCard (visibleWork model.filter))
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


{-| Every card is the same size and weight. Its first link covers the whole
card (see `.card-links` in the stylesheet), so the card can be clicked
anywhere and the other links still work.
-}
itemCard : Item -> Element Msg
itemCard item =
    Html.li [ Attr.class "card" ]
        [ Html.div [ Attr.class "card-head" ]
            (Html.h3 [] [ Element.text item.name ]
                :: List.map tag (item.tags ++ statusTag item.category)
            )
        , Html.p [] [ Element.text item.blurb ]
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
            (Html.b [] [ Element.text role.span ]
                :: (if String.isEmpty role.place then
                        []

                    else
                        [ Html.span [] [ Element.text role.place ] ]
                   )
            )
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


{-| Every piece but the two Storm Lake proposals, which are on the writing index
only.
-}
writing : Element msg
writing =
    section "writing"
        "05 / writing & talking"
        "Said out loud, on the record."
        [ groupLabel "Deep dives"
        , Writing.list Writing.deepDives
        , groupLabel "Essays"
        , Writing.list (List.filter (\post -> not (List.member post.href [ BridgeFund.slug, StormLake.slug ])) Writing.essays)
        , groupLabel "Podcasts"
        , Html.div [ Attr.class "writes" ] (List.map piece podcasts)
        , groupLabel "Research"
        , paperCard
        , groupLabel "Elsewhere"
        , Writing.list Writing.elsewhere
        , Html.p [ Attr.class "writes-all" ]
            [ Html.a [ Attr.class "link", Attr.href "/writing/" ]
                [ Element.text "all the writing on one page" ]
            ]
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
            [ Html.p [ Attr.class "eyebrow" ] [ Element.text "06 / off the clock" ]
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
        [ Html.p [ Attr.class "eyebrow" ] [ Element.text "06 / contact" ]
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
