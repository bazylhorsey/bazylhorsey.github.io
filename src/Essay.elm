module Essay exposing (date, dateLabel, pdf, slug, title, view)

{-| "The Distracted Forward Deployed Officer", as its own page.

The words are mine and match the PDF. Only the layout lives here: the essay
is data, the view turns it into an article.

-}

import Jorn.Attribute as Attr
import Jorn.Element as Element exposing (Element)
import Jorn.Element.Html as Html


title : String
title =
    "The Distracted Forward Deployed Officer"


slug : String
slug =
    "/writing/distracted-forward-deployed-officer/"


pdf : String
pdf =
    "/writing/the-distracted-forward-deployed-officer.pdf"


date : String
date =
    "2026-10-15"


{-| The thesis up front, under the title, so a skimmer knows what "distracted" means here.
-}
dek : String
dek =
    "My attention always drifted to the customer who wasn't in the room. That turned out to be the job: standardize the plumbing, make yes cheap, productize on the third build, and hand customers the SDKs."


dateLabel : String
dateLabel =
    "2026.10"


type Block
    = P String
    | Quote String
    | Steps (List ( String, String ))
    | Bullets (List ( String, String ))


sections : List ( String, List Block )
sections =
    [ ( "I had more hair"
      , [ P "When I met Arvist, I had more hair. I don't really remember much of the years that followed; I was distracted."
        , P "I joined as Arvist's first technical hire, a founding engineer, and became its CTO. I was a hired gun, full of youth and a little dangerous, yearning for something to point and shoot at. I'd already been through a couple of startups, and this was the one I wasn't going to let die."
        , P "If you haven't heard of Arvist: it turns the cameras a warehouse already has into computer vision that watches the floor for inspections and safety, the moments nobody can watch all day. It installs in a day and works with the systems a site already runs."
        , P "I've never been known as the type A guy, so I won't pretend to be one now. I'm type \"find a way.\" I wrestled in middle school, high school, and part of college, and most of what I know about running engineering came from the mat: stay low, keep moving, fight for position. But Arvist's CEO noticed two things about me. I had my head in the clouds, and I would find a path around any obstacle, pushing back only if a request wasn't profitable for the one customer asking *and* had no chance of ever serving anyone else."
        , P "That second habit turned out to be the job. It had a name somewhere; I just hadn't read it yet."
        ]
      )
    , ( "Every warehouse is different"
      , [ P "I came in talking a lot about multiples: build it once, sell it many times. That's the whole promise of SaaS."
        , P "Our CEO answered in four words: \"Every warehouse is different.\""
        , P "And I listened. Then I had an existential crisis, because how do you make a SaaS when every customer is different?"
        , P "There was no time to find the perfect answer because we had customers to deploy. So we deployed, and let the answer find us."
        ]
      )
    , ( "A hundred pounds of sand"
      , [ P "One government-adjacent project needed us to detect sensitive powders on a facility floor. Explosive ones, the kind you don't spill for practice. I had no business being anywhere near them, by the way."
        , P "So what did I do? I bought 100 pounds of colored sand, poured it across the floor, and swept it around all day while my team watched the cameras and recorded the RTSP streams in VLC."
        , P "You could read the question on their faces: what the hell is he doing? To their credit, they were along for the ride. I didn't fully know what I was doing either; I was distracted."
        , P "By the end of the day, we had training data. That's forward deployment in miniature: you take the customer's problem and a bag of sand and do whatever gets you to a working model."
        , P "If you were looking for the guy with the Gantt chart, I was the guy with the sand."
        , P "Another time, we needed a safety incident on camera, a real-looking one. So I played the distracted, unsafe worker, with headphones on and my arms full of stacked boxes I couldn't see over. I walked straight into another pile of boxes and went down, on purpose. I landed on a box corner and bruised a rib."
        , P "That was kind of the point, since it had to look real. I knew I could take the punch and that everything would be okay, and I knew Arvist would have good evaluation data by the end of it. For once, I was only pretending to be distracted."
        , P "It wasn't the only room I had no business being in. I ended up defining KPIs for DoD-funded work alongside professors who knew far more than I did, and a very thorough government PM once caught me holding a screwdriver that wasn't on our funding sheet. I'd borrowed it from the next desk. After all, I was distracted."
        ]
      )
    , ( "The part that isn't different"
      , [ P "Multiples did show up, just not where I expected, in protocols instead of features."
        , P "Yes, every warehouse is different. But nearly every camera speaks RTSP, which was huge for us, and nearly every system worth talking to speaks HTTP or MQTT. So I drew a hard line: we build on open, agnostic protocols, and we can't afford to spend our weeks on proprietary APIs."
        , P "I hit some nerves with that. It was still right. When you can't standardize the customer, you standardize the plumbing, because custom work gets cheap when the boring layer never moves."
        ]
      )
    , ( "A reason to never say no"
      , [ P "Time moved. I was distracted. Customers came, and it was this big, beautiful blur of getting shit done."
        , P "Somewhere in that blur, I gave our dev team a speech I still believe:"
        , Quote "A smart dev team knows when to push back. A genius dev team gives the business a reason to never say no to the customer."
        , P "Let's serve the customer by being smart, I told them, not by having no backbone. Saying yes to everything is how teams burn out, and building systems where yes is cheap is how teams win. Pushback is a privilege you earn by shipping."
        , P "Then something happened that I'll keep forever. A customer said, \"Wow, these guys can do everything.\" They were talking about my dev team."
        ]
      )
    , ( "What I was actually listening to"
      , [ P "All those years I looked like I wasn't paying attention, this is what I heard."
        , P "Our CEO told me every warehouse is different, and where someone else might have heard a warning, I heard a product spec."
        , P "Customers told me their compliance requirements were unavoidable. A sensitive site doesn't bend its procurement for a startup, so we became the kind of company that gets through it."
        , P "Customers told me they needed KPIs, and a feed full of detections wasn't that. They wanted numbers they could carry into their own meetings and defend."
        , P "And customers told me, without ever saying it out loud, that uptime was ours. Over 90% of our incidents traced back to site power, network, or hardware, not our code, and it didn't matter. You can't ask a customer to share responsibility for their own building, and you can't write a runbook for one either, so we owned all of it, even the acts of God."
        , P "When a hurricane came through, I felt like Odysseus, with the gods throwing weather at us and me just trying to get everything back online and get home."
        , P "All of that came from listening, because there was no playbook to get it from."
        ]
      )
    , ( "Carrying it"
      , [ P "At first, the job was comfortable. I was the first committer, I drew the architecture, and I taught our first team the basics: git team workflows, how to work in one repo together, how to use Docker. I was nurturing a team, and the problems still fit in my head."
        , P "Then there was the other job, the one that was mostly failing forward. Reality punched me in the face, personally and often. Half the time I thought I was drowning. Turns out I was swimming. It looks exactly the same from inside the water."
        , P "Every customer was different, and the product lived in someone else's building, on someone else's power and network. That's about the hardest kind of company a small pre-seed startup can be, and it's also the moat, because something this hard to make is just as hard to copy, and we were making it, successfully. My developers didn't need that distraction, so I carried it."
        , P "They still did the work. What I kept off them was the weight, and some weeks the only thing holding it up was my belief in my own strength and tenacity."
        , P "You don't get to be the leader and also be tired of it. Some mornings I had to go find something in myself to keep it breathing, because nobody else was coming to do that part. And I loved it. I was passionate the whole way through, even on the drowning days."
        , P "I was used to selling SaaS plays, and enterprise sales and expectations were a brave new world for me. I didn't really know what I was doing, and I'm saying that on purpose. The people who say they did either weren't in the room or are lying."
        , P "Then came compliance. Customers required it, the company needed it, and they were right: you don't get through a high-sensitivity customer's procurement on charm. So I took it on, and became the security lead of a company that had never had one."
        , P "What I didn't have was the bravery to really tell anyone how much stronger I'd need to become to carry it. It was compliance, and also nurturing a team, and also writing code and reviewing it, and also strategy and product. Any one of those is a job, and I was doing all of them and trying not to let anyone see the seams."
        , P "It was an era where I couldn't afford to be distracted, and in hindsight it was when I was actually most distant. That's the difference I didn't understand at the time. Distracted, my mind went to the floor, the customer, the team. Distant, it went nowhere. It just held on."
        , P "I'll own the misses from that era, and I won't apologize for the swings. This is where I was."
        ]
      )
    , ( "Where the limit was"
      , [ P "The times we got really in over our heads, it was because we'd hit a real limit, and the answer was structure. We turned what our customers asked for on ourselves, and put KPIs into live feedback loops, in real time, in a team small enough that everyone could see them."
        ]
      )
    , ( "What it turned into"
      , [ P "The big players who coined \"forward deployed engineer\" mostly mean an engineer embedded with a customer, writing code on site. That's part of it. We weren't one of those players, and what we built at Arvist got there by a different road."
        , P "Palantir had already written this playbook and we didn't have a copy, so we wrote it again, from scratch, on warehouse floors across the country. I was on planes within weeks of starting."
        , P "When every AI startup started hiring \"forward deployed engineers,\" I read the job descriptions and recognized our Tuesdays."
        , P "All along, we were making the same playbook, and we were too busy to read theirs, let alone copy it. The same pressure got us to the same answer, and to me that means the answer is right."
        , P "For us, forward deployment became a unit of development. It was led by customer need and had people in the loop, and it had an amazing product manager who could tell when a feature we'd built three times needed to graduate into a stable, traditional product."
        , P "Today, Arvist has landed a Fortune 500 customer and runs a partner program that reaches across the world. Those partners can forward deploy without us in the loop, because the toolbelt lets them:"
        , Bullets
            [ ( "Frontend SDKs", ", so we can build into the dashboard screens customers already have on their floors." )
            , ( "Backend SDKs", ", so anyone can build on our streaming pipelines without re-solving primitives like motion detection or OCR." )
            ]
        , P "I don't need to be in the room for it to keep working anymore, which was the whole point of the toolbelt."
        , P "And the team still goes onto the floor and gets to know the operators, as well as the executives. They learn the pains, and deliver."
        , P "We got dirty, I have scars, and it was worth it."
        ]
      )
    , ( "The playbook, as I'd hand it over"
      , [ P "If I could give the next first technical hire one page, it would be this."
        , Steps
            [ ( "Hear what's under the ask.", "Every warehouse is different. Compliance, KPIs and uptime aren't." )
            , ( "Push back on one condition only.", "When it isn't profitable for this customer and has no chance of serving the next one." )
            , ( "Standardize the plumbing, not the customer.", "RTSP, HTTP, MQTT. Open protocols over proprietary APIs, every time." )
            , ( "Make yes cheap.", "A smart team knows when to push back. A genius team builds systems that give the business a reason to never say no." )
            , ( "Productize on the third build.", "When you've built it three times, hand it to someone who can make it stable." )
            , ( "Own the uptime, even when it isn't yours.", "The customer can't share responsibility for their own building." )
            , ( "Turn the KPIs on yourself.", "Live feedback loops, visible to the whole team." )
            , ( "Get on the floor.", "Meet the operators and the executives, learn the pains, and deliver." )
            , ( "Hand over the tools.", "SDKs, so your own forward deployed engineers and your partners spend less time rebuilding the basics and more time making the customer happy." )
            ]
        ]
      )
    , ( "Where my mind drifted"
      , [ P "I'm not going to go on and on about the hundreds of things I owned at Arvist. That isn't the point, and it isn't the gift."
        , P "The point is how I thought. I looked distracted, and some days I was, but when my mind wandered, it wandered to the floor, every single time. To the operator fighting a screen that didn't help them, to the camera angle that would never see the pallet, to the customer who would say yes if we could just find a way to never say no."
        , Quote "Distracted is what listening looks like when the person you're listening to isn't in the room."
        , P "So the definition I'd offer, from a company that isn't one of the big players yet, is this. A forward deployed engineer isn't defined by where they sit. They're defined by where their attention goes when nobody is directing it."
        , P "Mine went to the customer. It always did. I think the team I'm leaving behind does the same, and that's the thing I'm proudest of."
        , P "You raise something so it can stand without you, and nobody warns you how it feels when it works. It's a strange kind of proud."
        , P "Our CEO told me every warehouse is different. He was right. So am I, now."
        , P "To the team: thanks for following the guy with the bag of sand."
        , P "This is the story of the distracted forward deployed officer. I was distracted. Turns out I was also listening."
        ]
      )
    ]


