module Wheel exposing (date, dateLabel, slug, title, view)

{-| "The Passion of the Wheel", as its own page.

The words are mine. Only the layout lives here: the essay is data, the view
turns it into an article. The one figure is the map of work from section 3,
a two by two with the cell that hurts marked.

-}

import Jorn.Attribute as Attr
import Jorn.Element as Element exposing (Element)
import Jorn.Element.Html as Html


title : String
title =
    "The Passion of the Wheel"


slug : String
slug =
    "/writing/passion-of-the-wheel/"


date : String
date =
    "2026-11-30"


dateLabel : String
dateLabel =
    "2026.11"


dek : String
dek =
    "On mathematicians, musicians, and the machine that took the part we wanted to keep."


type Block
    = P String
    | WorkMap


{-| What comes before the first heading.
-}
opening : List Block
opening =
    [ P "On November 20, a mathematician at Anthropic named Levent Alpöge [posted a proof of the Riemann hypothesis](https://www.sciencenews.org/article/riemann-hypothesis-solved-math-ai). He built it with Claude over six weeks. It runs about 250,000 pages, and by the next day the groups behind Lean and its math library, the tools it was checked with, said they were fully confident it was correct."
    , P "The problem was posed in 1859 and was the most famous open question in math. No human fully understands the answer yet."
    , P "It wasn't the first to fall this year. In May, an OpenAI model [disproved an 80-year-old Erdős conjecture](https://www.livescience.com/technology/artificial-intelligence/openais-internal-ai-model-just-solved-an-80-year-old-math-problem-and-mathematicians-verified-it). Alpöge and Claude [found a counterexample to the Jacobian conjecture](https://fortune.com/2026/07/21/ai-solves-jacobian-conjecture-levant-alpoge-claude-fable-5/) in July, and that one had been open since 1939. By September OpenAI was saying about 10,000 of its agents had [solved Navier-Stokes](https://www.npr.org/2026/09/22/nx-s1-5968588/openai-navier-stokes-problem-mathematicians-learn-little), a Millennium Prize problem, in 88 hours. That one is still being argued over: critics say it [solved a less interesting version of the problem](https://scientificamerican.com/article/did-openai-solve-the-wrong-navier-stokes-problem), and Alpöge's own collaborator [says OpenAI learned of their approach first](https://scientificamerican.com/article/openai-claims-blockbuster-math-breakthrough-amid-swirl-of-controversy), which OpenAI denies. Then on one night in October OpenAI [posted 722 machine-written papers](https://en.wikipedia.org/wiki/OpenAI_bulk_release_of_mathematical_papers) claiming results on hundreds of open problems at once."
    , P "Mathematicians are heartbroken right now. Hugo Duminil-Copin, a Fields medalist, [said he cried that night](https://en.wikipedia.org/wiki/OpenAI_bulk_release_of_mathematical_papers). \"They have annihilated my field of research,\" he said, as Le Monde reported it. The day before, Quanta had [asked if this is the end of math as we know it](https://www.quantamagazine.org/is-ai-the-end-of-math-as-we-know-it-20261005/), in a piece that described grief and anger and a talk at Berkeley that was scheduled for fifty minutes and ran past two hours, with students staying afterward to vent."
    , P "*Passion* comes from the Latin *passio*, which means suffering, and that's why the last days of Christ are called the Passion. A passion in the original sense is the thing you're willing to suffer for. Mathematicians always had that kind, and this year they got the other kind too."
    , P "Many say this is the price of innovation, and that we don't think about the carriage driver after the car or the tractor shows up. I think it's a little different this time, because driving a carriage wasn't a passion of the mind. For about five thousand years nearly every wheel we built took a burden off somebody. This one takes something we wanted to carry, and it's the first to come for every craft of the mind at once."
    , P "What I keep asking is what happens when every job people love is done better by a machine. There's a real argument that the world gets healthier along the way, and I'll get to it. My instinct isn't that it's all for the best, and I'm not trying to announce doom either. Losing a passion costs something, and right now nobody is counting it. A wheel doesn't roll by itself, and I think the companies pushing this one are racing each other too hard to look at what's in front of it."
    , P "I'm not a mathematician. I build software, AI software lately, which makes me one of the people pushing. I also write songs and front a band, so I was in one of the first rooms it rolled through."
    ]


