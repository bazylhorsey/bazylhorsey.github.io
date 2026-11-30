port module ZonePage exposing (main, page)

{-| A Phantom Zone for AI, as a page of its own. Its script carries only
this piece and the shell, not the rest of the site.
-}

import Jorn
import Jorn.Effect as Effect
import Json.Encode exposing (Value)
import PhantomZone
import Shell


port toJorn : Value -> Cmd msg


port fromJorn : (Value -> msg) -> Sub msg


page : Shell.Page PhantomZone.Model PhantomZone.Msg
page =
    { home = False
    , init = PhantomZone.init
    , update = \msg model -> ( PhantomZone.update msg model, Effect.none )
    , view = \model -> [ PhantomZone.view model ]
    }


main : Jorn.Program Value (Shell.Model PhantomZone.Model) (Shell.Msg PhantomZone.Msg)
main =
    Shell.program page { toJorn = toJorn, fromJorn = fromJorn }
