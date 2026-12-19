module TrustcoreTest exposing (suite)

{-| The Trustcore page, run the way it runs in the browser: click the things
a visitor can click and check what it shows. Also that it stays unlisted: no
page of the portfolio links to it.
-}

import EssayPage
import Expect
import Jorn.Dev.Query as Query exposing (Query)
import Jorn.Dev.Simulate as Simulate exposing (Simulation)
import Jorn.Effect as Effect
import Jorn.Element as Element
import Json.Encode as Encode
import Main
import NotFound
import Shell
import StudyPage
import Test exposing (Test, describe, test)
import Trustcore
import WheelPage
import WritingIndex
import ZonePage


start : Simulation Trustcore.Model Trustcore.Msg
start =
    Simulate.application
        { init = \() -> ( Trustcore.init, Effect.none )
        , update = Trustcore.update
        , view = Trustcore.view
        }
        |> Simulate.start ()


button : String -> Query
button label =
    Query.element (Query.tag "button" |> Query.and (Query.text label))


shows : String -> Simulation model msg -> Bool
shows words simulation =
    Simulate.view simulation
        |> Query.has (Query.text words)


{-| The whole page as HTML.
-}
html : Simulation model msg -> String
html simulation =
    Element.toString (Simulate.view simulation)


current : Simulation Trustcore.Model msg -> Int
current simulation =
    (Simulate.model simulation).step


lastStep : Int
lastStep =
    List.length Trustcore.steps - 1


{-| Click Next step until the button isn't there.
-}
toTheEnd : Simulation Trustcore.Model Trustcore.Msg -> Simulation Trustcore.Model Trustcore.Msg
toTheEnd simulation =
    List.foldl (\_ -> Simulate.click (button "Next step")) simulation Trustcore.steps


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


{-| Written as an escape, so this file has none either.
-}
emDash : String
emDash =
    "\u{2014}"


{-| A portfolio page as it starts, as HTML.
-}
portfolio : Shell.Page page msg -> String
portfolio page =
    Simulate.application
        { init = \given -> ( Shell.init page given, Effect.none )
        , update = Shell.update page
        , view = Shell.view page
        }
        |> Simulate.start (Encode.object [])
        |> html