sections : List ( String, List Block )
sections =
    [ ( "1. Nobody blinked"
      , [ P "When image gen and music gen came out, mathematicians didn't blink. They figured it would be okay."
        , P "Image models went mainstream in 2022, and illustrators said two things right away: you trained this on our work, and it's going to take our living. The answer from my side of the room was some version of \"adapt.\" Then it was music, copywriting, translation, customer support, and the bottom rungs of law and finance, and each time the people one step up the ladder assumed they were okay, because the work below them was pattern matching and theirs was thinking."
        , P "Mathematicians had the best version of that argument, since a language model guesses the next word and a proof has to be right, and for a while it held. At the start of this year, by [Quanta's account](https://quantamagazine.org/the-ai-revolution-in-math-has-arrived-20260413/), the mood in math had settled into something like wonder."
        , P "I've stood in both rooms, and the musicians were worried years before the engineers were. I can't dunk on the mathematicians for it, because most of us in tech ran the same calculation they did. Everybody thinks their own work is the special kind until a model ships that does it, and by now it seems like pretty much everything that isn't limited by the physical world is on the table."
        ]
      )
    , ( "2. The carriage driver"
      , [ P "Nobody mourns the carriage driver, or the rooms full of people who did arithmetic by hand and were called computers. Their grandchildren are richer and live longer, partly because those jobs ended, and if we had frozen the economy to protect them we'd have lost everything that came after. That's the price of innovation argument, and part of it holds here. Machines that do math this fast will probably mean better physics and better drugs, and I'm not going to pretend that's nothing."
        , P "But the driver was paid to get someone across town. I'm sure some drivers loved their horses, but the point of the job was the arrival and nobody thought the reins were sacred, so when the car got people there faster the purpose was served better. For a mathematician working on the Riemann hypothesis the proving is the point. It's what they'd do with a free afternoon, so taking the work away takes the purpose with it."
        , P "The driver also had somewhere to go. He could see the car, and somebody had to drive it. Every earlier wheel worked that way and pushed people up, off the farm and into the factory, then out of the factory and into the office, and lately away from routine work toward creative work. The deal was always that the machine takes the body's work and you get the mind's. Math is the top of that staircase, the place we told people to climb to, and there's no next floor to retrain for."
        , P "This time there's no transition plan, and nobody can point at the car. Jensen Huang, who runs Nvidia and sells the chips all of this runs on, has [told Axios](https://www.axios.com/2025/07/14/ai-jobs-nvidia-jensen-huang-dario-amodei) that \"many new jobs will be created.\" No one knows what they'll be, and I can't find them. Stanford researchers who track payroll data don't see jobs disappearing across the whole economy, but [as of this summer](https://digitaleconomy.stanford.edu/app/uploads/2026/08/Canaries_August2026.pdf) people aged 22 to 25 in the work most exposed to AI were 19% behind where they'd be if they had kept pace with people their age in less exposed work, mostly because companies are hiring fewer of them. They call that an early sign and not proof. That's the economic side, and it belongs here because losing a passion usually means losing the paycheck that let you live on it. It still isn't the whole loss."
        , P "Craft has been automated before. The Luddites get remembered as fools who hated machines, but they were skilled textile workers defending a craft they were proud of. Photography took the portrait trade from painters, and when the talkies came in, theaters stopped needing the musicians who played along to the films, which is my own trade's history. So this isn't the first time a machine has taken something people loved. It is the first time one has taken the top floor, and the first time one has come for every craft of the mind at once."
        , P "I've been calling this kind of work a \"passion of the mind,\" meaning work whose product is a thought and that the person would do for free if they could afford to. In Latin that's *passio mentis*, and *passio* cuts both ways."
        , P "Max Weber described part of this in a 1917 lecture called *Science as a Vocation*. A scientist, he said, signs up to be surpassed, and your best work is supposed to be out of date in a few decades. It's a noble deal, but the understanding was that you'd be surpassed by your students, as one link in a chain of people. Nobody signed up to be surpassed by something outside the chain."
        ]
      )
    , ( "3. A map of work"
      , [ P "It helps to sort work by why people do it and by what stands between it and the machine."
        , P "Some work is done out of need, because the job pays the bills. Pew asked blue-collar workers in the US how they see their work, and [54% called it \"just a job to get you by,\"](https://www.pewresearch.org/short-reads/2025/03/31/blue-collar-workers-are-less-satisfied-at-work-less-attached-to-their-jobs-than-other-us-workers/) against 27% of everyone else. Some is done for status, the kind of job that pays well and sounds good at a wedding. With finance and general white-collar work the pride is often the accolade or, if we're being honest, the pay (finance bro), not necessarily that the work is seen as particularly special. They put in the work to maintain the status. And some is done for love, which is where I'd put the passions of the mind: art, music, math, and science."
        , P "As for what stands in the way, sometimes it's atoms, because the work happens in the physical world and the physical world is slow. Sometimes it's what I'll call the signature, when the buyer wants to know a person made it. And sometimes it's nothing."
        , WorkMap
        , P "Put a person in each corner. The welder mostly works out of need and is shielded by atoms, so the work people are least attached to sits behind the sturdiest shield. That doesn't mean welders hate welding (in that same survey 43% of blue-collar workers said they're extremely or very satisfied with their jobs), but this is the group most likely to call it just a job and the least likely to lose it soon."
        , P "The analyst works for status with nothing in the way. The loss there is real, because the mortgage still has to be paid, but what's lost is a paycheck and a place in the pecking order, and nobody grieves the pivot table."
        , P "The songwriter and the mathematician both work for love, and that's where the map splits. The songwriter has the signature, at least for now. The mathematician has nothing, and that's the corner of the map that hurts."
        , P "The map is crude. Plenty of accountants love accounting and plenty of session players are in it for the rent. The rest of this follows the four of them anyway, because I want to know what their futures look like and what a better outcome would actually be."
        ]
      )
    , ( "4. The robots we were promised"
      , [ P "Not many are talking about how the robot future from shows like Fallout or Terminator is the part that's running late. That's what people thought it would be like, with metal men doing the heavy, dangerous work, the construction and the coal mining, while people did the thinking. We got it backwards: the machine proves theorems, and a plumber's job is safe for now."
        , P "Hans Moravec called this in the 1980s. The things people find hard, like chess and calculus, turn out to be easy for computers, and the things a toddler finds easy, like crossing a cluttered room and picking up a cup, turn out to be brutal. I spent years putting computer vision on warehouse floors, and the physical world fights you on everything, from the lighting to the camera angle that will never see the pallet."
        , P "The bigger limit is material, though. You can copy a model, but a robot has to be mined. The whole world shipped [about 19,100 humanoid robots](https://techrepublic.com/article/news-humanoid-robot-shipments-chinese-vendors) in the first half of this year, and blue-collar workers are about 27% of the US workforce alone. Elon Musk has talked about 10 billion robots by 2040, which is more robots than there are people, and an analyst at Adamas Intelligence [told S&P Global](https://www.spglobal.com/energy/en/news-research/latest-news/metals/021926-robot-rise-could-be-slowed-by-metals-shortage-analysts) that would take more than 100 times the world's current output of rare earth magnets. Mines that opened between 2020 and 2024 took an average of 17.9 years to get there."
        , P "This is the claim I'm least sure of, and it only covers the movie version. The analysts S&P talked to expect a delay and stop short of calling it impossible, and plenty of physical work is already being automated without anything shaped like a person. Every one of those machines is a custom build for one job in one place, though, and none of it can be copied and pasted. Unless we learn alchemy, I don't see robotics scaling to full automation any faster than mining does."
        , P "So the welder has the most time of the four. The work people would walk away from is the hardest to automate, and the work people would do for free went first. Turns out the mind was the cheap part."
        ]
      )
    , ( "5. Does anyone still buy the human?"
      , [ P "With music and art there's a human component that makes us *buy* human art. Maybe that goes away, so I looked at the numbers."
        , P "Deezer is the one big streaming service that publishes them. It says fully AI-generated tracks went from about 10% of its daily uploads in January 2025 to [more than half by June 2026](https://techcrunch.com/2026/07/21/music-streamer-deezer-says-more-than-50-of-daily-uploads-are-ai-generated/) on peak days, around 90,000 machine-made tracks a day. As of this spring, though, those tracks drew [1 to 3% of streams](https://www.techcrunch.com/2026/04/20/deezer-says-44-of-songs-uploaded-to-its-platform-daily-are-ai-generated/), and Deezer flagged up to 85% of those streams as fraud."
        , P "That looks like people choosing people, but it's partly Deezer choosing for them, because it [keeps the tracks it flags out of its recommendations and playlists](https://www.musicbusinessworldwide.com/deezer-to-let-users-block-ai-generated-music-from-search-results/). And listeners can't be choosing by ear. Ipsos [tested 9,000 listeners in eight countries](https://www.rte.ie/entertainment/2025/1112/1543605-listeners-cant-spot-ai-generated-music-survey-finds) on whether they could tell fully AI-made music from the human kind, and 97% couldn't. Whatever premium human music has comes from knowing a person made it, and that makes it fragile, because your ear can't defend it. It only holds while someone tells you, like when a platform tags the track or you were at the bar on a Thursday watching the singer sweat through the bridge."
        , P "The business has been heading this way for decades. Pop artists don't require paying a full band, a label can build the music around a vocalist, and now AI can even cut out the vocalist. In 2025, a project called Xania Monet, with a human writing the lyrics and Suno generating the music, [reportedly signed a $3 million record deal](https://the-decoder.com/ai-artist-xania-monet-signs-3-million-record-deal-with-hallwood-media/). Labels are looking for ROI, and if the machine's track costs nothing and the listener can't hear the difference, the only thing protecting the singer is that the listener cares."
        , P "I write songs, so I have a stake in this. My guess is that the functional middle goes to the machine, things like coffee-shop playlists and ad beds, which is already [where AI music is concentrated](https://www.advanced-television.com/2026/02/12/report-how-the-music-industry-is-battling-ai-music-flood/), and that the two ends stay human, meaning the stars people feel they know and the bands you can stand ten feet from. That's still a real loss, because a lot of working musicians paid rent with that middle. But the thing itself survives as long as audiences keep caring who made it, because what they're buying is a person. It's a thin shield, and it's still more than math has."
        ]
      )
    , ( "6. The solvable passion"
      , [ P "A song can't be correct and a proof can. Math and science take a great amount of passion, but the problems are solvable and the maker takes pride in the output, so I'll call it a \"solvable passion.\" You love the work the way an artist does and get graded the way an accountant does, and anyone, or anything, can check the answer."
        , P "When a machine makes a painting we get to argue about whether it's art. When a machine proves a theorem and the checker says yes, there isn't much left to debate about the humanness of it."
        , P "Mathematicians have a serious reply, which is that the point of math was always the understanding more than the answer. In September, twenty-five Fields medalists [signed a declaration](https://www.scientificamerican.com/article/25-winners-of-maths-nobel-prize-decry-the-ai-invasion-of-their-discipline/) warning of a \"severe misalignment\" between what the AI companies are after and what mathematics is for. The Riemann proof makes their case for them. It runs 250,000 pages and was verified by a machine, and the man who posted it [says he doesn't understand it yet](https://www.forbes.com/sites/anishasircar/2026/11/24/did-ai-just-help-solve-a-167-year-old-math-problem-heres-what-we-know-so-far/). The Association for Human Mathematics argues that no person can reasonably claim to be responsible for a document like that."
        , P "I think they're right, and I don't think it saves them. Careers were scored on theorems. Hiring, tenure, grants, and prizes all counted results, and Tasmin Chu of Caltech [told Quanta](https://www.quantamagazine.org/is-ai-the-end-of-math-as-we-know-it-20261005/) the new situation \"breaks our system,\" because the incentives weren't built for a world where solving is easy and understanding is still hard. Understanding may be the real treasure, but nobody built a pay scale for it."
        , P "You also can't unhear a spoiler. After Navier-Stokes, Terence Tao [told CNN](https://krdo.com/news/2026/09/09/openai-says-it-has-solved-one-of-maths-millennium-problems/) it was like going to a movie and \"jumping straight from the first ten minutes to the last ten minutes,\" where every plot line gets resolved and most of the value is lost. After the 722 papers, [one columnist's account](https://www.dailymaverick.co.za/article/2026-10-18-crossed-wires-ai-smashes-the-foundations-of-the-global-kingdom-of-mathematics/) had a mathematician who'd spent four years on a single conjecture comparing it to a company dynamiting an archaeological dig and hauling off the bones, and another saying the questions that had guided his 46-year career were suddenly answered. If the Riemann proof holds, and it looks like it does, nobody born this year gets to wonder whether it's true. It's like a summit that was reached by helicopter. You can still climb it, but people will ask why."
        , P "The hopeful comparison is chess. A computer beat the world champion in 1997 and the game is doing fine, but chess survived as a sport, where we watch people play because we care who wins. Nobody buys a ticket to watch a proof. Most math professors are paid to teach, and the theorems are what got them hired and promoted, so if theorems can come from somewhere else, research is the part that ends up still human and paid like a hobby."
        , P "The heartbreak, as I understand it, is that mathematicians can still do math but the world has stopped needing them to, so they keep the passion and lose the vocation."
        , P "You can already see it in the pipeline. In July, Akhil Mathew of the University of Chicago [told Fortune](https://fortune.com/2026/07/21/ai-solves-jacobian-conjecture-levant-alpoge-claude-fable-5/) this was \"a very rapid and very unsettling change,\" especially for junior mathematicians. Not all of the squeeze is AI, since NSF grants for math were already [running 72% behind their ten-year average](https://www.scientificamerican.com/article/can-u-s-math-research-survive-nsf-funding-cuts/) in the spring of 2025, but picture being 22 and deciding whether to give six years to this."
        , P "I could be wrong about where it lands. [Some very good mathematicians](https://quantamagazine.org/the-ai-revolution-in-math-has-arrived-20260413/) think the field comes out changed but alive, and they know more math than I ever will, so I hope they're right."
        ]
      )
    , ( "7. Who's pushing"
      , [ P "OpenAI and Anthropic are so competitive right now that I think they're blinded to what they're even throwing out there, and to what it does when it lands."
        , P "Look at how Navier-Stokes arrived. By OpenAI's [own account](https://krdo.com/news/2026/09/09/openai-says-it-has-solved-one-of-maths-millennium-problems/) it started on the problem on September 1, after hearing a rumor that another Millennium Prize problem was being resolved, and it announced a week later. The night before, Alpöge's collaborator had posted their own result on a related problem, and then the two sides traded statements over who knew what and when. Terence Tao told CNN that week that the whole dynamic had turned into a frantic competition, and that using AI this indiscriminately was reducing math to hitting output targets. Four weeks later OpenAI posted its 722 papers in one night, and six weeks after that a mathematician at Anthropic posted 250,000 pages that he says he doesn't understand yet."
        , P "Nobody needed 722 papers in one night. It reads like proving we can, and I can't find any regard in it for the people whose life's work those problems were. The math may all hold up. What's missing is anyone stopping to ask what it does to the people on the other end, because stopping is how you lose a race."
        , P "The caution that does get argued for is mostly pointed somewhere else. This summer's fight in Washington was over open-weight models, the kind anyone can download and run. Most of the industry signed a letter asking the government not to restrict them, and Anthropic was the one big lab that didn't. I'm not worried about open weights being the big risk, and my read is the critics' read, that it was about market control and less room for competitors. Dario Amodei, who runs Anthropic, [has written](https://axios.com/2026/07/27/anthropic-open-weight-ban-china-dario-amodei) that he never asked for a ban and that shielding his company from competition was never the goal, so call that my read."
        , P "If it were up to me, the effort would go into the small, fast models, the Haiku and Sonnet kind, and into making them cheaper and rolling them out carefully, and not into a contest over who posts the next proof. A cheap model still takes work from people, so that doesn't stop the wheel. I think it would shrink the data center problem and the money riding on it, and it would buy time to work out a rollout that doesn't land on people as a surprise."
        , P "Right now there's no plan for the people this lands on. The closest thing to one is abundance, and at the moment the abundance belongs to a handful of companies. Maybe someday they hand everyone a crumb of it and call it UBI. Amodei's own [essay on how this goes right](https://www.darioamodei.com/essay/machines-of-loving-grace) says a basic income would only go a small part of the way, and I haven't seen anyone write down the rest."
        ]
      )
    , ( "8. Water at sand"
      , [ P "The best case for all of this is in that same essay, *Machines of Loving Grace*. Amodei pictures AI packing fifty to a hundred years of progress in biology into five or ten, with most cancer and infectious disease beaten and the human lifespan maybe doubled to 150. He also argues that meaning comes \"mostly from human relationships and connection, not from economic labor,\" and that hardly anyone is the best at what they do and people live with that fine. To his credit, he calls it the hardest question in the essay and says he doesn't have clear answers."
        , P "I take the health part seriously, and I'm not going to argue against curing cancer. I think he's right about most work, too. I'm less sure about a passion of the mind, where being the one who found it was the meaning."
        , P "Then there's what's being traded. The four people on my map might all live longer, but people have a natural instinct for permanence, and more years don't feed it. Ernest Becker won a Pulitzer in 1974 for a book called *The Denial of Death*, and his argument was that people cope with dying by building something that outlasts them. A theorem with your name on it is one of those, and so is a song people still play after you're gone."
        , P "Run the four of them through that. The analyst was never after permanence, so money can cover most of what's lost. The welder leaves the most permanent things of anyone, since a bridge can stand for a century, and it's the work the machine can't reach yet. The songwriter's permanence is authorship, and it holds for as long as people care who wrote the song. The mathematician's was being first. Fermat's name is on a claim he never proved, and Andrew Wiles is remembered for finishing it three and a half centuries later. Being first is exactly what the machine takes."
        , P "The picture I keep coming back to is throwing water at sand. People spent their lives writing something into it, and we're washing it out, nonchalantly, mostly because we can. Then the answer goes back up with a lab's name on it. For a few hundred years the prize for cracking one of these problems was that your name went down with it. This year the credit went to an OpenAI model, to 10,000 agents, and to Claude and a man who says he doesn't understand what he posted yet."
        , P "And that's before the environmental cost, which is the same picture taken literally. Chips are made from sand, a lot of the buildings that run them are cooled with water, and the Energy Department's lab [expects](https://www.energy.gov/articles/doe-releases-new-report-evaluating-increase-electricity-demand-data-centers) data centers to go from about 4.4% of U.S. electricity in 2023 to somewhere between 6.7 and 12% by 2028."
        ]
      )
    , ( "9. What the wheel can't take"
      , [ P "I don't have a fix, and I'm not really sure how I feel about all of it. I can say what a better outcome would look like for each of the four, and it starts with naming the loss correctly. \"The price of innovation\" has some truth in it, and it's also a way of not looking."
        , P "The analyst needs the transition plan nobody has written, with real money in it, and the welder will need the same one later. When the loss is a paycheck the remedy is money, whether that's retraining or a cushion until the next job."
        , P "The songwriter needs AI music labeled everywhere it plays. The premium comes from knowing who made something, so people should get to choose, and in that Ipsos survey 80% said they want the labels."
        , P "The mathematician is the hard one, because when the loss is a vocation, money doesn't reach it, and we keep offering money anyway. The best I can come up with is to pay for the understanding and put names on it. If theorems are cheap now, the scarce thing is a person who can say why one is true and teach it, and who can tell which questions were worth asking. Somebody still has to read 250,000 pages, and whoever writes the first version of that proof a person can follow has earned the kind of credit that used to go to whoever got there first. Universities and funders will have to choose to pay for that, because the market won't, and I know that's a hard ask when the grant money was drying up before any of this started."
        , P "I don't think this stops at math, either. The medalists said so themselves when they treated math as a test case for other scientific and creative fields. It got here first because its answers are the easiest to check, and my own trade is on the same road. A lot of us would write software for free, nothing physical stands in its way, and a test either passes or it doesn't, which makes it a solvable passion by my own definition. The Riemann proof was checked in Lean, and Lean is a programming language. I'm helping build the machine that comes for my own work, and I don't have a tidy answer for that."
        , P "What's left when you take the finding away is the understanding, and the people in the room teaching it to each other. That's what the medalists are defending, and it's also more or less what a band is."
        , P "The title also borrows from a saint. Catherine of Alexandria is the patron saint of philosophers and students, and in the legend she out-argued fifty of the emperor's scholars and ended up sentenced to die on a spiked wheel. In the story the wheel breaks when she touches it, and they behead her anyway, which is about as honest as legends get. Seventeen centuries on, the firework is called a Catherine wheel, so the thing built to erase her is the thing that carries her name."
        , P "I don't expect this wheel to break either. I'm not going to end by saying it'll all be worth it, because I don't know that, and I don't know that it's a disaster either. A Red Hot Chili Peppers song called \"Wet Sand\" kept coming to mind while I wrote this. Wet sand is the only kind that holds a shape, and it's wet because that's where the water reaches. The chorus is a guy insisting that he takes shape there, sung at somebody who doesn't. That's about where I land. The water has reached the math, and it may reach the songs and the software too, and I think people are going to keep writing in the sand anyway, me included."
        ]
      )
    ]


