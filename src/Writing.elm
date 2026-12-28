module Writing exposing (Post, deepDives, elsewhere, essays, list)

{-| Everything written down, as data, and the list it's shown in.

The home page, the writing index at `/writing/` and the not-found page all
show these, so they live here and not in `Main`. A page that imports this
only carries the titles and links it uses, not the pieces themselves.

The order is on purpose. The deep dives come first because they are the
closest thing to work samples: public, technical, and no customer's data in
them. Essays next, then what was published on other sites.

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


{-| The technical pieces, each with something to push on.
-}
deepDives : List Post
deepDives =
    [ { date = CaseStudy.dateLabel
      , outlet = "analysis"
      , title = CaseStudy.title
      , gist =
            "How to analyze the ROI of computer vision next to human inspectors. "
                ++ "Escapes multiply, people get worse as defects get rarer, and the "
                ++ "model is yours to push on."
      , href = CaseStudy.slug
      }
    , { date = PhantomZone.dateLabel
      , outlet = "deep dive"
      , title = PhantomZone.title
      , gist =
            "How to boot an air-gapped GPU node so nothing touches memory until "
                ++ "the machine proves what it is. No match, no key."
      , href = PhantomZone.slug
      }
    ]


essays : List Post
essays =
    [ { date = Essay.dateLabel
      , outlet = "essay"
      , title = Essay.title
      , gist =
            "Distracted is what listening looks like when the person you're "
                ++ "listening to isn't in the room."
      , href = Essay.slug
      }
    , { date = Wheel.dateLabel
      , outlet = "essay"
      , title = Wheel.title
      , gist =
            "Nearly every wheel we built took a burden off somebody. This "
                ++ "one takes something we wanted to carry."
      , href = Wheel.slug
      }
    , { date = BridgeFund.dateLabel
      , outlet = "proposal"
      , title = BridgeFund.title
      , gist =
            "My hometown suspended its nonprofit grants. A $35,000 fund would cover "
                ++ "the one year, and five local people would choose the groups."
      , href = BridgeFund.slug
      }
    , { date = StormLake.dateLabel
      , outlet = "proposal"
      , title = StormLake.title
      , gist =
            "My hometown suspended its nonprofit grants. A two-year pilot would let "
                ++ "residents decide what to do with the money."
      , href = StormLake.slug
      }
    ]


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
                , Html.span [ Attr.class "post-gist" ] [ Element.text post.gist ]
                ]
            , Html.span [ Attr.class "post-go" ] [ Element.text "→" ]
            ]
        ]
