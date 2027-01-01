local delay = 1

local idToCountry = {
    [78821509042247] = "Aargau",
    [75957210052053] = "Abkhazia",
    [100247683795194] = "Abu Dhabi",
    [97250211945703] = "Acre",
    [100555806248781] = "Addis Ababa",
    [93873031719403] = "Afar",
    [6882819845] = "Afghanistan",
    [95875270869954] = "Aichi",
    [106589337626552] = "Alabama",
    [84386238856740] = "Alagoas",
    [6882819880] = "Aland",
    [84181895670033] = "Alaska",
    [6763730547] = "Albania",
    [111771421200236] = "Alberta",
    [6763744041] = "Algeria",
    [127557525664226] = "Alicante",
    [75255575250000] = "Almaty",
    [93357781375052] = "Altai Krai",
    [122081636904029] = "Altai Republic",
    [118488945352187] = "Amapa",
    [127558913977204] = "Amazonas",
    [6882819853] = "American Samoa",
    [93339539865766] = "Amhara",
    [95163238482105] = "Amstelveen",
    [87580884628476] = "Amsterdam",
    [6882819843] = "Andorra",
    [6882819852] = "Angola",
    [6882819846] = "Anguilla",
    [6882819858] = "Antarctica",
    [6882819871] = "Antigua and Barbuda",
    [139382961851992] = "Antwerp",
    [6882819949] = "Argentina",
    [133683640658049] = "Arizona",
    [95292685623172] = "Arkansas",
    [6763829736] = "Armenia",
    [6882819905] = "Aruba",
    [90273327382695] = "Ascension Island",
    [132294407451031] = "Astana",
    [122898479716724] = "Athens",
    [123384536168625] = "Atlanta",
    [128137673974591] = "Austin",
    [6764334502] = "Australia",
    [79301070789733] = "Australian Capital Territory",
    [6764386265] = "Austria",
    [6763821734] = "Azerbaijan",
    [71631994491879] = "Azores",
    [6882819872] = "Bahamas",
    [87054697132921] = "Bahia",
    [6883287140] = "Bahrain",
    [105928950467420] = "Baikonur",
    [102230922363868] = "Balochistan",
    [101414713064981] = "Baltimore",
    [97102361559309] = "Bangkok",
    [6763865775] = "Bangladesh",
    [130548880379031] = "Bangsamoro",
    [6882819930] = "Barbados",
    [96244390456817] = "Barbuda",
    [103186198643817] = "Barcelona",
    [95835031109478] = "Barotseland",
    [80147976869302] = "Bashkortostan",
    [77269034895004] = "Basque Country",
    [134696341726300] = "Baton Rouge",
    [112141785242183] = "Bavaria",
    [127492745846278] = "Bedfordshire",
    [6763863746] = "Belarus",
    [139694056955502] = "Belfast",
    [6764330905] = "Belgium",
    [82619037235917] = "Belgrade",
    [6764336206] = "Belize",
    [6883394870] = "Benin",
    [112103974589865] = "Bergen",
    [85782407256946] = "Berkshire",
    [110076281606555] = "Berlin",
    [6882819860] = "Bermuda",
    [110373999836842] = "Bern",
    [6882819931] = "Bhutan",
    [127936326397089] = "Birmingham",
    [89356466602637] = "Bishkek",
    [108654458883210] = "Bogota",
    [74048869718426] = "Bolivia",
    [6764343453] = "Bonaire",
    [6763869498] = "Bosnia and Herzegovina",
    [6882819856] = "Botswana",
    [102432786537715] = "Bougainville",
    [134173548325434] = "Brandenburg",
    [6882819874] = "Brazil",
    [134879325524245] = "Bremen",
    [121448425213063] = "Brest",
    [103063562808521] = "Brisbane",
    [78533788880549] = "Bristol",
    [130379150931943] = "British Columbia",
    [6882819898] = "British Indian Ocean Territory",
    [6883078737] = "British Virgin Islands",
    [6882819950] = "Brunei Darussalam",
    [79424725395813] = "Bryansk",
    [92800047708519] = "Bucharest",
    [100858590256402] = "Buckinghamshire",
    [123624086595181] = "Budapest",
    [120195996438410] = "Buenos Aires Province",
    [137394275205863] = "Buffalo",
    [6763874213] = "Bulgaria",
    [6883387659] = "Burkina Faso",
    [6882819851] = "Burundi",
    [127664571894011] = "Buryatia",
    [6882819876] = "Cabo Verde",
    [91291444281263] = "Cairo",
    [98822021332010] = "Calais",
    [90908761531850] = "Calgary",
    [124023813413746] = "California",
    [6882819959] = "Cambodia",
    [113386429815552] = "Cambridgeshire",
    [6882819868] = "Cameroon",
    [6764337760] = "Canada",
    [126833025585423] = "Canary Islands",
    [71827279338526] = "Cannes",
    [119855190447306] = "Cardiff",
    [99091193031483] = "Castelo Branco",
    [6882819912] = "Cayman Islands",
    [138629709392350] = "Ceara",
    [6882819875] = "Central African Republic",
    [99823441645074] = "Central Bohemia",
    [114696879488068] = "Central Finland",
    [77022080292683] = "Central Kalimantan",
    [136311229851926] = "Ceuta",
    [6883078733] = "Chad",
    [90721686099755] = "Charleroi",
    [134799846487501] = "Chechnya",
    [108245438930223] = "Cheshire",
    [108206020569115] = "Chicago",
    [6882819900] = "Chile",
    [6763887664] = "China",
    [95192691957204] = "Chisinau",
    [107843453460057] = "Christchurch",
    [6882819863] = "Christmas Island",
    [96353299117376] = "Chuvashia",
    [138560960062508] = "Cincinnati",
    [84925272797154] = "Clermont-Ferrand",
    [6882819893] = "Cocos Islands",
    [6882819855] = "Colombia",
    [118177963644721] = "Colorado",
    [125224902239560] = "Community of Madrid",
    [6882819908] = "Comoros",
    [101055430614447] = "Concarneau",
    [117952941704944] = "Conch Republic",
    [6882819864] = "Congo",
    [78233572124042] = "Connecticut",
    [125222980664297] = "Constanta",
    [6882819867] = "Cook Islands",
    [73693589379741] = "Cornwall",
    [90634815096141] = "Corpus Christi",
    [87433872594221] = "Corrientes",
    [90412576431179] = "Corsica",
    [6882819866] = "Costa Rica",
    [129157176089141] = "County Durham",
    [79801075828813] = "Crimea",
    [6764319789] = "Croatia",
    [6882819901] = "Cuba",
    [115146348196613] = "Cuiaba",
    [6882819870] = "Curacao",
    [6882819889] = "Cyprus",
    [6764323270] = "Czech Republic",
    [95156981602483] = "Dagestan",
    [93472690472229] = "Dallas",
    [101707836446530] = "Dallas County",
    [127810779922748] = "Delaware",
    [6764325301] = "Denmark",
    [105808800896606] = "Denny and Dunipace",
    [132207584083450] = "Denver",
    [79475982604662] = "Derbyshire",
    [111188589600885] = "Detroit",
    [133771749558394] = "Devon",
    [6882819903] = "Djibouti",
    [6882819861] = "Dominica",
    [6882819886] = "Dominican Republic",
    [87884589540357] = "Dorset",
    [6882819859] = "DR Congo",
    [80291817961262] = "Dubai",
    [124194711042400] = "Dublin",
    [126356472657777] = "Dubrovnik",
    [94856517306437] = "East Kalimantan",
    [119872273094292] = "Easter Island",
    [6882819935] = "Ecuador",
    [72221732465339] = "Edmonton",
    [6763767978] = "Egypt",
    [108252974661675] = "Ehime",
    [6883078883] = "El Salvador",
    [99573447181281] = "England",
    [6882819958] = "Equatorial Guinea",
    [6882819884] = "Eritrea",
    [133499737555209] = "Espirito Santo",
    [83877580741347] = "Espumoso",
    [6764361690] = "Estonia",
    [6883078743] = "Eswatini",
    [6763735707] = "Ethiopia",
    [122835879684690] = "European Union",
    [126292325057726] = "Falkland Islands",
    [6764366878] = "Faroe Islands",
    [112990881918321] = "Fatima",
    [6882819887] = "Fiji",
    [6764375340] = "Finland",
    [127131434515536] = "Flanders",
    [82513466121059] = "Flevoland",
    [76917437186195] = "Florence",
    [76699378918740] = "Florida",
    [103414945187863] = "Formentera",
    [6764378677] = "France",
    [72178754856845] = "Freixo de Espada a Cinta",
    [6883398444] = "French Guiana",
    [6883078751] = "French Polynesia",
    [6883287143] = "French Southern and Antarctic Lands",
    [128984161646256] = "Friesland",
    [129474516049438] = "Friuli-Venezia Giulia",
    [102030816645924] = "Fukuoka",
    [6882819915] = "Gabon",
    [126644020412851] = "Galicia",
    [120783649085178] = "Galmudug",
    [6882819869] = "Gambia",
    [71891680592250] = "Gaspesie",
    [78820768924186] = "Geneva",
    [6882819897] = "Georgia",
    [114556530933955] = "Georgia US",
    [6764388493] = "Germany",
    [6882819917] = "Ghana",
    [6882819913] = "Gibraltar",
    [84301872474535] = "Gloucestershire",
    [81863180708584] = "Goias",
    [124075172632408] = "Gorontalo",
    [101624737315956] = "Graz",
    [103829549656471] = "Greater London",
    [120396995679609] = "Greater Manchester",
    [6882819891] = "Greece",
    [6882819939] = "Greenland",
    [6882819879] = "Grenada",
    [129098982720233] = "Groningen",
    [6882819927] = "Guadeloupe",
    [6882819911] = "Guam",
    [6882819925] = "Guatemala",
    [6882819920] = "Guernsey",
    [6882819888] = "Guinea",
    [6882819948] = "Guinea-Bissau",
    [6882819881] = "Guyana",
    [6882819916] = "Haiti",
    [131287100750086] = "Halifax",
    [119188439910116] = "Hamburg",
    [138704623736425] = "Hampshire",
    [133052289967749] = "Hawaii",
    [84271486469387] = "Heligoland",
    [134832826090216] = "Helsinki",
    [78739943722498] = "Herefordshire",
    [134404373371911] = "Hertfordshire",
    [77351324099808] = "Hiroshima",
    [83309938761561] = "Hokkaido",
    [6882819895] = "Honduras",
    [6763892416] = "Hong Kong",
    [134144236195583] = "Honolulu",
    [102615444032723] = "Houston",
    [6883401545] = "Hungary",
    [107967345654578] = "Huntingdonshire",
    [108691076243367] = "Ibaraki",
    [71438030845965] = "Ibiza",
    [6882819902] = "Iceland",
    [84415775305512] = "Idaho",
    [101892388968973] = "Illinois",
    [6763825405] = "India",
    [102745401840578] = "Indiana",
    [140389273019641] = "Indianapolis",
    [6882819883] = "Indonesia",
    [78965884655536] = "Ingushetia",
    [136187369884822] = "Iowa",
    [6764372481] = "Iran",
    [6883287152] = "Iraq",
    [6764348841] = "Ireland",
    [6882819919] = "Isle of Man",
    [96265894325545] = "Isle of Portland",
    [79250609100416] = "Isle of Skye",
    [80144333761408] = "Isle of Wight",
    [71008178706174] = "Isles of Scilly",
    [6882819922] = "Israel",
    [6882819890] = "Italy",
    [96837096362935] = "Itanhaem",
    [108853580154112] = "Itaquaquecetuba",
    [6883449244] = "Ivory Coast",
    [140495224413044] = "Jakarta",
    [106121227551241] = "Jalisco",
    [6764350522] = "Jamaica",
    [6882819910] = "Japan",
    [6882819918] = "Jersey",
    [94371745227079] = "Johannesburg",
    [93266549192128] = "Johor",
    [6763778342] = "Jordan",
    [123867735533926] = "Juba",
    [105811616279632] = "Jubaland",
    [75469978825873] = "Kalmykia",
    [93443938158407] = "Kansas",
    [87805180549993] = "Karakalpakstan",
    [114906471639836] = "Karakol",
    [131197888567057] = "Kathmandu",
    [71082882687987] = "Kaunas",
    [6883405050] = "Kazakhstan",
    [81862965663415] = "Kelantan",
    [75174356576349] = "Kent",
    [125922592545365] = "Kentucky",
    [6882819924] = "Kenya",
    [137127733327764] = "Khakassia",
    [88152198881545] = "Kinshasa",
    [6882819933] = "Kiribati",
    [122446185803394] = "Klaipeda",
    [137397800701285] = "Kobe",
    [132895075876544] = "Kosovo",
    [88305120897617] = "Krakow",
    [135587772659735] = "Kuala Lumpur",
    [84358832311633] = "Kumamoto",
    [108173944410116] = "Kurdistan",
    [6763783022] = "Kuwait",
    [102045911074475] = "Kyiv",
    [129075540625553] = "Kyoto",
    [6882819936] = "Kyrgyzstan",
    [73805061590580] = "L\\'Hospitalet de Llobregat",
    [122800637064013] = "Lancashire",
    [6882819932] = "Laos",
    [92083012720525] = "Las Vegas",
    [6882819926] = "Latvia",
    [6763785606] = "Lebanon",
    [109371379465117] = "Leicestershire",
    [6882819960] = "Lesotho",
    [6883448815] = "Liberia",
    [6763789785] = "Libya",
    [6883431715] = "Liechtenstein",
    [77731684906742] = "Liepaja",
    [88505468742286] = "Liguria",
    [126533140447714] = "Lima",
    [130866671103048] = "Lisbon",
    [6882819899] = "Lithuania",
    [100896593182656] = "Little Havana",
    [106368226236641] = "Ljubljana",
    [90223559775792] = "Lombardy",
    [92906170568471] = "Lord Howe Island",
    [134870202289755] = "Los Angeles",
    [101322180994355] = "Louisiana",
    [108095674435300] = "Lublin Voivodeship",
    [6764380743] = "Luxembourg",
    [106648338594773] = "Lyon",
    [6763894285] = "Macao",
    [6883449535] = "Madagascar",
    [125946565954803] = "Madeira",
    [86589801446576] = "Madrid",
    [125925615837791] = "Magnitogorsk",
    [133873269499778] = "Maine",
    [136627339107566] = "Malacca",
    [6883078754] = "Malawi",
    [6883078679] = "Malaysia",
    [6764328580] = "Maldives",
    [6882819956] = "Mali",
    [98642801682552] = "Mallorca",
    [6883078690] = "Malta",
    [96091320334418] = "Manila",
    [91065436995072] = "Manitoba",
    [98368496942126] = "Maranhao",
    [128574173231109] = "Mari El",
    [79178303063167] = "Marseille",
    [6882819962] = "Marshall Islands",
    [112809861208799] = "Martinique",
    [73042965038433] = "Maryland",
    [132823637224789] = "Massachusetts",
    [81451668629079] = "Matagami",
    [97957248065905] = "Mato Grosso",
    [113883879442917] = "Mato Grosso do Sul",
    [6883078882] = "Mauritania",
    [6883078728] = "Mauritius",
    [6883078714] = "Mayotte",
    [133763108732513] = "Medellin",
    [138599139530922] = "Melbourne",
    [122962416656795] = "Memphis",
    [74437516833172] = "Menorca",
    [123367271361898] = "Merseyside",
    [105580166130854] = "Metz",
    [6883078747] = "Mexico",
    [133216146429280] = "Miami",
    [139373797759504] = "Michigan",
    [6882819878] = "Micronesia",
    [123410131541919] = "Midway Islands",
    [113403820859480] = "Minas Gerais",
    [73189132191457] = "Minnesota",
    [75794067880827] = "Minsk",
    [92934594586355] = "Misiones",
    [137179493892235] = "Mississippi",
    [104469805001169] = "Missouri",
    [134838329331629] = "Miyagi",
    [104417596190856] = "Mogadishu",
    [84688659114220] = "Moheli",
    [6882819928] = "Moldova",
    [139481604157313] = "Mon State",
    [6882819953] = "Monaco",
    [6882819973] = "Mongolia",
    [101663216172988] = "Montana",
    [6882819923] = "Montenegro",
    [104900037440391] = "Montpellier",
    [89815978044747] = "Montreal",
    [6883078694] = "Montserrat",
    [132918850144314] = "Moose Jaw",
    [87651185292896] = "Mordovia",
    [6763792275] = "Morocco",
    [120730047867581] = "Moscow",
    [6883078713] = "Mozambique",
    [6763879470] = "Myanmar",
    [96308047651660] = "Nagano",
    [97776428938701] = "Nagasaki",
    [104878774440417] = "Nagoya",
    [118194224794292] = "Naha",
    [134266594183595] = "Nairobi",
    [6883078723] = "Namibia",
    [78000578089115] = "Nantes",
    [79728562462837] = "Naples",
    [6883078712] = "Nauru",
    [80543863784391] = "Naypyidaw",
    [72642497718741] = "Nebraska",
    [105604663346394] = "Nepal",
    [6764332889] = "Netherlands",
    [140719763460475] = "Netherlands Antilles",
    [81802463182866] = "Nevada",
    [74487638268112] = "New Brunswick",
    [6883078669] = "New Caledonia",
    [129666340482663] = "New England",
    [112883684523539] = "New Hampshire",
    [88563326557488] = "New Ireland",
    [79673332226475] = "New Jersey",
    [128503320240097] = "New Mexico",
    [114946621477108] = "New Orleans",
    [96819348885595] = "New South Wales",
    [136534757073764] = "New York",
    [6764352076] = "New Zealand",
    [96588335348697] = "Newfoundland and Labrador",
    [6883078681] = "Nicaragua",
    [73997150406548] = "Nice",
    [6883410343] = "Nigeria",
    [87617700591162] = "Niigata",
    [6883287141] = "Niue",
    [101185727856146] = "Norfolk",
    [6883078877] = "Norfolk Island",
    [134949632809518] = "Norman",
    [87991550226541] = "North Caribbean Coast",
    [72330735379786] = "North Carolina",
    [103884345430459] = "North Dakota",
    [133043377450643] = "North Kalimantan",
    [6882819904] = "North Korea",
    [6764364751] = "North Macedonia",
    [138064059491984] = "Northamptonshire",
    [78903786720941] = "Northern Ireland",
    [104972756906162] = "Northern Mariana Islands",
    [90660005580467] = "Northern Territory",
    [119316810096972] = "Northumberland",
    [124943408561677] = "Northwest Territories",
    [6883078675] = "Norway",
    [74243981657815] = "Nottinghamshire",
    [99791386151665] = "Nova Odessa",
    [130003854459462] = "Nova Scotia",
    [71289320369541] = "Novaya Zemlya",
    [127138195655611] = "Novosibirsk",
    [115095443556678] = "Nueva Esparta",
    [99136513112227] = "Nunavut",
    [100726664292089] = "Odesa",
    [111006524960420] = "Oglala",
    [121513223642754] = "Okinawa",
    [94804569437325] = "Oklahoma",
    [124711369488300] = "Olivenza",
    [90084276740958] = "Omaha",
    [6763795413] = "Oman",
    [87818841847237] = "Omsk",
    [100312455999651] = "Ontario",
    [78610354260100] = "Oregon",
    [87131841540449] = "Orenburg",
    [83415237368746] = "Orkney",
    [85260695970813] = "Orlando",
    [100841307289852] = "Oromia",
    [74683233966647] = "Osaka",
    [71648872714664] = "Osijek",
    [125705435075016] = "Oslo",
    [92858229165938] = "Ottawa",
    [131329909878925] = "Ouder-Amstel",
    [105100340914771] = "Oulu",
    [82468691041047] = "Overijssel",
    [113873498643150] = "Oxfordshire",
    [6883078700] = "Pakistan",
    [6883078829] = "Palau",
    [6883078670] = "Palestine",
    [6883078686] = "Panama",
    [130588695952066] = "Panevezys",
    [6883078677] = "Papua New Guinea",
    [124479677787956] = "Para",
    [6883078748] = "Paraguay",
    [123392607241928] = "Paraiba",
    [73248537188152] = "Parana",
    [137029232114584] = "Paris",
    [107366565985132] = "Passa Tempo",
    [138792843464569] = "Pattani",
    [90351373369491] = "Pau",
    [125197283994889] = "Penang",
    [109062167383033] = "Pennsylvania",
    [130008067180431] = "Peoria",
    [135946201917536] = "Perak",
    [102233957830027] = "Pernambuco",
    [76163442751805] = "Perth",
    [6883078663] = "Peru",
    [125439481012526] = "Philadelphia",
    [6764353797] = "Philippines",
    [136574282701199] = "Phoenix",
    [113433859609454] = "Piaui",
    [89113272872435] = "Piedmont",
    [90149886835488] = "Pindamonhangaba",
    [6883414508] = "Pitcairn Islands",
    [102134694974069] = "Pittsburgh",
    [82882484699379] = "Plymouth",
    [111258535537582] = "Plzen",
    [6883078678] = "Poland",
    [72510924575417] = "Pomeranian Voivodeship",
    [108480591005568] = "Portland",
    [83105627367266] = "Porto",
    [125582115190304] = "Porto Alegre",
    [6883078731] = "Portugal",
    [139232861851314] = "Prague",
    [130874259346170] = "Prince Edward Island",
    [92938277380928] = "Provost",
    [118475186262781] = "Puebla",
    [6883078689] = "Puerto Rico",
    [77967920459620] = "Puntland",
    [6763797775] = "Qatar",
    [133410168208438] = "Quebec",
    [70924204194160] = "Queensland",
    [94277877045590] = "Quimper",
    [117768072979843] = "Regina",
    [101208092930545] = "Rennes",
    [6883078746] = "Reunion",
    [92106872931704] = "Rhode Island",
    [102118599971135] = "Rio de Janeiro",
    [111980827480882] = "Rio Grande do Norte",
    [117442805708092] = "Rio Grande do Sul",
    [6883287147] = "Romania",
    [103211137006226] = "Rome",
    [77588090890063] = "Rondonia",
    [114634659866316] = "Roraima",
    [6883078685] = "Russia",
    [80709725800074] = "Rutland",
    [6883078717] = "Rwanda",
    [133969135019950] = "Saarland",
    [108855055889163] = "Saba",
    [6882819914] = "Saint Barthelemy",
    [6883078697] = "Saint Helena",
    [6882819934] = "Saint Kitts and Nevis",
    [6882819907] = "Saint Lucia",
    [84190436982956] = "Saint Petersburg",
    [6883078833] = "Saint Pierre and Miquelon",
    [6883078699] = "Saint Vincent and the Grenadines",
    [78597374568303] = "Saitama",
    [94409986922091] = "Sakha",
    [89126244686252] = "Salta",
    [6883078729] = "Samoa",
    [81563084937469] = "San Antonio",
    [87159232947491] = "San Diego",
    [100723877686738] = "San Francisco",
    [6883078727] = "San Marino",
    [86376524039261] = "San Mateo",
    [115987052659086] = "San Sebastian",
    [125766273584896] = "Santa Barbara",
    [71817320495634] = "Santa Catarina",
    [74838106567979] = "Sao Paulo",
    [6883078730] = "Sao Tome and Principe",
    [107651706863963] = "Sapporo",
    [78280667930391] = "Sarajevo",
    [128495545070560] = "Sarawak",
    [97329203231696] = "Sardinia",
    [126517522319746] = "Sark",
    [132456925548987] = "Saskatchewan",
    [123181964572703] = "Saskatoon",
    [6763800080] = "Saudi Arabia",
    [132110238947956] = "Saxony",
    [76342711124243] = "Scotland",
    [135432970255773] = "Seattle",
    [116916190535902] = "Selangor",
    [125837551092659] = "Selenge",
    [85545183480798] = "Sendai",
    [6883078684] = "Senegal",
    [102060624596449] = "Seoul",
    [6883078793] = "Serbia",
    [120257299106520] = "Sergipe",
    [6883078696] = "Seychelles",
    [92109942167866] = "Shanghai",
    [139092973739370] = "Shetland",
    [124822678386134] = "Shizuoka",
    [109738678393003] = "Shropshire",
    [6883078695] = "Sierra Leone",
    [111784510254046] = "Sindh",
    [6763897444] = "Singapore",
    [134384919165027] = "Sint Eustatius",
    [6883427132] = "Sint Maarten",
    [72101360009602] = "Skopje",
    [6883078693] = "Slovakia",
    [6883078715] = "Slovenia",
    [87680517586411] = "Sofia",
    [114490004373420] = "Sokolow Podlaski",
    [77373019185700] = "Solidao",
    [6883078710] = "Solomon Islands",
    [6883078711] = "Somalia",
    [117653691133351] = "Somaliland",
    [102255069418893] = "Somerset",
    [6763719636] = "South Africa",
    [124606557370915] = "South Australia",
    [129033263131099] = "South Carolina",
    [104884127823110] = "South Dakota",
    [6882819882] = "South Georgia and the South Sandwich Islands",
    [106171411185588] = "South Kalimantan",
    [6882819896] = "South Korea",
    [95680694308046] = "South Ossetia",
    [106057618849476] = "South Sudan",
    [136943194066040] = "South West State",
    [6882819969] = "Spain",
    [6882819906] = "Sri Lanka",
    [91127831946099] = "St Annes",
    [71537905413195] = "St Louis",
    [73826673921516] = "St Petersburg Florida",
    [70673694142084] = "Staffordshire",
    [114722109808707] = "Staining",
    [102972424471044] = "Strasbourg",
    [109398180992793] = "Sudan",
    [87308883880467] = "Suffolk",
    [6883078741] = "Suriname",
    [71449357286912] = "Surrey",
    [81015748182860] = "Sutherland",
    [95446190084622] = "Suva",
    [6883078722] = "Sweden",
    [87768682412457] = "Swieqi",
    [6764382165] = "Switzerland",
    [79499481908418] = "Sydney",
    [75708743538533] = "Syracuse",
    [81349241031317] = "Syria",
    [6764317688] = "Taiwan",
    [6883078680] = "Tajikistan",
    [79382236932133] = "Taloyoak",
    [6883078724] = "Tanzania",
    [128277905929623] = "Tarragona",
    [87607290028782] = "Tashkent",
    [104903939188853] = "Tasmania",
    [132791662155731] = "Tatarstan",
    [134111213504705] = "Tbilisi",
    [75419086179571] = "Tehran",
    [110048492145923] = "Tenerife",
    [83335233277798] = "Tennessee",
    [71119362205167] = "Texas",
    [6883078687] = "Thailand",
    [85279992237576] = "Thame",
    [118647259588981] = "Thessaloniki",
    [90702555514288] = "Thurgau",
    [131825377038363] = "Tigray",
    [6883078683] = "Timor-Leste",
    [87368382268895] = "Tirana",
    [104057776854358] = "Tocantins",
    [6883287150] = "Togo",
    [6883078706] = "Tokelau",
    [130782310164315] = "Tokyo",
    [6883078735] = "Tonga",
    [110224092983232] = "Toronto",
    [123866902107427] = "Tottori",
    [81474436245618] = "Toulon",
    [6764357869] = "Trinidad and Tobago",
    [112396402250128] = "Tristan Da Cunha",
    [120304436457689] = "Trnava",
    [113040611895107] = "Trondheim",
    [106498364536002] = "Tulsa",
    [6763805123] = "Tunisia",
    [6883078716] = "Turkiye",
    [6883078839] = "Turkmenistan",
    [6883078725] = "Turks and Caicos Islands",
    [96322876079783] = "Tuva",
    [6883287169] = "Tuvalu",
    [92020286346724] = "Ubatuba",
    [129042343113244] = "Uberlandia",
    [114834018500807] = "Udmurtia",
    [113228090824281] = "Ufa",
    [6883078742] = "Uganda",
    [6883078709] = "Ukraine",
    [135877230868734] = "Ulaanbaatar",
    [6763807529] = "United Arab Emirates",
    [6764345672] = "United Kingdom",
    [112281968718623] = "United Nations",
    [6764359716] = "United States",
    [6883078718] = "United States Virgin Islands",
    [6883078736] = "Uruguay",
    [71709968048242] = "Utah",
    [6763818309] = "Uzbekistan",
    [124794135753538] = "Vaduz",
    [93233973618404] = "Valencia",
    [139628410851602] = "Vancouver",
    [6883078745] = "Vanuatu",
    [6883078805] = "Vatican City",
    [81011188602984] = "Veneto",
    [6883078740] = "Venezuela",
    [134219618264026] = "Vermont",
    [99671113914524] = "Victoria",
    [132659754573961] = "Vienna",
    [75973907] = "Vietnam",
    [127295720077651] = "Vilnius",
    [116373579367812] = "Wake Island",
    [74837877289253] = "Wales",
    [6883078702] = "Wallis and Futuna",
    [77078292091614] = "Wallonia",
    [131846198464421] = "Warsaw",
    [87432415094529] = "Warwickshire",
    [121897051361855] = "Washington",
    [127289079086775] = "Washington DC",
    [86775567490170] = "West Kalimantan",
    [86068019598880] = "West Virginia",
    [75836115074045] = "Western Australia",
    [6882819921] = "Western Sahara",
    [77958759069108] = "Westmorland",
    [97288792209930] = "Weyburn",
    [79694762721662] = "Wiltshire",
    [93395628983710] = "Winnipeg",
    [93679955980023] = "Wisconsin",
    [91392366553634] = "Worcestershire",
    [86709422090407] = "Wreay",
    [99453715377867] = "Wroxton",
    [128345599377942] = "Wyoming",
    [125637272892544] = "Xanthi",
    [117145535657990] = "Yakutsk",
    [139454924986807] = "Yangon",
    [122632663788593] = "Yasothon",
    [6763809612] = "Yemen",
    [98636879137694] = "Yucatan",
    [135723705922652] = "Yukon",
    [82596604502753] = "Zagreb",
    [6883078721] = "Zambia",
    [139190464294146] = "Zheleznogorsk",
    [6883078720] = "Zimbabwe",
    [90755945294340] = "Zulia",
    [135462774971129] = "Zurich",
}


