module PagesTest exposing (suite)

{-| Every page runs the way it does in the browser, without one: start it,
click things, and check what it shows. `npx elm-test` runs these.
-}

import BridgeFund
import BridgeFundPage
import EssayPage
import Expect
import Feed
import Jorn.Dev.Query as Query exposing (Query)
import Jorn.Dev.Simulate as Simulate exposing (Simulation)
import Jorn.Effect as Effect
import Jorn.Element as Element
import Json.Encode as Encode exposing (Value)
import Main
import NotFound
import Shell
import StormLake
import StormLakePage
import StudyPage
import Test exposing (Test, describe, test)
import WheelPage
import Writing
import WritingIndex
import ZonePage


start : Value -> Shell.Page page msg -> Simulation (Shell.Model page) (Shell.Msg msg)
start flags page =
    Simulate.application
        { init = \given -> ( Shell.init page given, Effect.none )
        , update = Shell.update page
        , view = Shell.view page
        }
        |> Simulate.start flags


paper : Value
paper =
    Encode.object [ ( "saved", Encode.null ), ( "dark", Encode.bool False ) ]


night : Value
night =
    Encode.object [ ( "saved", Encode.null ), ( "dark", Encode.bool True ) ]


{-| A visitor whose OS is dark but who picked paper last time.
-}
savedPaper : Value
savedPaper =
    Encode.object [ ( "saved", Encode.string "paper" ), ( "dark", Encode.bool True ) ]


{-| The flags the build renders the HTML with: none.
-}
built : Value
built =
    Encode.object []


theme : Query
theme =
    Query.element (Query.tag "button" |> Query.and (Query.class "theme"))


filter : String -> Query
filter label =
    Query.element (Query.class "filters")
        |> Query.child (Query.tag "button" |> Query.and (Query.text label))


{-| The text of every filter button marked on.
-}
filtersOn : Simulation model msg -> List String
filtersOn simulation =
    Simulate.view simulation
        |> Query.findAll (Query.element (Query.class "filter is-on"))
        |> List.map Element.toString


workCards : Simulation model msg -> Int
workCards simulation =
    Simulate.view simulation
        |> Query.findAll (Query.element (Query.class "work") |> Query.child (Query.class "card"))
        |> List.length


{-| How many elements of the page as it stands match.
-}
count : Query -> Simulation model msg -> Int
count query simulation =
    Simulate.view simulation
        |> Query.findAll query
        |> List.length


noProblems : Simulation model msg -> Expect.Expectation
noProblems simulation =
    Simulate.history simulation
        |> List.filterMap
            (\happened ->
                case happened of
                    Simulate.Problem problem ->
                        Just problem.message

                    _ ->
                        Nothing
            )
        |> Expect.equal []


