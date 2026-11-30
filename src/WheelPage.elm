port module WheelPage exposing (main, page)

{-| The Passion of the Wheel, as a page of its own. Its script carries only
this piece and the shell, not the rest of the site.
-}

import Jorn
import Jorn.Effect as Effect
import Json.Encode exposing (Value)
import Shell
import Wheel


port toJorn : Value -> Cmd msg


port fromJorn : (Value -> msg) -> Sub msg


page : Shell.Page () Never
page =
    { home = False
    , init = ()
    , update = \_ model -> ( model, Effect.none )
    , view = \_ -> [ Wheel.view ]
    }


main : Jorn.Program Value (Shell.Model ()) (Shell.Msg Never)
main =
    Shell.program page { toJorn = toJorn, fromJorn = fromJorn }
