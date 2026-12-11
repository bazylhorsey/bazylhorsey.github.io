module CardsTest exposing (suite)

{-| The share cards, checked without drawing them: which ones there are, what
each says, and where its image goes. Drawing them takes a browser, and
`og/README.md` has that part.
-}

import Card exposing (Card)
import Cards
import Expect
import Jorn.Dev.Query as Query
import Test exposing (Test, describe, test)
import Writing


{-| The pieces on this site, which are the ones that get a card of their own.
-}
pieces : List Writing.Post
pieces =
    Writing.deepDives ++ Writing.essays


cardFor : String -> Maybe Card
cardFor path =
    Cards.cards
        |> List.filter (\card -> Card.path card == path)
        |> List.head


{-| Whether the card has an element of this class with exactly this text.
-}
says : String -> String -> Card -> Bool
says class text card =
    Card.view card
        |> Query.has (Query.class class |> Query.and (Query.text text))


{-| The sizes a card's title is there at, in the order they're on the page.
-}
titleSizes : Card -> List Int
titleSizes card =
    Card.view card
        |> Query.findAll (Query.element (Query.class "title"))
        |> List.filterMap
            (\title ->
                Card.sizes
                    |> List.filter (\size -> Query.matches (Query.style "font-size" (String.fromInt size ++ "px")) title)
                    |> List.head
            )


suite : Test
suite =
    describe "share cards"
        [ test "there is one for the home page and one for each piece of writing" <|
            \_ ->
                List.map Card.path Cards.cards
                    |> List.sort
                    |> Expect.equal (List.sort ("/" :: List.map .href pieces))
        , test "a piece's card carries its outlet, its date and its title" <|
            \_ ->
                pieces
                    |> List.filter
                        (\post ->
                            case cardFor post.href of
                                Just card ->
                                    not
                                        (says "eyebrow" (post.outlet ++ " / " ++ post.date) card
                                            && says "title" post.title card
                                        )

                                Nothing ->
                                    True
                        )
                    |> List.map .title
                    |> Expect.equal []
        , test "the home page's card has my name on it" <|
            \_ ->
                says "name" "Bazyl Horsey" Card.home
                    |> Expect.equal True
        , test "a title can be anything from 72 to 168px, in steps of 4" <|
            \_ ->
                Card.sizes
                    |> Expect.equal (List.map (\step -> 72 + 4 * step) (List.range 0 24))
        , test "a piece's card holds its title at every size, smallest first, each with its dek" <|
            \_ ->
                Cards.cards
                    |> List.filter (\card -> Card.path card /= "/")
                    |> List.filter
                        (\card ->
                            (titleSizes card /= Card.sizes)
                                || (List.length (Query.findAll (Query.element (Query.class "dek")) (Card.view card))
                                        /= List.length Card.sizes
                                   )
                        )
                    |> List.map Card.path
                    |> Expect.equal []
        , test "a card's image is named for its page" <|
            \_ ->
                [ Card.image "/"
                , Card.image "/writing/escapes-multiply/"
                , Card.image "/writing/passion-of-the-wheel/"
                ]
                    |> Expect.equal
                        [ "/og/home.png"
                        , "/og/escapes-multiply.png"
                        , "/og/passion-of-the-wheel.png"
                        ]
        , test "no two cards draw the same image" <|
            \_ ->
                let
                    images =
                        List.map (Card.path >> Card.image) Cards.cards
                in
                List.filter (\image -> List.length (List.filter ((==) image) images) > 1) images
                    |> Expect.equal []
        ]
