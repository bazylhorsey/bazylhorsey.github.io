module Feed exposing (Item, path, pubDate, rss, title)

{-| The RSS feed at `/feed.xml`: the pieces that live on this site, newest
first, each with its title, its description and a link. `Site` makes it from
the same list as the pages, so a new piece is in the feed once it has a page.
-}


type alias Item =
    { title : String
    , path : String
    , description : String
    , published : String
    }


path : String
path =
    "/feed.xml"


title : String
title =
    "Bazyl Horsey: writing"


{-| The whole feed. `site` is the address the paths go after, and
`description` is the feed's own.
-}
rss : { site : String, home : String, description : String } -> List Item -> String
rss channel items =
    "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n"
        ++ "<rss version=\"2.0\" xmlns:atom=\"http://www.w3.org/2005/Atom\">\n"
        ++ "  <channel>\n"
        ++ tag "    " "title" title
        ++ tag "    " "link" (channel.site ++ channel.home)
        ++ tag "    " "description" channel.description
        ++ tag "    " "language" "en"
        ++ ("    <atom:link href=\"" ++ escape (channel.site ++ path) ++ "\" rel=\"self\" type=\"application/rss+xml\"/>\n")
        ++ String.concat (List.map (entry channel.site) (newestFirst items))
        ++ "  </channel>\n"
        ++ "</rss>\n"


{-| Pieces from the same day stay in the order they came in.
-}
newestFirst : List Item -> List Item
newestFirst =
    List.sortWith (\a b -> compare b.published a.published)


entry : String -> Item -> String
entry site item =
    "    <item>\n"
        ++ tag "      " "title" item.title
        ++ tag "      " "link" (site ++ item.path)
        ++ tag "      " "guid" (site ++ item.path)
        ++ tag "      " "pubDate" (pubDate item.published)
        ++ tag "      " "description" item.description
        ++ "    </item>\n"


tag : String -> String -> String -> String
tag indent name text =
    indent ++ "<" ++ name ++ ">" ++ escape text ++ "</" ++ name ++ ">\n"


escape : String -> String
escape text =
    text
        |> String.replace "&" "&amp;"
        |> String.replace "<" "&lt;"
        |> String.replace ">" "&gt;"
        |> String.replace "\"" "&quot;"


{-| `"2026-12-28"` as RSS writes a date, `"28 Dec 2026 12:00:00 GMT"`. The
weekday is optional, so it's left out. Noon, because a piece only has a day,
and midnight in GMT is still the day before in the US.
-}
pubDate : String -> String
pubDate date =
    case String.split "-" date of
        [ year, month, day ] ->
            String.join " " [ day, monthName month, year, "12:00:00 GMT" ]

        _ ->
            date


monthName : String -> String
monthName month =
    case month of
        "01" ->
            "Jan"

        "02" ->
            "Feb"

        "03" ->
            "Mar"

        "04" ->
            "Apr"

        "05" ->
            "May"

        "06" ->
            "Jun"

        "07" ->
            "Jul"

        "08" ->
            "Aug"

        "09" ->
            "Sep"

        "10" ->
            "Oct"

        "11" ->
            "Nov"

        _ ->
            "Dec"