-- Echelon OS | Trivia Country Assistant
-- Start/Stop controls, adjustable polling delay, draggable glass-style GUI.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local TextChatService = game:GetService("TextChatService")

local player = Players.LocalPlayer
local running = false
local destroyed = false
local lastId = nil
local globalConnections = {}
local delay = 1 -- seconds; adjustable from 1 to 20

local function sendChat(msg)
    pcall(function()
        TextChatService.TextChannels.RBXGeneral:SendAsync(msg)
    end)
end

local function getGuiParent()
    if typeof(gethui) == "function" then
        local ok, result = pcall(gethui)
        if ok and result then return result end
    end
    local ok, coreGui = pcall(function()
        return game:GetService("CoreGui")
    end)
    if ok and coreGui then return coreGui end
    return player:WaitForChild("PlayerGui")
end

local gui = Instance.new("ScreenGui")
gui.Name = "EchelonOS_Trivia"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = getGuiParent()

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(290, 200)
main.Position = UDim2.new(0.5, -145, 0.5, -100)
main.BackgroundColor3 = Color3.fromRGB(13, 15, 21)
main.BackgroundTransparency = 0.13
main.BorderSizePixel = 0
main.ClipsDescendants = true
main.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 14)
corner.Parent = main

local outline = Instance.new("UIStroke")
outline.Thickness = 1.25
outline.Transparency = 0.2
outline.Color = Color3.fromRGB(105, 125, 170)
outline.Parent = main

