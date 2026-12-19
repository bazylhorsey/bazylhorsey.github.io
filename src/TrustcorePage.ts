// Hands the Trustcore page to its program, TrustcorePage, which
// /trustcore/app.js holds. Everything the page does is Elm: this is the one
// call Jorn needs to start it, and the page's only script of its own.
// `jorn build` takes the types out and writes it to /trustcore/start.js.

import { start } from "/jorn.js";
import type { Program } from "/jorn.js";

declare const Elm: { TrustcorePage: Program };

const container = document.getElementById("app");
if (container) start(Elm.TrustcorePage, container);
