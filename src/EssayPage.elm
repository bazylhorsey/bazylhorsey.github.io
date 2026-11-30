port module EssayPage exposing (main, page)

{-| The Distracted Forward Deployed Officer, as a page of its own. Its script carries only
this piece and the shell, not the rest of the site.
-}

import Essay
import Jorn
import Jorn.Effect as Effect
import Json.Encode exposing (Value)
import Shell


port toJorn : Value -> Cmd msg


port fromJorn : (Value -> msg) -> Sub msg


page : Shell.Page () Never
page =
    { home = False
    , init = ()
    , update = \_ model -> ( model, Effect.none )
    , view = \_ -> [ Essay.view ]
    }


main : Jorn.Program Value (Shell.Model ()) (Shell.Msg Never)
main =
    Shell.program page { toJorn = toJorn, fromJorn = fromJorn }
