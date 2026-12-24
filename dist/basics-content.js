const BASICS = [
{id:'numbers',label:'Numbers',intro:'Start with 0–20, then learn the tens. Say each number aloud and listen as often as you need.',tip:'From 21 to 99, German usually says the ones first: 21 is ein-und-zwanzig (“one and twenty”).',groups:[
{title:'0–10',rows:[['null','0'],['eins','1'],['zwei','2'],['drei','3'],['vier','4'],['fünf','5'],['sechs','6'],['sieben','7'],['acht','8'],['neun','9'],['zehn','10']]},
{title:'11–20',rows:[['elf','11'],['zwölf','12'],['dreizehn','13'],['vierzehn','14'],['fünfzehn','15'],['sechzehn','16'],['siebzehn','17'],['achtzehn','18'],['neunzehn','19'],['zwanzig','20']]},
{title:'The tens & beyond',rows:[['dreißig','30'],['vierzig','40'],['fünfzig','50'],['sechzig','60'],['siebzig','70'],['achtzig','80'],['neunzig','90'],['hundert','100'],['tausend','1,000']]},
{title:'Putting numbers together',rows:[['einundzwanzig','21'],['zweiunddreißig','32'],['fünfundvierzig','45'],['fünf Euro zwanzig','€5.20']]}],quiz:[
{q:'What is 17 in German?',options:['siebzehn','siebzig','sechzehn'],answer:0,explain:'Siebzehn is 17; siebzig is 70.'},
{q:'What number is zweiunddreißig?',options:['23','32','30'],answer:1,explain:'Zwei-und-dreißig is two-and-thirty: 32.'}]},
{id:'time',label:'Telling time',intro:'First learn the hour, then the expressions for past, half past and before the next hour.',tip:'Important: halb acht is 7:30 — halfway to eight. Viertel vor acht is 7:45.',groups:[
{title:'Ask and answer',rows:[['Wie spät ist es?','What time is it?'],['Wie viel Uhr ist es?','What time is it?'],['Es ist sieben Uhr.','It is 7:00.'],['um sieben Uhr','at 7:00'],['von neun bis zehn Uhr','from 9:00 to 10:00']]},
{title:'Read a clock',rows:[['Viertel nach sieben','7:15'],['halb acht','7:30'],['Viertel vor acht','7:45'],['acht Uhr','8:00'],['vierzehn Uhr','14:00 / 2 p.m.']]},
{title:'Parts of the day',rows:[['der Morgen','morning'],['der Vormittag','late morning'],['der Mittag','midday'],['der Nachmittag','afternoon'],['der Abend','evening'],['die Nacht','night'],['morgens','in the mornings']]}],quiz:[
{q:'What time is halb acht?',options:['8:30','7:30','7:15'],answer:1,explain:'Halb acht means halfway to eight: 7:30.'},
{q:'Choose: The course starts at nine — Der Kurs beginnt ___ neun Uhr.',options:['am','um','im'],answer:1,explain:'Use um with a specific clock time.'}]},
{id:'calendar',label:'Days & dates',intro:'Days and months are nouns, so their names start with capital letters.',tip:'Use am with a day (am Montag), and im with a month (im Mai).',groups:[
{title:'Days of the week',rows:[['Montag','Monday'],['Dienstag','Tuesday'],['Mittwoch','Wednesday'],['Donnerstag','Thursday'],['Freitag','Friday'],['Samstag / Sonnabend','Saturday'],['Sonntag','Sunday']]},
{title:'Months · January–June',rows:[['Januar','January'],['Februar','February'],['März','March'],['April','April'],['Mai','May'],['Juni','June']]},
{title:'Months · July–December',rows:[['Juli','July'],['August','August'],['September','September'],['Oktober','October'],['November','November'],['Dezember','December']]},
{title:'Useful time words',rows:[['heute','today'],['morgen','tomorrow'],['gestern','yesterday'],['die Woche','week'],['das Wochenende','weekend'],['das Jahr','year'],['am Montag','on Monday'],['im Mai','in May']]}],quiz:[
{q:'How do you say “on Monday”?',options:['um Montag','am Montag','im Montag'],answer:1,explain:'Use am with days: am Montag.'},
{q:'What does morgen mean?',options:['yesterday','today','tomorrow'],answer:2,explain:'Lowercase morgen means tomorrow; der Morgen is the morning.'}]},
{id:'place',label:'In, on & off',intro:'Small English words can have different German translations depending on the situation. Learn them in a phrase.',tip:'“On the table” is auf dem Tisch, but “the light is on” is Das Licht ist an. Off for a light is aus.',groups:[
{title:'Where is it?',rows:[['auf dem Tisch','on the table'],['im Zimmer','in the room'],['unter dem Tisch','under the table'],['neben dem Bett','next to the bed'],['vor dem Haus','in front of the house'],['hinter dem Haus','behind the house']]},
{title:'Direction & position',rows:[['links','left'],['rechts','right'],['geradeaus','straight ahead'],['hier','here'],['dort / da','there'],['hinein','into / inwards'],['heraus','out / outwards']]},
{title:'On, off, of & from',rows:[['Das Licht ist an.','The light is on.'],['Das Licht ist aus.','The light is off.'],['ein Foto von meiner Familie','a photo of my family'],['Ich komme aus Indien.','I come from India.'],['von neun bis zehn Uhr','from 9:00 to 10:00'],['mit dem Bus','by bus / with the bus']]}],quiz:[
{q:'The light is off. Choose the correct sentence.',options:['Das Licht ist aus.','Das Licht ist an.','Das Licht ist auf.'],answer:0,explain:'For a light that is switched off, use aus.'},
{q:'What does auf dem Tisch mean?',options:['under the table','on the table','behind the table'],answer:1,explain:'Auf dem Tisch means on the table.'}]},
{id:'words',label:'Little words',intro:'These small words appear everywhere in beginner lessons and exams.',tip:'Der, die and das are introduced in A1. Articles can change with cases: practise the first changes in A1, then build on them in A2.',groups:[
{title:'Articles & answers',rows:[['der / die / das','the (different noun genders)'],['ein / eine','a or an'],['ja / nein','yes / no'],['nicht','not'],['kein / keine','no / not a'],['bitte / danke','please / thank you']]},
{title:'People words',rows:[['ich','I'],['du','you (informal, one person)'],['er / sie / es','he / she / it'],['wir','we'],['ihr','you (informal, plural)'],['sie / Sie','they / you (formal)']]},
{title:'Question words',rows:[['wer?','who?'],['was?','what?'],['wo? / wohin?','where? / where to?'],['wann?','when?'],['warum?','why?'],['wie?','how?'],['wie viel?','how much?'],['wie alt?','how old?']]},
{title:'Connect your ideas',rows:[['und','and'],['oder','or'],['aber','but'],['weil','because'],['für','for'],['mit','with'],['ohne','without'],['von','from / of, depending on context']]}],quiz:[
{q:'At which level do der, die and das first appear?',options:['A1','Only A2','Only B1'],answer:0,explain:'Basic noun articles start in A1; case changes are developed over A1 and A2.'},
{q:'Which question word means “where”?',options:['wann','wo','warum'],answer:1,explain:'Wo means where; wohin means where to.'}]},
{id:'phrases',label:'First phrases',intro:'Practise these short sentences out loud. Replace the names or places with your own information.',tip:'Du is informal. Use the capitalised Sie for formal “you”, for example with a stranger or an examiner.',groups:[
{title:'Greetings & introductions',rows:[['Hallo!','Hello!'],['Guten Morgen!','Good morning!'],['Auf Wiedersehen!','Goodbye!'],['Ich heiße Anna.','My name is Anna.'],['Ich komme aus Indien.','I come from India.'],['Ich wohne in Berlin.','I live in Berlin.'],['Wie heißen Sie?','What is your name? (formal)']]},
{title:'When you need help',rows:[['Entschuldigung.','Excuse me / sorry.'],['Ich verstehe nicht.','I do not understand.'],['Bitte sprechen Sie langsam.','Please speak slowly.'],['Können Sie das bitte wiederholen?','Could you please repeat that?'],['Wie sagt man das auf Deutsch?','How do you say that in German?']]},
{title:'Out and about',rows:[['Einen Kaffee, bitte.','A coffee, please.'],['Wie viel kostet das?','How much does that cost?'],['Wo ist die Toilette?','Where is the toilet?'],['Ich brauche Hilfe.','I need help.'],['Vielen Dank!','Thank you very much!']]}],quiz:[
{q:'What can you say when you do not understand?',options:['Ich verstehe nicht.','Ich wohne hier.','Ich heiße Anna.'],answer:0,explain:'Ich verstehe nicht means “I do not understand”.'},
{q:'Which phrase politely asks someone to speak slowly?',options:['Bitte sprechen Sie langsam.','Wie viel kostet das?','Wo ist die Toilette?'],answer:0,explain:'Bitte sprechen Sie langsam means “Please speak slowly”.'}]}
];
