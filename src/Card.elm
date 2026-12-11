module Card exposing (Card, home, image, name, path, piece, sizes, view)

{-| A share card: the image a link preview shows for a page, 1200 by 630.

A card is a view like any other here. `src/Cards.elm` lists the ones in use
and builds each as a page of its own, a screenshot of that page is the image,
and the image lives in `public/og/`. `og/README.md` has the commands and
`og/card.css` has the layout.

The home page, the writing index and the not-found page share the card with
my name on it. A piece of writing has one with its own title.

-}

import Jorn.Attribute as Attr
import Jorn.Element as Element exposing (Element)
import Jorn.Element.Html as Html


type Card
    = Home
    | Piece Words


type alias Words =
    { path : String
    , eyebrow : String
    , title : String
    , dek : String
    }


{-| The card with my name on it.
-}
home : Card
home =
    Home


{-| The card for a piece of writing: the piece's path on the site, the line
above its title, the title, and the sentence under it.
-}
piece : { path : String, eyebrow : String, title : String, dek : String } -> Card
piece =
    Piece


{-| The path of the page a card is for. The card with my name on it is the
home page's, and the other pages that show it borrow it.
-}
path : Card -> String
path card =
    case card of
        Home ->
            "/"

        Piece words ->
            words.path


{-| What the card for the page at this path is called, which is its image in
`public/og/` without the `.png`: `home` for the home page, and the last part
of the path for a piece of writing, so `/writing/escapes-multiply/` has
`escapes-multiply`.
-}
name : String -> String
name page =
    case List.filter (\part -> part /= "" && part /= "writing") (String.split "/" page) of
        [] ->
            "home"

        parts ->
            String.join "-" parts


{-| Where the site serves that image.
-}
image : String -> String
image page =
    "/og/" ++ name page ++ ".png"



-- VIEW


view : Card -> Element msg
view card =
    Html.div [ Attr.class "card" ]
        (case card of
            Home ->
                nameCard

            Piece words ->
                pieceCard words
        )


{-| The two lines under my name are the card's own. Change them here when the
hero on the home page changes.
-}
nameCard : List (Element msg)
nameCard =
    [ Html.div [ Attr.class "top" ]
        [ Html.span [] []
        , Html.span [ Attr.class "chip" ]
            [ Html.span [ Attr.class "dot" ] []
            , Html.span [] [ Element.text "Chicago, IL" ]
            ]
        ]
    , Html.h1 [ Attr.class "name" ]
        [ Element.text "Bazyl Horsey"
        , Html.span [ Attr.class "caret" ] []
        ]
    , Html.p [ Attr.class "tagline" ]
        [ Element.text "Hands-on, two-time VC-backed CTO."
        , Html.br []
        , Element.text "Production AI on customer sites that don’t cooperate."
        ]
    , Html.div [ Attr.class "foot" ]
        [ Html.span []
            ([ "Applied AI", "Agentic systems", "Edge inference" ]
                |> List.map Element.text
                |> List.intersperse (Html.i [] [ Element.text "/" ])
            )
        , Html.span [] [ Element.text "bazylhorsey.github.io" ]
        ]
    ]


pieceCard : Words -> List (Element msg)
pieceCard words =
    [ Html.div [ Attr.class "top" ]
        [ Html.span [ Attr.class "eyebrow" ] [ Element.text words.eyebrow ]
        , Html.span [] [ Element.text "Bazyl Horsey" ]
        ]
    , Html.div [ Attr.class "stage" ] (List.map (rung words) sizes)
    , Html.div [ Attr.class "foot" ]
        [ Html.span [] [ Element.text "bazylhorsey.github.io/writing" ]
        , Html.span [ Attr.class "sq" ] []
        ]
    ]


{-| Every size a title can be, in px, smallest first.

A title is set as large as fits with its dek, so a new piece needs no layout
work. Nothing here measures anything. The card holds its words once at each
of these sizes, the stylesheet hides every copy whose words run past the rule
at the bottom, and the copies sit on top of one another, so the largest that
fits is the one that shows.

-}
sizes : List Int
sizes =
    List.map (\step -> step * 4) (List.range 18 42)


{-| The title and the dek at one size.
-}
rung : Words -> Int -> Element msg
rung words size =
    Html.div [ Attr.class "rung" ]
        [ Html.div [ Attr.class "words" ]
            [ Html.div
                [ Attr.class "title"
                , Attr.style "font-size" (String.fromInt size ++ "px")
                ]
                [ Element.text words.title ]
            , Html.p [ Attr.class "dek" ] [ Element.text words.dek ]
            ]
        ]