local panelGradient = Instance.new("UIGradient")
panelGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 30, 46)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(13, 15, 22)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(27, 19, 39))
})
panelGradient.Rotation = 25
panelGradient.Parent = main

local topGlow = Instance.new("Frame")
topGlow.Size = UDim2.new(1, 0, 0, 3)
topGlow.BackgroundColor3 = Color3.fromRGB(120, 150, 255)
topGlow.BorderSizePixel = 0
topGlow.Parent = main
local glowGradient = Instance.new("UIGradient")
glowGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(80, 220, 255)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(150, 105, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(80, 220, 255))
})
glowGradient.Parent = topGlow

local function make(className, props, parent)
    local obj = Instance.new(className)
    for k, v in pairs(props) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local title = make("TextLabel", {
    Name = "Title", BackgroundTransparency = 1,
    Position = UDim2.fromOffset(15, 9), Size = UDim2.new(1, -65, 0, 23),
    Font = Enum.Font.GothamBold, Text = "ECHELON OS",
    TextColor3 = Color3.fromRGB(235, 241, 255), TextSize = 16,
    TextXAlignment = Enum.TextXAlignment.Left
}, main)
local titleGradient = make("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(95, 225, 255)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(185, 145, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(110, 190, 255))
    })
}, title)

local subtitle = make("TextLabel", {
    BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 32),
    Size = UDim2.new(1, -32, 0, 14), Font = Enum.Font.Gotham,
    Text = "TRIVIA COUNTRY  /  AUTOMATION", TextColor3 = Color3.fromRGB(137, 149, 175),
    TextSize = 7, TextXAlignment = Enum.TextXAlignment.Left
}, main)

