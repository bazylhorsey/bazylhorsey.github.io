module BridgeFundPage exposing (main, page)

{-| A one-year bridge fund for Storm Lake nonprofits, as a page of its own.
Its script carries only this piece and the shell, not the rest of the site.
-}

import Jorn
import Json.Encode exposing (Value)
import Shell
import BridgeFund


page : Shell.Page () Never
page =
    Shell.static [ BridgeFund.view ]


main : Jorn.Program Value (Shell.Model ()) (Shell.Msg Never)
main =
    Shell.program page
