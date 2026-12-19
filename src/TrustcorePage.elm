port module TrustcorePage exposing (main)

{-| Trustcore's landing page as a program, compiled to `/trustcore/app.js`.
It carries only this page, not the portfolio, and none of its frame: the
page is the company's, so it has no theme button, top bar or footer of
mine. `Trustcore` has the page itself.
-}

import Jorn
import Jorn.Effect as Effect
import Json.Encode exposing (Value)
import Trustcore


port toJorn : Value -> Cmd msg


port fromJorn : (Value -> msg) -> Sub msg


main : Jorn.Program () Trustcore.Model Trustcore.Msg
main =
    Jorn.application
        { init = \() -> ( Trustcore.init, Effect.none )
        , update = Trustcore.update
        , view = Trustcore.view
        , subscriptions = \_ -> Sub.none
        , ports = { toJorn = toJorn, fromJorn = fromJorn }
        }
