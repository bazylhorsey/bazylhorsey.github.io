module BridgeFund exposing (date, dateLabel, slug, title, view)

{-| "A $10,000 match for Storm Lake nonprofits", as its own page.

The words are mine. Only the layout lives here: the proposal is data, the
view turns it into an article. It goes with `StormLake`, the two-year pilot, and
each page links to the other.

-}

import Jorn.Attribute as Attr
import Jorn.Element as Element exposing (Element)
import Jorn.Element.Html as Html
import Wheel


title : String
title =
    "A $10,000 match for Storm Lake nonprofits"


slug : String
slug =
    "/writing/storm-lake-bridge-fund/"


date : String
date =
    "2026-12-28"


dateLabel : String
dateLabel =
    "2026.12"


{-| A step or a bullet is a bold lead and the rest of its text. A date is
the day and what has to happen by then.
-}
type Block
    = P String
    | Steps (List ( String, String ))
    | Bullets (List ( String, String ))
    | Dates (List ( String, String ))


{-| What comes before the first heading.
-}
opening : List Block
opening =
    [ P "For $10,000, Storm Lake could bring in $25,000 of private money for local groups that are about to lose their city grants."
    , P "In November the city council [suspended its grants to outside nonprofits](https://stormlake.openiowa.org/meetings/2026-11-02-city-council-nov-2-2026-87203f54-9199-43d2-b8af-9b8b91bd72ea) for the budget year that starts in July 2027. Those grants came to [about $35,000](https://citizenportal.ai/articles/10616582/iowa/buena-vista-county/storm-lake/council-considers-pausing-outside-agency-cash-grants-to-shore-up-city-services) last year. I grew up in Storm Lake, and I’m asking the council to set aside $10,000, one time, to match donations. A yes starts a drive for $25,000 from donors, and together they’d cover the gap for a year."
    ]


sections : List ( String, List Block )
sections =
    [ ( "What the city would get"
      , [ Bullets
            [ ( "$2.50 for every $1.", " The city puts in $10,000 and donors put in $25,000." )
            , ( "Control of its own money.", " The council decides which groups get the match, how much and on what terms." )
            , ( "No money up front.", " The city pays only after donors have given." )
            , ( "Nothing new to run.", " Donors give straight to each group. There’s no new fund, board or staff, and the match ends after one year." )
            ]
        , P "Saying no would save $10,000 and pass up the chance at $25,000 for local groups."
        ]
      )
    , ( "The city can cover it"
      , [ P "The council had a reason to cut these grants. A new state law limits growth in the city’s general fund property tax to 2%, which is worth [about $61,500](https://stormlakeradio.com/news/storm-lakes-financial-future-in-focus-as-council-examines-budget-options/) next year. A one-time match can come from reserves instead. [This year’s budget](https://www.stormlake.org/DocumentCenter/View/5703/2026-2027-Fiscal-Year-Budget) has the general fund ending with about $2.8 million, and $10,000 is less than half of 1% of that."
        , P "The council has done this before. In 2023 it [matched a $10,000 private gift](https://www.stormlake.com/stories/council-allows-17500-to-witter-gallery-for-mosaics-floor-replacement,53639) for the Witter Gallery."
        , P "The amount fits, too. The [2025-26 budget](https://www.stormlake.org/DocumentCenter/View/5341/FY-2025-2026-Proposed-Tax-Levy-Presentation) had $4,450 for Breakfast with Santa and $15,000 for Kids Fest, which the council has since [trimmed from next summer’s budget](https://stormlake.openiowa.org/meetings/2026-11-30-city-council-nov-30-2026-670f1fde-6713-4e30-8ef6-cb13487d3112). If there was room for breakfast with Santa, there should be room to help families buy groceries."
        ]
      )
    , ( "Where the money goes"
      , [ P "Food and energy help for families comes first. The [county foundation](https://bvcountyfoundation.org/) won’t pay for pantry food, so when the city’s money stops, it’s hard to replace."
        , P "Other groups that lost city money, or were turned down for it, can ask to be part of this, including the arts, local history and community events. I’ll name each group here once it says yes."
        ]
      )
    , ( "How it runs"
      , [ Dates
            [ ( "Feb 1, 2027", "The council votes on the match. A yes starts the donor drive." )
            , ( "Mar 5, 2027", "The city’s proposed tax figures [are due to the state](https://www.iowaleague.org/resource/approving-and-amending-the-budget/), so the match is easier to fit in before then." )
            , ( "May 28, 2027", "The donor drive ends." )
            , ( "July 2027", "The city pays its share." )
            , ( "October 2027", "Each group tells the council what the money did." )
            ]
        ]
      )
    , ( "What you can do"
      , [ Bullets
            [ ( "Council members:", " Put the $10,000 match on the February 1 agenda." )
            , ( "Nonprofits:", " Tell me if you want in, how much you need, what it would pay for and what other funding you have." )
            , ( "Donors:", " Tell me what you’d consider giving. You’d give straight to the group you choose." )
            , ( "Residents:", " Tell the council you want the match. It meets at [5 p.m. on the first and third Mondays](https://stormlake.org/161/Council) at City Hall, 620 Erie Street. If you could help run the drive in Storm Lake, tell me that too." )
            ]
        ]
      )
    ]