{-| Grouped by subject. The three without a link are a lecture and two
books.
-}
sources : List ( String, String )
sources =
    [ ( "Science News, Nov 23, 2026: the Riemann proof, its length, and how it was checked", "https://www.sciencenews.org/article/riemann-hypothesis-solved-math-ai" )
    , ( "Forbes, Nov 24, 2026: what the machine check does and doesn't establish", "https://www.forbes.com/sites/anishasircar/2026/11/24/did-ai-just-help-solve-a-167-year-old-math-problem-heres-what-we-know-so-far/" )
    , ( "Fortune, Jul 21, 2026: the Jacobian conjecture, Akhil Mathew", "https://fortune.com/2026/07/21/ai-solves-jacobian-conjecture-levant-alpoge-claude-fable-5/" )
    , ( "Live Science: the Erdős unit distance result", "https://www.livescience.com/technology/artificial-intelligence/openais-internal-ai-model-just-solved-an-80-year-old-math-problem-and-mathematicians-verified-it" )
    , ( "NPR, Sep 2026: Navier-Stokes", "https://www.npr.org/2026/09/22/nx-s1-5968588/openai-navier-stokes-problem-mathematicians-learn-little" )
    , ( "Scientific American: which version of Navier-Stokes the OpenAI proof solves", "https://scientificamerican.com/article/did-openai-solve-the-wrong-navier-stokes-problem" )
    , ( "Scientific American, Sep 8, 2026: the dispute over credit for Navier-Stokes", "https://scientificamerican.com/article/openai-claims-blockbuster-math-breakthrough-amid-swirl-of-controversy" )
    , ( "CNN, via KRDO, Sep 9, 2026: Terence Tao on Navier-Stokes, and OpenAI's account of when it started", "https://krdo.com/news/2026/09/09/openai-says-it-has-solved-one-of-maths-millennium-problems/" )
    , ( "Wikipedia, \"OpenAI bulk release of mathematical papers\": the 722 papers, and the Duminil-Copin quote, which it credits to Le Monde", "https://en.wikipedia.org/wiki/OpenAI_bulk_release_of_mathematical_papers" )
    , ( "Daily Maverick, Oct 18, 2026: reactions to the release (opinion column)", "https://www.dailymaverick.co.za/article/2026-10-18-crossed-wires-ai-smashes-the-foundations-of-the-global-kingdom-of-mathematics/" )
    , ( "Quanta, Oct 5, 2026: the mood in the field", "https://www.quantamagazine.org/is-ai-the-end-of-math-as-we-know-it-20261005/" )
    , ( "Quanta, Apr 13, 2026: the mood at the start of the year", "https://quantamagazine.org/the-ai-revolution-in-math-has-arrived-20260413/" )
    , ( "Scientific American: the Fields medalists' declaration", "https://www.scientificamerican.com/article/25-winners-of-maths-nobel-prize-decry-the-ai-invasion-of-their-discipline/" )
    , ( "Scientific American, 2025: NSF math grants running 72% behind", "https://www.scientificamerican.com/article/can-u-s-math-research-survive-nsf-funding-cuts/" )
    , ( "TechCrunch, Jul 21, 2026: Deezer's upload figures", "https://techcrunch.com/2026/07/21/music-streamer-deezer-says-more-than-50-of-daily-uploads-are-ai-generated/" )
    , ( "TechCrunch, Apr 20, 2026: Deezer's stream and fraud figures", "https://www.techcrunch.com/2026/04/20/deezer-says-44-of-songs-uploaded-to-its-platform-daily-are-ai-generated/" )
    , ( "Music Business Worldwide, Oct 13, 2026: Deezer keeps flagged tracks out of recommendations", "https://www.musicbusinessworldwide.com/deezer-to-let-users-block-ai-generated-music-from-search-results/" )
    , ( "RTÉ / AFP, Nov 12, 2025: the Deezer-Ipsos listening survey", "https://www.rte.ie/entertainment/2025/1112/1543605-listeners-cant-spot-ai-generated-music-survey-finds" )
    , ( "The Decoder, Sep 20, 2025: the Xania Monet deal", "https://the-decoder.com/ai-artist-xania-monet-signs-3-million-record-deal-with-hallwood-media/" )
    , ( "Advanced Television, Feb 12, 2026: the OC&C report on where AI music gets used", "https://www.advanced-television.com/2026/02/12/report-how-the-music-industry-is-battling-ai-music-flood/" )
    , ( "Pew Research Center, Mar 31, 2025: how blue-collar workers see their jobs", "https://www.pewresearch.org/short-reads/2025/03/31/blue-collar-workers-are-less-satisfied-at-work-less-attached-to-their-jobs-than-other-us-workers/" )
    , ( "S&P Global, Feb 19, 2026: the metals humanoid robots need", "https://www.spglobal.com/energy/en/news-research/latest-news/metals/021926-robot-rise-could-be-slowed-by-metals-shortage-analysts" )
    , ( "TechRepublic, Aug 11, 2026: humanoid robot shipments", "https://techrepublic.com/article/news-humanoid-robot-shipments-chinese-vendors" )
    , ( "Axios, Jul 14, 2025: Jensen Huang on the jobs AI will create", "https://www.axios.com/2025/07/14/ai-jobs-nvidia-jensen-huang-dario-amodei" )
    , ( "Stanford Digital Economy Lab, Aug 2026: hiring of young workers in AI-exposed jobs", "https://digitaleconomy.stanford.edu/app/uploads/2026/08/Canaries_August2026.pdf" )
    , ( "Axios, Jul 27, 2026: the open-weights letter and Dario Amodei's reply", "https://axios.com/2026/07/27/anthropic-open-weight-ban-china-dario-amodei" )
    , ( "U.S. Department of Energy, Dec 20, 2024: data center electricity use", "https://www.energy.gov/articles/doe-releases-new-report-evaluating-increase-electricity-demand-data-centers" )
    , ( "Max Weber, Science as a Vocation (lecture, 1917)", "" )
    , ( "Hans Moravec, Mind Children (1988)", "" )
    , ( "Ernest Becker, The Denial of Death (1973)", "" )
    , ( "Dario Amodei, \"Machines of Loving Grace\" (2024)", "https://www.darioamodei.com/essay/machines-of-loving-grace" )
    ]



