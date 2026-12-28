module BridgeFund exposing (date, dateLabel, slug, title, view)

{-| "A one-year bridge fund for Storm Lake nonprofits", as its own page.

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
    "A one-year bridge fund for Storm Lake nonprofits"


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
    [ P "In November the Storm Lake City Council [suspended its grants to outside nonprofits](https://stormlake.com/stories/city-of-sl-leaves-upper-des-moines-non-profits-out-in-the-cold,221993) for [the budget year that starts in July 2027](https://stormlake.openiowa.org/meetings/2026-11-02-city-council-nov-2-2026-87203f54-9199-43d2-b8af-9b8b91bd72ea). I grew up in Storm Lake, and I’m proposing a $35,000 fund to cover that one year. Donors would give $25,000, the city would add up to $10,000, and five local people would choose the groups. No one named here has agreed to it yet."
    ]


sections : List ( String, List Block )
sections =
    [ ( "The gap"
      , [ P "The city’s cash grants came to about $35,000 last year, according to [a summary of an October council meeting](https://citizenportal.ai/articles/10616582/iowa/buena-vista-county/storm-lake/council-considers-pausing-outside-agency-cash-grants-to-shore-up-city-services). In the 2025-26 budget, [$15,000 each](https://www.stormlake.com/stories/city-snuffs-funding-requests,141591) went to Upper Des Moines Opportunity, which [runs a food pantry and helps with utility bills](https://stormlakeradio.com/local-news/storm-lake-city-council-hears-outside-agency-funding-requests/), and Storm Lake United, which puts on community events and supports local businesses."
        , P "The council had a reason to stop. A new state law limits growth in the city’s general fund property tax to 2%, which is worth [about $61,500](https://stormlakeradio.com/news/storm-lakes-financial-future-in-focus-as-council-examines-budget-options/) next year. Restoring all $35,000 would use more than half of that, and [the library is looking for savings too](https://stormlakeradio.com/news/storm-lake-officials-weigh-library-changes-to-balance-future-budget/)."
        , P "The suspension covers one budget year so far. In October the council talked about two or three, so the gap could outlast this fund."
        , P "The [Buena Vista County Community Foundation](https://bvcountyfoundation.org/) can’t fill it from its regular grants. Those only pay for permanent, capital-type projects, and its own example of what it won’t fund is food for a pantry."
        ]
      )
    , ( "How it would work"
      , [ Steps
            [ ( "The Community Foundation of Greater Des Moines holds the money.", " It [supports the county’s own foundation](https://stormlakeradio.com/news/bv-county-community-foundation-distributes-funds) and has taken donations for [Buena Vista County’s disaster recovery fund](https://www.kcrg.com/2025/12/05/sioux-rapids-launches-fundraising-campaign-rebuild-flood-damaged-american-legion-post/). It offers [committee advised funds](https://www.desmoinesfoundation.org/committee-advised-funds-1.aspx), where a group raises the money and a committee recommends the grants. I wouldn’t hold any of it or have a vote." )
            , ( "Five local people choose.", " Two would come from the county foundation’s board, one from a service club such as Kiwanis, and two would be residents who apply for a seat. Anyone with a tie to an applicant sits out that vote." )
            , ( "Groups apply on one short form.", " Any nonprofit serving Storm Lake that could have asked for a city grant can ask here, and food, utility help and events all count. The requests go online for two weeks so anyone in town can comment before the committee decides." )
            , ( "The city adds its share last.", " Once donors reach $25,000, the city adds up to $10,000 under a written agreement, because [Iowa cities can’t simply donate to a nonprofit](https://marshallcountyia.gov/files/supervisors/advisory_on_public_purpose_funds_going_to_private_nonprofits_72336.pdf). The council approves the awards its money pays for. Ames [handles its human services money this way](https://www.cityofames.org/files/assets/city/v/1/finance/documents/2025-26-asset-budget-wrap-up-report.pdf): volunteers review the requests, and the council approves the city’s share." )
            , ( "Every award goes online,", " along with a one-page report from each group on what the money did." )
            ]
        ]
      )
    , ( "What it costs to run"
      , [ P "About $350. The Des Moines foundation [charges 1% a year](https://desmoinesfoundation.org/filesimages/2025/PDFs/Committee%20Advised%20Fund-%20Admin%20Fees.pdf) on a fund this size, with a $250 minimum, and investment fees are separate. There are no ballots, paid panels or consultants, so nearly every dollar would reach a group."
        , P "I’ve also proposed [a two-year trial with a citywide vote](/writing/let-storm-lake-decide/). Running it would cost $40,000 to $80,000, about as much as the money being decided. The bridge comes first, because these groups lose their grants in July 2027."
        ]
      )
    , ( "Dates"
      , [ Dates
            [ ( "Jan 22, 2027", "The Des Moines foundation confirms it can hold the fund. The county foundation says whether two board members would serve. The groups that lost grants say whether a shared drive would help them." )
            , ( "Feb 1, 2027", "The council takes up the match." )
            , ( "Mar 5, 2027", "The city’s proposed tax figures [are due to the state](https://www.iowaleague.org/resource/approving-and-amending-the-budget/). After the hearing that follows, the levy can go down but not up. The full budget is due April 30." )
            , ( "May 28, 2027", "The donor drive ends, and the requests go online for comment." )
            , ( "July 2027", "The committee has decided, and the money goes out." )
            , ( "October 2027", "The groups report to the council before its next budget talks." )
            ]
        ]
      )
    , ( "What could stop it"
      , [ Bullets
            [ ( "The groups say it would hurt them.", " A shared drive could pull donors away from their own fundraising. If Upper Des Moines Opportunity or Storm Lake United thinks it would, I’ll stop." )
            , ( "Donors give less than $25,000.", " The city owes nothing, and the committee awards whatever came in." )
            , ( "No foundation will hold the fund.", " Then donors can give straight to the groups, and the council can match them through [the grant agreements it already uses](https://stormlakeradio.com/news/storm-lake-opens-funding-applications-for-fiscal-year-2027/)." )
            , ( "Donors become the permanent answer.", " A fund like this could make the cut easier to keep. It closes after one year, so the council has to decide again." )
            ]
        ]
      )
    , ( "What you can do"
      , [ Bullets
            [ ( "Nonprofits:", " Write down what your grant paid for and what stops in July 2027. If you need something permanent, such as lighting or a repair, the county foundation has [about $60,000](https://bvcountyfoundation.org/) to give this winter. Applications close at 4 p.m. on Jan 13, 2027." )
            , ( "Council members:", " Put the match on an agenda by February 1. If there’s no cash for it, keep the in-kind help the city already gives." )
            , ( "Donors:", " Don’t send money yet. Tell me what you’d consider giving, and I’ll write back once the fund is open." )
            , ( "Residents:", " Tell the council what you think. It meets at [5 p.m. on the first and third Mondays](https://stormlake.org/161/Council) at City Hall, 620 Erie Street, and the next meeting is Jan 4, 2027. If you’d serve on the committee, tell me that too." )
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
