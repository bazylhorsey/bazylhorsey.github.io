module EssayPage exposing (main, page)

{-| The Distracted Forward Deployed Officer, as a page of its own. Its script carries only
this piece and the shell, not the rest of the site.
-}

import Essay
import Jorn
import Json.Encode exposing (Value)
import Shell


page : Shell.Page () Never
page =
    Shell.static [ Essay.view ]


main : Jorn.Program Value (Shell.Model ()) (Shell.Msg Never)
main =
    Shell.program page