-- THE MAP
-- The figure: why people do the work, crossed with what stands in the way.


type alias Cell =
    { name : String
    , shield : String
    , note : String
    , hot : Bool
    }


{-| Row by row. In each row the first cell has no shield and the second has
one.
-}
rows : List ( String, List Cell )
rows =
    [ ( "done for love"
      , [ Cell "Math and science" "Nothing to hide behind" "The cell that hurts" True
        , Cell "Art and music" "Shielded by the signature" "for as long as we read it" False
        ]
      )
    , ( "done for pay or status"
      , [ Cell "Finance, white collar" "Nothing to hide behind" "Mourned for the paycheck" False
        , Cell "Trades and manual work" "Shielded by atoms" "Safest for now" False
        ]
      )
    ]



-- VIEW


view : Element msg
view =
    Html.article
        [ Attr.class "essay wheel wrap" ]
        [ Html.header [ Attr.class "essay-head" ]
            [ Html.p [ Attr.class "eyebrow" ]
                [ Element.text ("essay / " ++ dateLabel) ]
            , Html.h1 [ Attr.class "essay-title" ] [ Element.text title ]
            , Html.p [ Attr.class "study-dek" ] [ Element.text dek ]
            , Html.p [ Attr.class "essay-byline" ]
                [ Html.b [] [ Element.text "Bazyl Horsey" ]
                , Html.span [] [ Element.text "Chicago, IL" ]
                ]
            ]
        , Html.div [ Attr.class "essay-body" ]
            (List.map viewBlock opening
                ++ List.concatMap viewSection sections
                ++ [ Html.h2 [] [ Element.text "Sources" ]
                   , Html.ol [ Attr.class "study-sources" ] (List.map source sources)
                   ]
            )
        , Html.footer [ Attr.class "essay-end" ]
            [ Html.a [ Attr.class "btn", Attr.href "/" ] [ Element.text "Back to the portfolio" ]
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

        WorkMap ->
            workMap


workMap : Element msg
workMap =
    Html.figure [ Attr.class "study-fig wheel-fig" ]
        [ Html.figcaption [ Attr.class "study-fig-cap" ]
            [ Element.text "fig 01 / loved work with no shield is where it hurts" ]
        , Html.div [ Attr.class "wheel-map" ]
            (List.concatMap mapRow rows
                ++ [ Html.div [ Attr.class "wheel-col" ] [ Element.text "no shield" ]
                   , Html.div [ Attr.class "wheel-col" ] [ Element.text "shielded" ]
                   ]
            )
        , Html.p [ Attr.class "study-caption" ]
            [ Element.text "The top row is work people love. The left column is work with nothing in the way." ]
        ]


mapRow : ( String, List Cell ) -> List (Element msg)
mapRow ( why, cells ) =
    Html.div [ Attr.class "wheel-row" ] [ Element.text why ] :: List.map mapCell cells


mapCell : Cell -> Element msg
mapCell cell =
    Html.div
        [ Attr.class
            (if cell.hot then
                "wheel-cell is-hot"

             else
                "wheel-cell"
            )
        ]
        [ Html.b [ Attr.class "wheel-k" ] [ Element.text cell.name ]
        , Html.span [ Attr.class "wheel-d" ] [ Element.text cell.shield ]
        , Html.span [ Attr.class "wheel-d" ] [ Element.text cell.note ]
        ]


{-| Text is plain, with two bits of markup. Words in asterisks are italic.
`[label](url)` is a link. Links are cut out first, then each piece is split
on "*" so every odd piece sits inside the asterisks.
-}
inline : String -> List (Element msg)
inline text =
    List.concatMap
        (\piece ->
            case piece of
                Plain t ->
                    italics t

                Link label href ->
                    [ Html.a [ Attr.href href ] (italics label) ]
        )
        (pieces text)


type Piece
    = Plain String
    | Link String String


pieces : String -> List Piece
pieces text =
    case String.indexes "[" text of
        open :: _ ->
            let
                rest =
                    String.dropLeft (open + 1) text
            in
            case String.indexes "](" rest of
                mid :: _ ->
                    let
                        afterMid =
                            String.dropLeft (mid + 2) rest
                    in
                    case String.indexes ")" afterMid of
                        close :: _ ->
                            Plain (String.left open text)
                                :: Link (String.left mid rest) (String.left close afterMid)
                                :: pieces (String.dropLeft (close + 1) afterMid)

                        [] ->
                            [ Plain text ]

                [] ->
                    [ Plain text ]

        [] ->
            [ Plain text ]


italics : String -> List (Element msg)
italics text =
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


source : ( String, String ) -> Element msg
source ( label, href ) =
    if href == "" then
        Html.li [] [ Element.text label ]

    else
        Html.li [] [ Html.a [ Attr.href href ] [ Element.text label ] ]
