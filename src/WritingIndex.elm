module WritingIndex exposing (description, main, page, slug, title)

{-| The index at `/writing/`: every piece, and what each podcast covers.

Each piece lives at `/writing/<name>/`, so this is the address someone lands
on when they cut the end off one of those. It used to be the host's stock
not-found page.

-}

import Feed
import Jorn
import Jorn.Attribute as Attr
import Jorn.Element as Element exposing (Element)
import Jorn.Element.Html as Html
import Json.Encode exposing (Value)
import Shell
import Writing


title : String
title =
    "Writing"


slug : String
slug =
    "/writing/"


description : String
description =
    "Deep dives, essays, podcasts and older posts by Bazyl Horsey on applied "
        ++ "AI in production: edge inference, air-gapped deployment, and what "
        ++ "it takes to keep it running on a customer's site."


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
            [ Html.p [ Attr.class "eyebrow" ] [ Element.text "index" ]
            , Html.h1 [ Attr.class "essay-title" ] [ Element.text title ]
            , Html.p [ Attr.class "essay-dek" ]
                [ Element.text
                    ("Deep dives first, then essays, podcasts and research, "
                        ++ "then what ran on other people's sites."
                    )
                ]
            , Html.p [ Attr.class "essay-follow" ]
                [ Element.text "Follow me on "
                , Html.a [ Attr.href "https://www.linkedin.com/in/bazyl-horsey-075506139" ] [ Element.text "LinkedIn" ]
                , Element.text " or by "
                , Html.a [ Attr.href Feed.path ] [ Element.text "RSS" ]
                , Element.text "."
                ]
            ]
        , Html.div [ Attr.class "essay-index" ]
            [ group "Deep dives" Writing.deepDives
            , group "Essays" Writing.essays
            , talks "Podcasts" Writing.podcasts
            , talks "Research" [ Writing.paper ]
            , group "Elsewhere" Writing.elsewhere
            ]
        , Html.footer [ Attr.class "essay-end" ]
            [ Html.a [ Attr.class "btn", Attr.href "/" ] [ Element.text "Back to the portfolio" ] ]
        ]


group : String -> List Writing.Post -> Element msg
group label posts =
    Html.section []
        [ Html.h2 [ Attr.class "group-label" ] [ Element.text label ]
        , Writing.list posts
        ]


talks : String -> List Writing.Talk -> Element msg
talks label items =
    Html.section []
        [ Html.h2 [ Attr.class "group-label" ] [ Element.text label ]
        , Html.div [ Attr.class "writes" ] (List.map Writing.card items)
        ]