local close = make("TextButton", {
    Name = "Close", Position = UDim2.new(1, -33, 0, 9),
    Size = UDim2.fromOffset(22, 22), BackgroundColor3 = Color3.fromRGB(55, 32, 43),
    BackgroundTransparency = 0.12, BorderSizePixel = 0, Text = "×",
    TextColor3 = Color3.fromRGB(255, 145, 160), Font = Enum.Font.GothamBold,
    TextSize = 19, AutoButtonColor = false
}, main)
make("UICorner", {CornerRadius = UDim.new(0, 7)}, close)

local divider = make("Frame", {
    Position = UDim2.fromOffset(15, 54), Size = UDim2.new(1, -30, 0, 1),
    BackgroundColor3 = Color3.fromRGB(90, 105, 135), BackgroundTransparency = 0.65,
    BorderSizePixel = 0
}, main)

local statusDot = make("Frame", {
    Position = UDim2.fromOffset(17, 73), Size = UDim2.fromOffset(7, 7),
    BackgroundColor3 = Color3.fromRGB(235, 170, 90), BorderSizePixel = 0
}, main)
make("UICorner", {CornerRadius = UDim.new(1, 0)}, statusDot)

local status = make("TextLabel", {
    BackgroundTransparency = 1, Position = UDim2.fromOffset(30, 67),
    Size = UDim2.new(1, -120, 0, 18), Font = Enum.Font.GothamMedium,
    Text = "STATUS  •  STOPPED", TextColor3 = Color3.fromRGB(185, 192, 210),
    TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left
}, main)

