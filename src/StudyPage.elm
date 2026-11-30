module StudyPage exposing (main, page)

{-| The Escapes Multiply case study, as a page of its own. Its script carries only
this piece and the shell, not the rest of the site.
-}

import CaseStudy
import Jorn
import Jorn.Effect as Effect
import Json.Encode exposing (Value)
import Shell


page : Shell.Page CaseStudy.Model CaseStudy.Msg
page =
    { home = False
    , init = CaseStudy.init
    , update = \msg model -> ( CaseStudy.update msg model, Effect.none )
    , view = \model -> [ CaseStudy.view model ]
    }


main : Jorn.Program Value (Shell.Model CaseStudy.Model) (Shell.Msg CaseStudy.Msg)
main =
    Shell.program page
