port module StudyPage exposing (main)

{-| The Escapes Multiply case study, as a page of its own. Its script carries only
this piece and the shell, not the rest of the site.
-}

import CaseStudy
import Jorn
import Jorn.Effect as Effect
import Json.Encode exposing (Value)
import Shell


port toJorn : Value -> Cmd msg


port fromJorn : (Value -> msg) -> Sub msg


main : Jorn.Program Value (Shell.Model CaseStudy.Model) (Shell.Msg CaseStudy.Msg)
main =
    Shell.program
        { home = False
        , init = CaseStudy.init
        , update = \msg model -> ( CaseStudy.update msg model, Effect.none )
        , view = \model -> [ CaseStudy.view model ]
        , ports = { toJorn = toJorn, fromJorn = fromJorn }
        }