-- One compact ON/OFF toggle instead of separate Start and Stop buttons.
local toggle = make("TextButton", {
    Name = "RunToggle", Position = UDim2.new(1, -83, 0, 65),
    Size = UDim2.fromOffset(66, 27), BackgroundColor3 = Color3.fromRGB(65, 70, 86),
    BackgroundTransparency = 0.08, BorderSizePixel = 0, Text = "OFF",
    TextColor3 = Color3.fromRGB(220, 225, 238), Font = Enum.Font.GothamBold,
    TextSize = 10, AutoButtonColor = false
}, main)
make("UICorner", {CornerRadius = UDim.new(1, 0)}, toggle)
local toggleStroke = make("UIStroke", {
    Color = Color3.fromRGB(120, 130, 155), Transparency = 0.5, Thickness = 1
}, toggle)

local delayTitle = make("TextLabel", {
    BackgroundTransparency = 1, Position = UDim2.fromOffset(17, 112),
    Size = UDim2.fromOffset(170, 17), Font = Enum.Font.GothamMedium,
    Text = "POLLING DELAY", TextColor3 = Color3.fromRGB(185, 194, 215),
    TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left
}, main)

local delayValue = make("TextLabel", {
    BackgroundTransparency = 1, Position = UDim2.new(1, -65, 0, 111),
    Size = UDim2.fromOffset(48, 18), Font = Enum.Font.GothamBold,
    Text = "1s", TextColor3 = Color3.fromRGB(130, 205, 255),
    TextSize = 10, TextXAlignment = Enum.TextXAlignment.Right
}, main)