suite : Test
suite =
    describe "trustcore"
        [ test "every top bar link has a section to land on" <|
            \_ ->
                let
                    view =
                        Simulate.view start
                in
                [ "top", "how", "proof", "pricing", "providers", "faq" ]
                    |> List.filter
                        (\anchor ->
                            not
                                (Query.has (Query.tag "a" |> Query.and (Query.attribute "href" ("#" ++ anchor))) view
                                    && Query.has (Query.attribute "id" anchor) view
                                )
                        )
                    |> Expect.equal []
        , describe "the request in the hero"
            [ test "starts by asking" <|
                \_ ->
                    ( shows "Approval needed" start, shows "Decline" start, shows "Approve" start )
                        |> Expect.equal ( True, True, True )
            , test "declining says nothing left the office" <|
                \_ ->
                    start
                        |> Simulate.click (button "Decline")
                        |> (\declined -> ( shows "Declined. Nothing left the office." declined, shows "Approve" declined ))
                        |> Expect.equal ( True, False )
            , test "approving says it was sent, and who answers for it" <|
                \_ ->
                    start
                        |> Simulate.click (button "Approve")
                        |> shows "Sent, under your name."
                        |> Expect.equal True
            , test "asking again puts the request back" <|
                \_ ->
                    start
                        |> Simulate.click (button "Approve")
                        |> Simulate.click (button "Ask again")
                        |> (\again -> ( shows "Approval needed" again, shows "Decline" again ))
                        |> Expect.equal ( True, True )
            ]
        , describe "the demo"
            [ test "Next step goes through every step and ends on Start over" <|
                \_ ->
                    start
                        |> toTheEnd
                        |> (\ended -> ( current ended, shows "Start over" ended, shows "Next step" ended ))
                        |> Expect.equal ( lastStep, True, False )
            , test "Start over goes back to the first step" <|
                \_ ->
                    start
                        |> toTheEnd
                        |> Simulate.click (button "Start over")
                        |> current
                        |> Expect.equal 0
            , test "Back on the first step stays there" <|
                \_ ->
                    start
                        |> Simulate.message (Trustcore.GoTo -1)
                        |> current
                        |> Expect.equal 0
            , test "Back goes back one" <|
                \_ ->
                    start
                        |> Simulate.click (button "Next step")
                        |> Simulate.click (button "Next step")
                        |> Simulate.click (button "Back")
                        |> current
                        |> Expect.equal 1
            , test "a step in the list opens that step" <|
                \_ ->
                    let
                        third =
                            List.drop 2 Trustcore.steps
                                |> List.head
                                |> Maybe.map .short
                                |> Maybe.withDefault ""
                    in
                    start
                        |> Simulate.click (Query.element (Query.aria "label" ("Step 3: " ++ third)))
                        |> current
                        |> Expect.equal 2
            , test "the steps add up to what the log reports" <|
                \_ ->
                    Trustcore.tally lastStep
                        |> Expect.equal { refused = 3, held = 2, left = 1 }
            , test "the tally starts at nothing" <|
                \_ ->
                    Trustcore.tally 0
                        |> Expect.equal { refused = 0, held = 0, left = 0 }
            , test "the bad send is declined and the good one is sent" <|
                \_ ->
                    ( shows "DECLINED" (Simulate.message (Trustcore.GoTo 5) start)
                    , shows "SENT" (Simulate.message (Trustcore.GoTo 6) start)
                    )
                        |> Expect.equal ( True, True )
            ]
        , describe "the check"
            [ test "a clean log passes" <|
                \_ ->
                    ( shows "OK" start, shows "FAILED" start )
                        |> Expect.equal ( True, False )
            , test "changing one word fails the check" <|
                \_ ->
                    start
                        |> Simulate.click (button "Change one word in the log")
                        |> (\tampered -> ( shows "FAILED" tampered, shows "OK" tampered ))
                        |> Expect.equal ( True, False )
            , test "putting the log back passes again" <|
                \_ ->
                    start
                        |> Simulate.click (button "Change one word in the log")
                        |> Simulate.click (button "Put the log back")
                        |> shows "OK"
                        |> Expect.equal True
            , test "copying says so only where it was pressed" <|
                \_ ->
                    start
                        |> Simulate.click (Query.element (Query.aria "label" "Copy the command"))
                        |> Simulate.view
                        |> Query.findAll (Query.element (Query.class "run-copy"))
                        |> List.map (\copy -> String.contains ">Copied<" (Element.toString copy))
                        |> Expect.equal [ True, False ]
            ]
        , describe "for your office"
            [ test "starts on law firms" <|
                \_ ->
                    start
                        |> Simulate.view
                        |> Query.findAll (Query.element (Query.tag "button" |> Query.and (Query.aria "pressed" "true") |> Query.and (Query.class "tab")))
                        |> List.map Element.toString
                        |> List.map (String.contains ">Law firms<")
                        |> Expect.equal [ True ]
            , test "each kind of office shows its own duty" <|
                \_ ->
                    [ ( "Clinics", "HIPAA, 45 CFR §164.502(e)" )
                    , ( "Labs", "Data use agreements; US export rules (EAR, ITAR)" )
                    , ( "Law firms", "ABA Formal Opinion 512, 2024" )
                    ]
                        |> List.map (\( label, source ) -> shows source (Simulate.click (button label) start))
                        |> Expect.equal [ True, True, True ]
            ]
        , test "every button has a handler" <|
            \_ ->
                start
                    |> Simulate.click (button "Decline")
                    |> Simulate.click (button "Ask again")
                    |> Simulate.click (button "Approve")
                    |> Simulate.click (button "Next step")
                    |> Simulate.click (button "Back")
                    |> Simulate.click (button "Clinics")
                    |> Simulate.click (button "Change one word in the log")
                    |> noProblems
        , test "every email link has a subject" <|
            \_ ->
                start
                    |> Simulate.view
                    |> Query.findAll (Query.element (Query.tag "a"))
                    |> List.map Element.toString
                    |> List.filter (String.contains "mailto:")
                    |> List.filter (not << String.contains "?subject=")
                    |> Expect.equal []
        , test "no em dashes" <|
            \_ ->
                ( String.contains emDash (html start)
                , String.contains emDash (Element.toString Trustcore.shareCard)
                , String.contains emDash (Trustcore.title ++ Trustcore.description)
                )
                    |> Expect.equal ( False, False, False )
        , test "no page of the portfolio links to it yet" <|
            \_ ->
                [ portfolio Main.page
                , portfolio EssayPage.page
                , portfolio StudyPage.page
                , portfolio ZonePage.page
                , portfolio WheelPage.page
                , portfolio WritingIndex.page
                , portfolio NotFound.page
                ]
                    |> List.filter (String.contains "/trustcore")
                    |> List.length
                    |> Expect.equal 0
        ]
