module FeedTest exposing (suite)

{-| The RSS feed's text: its dates, its order and what it escapes.
-}

import Expect
import Feed
import Test exposing (Test, describe, test)


feed : List Feed.Item -> String
feed =
    Feed.rss { site = "https://example.com", home = "/writing/", description = "About" }


item : String -> String -> Feed.Item
item title published =
    { title = title, path = "/writing/" ++ title ++ "/", description = "", published = published }


{-| The titles in the order the feed has them, its own first.
-}
titles : String -> List String
titles text =
    String.split "<title>" text
        |> List.drop 1
        |> List.filterMap (String.split "</title>" >> List.head)


suite : Test
suite =
    describe "feed"
        [ test "writes a date the way RSS does" <|
            \_ ->
                Feed.pubDate "2026-08-01"
                    |> Expect.equal "01 Aug 2026 12:00:00 GMT"
        , test "newest first, and the same day in the order given" <|
            \_ ->
                feed [ item "old" "2026-08-01", item "first" "2026-12-28", item "second" "2026-12-28", item "middle" "2026-10-15" ]
                    |> titles
                    |> Expect.equal [ Feed.title, "first", "second", "middle", "old" ]
        , test "escapes what XML would read as markup" <|
            \_ ->
                feed [ { title = "R&D <fast>", path = "/a/", description = "", published = "2026-08-01" } ]
                    |> titles
                    |> Expect.equal [ Feed.title, "R&amp;D &lt;fast&gt;" ]
        ]
