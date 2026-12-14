extends Control

signal act_one_started
signal symbiote_patrol_started
signal venom_bugle_story_finished
signal act_two_story_finished
signal developer_session_cancelled
signal act_three_story_finished
signal act_three_boss_requested
signal act_four_story_finished
signal act_four_boss_requested
signal act_five_story_finished
signal act_five_boss_requested
signal act_five_choice_recorded(choice: String)
signal vibro_emitter_collected
signal act_six_story_finished

enum Stage {
	PLAZA, SWING_AWAY, PETER_ROOFTOP, RETURN_TO_OSCORP, LOBBY, OFFICE, LAB,
	EVENING, NIGHT_ENTRY, STEALTH, TANK_BREAK, PANIC, ESCAPE, ACT_ONE,
	NIGHT_FLIGHT_HOME, HOME_WINDOW, HOME_ROOM, BEDTIME, MORNING_FLIGHT,
	SCHOOL_ENTRY, SCHOOL_CORRIDOR, FLASH_CONFRONTATION, FLASH_DODGE,
	FLASH_PROMPT, FLASH_HIT, FLASH_REACTION, SCHOOL_AFTER_FLASH,
	SCHOOL_DISMISSAL, ROOFTOP_SUIT, BLACK_SUIT_REVEAL, PATROL_START,
	VENOM_LAST_STAND, VENOM_PROMPT, VENOM_KILL, VENOM_REALIZATION,
	BUGLE_ENTRY, BUGLE_SCENE, BUGLE_EXIT,
	ACT_TWO_HOME, ACT_TWO_EDDIE, ACT_TWO_HARRY, ACT_TWO_CHURCH,
	ACT_TWO_BELL_PROMPT, ACT_TWO_BELL_RING, ACT_TWO_SYMBIOTE_ESCAPE,
	ACT_TWO_VENOM_BIRTH, ACT_TWO_CARD,
	ACT_THREE_HUNT, ACT_THREE_AMBUSH, ACT_THREE_STANDOFF, ACT_THREE_CARD,
	ACT_THREE_TRAIL, ACT_THREE_CHASE, ACT_THREE_TRAIL_END,
	ACT_THREE_HARBOR_INTRO, ACT_THREE_BOSS_GATE, ACT_THREE_AFTER_HARBOR, ACT_THREE_SEGMENT_DONE,
	ACT_FOUR_BRIEFING, ACT_FOUR_SCAN, ACT_FOUR_EDDIE, ACT_FOUR_FACILITY,
	ACT_FOUR_STEALTH, ACT_FOUR_AEGIS, ACT_FOUR_ARCHIVE, ACT_FOUR_VENOM_GATE,
	ACT_FOUR_AFTER_BOSS, ACT_FOUR_CARD,
	ACT_FIVE_PATROL, ACT_FIVE_RAIDS, ACT_FIVE_INVESTIGATION, ACT_FIVE_MEETING,
	ACT_FIVE_MISTAKE, ACT_FIVE_PREPARATION, ACT_FIVE_SHOCKER_GATE,
	ACT_FIVE_AFTER_BOSS, ACT_FIVE_EPILOGUE, ACT_FIVE_CARD
}

const STAGE_STEALTH := Stage.STEALTH
const STAGE_TANK_BREAK := Stage.TANK_BREAK
const STAGE_ACT_ONE := Stage.ACT_ONE
const VIEW_SIZE := Vector2(1280.0, 720.0)
const INK := Color(0.002, 0.006, 0.016)
const DEBUG_STAGE_LABELS := [
	"01 · Площадь Oscorp",
	"02 · Полёт с площади",
	"03 · Крыша / переодевание",
	"04 · Обратный полёт в Oscorp",
	"05 · Холл Oscorp",
	"06 · Кабинет Нормана",
	"07 · Лаборатория",
	"08 · Уход из Oscorp",
	"09 · Ночное проникновение",
	"10 · Стелс со сканером",
	"11 · Разбитый резервуар",
	"12 · Первое заражение",
	"13 · Побег из лаборатории",
	"14 · Карточка акта I",
	"15 · Ночной полёт домой",
	"16 · Окно квартиры",
	"17 · Питер дома",
	"18 · Питер ложится спать",
	"19 · Утренний полёт",
	"20 · Вход в школу",
	"21 · Школьный коридор (управление)",
	"22 · Разговор с Флэшем",
	"23 · Уклонение паучьим чутьём",
	"24 · Команда «УДАРЬ ЕГО!»",
	"25 · Удар по Флэшу",
	"26 · Реакция учеников",
	"27 · После драки в школе",
	"28 · Конец учебного дня",
	"29 · Крыша / новый костюм",
	"30 · Раскрытие чёрного костюма",
	"31 · Начало симбиотического патруля",
	"32 · Последний бандит / голос Венома",
	"33 · Приказ «УБЕЙ ЕГО!»",
	"34 · Первый смертельный удар",
	"35 · Осознание Питера",
	"36 · Вход в Daily Bugle",
	"37 · Джеймсон и Эдди Брок",
	"38 · Питер покидает редакцию",
	"39 · После Bugle / квартира Питера",
	"40 · Эдди начинает расследование",
	"41 · Гарри замечает перемены",
	"42 · Старая церковь / решение Питера",
	"43 · Ударить в колокол",
	"44 · Симбиот сопротивляется",
	"45 · Симбиот покидает Питера",
	"46 · Эдди и новый хозяин",
	"47 · Карточка Акта II",
	"48 · Первая встреча с Веномом",
	"49 · Засада / уклонение",
	"50 · Питер против Венома",
	"51 · Карточка Акта III",
	"52 · Радиосвязь с Гарри",
	"53 · Погоня по крышам",
	"54 · След в порту",
	"55 · Порт / засада Венома",
	"56 · Начало боя с Веномом",
	"57 · После столкновения",
	"58 · Возвращение в город",
	"59 · Эхо / крыша после Ред-Хука",
	"60 · Сканирование сигнала ECHO",
	"61 · Эдди и голос внутри",
	"62 · Закрытое крыло Oscorp",
	"63 · Стелс / акустические излучатели",
	"64 · AEGIS-7 / система сдерживания",
	"65 · Архив проекта ECHO",
	"66 · Веном в резонаторной",
	"67 · После второго столкновения",
	"68 · Карточка Акта IV",
	"69 · Возвращение / ночной патруль",
	"70 · Вибрационные нападения",
	"71 · Расследование / след оружия",
	"72 · Первая встреча с Шокером",
	"73 · Ошибка Питера",
	"74 · Подготовка к финалу",
	"75 · Подстанция 9 / Шокер",
	"76 · После схватки с Шокером",
	"77 · Эпилог / заголовок Bugle",
	"78 · Карточка Акта V"
]

const DEBUG_STAGE_ORDER := [
	Stage.PLAZA,
	Stage.SWING_AWAY,
	Stage.PETER_ROOFTOP,
	Stage.RETURN_TO_OSCORP,
	Stage.LOBBY,
	Stage.OFFICE,
	Stage.LAB,
	Stage.EVENING,
	Stage.NIGHT_ENTRY,
	Stage.STEALTH,
	Stage.TANK_BREAK,
	Stage.PANIC,
	Stage.ESCAPE,
	Stage.ACT_ONE,
	Stage.NIGHT_FLIGHT_HOME,
	Stage.HOME_WINDOW,
	Stage.HOME_ROOM,
	Stage.BEDTIME,
	Stage.MORNING_FLIGHT,
	Stage.SCHOOL_ENTRY,
	Stage.SCHOOL_CORRIDOR,
	Stage.FLASH_CONFRONTATION,
	Stage.FLASH_DODGE,
	Stage.FLASH_PROMPT,
	Stage.FLASH_HIT,
	Stage.FLASH_REACTION,
	Stage.SCHOOL_AFTER_FLASH,
	Stage.SCHOOL_DISMISSAL,
	Stage.ROOFTOP_SUIT,
	Stage.BLACK_SUIT_REVEAL,
	Stage.PATROL_START,
	Stage.VENOM_LAST_STAND,
	Stage.VENOM_PROMPT,
	Stage.VENOM_KILL,
	Stage.VENOM_REALIZATION,
	Stage.BUGLE_ENTRY,
	Stage.BUGLE_SCENE,
	Stage.BUGLE_EXIT,
	Stage.ACT_TWO_HOME,
	Stage.ACT_TWO_EDDIE,
	Stage.ACT_TWO_HARRY,
	Stage.ACT_TWO_CHURCH,
	Stage.ACT_TWO_BELL_PROMPT,
	Stage.ACT_TWO_BELL_RING,
	Stage.ACT_TWO_SYMBIOTE_ESCAPE,
	Stage.ACT_TWO_VENOM_BIRTH,
	Stage.ACT_TWO_CARD,
	Stage.ACT_THREE_HUNT,
	Stage.ACT_THREE_AMBUSH,
	Stage.ACT_THREE_STANDOFF,
	Stage.ACT_THREE_CARD,
	Stage.ACT_THREE_TRAIL,
	Stage.ACT_THREE_CHASE,
	Stage.ACT_THREE_TRAIL_END,
	Stage.ACT_THREE_HARBOR_INTRO,
	Stage.ACT_THREE_BOSS_GATE,
	Stage.ACT_THREE_AFTER_HARBOR,
	Stage.ACT_THREE_SEGMENT_DONE,
	Stage.ACT_FOUR_BRIEFING,
	Stage.ACT_FOUR_SCAN,
	Stage.ACT_FOUR_EDDIE,
	Stage.ACT_FOUR_FACILITY,
	Stage.ACT_FOUR_STEALTH,
	Stage.ACT_FOUR_AEGIS,
	Stage.ACT_FOUR_ARCHIVE,
	Stage.ACT_FOUR_VENOM_GATE,
	Stage.ACT_FOUR_AFTER_BOSS,
	Stage.ACT_FOUR_CARD,
	Stage.ACT_FIVE_PATROL,
	Stage.ACT_FIVE_RAIDS,
	Stage.ACT_FIVE_INVESTIGATION,
	Stage.ACT_FIVE_MEETING,
	Stage.ACT_FIVE_MISTAKE,
	Stage.ACT_FIVE_PREPARATION,
	Stage.ACT_FIVE_SHOCKER_GATE,
	Stage.ACT_FIVE_AFTER_BOSS,
	Stage.ACT_FIVE_EPILOGUE,
	Stage.ACT_FIVE_CARD
]

const PLAZA_LINES := [
	{"speaker":"НОРМАН ОСБОРН","text":"Человек-паук. От имени Oscorp — спасибо. Октавиус угрожал моим сотрудникам и всему зданию. Вы остановили его."},
	{"speaker":"ГАРРИ ОСБОРН","text":"И, если честно, спасли нам всем очень длинную ночь. Служба безопасности уже проверяет крышу."},
	{"speaker":"НОРМАН ОСБОРН","text":"Гарри прав. Я обязан вам. Oscorp не забудет, что вы сделали сегодня."},
	{"speaker":"ЧЕЛОВЕК-ПАУК","text":"Главное, чтобы в следующий раз ваши учёные не пытались захватить Нью-Йорк до обеда."},
	{"speaker":"ГАРРИ ОСБОРН","text":"Я говорил ему, что лаборатории нужен замок покрепче."},
	{"speaker":"НОРМАН ОСБОРН","text":"Берегите себя. И ещё раз — спасибо."},
	{"speaker":"ЧЕЛОВЕК-ПАУК","text":"Всегда пожалуйста. А теперь мне пора. Город не спасёт себя сам."}
]
const LOBBY_LINES := [
	{"speaker":"СЕКРЕТАРЬ OSCORP","text":"Мистер Паркер? Мистер Осборн ожидает вас. Лифт уже вызван."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Спасибо. Надеюсь, я не опоздал."}
]
const OFFICE_LINES := [
	{"speaker":"ГАРРИ ОСБОРН","text":"Ты обещал, что больше не будешь показывать образец посторонним."},
	{"speaker":"НОРМАН ОСБОРН","text":"Питер не посторонний. И после сегодняшнего дня я доверяю ему больше, чем половине совета директоров."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Эм... я вовремя?"},
	{"speaker":"НОРМАН ОСБОРН","text":"Питер! Рад, что ты пришёл. Гарри, мы продолжим позже."},
	{"speaker":"ГАРРИ ОСБОРН","text":"Конечно. Увидимся, Питер. И удачи с папиными сюрпризами."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Звучит так, будто мне стоит насторожиться."},
	{"speaker":"НОРМАН ОСБОРН","text":"Ничего опасного. Я хочу показать тебе одну находку. Пойдём, это в исследовательском блоке."}
]
const LAB_LINES := [
	{"speaker":"НОРМАН ОСБОРН","text":"Образец доставили вместе с обломками исследовательского модуля. Мы до сих пор не знаем, откуда он взялся."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Это похоже на нефть... только она движется против силы тяжести."},
	{"speaker":"НОРМАН ОСБОРН","text":"Он реагирует на тепло, звук и электрические импульсы. Иногда датчики фиксируют ответ ещё до того, как мы включаем стимуляцию."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"То есть он будто понимает, что происходит вокруг?"},
	{"speaker":"НОРМАН ОСБОРН","text":"Именно поэтому резервуар герметичен. Сейчас образец стабилен и никому не угрожает."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Я бы не выпускал его из поля зрения. И точно не стал бы трогать."},
	{"speaker":"НОРМАН ОСБОРН","text":"Согласен. Я хотел услышать мнение человека, который не раз сталкивался с необъяснимым."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Тогда мой совет — не торопитесь с экспериментами."},
	{"speaker":"НОРМАН ОСБОРН","text":"Обещаю. На сегодня всё. Спасибо, Питер."}
]
const NIGHT_LINES := [
	{"speaker":"ЧЕЛОВЕК-ПАУК","text":"01:43. Я знаю, что обещал не трогать образец... но хочу проверить одну вещь."},
	{"speaker":"ЧЕЛОВЕК-ПАУК","text":"Только посмотрю на показания. Никаких прикосновений. Пять минут — и домой."}
]
const PANIC_LINES := [
	{"speaker":"ЧЕЛОВЕК-ПАУК","text":"Нет! Нет-нет-нет... Что происходит?"},
	{"speaker":"ЧЕЛОВЕК-ПАУК","text":"Оно на мне?! Слезь! СЛЕЗЬ!"},
	{"speaker":"НЕИЗВЕСТНЫЙ ГОЛОС","text":"..."}
]

const HOME_LINES := [
	{"speaker":"ЧЕЛОВЕК-ПАУК","text":"Так... что это было?"},
	{"speaker":"ЧЕЛОВЕК-ПАУК","text":"Клянусь, костюм только что двигался сам по себе. Отлично. Теперь у меня галлюцинации."},
	{"speaker":"ЧЕЛОВЕК-ПАУК","text":"Просто устал. Завтра школа. Душ, чистая одежда — и спать. Всё."}
]
const FLASH_LINES := [
	{"speaker":"ФЛЭШ ТОМПСОН","text":"О, смотрите-ка. Паркер решил вылезти из своей лабораторной норы."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Флэш, отстань. Я не в настроении."},
	{"speaker":"ФЛЭШ ТОМПСОН","text":"А то что? Ты даже ответить нормально не можешь. Давай, покажи, на что способен."}
]
const BLACK_SUIT_LINES := [
	{"speaker":"ПИТЕР ПАРКЕР","text":"Что?.. Это мой костюм? Он же был красно-синим."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Он будто живой... Но почему-то мне кажется, что я могу с ним гораздо больше."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Ладно. В городе полно проблем. Разберусь по дороге."}
]
const VENOM_LAST_LINES := [
	{"speaker":"БАНДИТ","text":"П-подожди! Мы уже уходим! Забирай всё, только не трогай меня!"},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Вы напали на людей. Кто-то мог серьёзно пострадать."},
	{"speaker":"ВЕНОМ","text":"Он снова поднимется и сделает это опять. Не отпускай его."}
]
const VENOM_REALIZATION_LINES := [
	{"speaker":"ПИТЕР ПАРКЕР","text":"Нет... Что я натворил? Он ведь уже не мог драться."},
	{"speaker":"ВЕНОМ","text":"Ты сделал то, на что у тебя раньше не хватало смелости."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Я не такой. Я не должен был этого делать."},
	{"speaker":"ВЕНОМ","text":"Но на секунду тебе понравилось, правда?"}
]
const BUGLE_LINES := [
	{"speaker":"ДЖЕЙ ДЖОНА ДЖЕЙМСОН","text":"Паркер! Ты всё-таки вспомнил, где работаешь? У Брока уже готов материал, а ты только входишь."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Я принёс фотографии. Вчера в городе была серьёзная драка."},
	{"speaker":"ЭДДИ БРОК","text":"Мистер Джеймсон, я тоже кое-что принёс. Снимки нового Человека-паука. Он ведёт себя всё агрессивнее."},
	{"speaker":"ДЖЕЙ ДЖОНА ДЖЕЙМСОН","text":"Вот это первая полоса! Брок, отныне ты ведёшь тему Человека-паука. Все материалы — тебе."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Но я давно собирал материалы по нему. Это моя тема."},
	{"speaker":"ДЖЕЙ ДЖОНА ДЖЕЙМСОН","text":"Была твоей. Теперь займись городскими объявлениями и не спорь со мной, Паркер."},
	{"speaker":"ЭДДИ БРОК","text":"Без обид, Пит. Просто я оказался в нужном месте в нужное время."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Да... конечно. Поздравляю, Брок."}
]

const ACT_TWO_HOME_LINES := [
	{"speaker":"ПИТЕР ПАРКЕР","text":"Эдди получил мою тему, город считает меня угрозой, а я до сих пор слышу тот переулок."},
	{"speaker":"ВЕНОМ","text":"Ты спас десятки людей. Один преступник получил то, что заслужил."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Он уже не мог сопротивляться. Я должен был остановиться."},
	{"speaker":"ВЕНОМ","text":"Ты слаб, когда сомневаешься. Мы можем сделать так, чтобы никто больше не посмел причинить тебе боль."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Мы? Это моё тело. И я сам решаю, кем быть."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Завтра поговорю с Гарри. А пока... нужно выйти и хоть кому-то помочь."}
]

const ACT_TWO_EDDIE_LINES := [
	{"speaker":"ЭДДИ БРОК","text":"Эти кадры сделаны в разных районах. Один и тот же чёрный костюм, одна и та же манера двигаться."},
	{"speaker":"РЕДАКТОР","text":"Джеймсон хочет имя, лицо и доказательства. Без сенсаций он не будет ждать вечно."},
	{"speaker":"ЭДДИ БРОК","text":"Я увеличил последний снимок. В отражении витрины видна колокольня старой церкви."},
	{"speaker":"РЕДАКТОР","text":"Ты уверен, что это не просто отражение?"},
	{"speaker":"ЭДДИ БРОК","text":"Он ведёт меня туда. Если Паркер скрывается за этой маской, сегодня я докажу это. Иначе Джеймсон найдёт другого фотографа."}
]

const ACT_TWO_HARRY_LINES := [
	{"speaker":"ГАРРИ ОСБОРН","text":"Питер, ты не отвечаешь на звонки. В редакции говорят, что ты почти не спишь."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Просто навалилось слишком много всего. Я справлюсь."},
	{"speaker":"ГАРРИ ОСБОРН","text":"Я знаю этот взгляд. Так смотрел отец, когда пытался контролировать то, что уже вышло из-под контроля."},
	{"speaker":"ВЕНОМ","text":"Он не понимает, что ты сильнее всех здесь. Не позволяй ему мешать."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Гарри, отойди. Сейчас не время."},
	{"speaker":"ГАРРИ ОСБОРН","text":"Я твой друг, Пит. И я не собираюсь делать вид, что всё нормально."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Тогда поверь мне: мне нужно разобраться с этим самому."}
]

const ACT_TWO_CHURCH_LINES := [
	{"speaker":"ПИТЕР ПАРКЕР","text":"Я проверил записи лаборатории. Симбиот реагировал на акустические импульсы сильнее, чем на электричество."},
	{"speaker":"ВЕНОМ","text":"Не слушай эти звуки. Они причинят нам боль."},
	{"speaker":"ЭДДИ БРОК (ШЁПОТОМ)","text":"Вот ты где, Паркер. Последний кадр привёл меня прямо сюда."},
	{"speaker":"ВЕНОМ","text":"За нами следят. Я чувствую его злость."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Кто здесь? Неважно. Колокол отделит тебя от меня."},
	{"speaker":"ВЕНОМ","text":"Мы — одно целое! Ты не сможешь жить без нас."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Я жил до тебя. И хочу снова быть собой."}
]

const ACT_TWO_VENOM_BIRTH_LINES := [
	{"speaker":"ЭДДИ БРОК","text":"Нет! Отойди! Что ты делаешь?!"},
	{"speaker":"ВЕНОМ","text":"Ты преследовал нас, чтобы вернуть себе имя. Мы чувствуем твою ярость, Брок."},
	{"speaker":"ЭДДИ БРОК","text":"Паркер... из-за него я потерял всё, что строил."},
	{"speaker":"ВЕНОМ","text":"Он бросил нас. Он причинил нам боль. Мы помним его движения, его страх, его силу."},
	{"speaker":"ЭДДИ БРОК","text":"Ты знаешь, кто он. Покажи мне, где его найти."},
	{"speaker":"ВЕНОМ","text":"Мы больше не будем просить. Мы возьмём своё."},
	{"speaker":"ЭДДИ БРОК / ВЕНОМ","text":"МЫ — ВЕНОМ."}
]

const ACT_THREE_HUNT_LINES := [
	{"speaker":"ПИТЕР ПАРКЕР","text":"Этот силуэт... Нет. Симбиот должен был остаться в церкви."},
	{"speaker":"ВЕНОМ","text":"Ты бросил нас, Питер. Но мы нашли того, кто ненавидит тебя так же сильно, как мы."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Эдди Брок... Что ты с ним сделал?"},
	{"speaker":"ЭДДИ БРОК / ВЕНОМ","text":"Мы сами выбрали друг друга. Теперь мы знаем о тебе всё."}
]

const ACT_THREE_STANDOFF_LINES := [
	{"speaker":"ПИТЕР ПАРКЕР","text":"Он быстрее меня... и сильнее. Он знает каждое моё движение."},
	{"speaker":"ВЕНОМ","text":"Мы помним каждую секунду, проведённую на тебе, Питер."},
	{"speaker":"ЭДДИ БРОК","text":"Ты забрал у меня будущее. Теперь посмотрим, как ты справишься без своего чёрного костюма."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Я не позволю тебе причинить вред людям."},
	{"speaker":"ВЕНОМ","text":"Тогда беги. ОХОТА НАЧАЛАСЬ."}
]

const ACT_THREE_TRAIL_LINES := [
	{"speaker":"ПИТЕР ПАРКЕР","text":"Он не просто напал. Он загнал меня туда, где не было выхода. Эдди уже знает, как я двигаюсь."},
	{"speaker":"ГАРРИ ОСБОРН (ПО СВЯЗИ)","text":"Питер, я поднял архив охраны Oscorp. Ночью со склада пропал акустический резонатор и контейнер с экспериментальными усилителями."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"И куда это всё отправили?"},
	{"speaker":"ГАРРИ ОСБОРН","text":"Последний сигнал — грузовой терминал у Красного Крюка. Там камеры ослепли одновременно. Это не похоже на обычную кражу."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Эдди хочет, чтобы я пришёл. Что ж... не дам ему выбрать место и время."}
]

const ACT_THREE_TRAIL_END_LINES := [
	{"speaker":"ПИТЕР ПАРКЕР","text":"След ведёт в порт. Он забрал не просто оборудование — он хочет усилить то, что симбиот помнит обо мне."},
	{"speaker":"ГАРРИ ОСБОРН (ПО СВЯЗИ)","text":"Не лезь туда один. Я уже вызвал охрану."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Пока они доедут, Веном успеет исчезнуть. Я проверю терминал и выйду на связь."}
]

const ACT_THREE_HARBOR_LINES := [
	{"speaker":"ПИТЕР ПАРКЕР","text":"Гарри, я на месте. Здесь пусто. Слишком пусто."},
	{"speaker":"ГАРРИ ОСБОРН (ПО СВЯЗИ)","text":"Не подходи к резонатору! Его переделали — он может перегрузить акустические датчики."},
	{"speaker":"ЭДДИ БРОК","text":"Ты всё-таки пришёл, Паркер. Я знал, что ты не бросишь людей, даже если это ловушка."},
	{"speaker":"ВЕНОМ","text":"Теперь посмотрим, как долго ты продержишься без нас."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Эдди, послушай. Он использует тебя. Это не месть — это голод."},
	{"speaker":"ЭДДИ БРОК / ВЕНОМ","text":"Хватит говорить. ПОПРОБУЙ ОСТАНОВИТЬ НАС!"}
]

const ACT_THREE_AFTER_HARBOR_LINES := [
	{"speaker":"ПИТЕР ПАРКЕР","text":"Он ушёл... Я даже не смог его удержать."},
	{"speaker":"ГАРРИ ОСБОРН (ПО СВЯЗИ)","text":"Ты выжил. Это уже кое-что. Резонатор записал реакцию симбиота на частоты — я сохраню данные."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"В следующий раз он не будет решать, где и когда мы встретимся."},
	{"speaker":"ГАРРИ ОСБОРН","text":"Питер... будь осторожен. В архиве отца есть ещё кое-что. И я не уверен, что тебе понравится."}
]

const ACT_FOUR_BRIEFING_LINES := [
	{"speaker":"ПИТЕР ПАРКЕР","text":"Ты сказал, что нашёл что-то в архиве Нормана. Надеюсь, это не ещё одна лаборатория с живой угрозой внутри."},
	{"speaker":"ГАРРИ ОСБОРН","text":"Я проверил запись резонатора. В ней есть второй сигнал — короткая последовательность импульсов, которая повторялась до того, как симбиот попал к нам."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"До того, как образец оказался в Oscorp?"},
	{"speaker":"ГАРРИ ОСБОРН","text":"Да. Система пометила её как ECHO. Я нашёл старый адрес исследовательского крыла, которое официально закрыли несколько лет назад."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Тогда сначала проверим сам сигнал. Если Веном его чувствует, он тоже может искать источник."},
	{"speaker":"ГАРРИ ОСБОРН","text":"Я выведу запись на переносной терминал. Три импульса. Сними их точную форму — и мы сможем открыть архив."}
]

const ACT_FOUR_EDDIE_LINES := [
	{"speaker":"ЭДДИ БРОК","text":"Снова он. Даже когда его нет рядом, всё возвращается к Питеру Паркеру."},
	{"speaker":"ВЕНОМ","text":"Он оставил нас умирать. Мы помним холод колокола. Мы помним боль."},
	{"speaker":"ЭДДИ БРОК","text":"А если он пытался остановить тебя, а не избавиться от меня?"},
	{"speaker":"ВЕНОМ","text":"Не сомневайся в нас, Эдди."},
	{"speaker":"ЭДДИ БРОК","text":"Я не сомневаюсь в нас. Я пытаюсь понять, что ты помнишь... и почему часть этих воспоминаний не моя."}
]

const ACT_FOUR_FACILITY_LINES := [
	{"speaker":"ГАРРИ ОСБОРН","text":"Это старое крыло K-7. После закрытия здесь отключили лифты и основную сеть, но аварийное питание всё ещё работает."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"На двери новая пломба. Кто-то был здесь недавно."},
	{"speaker":"ГАРРИ ОСБОРН","text":"Охрана не числится в расписании. И камеры передают пустые коридоры, хотя датчики движения срабатывают."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Значит, идём тихо. Я отключу излучатели, а ты попробуешь открыть архивную дверь."},
	{"speaker":"ГАРРИ ОСБОРН","text":"И Питер... если найдёшь запись с именем отца, не удаляй её. Я хочу услышать объяснение от него самого."}
]

const ACT_FOUR_ARCHIVE_LINES := [
	{"speaker":"ГАРРИ ОСБОРН","text":"Архив найден. Проект ECHO — исследование акустического отклика живого внеземного материала и его связи с нервной системой носителя."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"«Носителя»? Они знали, что это не просто образец в контейнере."},
	{"speaker":"ГОЛОС НОРМАНА / ЗАПИСЬ","text":"Реакция объекта на эмоциональный стресс превышает все прогнозы. Связь с носителем не подавляет импульс — она усиливает его."},
	{"speaker":"ГАРРИ ОСБОРН","text":"Это голос отца. Запись старая... намного старше отчёта о доставке образца."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Значит, Норман знал о проекте. Но это ещё не доказывает, что он знал, откуда прибыл сам симбиот."},
	{"speaker":"ГАРРИ ОСБОРН","text":"Подожди. Вот временная метка первой регистрации сигнала. Она датирована за несколько недель до того, как образец нашли."}
]

const ACT_FOUR_AFTER_BOSS_LINES := [
	{"speaker":"ПИТЕР ПАРКЕР","text":"Он снова отступил. Но в этот раз мы хотя бы не позволили ему уничтожить резонатор."},
	{"speaker":"ГАРРИ ОСБОРН","text":"ECHO был активен до появления симбиота в Oscorp. Отец не просто изучал образец — он знал, что тот отвечает на сигнал."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Ты собираешься спросить его напрямую?"},
	{"speaker":"ГАРРИ ОСБОРН","text":"Он уже прислал сообщение. Просит встретиться и говорит, что может всё объяснить."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"После всего, что мы нашли, ты ему веришь?"},
	{"speaker":"ГАРРИ ОСБОРН","text":"Нет. Но я хочу услышать правду. И на этот раз — без секретов."}
]

const ACT_FIVE_PATROL_LINES := [
	{"speaker":"ГАРРИ ОСБОРН","text":"После всего, что случилось в Oscorp, я думал, мы хотя бы месяц не услышим новые вопросы."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Кое-что слышно уже сейчас. В городе орудуют грабители. И шумят они не только сиренами."},
	{"speaker":"ГАРРИ ОСБОРН","text":"То есть ты снова по ночам?"},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Я всегда на дежурстве. Просто город об этом не знает."},
	{"speaker":"ГАРРИ ОСБОРН","text":"Обещай, что позовёшь меня, если станет слишком тихо."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Если станет слишком тихо — это как раз мой выход."}
]

const ACT_FIVE_RAIDS_LINES := [
	{"speaker":"ЧЕЛОВЕК-ПАУК","text":"Обычные грабители. Только шум от них — на весь квартал."},
	{"speaker":"БАНДИТ","text":"Не лезь, паук! У нас... у нас штука!"},
	{"speaker":"ЧЕЛОВЕК-ПАУК","text":"Слышу. Уши режет."},
	{"speaker":"БАНДИТ","text":"Он сказал... он сказал, что этого хватит даже на тебя."},
	{"speaker":"ЧЕЛОВЕК-ПАУК","text":"Кто сказал?"},
	{"speaker":"БАНДИТ","text":"Шульц. Герман Шульц. Он собирает перчатки из старых военных виброизлучателей."},
	{"speaker":"ЧЕЛОВЕК-ПАУК","text":"Шульц... Надо проверить, где он берёт детали."},
	{"speaker":"ГАРРИ ОСБОРН","text":"Ты зачем это притащил?"},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Не знаю. Просто подумал, что нам может пригодиться."},
	{"speaker":"ГАРРИ ОСБОРН","text":"Это самодельный резонатор. Причём довольно опасный. Я посмотрю, что с ним можно сделать."}
]

const ACT_FIVE_INVESTIGATION_LINES := [
	{"speaker":"ПИТЕР ПАРКЕР","text":"Три нападения — и все рядом со старыми энергосетями. Это не совпадение."},
	{"speaker":"ГАРРИ ОСБОРН","text":"На всех трёх местах одинаковая маркировка катушек. Военное виброоборудование, списанное много лет назад."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Значит, кто-то собирает перчатки сам. И ему нужна не только наличка — ему нужны подстанции."},
	{"speaker":"ГАРРИ ОСБОРН","text":"Тогда он появится там, где много энергии."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"И я бы предпочёл появиться там раньше него."}
]

const ACT_FIVE_MEETING_LINES := [
	{"speaker":"ШОКЕР","text":"Не подходи. Перчатки срабатывают быстрее тебя."},
	{"speaker":"ЧЕЛОВЕК-ПАУК","text":"Герман, вернись в спортзал. Ты же не хочешь, чтобы я испортил тебе костюм?"},
	{"speaker":"ШОКЕР","text":"Слышал? Это не выстрел. Это весь квартал."},
	{"speaker":"ЧЕЛОВЕК-ПАУК","text":"Слышал. И знаешь, что странно? Ты не похож на того, кто хочет город взорвать."},
	{"speaker":"ШОКЕР","text":"Я хочу, чтобы за работу платили. И платят сейчас. Пока."},
	{"speaker":"ЧЕЛОВЕК-ПАУК","text":"Он уходит. Но теперь я знаю его почерк."}
]

const ACT_FIVE_HELP_RESULT_LINES := [
	{"speaker":"ГАРРИ ОСБОРН","text":"Полиция подтвердила: все трое выбрались. Ты успел освободить их до второго обрушения."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Шокер ушёл. Но эти люди сегодня вернутся домой."},
	{"speaker":"ГАРРИ ОСБОРН","text":"Ты не жалеешь, что отпустил его?"},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Нет. Я чуть не забыл, ради кого вообще надеваю маску."},
	{"speaker":"ГАРРИ ОСБОРН","text":"Тогда найдём его, пока он не ударил снова."}
]

const ACT_FIVE_CHASE_RESULT_LINES := [
	{"speaker":"ПИТЕР ПАРКЕР","text":"Я догнал Шокера у грузового двора. Паутина на миг сбила резонанс его перчаток."},
	{"speaker":"ГАРРИ ОСБОРН","text":"Но он всё-таки ушёл к подстанции. А люди под лесами?"},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Спасатели добрались до них. Но им пришлось ждать, пока я закончу погоню."},
	{"speaker":"ГАРРИ ОСБОРН","text":"Ты задержал его здесь. Теперь нужно остановить то, что он задумал."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"И на этот раз я не потеряю из виду ни город, ни его."}
]

const ACT_FIVE_PREPARATION_HELP_LINES := [
	{"speaker":"ГАРРИ ОСБОРН","text":"Пока ты освобождал людей, я отследил импульс перчаток. Он ведёт к старой подстанции на Вест-Сайде."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Шокер ушёл готовиться, но мы успели выиграть время."},
	{"speaker":"ГАРРИ ОСБОРН","text":"Квартал уже эвакуируют. Ты дал спасателям время."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Тогда я заберу у него возможность ударить снова."}
]

const ACT_FIVE_PREPARATION_CHASE_LINES := [
	{"speaker":"ГАРРИ ОСБОРН","text":"После твоих ударов перчатки Шокера оставили цифровой след. Он ведёт к старой подстанции на Вест-Сайде."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Значит, он хочет запитать их от городской сети."},
	{"speaker":"ГАРРИ ОСБОРН","text":"Спасатели уже работают в квартале. Но нельзя дать ему перегрузить сеть."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Я задержу Шокера. Ты поможешь эвакуировать остальных."}
]

const ACT_FIVE_AFTER_BOSS_HELP_LINES := [
	{"speaker":"ЧЕЛОВЕК-ПАУК","text":"Перчатки сгорели. Подстанция стоит."},
	{"speaker":"ШОКЕР","text":"Ты... знаешь, сколько это стоило..."},
	{"speaker":"ЧЕЛОВЕК-ПАУК","text":"Знаю. Но люди, которых ты поставил под удар, теперь в безопасности."},
	{"speaker":"ШОКЕР","text":"Их проблемы... не моя забота."},
	{"speaker":"ЧЕЛОВЕК-ПАУК","text":"Вот в этом и разница между нами."},
	{"speaker":"ГАРРИ ОСБОРН","text":"Питер, те трое, которых ты вытащил, уже в больнице. Все будут жить."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Хорошо. Значит, сегодня мы успели."}
]

const ACT_FIVE_AFTER_BOSS_CHASE_LINES := [
	{"speaker":"ЧЕЛОВЕК-ПАУК","text":"Перчатки сгорели. Подстанция стоит."},
	{"speaker":"ШОКЕР","text":"Ты... знаешь, сколько это стоило..."},
	{"speaker":"ЧЕЛОВЕК-ПАУК","text":"Знаю. Ты использовал людей как помеху на пути к деньгам."},
	{"speaker":"ШОКЕР","text":"Их проблемы... не моя забота."},
	{"speaker":"ЧЕЛОВЕК-ПАУК","text":"Вот в этом и разница между нами."},
	{"speaker":"ГАРРИ ОСБОРН","text":"Спасатели сообщили: все пострадавшие получили помощь. Но квартал ещё долго будет восстанавливаться."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Я должен был увидеть их раньше. В следующий раз — увижу."}
]

const ACT_FIVE_EPILOGUE_HELP_LINES := [
	{"speaker":"ГАРРИ ОСБОРН","text":"В новостях пишут: подстанция выдержала, город почти не заметил."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"«Почти» — это уже победа."},
	{"speaker":"ГАРРИ ОСБОРН","text":"Джеймсон уже выпустил заголовок."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Уверен, меня там опять в чём-то обвиняют."},
	{"speaker":"ГАРРИ ОСБОРН","text":"Не угадал. «Человек-паук спасает квартал — но кто заплатит за ремонт?»"},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Главное, что люди, которых мы вытащили, снова дома."},
	{"speaker":"ГАРРИ ОСБОРН","text":"Ты изменился, Питер."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Нет. Просто понял: герой — это тот, кто остаётся рядом, когда страшно."}
]

const ACT_FIVE_EPILOGUE_CHASE_LINES := [
	{"speaker":"ГАРРИ ОСБОРН","text":"В новостях пишут: подстанция выдержала, город почти не заметил."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"«Почти» — это уже победа."},
	{"speaker":"ГАРРИ ОСБОРН","text":"Джеймсон уже выпустил заголовок."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Уверен, меня там опять в чём-то обвиняют."},
	{"speaker":"ГАРРИ ОСБОРН","text":"Не угадал. «Человек-паук спасает квартал — но кто заплатит за ремонт?»"},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Я догнал его. Но больше не хочу терять людей из виду."},
	{"speaker":"ГАРРИ ОСБОРН","text":"Ты изменился, Питер."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Нет. Просто понял: герой — это тот, кто остаётся рядом, когда страшно."}
]

const ACT_FIVE_PREPARATION_LINES := [
	{"speaker":"ГАРРИ ОСБОРН","text":"Я нашёл, куда он хочет ударить: старая подстанция на Вест-Сайде. Она держит связь между кварталами."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Если он перегрузит её, город останется без света. И это будет на мне."},
	{"speaker":"ГАРРИ ОСБОРН","text":"В прошлый раз ты не успел помочь. Ты можешь исправить это сейчас."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Скажи людям в квартале, чтобы уходили. Я выиграю им время."},
	{"speaker":"ГАРРИ ОСБОРН","text":"И Питер... не дай ему закончить перегрузку."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Я не дам."}
]

const ACT_FIVE_AFTER_BOSS_LINES := [
	{"speaker":"ЧЕЛОВЕК-ПАУК","text":"Перчатки сгорели. Подстанция стоит."},
	{"speaker":"ШОКЕР","text":"Ты... знаешь, сколько это стоило..."},
	{"speaker":"ЧЕЛОВЕК-ПАУК","text":"Знаю. Но сейчас там, наверху, люди, которых ты собирался оставить без света."},
	{"speaker":"ШОКЕР","text":"Их проблемы... не моя забота."},
	{"speaker":"ЧЕЛОВЕК-ПАУК","text":"Вот в этом и разница между нами."},
	{"speaker":"ГАРРИ ОСБОРН","text":"Питер, подстанция стабильна. На этот раз ты успел."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"На этот раз — да."}
]

const ACT_FIVE_EPILOGUE_LINES := [
	{"speaker":"ГАРРИ ОСБОРН","text":"В новостях пишут: подстанция выдержала, город почти не заметил."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"«Почти» — это уже победа."},
	{"speaker":"ГАРРИ ОСБОРН","text":"Джеймсон уже выпустил заголовок."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Уверен, меня там опять в чём-то обвиняют."},
	{"speaker":"ГАРРИ ОСБОРН","text":"Не угадал. «Человек-паук спасает квартал — но кто заплатит за ремонт?»"},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Интересно. Впервые что-то похожее на правду."},
	{"speaker":"ГАРРИ ОСБОРН","text":"Ты изменился, Питер."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Нет. Просто понял: герой — это не тот, кто побеждает. Это тот, кто остаётся рядом, когда страшно."}
]

var _stage: Stage = Stage.PLAZA
var _dialogue_lines: Array = []
var _dialogue_index := 0
var _dialogue_after: Stage = Stage.SWING_AWAY
var _dialogue_active := false
var _act_three_part := "hunt"
var _act_four_part := "full"
var _act_four_finished_emitted := false
var _echo_scan_step := 0
var _echo_player_x := 145.0
var _echo_beacons_disabled := 0
var _echo_beam_clock := 0.0
var _echo_player_air_timer := 0.0
var _echo_stealth_feedback := ""
var _echo_stealth_feedback_timer := 0.0
var _aegis_hp := 5
var _aegis_phase := 0
var _aegis_timer := 1.35
var _aegis_player_x := 390.0
var _aegis_dodged := false
var _aegis_feedback := ""
var _aegis_feedback_timer := 0.0
var _aegis_hit_flash := 0.0
var _act_five_part := "full"
var _act_five_finished_emitted := false
var _vibe_player_x := 300.0
var _vibe_dodges := 0
var _vibe_clock := 0.0
var _vibe_pulse_timer := 0.0
var _vibe_feedback := ""
var _vibe_feedback_timer := 0.0
var _vibe_pickup_phase := 0
var _vibe_pickup_timer := 0.0
var _vibe_pickup_x := 890.0
var _vibe_emitter_collected := false
var _act_five_choice_recorded := false
var _clue_player_x := 160.0
var _clue_found := 0
var _clue_feedback := ""
var _clue_feedback_timer := 0.0
var _shock_player_x := 240.0
var _shock_hits := 0
var _shock_feedback := ""
var _shock_feedback_timer := 0.0
var _shock_push_timer := 0.0
var _mistake_timer := 0.0
var _mistake_choice := "help"
var _mistake_hold := 0.0
var _mistake_feedback := ""
var _mistake_phase := "choice"
var _branch_player_x := 560.0
var _branch_rescue_count := 0
var _branch_shocker_hits := 0
var _branch_shocker_dodges := 0
var _branch_pulse_clock := 0.0
var _branch_pulse_timer := 0.0
var _branch_feedback := ""
var _branch_feedback_timer := 0.0
var _act_five_hero_moving := false
var _act_five_hero_facing := 1
var _chase_step := 0
var _chase_step_timer := 0.0
var _chase_motion := 0.0
var _chase_successes := 0
var _chase_feedback := ""
var _chase_feedback_timer := 0.0
var _dialogue_full_text := ""
var _typewriter_progress := 0.0
var _typewriter_last_tick := 0
var _title_type_progress := 0.0
var _stage_timer := 0.0
var _clock := 0.0
var _fade_alpha := 1.0

var _peter_x := 118.0
var _peter_crouched := false
var _peter_moving := false
var _scanner_time := 0.0
var _scanner_alert := 0.0
var _scanner_cooldown := 0.0
var _notice_timer := 0.0
var _footstep_cooldown := 0.0
var _tank_near := false
var _symbiote_attached := false
var _ending_acknowledged := false
var _office_peter_entry_started := false
var _office_peter_entry_progress := 0.0
var _office_harry_exit_started := false
var _office_harry_exit_progress := 0.0

var _school_x := 145.0
var _school_facing := 1
var _school_moving := false
var _school_flash_triggered := false
var _flash_hit_landed := false
var _patrol_started_emitted := false
var _venom_bugle_finished_emitted := false
var _act_two_part := ""
var _act_two_finished_emitted := false
var _act_three_finished_emitted := false
var _ambush_dodged := false
var _venom_birth_revealed := false
var _debug_external_session := false
var _debug_selected_stage := false
var _debug_selected_stage_value := -1
var _debug_panel: PanelContainer
var _debug_stage_picker: ItemList
var _debug_current_label: Label
var _dialogue_panel: ColorRect
var _speaker_label: Label
var _dialogue_label: Label
var _return_city_button: Button
var _debug_exit_button: Button
var _debug_menu_button: Button
var _developer_exit_requested := false
var _prompt_label: Label
var _chapter_label: Label
var _mission_label: Label
var _notice_label: Label
var _alert_back: ColorRect
var _alert_fill: ColorRect
var _stealth_hint_label: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()
	_set_story_ambience("city")
	_begin_dialogue(Stage.PLAZA, PLAZA_LINES, Stage.SWING_AWAY)
	queue_redraw()


func start_venom_bugle_story() -> void:
	visible = true
	_prompt_label.visible = true
	_venom_bugle_finished_emitted = false
	_enter_stage(Stage.VENOM_LAST_STAND)


func start_act_two_story(part: String) -> void:
	visible = true
	_prompt_label.visible = true
	_act_two_part = part
	_act_two_finished_emitted = false
	match part:
		"home":
			_enter_stage(Stage.ACT_TWO_HOME)
		"eddie":
			_enter_stage(Stage.ACT_TWO_EDDIE)
		"harry":
			_enter_stage(Stage.ACT_TWO_HARRY)
		"church":
			_enter_stage(Stage.ACT_TWO_CHURCH)
		_:
			_enter_stage(Stage.ACT_TWO_HOME)


func start_act_three_story(part: String = "hunt") -> void:
	visible = true
	_prompt_label.visible = true
	_act_three_finished_emitted = false
	_ambush_dodged = false
	_act_three_part = part
	_chase_step = 0
	_chase_step_timer = 0.0
	_chase_motion = 0.0
	_chase_successes = 0
	_chase_feedback = ""
	_chase_feedback_timer = 0.0
	match part:
		"trail":
			_enter_stage(Stage.ACT_THREE_TRAIL)
		"harbor_intro":
			_enter_stage(Stage.ACT_THREE_HARBOR_INTRO)
		"after_harbor":
			_enter_stage(Stage.ACT_THREE_AFTER_HARBOR)
		_:
			_act_three_part = "hunt"
			_enter_stage(Stage.ACT_THREE_HUNT)


func start_act_four_story(part: String = "full") -> void:
	visible = true
	_prompt_label.visible = true
	_act_four_part = part
	_act_four_finished_emitted = false
	_echo_scan_step = 0
	_echo_beacons_disabled = 0
	_echo_stealth_feedback = ""
	_aegis_hp = 5
	_aegis_phase = 0
	_aegis_timer = 1.35
	_aegis_dodged = false
	_aegis_feedback = ""
	if part == "epilogue":
		_enter_stage(Stage.ACT_FOUR_AFTER_BOSS)
	else:
		_act_four_part = "full"
		_enter_stage(Stage.ACT_FOUR_BRIEFING)


func start_act_five_story(part: String = "full") -> void:
	visible = true
	_prompt_label.visible = true
	_act_five_part = part
	_act_five_finished_emitted = false
	_vibe_dodges = 0
	_vibe_clock = 0.0
	_vibe_pulse_timer = 0.0
	_vibe_feedback = ""
	_vibe_feedback_timer = 0.0
	_clue_found = 0
	_clue_feedback = ""
	_clue_feedback_timer = 0.0
	_shock_hits = 0
	_shock_feedback = ""
	_shock_feedback_timer = 0.0
	_shock_push_timer = 0.0
	_mistake_choice = ""
	_mistake_hold = 0.0
	_mistake_feedback = ""
	if part == "epilogue":
		_enter_stage(Stage.ACT_FIVE_AFTER_BOSS)
	else:
		_act_five_part = "full"
		_enter_stage(Stage.ACT_FIVE_PATROL)


func open_developer_panel() -> void:
	_debug_external_session = true
	_debug_selected_stage = false
	_debug_selected_stage_value = -1
	_developer_exit_requested = false
	_patrol_started_emitted = true
	_enter_stage(Stage.PATROL_START)
	_debug_panel.visible = true
	_debug_exit_button.visible = true
	_debug_menu_button.visible = true
	_debug_current_label.text = "Текущий этап: СВОБОДНЫЙ ГОРОД / DEV MODE"


func _build_ui() -> void:
	_chapter_label = Label.new()
	_chapter_label.position = Vector2(34.0, 22.0)
	_chapter_label.size = Vector2(900.0, 30.0)
	_chapter_label.add_theme_font_size_override("font_size", 18)
	_chapter_label.add_theme_color_override("font_color", Color(0.62, 0.9, 1.0))
	_chapter_label.add_theme_color_override("font_outline_color", Color(0.015, 0.02, 0.04))
	_chapter_label.add_theme_constant_override("outline_size", 5)
	add_child(_chapter_label)

	_mission_label = Label.new()
	_mission_label.position = Vector2(34.0, 60.0)
	_mission_label.size = Vector2(900.0, 28.0)
	_mission_label.add_theme_font_size_override("font_size", 17)
	_mission_label.add_theme_color_override("font_color", Color(0.95, 0.92, 0.77))
	_mission_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_mission_label.add_theme_constant_override("outline_size", 4)
	_mission_label.visible = false
	add_child(_mission_label)

	_notice_label = Label.new()
	_notice_label.position = Vector2(270.0, 128.0)
	_notice_label.size = Vector2(740.0, 38.0)
	_notice_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_notice_label.add_theme_font_size_override("font_size", 19)
	_notice_label.add_theme_color_override("font_color", Color(1.0, 0.36, 0.25))
	_notice_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_notice_label.add_theme_constant_override("outline_size", 5)
	_notice_label.visible = false
	add_child(_notice_label)

	_dialogue_panel = ColorRect.new()
	_dialogue_panel.name = "DialoguePanel"
	_dialogue_panel.anchor_left = 0.0
	_dialogue_panel.anchor_right = 1.0
	_dialogue_panel.anchor_top = 1.0
	_dialogue_panel.anchor_bottom = 1.0
	_dialogue_panel.offset_left = 28.0
	_dialogue_panel.offset_top = -170.0
	_dialogue_panel.offset_right = -28.0
	_dialogue_panel.offset_bottom = -14.0
	_dialogue_panel.color = Color(0.018, 0.03, 0.058, 0.96)
	_dialogue_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_dialogue_panel)

	var rule := ColorRect.new()
	rule.size = Vector2(1224.0, 5.0)
	rule.color = Color(0.9, 0.22, 0.18)
	_dialogue_panel.add_child(rule)

	_speaker_label = Label.new()
	_speaker_label.position = Vector2(24.0, 15.0)
	_speaker_label.size = Vector2(1140.0, 27.0)
	_speaker_label.add_theme_font_size_override("font_size", 18)
	_speaker_label.add_theme_color_override("font_color", Color(1.0, 0.82, 0.28))
	_speaker_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_speaker_label.add_theme_constant_override("outline_size", 4)
	_dialogue_panel.add_child(_speaker_label)

	_dialogue_label = Label.new()
	_dialogue_label.position = Vector2(24.0, 51.0)
	_dialogue_label.size = Vector2(1140.0, 68.0)
	_dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_dialogue_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_dialogue_label.add_theme_font_size_override("font_size", 21)
	_dialogue_label.add_theme_color_override("font_color", Color(0.94, 0.96, 1.0))
	_dialogue_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_dialogue_label.add_theme_constant_override("outline_size", 2)
	_dialogue_panel.add_child(_dialogue_label)

	_prompt_label = Label.new()
	_prompt_label.position = Vector2(24.0, 124.0)
	_prompt_label.size = Vector2(1140.0, 22.0)
	_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_prompt_label.add_theme_font_size_override("font_size", 14)
	_prompt_label.add_theme_color_override("font_color", Color(0.64, 0.75, 0.88))
	_dialogue_panel.add_child(_prompt_label)

	_return_city_button = Button.new()
	_return_city_button.name = "ReturnToCityButton"
	_return_city_button.text = "ВЕРНУТЬСЯ В ГОРОД"
	# Keep this control at the story root, above the dialogue panel. Mouse input
	# is handled by Button._gui_input, never by a global click interceptor.
	_return_city_button.position = Vector2(VIEW_SIZE.x - 428.0, VIEW_SIZE.y - 54.0)
	_return_city_button.size = Vector2(352.0, 34.0)
	_return_city_button.z_index = 120
	_return_city_button.mouse_filter = Control.MOUSE_FILTER_STOP
	_return_city_button.visible = false
	_return_city_button.focus_mode = Control.FOCUS_ALL
	_return_city_button.pressed.connect(_finish_returnable_story)
	add_child(_return_city_button)

	_debug_exit_button = Button.new()
	_debug_exit_button.name = "DebugReturnToCityButton"
	_debug_exit_button.text = "ВЕРНУТЬСЯ В ГОРОД  •  F10 / ESC"
	_debug_exit_button.position = Vector2(954.0, 20.0)
	_debug_exit_button.size = Vector2(300.0, 40.0)
	_debug_exit_button.z_index = 140
	_debug_exit_button.visible = false
	_debug_exit_button.focus_mode = Control.FOCUS_ALL
	_debug_exit_button.mouse_filter = Control.MOUSE_FILTER_STOP
	_debug_exit_button.add_theme_font_size_override("font_size", 15)
	var debug_exit_style := StyleBoxFlat.new()
	debug_exit_style.bg_color = Color(0.32, 0.055, 0.085, 0.96)
	debug_exit_style.border_color = Color(1.0, 0.42, 0.34, 0.96)
	debug_exit_style.set_border_width_all(2)
	debug_exit_style.set_corner_radius_all(5)
	_debug_exit_button.add_theme_stylebox_override("normal", debug_exit_style)
	_debug_exit_button.add_theme_stylebox_override("hover", debug_exit_style)
	_debug_exit_button.add_theme_color_override("font_color", Color(1.0, 0.95, 0.9))
	_debug_exit_button.pressed.connect(_request_developer_exit)
	add_child(_debug_exit_button)

	# F10/ESC always leave the sandbox, therefore the stage picker gets its own
	# button and its own key so a selected scene never traps the session.
	_debug_menu_button = Button.new()
	_debug_menu_button.name = "DebugStageListButton"
	_debug_menu_button.text = "СПИСОК СЦЕН  •  F9"
	_debug_menu_button.position = Vector2(744.0, 20.0)
	_debug_menu_button.size = Vector2(200.0, 40.0)
	_debug_menu_button.z_index = 140
	_debug_menu_button.visible = false
	_debug_menu_button.focus_mode = Control.FOCUS_ALL
	_debug_menu_button.mouse_filter = Control.MOUSE_FILTER_STOP
	_debug_menu_button.add_theme_font_size_override("font_size", 15)
	var debug_menu_style := StyleBoxFlat.new()
	debug_menu_style.bg_color = Color(0.035, 0.2, 0.3, 0.96)
	debug_menu_style.border_color = Color(0.3, 0.78, 0.95, 0.96)
	debug_menu_style.set_border_width_all(2)
	debug_menu_style.set_corner_radius_all(5)
	_debug_menu_button.add_theme_stylebox_override("normal", debug_menu_style)
	_debug_menu_button.add_theme_stylebox_override("hover", debug_menu_style)
	_debug_menu_button.add_theme_color_override("font_color", Color(0.9, 0.97, 1.0))
	_debug_menu_button.pressed.connect(_toggle_debug_panel)
	add_child(_debug_menu_button)

	_alert_back = ColorRect.new()
	_alert_back.position = Vector2(34.0, 108.0)
	_alert_back.size = Vector2(180.0, 9.0)
	_alert_back.color = Color(0.08, 0.1, 0.14, 0.9)
	_alert_back.visible = false
	add_child(_alert_back)

	_alert_fill = ColorRect.new()
	_alert_fill.position = Vector2(36.0, 110.0)
	_alert_fill.size = Vector2(0.0, 5.0)
	_alert_fill.color = Color(1.0, 0.22, 0.14)
	_alert_fill.visible = false
	add_child(_alert_fill)

	_stealth_hint_label = Label.new()
	_stealth_hint_label.position = Vector2(30.0, 653.0)
	_stealth_hint_label.size = Vector2(1220.0, 34.0)
	_stealth_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stealth_hint_label.add_theme_font_size_override("font_size", 17)
	_stealth_hint_label.add_theme_color_override("font_color", Color(0.9, 0.94, 1.0))
	_stealth_hint_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_stealth_hint_label.add_theme_constant_override("outline_size", 5)
	_stealth_hint_label.visible = false
	add_child(_stealth_hint_label)

	_build_debug_panel()


func _build_debug_panel() -> void:
	_debug_panel = PanelContainer.new()
	_debug_panel.name = "DeveloperScenePanel"
	_debug_panel.position = Vector2(28.0, 78.0)
	_debug_panel.custom_minimum_size = Vector2(500.0, 570.0)
	_debug_panel.size = Vector2(500.0, 570.0)
	_debug_panel.z_index = 100
	_debug_panel.visible = false
	_debug_panel.mouse_filter = Control.MOUSE_FILTER_STOP

	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.012, 0.022, 0.043, 0.98)
	panel_style.border_color = Color(0.18, 0.72, 0.88, 0.95)
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(8)
	panel_style.content_margin_left = 16.0
	panel_style.content_margin_right = 16.0
	panel_style.content_margin_top = 14.0
	panel_style.content_margin_bottom = 14.0
	_debug_panel.add_theme_stylebox_override("panel", panel_style)
	add_child(_debug_panel)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 7)
	_debug_panel.add_child(layout)

	var title := Label.new()
	title.text = "DEV PANEL  /  ВСЕ СЮЖЕТНЫЕ СЦЕНЫ"
	title.add_theme_font_size_override("font_size", 19)
	title.add_theme_color_override("font_color", Color(0.62, 0.91, 1.0))
	layout.add_child(title)

	_debug_current_label = Label.new()
	_debug_current_label.text = "Текущий этап: " + _chapter_label.text
	_debug_current_label.add_theme_font_size_override("font_size", 13)
	_debug_current_label.add_theme_color_override("font_color", Color(0.72, 0.79, 0.88))
	_debug_current_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(_debug_current_label)

	var hint := Label.new()
	hint.text = "Полный список из 78 сцен. Прокручивай вниз: после Daily Bugle идут Акты II, III, IV и V."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", 13)
	hint.add_theme_color_override("font_color", Color(0.74, 0.79, 0.86))
	layout.add_child(hint)

	# ItemList has an always-visible scrollable viewport, unlike the old
	# OptionButton popup whose long list could look truncated on Windows.
	_debug_stage_picker = ItemList.new()
	_debug_stage_picker.name = "AllStoryStages"
	_debug_stage_picker.custom_minimum_size = Vector2(0.0, 350.0)
	_debug_stage_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_debug_stage_picker.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_debug_stage_picker.select_mode = ItemList.SELECT_SINGLE
	_debug_stage_picker.add_theme_font_size_override("font_size", 13)
	for label in DEBUG_STAGE_LABELS:
		_debug_stage_picker.add_item(label)
	_debug_stage_picker.item_selected.connect(_on_debug_stage_item_selected)
	layout.add_child(_debug_stage_picker)

	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 10)
	layout.add_child(buttons)

	var jump_button := Button.new()
	jump_button.text = "ПЕРЕЙТИ К СЦЕНЕ"
	jump_button.custom_minimum_size = Vector2(0.0, 42.0)
	jump_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	jump_button.pressed.connect(_on_debug_jump_pressed)
	buttons.add_child(jump_button)

	var close_button := Button.new()
	close_button.text = "Закрыть"
	close_button.custom_minimum_size = Vector2(100.0, 42.0)
	close_button.pressed.connect(_toggle_debug_panel)
	buttons.add_child(close_button)

	var footer := Label.new()
	footer.text = "F9 — список сцен     F10 / ESC — вернуться в город"
	footer.add_theme_font_size_override("font_size", 12)
	footer.add_theme_color_override("font_color", Color(0.54, 0.66, 0.77))
	layout.add_child(footer)


func _on_debug_stage_item_selected(index: int) -> void:
	if not is_instance_valid(_debug_current_label):
		return
	if index >= 0 and index < DEBUG_STAGE_LABELS.size():
		_debug_current_label.text = "Выбрано: " + DEBUG_STAGE_LABELS[index]


func _input(event: InputEvent) -> void:
	# Leave mouse events to the actual return Button. Consuming them in _input
	# runs before Control._gui_input and can prevent the Button from receiving clicks.
	if not event is InputEventKey:
		return
	var key_event := event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return
	if key_event.keycode == KEY_F10:
		# Inside the F10 sandbox F10 always means "return to the city". It must
		# never be swallowed by the panel toggle: after a stage was picked the
		# old toggle left the player inside the preview with no way out.
		if _debug_external_session:
			_mark_input_as_handled()
			request_developer_exit("F10")
		elif _hosted_by_main():
			# A live campaign story does not own a private developer panel:
			# jumping to another stage from here bypassed Main's handoff and
			# stranded the campaign. Let the key bubble to Main, which opens its
			# sandbox over this paused story and re-arms the chapter on exit.
			return
		else:
			_toggle_debug_panel()
			_mark_input_as_handled()
	elif key_event.keycode == KEY_ESCAPE:
		if _debug_external_session:
			_mark_input_as_handled()
			request_developer_exit("ESC")
		elif is_instance_valid(_debug_panel) and _debug_panel.visible:
			_toggle_debug_panel()
			_mark_input_as_handled()
	elif key_event.keycode == KEY_F9 and _debug_external_session:
		_toggle_debug_panel()
		_mark_input_as_handled()
	elif _is_returnable_stage() and key_event.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_J, KEY_Z, KEY_SPACE]:
		_finish_returnable_story()
		_mark_input_as_handled()


func _request_developer_exit() -> void:
	request_developer_exit("button")


func request_developer_exit(_reason: String = "") -> void:
	# The one universal exit used by the F10 list, the persistent button, F10
	# and ESC. It works for ordinary, interactive and never-ending stages: it
	# never waits for a story card or a completion signal. Main frees this node
	# and restores the live city that is already running underneath.
	if not _debug_external_session:
		push_warning("StorySequence.request_developer_exit ignored outside an F10 session.")
		return
	if _developer_exit_requested:
		return
	_developer_exit_requested = true
	if is_instance_valid(_debug_panel):
		_debug_panel.visible = false
	if is_instance_valid(_return_city_button):
		_return_city_button.visible = false
	visible = false
	set_process(false)
	set_process_input(false)
	developer_session_cancelled.emit()


func _hosted_by_main() -> bool:
	# The city controller (Main) is the ancestor that owns the F10 sandbox.
	# A story instantiated on its own (tools, tests) still gets its local panel.
	var host := get_parent()
	while host != null:
		if host.has_method("_open_openworld_debug_panel"):
			return true
		host = host.get_parent()
	return false


func _mark_input_as_handled() -> void:
	var viewport := get_viewport()
	if viewport != null:
		viewport.set_input_as_handled()


func _is_returnable_stage() -> bool:
	return _stage in [Stage.BUGLE_EXIT, Stage.ACT_TWO_CARD, Stage.ACT_THREE_CARD, Stage.ACT_THREE_SEGMENT_DONE, Stage.ACT_FOUR_CARD, Stage.ACT_FIVE_CARD]


func _finish_returnable_story() -> void:
	match _stage:
		Stage.BUGLE_EXIT:
			_finish_venom_bugle_story()
		Stage.ACT_TWO_CARD:
			_finish_act_two_segment()
		Stage.ACT_THREE_CARD, Stage.ACT_THREE_SEGMENT_DONE:
			_finish_act_three_segment()
		Stage.ACT_FOUR_CARD:
			_finish_act_four_segment()
		Stage.ACT_FIVE_CARD:
			_finish_act_five_segment()


func _toggle_debug_panel() -> void:
	if not is_instance_valid(_debug_panel):
		return
	var was_visible := _debug_panel.visible
	_debug_panel.visible = not was_visible
	if _debug_panel.visible:
		_debug_current_label.text = "Текущая сцена: " + _chapter_label.text
		queue_redraw()
	elif was_visible and _debug_external_session and not _debug_selected_stage:
		# Closing the untouched picker leaves the sandbox; a picked stage stays
		# and is exited through F10/ESC or the persistent return button.
		request_developer_exit("panel_closed")


func _on_debug_jump_pressed() -> void:
	if not is_instance_valid(_debug_stage_picker):
		return
	var selected_items := _debug_stage_picker.get_selected_items()
	if selected_items.is_empty():
		return
	var selected_index := int(selected_items[0])
	if selected_index < 0 or selected_index >= DEBUG_STAGE_ORDER.size():
		return
	if DEBUG_STAGE_LABELS.size() != DEBUG_STAGE_ORDER.size() or _debug_stage_picker.get_item_count() != DEBUG_STAGE_ORDER.size():
		push_error("Developer stage labels, picker items and stage order are out of sync.")
		return
	_debug_selected_stage = true
	_debug_selected_stage_value = int(DEBUG_STAGE_ORDER[selected_index])
	_debug_jump_to_stage(DEBUG_STAGE_ORDER[selected_index])


func _debug_jump_to_stage(next_stage: Stage) -> void:
	_dialogue_lines = []
	_dialogue_index = 0
	_dialogue_active = false
	_dialogue_full_text = ""
	_office_peter_entry_started = false
	_office_peter_entry_progress = 0.0
	_office_harry_exit_started = false
	_office_harry_exit_progress = 0.0
	_school_flash_triggered = false
	_flash_hit_landed = false
	_ending_acknowledged = false
	_patrol_started_emitted = false
	_venom_bugle_finished_emitted = false
	_act_two_finished_emitted = false
	_act_three_finished_emitted = false
	_act_four_finished_emitted = false
	_echo_scan_step = 0
	_echo_beacons_disabled = 0
	_aegis_hp = 5
	_aegis_phase = 0
	_aegis_timer = 1.35
	_act_five_finished_emitted = false
	_vibe_dodges = 0
	_vibe_clock = 0.0
	_vibe_pulse_timer = 0.0
	_clue_found = 0
	_shock_hits = 0
	_mistake_choice = ""
	_mistake_hold = 0.0
	_ambush_dodged = false
	_venom_birth_revealed = false
	match next_stage:
		Stage.ACT_TWO_HOME:
			_act_two_part = "home"
		Stage.ACT_TWO_EDDIE:
			_act_two_part = "eddie"
		Stage.ACT_TWO_HARRY:
			_act_two_part = "harry"
		Stage.ACT_TWO_CHURCH, Stage.ACT_TWO_BELL_PROMPT, Stage.ACT_TWO_BELL_RING, Stage.ACT_TWO_SYMBIOTE_ESCAPE, Stage.ACT_TWO_VENOM_BIRTH:
			_act_two_part = "church"
		Stage.ACT_TWO_CARD:
			_act_two_part = ""
	if next_stage in [Stage.ACT_FOUR_BRIEFING, Stage.ACT_FOUR_SCAN, Stage.ACT_FOUR_EDDIE, Stage.ACT_FOUR_FACILITY, Stage.ACT_FOUR_STEALTH, Stage.ACT_FOUR_AEGIS, Stage.ACT_FOUR_ARCHIVE, Stage.ACT_FOUR_VENOM_GATE, Stage.ACT_FOUR_AFTER_BOSS, Stage.ACT_FOUR_CARD]:
		_act_four_part = "epilogue" if next_stage in [Stage.ACT_FOUR_AFTER_BOSS, Stage.ACT_FOUR_CARD] else "full"
	if next_stage in [Stage.ACT_FIVE_PATROL, Stage.ACT_FIVE_RAIDS, Stage.ACT_FIVE_INVESTIGATION, Stage.ACT_FIVE_MEETING, Stage.ACT_FIVE_MISTAKE, Stage.ACT_FIVE_PREPARATION, Stage.ACT_FIVE_SHOCKER_GATE, Stage.ACT_FIVE_AFTER_BOSS, Stage.ACT_FIVE_EPILOGUE, Stage.ACT_FIVE_CARD]:
		_act_five_part = "epilogue" if next_stage in [Stage.ACT_FIVE_AFTER_BOSS, Stage.ACT_FIVE_EPILOGUE, Stage.ACT_FIVE_CARD] else "full"
	match next_stage:
		Stage.ACT_THREE_HUNT, Stage.ACT_THREE_AMBUSH, Stage.ACT_THREE_STANDOFF, Stage.ACT_THREE_CARD:
			_act_three_part = "hunt"
		Stage.ACT_THREE_TRAIL, Stage.ACT_THREE_CHASE, Stage.ACT_THREE_TRAIL_END:
			_act_three_part = "trail"
		Stage.ACT_THREE_HARBOR_INTRO, Stage.ACT_THREE_BOSS_GATE:
			_act_three_part = "harbor_intro"
		Stage.ACT_THREE_AFTER_HARBOR, Stage.ACT_THREE_SEGMENT_DONE:
			_act_three_part = "after_harbor"
	visible = true
	_prompt_label.visible = true
	_symbiote_attached = next_stage >= Stage.PANIC
	_debug_panel.visible = false

	match next_stage:
		Stage.PLAZA:
			_begin_dialogue(Stage.PLAZA, PLAZA_LINES, Stage.SWING_AWAY)
		Stage.FLASH_CONFRONTATION:
			_school_x = 685.0
			_begin_dialogue(Stage.FLASH_CONFRONTATION, FLASH_LINES, Stage.FLASH_DODGE)
		Stage.BLACK_SUIT_REVEAL:
			_begin_dialogue(Stage.BLACK_SUIT_REVEAL, BLACK_SUIT_LINES, Stage.PATROL_START)
		_:
			_enter_stage(next_stage)
	# The Venom gate stage hands control to Main's boss sandbox, which detaches
	# this node. Never touch a redraw after that handoff.
	if is_inside_tree():
		queue_redraw()


func _process(delta: float) -> void:
	_clock += delta
	if is_instance_valid(_debug_panel) and _debug_panel.visible:
		queue_redraw()
		return
	_stage_timer += delta
	_fade_alpha = move_toward(_fade_alpha, 0.0, delta * 2.8)
	_footstep_cooldown = maxf(0.0, _footstep_cooldown - delta)
	if _stage == Stage.OFFICE:
		if _office_peter_entry_started:
			_office_peter_entry_progress = minf(1.0, _office_peter_entry_progress + delta / 0.9)
		if _office_harry_exit_started:
			_office_harry_exit_progress = minf(1.0, _office_harry_exit_progress + delta / 0.85)
	if _notice_timer > 0.0:
		_notice_timer = maxf(0.0, _notice_timer - delta)
		_notice_label.visible = _notice_timer > 0.0

	if _dialogue_active:
		_update_typewriter(delta)
		if _is_story_confirm_just_pressed():
			if _dialogue_label.visible_characters != -1 and _dialogue_label.visible_characters < _dialogue_full_text.length():
				_dialogue_label.visible_characters = _dialogue_full_text.length()
				_typewriter_last_tick = _dialogue_full_text.length()
			else:
				_advance_dialogue()
	else:
		match _stage:
			Stage.SWING_AWAY:
				if _stage_timer >= 3.25 or _is_story_confirm_just_pressed(): _enter_stage(Stage.PETER_ROOFTOP)
			Stage.PETER_ROOFTOP:
				if _stage_timer >= 4.7 or _is_story_confirm_just_pressed(): _enter_stage(Stage.RETURN_TO_OSCORP)
			Stage.RETURN_TO_OSCORP:
				if _stage_timer >= 2.9 or _is_story_confirm_just_pressed(): _enter_stage(Stage.LOBBY)
			Stage.EVENING:
				if _stage_timer >= 2.9 or _is_story_confirm_just_pressed(): _enter_stage(Stage.NIGHT_ENTRY)
			Stage.STEALTH:
				_process_stealth(delta)
			Stage.TANK_BREAK:
				if _stage_timer >= 3.8 or _is_story_confirm_just_pressed():
					_symbiote_attached = true
					_enter_stage(Stage.PANIC)
			Stage.ESCAPE:
				if _stage_timer >= 2.9 or _is_story_confirm_just_pressed(): _enter_stage(Stage.ACT_ONE)
			Stage.ACT_ONE:
				_update_title_typewriter(delta)
				if _is_story_confirm_just_pressed() and not _ending_acknowledged:
					_ending_acknowledged = true
					_dialogue_label.visible_characters = _dialogue_full_text.length()
					_prompt_label.text = "АКТ I НАЧАЛСЯ"
					act_one_started.emit()
					_enter_stage(Stage.NIGHT_FLIGHT_HOME)
			Stage.NIGHT_FLIGHT_HOME:
				if _stage_timer >= 4.7 or _is_story_confirm_just_pressed(): _enter_stage(Stage.HOME_WINDOW)
			Stage.HOME_WINDOW:
				if _stage_timer >= 3.8 or _is_story_confirm_just_pressed(): _enter_stage(Stage.HOME_ROOM)
			Stage.BEDTIME:
				if _stage_timer >= 4.0 or _is_story_confirm_just_pressed(): _enter_stage(Stage.MORNING_FLIGHT)
			Stage.MORNING_FLIGHT:
				if _stage_timer >= 4.2 or _is_story_confirm_just_pressed(): _enter_stage(Stage.SCHOOL_ENTRY)
			Stage.SCHOOL_ENTRY:
				if _stage_timer >= 2.8 or _is_story_confirm_just_pressed(): _enter_stage(Stage.SCHOOL_CORRIDOR)
			Stage.SCHOOL_CORRIDOR:
				_process_school_corridor(delta, false)
			Stage.FLASH_DODGE:
				if _stage_timer >= 1.15 or _is_story_confirm_just_pressed(): _enter_stage(Stage.FLASH_PROMPT)
			Stage.FLASH_PROMPT:
				if _is_story_confirm_just_pressed():
					_enter_stage(Stage.FLASH_HIT)
			Stage.FLASH_HIT:
				if _stage_timer >= 1.55 or _is_story_confirm_just_pressed(): _enter_stage(Stage.FLASH_REACTION)
			Stage.FLASH_REACTION:
				if _stage_timer >= 2.35 or _is_story_confirm_just_pressed(): _enter_stage(Stage.SCHOOL_AFTER_FLASH)
			Stage.SCHOOL_AFTER_FLASH:
				_process_school_corridor(delta, true)
			Stage.SCHOOL_DISMISSAL:
				if _stage_timer >= 2.2 or _is_story_confirm_just_pressed(): _enter_stage(Stage.ROOFTOP_SUIT)
			Stage.ROOFTOP_SUIT:
				if _stage_timer >= 5.0 or _is_story_confirm_just_pressed(): _enter_stage(Stage.BLACK_SUIT_REVEAL)
			Stage.PATROL_START:
				if _stage_timer >= 3.0 and not _patrol_started_emitted:
					_patrol_started_emitted = true
					symbiote_patrol_started.emit()
			Stage.VENOM_PROMPT:
				if _is_story_confirm_just_pressed():
					_enter_stage(Stage.VENOM_KILL)
			Stage.VENOM_KILL:
				if _stage_timer >= 1.65 or _is_story_confirm_just_pressed():
					_enter_stage(Stage.VENOM_REALIZATION)
			Stage.BUGLE_ENTRY:
				if _stage_timer >= 2.8 or _is_story_confirm_just_pressed():
					_enter_stage(Stage.BUGLE_SCENE)
			Stage.BUGLE_EXIT:
				if _stage_timer >= 3.2 or _is_story_confirm_just_pressed():
					_finish_venom_bugle_story()
			Stage.ACT_TWO_BELL_PROMPT:
				if _is_story_confirm_just_pressed():
					_enter_stage(Stage.ACT_TWO_BELL_RING)
			Stage.ACT_TWO_BELL_RING:
				if _stage_timer >= 3.4 or _is_story_confirm_just_pressed():
					_enter_stage(Stage.ACT_TWO_SYMBIOTE_ESCAPE)
			Stage.ACT_TWO_SYMBIOTE_ESCAPE:
				if _stage_timer >= 3.2 or _is_story_confirm_just_pressed():
					_enter_stage(Stage.ACT_TWO_VENOM_BIRTH)
			Stage.ACT_TWO_VENOM_BIRTH:
				if (_stage_timer >= 7.8 or _is_story_confirm_just_pressed()) and not _dialogue_active:
					_venom_birth_revealed = true
					_begin_dialogue(Stage.ACT_TWO_VENOM_BIRTH, ACT_TWO_VENOM_BIRTH_LINES, Stage.ACT_TWO_CARD)
			Stage.ACT_TWO_CARD:
				_update_title_typewriter(delta)
				if _is_story_confirm_just_pressed():
					_finish_act_two_segment()
			Stage.ACT_THREE_HUNT:
				if _stage_timer >= 2.8 or _is_story_confirm_just_pressed():
					_begin_dialogue(Stage.ACT_THREE_HUNT, ACT_THREE_HUNT_LINES, Stage.ACT_THREE_AMBUSH)
			Stage.ACT_THREE_AMBUSH:
				if Input.is_action_just_pressed("web_zip") or Input.is_action_just_pressed("jump"):
					_ambush_dodged = true
					_enter_stage(Stage.ACT_THREE_STANDOFF)
				elif _stage_timer >= 2.35 or _is_story_confirm_just_pressed():
					_ambush_dodged = false
					_enter_stage(Stage.ACT_THREE_STANDOFF)
			Stage.ACT_THREE_STANDOFF:
				if _stage_timer >= 3.15 or _is_story_confirm_just_pressed():
					_begin_dialogue(Stage.ACT_THREE_STANDOFF, ACT_THREE_STANDOFF_LINES, Stage.ACT_THREE_CARD)
			Stage.ACT_THREE_CARD:
				_update_title_typewriter(delta)
				if _is_story_confirm_just_pressed():
					_finish_act_three_segment()
			Stage.ACT_THREE_CHASE:
				_process_act_three_chase(delta)
			Stage.ACT_THREE_SEGMENT_DONE:
				if _stage_timer >= 3.0:
					_finish_act_three_segment()
			Stage.ACT_FOUR_SCAN:
				_process_echo_scan()
			Stage.ACT_FOUR_STEALTH:
				_process_echo_stealth(delta)
			Stage.ACT_FOUR_AEGIS:
				_process_aegis(delta)
			Stage.ACT_FOUR_CARD:
				_update_title_typewriter(delta)
				if _is_story_confirm_just_pressed():
					_finish_act_four_segment()
			Stage.ACT_FIVE_RAIDS:
				_process_vibe_raids(delta)
			Stage.ACT_FIVE_INVESTIGATION:
				_process_clue_search(delta)
			Stage.ACT_FIVE_MEETING:
				_process_shocker_meeting(delta)
			Stage.ACT_FIVE_MISTAKE:
				_process_mistake_choice(delta)
			Stage.ACT_FIVE_CARD:
				_update_title_typewriter(delta)
				if _is_story_confirm_just_pressed():
					_finish_act_five_segment()
	queue_redraw()


func _is_story_confirm_just_pressed() -> bool:
	return (
		Input.is_action_just_pressed("confirm")
		or Input.is_action_just_pressed("attack")
		or Input.is_action_just_pressed("jump")
	)


func _update_typewriter(delta: float) -> void:
	var total := _dialogue_full_text.length()
	if total <= 0 or _dialogue_label.visible_characters >= total: return
	_typewriter_progress = minf(float(total), _typewriter_progress + delta * 43.0)
	var target := int(_typewriter_progress)
	if target > maxi(0, _dialogue_label.visible_characters):
		_dialogue_label.visible_characters = target
		if target >= _typewriter_last_tick + 3:
			_play_story_sfx("dialogue_tick", 0.04, -24.0)
			_typewriter_last_tick = target


func _update_title_typewriter(delta: float) -> void:
	var total := _dialogue_full_text.length()
	if total <= 0 or _dialogue_label.visible_characters >= total: return
	_title_type_progress = minf(float(total), _title_type_progress + delta * 30.0)
	var target := int(_title_type_progress)
	_dialogue_label.visible_characters = target
	if target >= _typewriter_last_tick + 4:
		_play_story_sfx("dialogue_tick", 0.03, -26.0)
		_typewriter_last_tick = target


func _begin_dialogue(visual_stage: Stage, lines: Array, after_stage: Stage) -> void:
	_stage = visual_stage
	_stage_timer = 0.0
	_dialogue_lines = lines
	_dialogue_index = 0
	_dialogue_after = after_stage
	_dialogue_active = true
	_dialogue_panel.visible = true
	_stealth_hint_label.visible = false
	_mission_label.visible = false
	_alert_back.visible = false
	_alert_fill.visible = false
	_prompt_label.text = "ENTER — продолжить"
	_set_chapter_title()
	_show_dialogue_line()


func _show_dialogue_line() -> void:
	if _dialogue_index < 0 or _dialogue_index >= _dialogue_lines.size(): return
	var line: Dictionary = _dialogue_lines[_dialogue_index]
	_speaker_label.text = String(line.get("speaker", ""))
	_dialogue_full_text = String(line.get("text", ""))
	_dialogue_label.text = _dialogue_full_text
	_dialogue_label.visible_characters = 0
	_typewriter_progress = 0.0
	_typewriter_last_tick = 0
	# Character blocking is a one-shot cue, not part of the typewriter animation.
	if _stage == Stage.OFFICE:
		if _dialogue_index >= 2 and not _office_peter_entry_started:
			_office_peter_entry_started = true
			_office_peter_entry_progress = 0.0
		if _dialogue_index >= 4 and not _office_harry_exit_started:
			_office_harry_exit_started = true
			_office_harry_exit_progress = 0.0


func _advance_dialogue() -> void:
	if not _dialogue_active: return
	_dialogue_index += 1
	if _dialogue_index < _dialogue_lines.size():
		_show_dialogue_line()
	else:
		_dialogue_active = false
		_enter_stage(_dialogue_after)


func _hide_finished_story() -> void:
	# Hide the transition immediately. The main controller restores gameplay;
	# its watchdog is a fallback if a signal connection is ever lost.
	_return_city_button.visible = false
	_dialogue_active = false
	_dialogue_panel.visible = false
	_mission_label.visible = false
	_stealth_hint_label.visible = false
	_prompt_label.visible = false
	visible = false


func _finish_venom_bugle_story() -> void:
	if _venom_bugle_finished_emitted:
		return
	_venom_bugle_finished_emitted = true
	_hide_finished_story()
	venom_bugle_story_finished.emit()


func _finish_act_two_segment() -> void:
	if _act_two_finished_emitted:
		return
	_act_two_finished_emitted = true
	_dialogue_label.visible_characters = _dialogue_full_text.length()
	_hide_finished_story()
	act_two_story_finished.emit()


func _finish_act_three_segment() -> void:
	if _act_three_finished_emitted:
		return
	_act_three_finished_emitted = true
	_dialogue_label.visible_characters = _dialogue_full_text.length()
	_hide_finished_story()
	act_three_story_finished.emit()


func _finish_act_four_segment() -> void:
	if _act_four_finished_emitted:
		return
	_act_four_finished_emitted = true
	_dialogue_label.visible_characters = _dialogue_full_text.length()
	_hide_finished_story()
	act_four_story_finished.emit()


func _finish_act_five_segment() -> void:
	if _act_five_finished_emitted:
		return
	_act_five_finished_emitted = true
	_dialogue_label.visible_characters = _dialogue_full_text.length()
	_hide_finished_story()
	act_five_story_finished.emit()


func _process_vibe_raids(delta: float) -> void:
	_vibe_feedback_timer = maxf(0.0, _vibe_feedback_timer - delta)
	var direction := Input.get_axis("move_left", "move_right")
	_update_act_five_hero_motion(direction)
	_vibe_player_x = clampf(_vibe_player_x + direction * 235.0 * delta, 120.0, 1120.0)
	if _vibe_pickup_phase > 0 and _vibe_pickup_phase < 3:
		_vibe_pickup_timer += delta
		if _vibe_pickup_phase == 1 and _vibe_pickup_timer >= 0.8:
			_vibe_pickup_phase = 2
			_vibe_feedback = "ИЗЛУЧАТЕЛЬ ЛЕЖИТ НА ЗЕМЛЕ"
			_vibe_feedback_timer = 2.0
		if _vibe_pickup_phase == 2:
			if absf(_vibe_player_x - _vibe_pickup_x) <= 94.0 and (Input.is_action_just_pressed("web_shot") or Input.is_action_just_pressed("attack") or Input.is_action_just_pressed("confirm")):
				_vibe_pickup_phase = 3
				_vibe_emitter_collected = true
				_vibe_feedback = "ВИБРОИЗЛУЧАТЕЛЬ ЗАКРЕПЛЁН НА ПОЯСЕ"
				_vibe_feedback_timer = 1.5
				_stealth_hint_label.visible = false
				_mission_label.visible = false
				_play_story_sfx("web_snap", 0.02, -4.0)
				_play_story_sfx("metal_clang", 0.03, -13.0)
				vibro_emitter_collected.emit()
				_begin_dialogue(Stage.ACT_FIVE_RAIDS, ACT_FIVE_RAIDS_LINES, Stage.ACT_FIVE_INVESTIGATION)
			elif Input.is_action_just_pressed("web_shot") or Input.is_action_just_pressed("attack") or Input.is_action_just_pressed("confirm"):
				_vibe_feedback = "ПОДОЙДИ БЛИЖЕ К УПАВШЕМУ ИЗЛУЧАТЕЛЮ"
				_vibe_feedback_timer = 1.0
			queue_redraw()
			return
		queue_redraw()
		return
	if _vibe_pulse_timer > 0.0:
		if Input.is_action_just_pressed("jump") or Input.is_action_just_pressed("web_zip") or Input.is_action_just_pressed("move_down"):
			_vibe_pulse_timer = 0.0
			_vibe_clock = 0.0
			_vibe_dodges += 1
			_vibe_feedback = "ИМПУЛЬС ПРОЙДЕН  •  %d / 3" % _vibe_dodges
			_vibe_feedback_timer = 0.9
			_play_story_sfx("wind_rush", 0.03, -9.0)
			if _vibe_dodges >= 3:
				_vibe_pickup_phase = 1
				_vibe_pickup_timer = 0.0
				_vibe_emitter_collected = false
				_vibe_feedback = "БАНДИТ ПОТЕРЯЛ РАВНОВЕСИЕ — ИЗЛУЧАТЕЛЬ УПАЛ"
				_vibe_feedback_timer = 1.8
				_mission_label.visible = true
				_mission_label.text = "ЗАБЕРИ УПАВШИЙ НАРУЧНЫЙ ВИБРОИЗЛУЧАТЕЛЬ"
				_stealth_hint_label.text = "A / D — ПОДОЙТИ К УСТРОЙСТВУ    K / ПКМ — ПОДЦЕПИТЬ ПАУТИНОЙ"
				_stealth_hint_label.visible = true
		else:
			_vibe_pulse_timer -= delta
			if _vibe_pulse_timer <= 0.0:
				_vibe_pulse_timer = 0.0
				_vibe_clock = 0.0
				_vibe_feedback = "ИМПУЛЬС ЗАДЕЛ — ПРЫГАЙ ВОВРЕМЯ!"
				_vibe_feedback_timer = 1.0
				_vibe_player_x = maxf(120.0, _vibe_player_x - 70.0)
				_play_story_sfx("pulse_hit", 0.04, -10.0)
	else:
		_vibe_clock += delta
		if _vibe_clock >= 1.25:
			_vibe_clock = 0.0
			_vibe_pulse_timer = 0.75
			_play_story_sfx("vibration_shot", 0.03, -8.0)
	queue_redraw()


func _update_act_five_hero_motion(direction: float) -> void:
	_act_five_hero_moving = absf(direction) > 0.08
	if _act_five_hero_moving:
		_act_five_hero_facing = 1 if direction > 0.0 else -1


func _process_clue_search(delta: float) -> void:
	_clue_feedback_timer = maxf(0.0, _clue_feedback_timer - delta)
	var direction := Input.get_axis("move_left", "move_right")
	_update_act_five_hero_motion(direction)
	_clue_player_x = clampf(_clue_player_x + direction * 255.0 * delta, 120.0, 1140.0)
	if Input.is_action_just_pressed("web_shot") or Input.is_action_just_pressed("attack") or Input.is_action_just_pressed("confirm"):
		var spots := [280.0, 640.0, 1000.0]
		var target_x: float = spots[_clue_found]
		if absf(_clue_player_x - target_x) <= 115.0:
			_clue_found += 1
			_clue_feedback = "УЛИКА %d / 3" % _clue_found
			_clue_feedback_timer = 1.0
			_play_story_sfx("web_snap", 0.03, -6.0)
			_play_story_sfx("soft_transition", 0.03, -12.0)
			if _clue_found >= 3:
				_mission_label.visible = false
				_stealth_hint_label.visible = false
				_begin_dialogue(Stage.ACT_FIVE_INVESTIGATION, ACT_FIVE_INVESTIGATION_LINES, Stage.ACT_FIVE_MEETING)
		else:
			_clue_feedback = "ПОДОЙДИ К СЛЕДУ ВИБРАЦИИ"
			_clue_feedback_timer = 1.1
			_play_story_sfx("security_alert", 0.04, -15.0)
	queue_redraw()


func _process_shocker_meeting(delta: float) -> void:
	_shock_feedback_timer = maxf(0.0, _shock_feedback_timer - delta)
	_shock_push_timer = maxf(0.0, _shock_push_timer - delta)
	var direction := Input.get_axis("move_left", "move_right")
	_update_act_five_hero_motion(direction)
	_shock_player_x = clampf(_shock_player_x + direction * 285.0 * delta, 110.0, 1150.0)
	if _shock_push_timer <= 0.0 and absf(_shock_player_x - 940.0) <= 165.0:
		_shock_push_timer = 1.6
		_shock_player_x = maxf(110.0, _shock_player_x - 150.0)
		_shock_feedback = "ВИБРАЦИОННЫЙ ТОЛЧОК — БЕЙ ПАУТИНОЙ"
		_shock_feedback_timer = 1.15
		_play_story_sfx("gauntlet_hit", 0.04, -8.0)
	if Input.is_action_just_pressed("web_shot") or Input.is_action_just_pressed("attack") or Input.is_action_just_pressed("confirm"):
		if absf(_shock_player_x - 940.0) <= 210.0:
			_shock_hits += 1
			_shock_feedback = "ПОПАДАНИЕ %d / 3" % _shock_hits
			_shock_feedback_timer = 0.95
			_play_story_sfx("web_snap", 0.03, -5.0)
			if _shock_hits >= 3:
				_mission_label.visible = false
				_stealth_hint_label.visible = false
				_play_story_sfx("vibration_shot", 0.02, -6.0)
				_begin_dialogue(Stage.ACT_FIVE_MEETING, ACT_FIVE_MEETING_LINES, Stage.ACT_FIVE_MISTAKE)
		else:
			_shock_feedback = "СЛИШКОМ ДАЛЕКО — ПОДОЙДИ БЛИЖЕ"
			_shock_feedback_timer = 0.95
			_play_story_sfx("security_alert", 0.04, -16.0)
	queue_redraw()


func _process_mistake_choice(delta: float) -> void:
	_branch_feedback_timer = maxf(0.0, _branch_feedback_timer - delta)
	if _mistake_phase == "choice":
		_mistake_timer = maxf(0.0, _mistake_timer - delta)
		if _mistake_choice.is_empty():
			if Input.is_action_just_pressed("jump") or Input.is_action_just_pressed("move_down"):
				_mistake_choice = "help"
				_mistake_feedback = "ТЫ ВЫБРАЛ ЛЮДЕЙ — ШОКЕР УХОДИТ"
				_play_story_sfx("soft_transition", 0.03, -8.0)
			elif Input.is_action_just_pressed("web_shot") or Input.is_action_just_pressed("attack"):
				_mistake_choice = "chase"
				_mistake_feedback = "ТЫ БРОСИЛСЯ ЗА ШОКЕРОМ"
				_play_story_sfx("wind_rush", 0.03, -8.0)
			elif _mistake_timer <= 0.0:
				_mistake_choice = "chase"
				_mistake_feedback = "ШОКЕР ПОЧТИ СКРЫЛСЯ — ТЫ ПРОДОЛЖАЕШЬ ПОГОНЮ"
			if not _mistake_choice.is_empty():
				if not _act_five_choice_recorded:
					_act_five_choice_recorded = true
					act_five_choice_recorded.emit(_mistake_choice)
				_mistake_hold = 0.0
		if not _mistake_choice.is_empty():
			_mistake_hold += delta
			if _mistake_hold >= 1.1:
				_mistake_phase = "rescue" if _mistake_choice == "help" else "chase"
				_branch_player_x = 150.0 if _mistake_choice == "help" else 850.0
				_branch_rescue_count = 0
				_branch_shocker_hits = 0
				_branch_shocker_dodges = 0
				_branch_pulse_clock = 0.90
				_branch_pulse_timer = 0.0
				_branch_feedback = ""
				_branch_feedback_timer = 0.0
				_act_five_hero_moving = false
				_mission_label.visible = true
				_stealth_hint_label.visible = true
				if _mistake_phase == "rescue":
					_mission_label.text = "СПАСЕНИЕ  |  ОСВОБОДИ ТРЁХ ЛЮДЕЙ ПОД ЗАВАЛОМ"
					_stealth_hint_label.text = "A / D — ДВИЖЕНИЕ    K / ПКМ — ОСВОБОДИТЬ ПАУТИНОЙ"
				else:
					_mission_label.text = "ПОГОНЯ  |  УВЕРНИСЬ ОТ ДВУХ ВИБРОВОЛН И ВЫВЕДИ ПЕРЧАТКИ ИЗ СТРОЯ"
					_stealth_hint_label.text = "A / D — ДВИЖЕНИЕ    SPACE — ПРЫЖОК ЧЕРЕЗ ВОЛНУ    K / ЛКМ — ПАУТИНА"
	elif _mistake_phase == "rescue":
		_process_mistake_rescue(delta)
	elif _mistake_phase == "chase":
		_process_mistake_chase(delta)
	queue_redraw()


func _process_mistake_rescue(delta: float) -> void:
	var direction := Input.get_axis("move_left", "move_right")
	_update_act_five_hero_motion(direction)
	_branch_player_x = clampf(_branch_player_x + direction * 285.0 * delta, 110.0, 1150.0)
	if Input.is_action_just_pressed("web_shot") or Input.is_action_just_pressed("attack") or Input.is_action_just_pressed("confirm"):
		var rescue_targets := [222.0, 354.0, 478.0]
		var target_x: float = rescue_targets[_branch_rescue_count]
		if absf(_branch_player_x - target_x) <= 128.0:
			_branch_rescue_count += 1
			_branch_feedback = "ПАУТИНА ЗАКРЕПЛЕНА  •  ЧЕЛОВЕК %d / 3 ОСВОБОЖДЁН" % _branch_rescue_count
			_branch_feedback_timer = 1.0
			_play_story_sfx("web_snap", 0.03, -5.0)
			_play_story_sfx("metal_clang", 0.025, -13.0)
			if _branch_rescue_count >= 3:
				_mission_label.visible = false
				_stealth_hint_label.visible = false
				_act_five_hero_moving = false
				_begin_dialogue(Stage.ACT_FIVE_MISTAKE, ACT_FIVE_HELP_RESULT_LINES, Stage.ACT_FIVE_PREPARATION)
		else:
			_branch_feedback = "ПОДОЙДИ БЛИЖЕ К ЗАВАЛУ"
			_branch_feedback_timer = 0.9
			_play_story_sfx("security_alert", 0.03, -16.0)


func _process_mistake_chase(delta: float) -> void:
	var direction := Input.get_axis("move_left", "move_right")
	_update_act_five_hero_motion(direction)
	_branch_player_x = clampf(_branch_player_x + direction * 315.0 * delta, 110.0, 900.0)
	if _branch_shocker_dodges < 2:
		if _branch_pulse_timer > 0.0:
			if Input.is_action_just_pressed("jump") or Input.is_action_just_pressed("web_zip") or Input.is_action_just_pressed("move_down"):
				_branch_pulse_timer = 0.0
				_branch_shocker_dodges += 1
				_branch_pulse_clock = 0.0
				_branch_feedback = "ВОЛНА ПРОЙДЕНА  •  %d / 2" % _branch_shocker_dodges
				_branch_feedback_timer = 0.85
				_play_story_sfx("wind_rush", 0.03, -8.0)
			else:
				_branch_pulse_timer = maxf(0.0, _branch_pulse_timer - delta)
				if _branch_pulse_timer <= 0.0:
					_branch_player_x = maxf(110.0, _branch_player_x - 76.0)
					_branch_pulse_clock = 0.45
					_branch_feedback = "УДАРНАЯ ВОЛНА! УХОДИ ВВЕРХ"
					_branch_feedback_timer = 1.0
					_play_story_sfx("vibration_shot", 0.04, -9.0)
		else:
			_branch_pulse_clock += delta
			if _branch_pulse_clock >= 1.8:
				_branch_pulse_timer = 0.78
				_branch_pulse_clock = 0.0
				_play_story_sfx("vibration_shot", 0.03, -7.0)
	if Input.is_action_just_pressed("web_shot") or Input.is_action_just_pressed("attack"):
		if _branch_shocker_dodges < 2:
			_branch_feedback = "СНАЧАЛА УВЕРНИСЬ ОТ ДВУХ ВИБРОВОЛН"
			_branch_feedback_timer = 0.9
		elif absf(_branch_player_x - 1020.0) <= 190.0:
			_branch_shocker_hits += 1
			_branch_feedback = "ПЕРЧАТКИ ПОД ПАУТИНОЙ  •  %d / 3" % _branch_shocker_hits
			_branch_feedback_timer = 0.9
			_play_story_sfx("web_snap", 0.03, -5.0)
			_play_story_sfx("gauntlet_hit", 0.03, -11.0)
			if _branch_shocker_hits >= 3:
				_mission_label.visible = false
				_stealth_hint_label.visible = false
				_act_five_hero_moving = false
				_begin_dialogue(Stage.ACT_FIVE_MISTAKE, ACT_FIVE_CHASE_RESULT_LINES, Stage.ACT_FIVE_PREPARATION)
		else:
			_branch_feedback = "ШОКЕР СЛИШКОМ ДАЛЕКО — ДОГОНЯЙ"
			_branch_feedback_timer = 0.9


func _process_echo_scan() -> void:
	if Input.is_action_just_pressed("web_shot") or Input.is_action_just_pressed("confirm") or Input.is_action_just_pressed("attack"):
		_echo_scan_step = mini(_echo_scan_step + 1, 3)
		_play_story_sfx("resonance", 0.03, -7.0)
		_play_story_sfx("dialogue_tick", 0.02, -22.0)
		if _echo_scan_step >= 3:
			_echo_scan_step = 3
			_begin_dialogue(Stage.ACT_FOUR_EDDIE, ACT_FOUR_EDDIE_LINES, Stage.ACT_FOUR_FACILITY)


func _process_echo_stealth(delta: float) -> void:
	var direction := Input.get_axis("move_left", "move_right")
	_echo_player_x = clampf(_echo_player_x + direction * 225.0 * delta, 110.0, 1160.0)
	_echo_stealth_feedback_timer = maxf(0.0, _echo_stealth_feedback_timer - delta)
	_echo_player_air_timer = maxf(0.0, _echo_player_air_timer - delta)
	_echo_beam_clock += delta
	if Input.is_action_just_pressed("jump") or Input.is_action_just_pressed("web_zip"):
		_echo_player_air_timer = 0.78
		_play_story_sfx("wind_rush", 0.04, -11.0)
	if Input.is_action_just_pressed("web_shot"):
		var targets := [300.0, 640.0, 980.0]
		var target_x: float = targets[_echo_beacons_disabled]
		if absf(_echo_player_x - target_x) <= 112.0:
			_echo_beacons_disabled += 1
			_echo_stealth_feedback = "ИЗЛУЧАТЕЛЬ %d / 3 ОТКЛЮЧЁН" % _echo_beacons_disabled
			_echo_stealth_feedback_timer = 1.0
			_play_story_sfx("web_snap", 0.03, -6.0)
			_play_story_sfx("soft_transition", 0.03, -12.0)
			if _echo_beacons_disabled >= 3:
				_mission_label.visible = false
				_stealth_hint_label.visible = false
				_enter_stage(Stage.ACT_FOUR_AEGIS)
		else:
			_echo_stealth_feedback = "ПОДОЙДИ БЛИЖЕ К КРАСНОМУ УЗЛУ"
			_echo_stealth_feedback_timer = 1.15
			_play_story_sfx("security_alert", 0.04, -15.0)
	if _echo_beam_clock >= 3.4:
		_echo_beam_clock = 0.0
		if _echo_player_air_timer <= 0.0:
			_echo_player_x = maxf(115.0, _echo_player_x - 82.0)
			_echo_stealth_feedback = "ИМПУЛЬС ПРОШЁЛ ПО ПОЛУ — ПРЫГАЙ ЧЕРЕЗ СЛЕДУЮЩИЙ"
			_echo_stealth_feedback_timer = 1.25
			_play_story_sfx("pulse_hit", 0.04, -13.0)
		else:
			_echo_stealth_feedback = "ИМПУЛЬС ПРОЙДЕН"
			_echo_stealth_feedback_timer = 0.75
	queue_redraw()


func _process_aegis(delta: float) -> void:
	_aegis_timer -= delta
	_aegis_feedback_timer = maxf(0.0, _aegis_feedback_timer - delta)
	_aegis_hit_flash = maxf(0.0, _aegis_hit_flash - delta)
	var direction := Input.get_axis("move_left", "move_right")
	_aegis_player_x = clampf(_aegis_player_x + direction * 260.0 * delta, 180.0, 900.0)
	if _aegis_phase == 0:
		if _aegis_timer <= 0.0:
			_aegis_phase = 1
			_aegis_timer = 0.78
			_aegis_dodged = false
			_play_story_sfx("resonance", 0.02, -5.0)
	elif _aegis_phase == 1:
		if Input.is_action_just_pressed("jump") or Input.is_action_just_pressed("web_zip"):
			_aegis_dodged = true
			_aegis_feedback = "ИМПУЛЬС ПРОЙДЕН!"
			_aegis_feedback_timer = 0.65
			_play_story_sfx("wind_rush", 0.03, -8.0)
		if _aegis_timer <= 0.0:
			if not _aegis_dodged:
				_aegis_player_x = maxf(185.0, _aegis_player_x - 70.0)
				_aegis_feedback = "УДАРНАЯ ВОЛНА! СМЕСТИСЬ И ПРИГОТОВЬСЯ"
				_aegis_feedback_timer = 0.9
				_play_story_sfx("pulse_hit", 0.03, -7.0)
			_aegis_phase = 2
			_aegis_timer = 1.35
			_play_story_sfx("metal_clang", 0.03, -7.0)
	elif _aegis_phase == 2:
		if Input.is_action_just_pressed("web_shot") or Input.is_action_just_pressed("attack"):
			if absf(_aegis_player_x - 1010.0) > 360.0:
				_aegis_feedback = "ПОДОЙДИ БЛИЖЕ К РЕАКТОРУ A7"
				_aegis_feedback_timer = 0.92
			else:
				_aegis_hp = maxi(0, _aegis_hp - 1)
				_aegis_hit_flash = 0.24
				_aegis_feedback = "ЯДРО ПОВРЕЖДЕНО  •  %d / 5" % (5 - _aegis_hp)
				_aegis_feedback_timer = 0.82
				_play_story_sfx("web_snap", 0.02, -4.0)
				_play_story_sfx("metal_crash", 0.03, -12.0)
				if _aegis_hp <= 0:
					_play_story_sfx("comic_impact", 0.02, -3.0)
					_begin_dialogue(Stage.ACT_FOUR_ARCHIVE, ACT_FOUR_ARCHIVE_LINES, Stage.ACT_FOUR_VENOM_GATE)
				else:
					_aegis_phase = 0
					_aegis_timer = 1.42
		elif _aegis_timer <= 0.0:
			_aegis_phase = 0
			_aegis_timer = 0.72
	queue_redraw()


func _process_act_three_chase(delta: float) -> void:
	_chase_motion += delta
	_chase_step_timer += delta
	_chase_feedback_timer = maxf(0.0, _chase_feedback_timer - delta)
	var completed := false
	match _chase_step:
		0:
			completed = Input.is_action_just_pressed("jump") or Input.is_action_just_pressed("web_zip")
			_stealth_hint_label.text = "ПРОВАЛ МЕЖДУ КРЫШАМИ  •  SPACE / W / SHIFT — ПРЫГНУТЬ"
		1:
			completed = Input.is_action_just_pressed("web_shot") or Input.is_action_just_pressed("web_pull")
			_stealth_hint_label.text = "ПРОЛЁТ КРАНА  •  K / ПКМ / E — ЗАЦЕПИТЬСЯ ПАУТИНОЙ"
		2:
			completed = Input.is_action_just_pressed("web_zip") or Input.is_action_just_pressed("jump")
			_stealth_hint_label.text = "БАЛКА ПЕРЕД ТОБОЙ  •  C / SHIFT / SPACE — РЕЗКО УЙТИ ВВЕРХ"
	if completed:
		_chase_successes += 1
		_chase_feedback = ["AIR TIME!", "THWIP!", "CLEAN DODGE!"][_chase_step]
		_chase_feedback_timer = 0.82
		SoundFX.play_story_sfx("web_snap" if _chase_step == 1 else "wind_rush", 0.05, -5.0)
		if _chase_step == 0:
			SoundFX.play_story_sfx("web_swing", 0.04, -9.0)
		_advance_chase_step()
	elif _chase_step_timer >= 2.05:
		_chase_feedback = "KEEP MOVING!"
		_chase_feedback_timer = 0.7
		SoundFX.play_story_sfx("comic_impact", 0.03, -13.0)
		_advance_chase_step()


func _advance_chase_step() -> void:
	_chase_step += 1
	_chase_step_timer = 0.0
	if _chase_step >= 3:
		_begin_dialogue(Stage.ACT_THREE_TRAIL_END, ACT_THREE_TRAIL_END_LINES, Stage.ACT_THREE_SEGMENT_DONE)


func _enter_stage(next_stage: Stage) -> void:
	_stage = next_stage
	_stage_timer = 0.0
	_dialogue_active = false
	if is_instance_valid(_return_city_button):
		_return_city_button.visible = false
	_dialogue_panel.visible = false
	_stealth_hint_label.visible = false
	_notice_label.visible = false
	_notice_timer = 0.0
	_fade_alpha = 0.92
	_set_chapter_title()
	match _stage:
		Stage.PLAZA:
			_set_story_ambience("city")
			_begin_dialogue(Stage.PLAZA, PLAZA_LINES, Stage.SWING_AWAY)
		Stage.SWING_AWAY:
			_set_story_ambience("city")
			_play_story_sfx("web_swing", 0.02, -7.0)
			_play_story_sfx("web_release", 0.02, -14.0)
			_mission_label.visible = true
			_mission_label.text = "ЧЕЛОВЕК-ПАУК  |  УЛЕТАЕТ С ПЛОЩАДИ OSCORP"
		Stage.PETER_ROOFTOP:
			_play_story_sfx("cloth", 0.02, -12.0)
			_mission_label.visible = true
			_mission_label.text = "КРЫША СОСЕДНЕГО ДОМА  |  Питер снимает костюм"
		Stage.RETURN_TO_OSCORP:
			_play_story_sfx("web_swing", 0.03, -8.0)
			_play_story_sfx("web_release", 0.04, -15.0)
			_mission_label.visible = true
			_mission_label.text = "ПИТЕР ПАРКЕР  |  ВОЗВРАЩАЕТСЯ В OSCORP"
		Stage.LOBBY:
			_play_story_sfx("door_open", 0.04, -9.0)
			_set_story_ambience("city")
			_begin_dialogue(Stage.LOBBY, LOBBY_LINES, Stage.OFFICE)
		Stage.OFFICE:
			_office_peter_entry_started = false
			_office_peter_entry_progress = 0.0
			_office_harry_exit_started = false
			_office_harry_exit_progress = 0.0
			_begin_dialogue(Stage.OFFICE, OFFICE_LINES, Stage.LAB)
		Stage.LAB:
			_play_story_sfx("door_close", 0.04, -11.0)
			_set_story_ambience("lab")
			_begin_dialogue(Stage.LAB, LAB_LINES, Stage.EVENING)
		Stage.EVENING:
			_play_story_sfx("door_close", 0.04, -13.0)
			_set_story_ambience("city")
			_mission_label.visible = true
			_mission_label.text = "ПОЗЖЕ ВЕЧЕРОМ  |  Питер покидает Oscorp"
		Stage.NIGHT_ENTRY:
			_set_story_ambience("lab")
			_begin_dialogue(Stage.NIGHT_ENTRY, NIGHT_LINES, Stage.STEALTH)
		Stage.STEALTH:
			_peter_x = 118.0
			_peter_crouched = false
			_peter_moving = false
			_scanner_time = 0.0
			_scanner_alert = 0.0
			_scanner_cooldown = 0.0
			_tank_near = false
			_mission_label.visible = true
			_mission_label.text = "ЦЕЛЬ: пройти сканер и добраться до резервуара"
			_stealth_hint_label.text = "A / D — ДВИЖЕНИЕ     S / ↓ — ПРИГНУТЬСЯ     E — ОСМОТРЕТЬ РЕЗЕРВУАР"
			_stealth_hint_label.visible = true
			_alert_back.visible = true
			_alert_fill.visible = true
		Stage.TANK_BREAK:
			_play_story_sfx("metal_clang", 0.02, -6.0)
			_play_story_sfx("glass_break", 0.02, -6.0)
			_mission_label.visible = true
			_mission_label.text = "ОШИБКА: РЕЗЕРВУАР ПОВРЕЖДЁН"
		Stage.PANIC:
			_play_story_sfx("symbiote", 0.02, -6.0)
			_begin_dialogue(Stage.PANIC, PANIC_LINES, Stage.ESCAPE)
		Stage.ESCAPE:
			_play_story_sfx("web_swing", 0.06, -8.0)
			_mission_label.visible = true
			_mission_label.text = "НЕИЗВЕСТНЫЙ ОБРАЗЕЦ ПОКИНУЛ РЕЗЕРВУАР"
		Stage.ACT_ONE:
			_set_story_ambience("none")
			_dialogue_panel.visible = true
			_speaker_label.text = "ПРОДОЛЖЕНИЕ СЛЕДУЕТ"
			_dialogue_full_text = "Питер выбрался из Oscorp. Но теперь внутри его костюма есть нечто, чего там раньше не было."
			_dialogue_label.text = _dialogue_full_text
			_dialogue_label.visible_characters = 0
			_title_type_progress = 0.0
			_typewriter_last_tick = 0
			_prompt_label.text = "ENTER — продолжить"
			_mission_label.visible = false
		Stage.NIGHT_FLIGHT_HOME:
			_dialogue_panel.visible = false
			_set_story_ambience("city")
			_play_story_sfx("web_swing", 0.02, -7.0)
			_play_story_sfx("web_release", 0.03, -13.0)
			_mission_label.visible = true
			_mission_label.text = "ПОЗДНОЙ НОЧЬЮ  |  ПИТЕР ВОЗВРАЩАЕТСЯ ДОМОЙ"
		Stage.HOME_WINDOW:
			_play_story_sfx("door_open", 0.04, -12.0)
			_mission_label.text = "ТИХО... ТОЛЬКО БЫ НИКТО НЕ ПРОСНУЛСЯ"
		Stage.HOME_ROOM:
			_set_story_ambience("city")
			_begin_dialogue(Stage.HOME_ROOM, HOME_LINES, Stage.BEDTIME)
		Stage.BEDTIME:
			_dialogue_panel.visible = false
			_play_story_sfx("cloth", 0.04, -15.0)
			_play_story_sfx("door_close", 0.04, -17.0)
			_set_story_ambience("none")
			_mission_label.visible = true
			_mission_label.text = "НЕСКОЛЬКО ЧАСОВ СПУСТЯ..."
		Stage.MORNING_FLIGHT:
			_set_story_ambience("city")
			_play_story_sfx("web_swing", 0.03, -9.0)
			_mission_label.text = "УТРО  |  ПИТЕР СПЕШИТ В MIDTOWN HIGH"
		Stage.SCHOOL_ENTRY:
			_play_story_sfx("web_release", 0.04, -15.0)
			_mission_label.text = "MIDTOWN HIGH  |  ПИТЕР ПЕРЕОДЕЛСЯ И ИДЁТ НА УРОКИ"
		Stage.SCHOOL_CORRIDOR:
			_school_x = 145.0
			_school_facing = 1
			_school_moving = false
			_school_flash_triggered = false
			_footstep_cooldown = 0.0
			_mission_label.visible = true
			_mission_label.text = "MIDTOWN HIGH  |  ШКОЛЬНЫЙ КОРИДОР"
			_stealth_hint_label.text = "A / D ИЛИ ← / → — ИДТИ ПО КОРИДОРУ"
			_stealth_hint_label.visible = true
		Stage.FLASH_CONFRONTATION:
			_play_story_sfx("door_close", 0.04, -18.0)
		Stage.FLASH_DODGE:
			_play_story_sfx("sense", 0.02, -8.0)
			_play_story_sfx("web_zip", 0.04, -15.0)
			_mission_label.text = "ПАУЧЬЕ ЧУТЬЁ!"
		Stage.FLASH_PROMPT:
			_mission_label.text = "УДАРЬ ЕГО!  [J / ЛКМ]"
			_stealth_hint_label.text = "J / ЛКМ — УДАРИТЬ ФЛЭША"
			_stealth_hint_label.visible = true
		Stage.FLASH_HIT:
			_flash_hit_landed = true
			_play_story_sfx("heavy", 0.02, -5.0)
			_play_story_sfx("boom", 0.03, -13.0)
			_mission_label.text = "..."
		Stage.FLASH_REACTION:
			_mission_label.text = "ВЕСЬ КОРИДОР ЗАМЕР..."
		Stage.SCHOOL_AFTER_FLASH:
			_school_x = 470.0
			_school_moving = false
			_stealth_hint_label.text = "A / D ИЛИ ← / → — ПРОДОЛЖИТЬ ПУТЬ"
			_stealth_hint_label.visible = true
			_mission_label.text = "ПОСЛЕ ПОСЛЕДНЕГО УРОКА..."
		Stage.SCHOOL_DISMISSAL:
			_stealth_hint_label.visible = false
			_play_story_sfx("footstep", 0.04, -12.0)
			_mission_label.text = "ПОЗЖЕ ВЕЧЕРОМ  |  КРЫША СОСЕДНЕГО ДОМА"
		Stage.ROOFTOP_SUIT:
			_set_story_ambience("city")
			_play_story_sfx("symbiote", 0.03, -10.0)
			_mission_label.text = "ПИТЕР ДОСТАЁТ КОСТЮМ..."
		Stage.BLACK_SUIT_REVEAL:
			_play_story_sfx("symbiote", 0.02, -5.0)
			_begin_dialogue(Stage.BLACK_SUIT_REVEAL, BLACK_SUIT_LINES, Stage.PATROL_START)
		Stage.PATROL_START:
			_set_story_ambience("city")
			_dialogue_panel.visible = false
			_mission_label.visible = true
			_mission_label.text = "АКТ I  |  НОВЫЕ ВОЗМОЖНОСТИ"
			_stealth_hint_label.text = "V — УДАР ЩУПАЛЬЦЕМ     B (УДЕРЖ.) — СИМБИОТИЧЕСКИЙ ЩИТ"
			_stealth_hint_label.visible = true
			_prompt_label.text = "Чёрный костюм усиливает каждую атаку."
		Stage.VENOM_LAST_STAND:
			_set_story_ambience("none")
			_play_story_sfx("symbiote", 0.02, -8.0)
			_begin_dialogue(Stage.VENOM_LAST_STAND, VENOM_LAST_LINES, Stage.VENOM_PROMPT)
		Stage.VENOM_PROMPT:
			_dialogue_panel.visible = false
			_mission_label.visible = true
			_mission_label.text = "ВЕНОМ: УБЕЙ ЕГО!"
			_stealth_hint_label.text = "J / ЛКМ — ДОБИТЬ"
			_stealth_hint_label.visible = true
			_prompt_label.text = "Ты можешь остановиться. Или поддаться ярости."
		Stage.VENOM_KILL:
			_play_story_sfx("heavy", 0.01, -3.0)
			_play_story_sfx("boom", 0.02, -9.0)
			_mission_label.text = ""
			_stealth_hint_label.visible = false
		Stage.VENOM_REALIZATION:
			_set_story_ambience("none")
			_play_story_sfx("symbiote", 0.02, -5.0)
			_begin_dialogue(Stage.VENOM_REALIZATION, VENOM_REALIZATION_LINES, Stage.BUGLE_ENTRY)
		Stage.BUGLE_ENTRY:
			_set_story_ambience("city")
			_play_story_sfx("door_open", 0.04, -12.0)
			_mission_label.visible = true
			_mission_label.text = "DAILY BUGLE  |  НОВЫЙ ДЕНЬ, СТАРЫЕ ПРОБЛЕМЫ"
		Stage.BUGLE_SCENE:
			_begin_dialogue(Stage.BUGLE_SCENE, BUGLE_LINES, Stage.BUGLE_EXIT)
		Stage.BUGLE_EXIT:
			_dialogue_panel.visible = true
			_speaker_label.text = "DAILY BUGLE  •  ПОСЛЕДНИЙ КАДР"
			_dialogue_full_text = "Питер покидает редакцию. Впереди — открытый Нью-Йорк."
			_dialogue_label.text = _dialogue_full_text
			_dialogue_label.visible_characters = _dialogue_full_text.length()
			_mission_label.visible = false
			_stealth_hint_label.visible = false
			_prompt_label.position = Vector2(24.0, 124.0)
			_prompt_label.size = Vector2(760.0, 22.0)
			_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			_prompt_label.text = "ENTER / J / SPACE / ЛКМ — ВЕРНУТЬСЯ В ГОРОД"
			_return_city_button.visible = true
		Stage.ACT_TWO_HOME:
			_set_story_ambience("none")
			_begin_dialogue(Stage.ACT_TWO_HOME, ACT_TWO_HOME_LINES, Stage.ACT_TWO_CARD)
		Stage.ACT_TWO_EDDIE:
			_set_story_ambience("city")
			_begin_dialogue(Stage.ACT_TWO_EDDIE, ACT_TWO_EDDIE_LINES, Stage.ACT_TWO_CARD)
		Stage.ACT_TWO_HARRY:
			_set_story_ambience("lab")
			_begin_dialogue(Stage.ACT_TWO_HARRY, ACT_TWO_HARRY_LINES, Stage.ACT_TWO_CARD)
		Stage.ACT_TWO_CHURCH:
			_set_story_ambience("none")
			_begin_dialogue(Stage.ACT_TWO_CHURCH, ACT_TWO_CHURCH_LINES, Stage.ACT_TWO_BELL_PROMPT)
		Stage.ACT_TWO_BELL_PROMPT:
			_dialogue_panel.visible = false
			_mission_label.visible = true
			_mission_label.text = "СТАРАЯ ЦЕРКОВЬ  |  КОЛОКОЛ МОЖЕТ ИЗБАВИТЬ ПИТЕРА ОТ СИМБИОТА"
			_stealth_hint_label.text = "J / ЛКМ — УДАРИТЬ ПО КОЛОКОЛУ"
			_stealth_hint_label.visible = true
			_prompt_label.text = "Не дай симбиоту остановить тебя."
		Stage.ACT_TWO_BELL_RING:
			_play_story_sfx("metal_clang", 0.02, -3.0)
			_play_story_sfx("boom", 0.03, -8.0)
			_mission_label.text = "ЗВУК РАСКАТЫВАЕТСЯ ПОД СВОДАМИ..."
			_stealth_hint_label.visible = false
		Stage.ACT_TWO_SYMBIOTE_ESCAPE:
			_play_story_sfx("symbiote", 0.02, -3.0)
			_mission_label.text = "СИМБИОТ ОТДЕЛЯЕТСЯ ОТ ПИТЕРА"
		Stage.ACT_TWO_VENOM_BIRTH:
			_venom_birth_revealed = false
			_set_story_ambience("none")
			_play_story_sfx("symbiote", 0.01, -2.5)
			_mission_label.visible = true
			_mission_label.text = "СИМБИОТ ВЫБИРАЕТ НОВОГО ХОЗЯИНА"
			_stealth_hint_label.visible = false
		Stage.ACT_THREE_HUNT:
			_set_story_ambience("none")
			_mission_label.visible = true
			_mission_label.text = "АКТ III  |  КТО-ТО СЛЕДИТ ЗА ПИТЕРОМ"
		Stage.ACT_THREE_AMBUSH:
			_play_story_sfx("heavy", 0.02, -3.0)
			_mission_label.visible = true
			_mission_label.text = "ВЕНОМ АТАКУЕТ!  УЙДИ С ЛИНИИ УДАРА"
			_stealth_hint_label.text = "L / C / SHIFT — УКЛОНИТЬСЯ ОТ ЗАСАДЫ"
			_stealth_hint_label.visible = true
		Stage.ACT_THREE_STANDOFF:
			_play_story_sfx("boom", 0.02, -5.0)
			_mission_label.visible = true
			_mission_label.text = "ПИТЕР ВПЕРВЫЕ ВИДИТ НАСТОЯЩЕГО ВЕНОМА"
			_stealth_hint_label.visible = false
		Stage.ACT_THREE_CARD:
			_set_story_ambience("none")
			_dialogue_panel.visible = true
			_speaker_label.text = "ПРОДОЛЖЕНИЕ СЛЕДУЕТ"
			_dialogue_full_text = "АКТ III — ОХОТА\nЭдди Брок и симбиот вышли на след Питера. Теперь у Человека-паука нет чёрного костюма, а у его врага есть всё, чтобы использовать его слабости."
			_dialogue_label.text = _dialogue_full_text
			_dialogue_label.visible_characters = 0
			_title_type_progress = 0.0
			_typewriter_last_tick = 0
			_prompt_label.text = "ENTER / J / SPACE / ЛКМ — ВЕРНУТЬСЯ В ГОРОД"
			_prompt_label.position = Vector2(24.0, 124.0)
			_prompt_label.size = Vector2(760.0, 22.0)
			_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			_return_city_button.visible = true
			_mission_label.visible = false
			_stealth_hint_label.visible = false
		Stage.ACT_THREE_TRAIL:
			_set_story_ambience("none")
			_begin_dialogue(Stage.ACT_THREE_TRAIL, ACT_THREE_TRAIL_LINES, Stage.ACT_THREE_CHASE)
		Stage.ACT_THREE_CHASE:
			_chase_step = 0
			_chase_step_timer = 0.0
			_chase_motion = 0.0
			_chase_feedback = ""
			_mission_label.visible = true
			_mission_label.text = "ПОГОНЯ  |  НЕ ДАЙ ВЕНОМУ СКРЫТЬСЯ В ПОРТУ"
			_stealth_hint_label.text = "SPACE — ПЕРЕПРЫГНУТЬ ПРОВАЛ"
			_stealth_hint_label.visible = true
			_play_story_sfx("wind_rush", 0.03, -8.0)
		Stage.ACT_THREE_TRAIL_END:
			_set_story_ambience("none")
			_begin_dialogue(Stage.ACT_THREE_TRAIL_END, ACT_THREE_TRAIL_END_LINES, Stage.ACT_THREE_SEGMENT_DONE)
		Stage.ACT_THREE_HARBOR_INTRO:
			_set_story_ambience("none")
			_play_story_sfx("metal_crash", 0.03, -6.0)
			_begin_dialogue(Stage.ACT_THREE_HARBOR_INTRO, ACT_THREE_HARBOR_LINES, Stage.ACT_THREE_BOSS_GATE)
		Stage.ACT_THREE_BOSS_GATE:
			_set_story_ambience("none")
			_mission_label.visible = true
			_mission_label.text = "ВЕНОМ  |  НЕ ДАЙ ЕМУ ДОБРАТЬСЯ ДО РЕЗОНАТОРА"
			act_three_boss_requested.emit()
		Stage.ACT_THREE_AFTER_HARBOR:
			_set_story_ambience("none")
			_begin_dialogue(Stage.ACT_THREE_AFTER_HARBOR, ACT_THREE_AFTER_HARBOR_LINES, Stage.ACT_THREE_SEGMENT_DONE)
		Stage.ACT_THREE_SEGMENT_DONE:
			_set_story_ambience("none")
			_dialogue_panel.visible = true
			_speaker_label.text = "ПОСЛЕ RED HOOK"
			_dialogue_full_text = "Питер возвращается в Нью-Йорк. Но Эдди Брок и симбиот всё ещё где-то там."
			_dialogue_label.text = _dialogue_full_text
			_dialogue_label.visible_characters = _dialogue_full_text.length()
			_prompt_label.position = Vector2(24.0, 124.0)
			_prompt_label.size = Vector2(760.0, 22.0)
			_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			_prompt_label.text = "ENTER / J / SPACE / ЛКМ — ВЕРНУТЬСЯ В ГОРОД"
			_return_city_button.visible = true
			_mission_label.visible = false
			_stealth_hint_label.visible = false
		Stage.ACT_FOUR_BRIEFING:
			_set_story_ambience("city")
			_begin_dialogue(Stage.ACT_FOUR_BRIEFING, ACT_FOUR_BRIEFING_LINES, Stage.ACT_FOUR_SCAN)
		Stage.ACT_FOUR_SCAN:
			_echo_scan_step = 0
			_set_story_ambience("containment")
			_mission_label.visible = true
			_mission_label.text = "ECHO  |  СНИМИ ТРИ ФОРМЫ АКУСТИЧЕСКОГО СИГНАЛА"
			_stealth_hint_label.text = "K / ПКМ — СКАНИРОВАТЬ СЛЕДУЮЩИЙ ИМПУЛЬС"
			_stealth_hint_label.visible = true
		Stage.ACT_FOUR_EDDIE:
			_set_story_ambience("none")
			_play_story_sfx("symbiote", 0.02, -9.0)
			_begin_dialogue(Stage.ACT_FOUR_EDDIE, ACT_FOUR_EDDIE_LINES, Stage.ACT_FOUR_FACILITY)
		Stage.ACT_FOUR_FACILITY:
			_set_story_ambience("containment")
			_begin_dialogue(Stage.ACT_FOUR_FACILITY, ACT_FOUR_FACILITY_LINES, Stage.ACT_FOUR_STEALTH)
		Stage.ACT_FOUR_STEALTH:
			_echo_player_x = 145.0
			_echo_beacons_disabled = 0
			_echo_beam_clock = 0.0
			_echo_player_air_timer = 0.0
			_echo_stealth_feedback = ""
			_echo_stealth_feedback_timer = 0.0
			_set_story_ambience("containment")
			_mission_label.visible = true
			_mission_label.text = "K-7  |  ОТКЛЮЧИ ТРИ АКУСТИЧЕСКИХ ИЗЛУЧАТЕЛЯ"
			_stealth_hint_label.text = "A / D — ДВИЖЕНИЕ    SPACE — ПЕРЕПРЫГНУТЬ ИМПУЛЬС    K — ОТКЛЮЧИТЬ УЗЕЛ"
			_stealth_hint_label.visible = true
		Stage.ACT_FOUR_AEGIS:
			_aegis_hp = 5
			_aegis_phase = 0
			_aegis_timer = 1.45
			_aegis_player_x = 735.0
			_aegis_dodged = false
			_aegis_feedback = ""
			_aegis_feedback_timer = 0.0
			_aegis_hit_flash = 0.0
			_set_story_ambience("containment")
			_play_story_sfx("security_alert", 0.02, -5.0)
			_mission_label.visible = true
			_mission_label.text = "AEGIS-7  |  НАРУШЕН ПРОТОКОЛ СДЕРЖИВАНИЯ"
			_stealth_hint_label.text = "A / D — ПОДОЙТИ К РЕАКТОРУ    SPACE — УВЕРНУТЬСЯ ОТ ВОЛНЫ    K / ПКМ — БИТЬ ОТКРЫТОЕ ЯДРО"
			_stealth_hint_label.visible = true
		Stage.ACT_FOUR_ARCHIVE:
			_set_story_ambience("containment")
			_begin_dialogue(Stage.ACT_FOUR_ARCHIVE, ACT_FOUR_ARCHIVE_LINES, Stage.ACT_FOUR_VENOM_GATE)
		Stage.ACT_FOUR_VENOM_GATE:
			_set_story_ambience("none")
			_mission_label.visible = true
			_mission_label.text = "ECHO CHAMBER  |  ВЕНОМ ПРОРВАЛСЯ В КОМПЛЕКС"
			act_four_boss_requested.emit()
		Stage.ACT_FOUR_AFTER_BOSS:
			_set_story_ambience("none")
			_play_story_sfx("venom_roar", 0.03, -13.0)
			_begin_dialogue(Stage.ACT_FOUR_AFTER_BOSS, ACT_FOUR_AFTER_BOSS_LINES, Stage.ACT_FOUR_CARD)
		Stage.ACT_FOUR_CARD:
			_set_story_ambience("none")
			_dialogue_panel.visible = true
			_speaker_label.text = "ПРОДОЛЖЕНИЕ СЛЕДУЕТ"
			_dialogue_full_text = "Проект ECHO был активен до прибытия симбиота в Oscorp. Норман Осборн знает больше, чем рассказал. А источник сигнала всё ещё неизвестен."
			_dialogue_label.text = _dialogue_full_text
			_dialogue_label.visible_characters = 0
			_title_type_progress = 0.0
			_typewriter_last_tick = 0
			_prompt_label.position = Vector2(24.0, 124.0)
			_prompt_label.size = Vector2(760.0, 22.0)
			_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			_prompt_label.text = "ENTER / J / SPACE / ЛКМ — ВЕРНУТЬСЯ В ГОРОД"
			_return_city_button.visible = true
			_mission_label.visible = false
			_stealth_hint_label.visible = false
		Stage.ACT_FIVE_PATROL:
			_set_story_ambience("city")
			_play_story_sfx("soft_transition", 0.03, -12.0)
			_begin_dialogue(Stage.ACT_FIVE_PATROL, ACT_FIVE_PATROL_LINES, Stage.ACT_FIVE_RAIDS)
		Stage.ACT_FIVE_RAIDS:
			_vibe_player_x = 300.0
			_vibe_dodges = 0
			_vibe_clock = 0.0
			_vibe_pulse_timer = 0.0
			_vibe_feedback = ""
			_vibe_feedback_timer = 0.0
			_set_story_ambience("city")
			_mission_label.visible = true
			_mission_label.text = "УЛИЦЫ  |  УКЛОНИСЬ ОТ ТРЁХ ВИБРАЦИОННЫХ ИМПУЛЬСОВ"
			_stealth_hint_label.text = "A / D — СМЕНИТЬ ПОЗИЦИЮ    SPACE — УКЛОНИТЬСЯ ОТ ИМПУЛЬСА"
			_stealth_hint_label.visible = true
		Stage.ACT_FIVE_INVESTIGATION:
			_clue_player_x = 160.0
			_clue_found = 0
			_clue_feedback = ""
			_clue_feedback_timer = 0.0
			_set_story_ambience("city")
			_mission_label.visible = true
			_mission_label.text = "РАССЛЕДОВАНИЕ  |  НАЙДИ ТРИ СЛЕДА ВИБРАЦИОННОГО ОРУЖИЯ"
			_stealth_hint_label.text = "A / D — ДВИЖЕНИЕ    K / ПКМ — ОСМОТРЕТЬ СЛЕД"
			_stealth_hint_label.visible = true
		Stage.ACT_FIVE_MEETING:
			_shock_player_x = 240.0
			_shock_hits = 0
			_shock_feedback = ""
			_shock_feedback_timer = 0.0
			_shock_push_timer = 1.25
			_set_story_ambience("city")
			_play_story_sfx("charge_up", 0.02, -6.0)
			_mission_label.visible = true
			_mission_label.text = "ПЕРВАЯ ВСТРЕЧА  |  ПРОБЕЙ ЗАЩИТУ ШОКЕРА ТРИ РАЗА"
			_stealth_hint_label.text = "A / D — ДВИЖЕНИЕ    K / ПКМ / J — БИТЬ ПО ПЕРЧАТКАМ"
			_stealth_hint_label.visible = true
		Stage.ACT_FIVE_MISTAKE:
			_mistake_timer = 5.0
			_mistake_choice = ""
			_mistake_hold = 0.0
			_mistake_feedback = ""
			_mistake_phase = "choice"
			_branch_player_x = 560.0
			_branch_rescue_count = 0
			_branch_shocker_hits = 0
			_branch_shocker_dodges = 0
			_branch_pulse_clock = 0.0
			_branch_pulse_timer = 0.0
			_branch_feedback = ""
			_branch_feedback_timer = 0.0
			_act_five_hero_moving = false
			_set_story_ambience("city")
			_play_story_sfx("security_alert", 0.02, -6.0)
			_mission_label.visible = true
			_mission_label.text = "КВАРТАЛ  |  ЛЮДИ ПОД ЗАВАЛОМ — ШОКЕР УХОДИТ"
			_stealth_hint_label.text = "SPACE — СПАСТИ ЛЮДЕЙ    K / ЛКМ — ДОГНАТЬ ШОКЕРА"
			_stealth_hint_label.visible = true
		Stage.ACT_FIVE_PREPARATION:
			_set_story_ambience("city")
			var preparation_lines := ACT_FIVE_PREPARATION_HELP_LINES if _mistake_choice == "help" else ACT_FIVE_PREPARATION_CHASE_LINES
			_begin_dialogue(Stage.ACT_FIVE_PREPARATION, preparation_lines, Stage.ACT_FIVE_SHOCKER_GATE)
		Stage.ACT_FIVE_SHOCKER_GATE:
			_set_story_ambience("none")
			_mission_label.visible = true
			_mission_label.text = "ПОДСТАНЦИЯ 9  |  ШОКЕР ПЕРЕГРУЖАЕТ СЕТЬ"
			act_five_boss_requested.emit()
		Stage.ACT_FIVE_AFTER_BOSS:
			_set_story_ambience("none")
			_play_story_sfx("soft_transition", 0.02, -10.0)
			var aftermath_lines := ACT_FIVE_AFTER_BOSS_HELP_LINES if _mistake_choice == "help" else ACT_FIVE_AFTER_BOSS_CHASE_LINES
			_begin_dialogue(Stage.ACT_FIVE_AFTER_BOSS, aftermath_lines, Stage.ACT_FIVE_EPILOGUE)
		Stage.ACT_FIVE_EPILOGUE:
			_set_story_ambience("city")
			var epilogue_lines := ACT_FIVE_EPILOGUE_HELP_LINES if _mistake_choice == "help" else ACT_FIVE_EPILOGUE_CHASE_LINES
			_begin_dialogue(Stage.ACT_FIVE_EPILOGUE, epilogue_lines, Stage.ACT_FIVE_CARD)
		Stage.ACT_FIVE_CARD:
			_set_story_ambience("none")
			_dialogue_panel.visible = true
			_speaker_label.text = "ПРОДОЛЖЕНИЕ СЛЕДУЕТ"
			_dialogue_full_text = "Шокер побеждён, подстанция устояла. " + ("Питер спас людей, даже когда враг уходил." if _mistake_choice == "help" else "Питер догнал Шокера, но понял цену погони.") + " Настоящая победа — защитить тех, кто рядом."
			_dialogue_label.text = _dialogue_full_text
			_dialogue_label.visible_characters = 0
			_title_type_progress = 0.0
			_typewriter_last_tick = 0
			_prompt_label.position = Vector2(24.0, 124.0)
			_prompt_label.size = Vector2(760.0, 22.0)
			_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			_prompt_label.text = "ENTER / J / SPACE / ЛКМ — ВЕРНУТЬСЯ В ГОРОД"
			_return_city_button.visible = true
			_mission_label.visible = false
			_stealth_hint_label.visible = false
		Stage.ACT_TWO_CARD:
			_set_story_ambience("none")
			_dialogue_panel.visible = true
			_speaker_label.text = "ПРОДОЛЖЕНИЕ СЛЕДУЕТ"
			match _act_two_part:
				"home":
					_dialogue_full_text = "Питер признаёт, что симбиот меняет его. Но впереди ещё одна встреча, которая заставит его сделать выбор."
				"eddie":
					_dialogue_full_text = "Эдди Брок начинает собственную охоту за Человеком-пауком. Его расследование становится личным."
				"harry":
					_dialogue_full_text = "Гарри видит, как его друг исчезает за маской. Питер остаётся всё более одиноким. Следующая зацепка ведёт к старой церкви: вернись в город и заверши городское событие, чтобы найти её."
				_:
					_dialogue_full_text = "Питер освободился от симбиота. Но он не погиб — он нашёл нового хозяина. РОЖДЕНИЕ ВЕНОМА."
			_dialogue_label.text = _dialogue_full_text
			_dialogue_label.visible_characters = 0
			_title_type_progress = 0.0
			_typewriter_last_tick = 0
			_prompt_label.text = "ENTER / J / SPACE / ЛКМ — ВЕРНУТЬСЯ В ГОРОД"
			_prompt_label.position = Vector2(24.0, 124.0)
			_prompt_label.size = Vector2(760.0, 22.0)
			_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			_return_city_button.visible = true
			_mission_label.visible = false
			_stealth_hint_label.visible = false


func _set_chapter_title() -> void:
	match _stage:
		Stage.PLAZA, Stage.SWING_AWAY:
			_chapter_label.text = "ПОСЛЕ БИТВЫ  •  ПЛОЩАДЬ OSCORP"
		Stage.PETER_ROOFTOP:
			_chapter_label.text = "НЕМНОГО СПУСТЯ  •  КРЫША СОСЕДНЕГО ДОМА"
		Stage.LOBBY:
			_chapter_label.text = "OSCORP TOWER  •  ГЛАВНЫЙ ХОЛЛ"
		Stage.OFFICE:
			_chapter_label.text = "OSCORP TOWER  •  КАБИНЕТ НОРМАНА ОСБОРНА"
		Stage.LAB:
			_chapter_label.text = "OSCORP  •  ЛАБОРАТОРИЯ ИССЛЕДОВАНИЙ"
		Stage.EVENING:
			_chapter_label.text = "ПОЗЖЕ ВЕЧЕРОМ  •  МАНХЭТТЕН"
		Stage.NIGHT_ENTRY, Stage.STEALTH, Stage.TANK_BREAK, Stage.PANIC, Stage.ESCAPE:
			_chapter_label.text = "01:43 AM  •  OSCORP / RESTRICTED LAB"
		Stage.ACT_ONE:
			_chapter_label.text = "ЧЕЛОВЕК-ПАУК  •  НОВАЯ ГЛАВА"
		Stage.NIGHT_FLIGHT_HOME, Stage.HOME_WINDOW, Stage.HOME_ROOM:
			_chapter_label.text = "ПОЗДНОЙ НОЧЬЮ  •  КВИНС / ДОРОГА ДОМОЙ"
		Stage.BEDTIME:
			_chapter_label.text = "НОЧЬ  •  ДОМА У ПИТЕРА"
		Stage.MORNING_FLIGHT, Stage.SCHOOL_ENTRY:
			_chapter_label.text = "УТРО  •  MIDTOWN HIGH"
		Stage.SCHOOL_CORRIDOR, Stage.FLASH_CONFRONTATION, Stage.FLASH_DODGE, Stage.FLASH_PROMPT, Stage.FLASH_HIT, Stage.FLASH_REACTION, Stage.SCHOOL_AFTER_FLASH:
			_chapter_label.text = "MIDTOWN HIGH  •  ШКОЛЬНЫЙ КОРИДОР"
		Stage.SCHOOL_DISMISSAL, Stage.ROOFTOP_SUIT:
			_chapter_label.text = "ПОСЛЕ УРОКОВ  •  КРЫША"
		Stage.BLACK_SUIT_REVEAL, Stage.PATROL_START:
			_chapter_label.text = "АКТ I  •  ЧЁРНЫЙ ПРИЛИВ"
		Stage.VENOM_LAST_STAND, Stage.VENOM_PROMPT, Stage.VENOM_KILL, Stage.VENOM_REALIZATION:
			_chapter_label.text = "АКТ I  •  ПЕРВАЯ ЧЕРТА"
		Stage.BUGLE_ENTRY, Stage.BUGLE_SCENE, Stage.BUGLE_EXIT:
			_chapter_label.text = "DAILY BUGLE  •  РЕДАКЦИЯ ДЖЕЙМСОНА"
		Stage.ACT_TWO_HOME:
			_chapter_label.text = "АКТ II  •  ПОСЛЕ ВСЕГО"
		Stage.ACT_TWO_EDDIE:
			_chapter_label.text = "АКТ II  •  РАССЛЕДОВАНИЕ ЭДДИ БРОКА"
		Stage.ACT_TWO_HARRY:
			_chapter_label.text = "АКТ II  •  СТАРЫЙ ДРУГ"
		Stage.ACT_TWO_CHURCH, Stage.ACT_TWO_BELL_PROMPT, Stage.ACT_TWO_BELL_RING:
			_chapter_label.text = "АКТ II  •  КОЛОКОЛА"
		Stage.ACT_TWO_SYMBIOTE_ESCAPE, Stage.ACT_TWO_VENOM_BIRTH, Stage.ACT_TWO_CARD:
			_chapter_label.text = "АКТ II  •  ЧЁРНАЯ ПОЛОСА"
		Stage.ACT_THREE_HUNT, Stage.ACT_THREE_AMBUSH, Stage.ACT_THREE_STANDOFF, Stage.ACT_THREE_CARD, Stage.ACT_THREE_TRAIL, Stage.ACT_THREE_CHASE, Stage.ACT_THREE_TRAIL_END, Stage.ACT_THREE_HARBOR_INTRO, Stage.ACT_THREE_BOSS_GATE, Stage.ACT_THREE_AFTER_HARBOR, Stage.ACT_THREE_SEGMENT_DONE:
			_chapter_label.text = "АКТ III  •  ОХОТА"
		Stage.ACT_FOUR_BRIEFING, Stage.ACT_FOUR_SCAN, Stage.ACT_FOUR_EDDIE, Stage.ACT_FOUR_FACILITY, Stage.ACT_FOUR_STEALTH, Stage.ACT_FOUR_AEGIS, Stage.ACT_FOUR_ARCHIVE, Stage.ACT_FOUR_VENOM_GATE, Stage.ACT_FOUR_AFTER_BOSS, Stage.ACT_FOUR_CARD:
			_chapter_label.text = "АКТ IV  •  ЭХО"
		Stage.ACT_FIVE_PATROL, Stage.ACT_FIVE_RAIDS, Stage.ACT_FIVE_INVESTIGATION, Stage.ACT_FIVE_MEETING, Stage.ACT_FIVE_MISTAKE, Stage.ACT_FIVE_PREPARATION, Stage.ACT_FIVE_SHOCKER_GATE, Stage.ACT_FIVE_AFTER_BOSS, Stage.ACT_FIVE_EPILOGUE, Stage.ACT_FIVE_CARD:
			_chapter_label.text = "АКТ V  •  ЦЕНА ГЕРОЙСТВА"


func _process_stealth(delta: float) -> void:
	_scanner_time += delta
	_scanner_cooldown = maxf(0.0, _scanner_cooldown - delta)
	var direction := 0.0
	if Input.is_action_pressed("move_left"): direction -= 1.0
	if Input.is_action_pressed("move_right"): direction += 1.0
	_peter_moving = not is_zero_approx(direction)
	_peter_crouched = Input.is_action_pressed("move_down")
	var speed := 108.0 if _peter_crouched else 190.0
	_peter_x = clampf(_peter_x + direction * speed * delta, 90.0, 1130.0)
	if _peter_moving and _footstep_cooldown <= 0.0:
		_play_story_sfx("footstep", 0.12, -16.0 if _peter_crouched else -12.0)
		_footstep_cooldown = 0.56 if _peter_crouched else 0.38

	var scanner_x := _scanner_x()
	var inside_beam := absf(_peter_x - scanner_x) < 52.0
	if inside_beam and not _peter_crouched and _scanner_cooldown <= 0.0:
		_scanner_alert = minf(1.0, _scanner_alert + delta * 3.1)
	else:
		_scanner_alert = maxf(0.0, _scanner_alert - delta * 2.4)
	if _scanner_alert >= 1.0:
		_peter_x = maxf(110.0, _peter_x - 245.0)
		_scanner_alert = 0.0
		_scanner_cooldown = 1.5
		_notice_label.text = "СКАНЕР ОБНАРУЖИЛ ДВИЖЕНИЕ! Отойди и пережди луч."
		_notice_timer = 1.8
		_notice_label.visible = true
		_play_story_sfx("security_alert", 0.02, -8.0)
	_alert_fill.size.x = 176.0 * _scanner_alert

	if _peter_x >= 1030.0:
		_tank_near = true
		_stealth_hint_label.text = "E / Q — ОСМОТРЕТЬ РЕЗЕРВУАР     ENTER — ТОЖЕ ПОДОЙДЁТ"
		if Input.is_action_just_pressed("web_pull") or _is_story_confirm_just_pressed():
			_enter_stage(Stage.TANK_BREAK)
	else:
		_tank_near = false
		_stealth_hint_label.text = "A / D — ДВИЖЕНИЕ     S / ↓ — ПРИГНУТЬСЯ     ПРЯЧЬСЯ ОТ КРАСНОГО ЛУЧА"


func _scanner_x() -> float:
	return 270.0 + (sin(_scanner_time * 1.22) + 1.0) * 355.0


func _process_school_corridor(delta: float, after_flash: bool) -> void:
	var direction := Input.get_axis("move_left", "move_right")
	_school_moving = not is_zero_approx(direction)
	if _school_moving:
		_school_facing = 1 if direction > 0.0 else -1
		_school_x += direction * 255.0 * delta
		if _footstep_cooldown <= 0.0:
			_play_story_sfx("footstep", 0.12, -13.0)
			_footstep_cooldown = 0.38
	else:
		_school_x = move_toward(_school_x, _school_x, delta)

	if after_flash:
		_school_x = clampf(_school_x, 390.0, 1180.0)
		if _school_x >= 1135.0 or _stage_timer >= 18.0:
			_enter_stage(Stage.SCHOOL_DISMISSAL)
	else:
		_school_x = clampf(_school_x, 120.0, 735.0)
		if _school_x >= 710.0 and not _school_flash_triggered:
			_school_flash_triggered = true
			_begin_dialogue(Stage.FLASH_CONFRONTATION, FLASH_LINES, Stage.FLASH_DODGE)


func _is_speaking(speaker: String) -> bool:
	return _dialogue_active and is_instance_valid(_speaker_label) and _speaker_label.text == speaker

	return _dialogue_active and is_instance_valid(_speaker_label) and _speaker_label.text == speaker


func _play_story_sfx(sfx_name: String, pitch: float = 0.04, volume: float = -9.0) -> void:
	var fx := get_node_or_null("/root/SoundFX")
	if fx != null and fx.has_method("play_story_sfx"):
		fx.play_story_sfx(sfx_name, pitch, volume)


func _set_story_ambience(ambience_name: String) -> void:
	var fx := get_node_or_null("/root/SoundFX")
	if fx != null and fx.has_method("set_story_ambience"):
		fx.set_story_ambience(ambience_name)


func _draw() -> void:
	match _stage:
		Stage.PLAZA, Stage.SWING_AWAY:
			_draw_plaza()
		Stage.PETER_ROOFTOP:
			_draw_neighbor_roof()
		Stage.LOBBY:
			_draw_lobby()
		Stage.OFFICE:
			_draw_office()
		Stage.LAB:
			_draw_lab(false)
		Stage.EVENING:
			_draw_evening()
		Stage.NIGHT_ENTRY:
			_draw_night_lab()
			_draw_spider_person(Vector2(160.0, 548.0), 1.0, false, false, true)
		Stage.STEALTH: _draw_stealth()
		Stage.TANK_BREAK:
			_draw_night_lab()
			_draw_broken_tank()
			_draw_spider_person(Vector2(820.0, 548.0), 1.0, _symbiote_attached)
		Stage.PANIC:
			_draw_night_lab()
			_draw_broken_tank()
			_draw_spider_person(Vector2(825.0, 548.0), 1.05, true, false, true)
		Stage.ESCAPE:
			_draw_night_lab()
			_draw_broken_tank()
			var escape_t := clampf(_stage_timer / 2.9, 0.0, 1.0)
			_draw_spider_swing_pose(Vector2(840.0 + escape_t * 420.0, 530.0 - escape_t * 255.0), -0.45 + escape_t * 0.7, 1.0, escape_t)
		Stage.ACT_ONE:
			_draw_act_one()
		Stage.NIGHT_FLIGHT_HOME:
			_draw_night_flight_home()
		Stage.HOME_WINDOW:
			_draw_home_window()
		Stage.HOME_ROOM:
			_draw_home_room()
		Stage.BEDTIME:
			_draw_bedtime()
		Stage.MORNING_FLIGHT:
			_draw_morning_flight()
		Stage.SCHOOL_ENTRY:
			_draw_school_entry()
		Stage.SCHOOL_CORRIDOR:
			_draw_school_corridor(false)
		Stage.FLASH_CONFRONTATION:
			_draw_flash_confrontation()
		Stage.FLASH_DODGE:
			_draw_flash_dodge()
		Stage.FLASH_PROMPT:
			_draw_flash_prompt()
		Stage.FLASH_HIT:
			_draw_flash_hit()
		Stage.FLASH_REACTION:
			_draw_flash_reaction()
		Stage.SCHOOL_AFTER_FLASH:
			_draw_school_corridor(true)
		Stage.SCHOOL_DISMISSAL:
			_draw_school_dismissal()
		Stage.ROOFTOP_SUIT:
			_draw_rooftop_suit()
		Stage.BLACK_SUIT_REVEAL:
			_draw_black_suit_reveal()
		Stage.PATROL_START:
			_draw_patrol_start()
		Stage.VENOM_LAST_STAND:
			_draw_venom_last_stand(false)
		Stage.VENOM_PROMPT:
			_draw_venom_last_stand(true)
		Stage.VENOM_KILL:
			_draw_venom_kill()
		Stage.VENOM_REALIZATION:
			_draw_venom_realization()
		Stage.BUGLE_ENTRY:
			_draw_bugle_entry()
		Stage.BUGLE_SCENE:
			_draw_bugle_office()
		Stage.BUGLE_EXIT:
			_draw_bugle_exit()
		Stage.ACT_TWO_HOME:
			_draw_act_two_home()
		Stage.ACT_TWO_EDDIE:
			_draw_act_two_eddie()
		Stage.ACT_TWO_HARRY:
			_draw_act_two_harry()
		Stage.ACT_TWO_CHURCH:
			_draw_act_two_church()
		Stage.ACT_TWO_BELL_PROMPT:
			_draw_act_two_church()
		Stage.ACT_TWO_BELL_RING:
			_draw_act_two_bell_ring()
		Stage.ACT_TWO_SYMBIOTE_ESCAPE:
			_draw_act_two_symbiote_escape()
		Stage.ACT_TWO_VENOM_BIRTH:
			_draw_act_two_venom_birth()
		Stage.ACT_TWO_CARD:
			_draw_act_two_card()
		Stage.ACT_THREE_HUNT:
			_draw_act_three_hunt()
		Stage.ACT_THREE_AMBUSH:
			_draw_act_three_ambush()
		Stage.ACT_THREE_STANDOFF:
			_draw_act_three_standoff()
		Stage.ACT_THREE_CARD:
			_draw_act_three_card()
		Stage.ACT_THREE_TRAIL:
			_draw_act_three_trail()
		Stage.ACT_THREE_CHASE:
			_draw_act_three_chase()
		Stage.ACT_THREE_TRAIL_END:
			_draw_act_three_trail_end()
		Stage.ACT_THREE_HARBOR_INTRO, Stage.ACT_THREE_BOSS_GATE:
			_draw_act_three_harbor_intro()
		Stage.ACT_THREE_AFTER_HARBOR, Stage.ACT_THREE_SEGMENT_DONE:
			_draw_act_three_after_harbor()
		Stage.ACT_FOUR_BRIEFING:
			_draw_act_four_briefing()
		Stage.ACT_FOUR_SCAN:
			_draw_act_four_scan()
		Stage.ACT_FOUR_EDDIE:
			_draw_act_four_eddie()
		Stage.ACT_FOUR_FACILITY:
			_draw_act_four_facility()
		Stage.ACT_FOUR_STEALTH:
			_draw_act_four_stealth()
		Stage.ACT_FOUR_AEGIS:
			_draw_act_four_aegis()
		Stage.ACT_FOUR_ARCHIVE, Stage.ACT_FOUR_VENOM_GATE:
			_draw_act_four_archive()
		Stage.ACT_FOUR_AFTER_BOSS:
			_draw_act_four_after_boss()
		Stage.ACT_FOUR_CARD:
			_draw_act_four_card()
		Stage.ACT_FIVE_PATROL:
			_draw_act_five_patrol()
		Stage.ACT_FIVE_RAIDS:
			_draw_act_five_raids()
		Stage.ACT_FIVE_INVESTIGATION:
			_draw_act_five_investigation()
		Stage.ACT_FIVE_MEETING:
			_draw_act_five_meeting()
		Stage.ACT_FIVE_MISTAKE:
			_draw_act_five_mistake()
		Stage.ACT_FIVE_PREPARATION:
			_draw_act_five_preparation()
		Stage.ACT_FIVE_SHOCKER_GATE:
			_draw_act_five_gate()
		Stage.ACT_FIVE_AFTER_BOSS:
			_draw_act_five_after_boss()
		Stage.ACT_FIVE_EPILOGUE:
			_draw_act_five_epilogue()
		Stage.ACT_FIVE_CARD:
			_draw_act_five_card()
	if _fade_alpha > 0.001:
		draw_rect(Rect2(Vector2.ZERO, VIEW_SIZE), Color(0.0, 0.0, 0.015, _fade_alpha))


func _draw_plaza() -> void:
	_draw_city_backdrop(Color(0.08, 0.12, 0.23), Color(0.34, 0.17, 0.22))
	# The thank-you scene is at street level outside Oscorp, not on a rooftop.
	draw_polygon(PackedVector2Array([Vector2(735,132),Vector2(1124,132),Vector2(1178,547),Vector2(682,547)]), PackedColorArray([Color(0.025,0.075,0.12)]))
	draw_polyline(PackedVector2Array([Vector2(735,132),Vector2(1124,132),Vector2(1178,547),Vector2(682,547),Vector2(735,132)]), Color(0.006,0.012,0.026), 7.0)
	for x in [782.0,858.0,934.0,1010.0,1086.0]:
		draw_line(Vector2(x,145),Vector2(x-30,543),Color(0.28,0.53,0.63,0.72),5.0)
	for y in [235.0,335.0,435.0]:
		draw_line(Vector2(720,y),Vector2(1160,y),Color(0.2,0.4,0.52,0.65),3.0)
	draw_rect(Rect2(792,164,292,70),Color(0.02,0.045,0.075))
	draw_rect(Rect2(792,164,292,70),Color(0.006,0.014,0.028),false,4.0)
	draw_string(ThemeDB.fallback_font,Vector2(844,213),"OSCORP",HORIZONTAL_ALIGNMENT_LEFT,-1.0,42,Color(0.55,0.88,0.98))
	draw_arc(Vector2(936,198),48.0,0.0,TAU,48,Color(0.28,0.79,0.93,0.78),3.0)
	draw_circle(Vector2(936,198),58.0,Color(0.2,0.72,0.9,0.07))
	draw_rect(Rect2(0,548,1280,172),Color(0.14,0.17,0.21))
	draw_line(Vector2(0,548),Vector2(1280,548),Color(0.006,0.012,0.025),7.0)
	draw_line(Vector2(0,553),Vector2(1280,553),Color(0.55,0.61,0.67),2.0)
	for x in range(-80,1400,120):
		draw_line(Vector2(float(x),556),Vector2(float(x+40),720),Color(0.055,0.075,0.1),2.0)
	for y in [605.0,665.0]:
		draw_line(Vector2(0,y),Vector2(1280,y),Color(0.08,0.1,0.13),2.0)
	_draw_halftone(Rect2(12,110,330,370),Color(0.75,0.8,0.95,0.12),17.0,1.0)

	if _stage == Stage.PLAZA:
		_draw_norman(Vector2(350,548),1.48)
		_draw_harry(Vector2(590,548),1.48)
		_draw_spider_person(Vector2(920,548),1.36,false,false,sin(_clock*2.1)>0.65)
	else:
		var t := clampf(_stage_timer/3.25,0.0,1.0)
		var pos := Vector2(925.0+t*490.0,430.0-sin(t*PI*0.92)*315.0)
		var swing_angle := lerpf(-0.56,0.34,t)
		var hand := pos+Vector2(10.0,-80.0).rotated(swing_angle)
		var anchor := Vector2(1060.0+sin(t*PI)*110.0,-40.0)
		var control := (hand+anchor)*0.5+Vector2(-85.0,35.0)
		var rope := PackedVector2Array()
		for i in range(17):
			var k := float(i)/16.0
			rope.append(hand.lerp(control,k).lerp(control.lerp(anchor,k),k))
		draw_polyline(rope,Color(0.005,0.012,0.025),5.0)
		draw_polyline(rope,Color(0.94,0.97,1.0),2.2)
		_draw_spider_swing_pose(pos,swing_angle,1.27,t)
		for i in range(6):
			var y := 332.0+float(i)*33.0
			draw_line(Vector2(1120.0-float(i)*22.0,y),Vector2(1270,y-20.0),Color(0.85,0.92,1.0,0.22),2.0)


func _draw_neighbor_roof() -> void:
	_draw_city_backdrop(Color(0.035,0.065,0.14),Color(0.18,0.13,0.23))
	draw_rect(Rect2(0,558,1280,162),Color(0.105,0.12,0.16))
	draw_line(Vector2(0,558),Vector2(1280,558),Color(0.006,0.012,0.025),7.0)
	draw_rect(Rect2(0,516,1280,42),Color(0.16,0.19,0.24))
	draw_rect(Rect2(0,516,1280,42),Color(0.006,0.012,0.025),false,4.0)
	draw_rect(Rect2(128,420,164,96),Color(0.15,0.18,0.23))
	draw_rect(Rect2(128,420,164,96),Color(0.006,0.012,0.025),false,4.0)
	for i in range(4):
		draw_line(Vector2(145,440+float(i)*17),Vector2(276,440+float(i)*17),Color(0.42,0.49,0.57),3.0)
	draw_rect(Rect2(970,300,120,214),Color(0.11,0.14,0.18))
	draw_rect(Rect2(970,300,120,214),Color(0.006,0.012,0.025),false,4.0)
	draw_rect(Rect2(950,282,160,25),Color(0.21,0.25,0.3))
	draw_line(Vector2(950,282),Vector2(1110,282),Color(0.006,0.012,0.025),5.0)
	for x in [990.0,1030.0,1070.0]:
		draw_line(Vector2(x,306),Vector2(x,505),Color(0.035,0.055,0.08),5.0)
	_draw_halftone(Rect2(720,360,220,150),Color(0.62,0.72,0.86,0.12),16.0,1.0)
	var p := clampf(_stage_timer/4.7,0.0,1.0)
	if p < 0.50:
		_draw_spider_person(Vector2(625,558),1.28,false,p>0.25,false)
	elif p < 0.66:
		var flash := sin(clampf((p-0.50)/0.16,0.0,1.0)*PI)
		_draw_spider_person(Vector2(625,558),1.28,false,true)
		_draw_peter_person(Vector2(625,558),1.28,true)
		draw_circle(Vector2(625,410),110.0+flash*40.0,Color(0.96,0.98,1.0,flash*0.3))
		draw_line(Vector2(540,410),Vector2(700,410),Color(0.92,0.96,1.0,flash*0.75),3.0)
	else:
		_draw_peter_person(Vector2(625,558),1.28,true)
		draw_rect(Rect2(720,487,106,65),Color(0.035,0.055,0.085))
		draw_rect(Rect2(720,487,106,65),Color(0.006,0.012,0.025),false,4.0)
		draw_rect(Rect2(738,500,68,38),Color(0.08,0.13,0.19))
		draw_string(ThemeDB.fallback_font,Vector2(730,477),"BACKPACK",HORIZONTAL_ALIGNMENT_LEFT,-1.0,13,Color(0.72,0.83,0.92))


func _draw_peter_return_swing() -> void:
	_draw_city_backdrop(Color(0.06, 0.10, 0.20), Color(0.30, 0.16, 0.22))
	# Oscorp is now the destination. Peter is already in civilian clothes;
	# a second web arc carries him toward its upper entrance.
	draw_polygon(PackedVector2Array([
		Vector2(890, 76), Vector2(1155, 76), Vector2(1210, 558), Vector2(825, 558)
	]), PackedColorArray([Color(0.025, 0.075, 0.12)]))
	draw_polyline(PackedVector2Array([
		Vector2(890, 76), Vector2(1155, 76), Vector2(1210, 558), Vector2(825, 558), Vector2(890, 76)
	]), Color(0.006, 0.012, 0.026), 7.0)
	for x in [920.0, 990.0, 1060.0, 1130.0]:
		draw_line(Vector2(x, 90), Vector2(x - 24, 555), Color(0.27, 0.49, 0.6, 0.7), 4.0)
	for y in [190.0, 290.0, 390.0]:
		draw_line(Vector2(868, y), Vector2(1185, y), Color(0.2, 0.4, 0.52, 0.6), 3.0)
	draw_rect(Rect2(924, 125, 220, 57), Color(0.02, 0.045, 0.075))
	draw_rect(Rect2(924, 125, 220, 57), Color(0.006, 0.012, 0.026), false, 4.0)
	draw_string(ThemeDB.fallback_font, Vector2(956, 164), "OSCORP", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 32, Color(0.55, 0.88, 0.98))
	draw_rect(Rect2(0, 558, 1280, 162), Color(0.12, 0.14, 0.18))
	draw_line(Vector2(0, 558), Vector2(1280, 558), Color(0.006, 0.012, 0.025), 6.0)

	var t := clampf(_stage_timer / 2.9, 0.0, 1.0)
	var pos := Vector2(185.0 + t * 830.0, 440.0 - sin(t * PI) * 270.0)
	var angle := lerpf(-0.55, 0.32, t)
	var hand := pos + Vector2(28.0, -49.0).rotated(angle)
	var anchor := Vector2(1070.0 + sin(t * PI) * 75.0, -24.0)
	var control := (hand + anchor) * 0.5 + Vector2(-60.0, 18.0)
	var rope := PackedVector2Array()
	for i in range(17):
		var k := float(i) / 16.0
		rope.append(hand.lerp(control, k).lerp(control.lerp(anchor, k), k))
	draw_polyline(rope, Color(0.005, 0.012, 0.025), 5.0)
	draw_polyline(rope, Color(0.94, 0.97, 1.0), 2.2)
	_draw_peter_swing_pose(pos, angle, 1.18, t)
	for i in range(5):
		var y := 335.0 + float(i) * 35.0
		draw_line(Vector2(600.0 - float(i) * 18.0, y), Vector2(770.0, y - 25.0), Color(0.85, 0.92, 1.0, 0.20), 2.0)


func _draw_peter_swing_pose(position: Vector2, angle: float, scale: float, progress: float) -> void:
	draw_set_transform(position, angle, Vector2(scale, scale))
	var ink := Color(0.012, 0.018, 0.03)
	var jacket := Color(0.12, 0.17, 0.23)
	var jacket_light := Color(0.23, 0.30, 0.38)
	var pants := Color(0.08, 0.11, 0.17)
	var skin := Color(0.85, 0.64, 0.51)
	var hip := Vector2(0, -39)
	var shoulder := Vector2(0, -77)
	var rear_knee := Vector2(-19.0 - sin(progress * PI) * 4.0, -27.0)
	var rear_foot := Vector2(-31.0, -18.0)
	var front_knee := Vector2(17.0, -34.0 + sin(progress * PI) * 5.0)
	var front_foot := Vector2(29.0, -24.0)
	_draw_limb(hip + Vector2(-4, 0), rear_knee, pants, ink, 9.2)
	_draw_limb(rear_knee, rear_foot, pants, ink, 7.4)
	_draw_boot(rear_foot, ink)
	_draw_limb(hip + Vector2(4, 0), front_knee, pants, ink, 9.2)
	_draw_limb(front_knee, front_foot, pants, ink, 7.4)
	_draw_boot(front_foot, ink)

	var torso := PackedVector2Array([
		Vector2(-12.5, -81), Vector2(12.5, -81), Vector2(10.5, -43), Vector2(-10.5, -43)
	])
	draw_polygon(torso, PackedColorArray([jacket]))
	draw_polyline(PackedVector2Array([torso[0], torso[1], torso[2], torso[3], torso[0]]), ink, 3.0)
	draw_polygon(PackedVector2Array([
		Vector2(-7, -78), Vector2(7, -78), Vector2(5, -46), Vector2(-5, -46)
	]), PackedColorArray([Color(0.48, 0.55, 0.62)]))
	draw_line(Vector2(-11, -78), Vector2(-6, -45), jacket_light, 2.0)
	draw_line(Vector2(11, -78), Vector2(6, -45), jacket_light, 2.0)

	var trailing_shoulder := Vector2(-8, -75)
	var trailing_elbow := trailing_shoulder + Vector2(-16, -2)
	var trailing_hand := trailing_elbow + Vector2(-17, -8)
	_draw_limb(trailing_shoulder, trailing_elbow, jacket, ink, 7.2)
	_draw_limb(trailing_elbow, trailing_hand, jacket_light, ink, 5.9)
	draw_circle(trailing_hand, 3.8, skin)
	var web_shoulder := Vector2(8, -75)
	var web_elbow := web_shoulder + Vector2(13, -20)
	var web_hand := web_elbow + Vector2(11, -25)
	_draw_limb(web_shoulder, web_elbow, jacket_light, ink, 7.4)
	_draw_limb(web_elbow, web_hand, jacket, ink, 6.0)
	draw_circle(web_hand, 4.0, skin)
	_draw_oval(Vector2(2, -96), 12.0, 14.0, skin, ink, 2.4)
	draw_polygon(PackedVector2Array([
		Vector2(-11, -98), Vector2(-10, -110), Vector2(-4, -115),
		Vector2(4, -113), Vector2(12, -105), Vector2(10, -99),
		Vector2(3, -104), Vector2(-4, -102)
	]), PackedColorArray([Color(0.16, 0.085, 0.045)]))
	draw_line(Vector2(-6, -96), Vector2(-1, -97), ink, 1.5)
	draw_line(Vector2(3, -97), Vector2(8, -96), ink, 1.5)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_lobby() -> void:
	_draw_comic_interior(Color(0.045,0.075,0.13),Color(0.14,0.2,0.28))
	for x in [75.0,285.0,495.0,705.0,915.0,1125.0]:
		draw_rect(Rect2(x,75,150,430),Color(0.13,0.25,0.34,0.65))
		draw_rect(Rect2(x,75,150,430),Color(0.006,0.014,0.028),false,5.0)
		draw_line(Vector2(x+75,80),Vector2(x+75,500),Color(0.48,0.66,0.75,0.55),3.0)
		draw_line(Vector2(x+10,90),Vector2(x+10,490),Color(0.72,0.83,0.9,0.28),2.0)
	draw_rect(Rect2(0,520,1280,200),Color(0.12,0.15,0.19))
	for x in range(-40,1350,125):
		draw_line(Vector2(float(x),520),Vector2(float(x+65),720),Color(0.035,0.05,0.07),2.0)
	draw_rect(Rect2(865,392,325,96),Color(0.04,0.11,0.17))
	draw_rect(Rect2(865,392,325,96),Color(0.006,0.014,0.028),false,5.0)
	draw_string(ThemeDB.fallback_font,Vector2(918,450),"OSCORP  •  RECEPTION",HORIZONTAL_ALIGNMENT_LEFT,-1.0,22,Color(0.56,0.83,0.94))
	draw_circle(Vector2(1050,438),25.0,Color(0.2,0.75,0.9,0.12))
	_draw_peter_person(Vector2(lerpf(-80.0,330.0,clampf(_stage_timer*0.9,0.0,1.0)),548),1.28,false,true)
	_draw_human_reception(Vector2(980,548),1.24)


func _draw_office() -> void:
	_draw_comic_interior(Color(0.035,0.065,0.11),Color(0.12,0.12,0.18))
	for i in range(8):
		var x := float(i)*165.0+20.0
		draw_rect(Rect2(x,58,142,390),Color(0.025,0.06,0.1))
		draw_rect(Rect2(x,58,142,390),Color(0.006,0.014,0.028),false,5.0)
		for row in range(4):
			for col in range(2):
				draw_rect(Rect2(x+18.0+float(col)*62.0,94.0+float(row)*75.0,15,23),Color(0.88,0.72,0.44,0.25))
		var h := 55.0+float((i*37)%115)
		draw_rect(Rect2(x+7.0,448.0-h,128,h),Color(0.025,0.045,0.08))
		for row in range(2):
			draw_rect(Rect2(x+24.0,456.0-h+float(row)*25.0,8,10),Color(0.9,0.66,0.31,0.38))
	draw_rect(Rect2(0,520,1280,200),Color(0.11,0.1,0.12))
	draw_polygon(PackedVector2Array([Vector2(520,438),Vector2(1140,438),Vector2(1190,486),Vector2(470,486)]),PackedColorArray([Color(0.1,0.18,0.13)]))
	draw_polyline(PackedVector2Array([Vector2(520,438),Vector2(1140,438),Vector2(1190,486),Vector2(470,486),Vector2(520,438)]),Color(0.006,0.014,0.024),6.0)
	draw_rect(Rect2(560,486,24,75),Color(0.055,0.095,0.07))
	draw_rect(Rect2(1080,486,24,75),Color(0.055,0.095,0.07))
	draw_rect(Rect2(870,365,150,70),Color(0.015,0.03,0.045))
	draw_rect(Rect2(880,375,130,52),Color(0.12,0.24,0.27))
	draw_line(Vector2(900,390),Vector2(994,390),Color(0.38,0.72,0.76),2.0)
	draw_line(Vector2(900,404),Vector2(976,404),Color(0.38,0.72,0.76),2.0)
	_draw_norman(Vector2(770,548),1.46)
	if _dialogue_index < 4:
		_draw_harry(Vector2(1050,548),1.40)
	elif _office_harry_exit_progress < 1.0:
		var exit_x := lerpf(1050.0, 1320.0, _office_harry_exit_progress)
		_draw_harry(Vector2(exit_x,548),1.40)
	if _dialogue_index >= 2 and _office_peter_entry_started:
		var peter_entry_x := lerpf(-90.0, 330.0, _office_peter_entry_progress)
		_draw_peter_person(Vector2(peter_entry_x,548),1.34,false,_office_peter_entry_progress < 1.0)


func _draw_lab(night: bool) -> void:
	var top := Color(0.045,0.08,0.13) if night else Color(0.34,0.45,0.52)
	var bottom := Color(0.09,0.11,0.17) if night else Color(0.72,0.76,0.75)
	_draw_comic_interior(top,bottom)
	for x in [90.0,260.0,430.0,600.0,770.0,940.0,1110.0]:
		draw_rect(Rect2(x,70,7,430),Color(0.06,0.14,0.19),true)
		draw_rect(Rect2(x+7.0,70,3,430),Color(0.55,0.75,0.8,0.55))
	for y in [145.0,240.0,335.0,430.0]:
		draw_line(Vector2(0,y),Vector2(1280,y),Color(0.08,0.18,0.23,0.48),2.0)
	for x in [70.0,390.0,760.0]:
		draw_rect(Rect2(x,420,115,100),Color(0.1,0.17,0.21))
		draw_rect(Rect2(x,420,115,100),Color(0.006,0.014,0.028),false,4.0)
		draw_rect(Rect2(x+12.0,434,90,40),Color(0.025,0.17,0.22))
		draw_line(Vector2(x+18.0,445),Vector2(x+92.0,445),Color(0.3,0.81,0.9,0.8),2.0)
		draw_line(Vector2(x+18.0,456),Vector2(x+70.0,456),Color(0.3,0.81,0.9,0.6),2.0)
	_draw_reservoir(night,false)
	if not night:
		_draw_peter_person(Vector2(315,548),1.34,false,true)
		_draw_norman(Vector2(710,548),1.42)
		_draw_halftone(Rect2(260,365,560,130),Color(0.9,0.94,1.0,0.06),16.0,0.9)


func _draw_reservoir(night: bool, broken: bool) -> void:
	var glass := Color(0.14,0.57,0.69,0.30) if not night else Color(0.13,0.55,0.72,0.36)
	var rim := Color(0.62,0.83,0.89) if not night else Color(0.26,0.74,0.9)
	draw_rect(Rect2(1005,186,178,376),Color(0.035,0.07,0.09))
	draw_rect(Rect2(1005,186,178,376),Color(0.006,0.014,0.028),false,7.0)
	draw_rect(Rect2(1017,198,154,350),glass)
	draw_rect(Rect2(1017,198,154,350),rim,false,5.0)
	draw_rect(Rect2(1028,208,132,329),Color(0.005,0.012,0.022,0.35))
	var pulse := sin(_clock*2.8)*12.0
	var wobble := sin(_clock*3.4+0.7)*9.0
	var points := PackedVector2Array([
		Vector2(1029,408+pulse),Vector2(1051,395-wobble*0.4),Vector2(1070,414+wobble),
		Vector2(1096,381-pulse),Vector2(1121,410+wobble*0.35),Vector2(1158,397+pulse*0.6),
		Vector2(1158,537),Vector2(1029,537)
	])
	draw_polygon(points,PackedColorArray([Color(0.008,0.012,0.02)]))
	draw_polyline(PackedVector2Array([points[0],points[1],points[2],points[3],points[4],points[5]]),Color(0.12,0.24,0.29),3.0)
	var blob := Vector2(1083.0+sin(_clock*1.5)*24.0,465.0+cos(_clock*2.1)*34.0)
	draw_circle(blob,18.0+sin(_clock*4.0)*2.0,Color(0.012,0.022,0.034))
	draw_circle(blob+Vector2(5,-4),5.0,Color(0.08,0.17,0.2))
	draw_line(Vector2(1090,198),Vector2(1090,154),rim,6.0)
	draw_rect(Rect2(1048,145,86,17),Color(0.12,0.2,0.23))
	draw_rect(Rect2(1048,145,86,17),Color(0.006,0.014,0.028),false,3.0)
	draw_rect(Rect2(993,548,203,19),Color(0.1,0.17,0.21))
	draw_rect(Rect2(993,548,203,19),rim,false,3.0)
	for x in [1035.0,1154.0]:
		draw_circle(Vector2(x,192),5.0,Color(0.8,0.9,0.92))
	if broken:
		draw_polyline(PackedVector2Array([Vector2(1112,190),Vector2(1094,248),Vector2(1121,284),Vector2(1088,340),Vector2(1122,379),Vector2(1104,428)]),Color(0.9,0.97,1.0),5.0)
		draw_polyline(PackedVector2Array([Vector2(1113,275),Vector2(1150,302),Vector2(1130,356)]),Color(0.9,0.97,1.0),3.0)
		draw_polyline(PackedVector2Array([Vector2(1090,350),Vector2(1058,375),Vector2(1075,415)]),Color(0.9,0.97,1.0),2.5)


func _draw_evening() -> void:
	_draw_city_backdrop(Color(0.11,0.07,0.14),Color(0.32,0.13,0.17))
	draw_circle(Vector2(1010,180),64.0,Color(0.98,0.45,0.27,0.65))
	draw_rect(Rect2(0,558,1280,162),Color(0.12,0.14,0.18))
	draw_line(Vector2(0,558),Vector2(1280,558),Color(0.006,0.012,0.025),6.0)
	_draw_peter_person(Vector2(240.0+clampf(_stage_timer/2.9,0.0,1.0)*700.0,558),1.0,false,true)


func _draw_night_lab() -> void:
	_draw_lab(true)
	for x in [160.0,480.0,790.0,1180.0]:
		draw_circle(Vector2(x,74),22.0,Color(0.2,0.72,0.85,0.08))
		draw_circle(Vector2(x,74),6.0,Color(0.25,0.78,0.91,0.85))
	draw_rect(Rect2(0,0,1280,720),Color(0.005,0.012,0.028,0.34))


func _draw_stealth() -> void:
	_draw_night_lab()
	var x := _scanner_x()
	draw_rect(Rect2(x-30.0,185,60,400),Color(1.0,0.12,0.08,0.075))
	draw_line(Vector2(x,190),Vector2(x,580),Color(1.0,0.18,0.12,0.9),4.0)
	draw_circle(Vector2(x,188),9.0,Color(1.0,0.22,0.16))
	draw_circle(Vector2(x,188),15.0,Color(1.0,0.22,0.16,0.13))
	_draw_spider_person(Vector2(_peter_x,548),1.0,false,_peter_crouched,_peter_moving)
	if _tank_near:
		draw_circle(Vector2(1090,380),105.0,Color(0.0,0.8,1.0,0.07))
		draw_arc(Vector2(1090,380),105.0,0.0,TAU,50,Color(0.2,0.8,0.95,0.82),3.0)


func _draw_broken_tank() -> void:
	_draw_reservoir(true,true)
	var progress := clampf(_stage_timer/3.8,0.0,1.0)
	var black := Color(0.008,0.012,0.022)
	var cart_x := 820.0+progress*150.0
	draw_rect(Rect2(cart_x,500,96,55),Color(0.13,0.17,0.21))
	draw_rect(Rect2(cart_x,500,96,55),Color(0.006,0.014,0.026),false,4.0)
	draw_rect(Rect2(cart_x+12,487,70,14),Color(0.38,0.46,0.51))
	draw_circle(Vector2(cart_x+18,560),10.0,Color(0.02,0.025,0.035))
	draw_circle(Vector2(cart_x+78,560),10.0,Color(0.02,0.025,0.035))
	draw_line(Vector2(cart_x+96,510),Vector2(cart_x+134,492),Color(0.42,0.49,0.55),5.0)
	var end := Vector2(1010.0-progress*225.0,426.0+sin(_clock*7.0)*24.0)
	draw_line(Vector2(1090,445),Vector2(1050,462),black,21.0)
	draw_line(Vector2(1050,462),Vector2(1010,447),black,15.0)
	draw_line(Vector2(1010,447),end,black,10.0)
	draw_circle(end,13.0+progress*7.0,black)
	draw_line(end,end+Vector2(-26,24),black,6.0)
	draw_line(end+Vector2(-26,24),end+Vector2(-50,9),black,4.0)
	draw_circle(Vector2(1072,540),18.0,black)
	draw_circle(Vector2(1015,560),11.0,black)
	draw_circle(Vector2(960-progress*110.0,560),8.0,black)
	if _symbiote_attached:
		draw_line(Vector2(824,496),Vector2(842,465),black,10.0)
		draw_line(Vector2(842,465),Vector2(858,448),black,7.0)


func _draw_night_city_backdrop() -> void:
	var top := Color(0.025,0.035,0.095)
	var middle := Color(0.065,0.075,0.16)
	var low := Color(0.16,0.13,0.22)
	for i in range(9):
		draw_rect(Rect2(0,float(i)*80.0,1280,81),top.lerp(middle,float(i)/8.0).lerp(low,float(i)/8.0))
	for i in range(38):
		var sx := float((i*97+41)%1260)+8.0
		var sy := float((i*53+19)%250)+14.0
		var twinkle := 0.42+0.38*(0.5+0.5*sin(_clock*2.0+float(i)))
		draw_circle(Vector2(sx,sy),1.0+float(i%3)*0.35,Color(0.78,0.86,1.0,twinkle))
	draw_circle(Vector2(1030,130),56.0,Color(0.67,0.76,0.94,0.10))
	draw_circle(Vector2(1030,130),31.0,Color(0.86,0.9,1.0,0.82))
	for i in range(17):
		var x := float(i)*82.0-20.0
		var h := 150.0+float((i*61)%235)
		var base := 530.0
		draw_rect(Rect2(x,base-h,68,h),Color(0.018,0.026,0.055))
		draw_rect(Rect2(x,base-h,68,h),Color(0.006,0.01,0.025),false,3.0)
		for row in range(5):
			for col in range(2):
				var lit := ((i*3+row*5+col*7)%6)<3
				var c := Color(0.91,0.69,0.43,0.55) if lit else Color(0.12,0.17,0.27,0.42)
				draw_rect(Rect2(x+12.0+float(col)*31.0,base-h+18.0+float(row)*34.0,11,15),c)
	_draw_halftone(Rect2(0,65,420,360),Color(0.68,0.77,0.98,0.055),18.0,1.0)
	draw_rect(Rect2(0,530,1280,190),Color(0.035,0.04,0.075))
	draw_line(Vector2(0,530),Vector2(1280,530),Color(0.006,0.009,0.02),6.0)


func _draw_dawn_city_backdrop() -> void:
	var top := Color(0.12,0.17,0.31)
	var mid := Color(0.39,0.33,0.43)
	var low := Color(0.92,0.53,0.36)
	for i in range(9):
		var t := float(i)/8.0
		draw_rect(Rect2(0,float(i)*80.0,1280,81),top.lerp(mid,t).lerp(low,pow(t,1.7)*0.72))
	draw_circle(Vector2(1035,295),88.0,Color(1.0,0.68,0.43,0.24))
	draw_circle(Vector2(1035,295),43.0,Color(1.0,0.73,0.5,0.6))
	for i in range(17):
		var x := float(i)*82.0-20.0
		var h := 145.0+float((i*59)%210)
		draw_rect(Rect2(x,530.0-h,70,h),Color(0.045,0.07,0.13))
		draw_rect(Rect2(x,530.0-h,70,h),Color(0.012,0.022,0.05),false,3.0)
		for row in range(4):
			for col in range(2):
				draw_rect(Rect2(x+13.0+float(col)*31.0,545.0-h+float(row)*36.0,11,15),Color(1.0,0.78,0.49,0.36))
	_draw_halftone(Rect2(0,60,430,330),Color(1.0,0.9,0.83,0.08),18.0,1.0)
	draw_rect(Rect2(0,530,1280,190),Color(0.12,0.13,0.17))
	draw_line(Vector2(0,530),Vector2(1280,530),Color(0.006,0.012,0.025),6.0)


func _draw_web_arc(hand: Vector2, anchor: Vector2, bend: Vector2) -> void:
	var control := (hand+anchor)*0.5+bend
	var rope := PackedVector2Array()
	for i in range(19):
		var t := float(i)/18.0
		rope.append(hand.lerp(control,t).lerp(control.lerp(anchor,t),t))
	draw_polyline(rope,Color(0.004,0.008,0.018),5.0)
	draw_polyline(rope,Color(0.92,0.96,1.0,0.92),2.1)


func _draw_night_flight_home() -> void:
	_draw_night_city_backdrop()
	var t := clampf(_stage_timer/4.7,0.0,1.0)
	var pos := Vector2(-80.0+t*1450.0,425.0-sin(t*PI)*310.0)
	var angle := lerpf(-0.52,0.36,t)
	var hand := pos+Vector2(10,-80).rotated(angle)
	var anchor := Vector2(250.0+sin(t*PI*1.5)*150.0,-65.0)
	_draw_web_arc(hand,anchor,Vector2(-95.0,42.0))
	_draw_spider_person(pos,1.08,false,false,true)
	# A thin living strand follows him for a moment, then sinks back beneath the suit.
	var tendril_alpha := 0.45+0.35*sin(_clock*5.0)
	draw_polyline(PackedVector2Array([
		pos+Vector2(-12,-63),pos+Vector2(-45,-94+sin(_clock*6.0)*9.0),
		pos+Vector2(-75,-74),pos+Vector2(-91,-111)
	]),Color(0.004,0.007,0.014,tendril_alpha),7.0)
	for i in range(7):
		var y := 360.0+float(i)*29.0
		draw_line(Vector2(660.0+float(i)*24.0,y),Vector2(850.0+float(i)*22.0,y-24.0),Color(0.84,0.9,1.0,0.11),2.0)


func _draw_home_window() -> void:
	_draw_night_city_backdrop()
	# Warm bedroom light against the cold night exterior.
	draw_rect(Rect2(710,170,430,390),Color(0.16,0.12,0.13))
	draw_rect(Rect2(710,170,430,390),Color(0.008,0.012,0.025),false,7.0)
	for x in [740.0,840.0,940.0,1040.0]:
		draw_line(Vector2(x,180),Vector2(x-8,548),Color(0.3,0.24,0.22,0.5),2.0)
	var t := clampf(_stage_timer/3.8,0.0,1.0)
	var pos := Vector2(80.0+t*830.0,410.0-sin(clampf(t*1.25,0.0,1.0)*PI)*185.0)
	var angle := lerpf(-0.5,0.12,t)
	if t < 0.75:
		var hand := pos+Vector2(10,-80).rotated(angle)
		_draw_web_arc(hand,Vector2(520,-24),Vector2(-70,24))
		_draw_spider_person(pos,1.0,false,false,true)
	else:
		var entry := clampf((t-0.75)/0.25,0.0,1.0)
		_draw_spider_person(Vector2(845.0+entry*115.0,445.0+entry*65.0),0.94,false,true,true)
	# Open the two window leaves as Peter reaches the sill.
	var open_amount := smoothstep(0.35,0.78,t)
	draw_rect(Rect2(790,270,258,210),Color(0.015,0.024,0.045))
	draw_rect(Rect2(790,270,258,210),Color(0.48,0.58,0.7),false,8.0)
	draw_line(Vector2(919,276),Vector2(919,476),Color(0.42,0.53,0.65),7.0)
	draw_line(Vector2(796,375),Vector2(1042,375),Color(0.42,0.53,0.65),7.0)
	draw_polygon(PackedVector2Array([
		Vector2(790,270),Vector2(919,276),Vector2(919,476),Vector2(790,480)
	]),PackedColorArray([Color(0.16,0.26,0.39,0.7*(1.0-open_amount))]))
	var leaf_end := Vector2(790.0-115.0*open_amount,270.0-23.0*open_amount)
	draw_line(Vector2(790,270),leaf_end,Color(0.65,0.75,0.86),6.0)
	draw_line(leaf_end,leaf_end+Vector2(0,210),Color(0.65,0.75,0.86),5.0)
	draw_line(Vector2(790,480),leaf_end+Vector2(0,210),Color(0.65,0.75,0.86),5.0)
	draw_rect(Rect2(790,480,258,15),Color(0.28,0.23,0.22))
	draw_line(Vector2(760,500),Vector2(1080,500),Color(0.006,0.012,0.025),8.0)
	if t > 0.58 and t < 0.82:
		draw_circle(Vector2(920,370),50.0,Color(0.75,0.88,1.0,0.07))


func _draw_home_room() -> void:
	_draw_comic_interior(Color(0.045,0.055,0.11),Color(0.22,0.16,0.19))
	# Window, desk, books and bed use the same bold ink lines as the combat backgrounds.
	draw_rect(Rect2(80,100,290,245),Color(0.025,0.045,0.09))
	draw_rect(Rect2(80,100,290,245),Color(0.006,0.012,0.025),false,6.0)
	draw_line(Vector2(225,105),Vector2(225,340),Color(0.42,0.54,0.65),5.0)
	draw_line(Vector2(85,220),Vector2(365,220),Color(0.42,0.54,0.65),5.0)
	draw_rect(Rect2(470,420,335,28),Color(0.2,0.13,0.11))
	draw_rect(Rect2(485,448,22,95),Color(0.13,0.08,0.075))
	draw_rect(Rect2(770,448,22,95),Color(0.13,0.08,0.075))
	for i in range(5):
		draw_rect(Rect2(890.0+float(i)*40.0,385.0-float(i%2)*13.0,32,12),Color(0.32,0.22,0.15))
	draw_rect(Rect2(420,535,520,95),Color(0.11,0.09,0.13))
	draw_rect(Rect2(420,520,520,34),Color(0.22,0.24,0.32))
	draw_rect(Rect2(420,520,520,34),Color(0.006,0.012,0.025),false,4.0)
	var shake := sin(_clock*15.0)*5.0
	_draw_spider_person(Vector2(640.0+shake,548.0),1.14,false,false,true)
	# Only short comic motion marks remain as Peter shakes out his arms; no detached tendrils.
	for side in [-1.0,1.0]:
		var x: float = 640.0 + float(side) * 72.0
		draw_line(Vector2(x,442.0),Vector2(x+side*13.0,426.0),Color(0.58,0.65,0.75,0.42),2.0)
		draw_line(Vector2(x+side*4.0,466.0),Vector2(x+side*17.0,452.0),Color(0.58,0.65,0.75,0.28),1.5)
	draw_circle(Vector2(640,365),125.0,Color(0.0,0.0,0.0,0.08))


func _draw_bedtime() -> void:
	_draw_comic_interior(Color(0.018,0.025,0.06),Color(0.08,0.075,0.12))
	draw_rect(Rect2(70,120,255,190),Color(0.018,0.032,0.07))
	draw_rect(Rect2(70,120,255,190),Color(0.006,0.012,0.025),false,5.0)
	for x in [190.0]:
		draw_line(Vector2(x,125),Vector2(x,305),Color(0.3,0.4,0.56),4.0)
	draw_rect(Rect2(330,430,640,180),Color(0.15,0.12,0.17))
	draw_rect(Rect2(330,430,640,180),Color(0.006,0.012,0.025),false,6.0)
	draw_rect(Rect2(350,414,600,48),Color(0.32,0.31,0.4))
	draw_rect(Rect2(350,414,600,48),Color(0.006,0.012,0.025),false,4.0)
	var t := clampf(_stage_timer/4.0,0.0,1.0)
	if t < 0.26:
		_draw_peter_person(Vector2(650,548),1.0,false,true)
		# The red-and-blue suit is folded on the chair, now looking ordinary again.
		draw_rect(Rect2(790,390,110,24),Color(0.12,0.16,0.23))
		draw_line(Vector2(790,390),Vector2(900,414),Color(0.006,0.012,0.025),4.0)
	else:
		# Peter finally falls asleep; the blanket rises to his shoulders.
		_draw_oval(Vector2(635,458),17.0,16.0,Color(0.82,0.62,0.5),Color(0.006,0.012,0.025),3.0)
		draw_polygon(PackedVector2Array([
			Vector2(600,474),Vector2(665,474),Vector2(700,592),Vector2(575,592)
		]),PackedColorArray([Color(0.17,0.23,0.34)]))
		draw_polyline(PackedVector2Array([Vector2(600,474),Vector2(665,474),Vector2(700,592),Vector2(575,592),Vector2(600,474)]),Color(0.006,0.012,0.025),4.0)
		draw_string(ThemeDB.fallback_font,Vector2(720,405+sin(_clock*2.0)*4.0),"Z",HORIZONTAL_ALIGNMENT_LEFT,-1.0,25,Color(0.82,0.9,1.0,0.8))
		draw_string(ThemeDB.fallback_font,Vector2(744,382+sin(_clock*2.0+0.5)*4.0),"z",HORIZONTAL_ALIGNMENT_LEFT,-1.0,18,Color(0.82,0.9,1.0,0.65))


func _draw_morning_flight() -> void:
	_draw_dawn_city_backdrop()
	var t := clampf(_stage_timer/4.2,0.0,1.0)
	var pos := Vector2(-80.0+t*1450.0,430.0-sin(t*PI)*300.0)
	var angle := lerpf(-0.5,0.35,t)
	var hand := pos+Vector2(10,-80).rotated(angle)
	_draw_web_arc(hand,Vector2(300.0+sin(t*PI)*160.0,-25.0),Vector2(-80.0,32.0))
	_draw_spider_swing_pose(pos,angle,1.06,t)
	for i in range(5):
		var y := 345.0+float(i)*32.0
		draw_line(Vector2(700.0+float(i)*24.0,y),Vector2(885.0+float(i)*20.0,y-22.0),Color(1.0,0.93,0.84,0.18),2.0)


func _draw_school_entry() -> void:
	_draw_dawn_city_backdrop()
	# Midtown High entrance. The Spider-Man silhouette vanishes behind the school;
	# Peter appears in his hoodie with his backpack before entering the corridor.
	draw_rect(Rect2(700,145,470,390),Color(0.16,0.2,0.27))
	draw_rect(Rect2(700,145,470,390),Color(0.006,0.012,0.025),false,7.0)
	draw_rect(Rect2(745,185,380,72),Color(0.04,0.075,0.11))
	draw_string(ThemeDB.fallback_font,Vector2(785,232),"MIDTOWN HIGH",HORIZONTAL_ALIGNMENT_LEFT,-1.0,35,Color(0.84,0.9,0.96))
	for x in [765.0,900.0,1035.0]:
		draw_rect(Rect2(x,290,95,170),Color(0.035,0.06,0.09))
		draw_rect(Rect2(x,290,95,170),Color(0.006,0.012,0.025),false,4.0)
	var t := clampf(_stage_timer/2.8,0.0,1.0)
	var peter_x := lerpf(250.0,640.0,t)
	_draw_school_peter(Vector2(peter_x,548.0),true,false)
	if t < 0.7:
		_draw_spider_person(Vector2(290.0-t*280.0,460.0-t*120.0),0.85,false,false,true)
	else:
		draw_circle(Vector2(420,425),38.0*(1.0-t)/0.3,Color(1.0,0.95,0.86,0.22))


func _draw_school_peter(position: Vector2, moving: bool, sense: bool) -> void:
	# Draw the backpack first so it sits behind Peter's shoulder.
	draw_rect(Rect2(position.x-29.0,position.y-100.0,22.0,48.0),Color(0.055,0.075,0.12))
	draw_rect(Rect2(position.x-29.0,position.y-100.0,22.0,48.0),Color(0.006,0.012,0.025),false,3.0)
	draw_line(Vector2(position.x-27.0,position.y-93.0),Vector2(position.x-9.0,position.y-93.0),Color(0.42,0.5,0.63),2.0)
	_draw_peter_person(position,0.96,false,moving)
	if sense:
		var head := position+Vector2(2.0,-123.0)
		for side in [-1.0,1.0]:
			var bolts := PackedVector2Array([
				head+Vector2(side*17.0,-8.0),head+Vector2(side*28.0,-22.0),
				head+Vector2(side*22.0,-30.0),head+Vector2(side*37.0,-43.0)
			])
			draw_polyline(bolts,Color(0.01,0.015,0.03),5.0)
			draw_polyline(bolts,Color(1.0,0.88,0.16),2.5)


func _draw_school_student(position: Vector2, scale: float, color: Color, phase: float, walking: bool = false) -> void:
	var bob := sin(_clock*2.8+phase)*1.2
	var sway := sin(_clock*3.1+phase)
	var step := sin(_clock*9.0+phase)*4.0 if walking else 0.0
	var ink := Color(0.008,0.014,0.028)
	draw_set_transform(position+Vector2(0,bob),sway*0.025,Vector2(scale,scale))
	var hip := Vector2(0,-39.0)
	_draw_limb(hip+Vector2(-5,0),Vector2(-9-step,-19),Color(0.12,0.15,0.22),ink,8.5)
	_draw_limb(Vector2(-9-step,-19),Vector2(-12-step,-1),Color(0.15,0.18,0.25),ink,7.0)
	_draw_limb(hip+Vector2(5,0),Vector2(9+step,-19),Color(0.1,0.13,0.2),ink,8.5)
	_draw_limb(Vector2(9+step,-19),Vector2(12+step,-1),Color(0.15,0.18,0.25),ink,7.0)
	var torso := PackedVector2Array([
		Vector2(-13,-83),Vector2(13,-83),Vector2(17,-48),Vector2(9,-40),
		Vector2(-9,-40),Vector2(-17,-48)
	])
	draw_polygon(torso,PackedColorArray([color]))
	draw_polyline(PackedVector2Array([torso[0],torso[1],torso[2],torso[3],torso[4],torso[5],torso[0]]),ink,3.0)
	var arm_a := Vector2(-13,-77)
	var arm_b := arm_a+Vector2(-8.0,16.0+sway*3.0)
	var arm_c := arm_b+Vector2(3.0,13.0)
	var arm_d := Vector2(13,-77)
	var arm_e := arm_d+Vector2(7.0,14.0-sway*4.0)
	var arm_f := arm_e+Vector2(5.0,12.0)
	_draw_limb(arm_a,arm_b,color.darkened(0.16),ink,7.0)
	_draw_limb(arm_b,arm_c,color,ink,5.8)
	_draw_limb(arm_d,arm_e,color.lightened(0.1),ink,7.0)
	_draw_limb(arm_e,arm_f,color,ink,5.8)
	draw_circle(arm_c,3.3,Color(0.77,0.54,0.42))
	draw_circle(arm_f,3.3,Color(0.77,0.54,0.42))
	var head := Vector2(1.0,-99.0)
	_draw_oval(head,11.5,13.5,Color(0.76,0.55,0.44),ink,2.4)
	var hair_color := Color(0.12,0.075,0.055)
	var hair_style := int(absf(position.x) / 48.0 + phase) % 3
	var hair := PackedVector2Array()
	match hair_style:
		0:
			hair = PackedVector2Array([
				head+Vector2(-11,-2),head+Vector2(-12,-10),head+Vector2(-7,-15),
				head+Vector2(-1,-13),head+Vector2(4,-17),head+Vector2(10,-11),
				head+Vector2(12,-2),head+Vector2(6,-6),head+Vector2(0,-7),
				head+Vector2(-6,-4)
			])
		1:
			hair = PackedVector2Array([
				head+Vector2(-11,-2),head+Vector2(-13,-10),head+Vector2(-7,-9),
				head+Vector2(-6,-17),head+Vector2(0,-11),head+Vector2(5,-18),
				head+Vector2(8,-10),head+Vector2(13,-8),head+Vector2(11,-1),
				head+Vector2(5,-5),head+Vector2(-2,-6)
			])
		_:
			hair = PackedVector2Array([
				head+Vector2(-12,-2),head+Vector2(-12,-9),head+Vector2(-8,-15),
				head+Vector2(-3,-14),head+Vector2(1,-17),head+Vector2(7,-14),
				head+Vector2(12,-8),head+Vector2(11,-1),head+Vector2(5,-5),
				head+Vector2(-1,-6),head+Vector2(-7,-4)
			])
	if hair_style == 1:
		hair_color = Color(0.075,0.055,0.045)
	elif hair_style == 2:
		hair_color = Color(0.22,0.12,0.075)
	draw_polygon(hair,PackedColorArray([hair_color]))
	var hair_outline := hair.duplicate()
	hair_outline.append(hair[0])
	draw_polyline(hair_outline,ink,2.1)
	draw_line(head+Vector2(-7,-11),head+Vector2(-1,-14),Color(0.38,0.25,0.16,0.75),1.4)
	draw_line(Vector2(-5,-100),Vector2(-1,-101),ink,1.3)
	draw_line(Vector2(3,-101),Vector2(7,-100),ink,1.3)
	draw_line(Vector2(-2,-92),Vector2(4,-92),Color(0.3,0.11,0.1),1.3)
	draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)


func _draw_school_whisper_group(center: Vector2, count: int, phase: float, shocked: bool = false) -> void:
	var colors := [Color(0.35,0.23,0.48),Color(0.12,0.36,0.42),Color(0.48,0.25,0.17)]
	for i in range(count):
		var offset := Vector2((float(i)-float(count-1)*0.5)*39.0,0.0)
		_draw_school_student(center+offset,0.82,colors[(i+int(phase))%colors.size()],phase+float(i)*0.8,false)
	var bubble := Vector2(center.x+float(count-1)*11.0,center.y-137.0+sin(_clock*2.0+phase)*2.0)
	if shocked:
		draw_string(ThemeDB.fallback_font,bubble+Vector2(-13,9),"?!",HORIZONTAL_ALIGNMENT_LEFT,-1.0,25,Color(1.0,0.82,0.18))
	else:
		draw_circle(bubble,17.0,Color(0.93,0.95,1.0,0.84))
		draw_circle(bubble+Vector2(-5,13),4.0,Color(0.93,0.95,1.0,0.84))
		draw_circle(bubble+Vector2(-12,19),2.5,Color(0.93,0.95,1.0,0.84))
		draw_string(ThemeDB.fallback_font,bubble+Vector2(-10,6),"...",HORIZONTAL_ALIGNMENT_LEFT,-1.0,14,Color(0.12,0.16,0.22))


func _draw_flash(position: Vector2, scale: float, pose: int) -> void:
	var rotation := -PI/2.0 if pose == 3 else 0.0
	draw_set_transform(position,rotation,Vector2(scale,scale))
	var ink := Color(0.008,0.014,0.028)
	var jersey := Color(0.58,0.09,0.13)
	var jersey_light := Color(0.83,0.16,0.19)
	var pants := Color(0.12,0.16,0.23)
	var skin := Color(0.82,0.59,0.45)
	var hip := Vector2(0,-43)
	var lean := 6.0 if pose == 1 or pose == 2 else 0.0
	var knee_a := Vector2(-13,-21)
	var foot_a := Vector2(-17,-1)
	var knee_b := Vector2(13,-21)
	var foot_b := Vector2(17,-1)
	_draw_limb(hip+Vector2(-6,0),knee_a,pants,ink,12.5)
	_draw_limb(knee_a,foot_a,pants,ink,10.0)
	_draw_limb(hip+Vector2(6,0),knee_b,pants,ink,12.5)
	_draw_limb(knee_b,foot_b,pants,ink,10.0)
	var torso := PackedVector2Array([
		Vector2(-21+lean,-94),Vector2(21+lean,-94),Vector2(25,-76),
		Vector2(19,-44),Vector2(-19,-44),Vector2(-25,-76)
	])
	draw_polygon(torso,PackedColorArray([jersey]))
	draw_polyline(PackedVector2Array([torso[0],torso[1],torso[2],torso[3],torso[4],torso[5],torso[0]]),ink,4.0)
	draw_polygon(PackedVector2Array([Vector2(-9+lean,-91),Vector2(9+lean,-91),Vector2(7,-49),Vector2(-7,-49)]),PackedColorArray([jersey_light]))
	draw_string(ThemeDB.fallback_font,Vector2(-10+lean,-60),"8",HORIZONTAL_ALIGNMENT_LEFT,-1.0,20,Color(1.0,0.84,0.68))
	var shoulder_a := Vector2(-17+lean,-86)
	var shoulder_b := Vector2(17+lean,-86)
	var elbow_a := shoulder_a+Vector2(-10,18)
	var hand_a := elbow_a+Vector2(-3,15)
	var elbow_b := shoulder_b+Vector2(11,14)
	var hand_b := elbow_b+Vector2(6,12)
	if pose == 1:
		elbow_a += Vector2(-8,-5)
		hand_a += Vector2(-13,-4)
	elif pose == 2:
		elbow_b = shoulder_b+Vector2(28,-13)
		hand_b = elbow_b+Vector2(22,-6)
	_draw_limb(shoulder_a,elbow_a,jersey_light,ink,11.0)
	_draw_limb(elbow_a,hand_a,jersey,ink,9.0)
	_draw_limb(shoulder_b,elbow_b,jersey,ink,11.0)
	_draw_limb(elbow_b,hand_b,jersey_light,ink,9.0)
	draw_circle(hand_a,5.0,skin)
	draw_circle(hand_b,5.0,skin)
	_draw_oval(Vector2(0,-111),14.0,16.5,skin,ink,3.0)
	draw_polygon(PackedVector2Array([
		Vector2(-14,-112),Vector2(-12,-125),Vector2(-5,-131),Vector2(5,-130),
		Vector2(14,-122),Vector2(12,-113),Vector2(6,-119),Vector2(-3,-119)
	]),PackedColorArray([Color(0.47,0.31,0.17)]))
	draw_polyline(PackedVector2Array([
		Vector2(-14,-112),Vector2(-12,-125),Vector2(-5,-131),Vector2(5,-130),
		Vector2(14,-122)
	]),ink,2.0)
	draw_line(Vector2(-7,-110),Vector2(-2,-111),ink,1.7)
	draw_line(Vector2(3,-111),Vector2(8,-110),ink,1.7)
	if _is_speaking("ФЛЭШ ТОМПСОН") and sin(_clock*15.0)>0.0:
		_draw_oval(Vector2(1,-101),3.0,2.0,Color(0.23,0.07,0.06),ink,0.8)
	else:
		draw_line(Vector2(-3,-101),Vector2(4,-101),Color(0.28,0.1,0.08),1.4)
	draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)


func _draw_school_background() -> void:
	_draw_comic_interior(Color(0.16,0.22,0.31),Color(0.49,0.48,0.49))
	# School windows and corridor lights.
	for x in [70.0,250.0,430.0,610.0,790.0,970.0,1150.0]:
		draw_rect(Rect2(x,92,145,248),Color(0.22,0.34,0.43))
		draw_rect(Rect2(x,92,145,248),Color(0.006,0.012,0.025),false,5.0)
		draw_line(Vector2(x+72,97),Vector2(x+72,335),Color(0.67,0.76,0.81,0.52),3.0)
		draw_line(Vector2(x+6,218),Vector2(x+139,218),Color(0.67,0.76,0.81,0.38),2.0)
	for x in [150.0,475.0,800.0,1125.0]:
		draw_rect(Rect2(x-55,48,110,13),Color(0.85,0.9,0.92))
		draw_circle(Vector2(x,55),18.0,Color(0.9,0.95,1.0,0.09))
	# Lockers down the far wall, alternating school colors.
	for i in range(16):
		var x := float(i)*81.0
		var locker_color := Color(0.13,0.27,0.35) if i%2==0 else Color(0.18,0.23,0.32)
		draw_rect(Rect2(x,352,76,165),locker_color)
		draw_rect(Rect2(x,352,76,165),Color(0.006,0.012,0.025),false,3.0)
		draw_line(Vector2(x+63,365),Vector2(x+63,500),Color(0.51,0.62,0.68),2.0)
		draw_circle(Vector2(x+55,436),2.4,Color(0.78,0.82,0.83))
	# Floor perspective tiles and comic halftone.
	draw_rect(Rect2(0,520,1280,200),Color(0.16,0.17,0.2))
	for x in range(-60,1400,130):
		draw_line(Vector2(float(x),520),Vector2(float(x+75),720),Color(0.075,0.09,0.12),2.0)
	for y in [575.0,635.0,695.0]:
		draw_line(Vector2(0,y),Vector2(1280,y),Color(0.075,0.09,0.12),2.0)
	draw_rect(Rect2(430,105,420,54),Color(0.035,0.07,0.11))
	draw_rect(Rect2(430,105,420,54),Color(0.006,0.012,0.025),false,4.0)
	draw_string(ThemeDB.fallback_font,Vector2(487,143),"MIDTOWN HIGH",HORIZONTAL_ALIGNMENT_LEFT,-1.0,28,Color(0.83,0.9,0.95))
	_draw_halftone(Rect2(0,160,240,290),Color(0.88,0.92,0.96,0.08),16.0,1.0)


func _draw_school_crowd(shocked: bool = false) -> void:
	# Two groups whisper together until Flash knocks him down; then the whispers stop.
	_draw_school_whisper_group(Vector2(280,548),3,0.5,shocked)
	_draw_school_whisper_group(Vector2(545,548),2,2.2,shocked)
	_draw_school_whisper_group(Vector2(1040,548),3,4.0,shocked)
	if not shocked:
		for i in range(4):
			var x := fposmod(_clock*74.0+float(i)*337.0,1500.0)-100.0
			var y := 545.0-float(i%2)*22.0
			_draw_school_student(Vector2(x,y),0.63,Color(0.12,0.27+float(i)*0.035,0.31),float(i)*1.7,true)


func _draw_school_corridor(after_flash: bool) -> void:
	_draw_school_background()
	_draw_school_crowd(after_flash and _stage_timer < 3.2)
	if after_flash:
		_draw_flash(Vector2(880,585),0.98,3)
		_draw_school_peter(Vector2(_school_x,548),_school_moving,false)
		if _school_x < 760.0:
			draw_string(ThemeDB.fallback_font,Vector2(825,350),"...",HORIZONTAL_ALIGNMENT_LEFT,-1.0,30,Color(0.94,0.95,1.0))
	else:
		_draw_flash(Vector2(840,548),1.12,0)
		_draw_school_peter(Vector2(_school_x,548),_school_moving,false)


func _draw_flash_confrontation() -> void:
	_draw_school_background()
	_draw_school_crowd()
	_draw_flash(Vector2(840,548),1.12,1)
	_draw_school_peter(Vector2(685,548),false,false)
	if _dialogue_index == 0:
		draw_line(Vector2(820,405),Vector2(748,350),Color(0.006,0.012,0.025),4.0)
	elif _dialogue_index >= 2:
		draw_circle(Vector2(840,370),56.0,Color(0.8,0.1,0.12,0.08))


func _draw_flash_dodge() -> void:
	_draw_school_background()
	_draw_school_crowd()
	var p := clampf(_stage_timer/1.15,0.0,1.0)
	_draw_flash(Vector2(840,548),1.12,2)
	var dodge_x := 685.0-22.0*sin(p*PI)
	_draw_school_peter(Vector2(dodge_x,558.0),false,true)
	for i in range(5):
		var y := 380.0+float(i)*21.0
		draw_line(Vector2(765,y),Vector2(700,y-12.0),Color(1.0,0.88,0.17,0.3),3.0)
	draw_circle(Vector2(660,395),60.0+sin(_clock*14.0)*8.0,Color(1.0,0.9,0.15,0.08))
	draw_arc(Vector2(660,395),60.0,0.0,TAU,32,Color(1.0,0.9,0.15,0.8),3.0)


func _draw_flash_prompt() -> void:
	_draw_school_background()
	_draw_school_crowd()
	_draw_flash(Vector2(840,548),1.12,1)
	_draw_school_peter(Vector2(685,548),false,true)
	var center := Vector2(640,285)
	var points := PackedVector2Array()
	for i in range(20):
		var angle := float(i)*TAU/20.0
		var radius := 112.0 if i%2==0 else 76.0
		points.append(center+Vector2(cos(angle)*radius,sin(angle)*radius))
	draw_polygon(points,PackedColorArray([Color(1.0,0.82,0.12,0.94)]))
	var border := points.duplicate()
	border.append(points[0])
	draw_polyline(border,Color(0.006,0.012,0.025),6.0)
	draw_string(ThemeDB.fallback_font,Vector2(515,296),"УДАРЬ ЕГО!",HORIZONTAL_ALIGNMENT_LEFT,-1.0,38,Color(0.88,0.12,0.12))
	draw_string(ThemeDB.fallback_font,Vector2(556,341),"J / ЛКМ",HORIZONTAL_ALIGNMENT_LEFT,-1.0,20,Color(0.08,0.1,0.15))


func _draw_flash_hit() -> void:
	_draw_school_background()
	_draw_school_crowd()
	var p := clampf(_stage_timer/1.55,0.0,1.0)
	var peter_pos := Vector2(685.0+sin(clampf(p/0.55,0.0,1.0)*PI*0.5)*116.0,548.0)
	_draw_school_peter(peter_pos,false,false)
	if p < 0.38:
		_draw_flash(Vector2(840,548),1.12,2)
	else:
		var knockback := smoothstep(0.38,1.0,p)
		_draw_flash(Vector2(840.0+knockback*210.0,548.0+knockback*25.0),1.12,3 if p>0.72 else 1)
	if p > 0.28 and p < 0.65:
		var burst_center := Vector2(830,445)
		draw_circle(burst_center,60.0*(1.0-absf(p-0.46)*4.0),Color(1.0,0.86,0.2,0.5))
		for i in range(12):
			var angle := float(i)*TAU/12.0
			draw_line(burst_center,burst_center+Vector2(cos(angle),sin(angle))*88.0,Color(1.0,0.9,0.2,0.85),4.0)
		draw_string(ThemeDB.fallback_font,Vector2(785,360),"WHAM!",HORIZONTAL_ALIGNMENT_LEFT,-1.0,38,Color(1.0,0.2,0.16))


func _draw_flash_reaction() -> void:
	_draw_school_background()
	_draw_school_crowd(true)
	_draw_flash(Vector2(900,585),1.08,3)
	_draw_school_peter(Vector2(695,548),false,false)
	# The fallen Flash and stunned classmates hold the corridor in a brief silence.
	draw_circle(Vector2(900,476),45.0,Color(0.03,0.035,0.05,0.12))


func _draw_school_dismissal() -> void:
	_draw_school_background()
	_draw_school_crowd()
	var t := clampf(_stage_timer/2.2,0.0,1.0)
	_draw_school_peter(Vector2(250.0+t*900.0,548),true,false)
	# Hall empties and the colour temperature warms as the school day ends.
	draw_rect(Rect2(0,0,1280,720),Color(0.95,0.47,0.25,0.13*t))


func _draw_evening_rooftop_backdrop() -> void:
	var top := Color(0.10,0.07,0.17)
	var mid := Color(0.34,0.15,0.25)
	var low := Color(0.78,0.34,0.26)
	for i in range(9):
		var t := float(i)/8.0
		draw_rect(Rect2(0,float(i)*80.0,1280,81),top.lerp(mid,t).lerp(low,pow(t,1.65)*0.82))
	draw_circle(Vector2(1020,255),92.0,Color(1.0,0.49,0.30,0.22))
	draw_circle(Vector2(1020,255),48.0,Color(1.0,0.62,0.39,0.58))
	for i in range(17):
		var x := float(i)*82.0-20.0
		var h := 145.0+float((i*59)%210)
		draw_rect(Rect2(x,530.0-h,70,h),Color(0.035,0.045,0.09))
		draw_rect(Rect2(x,530.0-h,70,h),Color(0.008,0.012,0.03),false,3.0)
		for row in range(4):
			for col in range(2):
				draw_rect(Rect2(x+13.0+float(col)*31.0,545.0-h+float(row)*36.0,11,15),Color(1.0,0.66,0.4,0.28))
	_draw_halftone(Rect2(0,60,430,330),Color(1.0,0.84,0.77,0.07),18.0,1.0)
	draw_rect(Rect2(0,530,1280,190),Color(0.11,0.10,0.15))
	draw_line(Vector2(0,530),Vector2(1280,530),Color(0.006,0.012,0.025),6.0)


func _draw_rooftop_suit(show_peter: bool = true, show_folded_suit: bool = true) -> void:
	_draw_evening_rooftop_backdrop()
	var t := clampf(_stage_timer/5.0,0.0,1.0)
	draw_rect(Rect2(0,558,1280,162),Color(0.11,0.12,0.16))
	draw_line(Vector2(0,558),Vector2(1280,558),Color(0.006,0.012,0.025),7.0)
	draw_rect(Rect2(100,430,175,125),Color(0.14,0.17,0.21))
	draw_rect(Rect2(100,430,175,125),Color(0.006,0.012,0.025),false,5.0)
	for i in range(4):
		draw_line(Vector2(118,450+float(i)*22),Vector2(255,450+float(i)*22),Color(0.38,0.45,0.52),3.0)
	if show_peter and t <= 0.66:
		_draw_school_peter(Vector2(620,558),false,false)
	# The folded suit changes from familiar red/blue fabric to an organic black shell.
	if show_folded_suit:
		var suit_box := Rect2(790,472,190,66)
		draw_rect(suit_box,Color(0.035,0.05,0.075))
		draw_rect(suit_box,Color(0.006,0.012,0.025),false,4.0)
		if t < 0.35:
			draw_polygon(PackedVector2Array([
				Vector2(815,490),Vector2(858,480),Vector2(900,500),Vector2(950,490),
				Vector2(956,530),Vector2(832,530)
			]),PackedColorArray([Color(0.08,0.29,0.48)]))
			draw_polygon(PackedVector2Array([
				Vector2(855,486),Vector2(886,490),Vector2(890,525),Vector2(842,527)
			]),PackedColorArray([Color(0.84,0.11,0.16)]))
		else:
			var tendril_amount := clampf((t-0.25)/0.55,0.0,1.0)
			for i in range(5):
				var root := Vector2(870.0+float(i)*13.0,500.0)
				var tip := Vector2(620.0+float(i)*7.0,430.0+sin(_clock*4.0+float(i))*22.0)
				draw_polyline(PackedVector2Array([root,root.lerp(tip,0.48),tip]),Color(0.004,0.007,0.014,0.85*tendril_amount),5.0+float(i%2)*2.0)
			# A black organic sheen spreads across the folded fabric.
			draw_rect(Rect2(810,480,150,48),Color(0.004,0.007,0.014,0.92*tendril_amount))
			draw_polyline(PackedVector2Array([Vector2(814,493),Vector2(850,485),Vector2(900,499),Vector2(950,488)]),Color(0.32,0.38,0.47,0.8*tendril_amount),3.0)
	if t > 0.66 and show_peter:
		var merge := clampf((t-0.66)/0.34,0.0,1.0)
		_draw_spider_person(Vector2(620,558),1.08,false,false,false,true)
		draw_circle(Vector2(620,440),95.0*merge,Color(0.01,0.015,0.025,0.12*merge))
	elif show_peter:
		draw_string(ThemeDB.fallback_font,Vector2(805,455),"...",HORIZONTAL_ALIGNMENT_LEFT,-1.0,24,Color(0.9,0.94,1.0,0.8))


func _draw_black_suit_reveal() -> void:
	_draw_rooftop_suit(false,false)
	_draw_spider_person(Vector2(620,558),1.12,false,false,false,true)
	for i in range(9):
		var angle := _clock*0.6+float(i)*TAU/9.0
		var p := Vector2(620,440)+Vector2(cos(angle)*130.0,sin(angle)*75.0)
		draw_circle(p,2.0+sin(_clock*4.0+float(i))*1.0,Color(0.58,0.68,0.82,0.55))


func _draw_patrol_start() -> void:
	_draw_night_city_backdrop()
	var t := clampf(_stage_timer/3.0,0.0,1.0)
	_draw_spider_person(Vector2(610,558),1.16,false,false,false,true)
	# Black web and living shield silhouettes preview the new move set.
	draw_polyline(PackedVector2Array([
		Vector2(620,458),Vector2(665,410),Vector2(735,390),Vector2(800,348)
	]),Color(0.004,0.007,0.014),12.0)
	draw_polyline(PackedVector2Array([
		Vector2(640,465),Vector2(685,430),Vector2(730,438),Vector2(765,485)
	]),Color(0.004,0.007,0.014),8.0)
	if t > 0.2:
		draw_string(ThemeDB.fallback_font,Vector2(350,180),"СИМБИОТ АКТИВЕН",HORIZONTAL_ALIGNMENT_LEFT,-1.0,26,Color(0.9,0.95,1.0))
		draw_string(ThemeDB.fallback_font,Vector2(350,215),"V — ЩУПАЛЬЦЕ     B — ЩИТ",HORIZONTAL_ALIGNMENT_LEFT,-1.0,18,Color(0.73,0.82,0.96))



func _draw_venom_city_backdrop() -> void:
	_draw_night_city_backdrop()
	draw_rect(Rect2(0, 330, 1280, 220), Color(0.035, 0.045, 0.075, 0.82))
	draw_rect(Rect2(0, 330, 1280, 220), Color(0.006, 0.01, 0.022), false, 5.0)
	for x in [80.0, 220.0, 1060.0, 1190.0]:
		draw_rect(Rect2(x, 355, 88, 160), Color(0.08, 0.095, 0.13))
		draw_rect(Rect2(x, 355, 88, 160), Color(0.006, 0.01, 0.022), false, 3.0)
	for y in [390.0, 445.0, 500.0]:
		draw_line(Vector2(0, y), Vector2(1280, y), Color(0.25, 0.29, 0.36, 0.28), 2.0)
	draw_rect(Rect2(0, 548, 1280, 172), Color(0.055, 0.06, 0.09))
	draw_line(Vector2(0, 548), Vector2(1280, 548), Color(0.006, 0.01, 0.022), 6.0)


func _draw_gang_thug(position: Vector2, scale: float = 1.0, fallen: bool = false) -> void:
	draw_set_transform(position, -0.12 if fallen else 0.0, Vector2(scale, scale))
	var ink := Color(0.004, 0.008, 0.018)
	var jacket := Color(0.12, 0.14, 0.19)
	var pants := Color(0.065, 0.08, 0.12)
	var skin := Color(0.62, 0.43, 0.34)
	_draw_limb(Vector2(-5,-40),Vector2(-11,-20),pants,ink,10.0)
	_draw_limb(Vector2(-11,-20),Vector2(-15,-1),pants,ink,8.0)
	_draw_limb(Vector2(5,-40),Vector2(11,-20),pants,ink,10.0)
	_draw_limb(Vector2(11,-20),Vector2(15,-1),pants,ink,8.0)
	var body := PackedVector2Array([Vector2(-19,-88),Vector2(18,-88),Vector2(22,-50),Vector2(12,-42),Vector2(-13,-42),Vector2(-22,-50)])
	draw_polygon(body,PackedColorArray([jacket]))
	draw_polyline(PackedVector2Array([body[0],body[1],body[2],body[3],body[4],body[5],body[0]]),ink,3.5)
	_draw_limb(Vector2(-17,-80),Vector2(-30,-62),jacket,ink,8.5)
	_draw_limb(Vector2(-30,-62),Vector2(-29,-47),jacket,ink,6.8)
	_draw_limb(Vector2(17,-80),Vector2(30,-65),jacket,ink,8.5)
	_draw_limb(Vector2(30,-65),Vector2(35,-52),jacket,ink,6.8)
	_draw_oval(Vector2(0,-105),12.0,14.0,skin,ink,2.6)
	var hair := PackedVector2Array([Vector2(-12,-106),Vector2(-12,-119),Vector2(-6,-127),Vector2(6,-127),Vector2(13,-117),Vector2(12,-105),Vector2(4,-111),Vector2(-5,-112)])
	draw_polygon(hair,PackedColorArray([Color(0.055,0.065,0.09)]))
	draw_line(Vector2(-6,-104),Vector2(-2,-105),ink,1.7)
	draw_line(Vector2(3,-105),Vector2(7,-104),ink,1.7)
	draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)


func _draw_venom_last_stand(show_prompt: bool) -> void:
	_draw_venom_city_backdrop()
	var pulse := 0.5 + 0.5 * sin(_clock * 2.8)
	_draw_spider_person(Vector2(495,548),1.35,false,false,false,true)
	_draw_gang_thug(Vector2(845,548),1.12)
	for side in [-1.0,1.0]:
		var root := Vector2(502.0 + side * 5.0,470.0)
		var strand := PackedVector2Array([root,root+Vector2(side*28.0,-24.0-pulse*8.0),root+Vector2(side*35.0,-54.0+pulse*10.0)])
		draw_polyline(strand,Color(0.004,0.007,0.014),5.5)
	if show_prompt:
		var center := Vector2(640,250)
		var points := PackedVector2Array()
		for i in range(20):
			var angle := float(i)*TAU/20.0
			var radius := 125.0 if i%2==0 else 88.0
			points.append(center+Vector2(cos(angle)*radius,sin(angle)*radius))
		draw_polygon(points,PackedColorArray([Color(0.055,0.008,0.018,0.96)]))
		var border := points.duplicate()
		border.append(points[0])
		draw_polyline(border,Color(0.92,0.88,0.85),4.0)
		draw_string(ThemeDB.fallback_font,Vector2(484,259),"УБЕЙ ЕГО!",HORIZONTAL_ALIGNMENT_LEFT,-1.0,42,Color(1.0,0.26,0.22))
		draw_string(ThemeDB.fallback_font,Vector2(560,310),"J / ЛКМ",HORIZONTAL_ALIGNMENT_LEFT,-1.0,20,Color(0.92,0.92,0.95))


func _draw_venom_kill() -> void:
	_draw_venom_city_backdrop()
	var t := clampf(_stage_timer/1.65,0.0,1.0)
	var lunge := smoothstep(0.0,0.52,t)
	var fall := smoothstep(0.52,1.0,t)
	_draw_spider_person(Vector2(500.0+lunge*310.0,548.0-sin(lunge*PI)*55.0),1.36,false,false,true,true)
	_draw_gang_thug(Vector2(845.0+fall*245.0,548.0+fall*42.0),1.1-fall*0.08,fall>0.78)
	if t>0.25 and t<0.68:
		var pulse := sin((t-0.25)/0.43*PI)
		var center := Vector2(820,420)
		draw_circle(center,46.0+pulse*82.0,Color(0.95,0.94,0.82,0.22*pulse))
		for i in range(14):
			var angle := float(i)*TAU/14.0
			draw_line(center,center+Vector2(cos(angle),sin(angle))*(92.0+pulse*42.0),Color(0.86,0.92,1.0,pulse*0.8),3.0)
		draw_string(ThemeDB.fallback_font,Vector2(750,330),"THOOM!",HORIZONTAL_ALIGNMENT_LEFT,-1.0,38,Color(0.94,0.16,0.13))
	if t>0.72:
		draw_rect(Rect2(0,0,1280,720),Color(0.004,0.006,0.014,(t-0.72)*0.72))


func _draw_venom_realization() -> void:
	_draw_venom_city_backdrop()
	_draw_spider_person(Vector2(600,548),1.32,false,true,false,true)
	var pulse := sin(_clock*5.0)
	for side in [-1.0,1.0]:
		var root := Vector2(604.0+side*5.0,470.0)
		var tip := root+Vector2(side*(30.0+pulse*5.0),-22.0)
		draw_polyline(PackedVector2Array([root,tip,tip+Vector2(-side*8.0,12.0)]),Color(0.003,0.006,0.012),5.0)
	draw_circle(Vector2(590,370),140.0,Color(0.0,0.0,0.0,0.13))


func _draw_bugle_backdrop() -> void:
	_draw_comic_interior(Color(0.075,0.095,0.14),Color(0.23,0.19,0.2))
	for x in [65.0,275.0,485.0,695.0,905.0,1115.0]:
		draw_rect(Rect2(x,78,150,260),Color(0.035,0.07,0.12))
		draw_rect(Rect2(x,78,150,260),Color(0.006,0.012,0.025),false,4.0)
		draw_line(Vector2(x+75,82),Vector2(x+75,334),Color(0.49,0.62,0.73,0.45),2.0)
	draw_rect(Rect2(0,455,1280,265),Color(0.12,0.11,0.14))
	for x in [80.0,400.0,725.0,1030.0]:
		draw_rect(Rect2(x,435,220,22),Color(0.13,0.085,0.06))
		draw_rect(Rect2(x,435,220,22),Color(0.006,0.012,0.025),false,3.0)
		draw_rect(Rect2(x+20,457,12,95),Color(0.09,0.07,0.065))
		draw_rect(Rect2(x+188,457,12,95),Color(0.09,0.07,0.065))
	draw_rect(Rect2(348,28,584,62),Color(0.48,0.055,0.05))
	draw_rect(Rect2(348,28,584,62),Color(0.006,0.012,0.025),false,4.0)
	draw_string(ThemeDB.fallback_font,Vector2(401,72),"DAILY BUGLE",HORIZONTAL_ALIGNMENT_LEFT,-1.0,42,Color(0.98,0.94,0.85))
	_draw_halftone(Rect2(40,350,260,180),Color(0.93,0.9,0.82,0.06),16.0,0.9)


func _draw_bugle_entry() -> void:
	_draw_bugle_backdrop()
	var t := clampf(_stage_timer/2.8,0.0,1.0)
	_draw_peter_person(Vector2(-90.0+t*490.0,548),1.25,false,true)
	_draw_school_student(Vector2(1000,548),0.82,Color(0.18,0.21,0.28),1.7,false)
	_draw_school_student(Vector2(1140,548),0.78,Color(0.22,0.16,0.18),2.8,false)


func _draw_bugle_office() -> void:
	_draw_bugle_backdrop()
	draw_rect(Rect2(620,420,560,48),Color(0.18,0.105,0.06))
	draw_rect(Rect2(620,420,560,48),Color(0.006,0.012,0.025),false,5.0)
	draw_rect(Rect2(700,468,24,90),Color(0.10,0.07,0.055))
	draw_rect(Rect2(1080,468,24,90),Color(0.10,0.07,0.055))
	for i in range(3):
		var photo := Rect2(835.0+float(i)*78.0,392.0-float(i%2)*11.0,62.0,42.0)
		draw_rect(photo,Color(0.87,0.88,0.83))
		draw_rect(photo,Color(0.006,0.012,0.025),false,2.0)
		draw_polygon(PackedVector2Array([photo.position+Vector2(5,30),photo.position+Vector2(28,6),photo.position+Vector2(48,30)]),PackedColorArray([Color(0.04,0.055,0.085)]))
	_draw_peter_person(Vector2(270,548),1.27,false,false)
	_draw_jameson(Vector2(805,548),1.40)
	_draw_eddie(Vector2(1080,548),1.34)


func _draw_bugle_exit() -> void:
	_draw_bugle_backdrop()
	_draw_peter_person(Vector2(420.0-clampf(_stage_timer/3.2,0.0,1.0)*520.0,548),1.27,false,true)
	_draw_jameson(Vector2(805,548),1.40)
	_draw_eddie(Vector2(1080,548),1.34)


func _draw_act_two_home() -> void:
	_draw_city_backdrop(Color(0.012, 0.025, 0.06), Color(0.10, 0.055, 0.12))
	draw_rect(Rect2(0, 0, 1280, 720), Color(0.008, 0.012, 0.026, 0.32))
	draw_rect(Rect2(110, 82, 1060, 458), Color(0.035, 0.045, 0.075))
	draw_rect(Rect2(110, 82, 1060, 458), Color(0.004, 0.008, 0.018), false, 8.0)
	draw_rect(Rect2(760, 125, 315, 235), Color(0.025, 0.055, 0.11))
	for x in [790.0, 870.0, 950.0, 1030.0]:
		draw_rect(Rect2(x, 150, 34, 188), Color(0.96, 0.64, 0.31, 0.22))
	draw_line(Vector2(918, 125), Vector2(918, 360), Color(0.005, 0.01, 0.025), 8.0)
	draw_line(Vector2(760, 242), Vector2(1075, 242), Color(0.005, 0.01, 0.025), 8.0)
	draw_rect(Rect2(178, 468, 500, 48), Color(0.15, 0.10, 0.095))
	draw_rect(Rect2(178, 468, 500, 48), Color(0.005, 0.009, 0.02), false, 4.0)
	draw_rect(Rect2(214, 515, 22, 72), Color(0.10, 0.07, 0.065))
	draw_rect(Rect2(620, 515, 22, 72), Color(0.10, 0.07, 0.065))
	_draw_peter_person(Vector2(430, 548), 1.45, false, false)
	draw_string(ThemeDB.fallback_font, Vector2(790, 415), "02:17 AM", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 22, Color(0.72, 0.83, 0.98))
	_draw_halftone(Rect2(760, 125, 315, 235), Color(0.88, 0.82, 0.72, 0.08), 16.0, 1.0)


func _draw_act_two_eddie() -> void:
	_draw_bugle_backdrop()
	draw_rect(Rect2(0, 0, 1280, 720), Color(0.12, 0.012, 0.02, 0.24))
	draw_rect(Rect2(70, 135, 560, 330), Color(0.10, 0.07, 0.065))
	draw_rect(Rect2(70, 135, 560, 330), Color(0.006, 0.01, 0.02), false, 5.0)
	for i in range(5):
		var photo := Rect2(98.0 + float(i % 3) * 170.0, 165.0 + float(i / 3) * 128.0, 132.0, 92.0)
		draw_rect(photo, Color(0.78, 0.82, 0.84))
		draw_rect(photo, Color(0.005, 0.009, 0.02), false, 3.0)
		draw_polygon(PackedVector2Array([photo.position + Vector2(8, 76), photo.position + Vector2(65, 12), photo.position + Vector2(122, 76)]), PackedColorArray([Color(0.025, 0.035, 0.055)]))
		draw_circle(photo.position + Vector2(65, 45), 15.0, Color(0.008, 0.012, 0.022))
		draw_line(photo.position + Vector2(65, 52), photo.position + Vector2(65, 76), Color(0.008, 0.012, 0.022), 12.0)
	draw_line(Vector2(120, 110), Vector2(540, 500), Color(0.72, 0.12, 0.11), 3.0)
	draw_line(Vector2(535, 110), Vector2(160, 500), Color(0.72, 0.12, 0.11), 3.0)
	_draw_eddie(Vector2(910, 548), 1.52)
	draw_string(ThemeDB.fallback_font, Vector2(755, 300), "CASE FILE #02", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 24, Color(1.0, 0.28, 0.2))


func _draw_act_two_harry() -> void:
	_draw_comic_interior(Color(0.055, 0.08, 0.12), Color(0.16, 0.19, 0.23))
	draw_rect(Rect2(75, 110, 1130, 370), Color(0.045, 0.075, 0.12))
	draw_rect(Rect2(75, 110, 1130, 370), Color(0.004, 0.01, 0.022), false, 6.0)
	draw_rect(Rect2(445, 178, 390, 175), Color(0.02, 0.055, 0.085))
	draw_string(ThemeDB.fallback_font, Vector2(542, 270), "OSCORP", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 58, Color(0.32, 0.76, 0.88))
	draw_line(Vector2(640, 115), Vector2(640, 472), Color(0.52, 0.62, 0.72, 0.16), 3.0)
	_draw_harry(Vector2(440, 548), 1.5)
	_draw_peter_person(Vector2(835, 548), 1.45, false, false)
	draw_string(ThemeDB.fallback_font, Vector2(420, 635), "ГАРРИ", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 18, Color(0.82, 0.9, 0.98))
	draw_string(ThemeDB.fallback_font, Vector2(815, 635), "ПИТЕР", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 18, Color(0.82, 0.9, 0.98))


func _draw_act_two_church() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color(0.012, 0.016, 0.034))
	for x in [90.0, 360.0, 920.0, 1190.0]:
		draw_polygon(PackedVector2Array([Vector2(x - 86, 0), Vector2(x, 165), Vector2(x + 86, 0)]), PackedColorArray([Color(0.035, 0.06, 0.11)]))
		draw_rect(Rect2(x - 72, 165, 144, 310), Color(0.045, 0.065, 0.105))
		draw_rect(Rect2(x - 72, 165, 144, 310), Color(0.004, 0.008, 0.02), false, 5.0)
		for j in range(3):
			draw_line(Vector2(x - 52 + float(j) * 52.0, 172), Vector2(x - 52 + float(j) * 52.0, 458), Color(0.38, 0.26, 0.44, 0.42), 4.0)
	draw_rect(Rect2(0, 560, 1280, 160), Color(0.055, 0.045, 0.055))
	draw_line(Vector2(0, 560), Vector2(1280, 560), Color(0.005, 0.008, 0.016), 7.0)
	draw_rect(Rect2(520, 80, 240, 260), Color(0.10, 0.12, 0.19))
	draw_rect(Rect2(520, 80, 240, 260), Color(0.004, 0.008, 0.02), false, 6.0)
	draw_circle(Vector2(640, 160), 54.0, Color(0.35, 0.25, 0.42))
	draw_line(Vector2(640, 205), Vector2(640, 410), Color(0.035, 0.025, 0.03), 15.0)
	draw_line(Vector2(520, 260), Vector2(760, 260), Color(0.035, 0.025, 0.03), 12.0)
	draw_line(Vector2(540, 70), Vector2(740, 70), Color(0.20, 0.16, 0.14), 9.0)
	draw_line(Vector2(550, 70), Vector2(570, 300), Color(0.34, 0.28, 0.2), 4.0)
	draw_line(Vector2(730, 70), Vector2(710, 300), Color(0.34, 0.28, 0.2), 4.0)
	draw_circle(Vector2(640, 360), 52.0, Color(0.42, 0.34, 0.25))
	draw_circle(Vector2(640, 360), 52.0, Color(0.006, 0.01, 0.02), false, 6.0)
	# Eddie is already inside: his concealed silhouette and camera show that he tracked Peter here.
	_draw_eddie(Vector2(1100, 558), 1.18)
	draw_rect(Rect2(1054, 385, 44, 178), Color(0.018, 0.025, 0.045))
	draw_line(Vector2(1045, 390), Vector2(1045, 554), Color(0.11, 0.13, 0.18), 4.0)
	draw_rect(Rect2(1022, 460, 21, 15), Color(0.018, 0.024, 0.038))
	draw_circle(Vector2(1022, 467), 4.5, Color(0.10, 0.14, 0.20))
	_draw_spider_person(Vector2(385, 548), 1.38, false, true, false, true)
	_draw_halftone(Rect2(0, 0, 1280, 720), Color(0.65, 0.55, 0.8, 0.035), 19.0, 0.8)


func _draw_act_two_bell_ring() -> void:
	_draw_act_two_church()
	var t := clampf(_stage_timer / 3.4, 0.0, 1.0)
	var swing := sin(t * TAU * 2.0) * (0.32 + t * 0.52)
	draw_set_transform(Vector2(640, 360), swing, Vector2.ONE)
	draw_line(Vector2(0, -235), Vector2(0, -58), Color(0.36, 0.31, 0.23), 12.0)
	draw_circle(Vector2(0, 0), 55.0, Color(0.68, 0.52, 0.23))
	draw_circle(Vector2(0, 0), 55.0, Color(0.008, 0.012, 0.024), false, 7.0)
	draw_arc(Vector2.ZERO, 37.0, PI, TAU, 22, Color(0.92, 0.76, 0.38), 8.0)
	draw_circle(Vector2(0, 58), 12.0, Color(0.55, 0.42, 0.24))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for i in range(7):
		var radius := 120.0 + float(i) * 54.0
		draw_arc(Vector2(640, 360), radius, -0.75, 0.75, 28, Color(0.88, 0.82, 0.72, 0.55 - float(i) * 0.055), 3.0)


func _draw_act_two_symbiote_escape() -> void:
	_draw_act_two_church()
	_draw_spider_person(Vector2(385, 548), 1.38, false, true, false, false)
	var progress := clampf(_stage_timer / 3.2, 0.0, 1.0)
	var pulse := 0.5 + 0.5 * sin(_clock * 9.0)
	var origin := Vector2(560.0, 526.0)
	var destination := Vector2(1050.0, 540.0)
	# Living tendrils peel away from Peter and crawl across the stone floor towards Eddie.
	for i in range(7):
		var offset := float(i) * 8.0 - 24.0
		var end := origin.lerp(destination, progress) + Vector2(0.0, offset * 0.35)
		var points := PackedVector2Array([
			origin + Vector2(0.0, offset * 0.4),
			origin.lerp(end, 0.36) + Vector2(22.0, -18.0 - pulse * 8.0),
			origin.lerp(end, 0.72) + Vector2(-18.0, 8.0 + offset * 0.12),
			end + Vector2(0.0, -1.0)
		])
		draw_polyline(points, Color(0.001, 0.003, 0.008), 7.0 + float(i % 3) * 1.7)
		draw_polyline(PackedVector2Array([points[1], points[2], points[3]]), Color(0.09, 0.12, 0.17, 0.82), 1.4)
	for i in range(4):
		var root := destination + Vector2(-8.0 + float(i) * 7.0, 7.0)
		draw_line(root, root + Vector2(-18.0 + float(i) * 11.0, -34.0 - pulse * 10.0), Color(0.002, 0.004, 0.009), 5.0)
	draw_string(ThemeDB.fallback_font, Vector2(758, 112), "ОН НЕ СЛУЧАЙНО ОКАЗАЛСЯ ЗДЕСЬ", HORIZONTAL_ALIGNMENT_LEFT, 480.0, 16, Color(0.78, 0.82, 0.90, 0.8))


func _draw_act_two_venom_birth() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color(0.006, 0.009, 0.022))
	for x in [110.0, 390.0, 890.0, 1170.0]:
		draw_polygon(PackedVector2Array([Vector2(x - 92.0, 0), Vector2(x, 158), Vector2(x + 92.0, 0)]), PackedColorArray([Color(0.035, 0.055, 0.09)]))
		draw_rect(Rect2(x - 75.0, 158, 150, 360), Color(0.025, 0.038, 0.068))
		draw_line(Vector2(x - 48.0, 165), Vector2(x - 48.0, 500), Color(0.24, 0.18, 0.28, 0.35), 3.0)
		draw_line(Vector2(x + 48.0, 165), Vector2(x + 48.0, 500), Color(0.24, 0.18, 0.28, 0.35), 3.0)
	draw_rect(Rect2(0, 570, 1280, 150), Color(0.035, 0.031, 0.045))
	draw_line(Vector2(0, 570), Vector2(1280, 570), Color(0.13, 0.12, 0.16), 5.0)
	for ray in range(6):
		var x := 330.0 + float(ray) * 124.0
		draw_polygon(PackedVector2Array([Vector2(x - 42.0, 0), Vector2(x + 38.0, 0), Vector2(690.0, 564)]), PackedColorArray([Color(0.38, 0.43, 0.58, 0.035)]))
	_draw_oval(Vector2(660, 614), 112.0, 14.0, Color(0.002, 0.004, 0.009, 0.78), Color(0.0, 0.0, 0.0, 0.0), 0.0)
	# Eddie's camera falls to the floor as the living suit takes hold of him.
	draw_rect(Rect2(493, 592, 40, 21), Color(0.018, 0.026, 0.04))
	draw_rect(Rect2(489, 588, 22, 7), Color(0.11, 0.14, 0.19))
	draw_circle(Vector2(531, 602), 7.0, Color(0.12, 0.18, 0.23))
	draw_circle(Vector2(531, 602), 3.0, Color(0.012, 0.018, 0.03))
	var progress := 1.0 if _venom_birth_revealed else clampf(_stage_timer / 7.8, 0.0, 1.0)
	_draw_eddie_transformation(progress)
	var pulse := 0.5 + 0.5 * sin(_clock * 8.5)
	for i in range(6):
		var y := 606.0 - float(i) * 7.0
		var start := Vector2(510.0 + float(i) * 6.0, y)
		var finish := Vector2(646.0 + float(i % 2) * 12.0, 592.0 - float(i) * 5.0)
		draw_polyline(PackedVector2Array([start, start.lerp(finish, 0.42) + Vector2(26.0, -14.0 - pulse * 7.0), finish]), Color(0.001, 0.003, 0.008, 0.92), 4.0 + float(i % 3))
	if progress < 0.99:
		var caption := "СИМБИОТ ДОБРАЛСЯ ДО НЕГО" if progress < 0.35 else ("ОН ОПЛЕТАЕТ ТЕЛО ЭДДИ" if progress < 0.72 else "НОВЫЙ ХОЗЯИН ПРИНЯТ")
		draw_string(ThemeDB.fallback_font, Vector2(405, 102), caption, HORIZONTAL_ALIGNMENT_CENTER, 470.0, 22, Color(0.88, 0.91, 0.98, 0.92))
	else:
		draw_string(ThemeDB.fallback_font, Vector2(465, 92), "МЫ — ВЕНОМ", HORIZONTAL_ALIGNMENT_CENTER, 380.0, 42, Color(0.92, 0.94, 0.98))


func _venom_transform_phase_at(time_sec: float) -> int:
	if time_sec < 1.35:
		return 0
	if time_sec < 2.75:
		return 1
	if time_sec < 4.35:
		return 2
	if time_sec < 6.15:
		return 3
	return 4


func _draw_eddie_transformation(progress: float) -> void:
	var base := Vector2(660.0, 628.0)
	if progress >= 0.96:
		_draw_venom_eddie(base, 2.0, 1.0)
		return
	_draw_eddie(base, 2.0)
	if progress < 0.08:
		return
	var ink := Color(0.001, 0.003, 0.009)
	var symbiote := Color(0.009, 0.015, 0.027)
	var sheen := Color(0.13, 0.18, 0.24)
	var phase := _venom_transform_phase_at(progress * 7.8)
	draw_set_transform(base, 0.0, Vector2(2.0, 2.0))

	# First the black mass climbs from his shoes, winding over knees and thighs.
	if phase >= 1:
		var cover := clampf((progress - 0.10) / 0.30, 0.0, 1.0)
		_draw_limb(Vector2(-10, -42), Vector2(-13, -22), symbiote, ink, 11.0 + cover * 4.0)
		_draw_limb(Vector2(-13, -22), Vector2(-14, -2), symbiote, ink, 9.0 + cover * 3.0)
		_draw_limb(Vector2(10, -42), Vector2(13, -22), symbiote, ink, 11.0 + cover * 4.0)
		_draw_limb(Vector2(13, -22), Vector2(14, -2), symbiote, ink, 9.0 + cover * 3.0)
		draw_line(Vector2(-18, -36), Vector2(-9, -15), sheen, 1.8)
		draw_line(Vector2(12, -38), Vector2(20, -13), sheen, 1.8)

	# Then it expands the shoulders, wraps his arms and replaces the jacket.
	if phase >= 2:
		var cover := clampf((progress - 0.30) / 0.28, 0.0, 1.0)
		var torso := PackedVector2Array([
			Vector2(-28, -91), Vector2(-12, -96), Vector2(12, -96),
			Vector2(30, -88), Vector2(35, -68), Vector2(21, -48),
			Vector2(-21, -48), Vector2(-35, -68)
		])
		draw_polygon(torso, PackedColorArray([symbiote]))
		draw_polyline(PackedVector2Array([torso[0], torso[1], torso[2], torso[3], torso[4], torso[5], torso[6], torso[7], torso[0]]), ink, 3.4)
		_draw_limb(Vector2(-23, -83), Vector2(-35, -58), symbiote, ink, 10.0 + cover * 8.0)
		_draw_limb(Vector2(-35, -58), Vector2(-28, -34), symbiote, ink, 8.0 + cover * 5.0)
		_draw_limb(Vector2(23, -83), Vector2(35, -58), symbiote, ink, 10.0 + cover * 8.0)
		_draw_limb(Vector2(35, -58), Vector2(28, -34), symbiote, ink, 8.0 + cover * 5.0)
		draw_line(Vector2(-26, -86), Vector2(-37, -58), sheen, 2.0)
		draw_line(Vector2(26, -86), Vector2(37, -58), sheen, 2.0)
		for y in [-79.0, -68.0, -57.0]:
			draw_line(Vector2(-16.0, y), Vector2(-4.0, y + 3.0), Color(0.18, 0.23, 0.29, 0.86), 1.4)
			draw_line(Vector2(5.0, y + 3.0), Vector2(17.0, y), Color(0.18, 0.23, 0.29, 0.86), 1.4)

	# The mask crawls over his jaw and seals over his eyes last.
	if phase >= 3:
		var face_cover := clampf((progress - 0.55) / 0.24, 0.0, 1.0)
		_draw_oval(Vector2(0, -108), 13.5, 16.0, symbiote, ink, 2.8)
		draw_polyline(PackedVector2Array([
			Vector2(-12, -114), Vector2(-17, -126), Vector2(-8, -136),
			Vector2(0, -140), Vector2(9, -134), Vector2(15, -125), Vector2(11, -111)
		]), sheen, 1.6)
		if face_cover > 0.28:
			draw_polygon(PackedVector2Array([
				Vector2(-15, -125), Vector2(-8, -135), Vector2(0, -132),
				Vector2(-3, -120), Vector2(-11, -117)
			]), PackedColorArray([Color(0.92, 0.95, 0.98)]))
			draw_polygon(PackedVector2Array([
				Vector2(15, -125), Vector2(8, -135), Vector2(0, -132),
				Vector2(3, -120), Vector2(11, -117)
			]), PackedColorArray([Color(0.92, 0.95, 0.98)]))
		if face_cover > 0.70:
			draw_polygon(PackedVector2Array([
				Vector2(-12, -111), Vector2(-7, -118), Vector2(8, -118),
				Vector2(13, -110), Vector2(9, -101), Vector2(-8, -101)
			]), PackedColorArray([Color(0.001, 0.002, 0.006)]))
			for tooth in range(6):
				var tx := -10.0 + float(tooth) * 3.7
				draw_polygon(PackedVector2Array([
					Vector2(tx, -117), Vector2(tx + 2.6, -117), Vector2(tx + 1.2, -110)
				]), PackedColorArray([Color(0.94, 0.94, 0.88)]))

	# The large white spider spreads across the chest as the final seal locks in.
	if phase >= 3:
		var logo_alpha := clampf((progress - 0.69) / 0.22, 0.0, 1.0)
		var logo := Color(0.92, 0.95, 0.99, logo_alpha)
		draw_polyline(PackedVector2Array([Vector2(0, -91), Vector2(-10, -82), Vector2(-22, -85), Vector2(-39, -101)]), logo, 4.0)
		draw_polyline(PackedVector2Array([Vector2(0, -91), Vector2(10, -82), Vector2(22, -85), Vector2(39, -101)]), logo, 4.0)
		draw_line(Vector2(0, -91), Vector2(0, -52), logo, 4.0)
		draw_polyline(PackedVector2Array([Vector2(-3, -80), Vector2(-17, -67), Vector2(-30, -64)]), logo, 3.0)
		draw_polyline(PackedVector2Array([Vector2(3, -80), Vector2(17, -67), Vector2(30, -64)]), logo, 3.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# Small tendrils continue writhing while the suit closes over the host.
	if phase >= 2:
		for side in [-1.0, 1.0]:
			var root := base + Vector2(side * 40.0, -151.0)
			var tip := root + Vector2(side * (26.0 + progress * 46.0), -32.0 - sin(_clock * 7.0) * 9.0)
			draw_polyline(PackedVector2Array([root, root + Vector2(side * 18.0, -7.0), tip]), ink, 9.0)
			draw_line(root + Vector2(side * 4.0, -2.0), tip, sheen, 1.5)


func _draw_venom_eddie(position: Vector2, scale: float = 1.0, roar: float = 1.0) -> void:
	var ink := Color(0.001, 0.003, 0.009)
	var body := Color(0.008, 0.014, 0.026)
	var body_light := Color(0.045, 0.065, 0.092)
	var web := Color(0.28, 0.34, 0.42)
	var breath := sin(_clock * 3.8) * 1.5
	var jaw_open := lerpf(7.0, 17.0, clampf(roar, 0.0, 1.0))
	draw_set_transform(position + Vector2(0, breath), 0.0, Vector2(scale, scale))

	# Massive legs, broad back and planted boots define the silhouette.
	_draw_limb(Vector2(-17, -55), Vector2(-25, -29), body, ink, 21.0)
	_draw_limb(Vector2(-25, -29), Vector2(-27, -5), body, ink, 17.0)
	_draw_limb(Vector2(17, -55), Vector2(25, -29), body, ink, 21.0)
	_draw_limb(Vector2(25, -29), Vector2(27, -5), body, ink, 17.0)
	var left_foot := PackedVector2Array([Vector2(-38, -7), Vector2(-18, -10), Vector2(-12, -2), Vector2(-15, 2), Vector2(-43, 2)])
	var right_foot := PackedVector2Array([Vector2(18, -10), Vector2(38, -7), Vector2(43, 2), Vector2(15, 2), Vector2(12, -2)])
	draw_polygon(left_foot, PackedColorArray([body]))
	draw_polyline(PackedVector2Array([left_foot[0], left_foot[1], left_foot[2], left_foot[3], left_foot[4], left_foot[0]]), ink, 3.0)
	draw_polygon(right_foot, PackedColorArray([body]))
	draw_polyline(PackedVector2Array([right_foot[0], right_foot[1], right_foot[2], right_foot[3], right_foot[4], right_foot[0]]), ink, 3.0)

	# Huge upper arms taper into forearms and long clawed fingers.
	_draw_limb(Vector2(-31, -99), Vector2(-48, -72), body, ink, 25.0)
	_draw_limb(Vector2(-48, -72), Vector2(-46, -35), body, ink, 21.0)
	_draw_limb(Vector2(31, -99), Vector2(48, -72), body, ink, 25.0)
	_draw_limb(Vector2(48, -72), Vector2(46, -35), body, ink, 21.0)
	draw_line(Vector2(-39, -91), Vector2(-52, -64), body_light, 3.2)
	draw_line(Vector2(39, -91), Vector2(52, -64), body_light, 3.2)
	for side in [-1.0, 1.0]:
		var hand := Vector2(side * 46.0, -31.0)
		for finger in range(4):
			var spread := (float(finger) - 1.5) * 6.0
			var tip := hand + Vector2(spread + side * 4.0, 13.0 + float(finger % 2) * 3.0)
			_draw_limb(hand + Vector2(spread * 0.35, 0.0), tip, body, ink, 5.0)
			draw_line(hand + Vector2(spread * 0.35 - 1.0, 1.0), tip + Vector2(-1.0, 0.0), body_light, 1.0)

	# A broad V-shaped chest over a tight waist, with sculpted pectorals and ribs.
	var torso := PackedVector2Array([
		Vector2(-36, -106), Vector2(-28, -116), Vector2(-13, -121),
		Vector2(13, -121), Vector2(28, -116), Vector2(36, -106),
		Vector2(42, -91), Vector2(34, -71), Vector2(25, -54),
		Vector2(15, -49), Vector2(-15, -49), Vector2(-25, -54),
		Vector2(-34, -71), Vector2(-42, -91)
	])
	draw_polygon(torso, PackedColorArray([body]))
	draw_polyline(PackedVector2Array([torso[0], torso[1], torso[2], torso[3], torso[4], torso[5], torso[6], torso[7], torso[8], torso[9], torso[10], torso[11], torso[12], torso[13], torso[0]]), ink, 4.0)
	draw_polygon(PackedVector2Array([Vector2(-31, -103), Vector2(-7, -112), Vector2(-2, -94), Vector2(-20, -85), Vector2(-36, -90)]), PackedColorArray([body_light]))
	draw_polygon(PackedVector2Array([Vector2(31, -103), Vector2(7, -112), Vector2(2, -94), Vector2(20, -85), Vector2(36, -90)]), PackedColorArray([body_light]))
	draw_line(Vector2(-2, -93), Vector2(-4, -56), ink, 2.6)
	draw_line(Vector2(2, -93), Vector2(4, -56), body_light, 1.8)
	for rib in range(3):
		var y := -82.0 + float(rib) * 8.0
		draw_arc(Vector2(-8, y), 8.0, -0.5, 1.1, 10, body_light, 1.7)
		draw_arc(Vector2(8, y), 8.0, 2.0, 3.7, 10, body_light, 1.7)
	draw_line(Vector2(-23, -76), Vector2(-6, -69), body_light, 1.6)
	draw_line(Vector2(23, -76), Vector2(6, -69), body_light, 1.6)

	# 2007-inspired white spider emblem spans the pectorals and shoulders.
	var spider_paths := [
		PackedVector2Array([Vector2(0, -104), Vector2(-8, -99), Vector2(-23, -103), Vector2(-36, -111)]),
		PackedVector2Array([Vector2(0, -104), Vector2(8, -99), Vector2(23, -103), Vector2(36, -111)]),
		PackedVector2Array([Vector2(-3, -94), Vector2(-15, -89), Vector2(-28, -92), Vector2(-37, -101)]),
		PackedVector2Array([Vector2(3, -94), Vector2(15, -89), Vector2(28, -92), Vector2(37, -101)]),
		PackedVector2Array([Vector2(-2, -93), Vector2(-12, -80), Vector2(-24, -75), Vector2(-29, -64)]),
		PackedVector2Array([Vector2(2, -93), Vector2(12, -80), Vector2(24, -75), Vector2(29, -64)])
	]
	for path in spider_paths:
		draw_polyline(path, ink, 7.0)
		draw_polyline(path, Color(0.93, 0.95, 0.98), 3.8)
	draw_polygon(PackedVector2Array([Vector2(-4, -105), Vector2(4, -105), Vector2(6, -82), Vector2(0, -74), Vector2(-6, -82)]), PackedColorArray([Color(0.94, 0.96, 0.99)]))
	draw_polyline(PackedVector2Array([Vector2(-1, -74), Vector2(-7, -66), Vector2(-4, -55)]), Color(0.93, 0.95, 0.98), 2.6)
	draw_polyline(PackedVector2Array([Vector2(1, -74), Vector2(7, -66), Vector2(4, -55)]), Color(0.93, 0.95, 0.98), 2.6)

	# Subtle organic striation, like stretched wet fabric rather than a smooth blob.
	for row in range(5):
		var y := -111.0 + float(row) * 10.0
		draw_line(Vector2(-25.0 + float(row) * 1.5, y), Vector2(22.0 - float(row) * 1.3, y + 4.0), Color(0.12, 0.17, 0.23, 0.68), 1.0)
	for side in [-1.0, 1.0]:
		for stripe in range(4):
			var x: float = float(side) * (35.0 + float(stripe) * 2.0)
			draw_arc(Vector2(x, -76.0), 7.0 + float(stripe), -1.0, 1.0, 10, web, 1.0)
		draw_line(Vector2(side * 23.0, -36.0), Vector2(side * 27.0, -15.0), body_light, 1.5)

	# Oversized head, angular white eyes, jaw full of teeth and a dark red tongue.
	draw_polygon(PackedVector2Array([Vector2(-15, -120), Vector2(15, -120), Vector2(19, -137), Vector2(-18, -137)]), PackedColorArray([body]))
	_draw_oval(Vector2(0, -139), 19.5, 23.0, body, ink, 3.6)
	draw_polygon(PackedVector2Array([
		Vector2(-18, -145), Vector2(-9, -155), Vector2(0, -151),
		Vector2(5, -144), Vector2(-4, -139), Vector2(-15, -138)
	]), PackedColorArray([Color(0.94, 0.96, 0.99)]))
	draw_polygon(PackedVector2Array([
		Vector2(18, -145), Vector2(9, -155), Vector2(0, -151),
		Vector2(-5, -144), Vector2(4, -139), Vector2(15, -138)
	]), PackedColorArray([Color(0.94, 0.96, 0.99)]))
	draw_polyline(PackedVector2Array([Vector2(-18, -145), Vector2(-9, -155), Vector2(0, -151)]), Color(0.20, 0.25, 0.31), 1.4)
	draw_polyline(PackedVector2Array([Vector2(18, -145), Vector2(9, -155), Vector2(0, -151)]), Color(0.20, 0.25, 0.31), 1.4)
	var mouth := PackedVector2Array([
		Vector2(-14, -137), Vector2(-9, -132), Vector2(-5, -131),
		Vector2(0, -132), Vector2(7, -130), Vector2(14, -136),
		Vector2(11, -120 - jaw_open * 0.18), Vector2(4, -116 - jaw_open * 0.18),
		Vector2(-5, -117 - jaw_open * 0.18), Vector2(-12, -122 - jaw_open * 0.18)
	])
	draw_polygon(mouth, PackedColorArray([Color(0.001, 0.001, 0.004)]))
	draw_polyline(PackedVector2Array([mouth[0], mouth[1], mouth[2], mouth[3], mouth[4], mouth[5], mouth[6], mouth[7], mouth[8], mouth[9], mouth[0]]), ink, 2.6)
	for tooth in range(7):
		var tx := -11.0 + float(tooth) * 3.4
		draw_polygon(PackedVector2Array([Vector2(tx, -135), Vector2(tx + 2.6, -134), Vector2(tx + 1.25, -127)]), PackedColorArray([Color(0.94, 0.93, 0.85)]))
	for tooth in range(6):
		var tx := -9.0 + float(tooth) * 3.5
		draw_polygon(PackedVector2Array([Vector2(tx, -119 - jaw_open * 0.18), Vector2(tx + 2.7, -120 - jaw_open * 0.18), Vector2(tx + 1.3, -126)]), PackedColorArray([Color(0.89, 0.91, 0.86)]))
	draw_polygon(PackedVector2Array([Vector2(-7, -122), Vector2(6, -122), Vector2(9, -116), Vector2(2, -112), Vector2(-5, -114)]), PackedColorArray([Color(0.62, 0.075, 0.12)]))
	draw_line(Vector2(-3, -113), Vector2(5, -115), Color(0.95, 0.24, 0.28), 1.2)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_act_three_hunt_backdrop() -> void:
	_draw_city_backdrop(Color(0.003, 0.007, 0.022), Color(0.018, 0.022, 0.048))
	for i in range(9):
		var x := float(i) * 154.0
		var top := 155.0 + float((i * 43) % 170)
		draw_rect(Rect2(x, top, 118, 570.0 - top), Color(0.008, 0.016, 0.035))
		for row in range(4):
			for col in range(3):
				var window := Color(0.45, 0.57, 0.74, 0.11 + float((row + col + i) % 3) * 0.05)
				draw_rect(Rect2(x + 15.0 + float(col) * 31.0, top + 24.0 + float(row) * 39.0, 9.0, 17.0), window)
	draw_rect(Rect2(0, 578, 1280, 142), Color(0.012, 0.018, 0.034))
	draw_line(Vector2(0, 578), Vector2(1280, 578), Color(0.17, 0.19, 0.27), 5.0)
	for rain in range(24):
		var rx := fposmod(float(rain) * 79.0 + _clock * 220.0, 1320.0) - 20.0
		var ry := fposmod(float(rain) * 43.0 + _clock * 340.0, 600.0)
		draw_line(Vector2(rx, ry), Vector2(rx - 8.0, ry + 23.0), Color(0.44, 0.55, 0.72, 0.16), 1.0)


func _draw_act_three_hunt() -> void:
	_draw_act_three_hunt_backdrop()
	_draw_spider_person(Vector2(345, 578), 1.38, false, false, false, false)
	_draw_venom_eddie(Vector2(1010, 578), 1.55, 0.65)
	for i in range(5):
		draw_line(Vector2(945.0 + float(i) * 12.0, 395.0), Vector2(1000.0 + float(i) * 9.0, 452.0), Color(0.003, 0.006, 0.015, 0.75), 3.0)
	draw_string(ThemeDB.fallback_font, Vector2(742, 160), "ОН УЖЕ ЗДЕСЬ", HORIZONTAL_ALIGNMENT_LEFT, 360.0, 20, Color(0.76, 0.81, 0.92))


func _draw_act_three_ambush() -> void:
	_draw_act_three_hunt_backdrop()
	_draw_venom_eddie(Vector2(1010, 578), 1.55, 0.85)
	var impact := clampf(_stage_timer / 2.35, 0.0, 1.0)
	var strike := Vector2(952.0 - impact * 370.0, 455.0 + impact * 105.0)
	var root := Vector2(958.0, 450.0)
	var tendril := PackedVector2Array([root, root + Vector2(-82.0, 24.0), strike + Vector2(58.0, -38.0), strike])
	draw_polyline(tendril, Color(0.001, 0.002, 0.008), 25.0)
	draw_polyline(tendril, Color(0.08, 0.12, 0.18), 3.0)
	if _ambush_dodged:
		_draw_spider_person(Vector2(520, 510), 1.35, false, true, true, false)
		draw_line(Vector2(448, 460), Vector2(530, 380), Color(0.84, 0.91, 0.98), 3.0)
	else:
		_draw_spider_person(Vector2(420, 584), 1.42, false, true, false, false)


func _draw_act_three_standoff() -> void:
	_draw_act_three_hunt_backdrop()
	if _ambush_dodged:
		_draw_spider_person(Vector2(430, 578), 1.4, false, true, false, false)
	else:
		draw_polyline(PackedVector2Array([Vector2(355, 560), Vector2(398, 520), Vector2(470, 560)]), Color(0.001, 0.003, 0.009), 13.0)
		draw_circle(Vector2(410, 535), 8.0, Color(0.75, 0.79, 0.85))
	_draw_venom_eddie(Vector2(915, 578), 1.72, 0.85)
	for side in [-1.0, 1.0]:
		var root := Vector2(915.0 + side * 48.0, 420.0)
		var tip := root + Vector2(side * 105.0, -72.0 - sin(_clock * 5.0) * 14.0)
		draw_polyline(PackedVector2Array([root, root + Vector2(side * 54.0, -22.0), tip]), Color(0.001, 0.002, 0.008), 11.0)




func _draw_act_three_harbor_backdrop() -> void:
	_draw_city_backdrop(Color(0.004, 0.008, 0.024), Color(0.032, 0.028, 0.046))
	# Port cranes and stacked containers create a new, readable silhouette rather than a generic city wall.
	draw_polygon(PackedVector2Array([Vector2(45, 205), Vector2(70, 205), Vector2(180, 62), Vector2(204, 62), Vector2(160, 225), Vector2(150, 500), Vector2(127, 500), Vector2(132, 225)]), PackedColorArray([Color(0.07, 0.10, 0.15)]))
	draw_polyline(PackedVector2Array([Vector2(45, 205), Vector2(180, 62), Vector2(204, 62), Vector2(160, 225), Vector2(150, 500)]), INK, 7.0)
	draw_line(Vector2(170, 72), Vector2(470, 72), Color(0.09, 0.13, 0.19), 9.0)
	draw_line(Vector2(170, 72), Vector2(470, 72), INK, 3.0)
	draw_line(Vector2(430, 72), Vector2(430, 285), Color(0.10, 0.13, 0.19), 5.0)
	draw_line(Vector2(421, 285), Vector2(439, 285), Color(0.72, 0.56, 0.28), 5.0)
	for i in range(4):
		var x := 370.0 + float(i) * 18.0
		draw_line(Vector2(x, 72), Vector2(x, 285), Color(0.08, 0.11, 0.16), 2.0)
	# Shipping containers in layered perspective.
	for box in [Rect2(34, 385, 330, 188), Rect2(915, 355, 310, 218), Rect2(520, 440, 290, 133)]:
		var fill := Color(0.07, 0.10, 0.15) if box.position.x < 500.0 else Color(0.095, 0.045, 0.065)
		draw_rect(box, fill)
		draw_rect(box, INK, false, 6.0)
		for seam in range(1, 7):
			var x: float = box.position.x + float(seam) * box.size.x / 7.0
			draw_line(Vector2(x, box.position.y + 8.0), Vector2(x, box.position.y + box.size.y - 8.0), Color(0.23, 0.28, 0.35, 0.45), 2.0)
		draw_line(Vector2(box.position.x + 8.0, box.position.y + 15.0), Vector2(box.position.x + box.size.x - 8.0, box.position.y + 15.0), Color(0.34, 0.40, 0.48, 0.34), 2.0)
	# Dock floor, painted safety stripes and water reflections.
	draw_rect(Rect2(0, 570, 1280, 150), Color(0.035, 0.043, 0.058))
	draw_line(Vector2(0, 570), Vector2(1280, 570), INK, 7.0)
	for x in range(-50, 1380, 150):
		draw_polygon(PackedVector2Array([Vector2(float(x), 572), Vector2(float(x + 54), 572), Vector2(float(x + 20), 586), Vector2(float(x - 34), 586)]), PackedColorArray([Color(0.77, 0.48, 0.19, 0.48)]))
	for i in range(24):
		var x := fposmod(float(i) * 83.0 + _clock * 53.0, 1300.0)
		draw_line(Vector2(x, 612.0 + float(i % 4) * 18.0), Vector2(x + 34.0 + float(i % 3) * 17.0, 612.0 + float(i % 4) * 18.0), Color(0.38, 0.54, 0.67, 0.16), 2.0)
	# Search lamps cut through the rain.
	for lamp_x in [260.0, 1060.0]:
		draw_circle(Vector2(lamp_x, 160), 12.0, Color(1.0, 0.72, 0.37, 0.85))
		draw_polygon(PackedVector2Array([Vector2(lamp_x - 8.0, 168), Vector2(lamp_x + 8.0, 168), Vector2(lamp_x + 180.0, 570), Vector2(lamp_x - 170.0, 570)]), PackedColorArray([Color(0.74, 0.73, 0.58, 0.035)]))
	for rain in range(34):
		var rx := fposmod(float(rain) * 61.0 + _clock * 270.0, 1320.0) - 20.0
		var ry := fposmod(float(rain) * 47.0 + _clock * 360.0, 610.0)
		draw_line(Vector2(rx, ry), Vector2(rx - 10.0, ry + 27.0), Color(0.57, 0.69, 0.83, 0.18), 1.1)
	_draw_halftone(Rect2(0, 0, 480, 560), Color(0.72, 0.78, 0.91, 0.045), 18.0, 0.9)
	draw_rect(Rect2(8, 8, 1264, 704), Color(0.004, 0.006, 0.018, 0.0), false, 8.0)


func _draw_act_three_trail() -> void:
	_draw_act_three_hunt_backdrop()
	_draw_halftone(Rect2(34, 84, 450, 390), Color(0.76, 0.84, 0.98, 0.10), 15.0, 1.0)
	draw_polygon(PackedVector2Array([Vector2(66, 0), Vector2(330, 0), Vector2(640, 578), Vector2(0, 578)]), PackedColorArray([Color(0.015, 0.025, 0.05, 0.45)]))
	_draw_spider_person(Vector2(362, 578), 1.38, false, false, false, false)
	_draw_venom_eddie(Vector2(1088, 578), 1.30, 0.20)
	draw_rect(Rect2(805, 115, 378, 72), Color(0.008, 0.016, 0.03, 0.90))
	draw_rect(Rect2(805, 115, 378, 72), Color(0.32, 0.72, 0.88, 0.65), false, 2.0)
	draw_string(ThemeDB.fallback_font, Vector2(831, 160), "OSCORP SECURITY  //  SIGNAL LOST", HORIZONTAL_ALIGNMENT_LEFT, 340.0, 17, Color(0.67, 0.88, 0.98))
	for i in range(5):
		var y := 225.0 + float(i) * 24.0
		draw_line(Vector2(870, y), Vector2(1160, y + sin(_clock * 3.0 + float(i)) * 6.0), Color(0.32, 0.72, 0.88, 0.26), 2.0)
	draw_string(ThemeDB.fallback_font, Vector2(810, 360), "RED HOOK  /  02:17 AM", HORIZONTAL_ALIGNMENT_LEFT, 360.0, 21, Color(0.90, 0.58, 0.35))


func _draw_act_three_chase() -> void:
	_draw_act_three_hunt_backdrop()
	var step_x := 230.0 + float(_chase_step) * 265.0
	for i in range(12):
		var y := 130.0 + float((i * 43) % 310)
		var drift := fposmod(_chase_motion * (340.0 + float(i % 3) * 60.0) + float(i) * 115.0, 1320.0)
		draw_line(Vector2(drift, y), Vector2(drift - 80.0, y + 8.0), Color(0.78, 0.85, 0.98, 0.24), 2.0)
	# A gap, then a crane cable, then a descending beam: each obstacle matches its input hint.
	match _chase_step:
		0:
			draw_polygon(PackedVector2Array([Vector2(0, 560), Vector2(365, 560), Vector2(470, 720), Vector2(0, 720)]), PackedColorArray([Color(0.10, 0.12, 0.16)]))
			draw_polygon(PackedVector2Array([Vector2(550, 560), Vector2(1280, 560), Vector2(1280, 720), Vector2(465, 720)]), PackedColorArray([Color(0.10, 0.12, 0.16)]))
			draw_rect(Rect2(365, 560, 185, 160), Color(0.001, 0.004, 0.012))
			draw_line(Vector2(365, 560), Vector2(550, 560), Color(1.0, 0.28, 0.18, 0.86), 4.0)
		1:
			draw_line(Vector2(720, 40), Vector2(720, 510), Color(0.08, 0.12, 0.18), 11.0)
			draw_line(Vector2(710, 42), Vector2(710, 510), Color(0.43, 0.53, 0.65), 2.0)
			draw_polygon(PackedVector2Array([Vector2(710, 250), Vector2(890, 250), Vector2(940, 275), Vector2(705, 275)]), PackedColorArray([Color(0.13, 0.16, 0.20)]))
			draw_polyline(PackedVector2Array([Vector2(710, 250), Vector2(890, 250), Vector2(940, 275)]), INK, 5.0)
			draw_circle(Vector2(714, 282), 13.0, Color(0.88, 0.62, 0.27))
		_:
			draw_polygon(PackedVector2Array([Vector2(1020, 180), Vector2(1100, 180), Vector2(850, 560), Vector2(770, 560)]), PackedColorArray([Color(0.13, 0.15, 0.19)]))
			draw_polyline(PackedVector2Array([Vector2(1020, 180), Vector2(1100, 180), Vector2(850, 560)]), INK, 9.0)
	_draw_spider_swing_pose(Vector2(230.0 + float(_chase_step) * 280.0 + _chase_step_timer * 62.0, 490.0 - sin(_chase_motion * 7.0) * 42.0), -0.22, 1.22, _chase_motion)
	draw_rect(Rect2(34, 34, 300, 14), Color(0.015, 0.02, 0.04, 0.82))
	draw_rect(Rect2(38, 38, 292.0 * float(_chase_successes) / 3.0, 6), Color(0.32, 0.84, 1.0))
	draw_string(ThemeDB.fallback_font, Vector2(40, 28), "ROOFTOP PURSUIT  •  %d / 3" % _chase_successes, HORIZONTAL_ALIGNMENT_LEFT, 320.0, 15, Color(0.84, 0.91, 1.0))
	if _chase_feedback_timer > 0.0:
		draw_string(ThemeDB.fallback_font, Vector2(690, 162), _chase_feedback, HORIZONTAL_ALIGNMENT_CENTER, 430.0, 38, Color(1.0, 0.84, 0.23))


func _draw_act_three_trail_end() -> void:
	_draw_act_three_harbor_backdrop()
	_draw_spider_person(Vector2(360, 570), 1.30, false, true, false, false)
	_draw_venom_eddie(Vector2(1010, 570), 1.25, 0.32)
	draw_rect(Rect2(786, 110, 340, 70), Color(0.006, 0.012, 0.026, 0.82))
	draw_string(ThemeDB.fallback_font, Vector2(810, 154), "PIER 41  •  RED HOOK", HORIZONTAL_ALIGNMENT_LEFT, 300.0, 24, Color(0.95, 0.63, 0.35))


func _draw_act_three_harbor_intro() -> void:
	_draw_act_three_harbor_backdrop()
	_draw_venom_eddie(Vector2(1010, 570), 1.48, 0.78)
	_draw_spider_person(Vector2(330, 570), 1.32, false, true, false, false)
	# A foreground container hides Venom's lower body until the ambush begins.
	draw_rect(Rect2(852, 470, 365, 110), Color(0.055, 0.025, 0.043))
	draw_rect(Rect2(852, 470, 365, 110), INK, false, 6.0)
	draw_line(Vector2(875, 488), Vector2(1195, 488), Color(0.42, 0.18, 0.20), 3.0)
	draw_string(ThemeDB.fallback_font, Vector2(872, 451), "VENOM  //  LIVE CARGO", HORIZONTAL_ALIGNMENT_LEFT, 330.0, 19, Color(0.88, 0.30, 0.25))
	for i in range(4):
		var pulse := 0.5 + 0.5 * sin(_clock * 5.0 + float(i))
		draw_circle(Vector2(640 + i * 18, 330), 3.0 + pulse * 2.0, Color(0.86, 0.28, 0.22, 0.78))


func _draw_act_three_after_harbor() -> void:
	_draw_act_three_harbor_backdrop()
	_draw_spider_person(Vector2(380, 570), 1.34, false, true, false, false)
	_draw_venom_eddie(Vector2(1080.0 - clampf(_stage_timer * 84.0, 0.0, 330.0), 570), 1.28, 0.28)
	for i in range(9):
		var x := fposmod(float(i) * 120.0 + _clock * 280.0, 1320.0)
		draw_line(Vector2(x, 80.0 + float(i % 4) * 70.0), Vector2(x - 40.0, 110.0 + float(i % 4) * 70.0), Color(0.76, 0.84, 0.95, 0.25), 2.0)
	draw_string(ThemeDB.fallback_font, Vector2(435, 115), "HE'S NOT FINISHED", HORIZONTAL_ALIGNMENT_CENTER, 450.0, 26, Color(0.90, 0.93, 0.98))


func _draw_act_three_card() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color(0.003, 0.005, 0.014))
	_draw_city_backdrop(Color(0.003, 0.005, 0.014), Color(0.026, 0.009, 0.025))
	_draw_halftone(Rect2(170, 80, 940, 570), Color(0.78, 0.78, 0.9, 0.07), 16.0, 1.0)
	_draw_venom_eddie(Vector2(870, 642), 1.65, 0.9)
	draw_rect(Rect2(0, 0, 720, 720), Color(0.004, 0.006, 0.018, 0.65))
	draw_string(ThemeDB.fallback_font, Vector2(110, 340), "АКТ III", HORIZONTAL_ALIGNMENT_LEFT, 480.0, 88, Color(0.90, 0.92, 0.98))
	draw_string(ThemeDB.fallback_font, Vector2(118, 405), "ОХОТА", HORIZONTAL_ALIGNMENT_LEFT, 420.0, 50, Color(0.80, 0.13, 0.18))
	draw_string(ThemeDB.fallback_font, Vector2(122, 462), "ЭДДИ БРОК НАШЁЛ СВОЮ ДОБЫЧУ", HORIZONTAL_ALIGNMENT_LEFT, 500.0, 18, Color(0.70, 0.75, 0.86))


func _draw_act_two_card() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color(0.004, 0.007, 0.018))
	_draw_city_backdrop(Color(0.004, 0.006, 0.016), Color(0.022, 0.032, 0.068))
	_draw_halftone(Rect2(220, 100, 840, 500), Color(0.72, 0.78, 0.9, 0.07), 17.0, 1.0)
	var pulse := 0.5 + 0.5 * sin(_clock * 2.0)
	draw_circle(Vector2(640, 360), 190.0 + pulse * 12.0, Color(0.005, 0.008, 0.018, 0.64))
	draw_circle(Vector2(640, 360), 154.0, Color(0.04, 0.055, 0.09, 0.5), false, 4.0)
	draw_string(ThemeDB.fallback_font, Vector2(315, 385), "АКТ II", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 82, Color(0.90, 0.91, 0.95))
	draw_string(ThemeDB.fallback_font, Vector2(338, 442), "ЧЁРНАЯ ПОЛОСА", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 34, Color(0.82, 0.14, 0.18))


func _draw_jameson(position: Vector2, scale: float = 1.0) -> void:
	var talking := _is_speaking("ДЖЕЙ ДЖОНА ДЖЕЙМСОН")
	var bob := sin(_clock*2.8)*1.4
	var gesture := sin(_clock*7.0) if talking else 0.0
	draw_set_transform(position+Vector2(0,bob),0.0,Vector2(scale,scale))
	var ink := Color(0.008,0.012,0.022)
	var shirt := Color(0.55,0.69,0.76)
	var vest := Color(0.20,0.19,0.18)
	var skin := Color(0.79,0.59,0.48)
	_draw_limb(Vector2(-7,-43),Vector2(-12,-20),Color(0.11,0.12,0.14),ink,11.0)
	_draw_limb(Vector2(-12,-20),Vector2(-13,-1),Color(0.11,0.12,0.14),ink,8.5)
	_draw_limb(Vector2(7,-43),Vector2(12,-20),Color(0.11,0.12,0.14),ink,11.0)
	_draw_limb(Vector2(12,-20),Vector2(14,-1),Color(0.11,0.12,0.14),ink,8.5)
	var torso := PackedVector2Array([Vector2(-23,-91),Vector2(23,-91),Vector2(29,-51),Vector2(17,-42),Vector2(-17,-42),Vector2(-29,-51)])
	draw_polygon(torso,PackedColorArray([shirt]))
	draw_polyline(PackedVector2Array([torso[0],torso[1],torso[2],torso[3],torso[4],torso[5],torso[0]]),ink,4.0)
	var vest_shape := PackedVector2Array([Vector2(-17,-89),Vector2(-5,-84),Vector2(0,-69),Vector2(5,-84),Vector2(17,-89),Vector2(22,-49),Vector2(11,-43),Vector2(0,-53),Vector2(-11,-43),Vector2(-22,-49)])
	draw_polygon(vest_shape,PackedColorArray([vest]))
	draw_polyline(PackedVector2Array([vest_shape[0],vest_shape[1],vest_shape[2],vest_shape[3],vest_shape[4],vest_shape[5],vest_shape[6],vest_shape[7],vest_shape[8],vest_shape[9],vest_shape[0]]),ink,2.8)
	draw_polygon(PackedVector2Array([Vector2(-4,-75),Vector2(4,-75),Vector2(7,-50),Vector2(0,-44),Vector2(-7,-50)]),PackedColorArray([Color(0.19,0.27,0.34)]))
	for y in [-68.0,-58.0]: draw_circle(Vector2(0,y),2.2,Color(0.82,0.63,0.31))
	var arm_l := Vector2(-21,-83)
	var elbow_l := arm_l+Vector2(-12,20)
	var hand_l := elbow_l+Vector2(-2,14)
	var arm_r := Vector2(21,-83)
	var elbow_r := arm_r+Vector2(11+gesture*4.0,-8.0)
	var hand_r := elbow_r+Vector2(12+gesture*7.0,-3.0-absf(gesture)*4.0)
	_draw_limb(arm_l,elbow_l,vest,ink,10.0)
	_draw_limb(elbow_l,hand_l,shirt,ink,7.0)
	_draw_limb(arm_r,elbow_r,vest,ink,10.0)
	_draw_limb(elbow_r,hand_r,shirt,ink,7.0)
	draw_circle(hand_l,4.0,skin)
	draw_circle(hand_r,4.0,skin)
	draw_set_transform(position+Vector2(0,bob)+Vector2(0,-108)*scale,gesture*0.025,Vector2(scale,scale))
	_draw_oval(Vector2.ZERO,13.0,15.5,skin,ink,2.8)
	var hair := PackedVector2Array([Vector2(-14,-3),Vector2(-15,-12),Vector2(-10,-19),Vector2(-5,-23),Vector2(3,-22),Vector2(11,-18),Vector2(15,-9),Vector2(13,-2),Vector2(8,-7),Vector2(2,-10),Vector2(-5,-8)])
	draw_polygon(hair,PackedColorArray([Color(0.38,0.39,0.38)]))
	draw_polyline(PackedVector2Array([hair[0],hair[1],hair[2],hair[3],hair[4],hair[5],hair[6],hair[7]]),ink,2.4)
	draw_line(Vector2(-7,-3),Vector2(-2,-4),ink,2.2)
	draw_line(Vector2(3,-4),Vector2(8,-3),ink,2.2)
	draw_polygon(PackedVector2Array([Vector2(-9,6),Vector2(-4,5),Vector2(0,7),Vector2(4,5),Vector2(9,6),Vector2(6,11),Vector2(1,10),Vector2(-1,10),Vector2(-6,11)]),PackedColorArray([Color(0.20,0.16,0.15)]))
	if talking and sin(_clock*15.0)>0.0: _draw_oval(Vector2(1,13),2.7,2.0,Color(0.22,0.07,0.06),ink,0.8)
	draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)


func _draw_eddie(position: Vector2, scale: float = 1.0) -> void:
	var talking := _is_speaking("ЭДДИ БРОК")
	var bob := sin(_clock*2.6+1.0)*1.2
	var gesture := sin(_clock*7.0+1.0) if talking else 0.0
	draw_set_transform(position+Vector2(0,bob),0.0,Vector2(scale,scale))
	var ink := Color(0.006,0.011,0.022)
	var jacket := Color(0.045,0.055,0.075)
	var sweater := Color(0.24,0.25,0.26)
	var skin := Color(0.84,0.65,0.53)
	_draw_limb(Vector2(-7,-43),Vector2(-12,-20),Color(0.07,0.08,0.11),ink,11.0)
	_draw_limb(Vector2(-12,-20),Vector2(-14,-1),Color(0.07,0.08,0.11),ink,8.5)
	_draw_limb(Vector2(7,-43),Vector2(12,-20),Color(0.07,0.08,0.11),ink,11.0)
	_draw_limb(Vector2(12,-20),Vector2(14,-1),Color(0.07,0.08,0.11),ink,8.5)
	var torso := PackedVector2Array([Vector2(-24,-91),Vector2(24,-91),Vector2(29,-52),Vector2(17,-42),Vector2(-17,-42),Vector2(-29,-52)])
	draw_polygon(torso,PackedColorArray([jacket]))
	draw_polyline(PackedVector2Array([torso[0],torso[1],torso[2],torso[3],torso[4],torso[5],torso[0]]),ink,4.0)
	draw_polygon(PackedVector2Array([Vector2(-14,-87),Vector2(0,-81),Vector2(14,-87),Vector2(11,-48),Vector2(-11,-48)]),PackedColorArray([sweater]))
	for y in [-78.0,-70.0,-62.0,-54.0]: draw_line(Vector2(-10,y),Vector2(10,y),Color(0.42,0.43,0.44,0.62),1.3)
	draw_polygon(PackedVector2Array([Vector2(-22,-88),Vector2(-8,-81),Vector2(-1,-68),Vector2(-15,-74)]),PackedColorArray([Color(0.16,0.18,0.21)]))
	draw_polygon(PackedVector2Array([Vector2(22,-88),Vector2(8,-81),Vector2(1,-68),Vector2(15,-74)]),PackedColorArray([Color(0.16,0.18,0.21)]))
	var arm_l := Vector2(-22,-82)
	var elbow_l := arm_l+Vector2(-10,18)
	var hand_l := elbow_l+Vector2(-4,14)
	var arm_r := Vector2(22,-82)
	var elbow_r := arm_r+Vector2(10+gesture*3.0,15-gesture*2.0)
	var hand_r := elbow_r+Vector2(5+gesture*4.0,12)
	_draw_limb(arm_l,elbow_l,jacket,ink,10.0)
	_draw_limb(elbow_l,hand_l,jacket,ink,7.0)
	_draw_limb(arm_r,elbow_r,jacket,ink,10.0)
	_draw_limb(elbow_r,hand_r,jacket,ink,7.0)
	draw_circle(hand_l,4.0,skin)
	draw_circle(hand_r,4.0,skin)
	draw_set_transform(position+Vector2(0,bob)+Vector2(0,-108)*scale,gesture*0.022,Vector2(scale,scale))
	_draw_oval(Vector2.ZERO,12.5,15.0,skin,ink,2.8)
	var hair := PackedVector2Array([Vector2(-13,-3),Vector2(-15,-11),Vector2(-11,-15),Vector2(-12,-22),Vector2(-6,-18),Vector2(-2,-25),Vector2(2,-18),Vector2(7,-24),Vector2(9,-17),Vector2(14,-18),Vector2(14,-9),Vector2(12,-2),Vector2(6,-7),Vector2(0,-9),Vector2(-7,-6)])
	draw_polygon(hair,PackedColorArray([Color(0.72,0.58,0.32)]))
	draw_polyline(PackedVector2Array([hair[0],hair[1],hair[2],hair[3],hair[4],hair[5],hair[6],hair[7],hair[8],hair[9],hair[10]]),ink,2.2)
	for i in range(4):
		var x := -8.0+float(i)*5.0
		draw_line(Vector2(x,-17),Vector2(x+2,-21-float(i%2)*2.0),Color(0.94,0.82,0.56),1.6)
	draw_line(Vector2(-7,-3),Vector2(-2,-4),ink,1.8)
	draw_line(Vector2(3,-4),Vector2(8,-3),ink,1.8)
	if talking and sin(_clock*15.0)>0.0:
		_draw_oval(Vector2(1,8),2.5,2.1,Color(0.23,0.07,0.06),ink,0.8)
	else:
		draw_line(Vector2(-3,8),Vector2(4,8),Color(0.3,0.12,0.1),1.4)
	draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)



func _draw_act_one() -> void:
	draw_rect(Rect2(0,0,1280,720),Color(0.008,0.012,0.028))
	_draw_city_backdrop(Color(0.005,0.01,0.025),Color(0.02,0.055,0.085))
	var pulse := 0.5+0.5*sin(_clock*2.5)
	_draw_halftone(Rect2(270,110,740,480),Color(0.2,0.67,0.82,0.09),17.0,1.1)
	draw_string(ThemeDB.fallback_font,Vector2(310,230),"SPIDER-MAN",HORIZONTAL_ALIGNMENT_LEFT,-1.0,48,Color(0.86,0.92,1.0))
	draw_string(ThemeDB.fallback_font,Vector2(310,300),"ACT I",HORIZONTAL_ALIGNMENT_LEFT,-1.0,34,Color(0.95,0.2,0.18))
	draw_string(ThemeDB.fallback_font,Vector2(310,390),"ЧЁРНЫЙ ПРИЛИВ",HORIZONTAL_ALIGNMENT_LEFT,-1.0,56,Color(0.92,0.96,1.0))
	draw_circle(Vector2(935,335),106.0,Color(0.0,0.0,0.0,0.66+pulse*0.16))
	draw_arc(Vector2(935,335),110.0+pulse*8.0,0.0,TAU,64,Color(0.25,0.75,0.9,0.55),4.0)
	draw_line(Vector2(838,420),Vector2(895,360),Color(0.02,0.025,0.04),21.0)
	draw_line(Vector2(895,360),Vector2(990,300),Color(0.02,0.025,0.04),14.0)


func _draw_city_backdrop(top: Color, bottom: Color) -> void:
	for i in range(8):
		var ratio := float(i)/7.0
		draw_rect(Rect2(0,float(i)*90.0,1280,91),top.lerp(bottom,ratio))
	draw_circle(Vector2(1040,170),96.0,Color(0.95,0.55,0.36,0.08))
	draw_circle(Vector2(1040,170),54.0,Color(1.0,0.7,0.47,0.12))
	for i in range(16):
		var x := float(i)*88.0-20.0
		var h := 105.0+float((i*53)%205)
		draw_rect(Rect2(x,520.0-h,72,h),Color(0.02,0.035,0.07))
		draw_rect(Rect2(x,520.0-h,72,h),Color(0.006,0.012,0.026),false,3.0)
		for row in range(4):
			for col in range(2):
				draw_rect(Rect2(x+12.0+float(col)*32.0,535.0-h+float(row)*34.0,12,16),Color(0.9,0.69,0.42,0.28))
		if i%4==0:
			draw_rect(Rect2(x+19.0,510.0-h,34,12),Color(0.035,0.055,0.09))
	_draw_halftone(Rect2(0,50,420,430),Color(0.8,0.88,1.0,0.07),18.0,1.0)


func _draw_comic_interior(top: Color, bottom: Color) -> void:
	for i in range(8):
		draw_rect(Rect2(0,float(i)*90.0,1280,91),top.lerp(bottom,float(i)/7.0))
	_draw_halftone(Rect2(0,70,300,390),Color(0.8,0.9,1.0,0.09),18.0,1.0)
	for x in [42.0,1238.0]:
		draw_rect(Rect2(x-5.0,60,10,470),Color(0.006,0.014,0.028))
	draw_rect(Rect2(0,520,1280,200),Color(0.12,0.15,0.18))
	draw_line(Vector2(0,520),Vector2(1280,520),Color(0.006,0.014,0.028),6.0)


func _draw_halftone(area: Rect2, dot_color: Color, spacing: float = 18.0, radius: float = 1.0) -> void:
	var x := area.position.x
	while x < area.end.x:
		var y := area.position.y
		while y < area.end.y:
			draw_circle(Vector2(x,y),radius,dot_color)
			y += spacing
		x += spacing


func _draw_human(position: Vector2, scale: float, kind: int, holding_mask: bool = false, moving: bool = false) -> void:
	var speaker: String = ["НОРМАН ОСБОРН","ГАРРИ ОСБОРН","ПИТЕР ПАРКЕР","СЕКРЕТАРЬ OSCORP"][kind]
	var talking := _is_speaking(speaker)
	var phase := _clock*2.7+float(kind)*1.15
	var bob := sin(phase)*1.2 + (sin(_clock*6.0)*1.1 if talking else 0.0)
	var gesture := sin(_clock*7.2+float(kind)) if talking else sin(phase*0.7)*0.12
	var stride := sin(_clock*9.0+float(kind))*3.5 if moving else 0.0
	var ink := Color(0.012,0.018,0.03)
	var skin := Color(0.78,0.56,0.43)
	var skin_shadow := Color(0.49,0.31,0.24)
	var hair := Color(0.19,0.105,0.055)
	var suit := Color(0.035,0.18,0.09)
	var suit_light := Color(0.08,0.30,0.15)
	var suit_shadow := Color(0.018,0.075,0.05)
	var shirt := Color(0.84,0.88,0.91)
	var tie := Color(0.02,0.08,0.045)
	if kind == 1:
		suit=Color(0.065,0.075,0.14)
		suit_light=Color(0.17,0.18,0.29)
		suit_shadow=Color(0.025,0.03,0.075)
		shirt=Color(0.76,0.79,0.88)
		tie=Color(0.48,0.34,0.67)
		hair=Color(0.13,0.065,0.045)
		skin=Color(0.83,0.62,0.49)
		skin_shadow=Color(0.57,0.36,0.28)
	elif kind == 2:
		suit=Color(0.12,0.17,0.23)
		suit_light=Color(0.23,0.30,0.38)
		suit_shadow=Color(0.045,0.075,0.12)
		shirt=Color(0.58,0.64,0.68)
		hair=Color(0.16,0.085,0.045)
		skin=Color(0.85,0.64,0.51)
		skin_shadow=Color(0.59,0.38,0.29)
	elif kind == 3:
		suit=Color(0.11,0.19,0.23)
		suit_light=Color(0.2,0.33,0.38)
		suit_shadow=Color(0.04,0.085,0.12)
		shirt=Color(0.88,0.89,0.85)
		hair=Color(0.28,0.17,0.12)
		skin=Color(0.85,0.66,0.54)

	draw_set_transform(position+Vector2(0,bob),0.0,Vector2(scale,scale))
	var hip := Vector2(0,-43)
	var peter := kind == 2
	var leg_upper_width := 8.4 if peter else 11.0
	var leg_lower_width := 6.7 if peter else 9.0
	var lk := Vector2(-10.0-stride*0.82,-22)
	var rk := Vector2(10.0+stride*0.82,-22)
	var lf := Vector2(-12.0-stride,-1)
	var rf := Vector2(12.0+stride,-1)
	_draw_limb(hip+Vector2(-5.5,0),lk,suit_shadow,ink,leg_upper_width)
	_draw_limb(lk,lf,suit,ink,leg_lower_width)
	_draw_limb(hip+Vector2(5.5,0),rk,suit,ink,leg_upper_width)
	_draw_limb(rk,rf,suit_light,ink,leg_lower_width)
	_draw_boot(lf,ink)
	_draw_boot(rf,ink)

	var sy := -88.0
	var shoulder_half := 12.5 if peter else 16.0
	var waist_half := 6.4 if peter else 9.0
	var side_half := 15.0 if peter else 22.0
	var sl := Vector2(-shoulder_half,sy)
	var sr := Vector2(shoulder_half,sy)
	var torso := PackedVector2Array([
		Vector2(-shoulder_half,-93),Vector2(shoulder_half,-93),
		Vector2(side_half,-77),Vector2(waist_half,-47),
		Vector2(waist_half,-42),Vector2(-waist_half,-42),
		Vector2(-waist_half,-47),Vector2(-side_half,-77)
	])
	draw_polygon(torso,PackedColorArray([suit]))
	draw_polyline(PackedVector2Array([torso[0],torso[1],torso[2],torso[3],torso[4],torso[5],torso[6],torso[7],torso[0]]),ink,3.3)
	draw_polygon(PackedVector2Array([Vector2(-7,-91),Vector2(7,-91),Vector2(9,-48),Vector2(-9,-48)]),PackedColorArray([shirt]))
	if kind==2:
		draw_polygon(PackedVector2Array([
			Vector2(-shoulder_half-1.0,-91),Vector2(-6.0,-88),Vector2(-3.0,-49),
			Vector2(-waist_half-4.0,-44),Vector2(-side_half-1.0,-61)
		]),PackedColorArray([suit_shadow]))
		draw_polygon(PackedVector2Array([
			Vector2(shoulder_half+1.0,-91),Vector2(6.0,-88),Vector2(3.0,-49),
			Vector2(waist_half+4.0,-44),Vector2(side_half+1.0,-61)
		]),PackedColorArray([suit_light]))
		draw_line(Vector2(-6,-89),Vector2(0,-46),Color(0.48,0.56,0.63),1.6)
	else:
		draw_polygon(PackedVector2Array([Vector2(-13,-92),Vector2(-5,-83),Vector2(0,-72),Vector2(-10,-78)]),PackedColorArray([suit_shadow]))
		draw_polygon(PackedVector2Array([Vector2(13,-92),Vector2(5,-83),Vector2(0,-72),Vector2(10,-78)]),PackedColorArray([suit_light]))
		draw_polygon(PackedVector2Array([Vector2(-8,-92),Vector2(-2,-86),Vector2(0,-78),Vector2(-12,-88)]),PackedColorArray([shirt]))
		draw_polygon(PackedVector2Array([Vector2(8,-92),Vector2(2,-86),Vector2(0,-78),Vector2(12,-88)]),PackedColorArray([shirt]))
		draw_polygon(PackedVector2Array([Vector2(-4,-87),Vector2(4,-87),Vector2(6,-48),Vector2(0,-43),Vector2(-6,-48)]),PackedColorArray([tie]))
		for y in [-70.0,-57.0]: draw_circle(Vector2(0,y),1.4,Color(0.75,0.65,0.38))
	if kind==1:
		for y in [-82.0,-71.0,-60.0]:
			draw_line(Vector2(-18,y),Vector2(-10,y+1),Color(0.34,0.35,0.47),1.0)
			draw_line(Vector2(10,y+1),Vector2(18,y),Color(0.34,0.35,0.47),1.0)

	var arm_upper_width := 6.6 if peter else 9.0
	var arm_lower_width := 5.1 if peter else 7.0
	var be := sl+Vector2(-7,15)
	var bh := be+Vector2(-3,13)
	var fe := sr+Vector2(8.0,16.0+(gesture*5.0 if talking else 0.0))
	var fh := fe+Vector2(4,12)
	if talking:
		fe += Vector2(gesture*4.0,-gesture*4.0)
		fh += Vector2(gesture*11.0,-9.0-absf(gesture)*5.0)
	if kind==2 and holding_mask:
		fe=sr+Vector2(9,13)
		fh=Vector2(34,-66)
	_draw_limb(sl,be,suit_shadow,ink,arm_upper_width)
	_draw_limb(be,bh,suit,ink,arm_lower_width)
	_draw_limb(sr,fe,suit_light,ink,arm_upper_width)
	_draw_limb(fe,fh,suit,ink,arm_lower_width)
	draw_circle(bh,4.0,skin_shadow)
	draw_circle(fh,4.3,skin)
	if kind==0:
		draw_rect(Rect2(-18,-46,36,5),suit_shadow,true)
		draw_rect(Rect2(-4,-47,8,7),Color(0.75,0.59,0.28),true)
	elif kind==2:
		draw_rect(Rect2(-17,-46,34,5),Color(0.035,0.045,0.065),true)

	var head_tilt := sin(_clock*2.1+float(kind))*0.035
	if talking: head_tilt += sin(_clock*6.0)*0.055
	var head_center := Vector2(0,-108)
	draw_rect(Rect2(-6,-101,12,14),skin,true)
	draw_set_transform(position+Vector2(0,bob)+head_center*scale,head_tilt,Vector2(scale,scale))
	_draw_oval(Vector2.ZERO,12.0,14.5,skin,ink,2.3)
	var hair_pts := PackedVector2Array()
	if kind==0:
		hair_pts=PackedVector2Array([Vector2(-13,-3),Vector2(-12,-15),Vector2(-5,-19),Vector2(5,-19),Vector2(13,-12),Vector2(12,-5),Vector2(7,-9),Vector2(1,-10),Vector2(-7,-7)])
	elif kind==1:
		hair_pts=PackedVector2Array([Vector2(-13,-2),Vector2(-14,-13),Vector2(-8,-18),Vector2(-3,-15),Vector2(2,-20),Vector2(8,-16),Vector2(13,-10),Vector2(13,-2),Vector2(7,-7),Vector2(0,-9),Vector2(-8,-6)])
	else:
		hair_pts=PackedVector2Array([Vector2(-13,-2),Vector2(-13,-14),Vector2(-7,-19),Vector2(-1,-16),Vector2(4,-20),Vector2(10,-16),Vector2(13,-7),Vector2(8,-11),Vector2(2,-9),Vector2(-4,-6)])
	draw_polygon(hair_pts,PackedColorArray([hair]))
	draw_polyline(hair_pts,ink,2.5)
	if kind==1:
		for curl in [Vector2(-9,-15),Vector2(-2,-17),Vector2(5,-16),Vector2(11,-10)]:
			draw_arc(curl,3.5,PI,TAU,10,hair.lightened(0.18),1.8)
	else:
		draw_line(Vector2(-11,-12),Vector2(-4,-16),hair.lightened(0.16),1.6)
		draw_line(Vector2(0,-16),Vector2(8,-14),hair.lightened(0.16),1.6)
	var blink := fposmod(_clock*0.46+float(kind)*0.7,4.8)<0.12
	if blink:
		draw_line(Vector2(-7,-2),Vector2(-2,-2),ink,1.7)
		draw_line(Vector2(3,-2),Vector2(8,-2),ink,1.7)
	else:
		draw_line(Vector2(-7,-3),Vector2(-2,-4),ink,1.8)
		draw_line(Vector2(3,-4),Vector2(8,-3),ink,1.8)
		draw_circle(Vector2(-5,0),1.5,Color(0.045,0.055,0.07))
		draw_circle(Vector2(6,0),1.5,Color(0.045,0.055,0.07))
	draw_line(Vector2(-1,0),Vector2(1,4),skin_shadow,1.3)
	if talking and sin(_clock*15.0)>0.0:
		_draw_oval(Vector2(1,7.5),2.7,2.2,Color(0.24,0.075,0.065),ink,0.9)
	else:
		draw_line(Vector2(-3.5,7.5),Vector2(4.5,7.5),Color(0.3,0.1,0.09),1.5)
	if kind==0:
		draw_line(Vector2(-8,-6),Vector2(-2,-5),skin_shadow,1.3)
		draw_line(Vector2(3,-5),Vector2(9,-6),skin_shadow,1.3)
	draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)
	if holding_mask: _draw_spider_mask(position+Vector2(42.0*scale,-65.0*scale),scale)


func _draw_norman(position: Vector2, scale: float = 1.0) -> void:
	_draw_human(position,scale,0)


func _draw_harry(position: Vector2, scale: float = 1.0) -> void:
	_draw_human(position,scale,1)


func _draw_peter_person(position: Vector2, scale: float = 1.0, holding_mask: bool = false, moving: bool = false) -> void:
	_draw_human(position,scale,2,holding_mask,moving)


func _draw_human_reception(position: Vector2, scale: float = 1.0) -> void:
	_draw_human(position,scale,3)


func _draw_spider_person(position: Vector2, scale: float = 1.0, infected: bool = false, crouched: bool = false, moving: bool = false, symbiote: bool = false, facing: int = 1) -> void:
	var y_scale := 0.72 if crouched else 1.0
	var stride := sin(_clock*12.0) if moving else sin(_clock*3.1)*0.06
	var bob := -absf(stride)*2.2 if moving else sin(_clock*3.6)*0.9
	var facing_scale := -scale if facing < 0 else scale
	draw_set_transform(position+Vector2(0,bob),sin(_clock*2.4)*0.012,Vector2(facing_scale,scale*y_scale))
	var ink := Color(0.012,0.016,0.028)
	var red := Color(0.84,0.11,0.16)
	var red_dark := Color(0.54,0.05,0.1)
	var blue := Color(0.08,0.29,0.48)
	var blue_dark := Color(0.04,0.15,0.28)
	var black := Color(0.006,0.01,0.018)
	if symbiote:
		red = Color(0.012,0.018,0.03)
		red_dark = Color(0.003,0.006,0.012)
		blue = Color(0.045,0.058,0.078)
		blue_dark = Color(0.008,0.014,0.024)
	var hip := Vector2(0,-37)
	var sy := -70.0
	var lk := Vector2(-6.0-stride*8.5,-19)
	var lf := Vector2(-10.0-stride*14.0,-1)
	var rk := Vector2(7.0+stride*9.0,-19)
	var rf := Vector2(10.0+stride*15.0,-1)
	if crouched:
		lk=Vector2(-14,-14)
		lf=Vector2(-22,-1)
		rk=Vector2(14,-16)
		rf=Vector2(24,-1)
	_draw_limb(hip+Vector2(-4,0),lk,blue_dark,ink,10)
	_draw_limb(lk,lf,red_dark,ink,8.2)
	_draw_spider_boot(lf,red_dark,ink)
	_draw_limb(hip+Vector2(4,0),rk,blue,ink,10.5)
	_draw_limb(rk,rf,red,ink,8.5)
	_draw_spider_boot(rf,red,ink)
	var torso := PackedVector2Array([Vector2(-13,sy-3),Vector2(13,sy-3),Vector2(8,hip.y+2),Vector2(-8,hip.y+2)])
	draw_polygon(torso,PackedColorArray([blue]))
	draw_polygon(PackedVector2Array([Vector2(-7.5,sy-3),Vector2(8.5,sy-3),Vector2(5.5,hip.y-4),Vector2(-5.5,hip.y-4)]),PackedColorArray([red]))
	draw_polygon(PackedVector2Array([Vector2(-12.5,sy-2),Vector2(-5.5,sy-2),Vector2(-4.5,hip.y+1),Vector2(-8,hip.y+1)]),PackedColorArray([blue_dark]))
	draw_polyline(PackedVector2Array([torso[0],torso[1],torso[2],torso[3],torso[0]]),ink,2.2)
	draw_rect(Rect2(-8,hip.y-5,16,6),red,true)
	var emblem := Vector2(1.5,sy+12)
	var emblem_color := Color(0.93,0.96,1.0) if symbiote else ink
	draw_circle(emblem,3.0 if symbiote else 2.2,emblem_color)
	for side in [-1.0,1.0]:
		draw_line(emblem,emblem+Vector2(side*7,-5.0),emblem_color,1.8 if symbiote else 1.3)
		draw_line(emblem,emblem+Vector2(side*7.4,0.5),emblem_color,1.8 if symbiote else 1.3)
		draw_line(emblem,emblem+Vector2(side*6.5,5.5),emblem_color,1.8 if symbiote else 1.3)
	var bs := Vector2(-8,sy)
	var be := bs+Vector2(-8+stride*4,12)
	var bh := be+Vector2(-4+stride*3,10)
	_draw_limb(bs,be,blue_dark,ink,7.5)
	_draw_limb(be,bh,red_dark,ink,6.8)
	draw_circle(bh,4,red_dark)
	var fs := Vector2(8,sy)
	var fe := fs+Vector2(9-stride*3,11)
	var fh := fe+Vector2(10-stride*3,4)
	if crouched: fe=fs+Vector2(14,2)
	fh=fe+Vector2(10,8)
	_draw_limb(fs,fe,blue,ink,8)
	_draw_limb(fe,fh,red,ink,7)
	draw_circle(fh,4.5,ink)
	draw_circle(fh,3.3,red)
	var head := Vector2(2,sy-16)
	_draw_oval(head,12.5,15,red,ink,2.2)
	var e1 := PackedVector2Array([head+Vector2(-1,-3),head+Vector2(-10,-8),head+Vector2(-9,2),head+Vector2(-2,3)])
	var e2 := PackedVector2Array([head+Vector2(2,-3),head+Vector2(11,-8),head+Vector2(10,2),head+Vector2(3,3)])
	draw_polygon(e1,PackedColorArray([Color(0.96,0.98,1.0)]))
	draw_polyline(PackedVector2Array([e1[0],e1[1],e1[2],e1[3],e1[0]]),ink,1.7)
	draw_polygon(e2,PackedColorArray([Color(0.96,0.98,1.0)]))
	draw_polyline(PackedVector2Array([e2[0],e2[1],e2[2],e2[3],e2[0]]),ink,1.7)
	if infected:
		draw_line(Vector2(-25,-72),Vector2(-6,-50),black,9)
		draw_line(Vector2(-6,-50),Vector2(18,-62),black,7)
		draw_line(Vector2(18,-62),Vector2(28,-40),black,5)
		draw_circle(Vector2(22,-87),7,black)
		draw_arc(head,15,0,PI,24,black,3.5)
		draw_line(Vector2(-18,-96),Vector2(-27,-110),black,4)
	if symbiote:
		var white := Color(0.9,0.94,1.0)
		draw_line(Vector2(-10,sy-7),Vector2(-5,hip.y-3),white,1.8)
		draw_line(Vector2(10,sy-7),Vector2(5,hip.y-3),white,1.8)
		draw_line(Vector2(-10,-52),Vector2(-18,-34),white,1.4)
		draw_line(Vector2(10,-52),Vector2(18,-34),white,1.4)
	draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)


func _draw_spider_swing_pose(position: Vector2, angle: float, scale: float, progress: float) -> void:
	draw_set_transform(position,angle,Vector2(scale,scale))
	var ink := Color(0.012,0.016,0.028)
	var red := Color(0.84,0.11,0.16)
	var blue := Color(0.08,0.29,0.48)
	var hip := Vector2(0,-37)
	var sy := -70.0
	var k1 := Vector2(-18.0-sin(progress*PI)*4,-25)
	var f1 := Vector2(-31,-18)
	var k2 := Vector2(17,-33.0+sin(progress*PI)*5)
	var f2 := Vector2(29,-23)
	_draw_limb(hip+Vector2(-4,0),k1,blue,ink,10)
	_draw_limb(k1,f1,red,ink,8)
	_draw_spider_boot(f1,red,ink)
	_draw_limb(hip+Vector2(4,0),k2,blue,ink,10)
	_draw_limb(k2,f2,red,ink,8)
	_draw_spider_boot(f2,red,ink)
	var torso := PackedVector2Array([Vector2(-13,sy-3),Vector2(13,sy-3),Vector2(8,hip.y+2),Vector2(-8,hip.y+2)])
	draw_polygon(torso,PackedColorArray([blue]))
	draw_polygon(PackedVector2Array([Vector2(-7,sy-3),Vector2(8,sy-3),Vector2(5,hip.y-4),Vector2(-5,hip.y-4)]),PackedColorArray([red]))
	draw_polyline(PackedVector2Array([torso[0],torso[1],torso[2],torso[3],torso[0]]),ink,2.2)
	var ls := Vector2(-8,sy)
	var le := ls+Vector2(-13,-2)
	var lh := le+Vector2(-11,-11)
	_draw_limb(ls,le,blue,ink,8)
	_draw_limb(le,lh,red,ink,7)
	draw_circle(lh,4,red)
	var rs := Vector2(8,sy)
	var re := rs+Vector2(12,-17)
	var rh := re+Vector2(9,-22)
	_draw_limb(rs,re,blue,ink,8)
	_draw_limb(re,rh,red,ink,7)
	draw_circle(rh,4.5,ink)
	draw_circle(rh,3.4,red)
	var head := Vector2(3,sy-16)
	_draw_oval(head,12.5,15,red,ink,2.2)
	var eye1 := PackedVector2Array([head+Vector2(-1,-3),head+Vector2(-10,-8),head+Vector2(-9,2),head+Vector2(-2,3)])
	var eye2 := PackedVector2Array([head+Vector2(2,-3),head+Vector2(11,-8),head+Vector2(10,2),head+Vector2(3,3)])
	draw_polygon(eye1,PackedColorArray([Color.WHITE]))
	draw_polyline(PackedVector2Array([eye1[0],eye1[1],eye1[2],eye1[3],eye1[0]]),ink,1.7)
	draw_polygon(eye2,PackedColorArray([Color.WHITE]))
	draw_polyline(PackedVector2Array([eye2[0],eye2[1],eye2[2],eye2[3],eye2[0]]),ink,1.7)
	draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)


func _draw_spider_boot(foot: Vector2, color: Color, ink: Color) -> void:
	var boot := PackedVector2Array([foot+Vector2(-6,-4),foot+Vector2(7,-4),foot+Vector2(11,2),foot+Vector2(-8,3)])
	draw_polygon(boot,PackedColorArray([color]))
	draw_polyline(PackedVector2Array([boot[0],boot[1],boot[2],boot[3],boot[0]]),ink,1.8)


func _draw_spider_mask(position: Vector2, scale: float) -> void:
	draw_set_transform(position,-0.18,Vector2(scale,scale))
	var ink := Color(0.012,0.016,0.028)
	draw_circle(Vector2.ZERO,10,Color(0.68,0.06,0.1))
	draw_circle(Vector2.ZERO,10,ink)
	draw_polygon(PackedVector2Array([Vector2(-8,-2),Vector2(-2,-7),Vector2(-2,0),Vector2(-7,3)]),PackedColorArray([Color.WHITE]))
	draw_polygon(PackedVector2Array([Vector2(8,-2),Vector2(2,-7),Vector2(2,0),Vector2(7,3)]),PackedColorArray([Color.WHITE]))
	draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)


func _draw_boot(foot: Vector2, ink: Color) -> void:
	draw_rect(Rect2(foot.x-8,-8,20,8),Color(0.025,0.035,0.05),true)
	draw_rect(Rect2(foot.x-8,-8,20,8),ink,false,1.8)


func _draw_limb(a: Vector2, b: Vector2, color: Color, ink: Color, width: float) -> void:
	draw_line(a,b,ink,width+4.5)
	draw_line(a,b,color,width)
	draw_line(a+Vector2(-1,-2),b+Vector2(-1,-2),color.lightened(0.22),maxf(1.2,width*0.16))


func _draw_oval(center: Vector2, radius_x: float, radius_y: float, fill: Color, outline: Color, outline_width: float) -> void:
	var points := PackedVector2Array()
	for i in range(28):
		var angle := float(i)*TAU/28.0
		points.append(center+Vector2(cos(angle)*radius_x,sin(angle)*radius_y))
	draw_polygon(points,PackedColorArray([fill]))
	points.append(points[0])
	draw_polyline(points,outline,outline_width)


func _draw_act_four_briefing() -> void:
	_draw_act_three_hunt_backdrop()
	draw_rect(Rect2(0.0, 0.0, 1280.0, 720.0), Color(0.008, 0.014, 0.032, 0.26))
	_draw_spider_person(Vector2(420.0, 578.0), 1.0, false, false, false, false)
	_draw_harry(Vector2(760.0, 578.0), 1.0)
	draw_rect(Rect2(405.0, 116.0, 480.0, 64.0), Color(0.012, 0.026, 0.050, 0.84))
	draw_rect(Rect2(405.0, 116.0, 480.0, 64.0), Color(0.25, 0.73, 0.88, 0.62), false, 2.0)
	draw_string(ThemeDB.fallback_font, Vector2(438.0, 158.0), "RED HOOK  /  02:17 AM", HORIZONTAL_ALIGNMENT_LEFT, 410.0, 22, Color(0.77, 0.91, 0.97))


func _draw_echo_facility_backdrop(alarm: bool = false) -> void:
	var pulse := 0.5 + 0.5 * sin(_clock * 2.1)
	var danger := Color(0.96, 0.19, 0.16) if alarm else Color(0.15, 0.82, 0.96)
	draw_rect(Rect2(0.0, 0.0, 1280.0, 720.0), Color(0.004, 0.009, 0.022))
	draw_rect(Rect2(0.0, 0.0, 1280.0, 510.0), Color(0.012, 0.026, 0.048))
	# Layered observation bays, ribbed glass and service infrastructure.
	for bay in range(7):
		var bx := 28.0 + float(bay) * 184.0
		var top := 110.0 + float((bay * 31) % 46)
		draw_rect(Rect2(bx, top, 154.0, 348.0), Color(0.018, 0.041, 0.068))
		draw_rect(Rect2(bx + 7.0, top + 8.0, 140.0, 332.0), Color(0.035, 0.082, 0.119, 0.62))
		draw_rect(Rect2(bx + 7.0, top + 8.0, 140.0, 332.0), Color(0.20, 0.36, 0.47, 0.46), false, 3.0)
		for rib in range(5):
			var rx := bx + 18.0 + float(rib) * 27.0
			draw_line(Vector2(rx, top + 16.0), Vector2(rx, top + 326.0), Color(0.12, 0.24, 0.34, 0.35), 2.0)
		for line_idx in range(4):
			var ly := top + 50.0 + float(line_idx) * 68.0
			draw_line(Vector2(bx + 12.0, ly), Vector2(bx + 142.0, ly), Color(0.19, 0.39, 0.52, 0.24), 1.2)
	for pillar in [24.0, 238.0, 452.0, 666.0, 880.0, 1094.0, 1252.0]:
		draw_polygon(PackedVector2Array([Vector2(pillar - 16.0, 58.0), Vector2(pillar + 16.0, 58.0), Vector2(pillar + 11.0, 558.0), Vector2(pillar - 11.0, 558.0)]), PackedColorArray([Color(0.035, 0.071, 0.10)]))
		draw_line(Vector2(pillar, 60.0), Vector2(pillar, 555.0), Color(0.24, 0.42, 0.55, 0.48), 2.0)
		draw_circle(Vector2(pillar, 78.0), 6.0, Color(danger.r, danger.g, danger.b, 0.20 + pulse * 0.16))
		draw_circle(Vector2(pillar, 78.0), 2.5, danger)
	draw_rect(Rect2(0.0, 70.0, 1280.0, 18.0), Color(0.045, 0.09, 0.13))
	draw_rect(Rect2(0.0, 88.0, 1280.0, 5.0), Color(0.18, 0.35, 0.46, 0.75))
	for light_x in [145.0, 430.0, 715.0, 1000.0, 1180.0]:
		draw_polygon(PackedVector2Array([Vector2(light_x - 22.0, 92.0), Vector2(light_x + 22.0, 92.0), Vector2(light_x + 98.0, 545.0), Vector2(light_x - 98.0, 545.0)]), PackedColorArray([Color(danger.r, danger.g, danger.b, 0.035 + pulse * 0.018)]))
		draw_rect(Rect2(light_x - 25.0, 80.0, 50.0, 13.0), Color(0.22, 0.38, 0.49))
		draw_rect(Rect2(light_x - 16.0, 83.0, 32.0, 4.0), Color(0.70, 0.91, 0.98, 0.82))
	# Containment chamber: thick glass, concentric acoustic rings and the signal core.
	draw_rect(Rect2(378.0, 132.0, 524.0, 362.0), Color(0.012, 0.028, 0.050, 0.86))
	draw_rect(Rect2(390.0, 144.0, 500.0, 338.0), Color(0.025, 0.078, 0.113, 0.64))
	draw_rect(Rect2(390.0, 144.0, 500.0, 338.0), Color(0.29, 0.53, 0.64, 0.76), false, 5.0)
	for glass_x in [515.0, 765.0]:
		draw_rect(Rect2(glass_x, 145.0, 5.0, 337.0), Color(0.31, 0.57, 0.69, 0.54))
	draw_line(Vector2(401.0, 312.0), Vector2(879.0, 312.0), Color(0.15, 0.47, 0.62, 0.26), 2.0)
	for ring in range(5):
		var rr := 74.0 + float(ring) * 25.0 + sin(_clock * 1.7 + float(ring)) * 2.4
		draw_arc(Vector2(640.0, 316.0), rr, 0.0, TAU, 72, Color(danger.r, danger.g, danger.b, 0.20 - float(ring) * 0.025), 2.0)
	draw_circle(Vector2(640.0, 316.0), 35.0 + pulse * 6.0, Color(danger.r, danger.g, danger.b, 0.10))
	draw_circle(Vector2(640.0, 316.0), 19.0, Color(0.025, 0.10, 0.15))
	draw_circle(Vector2(640.0, 316.0), 12.0, Color(0.26, 0.91, 1.0, 0.18 + pulse * 0.26))
	draw_circle(Vector2(640.0, 316.0), 5.0, Color(0.80, 0.98, 1.0))
	for spoke in range(12):
		var angle := TAU * float(spoke) / 12.0 + _clock * 0.06
		var inner := Vector2(640.0, 316.0) + Vector2(cos(angle), sin(angle)) * 118.0
		var outer := Vector2(640.0, 316.0) + Vector2(cos(angle), sin(angle)) * 150.0
		draw_line(inner, outer, Color(0.40, 0.75, 0.89, 0.45), 3.0)
	# Side consoles and instrument panels.
	for side in [-1.0, 1.0]:
		var cx: float = 640.0 + float(side) * 438.0
		draw_polygon(PackedVector2Array([Vector2(cx - 82.0, 380.0), Vector2(cx + 82.0, 380.0), Vector2(cx + 104.0, 530.0), Vector2(cx - 104.0, 530.0)]), PackedColorArray([Color(0.035, 0.067, 0.09)]))
		draw_polyline(PackedVector2Array([Vector2(cx - 82.0, 380.0), Vector2(cx + 82.0, 380.0), Vector2(cx + 104.0, 530.0), Vector2(cx - 104.0, 530.0), Vector2(cx - 82.0, 380.0)]), Color(0.002, 0.008, 0.016), 5.0)
		draw_rect(Rect2(cx - 61.0, 398.0, 122.0, 45.0), Color(0.008, 0.023, 0.04))
		for light in range(6):
			var lx := cx - 50.0 + float(light) * 20.0
			draw_circle(Vector2(lx, 420.0), 4.0, Color(0.20, 0.90, 1.0, 0.35 + pulse * 0.25))
		draw_line(Vector2(cx - 64.0, 460.0), Vector2(cx + 66.0, 460.0), Color(0.25, 0.45, 0.55), 2.0)
		draw_line(Vector2(cx - 58.0, 475.0), Vector2(cx + 54.0, 475.0), Color(0.18, 0.35, 0.45), 2.0)
	# Walkway, service trenches and safety markings.
	draw_rect(Rect2(0.0, 548.0, 1280.0, 172.0), Color(0.055, 0.073, 0.09))
	draw_rect(Rect2(0.0, 548.0, 1280.0, 14.0), Color(0.13, 0.22, 0.29))
	draw_line(Vector2(0.0, 565.0), Vector2(1280.0, 565.0), Color(0.39, 0.55, 0.63, 0.62), 3.0)
	for x in range(0, 1280, 80):
		draw_line(Vector2(float(x), 579.0), Vector2(float(x + 54), 720.0), Color(0.09, 0.13, 0.17), 2.0)
	for y in [618.0, 676.0]:
		draw_line(Vector2(0.0, y), Vector2(1280.0, y), Color(0.12, 0.17, 0.21), 2.0)
	for stripe in range(12):
		var sx := float(stripe) * 112.0 - 20.0
		draw_polygon(PackedVector2Array([Vector2(sx, 548.0), Vector2(sx + 24.0, 548.0), Vector2(sx + 12.0, 562.0), Vector2(sx - 12.0, 562.0)]), PackedColorArray([Color(0.88, 0.48, 0.16, 0.72)]))
	for reflection in range(18):
		var rx := fposmod(float(reflection) * 89.0 + _clock * 8.0, 1280.0)
		var ry := 590.0 + float(reflection % 4) * 27.0
		draw_line(Vector2(rx, ry), Vector2(rx + 42.0 + float(reflection % 3) * 15.0, ry), Color(0.21, 0.61, 0.74, 0.15), 2.0)
	_draw_halftone(Rect2(18.0, 112.0, 250.0, 360.0), Color(0.57, 0.78, 0.88, 0.045), 16.0, 1.0)
	draw_rect(Rect2(395.0, 104.0, 490.0, 28.0), Color(0.008, 0.023, 0.041, 0.86))
	draw_string(ThemeDB.fallback_font, Vector2(526.0, 124.0), "OSCORP  /  ECHO RESEARCH", HORIZONTAL_ALIGNMENT_CENTER, 230.0, 15, Color(0.55, 0.80, 0.91, 0.88))
	for dust in range(26):
		var dx := fposmod(float(dust) * 53.0 + _clock * (7.0 + float(dust % 4)), 1280.0)
		var dy := fposmod(float(dust) * 71.0 + _clock * 3.0, 530.0)
		draw_circle(Vector2(dx, dy), 1.0 + float(dust % 2), Color(0.64, 0.85, 0.94, 0.16))


func _draw_act_four_scan() -> void:
	_draw_echo_facility_backdrop(false)
	_draw_harry(Vector2(220.0, 578.0), 1.0)
	_draw_spider_person(Vector2(418.0, 578.0), 1.0, false, false, false, false)
	draw_rect(Rect2(438.0, 184.0, 404.0, 105.0), Color(0.004, 0.015, 0.027, 0.91))
	draw_rect(Rect2(438.0, 184.0, 404.0, 105.0), Color(0.20, 0.71, 0.85, 0.78), false, 2.0)
	draw_string(ThemeDB.fallback_font, Vector2(466.0, 212.0), "ECHO  /  WAVEFORM CAPTURE", HORIZONTAL_ALIGNMENT_LEFT, 360.0, 17, Color(0.67, 0.91, 0.98))
	for i in range(3):
		var x := 484.0 + float(i) * 145.0
		var active := i < _echo_scan_step
		var col := Color(0.32, 0.96, 1.0) if active else Color(0.22, 0.44, 0.56)
		draw_circle(Vector2(x, 248.0), 13.0, Color(col.r, col.g, col.b, 0.14))
		draw_circle(Vector2(x, 248.0), 7.0, col)
		if active:
			draw_arc(Vector2(x, 248.0), 21.0 + sin(_clock * 5.0 + float(i)) * 2.0, 0.0, TAU, 32, Color(0.47, 0.95, 1.0, 0.8), 2.0)
	for wave in range(3):
		var points := PackedVector2Array()
		for n in range(42):
			var px := 470.0 + float(n) * 8.0
			var py := 340.0 + sin(float(n) * (0.32 + float(wave) * 0.05) + _clock * 2.0 + float(wave)) * (8.0 + float(wave) * 4.0)
			points.append(Vector2(px, py + float(wave) * 13.0))
		draw_polyline(points, Color(0.20, 0.88, 1.0, 0.76 - float(wave) * 0.17), 2.0)
	draw_string(ThemeDB.fallback_font, Vector2(475.0, 384.0), "SIGNAL SAMPLES  %d / 3" % _echo_scan_step, HORIZONTAL_ALIGNMENT_LEFT, 320.0, 16, Color(0.82, 0.91, 0.97))


func _draw_act_four_eddie() -> void:
	_draw_act_three_hunt_backdrop()
	draw_rect(Rect2(0.0, 0.0, 1280.0, 720.0), Color(0.002, 0.004, 0.012, 0.48))
	_draw_venom_eddie(Vector2(875.0, 642.0), 1.55, 0.90)
	for thread in range(9):
		var sx := 765.0 + float(thread) * 24.0
		var sway := sin(_clock * 2.0 + float(thread)) * 18.0
		draw_line(Vector2(sx, 245.0), Vector2(sx - 38.0 + sway, 470.0), Color(0.012, 0.022, 0.038, 0.76), 4.0)
	_draw_spider_person(Vector2(290.0, 578.0), 1.0, false, false, false, false)
	draw_circle(Vector2(328.0, 452.0), 88.0, Color(0.10, 0.49, 0.68, 0.08))
	draw_arc(Vector2(328.0, 452.0), 88.0, 0.25, 5.5, 48, Color(0.50, 0.76, 0.88, 0.28), 2.0)
	draw_string(ThemeDB.fallback_font, Vector2(170.0, 294.0), "MEMORY / CONFLICT", HORIZONTAL_ALIGNMENT_LEFT, 300.0, 17, Color(0.70, 0.81, 0.90, 0.7))


func _draw_act_four_facility() -> void:
	_draw_echo_facility_backdrop(false)
	_draw_harry(Vector2(245.0, 578.0), 1.0)
	_draw_spider_person(Vector2(480.0, 578.0), 1.0, false, false, false, false)
	draw_rect(Rect2(70.0, 176.0, 250.0, 60.0), Color(0.006, 0.018, 0.032, 0.84))
	draw_rect(Rect2(70.0, 176.0, 250.0, 60.0), Color(0.24, 0.78, 0.91, 0.56), false, 2.0)
	draw_string(ThemeDB.fallback_font, Vector2(94.0, 214.0), "SECTOR K-7  /  RESTRICTED", HORIZONTAL_ALIGNMENT_LEFT, 220.0, 15, Color(0.73, 0.91, 0.97))


func _draw_act_four_stealth() -> void:
	_draw_echo_facility_backdrop(true)
	for i in range(3):
		var x: float = [300.0, 640.0, 980.0][i]
		var disabled := i < _echo_beacons_disabled
		var glow := Color(0.14, 0.88, 0.98, 0.22) if disabled else Color(1.0, 0.18, 0.14, 0.22 + 0.12 * sin(_clock * 5.0 + float(i)))
		draw_rect(Rect2(x - 24.0, 280.0, 48.0, 276.0), glow)
		draw_rect(Rect2(x - 9.0, 250.0, 18.0, 36.0), Color(0.07, 0.13, 0.18))
		draw_circle(Vector2(x, 268.0), 17.0, Color(0.018, 0.035, 0.05))
		draw_circle(Vector2(x, 268.0), 8.0, Color(0.22, 0.93, 1.0) if disabled else Color(1.0, 0.26, 0.18))
		for bolt in [-1.0, 1.0]:
			draw_circle(Vector2(x + bolt * 18.0, 548.0), 4.0, Color(0.55, 0.75, 0.82, 0.7))
	var pulse_x := fposmod(_echo_beam_clock * 255.0, 1280.0)
	draw_rect(Rect2(pulse_x - 120.0, 536.0, 240.0, 10.0), Color(1.0, 0.17, 0.11, 0.16))
	draw_line(Vector2(pulse_x - 120.0, 541.0), Vector2(pulse_x + 120.0, 541.0), Color(1.0, 0.34, 0.24, 0.72), 3.0)
	_draw_spider_person(Vector2(_echo_player_x, 578.0 - (32.0 if _echo_player_air_timer > 0.0 else 0.0)), 1.0, false, false, absf(Input.get_axis("move_left", "move_right")) > 0.1, false)
	if _echo_stealth_feedback_timer > 0.0:
		draw_string(ThemeDB.fallback_font, Vector2(350.0, 150.0), _echo_stealth_feedback, HORIZONTAL_ALIGNMENT_CENTER, 580.0, 19, Color(0.91, 0.95, 0.98))


func _draw_aegis_robot(position: Vector2) -> void:
	var bob := sin(_clock * 3.0) * 2.2
	var flash := _aegis_hit_flash > 0.0
	var armor := Color(0.72, 0.83, 0.88) if flash else Color(0.19, 0.28, 0.36)
	var armor_lit := Color(0.90, 0.96, 0.98) if flash else Color(0.34, 0.47, 0.56)
	var armor_shadow := Color(0.28, 0.37, 0.44) if flash else Color(0.055, 0.09, 0.13)
	var ink := Color(0.002, 0.008, 0.016)
	draw_set_transform(position + Vector2(0.0, bob), 0.0, Vector2.ONE)
	# Dedicated mechanical silhouette; existing human character geometry is untouched.
	_draw_limb(Vector2(-35.0, -104.0), Vector2(-52.0, -60.0), armor_shadow, ink, 26.0)
	_draw_limb(Vector2(-52.0, -60.0), Vector2(-60.0, -8.0), armor, ink, 22.0)
	_draw_limb(Vector2(35.0, -104.0), Vector2(52.0, -60.0), armor_shadow, ink, 26.0)
	_draw_limb(Vector2(52.0, -60.0), Vector2(60.0, -8.0), armor_lit, ink, 22.0)
	for side in [-1.0, 1.0]:
		var foot_x: float = float(side) * 62.0
		draw_polygon(PackedVector2Array([Vector2(foot_x - 24.0, -14.0), Vector2(foot_x + 22.0, -14.0), Vector2(foot_x + 34.0, 0.0), Vector2(foot_x - 28.0, 2.0)]), PackedColorArray([armor_shadow]))
		draw_polyline(PackedVector2Array([Vector2(foot_x - 24.0, -14.0), Vector2(foot_x + 22.0, -14.0), Vector2(foot_x + 34.0, 0.0), Vector2(foot_x - 28.0, 2.0)]), ink, 4.0)
	var torso := PackedVector2Array([Vector2(-54.0, -254.0), Vector2(54.0, -254.0), Vector2(68.0, -117.0), Vector2(42.0, -92.0), Vector2(-42.0, -92.0), Vector2(-68.0, -117.0)])
	draw_polygon(torso, PackedColorArray([armor]))
	draw_polyline(PackedVector2Array([torso[0], torso[1], torso[2], torso[3], torso[4], torso[5], torso[0]]), ink, 7.0)
	draw_polygon(PackedVector2Array([Vector2(-43.0, -237.0), Vector2(43.0, -237.0), Vector2(32.0, -153.0), Vector2(-32.0, -153.0)]), PackedColorArray([armor_shadow]))
	draw_polygon(PackedVector2Array([Vector2(-28.0, -224.0), Vector2(28.0, -224.0), Vector2(21.0, -170.0), Vector2(-21.0, -170.0)]), PackedColorArray([Color(0.025, 0.12, 0.17)]))
	draw_circle(Vector2(0.0, -197.0), 18.0, Color(0.10, 0.31, 0.39))
	draw_circle(Vector2(0.0, -197.0), 11.0 + sin(_clock * 6.0) * 2.0, Color(0.26, 0.93, 1.0, 0.28))
	draw_circle(Vector2(0.0, -197.0), 6.0, Color(0.83, 0.98, 1.0))
	draw_polyline(PackedVector2Array([Vector2(-43.0, -225.0), Vector2(-30.0, -241.0), Vector2(30.0, -241.0), Vector2(43.0, -225.0)]), armor_lit, 4.0)
	for side in [-1.0, 1.0]:
		var shoulder := Vector2(side * 57.0, -231.0)
		draw_circle(shoulder, 27.0, armor_shadow)
		draw_circle(shoulder, 22.0, armor_lit)
		draw_circle(shoulder, 9.0, Color(0.045, 0.11, 0.15))
		_draw_limb(shoulder + Vector2(side * 7.0, 8.0), Vector2(side * 93.0, -172.0), armor, ink, 19.0)
		_draw_limb(Vector2(side * 93.0, -172.0), Vector2(side * 102.0, -105.0), armor_shadow, ink, 16.0)
		draw_circle(Vector2(side * 102.0, -105.0), 13.0, armor_lit)
		draw_rect(Rect2(side * 105.0 - 9.0, -99.0, 18.0, 30.0), armor_shadow)
	var head := PackedVector2Array([Vector2(-29.0, -276.0), Vector2(-23.0, -315.0), Vector2(0.0, -329.0), Vector2(23.0, -315.0), Vector2(29.0, -276.0), Vector2(0.0, -260.0)])
	draw_polygon(head, PackedColorArray([armor_shadow]))
	draw_polyline(PackedVector2Array([head[0], head[1], head[2], head[3], head[4], head[5], head[0]]), ink, 5.0)
	draw_rect(Rect2(-18.0, -306.0, 36.0, 12.0), Color(0.012, 0.035, 0.05))
	draw_rect(Rect2(-13.0, -303.0, 26.0, 5.0), Color(1.0, 0.24, 0.15, 0.92))
	for bolt in [-1.0, 1.0]:
		draw_circle(Vector2(bolt * 42.0, -247.0), 5.0, Color(1.0, 0.67, 0.22))
	for stripe in range(4):
		var y := -144.0 + float(stripe) * 9.0
		draw_line(Vector2(-28.0, y), Vector2(28.0, y), Color(0.96, 0.55, 0.17, 0.92), 3.0)
	draw_line(Vector2(-46.0, -119.0), Vector2(-24.0, -100.0), armor_lit, 3.0)
	draw_line(Vector2(46.0, -119.0), Vector2(24.0, -100.0), armor_lit, 3.0)
	draw_rect(Rect2(-28.0, -93.0, 56.0, 18.0), Color(0.008, 0.025, 0.04))
	draw_string(ThemeDB.fallback_font, Vector2(-18.0, -80.0), "A7", HORIZONTAL_ALIGNMENT_LEFT, 38.0, 12, Color(0.70, 0.91, 0.97))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_act_four_aegis() -> void:
	_draw_echo_facility_backdrop(true)
	_draw_spider_person(Vector2(_aegis_player_x, 578.0), 1.0, false, false, false, false)
	_draw_aegis_robot(Vector2(1010.0, 578.0))
	var bar_back := Rect2(474.0, 112.0, 332.0, 18.0)
	draw_rect(bar_back, Color(0.008, 0.016, 0.025, 0.9))
	draw_rect(Rect2(478.0, 116.0, 324.0 * float(_aegis_hp) / 5.0, 10.0), Color(0.20, 0.82, 0.94))
	draw_rect(bar_back, Color(0.42, 0.72, 0.84, 0.65), false, 2.0)
	draw_string(ThemeDB.fallback_font, Vector2(536.0, 99.0), "AEGIS-7  /  CONTAINMENT SYSTEM", HORIZONTAL_ALIGNMENT_CENTER, 250.0, 14, Color(0.75, 0.90, 0.96))
	if _aegis_phase == 0:
		var warning := 0.6 + 0.4 * sin(_clock * 9.0)
		draw_rect(Rect2(430.0, 536.0, 610.0, 16.0), Color(1.0, 0.16, 0.10, 0.10 + warning * 0.10))
		draw_line(Vector2(430.0, 544.0), Vector2(1045.0, 544.0), Color(1.0, 0.27, 0.17, 0.24 + warning * 0.32), 4.0)
		draw_string(ThemeDB.fallback_font, Vector2(705.0, 500.0), "SONIC PULSE CHARGING", HORIZONTAL_ALIGNMENT_CENTER, 280.0, 16, Color(1.0, 0.45, 0.31, 0.9))
	elif _aegis_phase == 1:
		var wave_x := 420.0 + (1.0 - clampf(_aegis_timer / 0.78, 0.0, 1.0)) * 590.0
		draw_arc(Vector2(wave_x, 552.0), 75.0, PI, TAU, 36, Color(1.0, 0.31, 0.18, 0.85), 6.0)
		draw_arc(Vector2(wave_x, 552.0), 95.0, PI, TAU, 36, Color(1.0, 0.62, 0.32, 0.52), 3.0)
		draw_string(ThemeDB.fallback_font, Vector2(705.0, 500.0), "DODGE THE FLOOR WAVE!", HORIZONTAL_ALIGNMENT_CENTER, 280.0, 17, Color(1.0, 0.54, 0.34))
	else:
		draw_circle(Vector2(1010.0, 382.0), 58.0 + sin(_clock * 14.0) * 5.0, Color(0.18, 0.88, 1.0, 0.13))
		draw_circle(Vector2(1010.0, 382.0), 37.0, Color(0.46, 0.95, 1.0, 0.22), false, 4.0)
		draw_string(ThemeDB.fallback_font, Vector2(720.0, 498.0), "WEB SHOT  /  CORE EXPOSED", HORIZONTAL_ALIGNMENT_CENTER, 300.0, 18, Color(0.65, 0.96, 1.0))
	if _aegis_feedback_timer > 0.0:
		draw_string(ThemeDB.fallback_font, Vector2(365.0, 158.0), _aegis_feedback, HORIZONTAL_ALIGNMENT_CENTER, 550.0, 18, Color(0.94, 0.97, 1.0))


func _draw_act_four_archive() -> void:
	_draw_echo_facility_backdrop(true)
	_draw_harry(Vector2(245.0, 578.0), 1.0)
	_draw_spider_person(Vector2(500.0, 578.0), 1.0, false, false, false, false)
	draw_rect(Rect2(445.0, 160.0, 390.0, 160.0), Color(0.005, 0.019, 0.034, 0.90))
	draw_rect(Rect2(445.0, 160.0, 390.0, 160.0), Color(0.26, 0.75, 0.89, 0.82), false, 3.0)
	draw_string(ThemeDB.fallback_font, Vector2(470.0, 193.0), "PROJECT ECHO  /  ARCHIVE 01", HORIZONTAL_ALIGNMENT_LEFT, 330.0, 18, Color(0.71, 0.94, 0.99))
	for row in range(5):
		var y := 223.0 + float(row) * 17.0
		var width := 280.0 - float((row * 47) % 105)
		draw_rect(Rect2(472.0, y, width, 3.0), Color(0.36, 0.76, 0.86, 0.40))
	draw_circle(Vector2(790.0, 270.0), 7.0, Color(1.0, 0.30, 0.18, 0.85))


func _draw_act_four_after_boss() -> void:
	_draw_echo_facility_backdrop(true)
	_draw_spider_person(Vector2(450.0, 578.0), 1.0, false, false, false, false)
	_draw_harry(Vector2(720.0, 578.0), 1.0)
	for ring in range(4):
		draw_arc(Vector2(640.0, 315.0), 100.0 + float(ring) * 54.0 + sin(_clock * 2.0 + float(ring)) * 5.0, 0.0, TAU, 64, Color(0.22, 0.83, 0.96, 0.20 - float(ring) * 0.025), 2.0)
	draw_string(ThemeDB.fallback_font, Vector2(370.0, 172.0), "ECHO SIGNAL  /  ORIGIN UNKNOWN", HORIZONTAL_ALIGNMENT_CENTER, 540.0, 20, Color(0.75, 0.92, 0.98))


func _draw_act_four_card() -> void:
	draw_rect(Rect2(0.0, 0.0, 1280.0, 720.0), Color(0.002, 0.004, 0.013))
	_draw_echo_facility_backdrop(true)
	_draw_halftone(Rect2(165.0, 86.0, 950.0, 570.0), Color(0.75, 0.84, 0.94, 0.06), 16.0, 1.0)
	_draw_venom_eddie(Vector2(920.0, 642.0), 1.55, 0.86)
	draw_rect(Rect2(0.0, 0.0, 720.0, 720.0), Color(0.002, 0.006, 0.018, 0.74))
	draw_string(ThemeDB.fallback_font, Vector2(96.0, 338.0), "АКТ IV", HORIZONTAL_ALIGNMENT_LEFT, 510.0, 90, Color(0.89, 0.94, 0.98))
	draw_string(ThemeDB.fallback_font, Vector2(110.0, 410.0), "ЭХО", HORIZONTAL_ALIGNMENT_LEFT, 440.0, 60, Color(0.23, 0.82, 0.94))
	draw_string(ThemeDB.fallback_font, Vector2(116.0, 466.0), "ЧТО БЫЛО ДО СИМБИОТА?", HORIZONTAL_ALIGNMENT_LEFT, 520.0, 19, Color(0.74, 0.83, 0.91))


func _draw_act_five_frame(caption: String) -> void:
	# Comic panel frame and halftone shared by every Act V beat as a transition cue.
	_draw_halftone(Rect2(30.0, 548.0, 1220.0, 140.0), Color(0.98, 0.86, 0.55, 0.05), 15.0, 1.0)
	draw_rect(Rect2(22.0, 52.0, 1236.0, 640.0), Color(0.98, 0.86, 0.55, 0.20), false, 3.0)
	draw_line(Vector2(22.0, 52.0), Vector2(136.0, 52.0), Color(1.0, 0.82, 0.4, 0.85), 5.0)
	draw_line(Vector2(1144.0, 692.0), Vector2(1258.0, 692.0), Color(1.0, 0.82, 0.4, 0.85), 5.0)
	if not caption.is_empty():
		draw_rect(Rect2(878.0, 62.0, 372.0, 30.0), Color(0.02, 0.03, 0.05, 0.86))
		draw_string(ThemeDB.fallback_font, Vector2(890.0, 83.0), caption, HORIZONTAL_ALIGNMENT_RIGHT, 350.0, 14, Color(0.96, 0.88, 0.66))


func _draw_act_five_city_night(time_phase: float = 0.55) -> void:
	var phase := clampf(time_phase, 0.0, 1.0)
	var night_in := clampf(phase / 0.42, 0.0, 1.0)
	var dawn := clampf((phase - 0.78) / 0.22, 0.0, 1.0)
	var night := night_in * (1.0 - dawn)
	var sky_top := Color(0.20, 0.29, 0.46).lerp(Color(0.012, 0.020, 0.052), night_in).lerp(Color(0.18, 0.20, 0.33), dawn)
	var sky_bottom := Color(0.88, 0.48, 0.30).lerp(Color(0.075, 0.095, 0.18), night_in).lerp(Color(0.78, 0.43, 0.35), dawn)
	_draw_city_backdrop(sky_top, sky_bottom)
	var cloud_alpha := 0.14 * (1.0 - night_in) + 0.10 * night + 0.13 * dawn
	var cloud_color := Color(0.70, 0.79, 0.91, cloud_alpha)
	for cloud in range(5):
		var cx := fposmod(float(cloud) * 292.0 + _clock * (4.0 + float(cloud % 2)), 1500.0) - 100.0
		var cy := 106.0 + float((cloud * 31) % 98)
		draw_circle(Vector2(cx, cy), 31.0, cloud_color)
		draw_circle(Vector2(cx + 31.0, cy - 7.0), 26.0, cloud_color)
		draw_circle(Vector2(cx + 59.0, cy + 2.0), 28.0, cloud_color)
	var stars_alpha := clampf((night_in - 0.35) / 0.55, 0.0, 1.0) * (1.0 - dawn * 0.90)
	for star in range(34):
		var sx := fposmod(float(star) * 197.0 + 29.0, 1270.0)
		var sy := 32.0 + fposmod(float(star) * 59.0, 240.0)
		var flicker := 0.6 + 0.4 * sin(_clock * 1.5 + float(star))
		draw_circle(Vector2(sx, sy), 1.0 + flicker * 0.6, Color(0.86, 0.93, 1.0, stars_alpha * flicker))
	if night_in > 0.28 and dawn < 0.95:
		var moon := Vector2(1050.0 - phase * 260.0, 150.0)
		draw_circle(moon, 48.0, Color(0.72, 0.82, 1.0, 0.045 * night))
		draw_circle(moon, 23.0, Color(0.86, 0.90, 0.98, 0.88 * night))
		draw_circle(moon + Vector2(9.0, -5.0), 20.0, sky_top)
	var lamp_power := clampf(night * 1.35, 0.0, 1.0)
	for lamp_x in [145.0, 640.0, 1115.0]:
		draw_line(Vector2(lamp_x, 560.0), Vector2(lamp_x, 338.0), Color(0.035, 0.045, 0.065), 7.0)
		draw_line(Vector2(lamp_x, 338.0), Vector2(lamp_x + 25.0, 333.0), Color(0.035, 0.045, 0.065), 5.0)
		draw_circle(Vector2(lamp_x + 25.0, 333.0), 6.0, Color(1.0, 0.84, 0.49, 0.88 * lamp_power))
		var pool := PackedVector2Array([Vector2(lamp_x + 25.0, 338.0), Vector2(lamp_x - 75.0, 580.0), Vector2(lamp_x + 120.0, 580.0)])
		draw_polygon(pool, PackedColorArray([Color(1.0, 0.82, 0.42, 0.12 * lamp_power), Color(1.0, 0.82, 0.42, 0.01 * lamp_power), Color(1.0, 0.82, 0.42, 0.01 * lamp_power)]))
	var sidewalk := Color(0.34, 0.36, 0.41).lerp(Color(0.10, 0.12, 0.16), night)
	var asphalt := Color(0.19, 0.21, 0.25).lerp(Color(0.045, 0.057, 0.08), night)
	draw_rect(Rect2(0.0, 540.0, 1280.0, 32.0), sidewalk)
	for seam in range(14):
		var seam_x := float(seam) * 102.0 + 22.0
		draw_line(Vector2(seam_x, 542.0), Vector2(seam_x + 4.0, 569.0), Color(0.04, 0.05, 0.07, 0.52), 2.0)
		if seam % 3 == 1:
			draw_line(Vector2(seam_x + 7.0, 560.0), Vector2(seam_x + 36.0, 560.0), Color(0.56, 0.59, 0.64, 0.22), 1.5)
	draw_rect(Rect2(0.0, 571.0, 1280.0, 8.0), Color(0.44, 0.47, 0.53).lerp(Color(0.17, 0.19, 0.24), night))
	draw_line(Vector2(0.0, 571.0), Vector2(1280.0, 571.0), Color(0.02, 0.025, 0.04), 3.0)
	draw_line(Vector2(0.0, 579.0), Vector2(1280.0, 579.0), Color(0.015, 0.02, 0.032), 2.0)
	draw_rect(Rect2(0.0, 579.0, 1280.0, 141.0), asphalt)
	for road_band in range(5):
		var road_y := 594.0 + float(road_band) * 27.0
		draw_line(Vector2(0.0, road_y), Vector2(1280.0, road_y + 2.0), Color(0.33, 0.40, 0.50, 0.045), 2.0)
	for crack in range(12):
		var crack_x := float((crack * 113 + 37) % 1240)
		var crack_y := 599.0 + float((crack * 29) % 94)
		draw_polyline(PackedVector2Array([Vector2(crack_x, crack_y), Vector2(crack_x + 11.0, crack_y - 3.0), Vector2(crack_x + 20.0, crack_y + 2.0), Vector2(crack_x + 30.0, crack_y - 1.0)]), Color(0.012, 0.018, 0.028, 0.70), 2.0)
	for drain_x in [350.0, 1000.0]:
		draw_arc(Vector2(drain_x, 632.0), 19.0, 0.0, TAU, 28, Color(0.025, 0.035, 0.05), 5.0)
		draw_arc(Vector2(drain_x, 632.0), 14.0, 0.0, TAU, 24, Color(0.40, 0.45, 0.52, 0.38), 2.0)
	for puddle_x in [205.0, 742.0, 1160.0]:
		draw_line(Vector2(puddle_x - 30.0, 651.0), Vector2(puddle_x + 30.0, 651.0), Color(0.56, 0.78, 0.96, 0.13 + lamp_power * 0.20), 3.0)
		draw_line(Vector2(puddle_x - 18.0, 655.0), Vector2(puddle_x + 18.0, 655.0), Color(0.50, 0.72, 0.95, 0.08 + lamp_power * 0.12), 2.0)
	for stripe in range(8):
		var stripe_x := float(stripe) * 170.0 + 28.0
		draw_rect(Rect2(stripe_x, 688.0, 78.0, 7.0), Color(0.78, 0.64, 0.28, 0.54).lerp(Color(0.28, 0.30, 0.34, 0.44), night))


func _draw_act_five_bandit(position: Vector2, scale: float = 1.0, variant: int = 0, armed: bool = false, staggered: bool = false) -> void:
	var ink := Color(0.004, 0.007, 0.014)
	var jacket := Color(0.12, 0.17, 0.19) if variant == 0 else Color(0.24, 0.105, 0.11)
	var trousers := Color(0.055, 0.075, 0.105) if variant == 0 else Color(0.16, 0.14, 0.12)
	draw_set_transform(position + (Vector2(7.0, -2.0) if staggered else Vector2.ZERO), -0.26 if staggered else 0.0, Vector2(scale, scale))
	draw_line(Vector2(-9.0, -43.0), Vector2(-14.0, -22.0), trousers, 12.0)
	draw_line(Vector2(-14.0, -22.0), Vector2(-17.0, -2.0), trousers, 9.0)
	draw_line(Vector2(9.0, -43.0), Vector2(14.0, -22.0), trousers, 12.0)
	draw_line(Vector2(14.0, -22.0), Vector2(17.0, -2.0), trousers, 9.0)
	draw_rect(Rect2(-23.0, -5.0, 18.0, 7.0), ink)
	draw_rect(Rect2(7.0, -5.0, 18.0, 7.0), ink)
	var body := PackedVector2Array([Vector2(-24.0, -103.0), Vector2(24.0, -103.0), Vector2(30.0, -78.0), Vector2(23.0, -43.0), Vector2(-23.0, -43.0), Vector2(-30.0, -78.0)])
	draw_polygon(body, PackedColorArray([jacket]))
	draw_polyline(PackedVector2Array([body[0], body[1], body[2], body[3], body[4], body[5], body[0]]), ink, 3.0)
	draw_line(Vector2(-22.0, -93.0), Vector2(-41.0, -71.0), jacket, 13.0)
	draw_line(Vector2(-41.0, -71.0), Vector2(-34.0, -58.0), Color(0.42, 0.30, 0.24), 9.0)
	draw_line(Vector2(22.0, -93.0), Vector2(40.0, -78.0), jacket.lightened(0.2), 13.0)
	draw_line(Vector2(40.0, -78.0), Vector2(47.0, -64.0), Color(0.42, 0.30, 0.24), 9.0)
	draw_circle(Vector2(0.0, -116.0), 21.0, jacket.darkened(0.35))
	draw_circle(Vector2(0.0, -115.0), 13.0, Color(0.40, 0.29, 0.23))
	draw_rect(Rect2(-14.0, -119.0, 28.0, 12.0), Color(0.07, 0.08, 0.09))
	draw_line(Vector2(-8.0, -121.0), Vector2(-2.0, -121.0), Color(0.88, 0.92, 0.95), 2.0)
	draw_line(Vector2(3.0, -121.0), Vector2(9.0, -121.0), Color(0.88, 0.92, 0.95), 2.0)
	if armed:
		draw_rect(Rect2(28.0, -81.0, 32.0, 21.0), Color(0.28, 0.31, 0.36))
		draw_rect(Rect2(28.0, -81.0, 32.0, 21.0), ink, false, 2.4)
		for coil in range(3):
			draw_line(Vector2(31.0, -77.0 + float(coil) * 6.0), Vector2(56.0, -77.0 + float(coil) * 6.0), Color(0.72, 0.46, 0.18), 2.0)
		var glow := 0.55 + 0.35 * sin(_clock * 9.0)
		draw_circle(Vector2(58.0, -70.0), 9.0, Color(0.08, 0.18, 0.24))
		draw_arc(Vector2(58.0, -70.0), 18.0 + glow * 2.0, 0.0, TAU, 22, Color(0.60, 0.95, 1.0, 0.75), 2.5)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_vibro_emitter(position: Vector2, rotation: float = 0.0, glow: float = 0.0) -> void:
	draw_set_transform(position, rotation, Vector2.ONE)
	var ink := Color(0.008, 0.014, 0.026)
	draw_rect(Rect2(-30.0, -13.0, 60.0, 26.0), Color(0.12, 0.18, 0.22))
	draw_rect(Rect2(-30.0, -13.0, 60.0, 26.0), ink, false, 2.0)
	draw_rect(Rect2(-23.0, -8.0, 17.0, 16.0), Color(0.24, 0.29, 0.31))
	draw_rect(Rect2(-23.0, -8.0, 17.0, 16.0), ink, false, 1.2)
	for coil in range(3):
		var x := -2.0 + float(coil) * 8.0
		draw_arc(Vector2(x, 0.0), 5.0, -PI * 0.72, PI * 0.72, 12, Color(0.78, 0.49, 0.2), 2.4)
	draw_circle(Vector2(20.0, 0.0), 7.0, Color(0.06, 0.13, 0.18))
	draw_circle(Vector2(20.0, 0.0), 4.0, Color(0.38, 0.85, 0.96, 0.55 + glow * 0.45))
	draw_arc(Vector2(20.0, 0.0), 12.0 + glow * 5.0, 0.0, TAU, 22, Color(0.52, 0.92, 1.0, 0.30 + glow * 0.55), 2.0)
	draw_line(Vector2(-30.0, -9.0), Vector2(-40.0, -9.0), Color(0.38, 0.45, 0.48), 4.0)
	draw_line(Vector2(-30.0, 9.0), Vector2(-40.0, 9.0), Color(0.38, 0.45, 0.48), 4.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_act_five_civilian(position: Vector2, index: int, rescued: bool) -> void:
	var jackets := [Color(0.20, 0.31, 0.42), Color(0.43, 0.22, 0.18), Color(0.25, 0.33, 0.24)]
	draw_set_transform(position, 0.0 if rescued else -0.22, Vector2.ONE)
	if rescued:
		draw_line(Vector2(-5.0, -38.0), Vector2(-10.0, -1.0), Color(0.07, 0.09, 0.14), 9.0)
		draw_line(Vector2(5.0, -38.0), Vector2(10.0, -1.0), Color(0.07, 0.09, 0.14), 9.0)
		draw_rect(Rect2(-17.0, -76.0, 34.0, 37.0), jackets[index % 3])
		draw_circle(Vector2(0.0, -91.0), 12.0, Color(0.78, 0.58, 0.46))
	else:
		draw_line(Vector2(-15.0, -32.0), Vector2(22.0, -5.0), Color(0.08, 0.10, 0.14), 9.0)
		draw_rect(Rect2(-19.0, -54.0, 36.0, 22.0), jackets[index % 3])
		draw_circle(Vector2(-21.0, -62.0), 11.0, Color(0.78, 0.58, 0.46))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_act_five_scaffold() -> void:
	draw_line(Vector2(112.0, 306.0), Vector2(102.0, 576.0), Color(0.20, 0.22, 0.26), 12.0)
	draw_line(Vector2(520.0, 306.0), Vector2(510.0, 576.0), Color(0.20, 0.22, 0.26), 12.0)
	draw_line(Vector2(76.0, 346.0), Vector2(548.0, 382.0), Color(0.12, 0.14, 0.17), 20.0)
	draw_line(Vector2(76.0, 346.0), Vector2(548.0, 382.0), Color(0.45, 0.32, 0.19), 3.0)
	draw_line(Vector2(170.0, 385.0), Vector2(470.0, 446.0), Color(0.12, 0.14, 0.17), 13.0)
	for rubble in range(7):
		var rx := 88.0 + float(rubble) * 58.0
		draw_polygon(PackedVector2Array([Vector2(rx, 548.0), Vector2(rx + 18.0, 536.0), Vector2(rx + 41.0, 555.0), Vector2(rx + 14.0, 565.0)]), PackedColorArray([Color(0.28, 0.26, 0.23, 0.9)]))


func _draw_act_five_clue(position: Vector2, index: int, found: bool) -> void:
	var center := position + Vector2(0.0, -14.0)
	var glow := Color(0.38, 0.94, 1.0) if found else Color(1.0, 0.68, 0.24)
	draw_circle(center, 37.0 + sin(_clock * 5.0 + float(index)) * 3.0, Color(glow.r, glow.g, glow.b, 0.06))
	if index == 0:
		draw_polygon(PackedVector2Array([center + Vector2(-24.0, 10.0), center + Vector2(-18.0, -12.0), center + Vector2(14.0, -18.0), center + Vector2(25.0, 5.0), center + Vector2(14.0, 18.0)]), PackedColorArray([Color(0.12, 0.15, 0.19)]))
		draw_line(center + Vector2(-12.0, -5.0), center + Vector2(15.0, 4.0), glow, 3.0)
	elif index == 1:
		draw_circle(center, 17.0, Color(0.10, 0.13, 0.17))
		draw_circle(center, 9.0, Color(0.03, 0.05, 0.08))
		draw_arc(center, 25.0, 0.0, TAU, 28, glow, 4.0)
	else:
		draw_rect(Rect2(center + Vector2(-27.0, -13.0), Vector2(54.0, 28.0)), Color(0.23, 0.25, 0.25))
		draw_rect(Rect2(center + Vector2(-27.0, -13.0), Vector2(54.0, 28.0)), Color(0.02, 0.03, 0.04), false, 2.0)
		draw_string(ThemeDB.fallback_font, center + Vector2(-12.0, 5.0), "K-7", HORIZONTAL_ALIGNMENT_LEFT, 26.0, 11, Color(0.85, 0.91, 0.94))
	draw_arc(center, 32.0, 0.0, TAU, 24, glow, 2.5 if not found else 4.0)

func _draw_shocker_person(position: Vector2, scale: float = 1.0, charging: bool = false, fallen: bool = false) -> void:
	# Compact story version of Herman Schultz: same look as the boss, own proportions.
	var ink := Color(0.004, 0.006, 0.012)
	var suit := Color(0.93, 0.76, 0.14)
	var suit_dark := Color(0.60, 0.43, 0.05)
	var padding := Color(0.30, 0.20, 0.07)
	var copper := Color(0.74, 0.43, 0.16)
	var arc := Color(0.52, 0.94, 1.0)
	draw_set_transform(position + (Vector2(0.0, 30.0) if fallen else Vector2.ZERO), -1.15 if fallen else 0.0, Vector2(scale, scale))
	_draw_limb(Vector2(-14.0, -58.0), Vector2(-19.0, -30.0), padding, ink, 20.0)
	_draw_limb(Vector2(-19.0, -30.0), Vector2(-21.0, -5.0), padding, ink, 17.0)
	_draw_limb(Vector2(14.0, -58.0), Vector2(19.0, -30.0), padding, ink, 20.0)
	_draw_limb(Vector2(19.0, -30.0), Vector2(21.0, -5.0), padding, ink, 17.0)
	draw_polygon(PackedVector2Array([Vector2(-34.0, -2.0), Vector2(-8.0, -3.0), Vector2(-6.0, 4.0), Vector2(-36.0, 5.0)]), PackedColorArray([padding]))
	draw_polygon(PackedVector2Array([Vector2(8.0, -3.0), Vector2(34.0, -2.0), Vector2(36.0, 5.0), Vector2(6.0, 4.0)]), PackedColorArray([padding]))
	draw_rect(Rect2(-25.0, -67.0, 50.0, 11.0), Color(0.16, 0.11, 0.05))
	draw_rect(Rect2(-25.0, -67.0, 50.0, 11.0), ink, false, 3.0)
	var torso := PackedVector2Array([Vector2(-24.0, -104.0), Vector2(24.0, -104.0), Vector2(29.0, -80.0), Vector2(25.0, -64.0), Vector2(-25.0, -64.0), Vector2(-29.0, -80.0)])
	draw_polygon(torso, PackedColorArray([suit]))
	draw_polyline(PackedVector2Array([torso[0], torso[1], torso[2], torso[3], torso[4], torso[5], torso[0]]), ink, 4.0)
	for quilt in range(4):
		var qy := -98.0 + float(quilt) * 10.0
		draw_line(Vector2(-22.0, qy), Vector2(22.0, qy + 6.0), Color(0.62, 0.45, 0.05, 0.7), 2.0)
		draw_line(Vector2(22.0, qy), Vector2(-22.0, qy + 6.0), Color(0.62, 0.45, 0.05, 0.55), 2.0)
	for side in [-1.0, 1.0]:
		draw_circle(Vector2(side * 30.0, -98.0), 14.0, suit_dark)
		draw_circle(Vector2(side * 30.0, -98.0), 11.5, suit)
		draw_arc(Vector2(side * 30.0, -98.0), 14.0, 0.0, TAU, 24, ink, 3.0)
		_draw_limb(Vector2(side * 31.0, -94.0), Vector2(side * 43.0, -78.0), suit, ink, 15.0)
		_draw_limb(Vector2(side * 43.0, -78.0), Vector2(side * 47.0, -66.0), suit, ink, 14.0)
	for side in [-1.0, 1.0]:
		var gx: float = float(side) * 48.0
		draw_rect(Rect2(gx - 15.0, -70.0, 30.0, 32.0), copper)
		draw_rect(Rect2(gx - 15.0, -70.0, 30.0, 32.0), ink, false, 3.4)
		for coil in range(3):
			draw_line(Vector2(gx - 15.0, -65.0 + float(coil) * 9.0), Vector2(gx + 15.0, -65.0 + float(coil) * 9.0), Color(0.36, 0.20, 0.07), 3.0)
		draw_circle(Vector2(gx, -38.0), 9.0, Color(0.06, 0.07, 0.09))
		if charging and not fallen:
			draw_circle(Vector2(gx, -38.0), 15.0 + sin(_clock * 12.0) * 3.0, Color(arc.r, arc.g, arc.b, 0.35))
			draw_arc(Vector2(gx, -38.0), 22.0, 0.0, TAU, 22, Color(0.84, 0.99, 1.0, 0.6), 3.0)
	_draw_oval(Vector2(0.0, -119.0), 15.0, 17.0, suit, ink, 3.4)
	draw_rect(Rect2(-14.0, -126.0, 28.0, 11.0), Color(0.07, 0.05, 0.04))
	draw_rect(Rect2(-11.0, -123.0, 9.0, 5.0), Color(0.88, 0.98, 1.0))
	draw_rect(Rect2(2.0, -123.0, 9.0, 5.0), Color(0.88, 0.98, 1.0))
	draw_rect(Rect2(-9.0, -110.0, 18.0, 8.0), padding)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_act_five_patrol() -> void:
	_draw_act_five_city_night(0.18)
	_draw_spider_person(Vector2(470.0, 578.0), 1.0, false, false, false, false)
	_draw_harry(Vector2(770.0, 578.0), 1.0)
	draw_rect(Rect2(392.0, 104.0, 496.0, 58.0), Color(0.012, 0.026, 0.050, 0.84))
	draw_rect(Rect2(392.0, 104.0, 496.0, 58.0), Color(0.94, 0.72, 0.26, 0.58), false, 2.0)
	draw_string(ThemeDB.fallback_font, Vector2(416.0, 140.0), "NEW YORK  /  НОЧНОЙ ПАТРУЛЬ", HORIZONTAL_ALIGNMENT_LEFT, 450.0, 20, Color(0.96, 0.88, 0.66))
	_draw_act_five_frame("АКТ V  •  ВОЗВРАЩЕНИЕ")


func _draw_act_five_raids() -> void:
	_draw_act_five_city_night(0.28)
	var bandit_staggered := _vibe_pickup_phase >= 1
	_draw_act_five_bandit(Vector2(1000.0, 578.0), 1.04, 0, not bandit_staggered, bandit_staggered)
	_draw_act_five_bandit(Vector2(1124.0, 578.0), 0.92, 1, false)
	if _vibe_pickup_phase >= 2 and _vibe_pickup_phase < 3:
		_draw_vibro_emitter(Vector2(_vibe_pickup_x, 620.0), 0.0, 0.65 + 0.25 * sin(_clock * 8.0))
		if absf(_vibe_player_x - _vibe_pickup_x) < 160.0:
			var hand := Vector2(_vibe_player_x + float(_act_five_hero_facing) * 28.0, 532.0)
			draw_line(hand, Vector2(_vibe_pickup_x, 610.0), Color(0.84, 0.96, 1.0, 0.72), 2.2)
	elif _vibe_pickup_phase == 3:
		_draw_vibro_emitter(Vector2(_vibe_player_x - 17.0, 524.0), -0.35, 0.15)
	_draw_spider_person(Vector2(_vibe_player_x, 578.0), 1.0, false, false, _act_five_hero_moving, false, _act_five_hero_facing)
	if _vibe_pulse_timer > 0.0:
		var travel := 1.0 - clampf(_vibe_pulse_timer / 0.75, 0.0, 1.0)
		var pulse_x := lerpf(1000.0, _vibe_player_x, travel)
		draw_line(Vector2(pulse_x + 60.0, 560.0), Vector2(pulse_x, 560.0), Color(0.5, 0.94, 1.0, 0.55), 8.0)
		draw_circle(Vector2(pulse_x, 560.0), 20.0, Color(0.5, 0.94, 1.0, 0.32))
		draw_arc(Vector2(pulse_x, 560.0), 32.0 + sin(_clock * 30.0) * 4.0, 0.0, TAU, 28, Color(0.86, 0.99, 1.0, 0.9), 4.0)
	for i in range(3):
		draw_circle(Vector2(1130.0 - float(i) * 34.0, 150.0), 10.0, Color(0.5, 0.94, 1.0, 0.85) if i < _vibe_dodges else Color(0.24, 0.36, 0.42, 0.9))
	if _vibe_feedback_timer > 0.0:
		draw_string(ThemeDB.fallback_font, Vector2(330.0, 186.0), _vibe_feedback, HORIZONTAL_ALIGNMENT_CENTER, 620.0, 18, Color(0.94, 0.97, 1.0))
	_draw_act_five_frame("АКТ V  •  ВИБРАЦИОННЫЕ НАЛЁТЫ")


func _draw_act_five_investigation() -> void:
	_draw_act_five_city_night(0.40)
	var clue_spots := [280.0, 640.0, 1000.0]
	for i in range(3):
		_draw_act_five_clue(Vector2(clue_spots[i], 578.0), i, i < _clue_found)
	_draw_spider_person(Vector2(_clue_player_x, 578.0), 1.0, false, false, _act_five_hero_moving, false, _act_five_hero_facing)
	if _clue_feedback_timer > 0.0:
		draw_string(ThemeDB.fallback_font, Vector2(330.0, 186.0), _clue_feedback, HORIZONTAL_ALIGNMENT_CENTER, 620.0, 18, Color(0.94, 0.97, 1.0))
	_draw_act_five_frame("АКТ V  •  РАССЛЕДОВАНИЕ")


func _draw_act_five_meeting() -> void:
	_draw_act_five_city_night(0.55)
	_draw_shocker_person(Vector2(940.0, 578.0), 1.0, true, false)
	_draw_spider_person(Vector2(_shock_player_x, 578.0), 1.0, false, false, _act_five_hero_moving, false, _act_five_hero_facing)
	for i in range(3):
		draw_circle(Vector2(1200.0 - float(i) * 34.0, 150.0), 10.0, Color(1.0, 0.86, 0.32, 0.9) if i < _shock_hits else Color(0.32, 0.30, 0.20, 0.9))
	if _shock_feedback_timer > 0.0:
		draw_string(ThemeDB.fallback_font, Vector2(300.0, 190.0), _shock_feedback, HORIZONTAL_ALIGNMENT_CENTER, 680.0, 18, Color(0.96, 0.93, 0.86))
	_draw_act_five_frame("АКТ V  •  ПЕРВАЯ ВСТРЕЧА")


func _draw_act_five_mistake() -> void:
	_draw_act_five_city_night(0.64)
	if _mistake_phase == "choice":
		_draw_act_five_scaffold()
		for person in range(3):
			var px := 222.0 + float(person) * 128.0
			_draw_act_five_civilian(Vector2(px, 578.0), person, false)
		_draw_shocker_person(Vector2(1080.0, 578.0), 0.86, false, false)
		_draw_spider_person(Vector2(620.0, 578.0), 1.0, false, false, false, false)
		var time_ratio := clampf(_mistake_timer / 5.0, 0.0, 1.0)
		draw_rect(Rect2(440.0, 176.0, 400.0, 16.0), Color(0.04, 0.05, 0.07, 0.9))
		draw_rect(Rect2(444.0, 180.0, 392.0 * time_ratio, 8.0), Color(1.0, 0.34, 0.22) if time_ratio > 0.35 else Color(0.36, 0.92, 1.0))
		draw_rect(Rect2(440.0, 176.0, 400.0, 16.0), Color(0.62, 0.72, 0.84, 0.6), false, 2.0)
		if _mistake_choice.is_empty():
			draw_string(ThemeDB.fallback_font, Vector2(365.0, 152.0), "ВЫБОР: СПАСТИ ЛЮДЕЙ ИЛИ ДОГНАТЬ ШОКЕРА?", HORIZONTAL_ALIGNMENT_CENTER, 550.0, 19, Color(0.97, 0.94, 0.86))
		else:
			draw_string(ThemeDB.fallback_font, Vector2(330.0, 152.0), _mistake_feedback, HORIZONTAL_ALIGNMENT_CENTER, 620.0, 19, Color(0.97, 0.94, 0.86))
	elif _mistake_phase == "rescue":
		_draw_act_five_scaffold()
		for person in range(3):
			var px := 222.0 + float(person) * 128.0
			_draw_act_five_civilian(Vector2(px, 578.0), person, person < _branch_rescue_count)
		_draw_spider_person(Vector2(_branch_player_x, 578.0), 1.0, false, false, _act_five_hero_moving, false, _act_five_hero_facing)
		if _branch_feedback_timer > 0.0:
			draw_string(ThemeDB.fallback_font, Vector2(270.0, 188.0), _branch_feedback, HORIZONTAL_ALIGNMENT_CENTER, 740.0, 18, Color(0.88, 0.97, 1.0))
		draw_string(ThemeDB.fallback_font, Vector2(800.0, 520.0), "СПАСАТЕЛИ УЖЕ В ПУТИ", HORIZONTAL_ALIGNMENT_CENTER, 300.0, 13, Color(0.90, 0.84, 0.68))
	elif _mistake_phase == "chase":
		_draw_shocker_person(Vector2(1020.0, 578.0), 0.96, _branch_pulse_timer > 0.0, false)
		_draw_spider_person(Vector2(_branch_player_x, 578.0), 1.0, false, false, _act_five_hero_moving, false, _act_five_hero_facing)
		for index in range(2):
			draw_circle(Vector2(1120.0 - float(index) * 34.0, 150.0), 10.0, Color(0.5, 0.94, 1.0, 0.9) if index < _branch_shocker_dodges else Color(0.24, 0.36, 0.42, 0.9))
		for hit in range(3):
			draw_circle(Vector2(1120.0 - float(hit) * 34.0, 182.0), 7.0, Color(1.0, 0.76, 0.24, 0.9) if hit < _branch_shocker_hits else Color(0.32, 0.30, 0.20, 0.9))
		if _branch_pulse_timer > 0.0:
			var wave_x := lerpf(1020.0, _branch_player_x, 1.0 - clampf(_branch_pulse_timer / 0.78, 0.0, 1.0))
			draw_line(Vector2(wave_x + 60.0, 560.0), Vector2(wave_x, 560.0), Color(0.5, 0.94, 1.0, 0.62), 9.0)
			draw_arc(Vector2(wave_x, 560.0), 34.0 + sin(_clock * 28.0) * 4.0, 0.0, TAU, 28, Color(0.86, 0.99, 1.0, 0.9), 4.0)
		if _branch_feedback_timer > 0.0:
			draw_string(ThemeDB.fallback_font, Vector2(270.0, 188.0), _branch_feedback, HORIZONTAL_ALIGNMENT_CENTER, 740.0, 18, Color(0.88, 0.97, 1.0))
	_draw_act_five_frame("АКТ V  •  ВЫБОР ПИТЕРА")


func _draw_act_five_preparation() -> void:
	_draw_act_five_city_night(0.72)
	for tower in range(5):
		var tx := 180.0 + float(tower) * 240.0
		draw_line(Vector2(tx, 230.0), Vector2(tx - 40.0, 536.0), Color(0.12, 0.16, 0.22), 6.0)
		draw_line(Vector2(tx, 230.0), Vector2(tx + 40.0, 536.0), Color(0.12, 0.16, 0.22), 6.0)
		draw_line(Vector2(tx - 40.0, 330.0), Vector2(tx + 40.0, 330.0), Color(0.20, 0.24, 0.30), 4.0)
		if tower < 4:
			draw_line(Vector2(tx + 40.0, 330.0), Vector2(tx + 200.0, 334.0), Color(0.12, 0.18, 0.25), 2.0)
	_draw_spider_person(Vector2(360.0, 578.0), 1.0, false, false, false, false)
	_draw_harry(Vector2(660.0, 578.0), 1.0)
	draw_rect(Rect2(300.0, 120.0, 500.0, 66.0), Color(0.012, 0.024, 0.048, 0.88))
	draw_rect(Rect2(300.0, 120.0, 500.0, 66.0), Color(0.98, 0.72, 0.24, 0.62), false, 2.0)
	draw_string(ThemeDB.fallback_font, Vector2(324.0, 162.0), "ЦЕЛЬ: ПОДСТАНЦИЯ 9  /  ВЕСТ-САЙД", HORIZONTAL_ALIGNMENT_LEFT, 460.0, 19, Color(0.96, 0.88, 0.66))
	for i in range(7):
		var px := 250.0 + float(i) * 130.0
		draw_line(Vector2(px, 300.0), Vector2(px + 20.0, 330.0), Color(0.5, 0.94, 1.0, 0.35 + 0.25 * sin(_clock * 3.0 + float(i))), 3.0)
	_draw_act_five_frame("АКТ V  •  ПОДГОТОВКА")


func _draw_act_five_gate() -> void:
	_draw_act_five_city_night(0.78)
	for tower in range(5):
		var tx := 180.0 + float(tower) * 240.0
		draw_line(Vector2(tx, 200.0), Vector2(tx - 40.0, 578.0), Color(0.16, 0.18, 0.24), 6.0)
		draw_line(Vector2(tx, 200.0), Vector2(tx + 40.0, 578.0), Color(0.16, 0.18, 0.24), 6.0)
		draw_line(Vector2(tx - 40.0, 330.0), Vector2(tx + 40.0, 330.0), Color(0.20, 0.22, 0.28), 4.0)
		for arc in range(2):
			var pulse_phase := fposmod(_clock * 2.2 + float(tower) * 0.7 + float(arc) * 0.4, 3.0)
			if pulse_phase < 0.4:
				draw_polyline(PackedVector2Array([Vector2(tx - 30.0, 240.0), Vector2(tx - 6.0, 262.0), Vector2(tx + 8.0, 246.0), Vector2(tx + 30.0, 272.0)]), Color(0.82, 0.99, 1.0, 0.8 * (1.0 - pulse_phase / 0.4)), 3.0)
	_draw_shocker_person(Vector2(860.0, 578.0), 1.0, true, false)
	_draw_spider_person(Vector2(420.0, 578.0), 1.0, false, false, false, false)
	draw_rect(Rect2(390.0, 104.0, 500.0, 54.0), Color(0.06, 0.03, 0.02, 0.9))
	draw_rect(Rect2(390.0, 104.0, 500.0, 54.0), Color(1.0, 0.30, 0.20, 0.7), false, 2.0)
	draw_string(ThemeDB.fallback_font, Vector2(414.0, 139.0), "SUBSTATION 9  /  OVERLOAD", HORIZONTAL_ALIGNMENT_LEFT, 460.0, 20, Color(1.0, 0.74, 0.56))
	_draw_act_five_frame("АКТ V  •  ФИНАЛЬНАЯ БИТВА")


func _draw_act_five_after_boss() -> void:
	_draw_act_five_city_night(0.91)
	for tower in range(5):
		var tx := 180.0 + float(tower) * 240.0
		draw_line(Vector2(tx, 200.0), Vector2(tx - 40.0, 538.0), Color(0.12, 0.14, 0.19), 6.0)
		draw_line(Vector2(tx, 200.0), Vector2(tx + 40.0, 538.0), Color(0.12, 0.14, 0.19), 6.0)
	_draw_shocker_person(Vector2(820.0, 578.0), 1.0, false, true)
	_draw_spider_person(Vector2(440.0, 578.0), 1.0, false, false, false, false)
	for spark in range(6):
		var sx := 800.0 + sin(_clock * 7.0 + float(spark) * 1.3) * 46.0
		var sy := 540.0 + cos(_clock * 5.0 + float(spark) * 0.9) * 16.0
		draw_line(Vector2(820.0, 560.0), Vector2(sx, sy), Color(0.82, 0.99, 1.0, 0.5), 2.0)
	draw_string(ThemeDB.fallback_font, Vector2(330.0, 160.0), "ПОДСТАНЦИЯ 9  /  СЕТЬ СТАБИЛЬНА", HORIZONTAL_ALIGNMENT_CENTER, 620.0, 20, Color(0.82, 0.96, 1.0))
	_draw_act_five_frame("АКТ V  •  ПОСЛЕДСТВИЯ")


func _draw_act_five_epilogue() -> void:
	_draw_act_five_city_night(0.98)
	_draw_spider_person(Vector2(420.0, 578.0), 1.0, false, false, false, false)
	_draw_harry(Vector2(700.0, 578.0), 1.0)
	draw_rect(Rect2(860.0, 150.0, 330.0, 300.0), Color(0.90, 0.88, 0.80))
	draw_rect(Rect2(860.0, 150.0, 330.0, 300.0), Color(0.08, 0.07, 0.06), false, 4.0)
	draw_rect(Rect2(872.0, 162.0, 306.0, 34.0), Color(0.72, 0.12, 0.12))
	draw_string(ThemeDB.fallback_font, Vector2(886.0, 187.0), "DAILY BUGLE", HORIZONTAL_ALIGNMENT_LEFT, 280.0, 22, Color(0.98, 0.95, 0.88))
	draw_string(ThemeDB.fallback_font, Vector2(880.0, 240.0), "ЧЕЛОВЕК-ПАУК", HORIZONTAL_ALIGNMENT_LEFT, 300.0, 21, Color(0.10, 0.09, 0.08))
	draw_string(ThemeDB.fallback_font, Vector2(880.0, 268.0), "СПАСАЕТ КВАРТАЛ —", HORIZONTAL_ALIGNMENT_LEFT, 300.0, 21, Color(0.10, 0.09, 0.08))
	draw_string(ThemeDB.fallback_font, Vector2(880.0, 296.0), "НО КТО ЗАПЛАТИТ", HORIZONTAL_ALIGNMENT_LEFT, 300.0, 21, Color(0.10, 0.09, 0.08))
	draw_string(ThemeDB.fallback_font, Vector2(880.0, 324.0), "ЗА РЕМОНТ?", HORIZONTAL_ALIGNMENT_LEFT, 300.0, 21, Color(0.10, 0.09, 0.08))
	for line in range(5):
		draw_line(Vector2(880.0, 352.0 + float(line) * 16.0), Vector2(1170.0 - float(line % 2) * 40.0, 352.0 + float(line) * 16.0), Color(0.22, 0.20, 0.18, 0.6), 3.0)
	draw_string(ThemeDB.fallback_font, Vector2(96.0, 676.0), "«ПОЧТИ НЕ ЗАМЕТИЛИ» — ЭТО ТОЖЕ ПОБЕДА.", HORIZONTAL_ALIGNMENT_LEFT, 620.0, 19, Color(0.98, 0.92, 0.78))
	_draw_act_five_frame("АКТ V  •  ЭПИЛОГ")


func _draw_act_five_card() -> void:
	draw_rect(Rect2(0.0, 0.0, 1280.0, 720.0), Color(0.006, 0.008, 0.018))
	_draw_act_five_city_night(0.35)
	draw_rect(Rect2(0.0, 0.0, 1280.0, 720.0), Color(0.004, 0.008, 0.020, 0.62))
	_draw_halftone(Rect2(165.0, 86.0, 950.0, 570.0), Color(0.98, 0.86, 0.55, 0.06), 16.0, 1.0)
	_draw_shocker_person(Vector2(1000.0, 600.0), 1.25, false, true)
	draw_rect(Rect2(0.0, 0.0, 720.0, 720.0), Color(0.004, 0.006, 0.016, 0.72))
	draw_string(ThemeDB.fallback_font, Vector2(96.0, 338.0), "АКТ V", HORIZONTAL_ALIGNMENT_LEFT, 510.0, 90, Color(0.92, 0.94, 0.97))
	draw_string(ThemeDB.fallback_font, Vector2(110.0, 410.0), "ЦЕНА ГЕРОЙСТВА", HORIZONTAL_ALIGNMENT_LEFT, 560.0, 52, Color(0.98, 0.76, 0.28))
	draw_string(ThemeDB.fallback_font, Vector2(116.0, 466.0), "ЧТО ЗНАЧИТ БЫТЬ ГЕРОЕМ?", HORIZONTAL_ALIGNMENT_LEFT, 560.0, 19, Color(0.76, 0.82, 0.90))
