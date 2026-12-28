module StormLake exposing (date, dateLabel, slug, title, view)

{-| "Let Storm Lake decide $35,000", as its own page: a call for a two-year
pilot in my hometown.

The piece is data and the view turns it into an article, as in `Wheel`. Its
sources are the links in the text.

-}

import Jorn.Attribute as Attr
import Jorn.Element as Element exposing (Element)
import Jorn.Element.Html as Html


title : String
title =
    "Let Storm Lake decide $35,000"


slug : String
slug =
    "/writing/let-storm-lake-decide/"


date : String
date =
    "2026-12-28"


dateLabel : String
dateLabel =
    "2026.12"


dek : String
dek =
    "A call for a two-year pilot."


type Block
    = P String
    | Steps (List ( String, String ))
    | Bullets (List ( String, String ))


{-| What comes before the first heading.
-}
opening : List Block
opening =
    [ P "In November the Storm Lake City Council [suspended all funding for outside nonprofits](https://stormlake.com/stories/city-of-sl-leaves-upper-des-moines-non-profits-out-in-the-cold,221993) for the next budget year. Those cash grants came to [about $35,000 last year](https://citizenportal.ai/articles/10616582/iowa/buena-vista-county/storm-lake/council-considers-pausing-outside-agency-cash-grants-to-shore-up-city-services). The council had a reason. A new state law limits growth in the city's general fund property tax to 2%, which is worth only [about $61,500](https://stormlakeradio.com/news/storm-lakes-financial-future-in-focus-as-council-examines-budget-options/) next year, so something has to give."
    , P "I grew up in Storm Lake, and I think residents should make one of these choices themselves, with the real numbers in front of them. I'm asking the council to set aside $35,000 a year for two years and let residents decide what to do with it, including whether to spend it at all. That is about 45 cents of every $1,000 in a [$77.7 million budget](https://www.timesrepublican.com/opinion/columnists/2026/03/the-high-cost-of-being-cheap/)."
    ]


sections : List ( String, List Block )
sections =
    [ ( "How it would work"
      , [ Steps
            [ ( "Twenty-five residents are drawn by lot", ", matched to the city by age, sex, income and neighborhood, and paid for their evenings. They hear from the public and set the goals for the money." )
            , ( "A jury of twelve decides how to measure results", "before anyone writes a plan, so nobody can pick the yardstick that flatters their own idea." )
            , ( "Three AI systems with different owners each write a plan", ", showing every price and where it came from. They advise and have no say in the result." )
            , ( "Registered voters rank the three plans", ", with \"none of these\" on the ballot. If that wins, the money stays in the general fund." )
            , ( "The council adopts the winner or explains in public why not.", "Iowa law [leaves the final budget to the council](https://www.legis.iowa.gov/docs/code/2026/384.16.pdf), so this shouldn't need a change in the law." )
            , ( "Every dollar is posted online", ", including what the pilot itself costs." )
            ]
        ]
      )
    , ( "What it would cost"
      , [ P "I estimate $40,000 to $80,000 over the two years, and an independent estimate should replace mine before anything starts. It covers pay for the residents and the jury, a ballot mailed to every household, translation, and an outside scorekeeper. That is about as much as the money being decided, which would be too much for a permanent program. It buys a fair test, and it should come from donors."
        , P "City staff shouldn't have to carry it either. When Burnsville, Minnesota, planned something similar in 2024, [staff time and other costs](https://www.startribune.com/it-could-cost-burnsville-300k-to-let-citizens-spend-100k-and-some-council-members-are-concerned/600382149) were put at two to three times the $100,000 residents would be spending. For another comparison, the lawsuit between Storm Lake and Buena Vista County has cost taxpayers [close to $1 million](https://www.stormlake.com/stories/tif-lawyer-fee-dispute-still-not-over,225311) in lawyers so far."
        ]
      )
    , ( "When to stop"
      , [ P "The pilot ends if any of these happens:"
        , Bullets
            [ ( "", "Fewer than 622 people vote. That is how many votes were cast for [the open council seat in 2025](https://buenavistacounty.iowa.gov/wp-content/uploads/2025/11/MIN-11-12-2025.pdf)." )
            , ( "", "After two years, trust in city government hasn't risen more than it has in a similar town that isn't taking part." )
            , ( "", "It runs 25% over the independent estimate." )
            ]
        , P "The scorekeeper can't work for the city, the AI companies or me, and the results get published whatever they show."
        ]
      )
    , ( "What you can do"
      , [ Bullets
            [ ( "Council members:", "Put a resolution on the agenda by March. It needs three promises: set the money aside, adopt the winner or explain why not, and publish the results. The mayor's [Civic Leadership Advisory Committee](https://stormlake.org/CivicAlerts.asp?AID=1368) was created to get more people involved, and it would be a good home for this." )
            , ( "Residents:", "Tell the council you want it. Regular meetings are at [5 p.m. on the first and third Mondays](https://stormlake.org/161/Council) at City Hall, 620 Erie Street, and the next one should be January 4. If your name is drawn, say yes." )
            , ( "Nonprofits:", "Write down what your grant paid for and what will stop without it, so the plans start from real numbers." )
            , ( "Donors:", "Pledge toward the running costs, so the city doesn't have to." )
            ]
        , P "If the council agrees by March, names can be drawn over the summer and residents can vote in January 2028, in time for the [April 30 budget deadline](https://www.legis.iowa.gov/docs/code/2026/24.17.pdf)."
        , P "Contact: [bhorsey16@gmail.com](mailto:bhorsey16@gmail.com)"
        , P "*This is the first step of a longer proposal, Civitas Volentium. If it doesn't work here, the rest shouldn't go ahead.*"
        ]
      )
    ]