view : Element msg
view =
    Html.article
        [ Attr.class "essay wrap" ]
        [ Html.header [ Attr.class "essay-head" ]
            [ Html.p [ Attr.class "eyebrow" ]
                [ Element.text ("essay / " ++ dateLabel) ]
            , Html.h1 [ Attr.class "essay-title" ] [ Element.text title ]
            , Html.p [ Attr.class "essay-dek" ] [ Element.text dek ]
            , Html.p [ Attr.class "essay-byline" ]
                [ Html.b [] [ Element.text "Bazyl Horsey" ]
                , Html.span [] [ Element.text "Chicago, IL" ]
                ]
            , Html.a [ Attr.class "link", Attr.href pdf ] [ Element.text "read it as a PDF" ]
            ]
        , Html.div [ Attr.class "essay-body" ] (List.concatMap viewSection sections)
        , Html.footer [ Attr.class "essay-end" ]
            [ Html.a [ Attr.class "btn", Attr.href "/" ] [ Element.text "Back to the portfolio" ]
            , Html.a [ Attr.class "btn", Attr.href "/writing/" ] [ Element.text "More writing" ]
            , Html.a [ Attr.class "btn", Attr.href "mailto:bhorsey16@gmail.com" ]
                [ Element.text "bhorsey16@gmail.com" ]
            ]
        ]