local sliderTrack = make("Frame", {
    Position = UDim2.fromOffset(17, 140), Size = UDim2.new(1, -34, 0, 6),
    BackgroundColor3 = Color3.fromRGB(48, 55, 73), BorderSizePixel = 0
}, main)
make("UICorner", {CornerRadius = UDim.new(1, 0)}, sliderTrack)

local sliderFill = make("Frame", {
    Size = UDim2.new((delay - 1) / 19, 0, 1, 0),
    BackgroundColor3 = Color3.fromRGB(105, 190, 255), BorderSizePixel = 0
}, sliderTrack)
make("UICorner", {CornerRadius = UDim.new(1, 0)}, sliderFill)

local sliderKnob = make("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new((delay - 1) / 19, 0, 0.5, 0),
    Size = UDim2.fromOffset(13, 13), BackgroundColor3 = Color3.fromRGB(235, 245, 255),
    BorderSizePixel = 0
}, sliderTrack)
make("UICorner", {CornerRadius = UDim.new(1, 0)}, sliderKnob)
make("UIStroke", {Color = Color3.fromRGB(100, 185, 255), Thickness = 2}, sliderKnob)

local footer = make("TextLabel", {
    BackgroundTransparency = 1, Position = UDim2.fromOffset(17, 169),
    Size = UDim2.new(1, -34, 0, 14), Font = Enum.Font.Gotham,
    Text = "UNKNOWN IDS ARE IGNORED", TextColor3 = Color3.fromRGB(105, 117, 143),
    TextSize = 8, TextXAlignment = Enum.TextXAlignment.Left
}, main)