view : Element msg
view =
    Html.article
        [ Attr.class "essay wrap" ]
        [ Html.header [ Attr.class "essay-head" ]
            [ Html.p [ Attr.class "eyebrow" ]
                [ Element.text ("proposal / " ++ dateLabel) ]
            , Html.h1 [ Attr.class "essay-title" ] [ Element.text title ]
            , Html.p [ Attr.class "essay-dek" ] [ Element.text dek ]
            , Html.p [ Attr.class "essay-byline" ]
                [ Html.b [] [ Element.text "Bazyl Horsey" ]
                ]
            ]
        , Html.div [ Attr.class "essay-body" ]
            (List.map viewBlock opening ++ List.concatMap viewSection sections)
        , Html.footer [ Attr.class "essay-end" ]
            [ Html.a [ Attr.class "btn", Attr.href "/" ] [ Element.text "Back to the portfolio" ]
            , Html.a [ Attr.class "btn", Attr.href "/writing/" ] [ Element.text "More writing" ]
            , Html.a [ Attr.class "btn", Attr.href "mailto:bhorsey16@gmail.com" ]
                [ Element.text "bhorsey16@gmail.com" ]
            ]
        ]


viewSection : ( String, List Block ) -> List (Element msg)
viewSection ( heading, blocks ) =
    Html.h2 [] [ Element.text heading ] :: List.map viewBlock blocks


viewBlock : Block -> Element msg
viewBlock block =
    case block of
        P text ->
            Html.p [] (inline text)

        Steps items ->
            Html.ol [ Attr.class "essay-steps" ] (List.map leadItem items)

        Bullets items ->
            Html.ul [ Attr.class "essay-bullets" ] (List.map leadItem items)


{-| An item with a bold lead, or with none when the lead is "". One span, so
the numbered list's grid sees a single content cell.
-}
leadItem : ( String, String ) -> Element msg
leadItem ( lead, rest ) =
    if lead == "" then
        Html.li [] [ Html.span [] (inline rest) ]

    else
        Html.li []
            [ Html.span []
                (Html.strong [] [ Element.text lead ]
                    :: inline
                        (if String.startsWith "," rest then
                            rest

                         else
                            " " ++ rest
                        )
                )
            ]


{-| Text is plain, with two bits of markup. Words in asterisks are italic.
`[label](url)` is a link. Links are cut out first, then each piece is split
on "*" so every odd piece sits inside the asterisks.
-}
inline : String -> List (Element msg)
inline text =
    List.concatMap
        (\piece ->
            case piece of
                Plain t ->
                    italics t

                Link label href ->
                    [ Html.a [ Attr.href href ] (italics label) ]
        )
        (pieces text)


type Piece
    = Plain String
    | Link String String


pieces : String -> List Piece
pieces text =
    case String.indexes "[" text of
        open :: _ ->
            let
                rest =
                    String.dropLeft (open + 1) text
            in
            case String.indexes "](" rest of
                mid :: _ ->
                    let
                        afterMid =
                            String.dropLeft (mid + 2) rest
                    in
                    case String.indexes ")" afterMid of
                        close :: _ ->
                            Plain (String.left open text)
                                :: Link (String.left mid rest) (String.left close afterMid)
                                :: pieces (String.dropLeft (close + 1) afterMid)

                        [] ->
                            [ Plain text ]

                [] ->
                    [ Plain text ]

        [] ->
            [ Plain text ]


italics : String -> List (Element msg)
italics text =
    String.split "*" text
        |> List.indexedMap Tuple.pair
        |> List.filter (\( _, piece ) -> piece /= "")
        |> List.map
            (\( i, piece ) ->
                if modBy 2 i == 1 then
                    Html.em [] [ Element.text piece ]

                else
                    Element.text piece
            )