viewSection : ( String, List Block ) -> List (Element msg)
viewSection ( heading, blocks ) =
    Html.h2 [] [ Element.text heading ] :: List.map viewBlock blocks


viewBlock : Block -> Element msg
viewBlock block =
    case block of
        P text ->
            Html.p [] (inline text)

        Quote text ->
            Html.blockquote [ Attr.class "essay-quote" ]
                [ Html.p [] [ Element.text text ] ]

        Steps items ->
            Html.ol [ Attr.class "essay-steps" ] (List.map leadItem items)

        Bullets items ->
            Html.ul [ Attr.class "essay-bullets" ] (List.map leadItem items)


{-| Words wrapped in asterisks are italic, as they are in the PDF. Splitting
on "*" puts every odd piece inside the asterisks.
-}
inline : String -> List (Element msg)
inline text =
    String.split "*" text
        |> List.indexedMap Tuple.pair
        |> List.filter (\( _, piece ) -> piece /= "")
        |> List.map
            (\( i, piece ) ->
                if modBy 2 i == 1 then
                    Html.em [] [ Element.text piece ]

                else
                    Element.text piece
            )


leadItem : ( String, String ) -> Element msg
leadItem ( lead, rest ) =
    -- One span, so the numbered list's grid sees a single content cell.
    Html.li []
        [ Html.span []
            [ Html.strong [] [ Element.text lead ]
            , Element.text
                (if String.startsWith "," rest then
                    rest

                 else
                    " " ++ rest
                )
            ]
        ]
