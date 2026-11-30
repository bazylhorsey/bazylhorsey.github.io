module Shell exposing
    ( Model
    , Msg(..)
    , Theme(..)
    , init
    , program
    , update
    , view
    )

{-| What every page of the site shares: the theme, the top bar with its
theme button, and the footer.

Each page is its own small program, compiled to its own script, so a page
only downloads the code and text it shows. The home page is `Main`, and the
pieces of writing are `EssayPage`, `StudyPage`, `ZonePage` and `WheelPage`.
A page gives `program` its own state, messages and content, and the shell
wraps them in the same frame on every page.

-}

import Jorn
import Jorn.Attribute as Attr
import Jorn.Effect as Effect exposing (Effect)
import Jorn.Element as Element exposing (Element)
import Jorn.Element.Html as Html
import Jorn.Event as Events
import Json.Decode as Decode
import Json.Encode as Encode exposing (Value)


type Theme
    = Paper
    | Night


type alias Model page =
    { theme : Theme
    , page : page
    }


type Msg msg
    = ToggleTheme
    | Page msg


{-| The page passes `{ "dark": true }` when the visitor picked night last
time, or has never picked and their OS is in dark mode. Anything else, or no
flags at all (the headless check), starts on paper.
-}
init : page -> Value -> Model page
init page flags =
    { theme =
        case Decode.decodeValue (Decode.field "dark" Decode.bool) flags of
            Ok True ->
                Night

            _ ->
                Paper
    , page = page
    }


{-| The theme also lives on `<html>` (body background, browser chrome, the
stored choice), so toggling it goes out as a client effect the page registers.
-}
update : (msg -> page -> ( page, Effect msg )) -> Msg msg -> Model page -> ( Model page, Effect (Msg msg) )
update updatePage msg model =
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

        Page pageMsg ->
            let
                ( page, effect ) =
                    updatePage pageMsg model.page
            in
            ( { model | page = page }, Effect.map Page effect )


{-| `home` says whether this is the home page, whose top bar links to its own
sections in place.
-}
view : { home : Bool } -> (page -> List (Element msg)) -> Model page -> Element (Msg msg)
view { home } viewPage model =
    Html.div
        [ Attr.class ("page page--" ++ themeName model.theme) ]
        [ topbar home model.theme
        , Html.main_ [] (List.map (Element.map Page) (viewPage model.page))
        , foot
        ]


{-| A page as a program, given its ports.
-}
program :
    { home : Bool
    , init : page
    , update : msg -> page -> ( page, Effect msg )
    , view : page -> List (Element msg)
    , ports : Jorn.Ports (Msg msg)
    }
    -> Jorn.Program Value (Model page) (Msg msg)
program page =
    Jorn.application
        { init = \flags -> ( init page.init flags, Effect.none )
        , update = update page.update
        , view = view { home = page.home } page.view
        , subscriptions = \_ -> Sub.none
        , ports = page.ports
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
                    [ ( "#claim", "claim" )
                    , ( "#work", "work" )
                    , ( "#path", "path" )
                    , ( "#writing", "writing" )

                    -- , ( "#band", "off hours" )
                    , ( "#contact", "contact" )
                    ]
                )
            , Html.button
                [ Attr.class "theme"
                , Attr.type_ "button"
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
                        ++ "there is no hand-written markup and no framework."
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