local function setRunning(value)
    if destroyed then return end
    running = value
    if running then
        status.Text = "STATUS  •  RUNNING"
        status.TextColor3 = Color3.fromRGB(125, 235, 190)
        statusDot.BackgroundColor3 = Color3.fromRGB(85, 220, 155)
        toggle.Text = "ON"
        toggle.BackgroundColor3 = Color3.fromRGB(35, 125, 94)
        toggle.TextColor3 = Color3.fromRGB(240, 255, 248)
        toggleStroke.Color = Color3.fromRGB(100, 235, 180)
    else
        status.Text = "STATUS  •  STOPPED"
        status.TextColor3 = Color3.fromRGB(185, 192, 210)
        statusDot.BackgroundColor3 = Color3.fromRGB(235, 170, 90)
        toggle.Text = "OFF"
        toggle.BackgroundColor3 = Color3.fromRGB(65, 70, 86)
        toggle.TextColor3 = Color3.fromRGB(220, 225, 238)
        toggleStroke.Color = Color3.fromRGB(120, 130, 155)
    end
    TweenService:Create(toggle, TweenInfo.new(0.15, Enum.EasingStyle.Quad), {
        BackgroundTransparency = running and 0 or 0.08
    }):Play()
end

toggle.MouseButton1Click:Connect(function()
    setRunning(not running)
end)

