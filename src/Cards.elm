port module Cards exposing (cards, main)

{-| The share cards in use, as a small static site of their own. It has one
page per card, the size of the image, with the card and nothing else on it.

`node jorn/cli/jorn.ts build src/Cards.elm --out og/build` writes them to
`og/build/`, as `home.html` and a page named for each piece of writing. A
screenshot of a page is the card's image, and `og/README.md` has the command
for that. None of this is deployed: `src/Site.elm` is the site, and it only
points each page at its finished image in `public/og/`.

-}

import BridgeFund
import Card exposing (Card)
import CaseStudy
import Essay
import Jorn.Attribute as Attr
import Jorn.Element as Element exposing (Element)
import Jorn.Element.Html as Html
import Jorn.Static as Static
import Json.Encode exposing (Value)
import PhantomZone
import StormLake
import Trustcore
import Wheel


port toJorn : Value -> Cmd msg


{-| These pages are never served from the site, so the address they're given
is the one `jorn dev` shows them at.
-}
main : Static.Program
main =
    Static.site toJorn
        { url = "http://localhost:1234"
        , pages = List.map page cards ++ [ trustcore ]
        , assets =
            [ Static.copy "og/card.css" "/card.css"
            , Static.copy "public/fonts/bigshoulders.woff2" "/fonts/bigshoulders.woff2"
            , Static.copy "public/trustcore" "/trustcore/"
            ]
        }


{-| The card with my name on it, and one for each piece of writing. A piece's
eyebrow is the one on its own page, and its dek is a sentence that can stand
without the piece under it.
-}
cards : List Card
cards =
    [ Card.home
    , Card.piece
        { path = CaseStudy.slug
        , eyebrow = "analysis / " ++ CaseStudy.dateLabel
        , title = CaseStudy.title
        , dek =
            "How to analyze the ROI of computer vision working next to human "
                ++ "inspectors in industrial quality control. With a model you "
                ++ "can push on."
        }
    , Card.piece
        { path = PhantomZone.slug
        , eyebrow = "deep dive / " ++ PhantomZone.dateLabel
        , title = PhantomZone.title
        , dek =
            "How to boot an air-gapped GPU node so the model and the customer's "
                ++ "data never touch memory until the machine proves what it is."
        }
    , Card.piece
        { path = Essay.slug
        , eyebrow = "essay / " ++ Essay.dateLabel
        , title = Essay.title
        , dek =
            "A forward deployed engineer isn't defined by where they sit. "
                ++ "They're defined by where their attention goes when nobody is "
                ++ "directing it."
        }
    , Card.piece
        { path = Wheel.slug
        , eyebrow = "essay / " ++ Wheel.dateLabel
        , title = Wheel.title
        , dek =
            "On mathematicians, musicians, and the machine that took the part "
                ++ "we wanted to keep."
        }
    , Card.piece
        { path = BridgeFund.slug
        , eyebrow = "proposal / " ++ BridgeFund.dateLabel
        , title = BridgeFund.title
        , dek =
            "Donors would give $25,000, the city would add up to $10,000, and "
                ++ "five local people would choose the groups."
        }
    , Card.piece
        { path = StormLake.slug
        , eyebrow = "proposal / " ++ StormLake.dateLabel
        , title = StormLake.title
        , dek =
            "A call for a two-year pilot: set the money aside and let "
                ++ "residents decide what to do with it, including whether to "
                ++ "spend it at all."
        }
    ]


{-| A card's page, named like its image: `/home.html` draws
`public/og/home.png`. Its stylesheet and font are next to it, and it refers
to them without a leading slash, so the page also opens straight from the
folder.
-}
page : Card -> Static.Page
page card =
    Static.page ("/" ++ Card.name (Card.path card) ++ ".html") (\_ -> document card)


document : Card -> Element msg
document card =
    Html.html [ Attr.lang "en" ]
        [ Html.head []
            [ Html.meta [ Attr.charset "utf-8" ]
            , Html.title [] [ Element.text ("Share card: " ++ Card.name (Card.path card)) ]
            , Html.link [ Attr.rel "stylesheet", Attr.href "card.css" ]
            ]
        , Html.body [] [ Card.view card ]
        ]


{-| Trustcore's card, for its landing page at `/trustcore/`, drawn to
`public/og/trustcore.png`. It isn't one of `cards`: the page is the
company's, not a piece of mine, so the card is in Trustcore's brand and
uses the page's own stylesheet and fonts.
-}
trustcore : Static.Page
trustcore =
    Static.page "/trustcore.html"
        (\_ ->
            Html.html [ Attr.lang "en" ]
                [ Html.head []
                    [ Html.meta [ Attr.charset "utf-8" ]
                    , Html.title [] [ Element.text "Share card: trustcore" ]
                    , Html.link [ Attr.rel "stylesheet", Attr.href "trustcore/trustcore.css" ]
                    ]
                , Html.body [ Attr.class "share-page" ] [ Trustcore.shareCard ]
                ]
        )
