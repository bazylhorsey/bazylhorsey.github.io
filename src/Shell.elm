port module Shell exposing
    ( Model
    , Msg(..)
    , Page
    , Theme(..)
    , init
    , program
    , static
    , update
    , view
    )

{-| What every page of the site shares: the theme, the top bar with its
theme button, and the footer.

Each page is its own small program, compiled to its own script, so a page
only downloads the code and text it shows. The home page is `Main`, and the
pieces of writing are `EssayPage`, `StudyPage`, `ZonePage` and `WheelPage`.
Each page module has a `Page` with its own state, messages and content, and
the shell wraps them in the same frame on every page. The same `Page` runs as
the page's program, renders its HTML in `Site`, and runs in the tests. A piece
of writing with no state of its own is just `static` and its content.

Every page's program is `program`, so the two ports Jorn talks to a program
through are declared once, here.

-}

import Jorn
import Jorn.Attribute as Attr
import Jorn.Effect as Effect exposing (Effect)
import Jorn.Element as Element exposing (Element)
import Jorn.Element.Html as Html
import Jorn.Event as Events
import Json.Decode as Decode
import Json.Encode as Encode exposing (Value)



-- PORTS


port toJorn : Value -> Cmd msg


port fromJorn : (Value -> msg) -> Sub msg


type Theme
    = Paper
    | Night


type alias Model page =
    { theme : Theme
    , page : page
    }


type Msg msg
    = ToggleTheme
    | PageMsg msg


{-| What a page adds to the shell. `home` says whether it's the home page,
whose top bar links to its own sections in place.
-}
type alias Page page msg =
    { home : Bool
    , init : page
    , update : msg -> page -> ( page, Effect msg )
    , view : page -> List (Element msg)
    }


{-| The `Page` for a piece of writing with nothing of its own to remember or
change: it only shows its content.
-}
static : List (Element Never) -> Page () Never
static content =
    { home = False
    , init = ()
    , update = \_ model -> ( model, Effect.none )
    , view = \_ -> content
    }


{-| The page passes `{ "dark": true }` when the visitor picked night last
time, or has never picked and their OS is in dark mode. Anything else, or no
flags at all (the headless check), starts on paper.
-}
init : Page page msg -> Value -> Model page
init page flags =
    { theme =
        case Decode.decodeValue (Decode.field "dark" Decode.bool) flags of
            Ok True ->
                Night

            _ ->
                Paper
    , page = page.init
    }


{-| The theme also lives on `<html>` (body background, browser chrome, the
stored choice), so toggling it goes out as a client effect the page registers.
-}
update : Page page msg -> Msg msg -> Model page -> ( Model page, Effect (Msg msg) )
update page msg model =
    case msg of
        ToggleTheme ->
            let
                theme =
                    if model.theme == Paper then
                        Night

                    else
                        Paper
            in
            ( { model | theme = theme }
            , Effect.client "theme" (Encode.string (themeName theme))
            )

        PageMsg pageMsg ->
            let
                ( next, effect ) =
                    page.update pageMsg model.page
            in
            ( { model | page = next }, Effect.map PageMsg effect )


view : Page page msg -> Model page -> Element (Msg msg)
view page model =
    Html.div
        [ Attr.class ("page page--" ++ themeName model.theme) ]
        [ topbar page.home model.theme
        , Html.main_ [] (List.map (Element.map PageMsg) (page.view model.page))
        , foot
        ]


{-| A page as a program.
-}
program : Page page msg -> Jorn.Program Value (Model page) (Msg msg)
program page =
    Jorn.application
        { init = \flags -> ( init page flags, Effect.none )
        , update = update page
        , view = view page
        , subscriptions = \_ -> Sub.none
        , ports = { toJorn = toJorn, fromJorn = fromJorn }
        }


themeName : Theme -> String
themeName theme =
    case theme of
        Paper ->
            "paper"

        Night ->
            "night"


topbar : Bool -> Theme -> Element (Msg msg)
topbar home theme =
    Html.header [ Attr.class "topbar" ]
        [ Html.div [ Attr.class "wrap topbar-in" ]
            [ Html.a [ Attr.class "mark", Attr.href "/" ] [ Element.text "Bazyl Horsey" ]
            , Html.nav [ Attr.class "topnav" ]
                (List.map
                    (navLink
                        (if home then
                            ""

                         else
                            "/"
                        )
                    )
                    -- In the order of the page. The stylesheet drops "claim"
                    -- on the narrowest phones, where six don't fit a row.
                    [ ( "#work", "work" )
                    , ( "#claim", "claim" )
                    , ( "#path", "path" )
                    , ( "#code", "code" )
                    , ( "#writing", "writing" )

                    -- , ( "#band", "off hours" )
                    , ( "#contact", "contact" )
                    ]
                )
            , Html.button
                [ Attr.class "theme"
                , Attr.type_ "button"

                -- The button only shows the theme it switches to, so say
                -- what pressing it does.
                , Attr.ariaLabel
                    (if theme == Paper then
                        "Switch to the night theme"

                     else
                        "Switch to the day theme"
                    )
                , Events.onClick ToggleTheme
                ]
                [ Element.text
                    (if theme == Paper then
                        "night"

                     else
                        "day"
                    )
                ]
            ]
        ]


navLink : String -> ( String, String ) -> Element msg
navLink base ( anchor, label ) =
    Html.a [ Attr.href (base ++ anchor) ] [ Element.text label ]


foot : Element msg
foot =
    Html.footer [ Attr.class "foot" ]
        [ Html.div [ Attr.class "wrap foot-in" ]
            [ Html.p [ Attr.class "foot-line" ]
                [ Element.text "Upkeep is hard. I do it anyway." ]
            , Html.p [ Attr.class "foot-sub" ]
                [ Element.text
                    ("Every element on this page is a value in an Elm program. "
                        ++ "Jorn diffs the view and ships only what changed, so "
                        ++ "there is no hand-written markup and no framework but "
                        ++ "my own."
                    )
                ]
            , Html.p [ Attr.class "foot-sub foot-fine" ]
                [ Element.text
                    ("Written in Elm against github.com/bazylhorsey/jorn. "
                        ++ "One stylesheet, one compiled script, zero "
                        ++ "dependencies."
                    )
                ]
            ]
        ]
