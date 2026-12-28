module StormLakePage exposing (main, page)

{-| Let Storm Lake decide $35,000, as a page of its own. Its script carries
only this piece and the shell, not the rest of the site.
-}

import Jorn
import Json.Encode exposing (Value)
import Shell
import StormLake


page : Shell.Page () Never
page =
    Shell.static [ StormLake.view ]


main : Jorn.Program Value (Shell.Model ()) (Shell.Msg Never)
main =
    Shell.program page
