# SF-354 Per-Entry Source Table

Sources cited for all headword, merge, drop, and gloss changes in `Assets/WordsData.json`.
All references are to Richard Cleasby and Gudbrand Vigfusson (*An Icelandic-English Dictionary*), Geir T. Zoega (*A Concise Dictionary of Old Icelandic*), and Wiktionary Old Norse entries.

## 1. Re-headed Infinitive Verbs (5)

| Old Headword | New Headword | English | Russian | Source |
| --- | --- | --- | --- | --- |
| `eru` | `vera` | to be | быть, являться | Zoega: `vera` (inf. vera; pres. er, eru; past var, váru); Cleasby-Vigfusson: `vera` |
| `eigu` | `eiga` | to own, to possess, to have | владеть, обладать, иметь | Zoega: `eiga` (inf. eiga; pres. á, eigu; past átti); Cleasby-Vigfusson: `eiga` |
| `kunnu` | `kunna` | to know, to be able | знать, уметь, мочь | Zoega: `kunna` (inf. kunna; pres. kann, kunnu; past kunni); Cleasby-Vigfusson: `kunna` |
| `megu` | `mega` | to be able, may, can | мочь, быть в состоянии | Zoega: `mega` (inf. mega; pres. má, megu; past mátti); Cleasby-Vigfusson: `mega` |
| `unnu` | `unna` | to love, to grant, to allow | любить; даровать, позволять | Zoega: `unna` (inf. unna; pres. ann, unnu; past unni); Cleasby-Vigfusson: `unna` |

## 2. Other Infinitive Verb Gloss Fixes & Dual `brenna` Clarification (7)

| Headword | Type | Old English | New English | New Russian | Source |
| --- | --- | --- | --- | --- | --- |
| `hafa` | verb | has | to have | иметь | Zoega / Cleasby-Vigfusson: `hafa` (inf. to have) |
| `sjá` | verb | sees, looks | to see, to look | видеть, смотреть | Zoega / Cleasby-Vigfusson: `sjá` (inf. to see, look) |
| `taka` | verb | takes | to take | брать, забирать | Zoega / Cleasby-Vigfusson: `taka` (inf. to take) |
| `vega` | verb | kills, attacks | to kill, to attack | убивать, нападать | Zoega / Cleasby-Vigfusson: `vega` (inf. to kill, slay) |
| `vilja` | verb | wants | to want | хотеть | Zoega / Cleasby-Vigfusson: `vilja` (inf. to will, wish, want) |
| `brenna` (strong) | verb | to burn, to blaze | to burn, to blaze | гореть, пылать | Cleasby-Vigfusson / Zoega: `brenna` (strong intransitive: brenn, brann, brunnu, brunninn) |
| `brenna` (weak) | verb | to burn, to ignite | to burn, to ignite | жечь, сжигать | Cleasby-Vigfusson / Zoega: `brenna` (weak transitive: brenni, brennda, brenndr) |

## 3. Merged Same-POS Duplicate Headwords (5 pairs)

Cross-POS homographs (`máttr` noun, `norðr`, `vestr`, `suðr`, `á`, `heiðr`, `bera`, `ganga`, `sjá`, `til`, `eftir`, `innan`, `at`) remain separate entries with their own part of speech and inflection tables per Zoega and Cleasby-Vigfusson.

| Headword | Type | Merged Result (English) | Merged Result (Russian) | Source |
| --- | --- | --- | --- | --- |
| `heita` | verb | to be called, to be named; to promise | называться, именоваться; обещать | Zoega / Cleasby-Vigfusson: `heita` (both senses under one verb; dropped duplicate with bogus `fifth: "tók"`) |
| `kenna` | verb | to know, to recognize; to teach | знать, узнавать; учить | Zoega / Cleasby-Vigfusson: `kenna` (both senses under one verb; dropped duplicate with bogus `fifth: "tók"`) |
| `búa` | verb | to live, to dwell; to equip, to dress | жить, проживать; снаряжать, одевать | Zoega / Cleasby-Vigfusson: `búa` (both senses under one strong verb paradigm) |
| `liggja` | verb | to lie, to be situated | лежать, находиться | Zoega / Cleasby-Vigfusson: `liggja` (dropped exact duplicate with bogus `fifth: "tók"`) |
| `beðinn` | participle | asked, invited, requested | приглашённый, попрошенный, запрошенный | Zoega / Cleasby-Vigfusson: `biðja` (pp. `beðinn`, asked, requested, invited; dropped mis-glossed duplicate `"waiting"`) |

## 4. Dropped Entries (4)