local draggingSlider = false
local function updateSlider(inputX)
    local width = sliderTrack.AbsoluteSize.X
    if width <= 0 then return end
    local alpha = math.clamp((inputX - sliderTrack.AbsolutePosition.X) / width, 0, 1)
    delay = math.floor(1 + alpha * 19 + 0.5)
    sliderFill.Size = UDim2.new(alpha, 0, 1, 0)
    sliderKnob.Position = UDim2.new(alpha, 0, 0.5, 0)
    delayValue.Text = string.format("%ds", delay)
end

sliderTrack.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        draggingSlider = true
        updateSlider(input.Position.X)
    end
end)
table.insert(globalConnections, UserInputService.InputChanged:Connect(function(input)
    if draggingSlider and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
        updateSlider(input.Position.X)
    end
end))
table.insert(globalConnections, UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        draggingSlider = false
    end
end))

-- Drag the window from its header area.
local dragging, dragStart, startPosition = false, nil, nil
local dragArea = {title, subtitle, divider, topGlow}
for _, item in ipairs(dragArea) do
    item.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPosition = main.Position
        end
    end)
end
table.insert(globalConnections, UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
    end
end))
table.insert(globalConnections, UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end))

local function shutdown()
    if destroyed then return end
    destroyed = true
    running = false
    for _, connection in ipairs(globalConnections) do
        pcall(function() connection:Disconnect() end)
    end
    table.clear(globalConnections)
    local tween = TweenService:Create(main, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
        BackgroundTransparency = 1, Size = UDim2.fromOffset(270, 185)
    })
    tween:Play()
    tween.Completed:Connect(function()
        if gui then gui:Destroy() end
    end)
end
close.MouseButton1Click:Connect(shutdown)

-- Subtle animated gradient motion.
task.spawn(function()
    while not destroyed do
        local t = TweenService:Create(glowGradient, TweenInfo.new(3, Enum.EasingStyle.Linear), {
            Rotation = 180
        })
        t:Play()
        t.Completed:Wait()
        if destroyed then break end
        glowGradient.Rotation = 0
    end
end)
task.spawn(function()
    while not destroyed do
        local t = TweenService:Create(titleGradient, TweenInfo.new(2.8, Enum.EasingStyle.Linear), {
            Rotation = 360
        })
        t:Play()
        t.Completed:Wait()
        if destroyed then break end
        titleGradient.Rotation = 0
    end
end)

-- Main worker: Stop pauses detection; closing the X ends every worker and removes the GUI.
task.spawn(function()
    while not destroyed do
        if running then
            local success, result = pcall(function()
                local label = workspace.Trivia.Trivia.Sign.SurfaceGui.Country
                local imageId

                if label:IsA("ImageLabel") or label:IsA("ImageButton") then
                    imageId = tonumber(label.Image:match("%d+"))
                elseif label:IsA("TextLabel") then
                    imageId = tonumber(label.Text:match("%d+"))
                end

                if imageId and imageId ~= lastId then
                    lastId = imageId
                    local country = idToCountry[imageId]
                    if country then
                        print("[Trivia] Country: " .. country)
                        sendChat(country)
                    end
                end
            end)

            if not success then
                warn("[Trivia Error] " .. tostring(result))
            end
            task.wait(delay)
        else
            task.wait(0.1)
        end
    end
end)
