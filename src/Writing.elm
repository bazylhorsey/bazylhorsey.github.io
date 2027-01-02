module Writing exposing (Post, Talk, card, deepDives, elsewhere, essays, featured, list, paper, podcasts, summary)

{-| Everything written down or said on a podcast, as data, and the two ways
it's shown: a row in a list, and a card.

The home page, the writing index at `/writing/` and the not-found page all
show these, so they live here and not in `Main`. A page that imports this
only carries the titles and links it uses, not the pieces themselves.

The order is on purpose. The home page shows `featured`, which leads with
the forward deployed essay. The index puts the deep dives first because they
are the closest thing to work samples: public, technical, and no customer's
data in them. Essays next, then the podcasts and the paper, then what was
published on other sites.

-}

import BridgeFund
import CaseStudy
import Essay
import Jorn.Attribute as Attr
import Jorn.Element as Element exposing (Element)
import Jorn.Element.Html as Html
import PhantomZone
import StormLake
import Wheel


type alias Post =
    { date : String
    , outlet : String
    , title : String
    , gist : String
    , href : String
    }


{-| A podcast episode or a paper. The first link is the thing itself.
-}
type alias Talk =
    { date : String
    , outlet : String
    , credit : String
    , heading : String
    , body : String
    , links : List ( String, String )
    }


{-| The pieces on the home page, in the order to read them.
-}
featured : List Post
featured =
    [ fde, study, zone, wheel, stormLakeMatch ]


{-| The technical pieces, each with something to push on.
-}
deepDives : List Post
deepDives =
    [ study, zone ]


essays : List Post
essays =
    [ fde, wheel, stormLakeMatch, stormLakePilot ]


study : Post
study =
    { date = CaseStudy.dateLabel
    , outlet = "analysis"
    , title = CaseStudy.title
    , gist =
        "How to analyze the ROI of computer vision next to human inspectors. "
            ++ "Escapes multiply, people get worse as defects get rarer, and the "
            ++ "model is yours to push on."
    , href = CaseStudy.slug
    }


zone : Post
zone =
    { date = PhantomZone.dateLabel
    , outlet = "deep dive"
    , title = PhantomZone.title
    , gist =
        "How to boot an air-gapped GPU node so nothing touches memory until "
            ++ "the machine proves what it is. No match, no key."
    , href = PhantomZone.slug
    }


fde : Post
fde =
    { date = Essay.dateLabel
    , outlet = "essay"
    , title = Essay.title
    , gist =
        "Distracted is what listening looks like when the person you're "
            ++ "listening to isn't in the room."
    , href = Essay.slug
    }


wheel : Post
wheel =
    { date = Wheel.dateLabel
    , outlet = "essay"
    , title = Wheel.title
    , gist =
        "Nearly every wheel we built took a burden off somebody. This "
            ++ "one takes something we wanted to carry."
    , href = Wheel.slug
    }


stormLakeMatch : Post
stormLakeMatch =
    { date = BridgeFund.dateLabel
    , outlet = "proposal"
    , title = BridgeFund.title
    , gist =
        "My hometown suspended its nonprofit grants. A one-time $10,000 match "
            ++ "from the city would start a drive for $25,000 from donors."
    , href = BridgeFund.slug
    }


stormLakePilot : Post
stormLakePilot =
    { date = StormLake.dateLabel
    , outlet = "proposal"
    , title = StormLake.title
    , gist =
        "My hometown suspended its nonprofit grants. A two-year pilot would let "
            ++ "residents decide what to do with the money."
    , href = StormLake.slug
    }


{-| The shows I've been a guest on.
-}
podcasts : List Talk
podcasts =
    [ { date = "podcast"
      , outlet = "signature spotlight"
      , credit = "with mike whitmire"
      , heading = "From AI demo to production"
      , body =
            "Sonatafy's spotlight series, hosted by their CRO. Why AI pilots "
                ++ "stall before production, and the three groups that have to "
                ++ "say yes: executives who need KPIs that mean something, the "
                ++ "operators who use it every day, and the IT team behind a "
                ++ "thousand-question security review. Plus keeping edge "
                ++ "inference online when a forklift cuts the cable."
      , links = [ ( "watch on youtube", "https://youtu.be/VzDqFiSkzuU" ) ]
      }
    , { date = "podcast"
      , outlet = "bettertech"
      , credit = "with colin mccarthy"
      , heading = "Are junior developers obsolete?"
      , body =
            "Where AI actually pays back, from admin work to writing code, and "
                ++ "the LLM unit economics most budgets miss. Open-weight and "
                ++ "on-prem models, why a demo only becomes a product once the "
                ++ "operators buy in, and what AI does to hiring junior developers "
                ++ "over the next few years. Plus the bus test I run before "
                ++ "handing AI more ownership."
      , links = [ ( "watch on youtube", "https://youtu.be/EaAD5_CzLFk" ) ]
      }
    , { date = "podcast"
      , outlet = "software leaders uncensored"
      , credit = "with steve taplin"
      , heading = "Doesn't sugarcoat it"
      , body =
            "Academic burnout through to running engineering at Arvist. Why "
                ++ "scrappy beats flashy when you are building a team, and what "
                ++ "most CTOs get wrong about leadership. The episode title is the "
                ++ "whole review."
      , links = [ ( "watch on youtube", "https://youtu.be/mk7CKtatU8U" ) ]
      }
    , { date = "podcast"
      , outlet = "deep learning leaders"
      , credit = "with eric landau"
      , heading = "Building Arvist, and what AI actually needs in a warehouse"
      , body =
            "Encord's show, hosted by their co-founder. Going deep on AI in "
                ++ "logistics: what it takes to get a model out of a notebook and "
                ++ "onto a dock, why the old boring methods still win more often "
                ++ "than the shiny new thing, and where quality assurance in "
                ++ "warehousing is heading."
      , links = [ ( "listen on spotify", "https://open.spotify.com/episode/6QmMWWnai1BvhuPMoR4RlV" ) ]
      }
    ]