suite : Test
suite =
    describe "pages"
        [ describe "home"
            [ test "starts with every piece of work showing" <|
                \_ ->
                    start paper Main.page
                        |> filtersOn
                        |> Expect.equal [ "<button aria-pressed=\"true\" class=\"filter is-on\" type=\"button\">everything</button>" ]
            , test "each filter marks itself and narrows the list" <|
                \_ ->
                    let
                        everything =
                            workCards (start paper Main.page)
                    in
                    [ "frameworks", "tools", "upstream", "experiments" ]
                        |> List.map
                            (\label ->
                                let
                                    filtered =
                                        start paper Main.page |> Simulate.click (filter label)
                                in
                                ( filtersOn filtered, workCards filtered > 0 && workCards filtered < everything )
                            )
                        |> Expect.equal
                            (List.map
                                (\label -> ( [ "<button aria-pressed=\"true\" class=\"filter is-on\" type=\"button\">" ++ label ++ "</button>" ], True ))
                                [ "frameworks", "tools", "upstream", "experiments" ]
                            )
            , test "everything brings the whole list back" <|
                \_ ->
                    start paper Main.page
                        |> Simulate.click (filter "tools")
                        |> Simulate.click (filter "everything")
                        |> workCards
                        |> Expect.equal (workCards (start paper Main.page))
            , test "the testimonial arrows have handlers" <|
                \_ ->
                    start paper Main.page
                        |> Simulate.click (Query.element (Query.aria "label" "Next"))
                        |> Simulate.click (Query.element (Query.aria "label" "Previous"))
                        |> noProblems
            , test "the top bar links to the sections in place" <|
                \_ ->
                    start paper Main.page
                        |> Simulate.view
                        |> Query.has (Query.tag "a" |> Query.and (Query.attribute "href" "#work"))
                        |> Expect.equal True
            , test "every top bar link has a section to land on" <|
                \_ ->
                    let
                        view =
                            Simulate.view (start paper Main.page)
                    in
                    [ "work", "writing", "claim", "path", "code", "contact" ]
                        |> List.filter
                            (\anchor ->
                                not
                                    (Query.has (Query.tag "a" |> Query.and (Query.attribute "href" ("#" ++ anchor))) view
                                        && Query.has (Query.attribute "id" anchor) view
                                    )
                            )
                        |> Expect.equal []
            , test "the hero carries four numbers" <|
                \_ ->
                    start paper Main.page
                        |> count (Query.element (Query.class "proof") |> Query.child (Query.tag "li"))
                        |> Expect.equal 4
            , test "three cases, each under its own figure" <|
                \_ ->
                    let
                        home =
                            start paper Main.page
                    in
                    ( count (Query.element (Query.class "cases") |> Query.child (Query.class "case")) home
                    , count (Query.element (Query.class "case") |> Query.child (Query.class "diagram--case")) home
                    )
                        |> Expect.equal ( 3, 3 )
            , test "every card of open source has a link to open" <|
                \_ ->
                    let
                        home =
                            start paper Main.page
                    in
                    count (Query.element (Query.class "card") |> Query.child (Query.class "card-links")) home
                        |> Expect.equal (workCards home)
            ]
        , describe "every page"
            (List.concat
                [ everyPage "home" Main.page
                , everyPage "essay" EssayPage.page
                , everyPage "case study" StudyPage.page
                , everyPage "phantom zone" ZonePage.page
                , everyPage "wheel" WheelPage.page
                , everyPage "bridge fund" BridgeFundPage.page
                , everyPage "storm lake" StormLakePage.page
                , everyPage "writing index" WritingIndex.page
                , everyPage "not found" NotFound.page
                ]
            )
        , test "a piece of writing links back to the home page's sections" <|
            \_ ->
                start paper EssayPage.page
                    |> Simulate.view
                    |> Query.has (Query.tag "a" |> Query.and (Query.attribute "href" "/#work"))
                    |> Expect.equal True
        , test "a piece of writing links to the index of all of them" <|
            \_ ->
                [ linksTo "/writing/" EssayPage.page
                , linksTo "/writing/" StudyPage.page
                , linksTo "/writing/" ZonePage.page
                , linksTo "/writing/" WheelPage.page
                , linksTo "/writing/" BridgeFundPage.page
                , linksTo "/writing/" StormLakePage.page
                ]
                    |> Expect.equal [ True, True, True, True, True, True ]
        , test "the two Storm Lake proposals link to each other" <|
            \_ ->
                ( linksTo StormLake.slug BridgeFundPage.page, linksTo BridgeFund.slug StormLakePage.page )
                    |> Expect.equal ( True, True )
        , test "the writing index links to every piece" <|
            \_ ->
                (Writing.deepDives ++ Writing.essays ++ Writing.elsewhere)
                    |> List.map (\post -> linksTo post.href WritingIndex.page)
                    |> List.all identity
                    |> Expect.equal True
        , test "the writing index links to LinkedIn and the feed" <|
            \_ ->
                ( linksTo "https://www.linkedin.com/in/bazyl-horsey-075506139" WritingIndex.page, linksTo Feed.path WritingIndex.page )
                    |> Expect.equal ( True, True )
        , test "the not-found page links home and to the writing" <|
            \_ ->
                ( linksTo "/" NotFound.page, linksTo "/writing/" NotFound.page )
                    |> Expect.equal ( True, True )
        , test "the writing index links to every podcast and the paper" <|
            \_ ->
                talkLinks
                    |> List.filter (\href -> not (linksTo href WritingIndex.page))
                    |> Expect.equal []
        , test "the home page links to every podcast and the paper" <|
            \_ ->
                List.map (Writing.summary >> .href) (Writing.podcasts ++ [ Writing.paper ])
                    |> List.filter (\href -> not (linksTo href Main.page))
                    |> Expect.equal []
        , test "the home page shows the match for Storm Lake and leaves the pilot to the index" <|
            \_ ->
                ( linksTo BridgeFund.slug Main.page, linksTo StormLake.slug Main.page )
                    |> Expect.equal ( True, False )
        , test "the home page links to the writing index" <|
            \_ ->
                linksTo "/writing/" Main.page
                    |> Expect.equal True
        ]


{-| Every address the podcasts and the paper link to.
-}
talkLinks : List String
talkLinks =
    (Writing.podcasts ++ [ Writing.paper ])
        |> List.concatMap .links
        |> List.map Tuple.second


{-| Whether a page, as it starts, has a link to this address.
-}
linksTo : String -> Shell.Page page msg -> Bool
linksTo href page =
    start paper page
        |> Simulate.view
        |> Query.has (Query.tag "a" |> Query.and (Query.attribute "href" href))


{-| What the shell gives every page: the theme it starts in, and the button
that switches it.
-}
everyPage : String -> Shell.Page page msg -> List Test
everyPage name page =
    [ test (name ++ " starts on paper") <|
        \_ ->
            start paper page
                |> showsTheme
                |> Expect.equal ( "paper", "night" )
    , test (name ++ " starts at night for a dark-mode visitor") <|
        \_ ->
            start night page
                |> showsTheme
                |> Expect.equal ( "night", "day" )
    , test (name ++ " keeps a saved pick over the OS") <|
        \_ ->
            start savedPaper page
                |> showsTheme
                |> Expect.equal ( "paper", "night" )
    , test (name ++ " is built without a theme, for the stylesheet to pick") <|
        \_ ->
            start built page
                |> showsTheme
                |> Expect.equal ( "unset", "night" )
    , test (name ++ " switches from the built page to night") <|
        \_ ->
            start built page
                |> Simulate.click theme
                |> showsTheme
                |> Expect.equal ( "night", "day" )
    , test (name ++ " switches the theme and back") <|
        \_ ->
            start paper page
                |> Simulate.click theme
                |> (\switched -> ( showsTheme switched, showsTheme (Simulate.click theme switched) ))
                |> Expect.equal ( ( "night", "day" ), ( "paper", "night" ) )
    ]


{-| The theme the page shows, and what its button offers.
-}
showsTheme : Simulation model msg -> ( String, String )
showsTheme simulation =
    let
        view =
            Simulate.view simulation

        shown =
            if Query.matches (Query.class "page--night") view then
                "night"

            else if Query.matches (Query.class "page--paper") view then
                "paper"

            else if Query.matches (Query.class "page--unset") view then
                "unset"

            else
                "neither"

        offered =
            if Query.has (Query.class "theme" |> Query.and (Query.text "day")) view then
                "day"

            else if Query.has (Query.class "theme" |> Query.and (Query.text "night")) view then
                "night"

            else
                "no button"
    in
    ( shown, offered )
