module WheelPage exposing (main, page)

{-| The Passion of the Wheel, as a page of its own. Its script carries only
this piece and the shell, not the rest of the site.
-}

import Jorn
import Json.Encode exposing (Value)
import Shell
import Wheel


page : Shell.Page () Never
page =
    Shell.static [ Wheel.view ]


main : Jorn.Program Value (Shell.Model ()) (Shell.Msg Never)
main =
    Shell.program page