| Headword | Type | Old Gloss | Reason & Source |
| --- | --- | --- | --- |
| `þat` | pronoun | that | Neuter nominative/accusative singular of `sá`, already covered by `sá` entry (Zoega: `sá, sú, þat`). |
| `skulaðr` | participle | owing | Unattested form fabricated from preterite-present `skulu` (Zoega / Cleasby-Vigfusson: `skulu`, no `-aðr` participle; related adj. `skyldr`). |
| `munaðr` | participle | intending | Fabricated from `munu`; in Cleasby-Vigfusson and Zoega `munaðr` is a noun ("delight, pleasure, luxury"), and the participle/supine of `muna` is `munað` / `munat`. |
| `máttr` | participle | able, powerful | Unverified participle gloss; in Cleasby-Vigfusson and Zoega `máttr` is a noun ("might, power"), the participle/supine of `mega` is neuter `mátt`, and "able, powerful" is `máttugr` / `máttigr`. |

## 5. Changed Past Participle Glosses (75 entries)

| Headword | Old English | New English | New Russian | Source |
| --- | --- | --- | --- | --- |
| `dáinn` | dying | dead, deceased | умерший, покойный | Zoega: deyja (pp. dáinn, dead, deceased); Cleasby-Vigfusson: deyja / dáinn |
| `áttr` | possessing | owned, possessed | имевшийся, бывший во владении | Cleasby-Vigfusson: eiga (pp. áttr / átt, owned, possessed); Wiktionary: áttr |
| `eltr` | chasing | chased, pursued | преследованный, настигнутый | Cleasby-Vigfusson / Zoega: elta (pp. eltr, chased, pursued) |
| `etinn` | eating | eaten, consumed | съеденный | Cleasby-Vigfusson / Zoega: eta (pp. etinn, eaten); Wiktionary: etinn |
| `flýiðr` | fleeing | fled | бежавший, сбежавший | Zoega / Cleasby-Vigfusson: flýja (to flee); Wiktionary: flýiðr (pp. fled) |
| `hafðr` | having | had, held, kept | имевшийся, удержанный | Zoega / Cleasby-Vigfusson: hafa (pp. hafðr / haft, had, held, kept); Wiktionary: hafðr |
| `hataðr` | hating | hated, detested | возненавиденный, ненавистный | Zoega / Cleasby-Vigfusson: hata (pp. hataðr, hated) |
| `heitinn` | called | called, named, promised | названный, наречённый; обещанный | Zoega / Cleasby-Vigfusson: heita (pp. heitinn, called, named, promised) |
| `hlaupinn` | running | run, leaped | бежавший, убежавший, прыгнувший | Zoega / Cleasby-Vigfusson: hlaupa (pp. hlaupinn, run, leaped) |
| `hræddr` | frightening | frightened, afraid, terrified | напуганный, испуганный | Zoega / Cleasby-Vigfusson: hræða / hræddr (frightened, afraid, terrified) |
| `kallaðr` | calling | called, named, summoned | названный, позванный | Zoega / Cleasby-Vigfusson: kalla (pp. kallaðr, called, named, summoned) |
| `kenndr` | knowing | known, recognized, taught | узнанный, известный; обученный | Zoega / Cleasby-Vigfusson: kenna (pp. kenndr, known, recognized, taught) |
| `kominn` | coming | come, arrived | пришедший, прибывший | Zoega / Cleasby-Vigfusson: koma (pp. kominn, come, arrived) |
| `mæltr` | speaking | spoken, said | сказанный, произнесённый | Zoega / Cleasby-Vigfusson: mæla (pp. mæltr, spoken, said) |
| `opnaðr` | opening | opened | открытый | Zoega / Cleasby-Vigfusson: opna (pp. opnaðr, opened) |
| `sagðr` | saying | said, spoken, told | сказанный | Zoega / Cleasby-Vigfusson: segja (pp. sagðr, said, spoken, told) |
| `sénn` | seeing | seen, beheld | увиденный | Zoega / Cleasby-Vigfusson: sjá (pp. sénn, seen, beheld) |
| `tekinn` | taking | taken, seized | взятый, схваченный | Zoega / Cleasby-Vigfusson: taka (pp. tekinn, taken, seized) |
| `vaknaðr` | waking | awakened, woken up | проснувшийся | Zoega / Cleasby-Vigfusson: vakna (pp. vaknaðr, awakened) |
| `veginn` | killing | slain, killed | убитый, сражённый | Zoega / Cleasby-Vigfusson: vega (pp. veginn, slain, killed) |
| `verinn` | being | been | бывший | Wiktionary: verinn (pp. of vera, been); Cleasby-Vigfusson: vera (pp./supine verit) |
| `viljaðr` | willing | disposed, inclined | расположенный, настроенный | Cleasby-Vigfusson: viljaðr (adj. / pp. of vilja, disposed, inclined); Zoega: vel-viljaðr |
| `farinn` | going | gone, departed, traveled | ушедший, уехавший, отправившийся | Zoega / Cleasby-Vigfusson: fara (pp. farinn, gone, departed) |
| `heyrðr` | hearing | heard | услышанный | Zoega / Cleasby-Vigfusson: heyra (pp. heyrðr, heard) |
| `spurðr` | asking | asked, questioned | спрошенный, расспрошенный | Zoega / Cleasby-Vigfusson: spyrja (pp. spurðr, asked, questioned) |
| `svaraðr` | answering | answered, replied | отвеченный | Zoega / Cleasby-Vigfusson: svara (pp. svaraðr, answered, replied) |
| `veiddr` | catching | caught, hunted | пойманный, добытый на охоте | Zoega / Cleasby-Vigfusson: veiða (pp. veiddr, caught, hunted) |
| `fundinn` | finding | found, discovered | найденный, обнаруженный | Zoega / Cleasby-Vigfusson: finna (pp. fundinn, found, discovered) |
| `foerðr` | bringing | brought, carried | принесённый, приведённый | Zoega / Cleasby-Vigfusson: foera (pp. foerðr, brought, carried) |
| `gefinn` | giving | given, granted | данный, подаренный | Zoega / Cleasby-Vigfusson: gefa (pp. gefinn, given, granted) |
| `hleginn` | laughing | laughed | смеявшийся, засмеявшийся | Zoega / Cleasby-Vigfusson: hlæja (pp. hleginn, laughed) |
| `brunninn` | burning, blazing | burnt, burned | сгоревший | Zoega / Cleasby-Vigfusson: brenna strong (pp. brunninn, burnt, burned) |
| `búinn` | living, dwelling | prepared, ready, equipped | подготовленный, готовый, снаряжённый | Zoega: búinn (prepared, ready, equipped); Cleasby-Vigfusson: búa / búinn |
| `eldaðr` | cooking, fueling | cooked, heated, kindled | приготовленный, разогретый | Zoega / Cleasby-Vigfusson: elda (pp. eldaðr, cooked, heated, kindled) |
| `fallinn` | falling | fallen | упавший, павший | Zoega / Cleasby-Vigfusson: falla (pp. fallinn, fallen) |
| `genginn` | going, walking | gone, walked | прошедший, ушедший | Zoega / Cleasby-Vigfusson: ganga (pp. genginn, gone, walked) |
| `lifaðr` | living, being alive | lived | прожитый, живший | Zoega / Cleasby-Vigfusson: lifa (to live); Wiktionary: lifaðr (pp. lived) |
| `siglðr` | sailing | sailed | проплывший под парусом | Zoega / Cleasby-Vigfusson: sigla (to sail; cf. ný-sigldr, sailed) |
| `boðinn` | offered, commanded | offered, commanded | предложенный, приказанный | Zoega / Cleasby-Vigfusson: bjóða (pp. boðinn, offered, commanded) |
| `blásinn` | blowing, breezing | blown | выдутый, раздутый | Zoega / Cleasby-Vigfusson: blása (pp. blásinn, blown) |
| `staðinn` | standing | stood | стоявший, выстоявший | Zoega / Cleasby-Vigfusson: standa (pp. staðinn, stood) |
| `sýndr` | showing, displaying | shown, displayed | показанный, проявленный | Zoega / Cleasby-Vigfusson: sýna (pp. sýndr, shown, displayed) |
| `gørðr` | doing | done, made | сделанный | Zoega / Cleasby-Vigfusson: gøra / gera (pp. gørðr / gerðr, done, made) |
| `leiddr` | leading, escorting | led, escorted, guided | приведённый, сопровождённый | Zoega / Cleasby-Vigfusson: leiða (pp. leiddr, led, escorted, guided) |
| `rekinn` | driving, forcing | driven, forced, banished | изгнанный, принуждённый | Zoega / Cleasby-Vigfusson: reka (pp. rekinn, driven, forced, banished) |
| `orðinn` | becoming, turning into | become, turned into | ставший, сделавшийся | Zoega / Cleasby-Vigfusson: verða (pp. orðinn, become, turned into) |
| `ekinn` | driving, riding | driven, conveyed, carted | провезённый, доставленный | Zoega / Cleasby-Vigfusson: aka (pp. ekinn, driven, conveyed) |
| `floginn` | flying, soaring | flown | пролетевший, улетевший | Zoega / Cleasby-Vigfusson: fljúga (pp. floginn, flown) |
| `hólpinn` | helping, assisting | helped, saved, rescued | спасённый, получивший помощь | Zoega / Cleasby-Vigfusson: hjálpa (pp. hólpinn, helped, saved, rescued) |
| `hringaðr` | coiling, curling | coiled, ringed, encircled | свёрнутый в кольцо, окружённый | Zoega / Cleasby-Vigfusson: hringa (to ring, coil); Wiktionary: hringaðr |
| `róinn` | rowing, paddling | rowed | проплывший на вёслах | Zoega / Cleasby-Vigfusson: róa (pp. róinn, rowed) |
| `verndaðr` | protecting, guarding | protected, guarded, defended | защищённый, оберегавшийся | Wiktionary / Cleasby-Vigfusson: vernda (to protect, guard, defend) |
| `goldinn` | paying | paid, repaid, yielded | уплаченный, возмещённый | Zoega / Cleasby-Vigfusson: gjalda (pp. goldinn, paid, repaid, yielded) |
| `haldinn` | holding | held, kept, maintained | удержанный, сохранённый | Zoega / Cleasby-Vigfusson: halda (pp. haldinn, held, kept, maintained) |
| `keyptr` | buying | bought, purchased | купленный | Zoega / Cleasby-Vigfusson: kaupa (pp. keyptr, bought, purchased) |
| `leitaðr` | searching, attempting | sought, searched for | разысканный, отысканный | Zoega / Cleasby-Vigfusson: leita (pp. leitaðr, sought, searched for) |
| `taliðr` | telling, counting | told, counted, reckoned | сосчитанный, рассказанный | Zoega / Cleasby-Vigfusson: telja (pp. taldr / taliðr, told, counted, reckoned) |
| `trúaðr` | believing, trusting | believing, faithful | верующий, верный | Zoega: trúaðr (believing, faithful); Cleasby-Vigfusson: trúaðr |
| `valiðr` | choosing, selecting | chosen, selected | выбранный, отобранный | Zoega / Cleasby-Vigfusson: velja (pp. valdr / valiðr, chosen, selected) |
| `læknaðr` | healing, curing | healed, cured | вылеченный, исцелённый | Zoega / Cleasby-Vigfusson: lækna (pp. læknaðr, healed, cured) |
| `nefndr` | naming, mentioning | named, mentioned, appointed | названный, упомянутый, назначенный | Zoega / Cleasby-Vigfusson: nefna (pp. nefndr, named, mentioned, appointed) |
| `risinn` | rising, standing up | risen, stood up | поднявшийся, вставший | Zoega / Cleasby-Vigfusson: rísa (pp. risinn, risen) |
| `smíðaðr` | crafting, making | crafted, forged, built | изготовленный, выкованный, сделанный | Zoega / Cleasby-Vigfusson: smíða (pp. smíðaðr, crafted, forged, made) |
| `vitaðr` | knowing, being oriented | known, ascertained, appointed | известный, определённый, назначенный | Cleasby-Vigfusson: vita / vitaðr (pp. known, ascertained, appointed; Edda Vafþrúðnismál 18) |
| `lagiðr` | laying, thrusting | laid, placed, thrust | положенный, вонзённый | Zoega / Cleasby-Vigfusson: leggja (pp. lagðr / lagiðr, laid, placed, thrust) |
| `þakkaðr` | thanking | thanked | отблагодарённый | Zoega / Cleasby-Vigfusson: þakka (pp. þakkaðr, thanked) |
| `fylgðr` | accompanied, followed | accompanied, followed | сопровождённый, сопровождавшийся | Zoega / Cleasby-Vigfusson: fylgja (pp. fylgðr, accompanied, followed) |
| `banaðr` | killer, slayer | killed, slain | убитый, умерщвлённый | Zoega / Cleasby-Vigfusson: bana (pp. banaðr, killed, slain) |
| `stýrðr` | steered, directed | steered, directed | управленный, направленный | Zoega / Cleasby-Vigfusson: stýra (pp. stýrðr / stýrt, steered, directed) |
| `hefnðr` | avenged, revenged | avenged, revenged | отомщённый | Zoega / Cleasby-Vigfusson: hefna (pp. hefndr, avenged) |
| `beðinn` | asked, invited | asked, invited, requested | приглашённый, попрошенный, запрошенный | Zoega / Cleasby-Vigfusson: biðja (pp. beðinn, asked, invited, requested) |
| `horfðr` | watched, observed | turned, faced | обращённый, повёрнутый | Zoega / Cleasby-Vigfusson: horfa (to turn, face; variant pp. horfðr) |
| `roeddr` | spoken, discussed | spoken, discussed | обсуждённый, обговорённый | Zoega / Cleasby-Vigfusson: roeða (pp. roeddr, spoken, discussed) |
| `saknaðr` | missed, mourned | missed, mourned | оплаканный, утраченный | Zoega / Cleasby-Vigfusson: sakna (pp. saknaðr, missed, mourned) |
| `þóttr` | thought, considered | thought, considered | сочтённый, почитавшийся | Zoega / Cleasby-Vigfusson: þykkja (pp. þóttr, thought, considered) |