-- VIEW


view : Element msg
view =
    Html.article
        [ Attr.class "essay wrap" ]
        [ Html.header [ Attr.class "essay-head" ]
            [ Html.p [ Attr.class "eyebrow" ]
                [ Element.text ("proposal / " ++ dateLabel) ]
            , Html.h1 [ Attr.class "essay-title" ] [ Element.text title ]
            , Html.p [ Attr.class "essay-byline" ]
                [ Html.b [] [ Element.text "Bazyl Horsey" ]
                , Html.span [] [ Element.text "Dec 28, 2026" ]
                ]
            ]
        , Html.div [ Attr.class "essay-body" ]
            (List.map viewBlock opening
                ++ List.concatMap viewSection sections
                ++ closing
            )
        , Html.footer [ Attr.class "essay-end" ]
            [ Html.a [ Attr.class "btn", Attr.href "/" ] [ Element.text "Back to the portfolio" ]
            , Html.a [ Attr.class "btn", Attr.href "/writing/" ] [ Element.text "More writing" ]
            , Html.a [ Attr.class "btn", Attr.href "/writing/let-storm-lake-decide/" ] [ Element.text "The two-year pilot" ]
            ]
        ]


{-| The contact line is the proposal's own, so the footer doesn't repeat the
address the way the other pieces' footers have it.
-}
closing : List (Element msg)
closing =
    [ Html.p []
        [ Element.text "Write to me at "
        , Html.a [ Attr.href "mailto:bhorsey16@gmail.com" ] [ Element.text "bhorsey16@gmail.com" ]
        , Element.text "."
        ]
    ]


viewSection : ( String, List Block ) -> List (Element msg)
viewSection ( heading, blocks ) =
    Html.h2 [] [ Element.text heading ] :: List.map viewBlock blocks


viewBlock : Block -> Element msg
viewBlock block =
    case block of
        P text ->
            Html.p [] (Wheel.inline text)

        Steps items ->
            Html.ol [ Attr.class "essay-steps" ] (List.map item items)

        Bullets items ->
            Html.ul [ Attr.class "essay-bullets" ] (List.map item items)

        Dates rows ->
            dates rows


dates : List ( String, String ) -> Element msg
dates rows =
    Html.table [ Attr.class "essay-dates" ]
        [ Html.thead []
            [ Html.tr []
                [ Html.th [ Attr.attribute "scope" "col" ] [ Element.text "By" ]
                , Html.th [ Attr.attribute "scope" "col" ] [ Element.text "What has to happen" ]
                ]
            ]
        , Html.tbody [] (List.map dateRow rows)
        ]


dateRow : ( String, String ) -> Element msg
dateRow ( by, what ) =
    Html.tr []
        [ Html.th [ Attr.attribute "scope" "row" ] [ Element.text by ]
        , Html.td [] (Wheel.inline what)
        ]


item : ( String, String ) -> Element msg
item ( lead, rest ) =
    -- One span, so the numbered list's grid sees a single content cell.
    Html.li []
        [ Html.span []
            (Html.strong [] [ Element.text lead ] :: Wheel.inline rest)
        ]