{-| The notebook that produced it is linked too, because the notebook being
public is the point.
-}
paper : Talk
paper =
    { date = "2024"
    , outlet = "peer reviewed"
    , credit = "second author"
    , heading = "Implementing concepts from green logistics in the turkey production supply chain"
    , body =
        "Frontiers in Sustainability 5:1416964. Modeled roughly 50% lower "
            ++ "emissions by rerouting livestock between brooders and "
            ++ "finishers with a Gurobi optimization over distance, "
            ++ "exclusivity, and capacity. The notebook is public, which is "
            ++ "the point of publishing."
    , links =
        [ ( "read it in frontiers", "https://doi.org/10.3389/frsus.2024.1416964" )
        , ( "the notebook, gurobi MIP", "https://github.com/bazylhorsey/livestock-logistic-optimizer" )
        ]
    }


{-| Under my byline on other people's sites, newest first.
-}
elsewhere : List Post
elsewhere =
    [ { date = "2026.08"
      , outlet = "arvist blog"
      , title = "Why vertical monopoly doesn't work for warehouse software anymore"
      , gist =
            "Building software got cheap, so small niches pay now. The moat moves "
                ++ "from owning the platform to adapting fastest to each operation."
      , href = "https://arvist.ai/vertical-monopoly/"
      }
    , { date = "2026.08"
      , outlet = "arvist blog"
      , title = "Why your integration quote is wrong"
      , gist =
            "Quotes price the connection. The time and money go into mapping data "
                ++ "that doesn't line up and the scope nobody wrote down."
      , href = "https://arvist.ai/why-your-integration-quote-is-wrong/"
      }
    , { date = "2021.01"
      , outlet = "medium"
      , title = "Lessons learned in IoT product development"
      , gist =
            "Fresh out of school and building smart lockers at Koloni: hardware, "
                ++ "firmware and apps that all have to ship together."
      , href = "https://bazyl-25260.medium.com/lessons-learned-in-iot-product-development-405b569e5b4c"
      }
    , { date = "2020.11"
      , outlet = "medium"
      , title = "The future of sharing and micro-mobility"
      , gist = "Where shared lockers, scooters and bikes were headed, from inside the business."
      , href = "https://bazyl-25260.medium.com/the-future-of-sharing-and-micro-mobility-d63b26fa405"
      }
    ]


{-| A compact index: date and outlet, title and gist, and the whole row is
the link.
-}
list : List Post -> Element msg
list posts =
    Html.ul [ Attr.class "posts" ] (List.map row posts)


row : Post -> Element msg
row post =
    Html.li []
        [ Html.a [ Attr.class "post", Attr.href post.href ]
            [ Html.span [ Attr.class "post-meta" ]
                [ Html.b [] [ Element.text post.date ]
                , Html.span [] [ Element.text post.outlet ]
                ]
            , Html.span [ Attr.class "post-body" ]
                [ Html.b [ Attr.class "post-title" ] [ Element.text post.title ]
                , if String.isEmpty post.gist then
                    Element.none

                  else
                    Html.span [ Attr.class "post-gist" ] [ Element.text post.gist ]
                ]
            , Html.span [ Attr.class "post-go" ] [ Element.text "→" ]
            ]
        ]


{-| A talk as a row: where it ran and its title, linked to the thing itself.
-}
summary : Talk -> Post
summary talk =
    { date = talk.date
    , outlet = talk.outlet
    , title = talk.heading
    , gist = ""
    , href = List.head talk.links |> Maybe.map Tuple.second |> Maybe.withDefault "/writing/"
    }


{-| A talk in full, with what it covers and every link.
-}
card : Talk -> Element msg
card talk =
    Html.article [ Attr.class "write" ]
        [ Html.p [ Attr.class "write-meta" ]
            [ Element.text (talk.outlet ++ " / " ++ talk.credit) ]
        , Html.h3 [] [ Element.text talk.heading ]
        , Html.p [] [ Element.text talk.body ]
        , Html.div [ Attr.class "write-links" ] (List.map link talk.links)
        ]


link : ( String, String ) -> Element msg
link ( label, href ) =
    Html.a [ Attr.class "link", Attr.href href ] [ Element.text label ]
