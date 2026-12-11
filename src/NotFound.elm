module NotFound exposing (description, main, page, slug, title)

{-| What a visitor gets at an address the site doesn't have. GitHub Pages
serves `/404.html` for every one of those, so everything it links to is
from the site's root.
-}

import Jorn
import Jorn.Attribute as Attr
import Jorn.Element as Element exposing (Element)
import Jorn.Element.Html as Html
import Json.Encode exposing (Value)
import Shell
import Writing


title : String
title =
    "Nothing at this address"


slug : String
slug =
    "/404.html"


description : String
description =
    "This address isn't on the site. The portfolio and the writing are one "
        ++ "link away."


page : Shell.Page () Never
page =
    Shell.static [ view ]


main : Jorn.Program Value (Shell.Model ()) (Shell.Msg Never)
main =
    Shell.program page


view : Element msg
view =
    Html.article [ Attr.class "essay wrap" ]
        [ Html.header [ Attr.class "essay-head" ]
            [ Html.p [ Attr.class "eyebrow" ] [ Element.text "404" ]
            , Html.h1 [ Attr.class "essay-title" ] [ Element.text "Nothing at this address." ]
            , Html.p [ Attr.class "essay-dek" ]
                [ Element.text
                    ("The page may have moved or the link may be cut short. "
                        ++ "Everything on the site is one step from here."
                    )
                ]
            , Html.div [ Attr.class "essay-end essay-end--top" ]
                [ Html.a [ Attr.class "btn btn-solid", Attr.href "/" ] [ Element.text "The portfolio" ]
                , Html.a [ Attr.class "btn", Attr.href "/writing/" ] [ Element.text "All writing" ]
                ]
            ]
        , Html.div [ Attr.class "essay-index" ]
            [ Html.section []
                [ Html.h2 [ Attr.class "group-label" ] [ Element.text "Maybe one of these" ]
                , Writing.list (Writing.deepDives ++ Writing.essays)
                ]
            ]
        ]
