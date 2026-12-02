class_name Translations
extends RefCounted
## The game's languages. The text in the code and in data/ is English and is the key; the other
## languages have a table here, made into a Godot Translation at start (install). Bulgarian is the
## game's first language; English is the second.
## To add a language: a table like BG, an entry in LANGUAGES, and the table in TABLES.
## "най‑голямото" and "най‑малкото" are written with a non-breaking hyphen (U+2011), so a line never breaks
## inside them.

const DEFAULT := "bg"
## [code, name in that language], in the order Settings lists them.
const LANGUAGES := [["bg", "Български"], ["en", "English"]]

const BG := {
	# the menus
	"Mythos Academy": "Академия Митос",
	"Learn and play with the heroes of myth": "Учи и играй с героите на митовете",
	"Play": "Играй",
	"Settings": "Настройки",
	"Quit": "Изход",
	"Music": "Музика",
	"Sounds": "Звуци",
	"Read aloud": "Четене на глас",
	"Full screen": "Цял екран",
	"Language": "Език",
	"Done": "Готово",
	"Back": "Назад",
	"Choose a land to explore": "Избери земя, която да разгледаш",
	"Grade %d": "%d клас",
	"Grade %d · soon": "%d клас · скоро",
	"%s opens in Grade %d. Coming soon!": "%s се отваря в %d клас. Очаквайте скоро!",
	"Grade %d · Choose a place to learn": "%d клас · Избери къде да учиш",
	"Coming soon": "Очаквайте скоро",
	"Coming later": "Очаквайте по-късно",
	"%s is coming soon!": "„%s“ идва скоро!",
	# the mythologies (data/mythologies.json)
	"Ancient Greece": "Древна Гърция",
	"Ancient Egypt": "Древен Египет",
	"The Norse Lands": "Северните земи",
	"Mesopotamia": "Месопотамия",
	"Ancient India": "Древна Индия",
	"Ancient China": "Древен Китай",
	# Ancient Greece (data/realms/greek.json)
	"Glaux, the little owl of Athena": "Глаукс, малката сова на Атина",
	"Arithmetic": "Математика",
	"Geometry": "Геометрия",
	"Geography": "География",
	"The Agora of Numbers": "Агората на числата",
	"The market of Athens": "Пазарът на Атина",
	"The Temple Builders": "Строителите на храмове",
	"Olympia": "Олимпия",
	"The Islands of Odysseus": "Островите на Одисей",
	"The Aegean Sea": "Егейско море",
	"The Grove of the Muses": "Горичката на музите",
	"Mount Helicon": "Планината Хеликон",
	"Zeus' Thunderbolts": "Мълниите на Зевс",
	"Comparing numbers: the biggest and the smallest": "Сравняване на числа: най‑голямото и най‑малкото",
	"Help Zeus strike the cloud with the biggest number, or the smallest!":
		"Помогни на Зевс да удари облака с най‑голямото или с най‑малкото число!",
	"Olive Harvest": "Беритба на маслини",
	"Counting, adding and taking away within 20": "Броене, събиране и изваждане до 20",
	"Fill Athena's baskets with exactly the right number of olives.":
		"Напълни кошниците на Атина с точно толкова маслини, колкото трябва.",
	"Temple Builder": "Строителят на храма",
	"Naming and matching flat shapes": "Разпознаване на геометрични фигури",
	"Help the builders finish a temple with the right shaped stones.":
		"Помогни на строителите да довършат храма с камъни с точната форма.",
	"Odysseus' Voyage": "Пътешествието на Одисей",
	"Left, right, up and down; land and sea": "Ляво, дясно, горе и долу; суша и море",
	"Steer Odysseus' ship home, one direction at a time.":
		"Насочвай кораба на Одисей към дома, посока по посока.",
	"The Muses' Letters": "Буквите на музите",
	"Letter sounds and first letters of words": "Звуковете на буквите и първата буква на думите",
	"The Muses lost their letters: find the letter each picture starts with.":
		"Музите изгубиха буквите си: намери с коя буква започва всяка картинка.",
	# Zeus' Thunderbolts
	"Zeus needs your help! Find the BIGGEST number!": "Зевс има нужда от теб! Намери НАЙ-ГОЛЯМОТО число!",
	"Find the BIGGEST number!": "Намери НАЙ-ГОЛЯМОТО число!",
	"Now find the SMALLEST number!": "Сега намери НАЙ-МАЛКОТО число!",
	"Hit the BIGGEST number!": "Удари НАЙ-ГОЛЯМОТО число!",
	"Hit the SMALLEST number!": "Удари НАЙ-МАЛКОТО число!",
	"Almost! Look for the biggest number.": "Почти! Търси най‑голямото число.",
	"Almost! Look for the smallest number.": "Почти! Търси най‑малкото число.",
	"Great!": "Браво!",
	"Well done!": "Много добре!",
	"Yes, that's it!": "Да, точно така!",
	"Super!": "Супер!",
	"Brilliant!": "Чудесно!",
	"You got it!": "Позна!",
	"%d thunderbolts! You are amazing!": "%d мълнии! Страхотно се справяш!",
	"Choose a game and how long to play": "Избери игра и колко време да играеш",
	"Numbers": "Числа",
	"A sum in one cloud": "Сметка в един облак",
	"Sums in both clouds": "Сметки в двата облака",
	"Work out the clouds! Find the BIGGEST number!": "Пресметни облаците! Намери НАЙ-ГОЛЯМОТО число!",
	"%s makes %d.": "%s прави %d.",
	"First work out %s!": "Първо пресметни %s!",
	"1 minute": "1 минута",
	"2 minutes": "2 минути",
	"3 minutes": "3 минути",
	"Best: %d": "Рекорд: %d",
	"Time's up!": "Времето изтече!",
	"Score: %d": "Точки: %d",
	"New best!": "Нов рекорд!",
	"Play again": "Играй отново",
	"Change game": "Друга игра",
	# Olive Harvest
	"Choose a level": "Избери ниво",
	"Count the olives": "Преброй маслините",
	"Find the basket": "Намери кошницата",
	"Add the olives": "Събери маслините",
	"The hungry goat": "Гладната коза",
	"Up to 20": "До 20",
	"one olive": "една маслина",
	"%d olives": "%d маслини",
	"%s, please!": "%s, моля!",
	"Which basket has %s?": "В коя кошница има %s?",
	"%s and %d more. How many altogether?": "%s и още %d. Колко са общо?",
	"There are %s in the basket.": "В кошницата има %s.",
	"The goat ate %d. How many are left?": "Козата изяде %d. Колко останаха?",
	"Ten olives": "10 маслини",
	"Here is a coin.": "Ето ти монета.",
	"Let's count together!": "Да преброим заедно!",
	"The basket is empty.": "Кошницата е празна.",
	"We have %d. The merchant wants %d.": "Имаме %d. Търговецът иска %d.",
	"This basket has %s.": "В тази кошница има %s.",
	"That makes %d.": "Общо са %d.",
	"%d are left.": "Останаха %d.",
	"All the baskets are full!": "Всички кошници са пълни!",
	"Next level": "Следващо ниво",
	# Demeter's Harvest
	"Demeter's Harvest": "Реколтата на Деметра",
	"Adding and taking away within 20; the equal sign": "Събиране и изваждане до 20; знакът „равно“",
	"Find the number that balances Demeter's harvest scale.":
		"Намери числото, което уравновесява везните на Деметра.",
	"Adding": "Събиране",
	"Taking away": "Изваждане",
	"The missing number": "Липсващото число",
	"Both sides equal": "Равни страни",
	"Which number balances the scale?": "Кое число ще уравновеси везните?",
	"plus": "плюс",
	"minus": "минус",
	"equals": "е равно на",
	"how many": "колко",
	"%d is too big. Try a smaller number.": "%d е твърде голямо. Опитай с по-малко число.",
	"%d is too small. Try a bigger number.": "%d е твърде малко. Опитай с по-голямо число.",
	"We need %d more.": "Трябват ни още %d.",
	"We take away %d.": "Махаме %d.",
	"Now it balances!": "Сега везните са равни!",
	"Here are wheat and grapes, if you want to count.": "Ето жито и грозде, ако искаш да преброиш.",
	"The harvest is ready!": "Реколтата е готова!",
	# Aeolus' Balloons
	"Aeolus' Balloons": "Балоните на Еол",
	"Putting numbers in order, from smallest to biggest and back": "Подреждане на числа: от най‑малкото към най‑голямото и обратно",
	"Swap neighbouring balloons to line them up in order.": "Разменяй съседни балони, за да ги наредиш.",
	"Five balloons": "Пет балона",
	"Eight balloons": "Осем балона",
	"Biggest first": "Първо най‑големият",
	"From the smallest to the biggest": "От най‑малкия до най‑големия",
	"From the biggest to the smallest": "От най‑големия до най‑малкия",
	"Swap two neighbouring balloons to put them in order.": "Разменяй съседни балони, за да ги наредиш.",
	"These two are in the wrong order. Swap them!": "Тези двата са в грешен ред. Размени ги!",
	"All the balloons are in order!": "Всички балони са наредени!",
	"Swaps: %d": "Размени: %d",
	"Undo": "Върни",
	"Hint": "Подсказка",
	"Restart": "Отначало",
	# Hercules' Leaps
	"Hercules' Leaps": "Скоковете на Херкулес",
	"Adding and taking away: finding the sign and the number": "Събиране и изваждане: намиране на знака и числото",
	"Choose + or − and a number to help Hercules leap across the chasm.": "Избери + или − и число, за да прескочи Херкулес пропастта.",
	"Up to 5": "До 5",
	"Up to 10": "До 10",
	"From 10 to 20": "От 10 до 20",
	"Choose + or −, then a number, to take Hercules to %d.": "Избери + или −, а после число, за да стигне Херкулес до %d.",
	"Now choose + or −.": "Сега избери + или −.",
	"Now to %d.": "Сега до %d.",
	"%d is bigger than %d, so we add.": "%d е по-голямо от %d, затова събираме.",
	"%d is smaller than %d, so we take away.": "%d е по-малко от %d, затова изваждаме.",
	"We need %d.": "Трябва ни %d.",
	"Hercules crossed every chasm!": "Херкулес прескочи всички пропасти!",
	# The Minotaur's Labyrinth
	"The Minotaur's Labyrinth": "Лабиринтът на Минотавъра",
	"The missing number: adding and taking away within 20": "Липсващото число: събиране и изваждане до 20",
	"Lead Theseus through the labyrinth to the lonely Minotaur: every door opens with the missing number.":
		"Преведи Тезей през лабиринта до самотния Минотавър: всяка врата се отваря с липсващото число.",
	"Adding up to 10": "Събиране до 10",
	"Adding and taking away up to 10": "Събиране и изваждане до 10",
	"The great labyrinth, up to 20": "Големият лабиринт, до 20",
	"Help Theseus find the Minotaur! Each door opens with the missing number.":
		"Помогни на Тезей да намери Минотавъра! Всяка врата се отваря с липсващото число.",
	"Which number is missing?": "Кое число липсва?",
	"A dead end! Follow the thread back.": "Задънена улица! Върни се по нишката.",
	"You found the Minotaur! Now he has a friend.": "Намери Минотавъра! Сега той си има приятел.",
	"Theseus found the Minotaur!": "Тезей намери Минотавъра!",
	# Amphion's Lyre
	"Amphion's Lyre": "Лирата на Амфион",
	"Number pyramids: adding and taking away within 20": "Числови пирамиди: събиране и изваждане до 20",
	"Amphion's music lifts the stones: find each stone's number and build the towers of Thebes.":
		"Музиката на Амфион издига камъните: намери числото на всеки камък и построй кулите на Тива.",
	"Tower": "Кула",
	"Sign": "Знак",
	"Shape": "Вид",
	"Small": "Малка",
	"Tall": "Висока",
	"up to 10": "до 10",
	"up to 20": "до 20",
	"fewer numbers": "по-малко числа",
	"+ Adding": "+ Събиране",
	"− Taking away": "− Изваждане",
	"+ and −": "+ и −",
	"Standing": "Изправена",
	"Upside down": "Обърната",
	"Both": "И двете",
	"Each stone is the two stones under it added together.": "Всеки камък е сборът от двата камъка под него.",
	"Each stone is the two stones above it added together.": "Всеки камък е сборът от двата камъка над него.",
	"Each stone is the left stone under it minus the right one.": "Всеки камък е левият камък под него минус десния.",
	"Each stone is the left stone above it minus the right one.": "Всеки камък е левият камък над него минус десния.",
	"Tap an empty stone, then its number!": "Докосни празен камък, а после числото му!",
	"Add the two stones above it.": "Събери двата камъка над него.",
	"Take the right stone away from the left one.": "Извади десния камък от левия.",
	"Not this one yet. Start with a stone next to numbers you know!": "Още не този. Започни с камък до числа, които знаеш!",
	"Which number goes here?": "Кое число е тук?",
	"First tap an empty stone.": "Първо докосни празен камък.",
	"Add the two stones under it.": "Събери двата камъка под него.",
	"The tower is built!": "Кулата е построена!",
	"Now the next tower!": "Сега следващата кула!",
	"The walls of Thebes are finished!": "Стените на Тива са готови!",
	# The Muses' Words
	"The Muses' Words": "Думите на музите",
	"Reading simple words": "Четене на прости думи",
	"Read the word and find its picture, or find the word for the picture.":
		"Прочети думата и намери картинката ѝ или намери думата за картинката.",
	"Find the word": "Намери думата",
	"Find the picture": "Намери картинката",
	"Which word is it?": "Коя е думата?",
	"Which picture is it?": "Коя е картинката?",
	"That says \"%s\".": "Тук пише „%s“.",
	"That is \"%s\". Read the word again!": "Това е „%s“. Прочети думата отново!",
	# The Mosaic of Words
	"The Mosaic of Words": "Мозайката на думите",
	"Finding and reading hidden words": "Търсене и четене на скрити думи",
	"Find the words from Clio's basket hidden among the letters, and uncover the mosaic.":
		"Намери скритите сред буквите думи от кошницата на Клио и открий мозайката.",
	"Size": "Големина",
	"Direction": "Посока",
	"Across": "Водоравно",
	"Across and down": "Водоравно и отвесно",
	"Letters": "Букви",
	"The first 10 letters": "Първите 10 букви",
	"The first 20 letters": "Първите 20 букви",
	"All the letters": "Всички букви",
	"Best": "Рекорд",
	"Find the words from the basket in the mosaic!": "Намери в мозайката думите от кошницата!",
	"Almost! The word is longer.": "Почти! Думата е по-дълга.",
	"That is not one of the words. Look again!": "Това не е от думите в кошницата. Потърси пак!",
	"You have found that one already!": "Тази дума вече я намери!",
	"Look! The word \"%s\" starts here.": "Виж! Думата „%s“ започва оттук.",
	"You found all the words!": "Намери всички думи!",
	"Look! It is %s!": "Виж! Това е %s!",
	"Look at the whole mosaic!": "Виж цялата мозайка!",
	"The mosaic is finished!": "Мозайката е готова!",
	"Pegasus, the winged horse": "Пегас, крилатият кон",
	"the owl of Athena": "совата на Атина",
	"the dolphin of Poseidon": "делфинът на Посейдон",
	"the lyre of Apollo": "лирата на Аполон",
	"the ship Argo": "корабът Арго",
	"Mount Olympus": "връх Олимп",
}

const TABLES := {"bg": BG}


## Makes the tables into Godot translations (once, at start).
static func install() -> void:
	for code: String in TABLES:
		var t := Translation.new()
		t.locale = code
		var table: Dictionary = TABLES[code]
		for key: String in table:
			t.add_message(key, table[key])
		TranslationServer.add_translation(t)


static func has_language(code: String) -> bool:
	for entry in LANGUAGES:
		if entry[0] == code:
			return true
	return false
