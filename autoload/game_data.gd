extends Node

const FREE_CHARS: Array[String] = ["itadori", "nobara", "megumi", "mai"]

# Группы форм: переключение между версиями, общие победы за навыки
const VARIANT_GROUPS: Dictionary = {
	"itadori": ["itadori", "itadori_modulo"],
	"gojo": ["gojo_student", "gojo"],
	"sukuna": ["sukuna", "heian_sukuna"],
	"geto": ["geto_student", "geto"],
	"maki": ["maki", "maki_awakening"],
	"yuta": ["yuta_student", "yuta"],
	"dagon": ["dagon_weak", "dagon"],
}

const RARITY_RANK: Dictionary = {
	"common": 0,
	"uncommon": 1,
	"rare": 2,
	"epic": 3,
	"legendary": 4,
	"mythic": 5,
}

const EVENT_HIGURUMA := {
	"id": "higuruma_event",
	"name": "⚖ Суд присяжных",
	"desc": "Докажите силу в дуэлях: 12 засчитанных побед против редких и сильнее персонажей. Каждая победа квеста требует серию из 3 дуэлей подряд. Поражение сбрасывает серию. Рейды не считаются.",
	"char_id": "higuruma",
	"wins_required": 12,
	"streak_per_point": 3,
	"min_opponent_rarity": "rare",
	"end_year": 2026,
	"end_month": 6,
	"end_day": 22,
	"shop_price_after": 15000,
}

const RARITY_COLORS: Dictionary = {
	"common": Color("#9ca3af"),
	"uncommon": Color("#22c55e"),
	"rare": Color("#3b82f6"),
	"epic": Color("#a855f7"),
	"legendary": Color("#f59e0b"),
	"mythic": Color("#ef4444"),
}

var CHARACTERS: Dictionary = {
	"itadori": _c("itadori", "Юдзи Итадори", 0, "common", 120, 80, 14, 10,
		"Физическая мощь и Чёрная Вспышка.",
		[
			_s("divergent_fist", "Расходящийся Удар", 15, 22, 1),
			_s("manji_kick", "Удар Мандзи", 20, 28, 3),
			_s("black_flash", "Чёрная Вспышка", 35, 45, 7, "", true),
			_s("divergent_storm", "Шторм Ударов", 50, 60, 15),
		], "itadori"),
	"nobara": _c("nobara", "Нобара Кугисаки", 0, "common", 100, 90, 13, 8,
		"Техника молота и гвоздей.",
		[
			_s("hairpin", "Заколка", 12, 18, 1),
			_s("resonance", "Резонанс", 25, 32, 3, "curse", false, 2),
			_s("straw_doll", "Кукла из Соломы", 40, 48, 7),
			_s("hairpin_rain", "Дождь Гвоздей", 55, 65, 15),
		]),
	"megumi": _c("megumi", "Мегуми Фушигуро", 0, "common", 105, 100, 12, 11,
		"Теневая техника — призыв шикигами.",
		[
			_s("divine_dog", "Божественная Собака", 18, 20, 1),
			_s("nue", "Нуэ", 28, 35, 3),
			_s("chimera_shadow", "Химера Теней", 45, 55, 7),
			_s("mahoraga", "Махорага", 60, 70, 10),
		]),
	"mai": _c("mai", "Маи Дзэнин", 0, "common", 95, 85, 15, 7,
		"Конструкционная техника. Револьвер.",
		[
			_s("revolver_shot", "Выстрел", 10, 20, 1),
			_s("reload_rush", "Быстрая Перезарядка", 20, 30, 3),
			_s("split_soul", "Разделение Души", 35, 42, 7),
			_s("bullet_hell", "Град Пуль", 50, 58, 15),
		]),
	"panda": _c("panda", "Панда", 500, "uncommon", 140, 70, 16, 14,
		"Мутант-проклятие. Невероятная выносливость.",
		[
			_s("drumming", "Барабанный Удар", 15, 22, 1),
			_s("gorilla_mode", "Режим Гориллы", 30, 38, 3),
			_s("triceratops", "Трицератопс", 45, 52, 7),
			_s("unblockable", "Непробиваемый", 55, 65, 15),
		]),
	"momo": _c("momo", "Момо Нисимия", 500, "uncommon", 90, 95, 11, 9,
		"Техника метлы. Воздушные атаки.",
		[
			_s("broom_dash", "Рывок на Метле", 12, 16, 1),
			_s("wind_gust", "Порыв Ветра", 22, 28, 3),
			_s("aerial_strike", "Воздушный Удар", 35, 42, 7),
			_s("storm_sweep", "Штормовая Метла", 48, 55, 15),
		]),
	"miwa": _c("miwa", "Мива Касуми", 500, "uncommon", 88, 80, 10, 10,
		"Новичок с мечом.",
		[
			_s("sword_slash", "Рубящий Удар", 10, 18, 1),
			_s("new_shadow", "Новая Тень", 20, 26, 3),
			_s("simple_domain", "Простой Домен", 30, 0, 5, "block_domain"),
			_s("honest_strike", "Честный Удар", 40, 48, 10),
		]),
	"inumaki": _c("inumaki", "Тогэ Инумаки", 1000, "uncommon", 95, 110, 10, 9,
		"Ограниченная речь. Каждое слово — приказ.",
		[
			_s("stop", "«Стой»", 15, 0, 1, "stun"),
			_s("blast", "«Взрыв»", 25, 35, 3),
			_s("sleep", "«Спи»", 35, 0, 5, "sleep"),
			_s("die", "«Умри»", 70, 80, 15),
		]),
	"kamo": _c("kamo", "Камо Норитоси", 1000, "uncommon", 100, 100, 12, 10,
		"Техника крови.",
		[
			_s("blood_edge", "Кровавый Клинок", 15, 22, 1, "curse", false, 2),
			_s("flowing_red", "Текущая Красная", 25, 32, 3, "poison", false, 2),
			_s("piercing_blood", "Пронзающая Кровь", 40, 48, 7),
			_s("supernova", "Сверхновая", 55, 62, 15),
		]),
	"maki": _c("maki", "Маки Зенин", 1500, "rare", 115, 50, 18, 12,
		"Нулевой запас CE. Чистая сила.",
		[
			_s("polearm_slash", "Удар Алебарды", 5, 24, 1),
			_s("heavenly_restriction", "Небесное Ограничение", 10, 35, 3),
			_s("playful_cloud", "Игривое Облако", 15, 45, 7),
			_s("zenin_rampage", "Ярость Зенин", 25, 65, 15),
		], "maki"),
	"todo": _c("todo", "Тодо Аой", 1500, "rare", 130, 85, 17, 13,
		"Боевой гений. Буги-Вуги.",
		[
			_s("divergent_strike", "Расходящийся Удар", 15, 25, 1),
			_s("boogie_woogie", "Буги-Вуги", 25, 0, 3, "swap_def"),
			_s("black_flash_todo", "Чёрная Вспышка", 35, 50, 7, "", true),
			_s("brotherhood", "Братство", 50, 70, 15),
		]),
	"kirara": _c("kirara", "Хоси Кирара", 2500, "rare", 92, 95, 11, 10,
		"Техника «Рождённая Звезда».",
		[
			_s("star_rush", "Звёздный Рывок", 15, 20, 1),
			_s("satellite", "Спутник", 25, 30, 3),
			_s("crashing_star", "Падающая Звезда", 40, 48, 7),
			_s("constellation", "Созвездие", 55, 62, 15),
		]),
	"meimei": _c("meimei", "Мэй Мэй", 2500, "rare", 100, 90, 14, 9,
		"Охотница на проклятия. Вороны.",
		[
			_s("crow_strike", "Удар Ворона", 12, 18, 1),
			_s("bird_strike", "Птичий Удар", 25, 35, 3),
			_s("ui_ui", "Уи Уи", 40, 50, 7),
			_s("maximum_crow", "Максимум: Вороны", 55, 68, 15),
		]),
	"yuki": _c("yuki", "Юки Цукумо", 3500, "rare", 110, 120, 15, 11,
		"Особый класс. Звёздная масса.",
		[
			_s("star_energy", "Звёздная Энергия", 18, 24, 1),
			_s("garuda", "Гаруда", 30, 38, 3),
			_s("massive_star", "Массивная Звезда", 45, 55, 7),
			_s("horizon", "Горизонт", 65, 75, 15),
		]),
	"naobito": _c("naobito", "Наобито Дзэнин", 3500, "rare", 105, 100, 16, 10,
		"Техника проекции. Скорость.",
		[
			_s("frame_attack", "Атака Кадра", 15, 22, 1),
			_s("24_frames", "24 Кадра", 28, 38, 3),
			_s("idle_transfiguration", "Превращение Покоя", 42, 50, 7),
			_s("projection_sect", "Секрет Проекции", 58, 68, 15),
		]),
	"nanami": _c("nanami", "Нанами Кенто", 5000, "epic", 115, 95, 16, 12,
		"Соотношение 7:3.",
		[
			_s("ratio_7_3", "Соотношение 7:3", 18, 28, 1),
			_s("collapse", "Коллапс", 28, 38, 3),
			_s("overtime", "Сверхурочные", 40, 52, 7),
			_s("ratio_max", "Максимум 7:3", 55, 70, 15),
		]),
	"angelo": _c("angelo", "Анджело", 5000, "epic", 108, 105, 14, 11,
		"Техника «Время Пузыря».",
		[
			_s("bubble", "Пузырь", 15, 18, 1),
			_s("time_cell", "Клетка Времени", 28, 0, 3, "slow"),
			_s("bubble_burst", "Взрыв Пузыря", 38, 48, 7),
			_s("eternal_bubble", "Вечный Пузырь", 60, 72, 15),
		]),
	"geto": _c("geto", "Гето Сугуру", 0, "epic", 110, 130, 14, 11,
		"Манипуляция проклятиями.",
		[
			_s("curse_summon", "Призыв Проклятия", 18, 22, 1),
			_s("uzumaki", "Узумаки", 35, 45, 3),
			_s("max_uzumaki", "Максимум: Узумаки", 50, 60, 7),
			_s("curse_manipulation", "Манипуляция", 65, 75, 15),
		], "geto", "", false, 20000),
	"yaga": _c("yaga", "Яга Масамити", 10000, "epic", 120, 100, 13, 14,
		"Директор. Техника кукол.",
		[
			_s("puppet_strike", "Удар Куклы", 15, 20, 1),
			_s("soul_stitch", "Сшивание Душ", 28, 35, 3),
			_s("independent", "Независимая Кукла", 42, 52, 7),
			_s("ultimate_puppet", "Идеальная Кукла", 58, 68, 15),
		]),
	"takaba": _c("takaba", "Такаба Фумихико", 10000, "epic", 105, 110, 12, 10,
		"Комедиант. Реальность подчиняется шуткам.",
		[
			_s("joke_punch", "Шуточный Удар", 12, 18, 1),
			_s("laugh_it_off", "Смех Сквозь Слёзы", 25, 0, 3, "heal_self", 30),
			_s("comedy_domain", "Домен Комедии", 45, 55, 7),
			_s("punchline", "Кульминация", 60, 72, 15),
		]),
	"kenjaku": _c("kenjaku", "Кэндзяку", 20000, "legendary", 125, 140, 16, 13,
		"Древний проклятый мозг.",
		[
			_s("reverse_ce", "Обратная CE", 20, 25, 1),
			_s("gravity", "Гравитация", 35, 42, 3),
			_s("domain_expansion", "Расширение Домена", 55, 65, 7),
			_s("brain_swap", "Пересадка", 70, 80, 15),
		]),
	"hakari": _c("hakari", "Хакари Киндзи", 45000, "legendary", 115, 150, 15, 11,
		"Техника «Частная Чистая Земля».",
		[
			_s("door_gamble", "Дверь Удачи", 20, 20, 1, "gamble_door"),
			_s("jackpot", "Джекпот", 40, 0, 3, "gamble"),
			_s("restless_gambler", "Беспокойный Игрок", 50, 55, 7),
			_s("private_pure_land", "Частная Чистая Земля", 80, 90, 15),
		]),
	"naoya": _c("naoya", "Наоя Дзэнин", 45000, "legendary", 110, 115, 17, 10,
		"Проекция плюс трансформация.",
		[
			_s("sonic_punch", "Звуковой Удар", 18, 26, 1),
			_s("cursed_spirit_form", "Форма Проклятия", 32, 42, 3),
			_s("projection_dance", "Танец Проекции", 48, 58, 7),
			_s("zenin_elite", "Элита Зенин", 65, 78, 15),
		]),
	"toji": _c("toji", "Тодзи Фушигуро", 50000, "legendary", 135, 30, 22, 15,
		"Небесное ограничение. Сильнейший без CE.",
		[
			_s("soul_split", "Разрез Души", 5, 30, 1, "", true),
			_s("heavenly_zero", "Нулевая CE", 10, 42, 3),
			_s("playful_cloud_toji", "Игривое Облако", 15, 55, 7),
			_s("assassin_rush", "Рывок Убийцы", 25, 75, 15),
		]),
	"yuta": _c("yuta", "Юта Оккоцу", 0, "legendary", 125, 160, 17, 13,
		"Копирование и Рика.",
		[
			_s("rika_punch", "Удар Рики", 20, 28, 1),
			_s("copy", "Копирование", 35, 40, 3, "copy"),
			_s("rika_rampage", "Ярость Рики", 50, 60, 7),
			_s("full_manifest", "Полное Проявление", 75, 85, 15),
		], "yuta", "", false, 24000),
	"kashimo": _c("kashimo", "Касимо Хадзимэ", 85000, "legendary", 118, 130, 18, 11,
		"Техника молнии.",
		[
			_s("lightning_strike", "Удар Молнии", 18, 28, 1),
			_s("mythical_beast", "Мифическое Якудза", 35, 45, 3),
			_s("domain_lightning", "Домен: Гром", 55, 65, 7),
			_s("kashimo_ultimate", "Божественный Гром", 70, 82, 15),
		]),
	"gojo": _c("gojo", "Годжо Сатору", 0, "mythic", 130, 200, 20, 16,
		"Шесть Глаз. Безграничный.",
		[
			_s("red", "Красный", 25, 35, 1),
			_s("blue", "Синий", 30, 40, 3),
			_s("hollow_purple", "Полый Фиолетовый", 60, 75, 7, "", true),
			_s("unlimited_void", "Безграничный Пустотный", 100, 100, 15, "", true),
		], "gojo", "", false, 40000),
	"sukuna": _c("sukuna", "Рёмэн Сукуна", 150000, "mythic", 140, 180, 22, 14,
		"Король Проклятий.",
		[
			_s("dismantle", "Расщепление", 20, 32, 1, "", true),
			_s("cleave", "Рассечение", 30, 42, 3),
			_s("flame_arrow", "Огненная Стрела", 50, 60, 7),
			_s("malevolent_shrine", "Злобное Святилище", 90, 95, 15, "", true),
		], "sukuna"),
	"itadori_modulo": _c("itadori_modulo", "Юдзи Итадори: Модуло", 0, "mythic", 155, 130, 22, 15,
		"Слияние с душой Сукуны. Абсолютная физическая мощь.",
		[
			_s("mod_soul_strike", "Удар Души", 20, 35, 1),
			_s("mod_black_flash", "Цепь Чёрных Вспышек", 40, 55, 3, "", true),
			_s("mod_cleave", "Рассечение Модуло", 55, 70, 7, "", true),
			_s("mod_world_slash", "Разрез Мировой Линии", 90, 100, 15, "", true),
		], "itadori", "", false, 22000),
	"gojo_student": _c("gojo_student", "Годжо Студент", 0, "rare", 110, 150, 16, 12,
		"Молодой Годжо. Безграничный на базовом уровне.",
		[
			_s("st_limitless", "Безграничный", 15, 20, 1),
			_s("st_red", "Красный", 25, 32, 3),
			_s("st_blue", "Синий", 30, 38, 7),
			_s("st_simple_domain", "Простой Домен", 45, 0, 10, "block_domain"),
		], "gojo"),
	"heian_sukuna": _c("heian_sukuna", "Хейан Сукуна", 0, "mythic", 155, 200, 25, 16,
		"Полная сила Короля Проклятий из эпохи Хейан.",
		[
			_s("hei_dismantle", "Божественное Расщепление", 25, 40, 1, "", true),
			_s("hei_cleave", "Адаптивное Рассечение", 35, 52, 3, "", true),
			_s("hei_divine_flame", "Божественное Пламя", 60, 75, 7),
			_s("hei_open", "Открытый Святильник", 95, 105, 15, "", true),
		], "sukuna", "", false, 55000),
	"geto_student": _c("geto_student", "Гето Студент", 0, "rare", 100, 110, 12, 10,
		"Молодой Гето. Манипуляция проклятиями в зачатке.",
		[
			_s("gst_curse", "Слабое Проклятие", 15, 18, 1),
			_s("gst_rainbow", "Радужный Дракон", 28, 35, 3),
			_s("gst_hybrid", "Гибридная Техника", 40, 48, 7),
			_s("gst_tornado", "Торнадо Проклятий", 55, 62, 15),
		], "geto"),
	"maki_awakening": _c("maki_awakening", "Маки Зенин: Пробуждение", 0, "legendary", 140, 45, 24, 16,
		"Полное Небесное Ограничение. Сила на уровне Тодзи.",
		[
			_s("awak_slash", "Удар Пробуждения", 8, 32, 1),
			_s("awak_heavenly", "Небесная Ярость", 12, 48, 3),
			_s("awak_cloud", "Игривое Облако+", 18, 60, 7),
			_s("awak_zenin_god", "Бог Зенин", 30, 80, 15),
		], "maki", "", false, 16000),
	"yuta_student": _c("yuta_student", "Юта Студент", 0, "rare", 115, 140, 14, 11,
		"Юта в академии. Рика ещё не полностью проявлена.",
		[
			_s("yst_rika", "Кулак Рики", 18, 24, 1),
			_s("yst_copy", "Копирование", 30, 35, 3, "copy"),
			_s("yst_love", "Чистая Любовь", 45, 50, 7),
			_s("yst_partial", "Частичная Рика", 60, 65, 15),
		], "yuta"),
	"mahito": _c("mahito", "Махито", 6500, "epic", 112, 115, 14, 11,
		"Техника душ. Idle Transfiguration.",
		[
			_s("mahito_touch", "Прикосновение", 15, 22, 1, "curse", false, 2),
			_s("mahito_soul", "Искажение Души", 28, 36, 3, "curse", false, 3),
			_s("mahito_idle", "Праздное Превращение", 42, 50, 7),
			_s("mahito_domain", "Самовыражение", 58, 68, 15),
		]),
	"jogo": _c("jogo", "Дзёго", 6500, "epic", 118, 120, 16, 10,
		"Проклятие огня. Вулканическая мощь.",
		[
			_s("jogo_ember", "Угольная Арахнида", 15, 24, 1, "burn", false, 2),
			_s("jogo_magma", "Магма", 28, 38, 3, "burn", false, 3),
			_s("jogo_eruption", "Извержение", 45, 55, 7, "burn", false, 3),
			_s("jogo_maximum", "Метеор", 60, 72, 15, "burn", false, 4),
		]),
	"hanami": _c("hanami", "Ханами", 6500, "epic", 125, 110, 13, 14,
		"Проклятие природы. Растительный домен.",
		[
			_s("hanami_root", "Корни", 14, 20, 1, "poison", false, 2),
			_s("hanami_spore", "Споры", 26, 32, 3, "poison", false, 3),
			_s("hanami_flower", "Цветение Смерти", 40, 48, 7, "poison", false, 4),
			_s("hanami_domain", "Домен Природы", 55, 65, 15),
		]),
	"dagon_weak": _c("dagon_weak", "Дагон: Слабая Форма", 6000, "rare", 108, 95, 12, 11,
		"Морское проклятие в незрелой форме. Вода и слабый яд.",
		[
			_s("dag_w_splash", "Водяной Удар", 12, 18, 1),
			_s("dag_w_bubble", "Пузырь", 20, 24, 3, "slow", false, 2),
			_s("dag_w_tide", "Прилив", 30, 32, 7, "poison", false, 2),
			_s("dag_w_surge", "Волна", 46, 48, 15),
		], "dagon"),
	"dagon": _c("dagon", "Дагон", 0, "epic", 128, 118, 17, 13,
		"Зрелая форма. Рой смерти и домен Сокровищницы.",
		[
			_s("dag_swarm", "Рой Смерти", 16, 26, 1, "poison", false, 2),
			_s("dag_devour", "Пожирание", 28, 40, 3, "poison", false, 3),
			_s("dag_horizon", "Горизонт Сокровищницы", 44, 54, 7),
			_s("dag_domain", "Завораживающий Домен", 60, 70, 15, "poison", false, 4),
		], "dagon", "", false, 14000),
	"higuruma": _c("higuruma", "Хигурума Хироми", -1, "legendary", 118, 105, 15, 13,
		"Адвокат магов. Техника конфискации и присяжных.",
		[
			_s("higu_gavel", "Удар Молотком", 16, 24, 1),
			_s("higu_confiscate", "Конфискация", 30, 0, 3, "swap_def"),
			_s("higu_judgment", "Приговор", 42, 52, 7),
			_s("higu_deadly", "Смертный Приговор", 65, 75, 15, "", true),
		], "", "", true),
	"kurourushi": _c("kurourushi", "Куроуруси", 20000, "epic", 132, 88, 21, 12,
		"Проклятие Чумы. Рой и коса смерти.",
		[
			_s("kuro_swarm", "Рой", 14, 22, 1),
			_s("kuro_sickle", "Коса", 26, 38, 3),
			_s("kuro_plague", "Чума", 36, 28, 7, "poison", false, 4),
			_s("kuro_extinction", "Истребление", 55, 66, 15),
		]),
	"ishiguri": _c("ishiguri", "Рю Иссигури", 40000, "legendary", 122, 125, 20, 11,
		"Гранатомёт CE. Точечные взрывные удары.",
		[
			_s("ish_grenade", "Граната CE", 16, 28, 1, "burn", false, 2),
			_s("ish_ricochet", "Рикошет", 28, 40, 3, "burn", false, 2),
			_s("ish_blast", "Взрывной Заряд", 42, 54, 7, "burn", false, 3),
			_s("ish_maximum", "Максимальный Заряд", 60, 72, 15),
		]),
	"gege": _c("gege", "Геге Акутами", 200000, "mythic", 110, 220, 26, 18,
		"🔒 Секретный персонаж. Создатель мира Jujutsu.",
		[
			_s("gege_panel", "Новая Панель", 12, 32, 1),
			_s("gege_plot", "Сюжетный Поворот", 30, 52, 3, "", true),
			_s("gege_retcon", "Реткон", 50, 72, 7),
			_s("gege_author", "Воля Автора", 85, 100, 15, "", true),
		], "", "", false, 0, true, false),
	"locust_guy": _c("locust_guy", "Локус Гай", 1200, "uncommon", 96, 78, 12, 8,
		"Слабое проклятие-саранча. Рой крыльев и ядовитый укус.",
		[
			_s("loc_swarm", "Рой Саранчи", 10, 16, 1, "poison", false, 2),
			_s("loc_leap", "Прыжок", 18, 24, 3),
			_s("loc_acid", "Кислотный Укус", 26, 22, 7, "poison", false, 3),
			_s("loc_plague", "Чумной Рой", 42, 36, 15, "burn", false, 3),
		]),
	"uro": _c("uro", "Уро Такако", 35000, "legendary", 106, 148, 17, 10,
		"Техника небесной грани. Манипуляция пространством и тонким льдом.",
		[
			_s("uro_thin_ice", "Тонкий Лёд", 14, 22, 1, "slow"),
			_s("uro_sky_step", "Шаг по Небу", 24, 30, 3, "curse", false, 2),
			_s("uro_transport", "Транспортировка", 38, 46, 7),
			_s("uro_horizon", "Падение с Горизонта", 58, 70, 15, "", true),
		]),
	"tsukuna": _c("tsukuna", "Тукуна", -1, "mythic", 148, 170, 24, 14,
		"🔒 Секретный. Промокод: GUGUGAGA!",
		[
			_s("tsu_slash", "Рассечение", 18, 34, 1, "burn", true, 2),
			_s("tsu_finger", "Отрезанный Палец", 32, 48, 3, "curse", false, 2),
			_s("tsu_domain", "Маленький Домен", 50, 62, 7),
			_s("tsu_king", "Королевская Ярость", 80, 92, 15, "", true),
		], "", "", false, 0, false, true),
}


const MAX_UPGRADE_LEVEL := 5
const UPGRADE_STAT_BONUS := 0.06

static func _c(id: String, name: String, price: int, rarity: String, hp: int, ce: int,
		atk: int, def: int, desc: String, skills: Array,
		variant_group: String = "", requires: String = "", event_only: bool = false,
		evolution_price: int = 0, secret_shop: bool = false, promo_only: bool = false) -> Dictionary:
	return {
		"id": id, "name": name, "price": price, "rarity": rarity,
		"hp": hp, "ce": ce, "atk": atk, "def": def, "desc": desc, "skills": skills,
		"variant_group": variant_group, "requires": requires, "event_only": event_only,
		"evolution_price": evolution_price, "secret_shop": secret_shop,
		"promo_only": promo_only,
	}


static func _s(id: String, name: String, ce_cost: int, damage: int, unlock_wins: int,
		effect: String = "", ignore_def: bool = false, effect_value: int = 0) -> Dictionary:
	return {
		"id": id, "name": name, "ce_cost": ce_cost, "damage": damage,
		"unlock_wins": unlock_wins, "effect": effect,
		"ignore_def": ignore_def, "effect_value": effect_value,
	}


func get_character(id: String) -> Dictionary:
	return CHARACTERS.get(id, {})


func rarity_meets_minimum(char_id: String, min_rarity: String) -> bool:
	var c: Dictionary = get_character(char_id)
	if c.is_empty():
		return false
	var cur: int = int(RARITY_RANK.get(c.get("rarity", "common"), 0))
	var need: int = int(RARITY_RANK.get(min_rarity, 0))
	return cur >= need


func get_all_ids() -> Array:
	return CHARACTERS.keys()


func get_win_group(char_id: String) -> String:
	var c: Dictionary = get_character(char_id)
	var grp: String = c.get("variant_group", "")
	return grp if not grp.is_empty() else char_id


func get_variant_forms(char_id: String) -> Array:
	if VARIANT_GROUPS.has(char_id):
		return VARIANT_GROUPS[char_id].duplicate()
	var grp: String = str(get_character(char_id).get("variant_group", ""))
	if grp.is_empty() or not VARIANT_GROUPS.has(grp):
		return [char_id]
	return VARIANT_GROUPS[grp].duplicate()


func get_roster_entries() -> Array:
	var seen: Dictionary = {}
	var entries: Array = []
	for id in get_all_ids():
		var c: Dictionary = get_character(id)
		if c.get("event_only", false) and not SaveData.owns_character(id):
			continue
		if c.get("promo_only", false) and not SaveData.owns_character(id):
			continue
		var key: String = str(c.get("variant_group", ""))
		if key.is_empty():
			key = id
		if seen.has(key):
			continue
		seen[key] = true
		entries.append(key)
	entries.sort_custom(func(a, b): return _roster_sort_key(a) < _roster_sort_key(b))
	return entries


func _roster_sort_key(key: String) -> int:
	var forms: Array = VARIANT_GROUPS.get(key, [key])
	var min_price: int = 999999999
	for fid in forms:
		if is_evolution_form(fid):
			continue
		min_price = mini(min_price, maxi(0, int(get_character(fid).get("price", 0))))
	return min_price if min_price < 999999999 else 0


func get_default_form_for_group(group_key: String) -> String:
	var forms: Array = VARIANT_GROUPS.get(group_key, [group_key])
	return forms[0] if forms.size() > 0 else group_key


func get_shop_price(char_id: String) -> int:
	var c: Dictionary = get_character(char_id)
	if c.get("event_only", false):
		return EVENT_HIGURUMA["shop_price_after"]
	if is_evolution_form(char_id):
		return int(c.get("evolution_price", 0))
	if c["price"] >= 0:
		return c["price"]
	return EVENT_HIGURUMA["shop_price_after"]


func is_alt_form(char_id: String) -> bool:
	var grp: String = get_character(char_id).get("variant_group", "")
	if grp.is_empty():
		return false
	var forms: Array = VARIANT_GROUPS.get(grp, [])
	return forms.size() > 0 and forms[0] != char_id


func is_evolution_form(char_id: String) -> bool:
	return int(get_character(char_id).get("evolution_price", 0)) > 0


func get_evolution_forms_in_group(group_key: String) -> Array:
	var result: Array = []
	for fid in get_variant_forms(group_key):
		if is_evolution_form(fid):
			result.append(fid)
	return result


func get_reward_value(char_id: String) -> int:
	var c: Dictionary = get_character(char_id)
	if is_evolution_form(char_id):
		return int(c.get("evolution_price", 0))
	return maxi(0, int(c.get("price", 0)))


func can_buy_in_shop(char_id: String) -> bool:
	var c: Dictionary = get_character(char_id)
	if c.is_empty():
		return false
	if c.get("event_only", false):
		return EventManager.is_shop_available(char_id)
	if c.get("promo_only", false):
		return false
	if is_evolution_form(char_id):
		return SaveData.owns_base_in_group(c.get("variant_group", ""))
	return true


func get_upgrade_level(char_id: String) -> int:
	return int(SaveData.character_upgrades.get(char_id, 0))


func get_upgrade_cost(char_id: String) -> int:
	var level: int = get_upgrade_level(char_id)
	if level >= MAX_UPGRADE_LEVEL:
		return -1
	var c: Dictionary = get_character(char_id)
	var rarity_mult: float = 1.0 + float(RARITY_RANK.get(c.get("rarity", "common"), 0)) * 0.2
	return int(2500.0 * float(level + 1) * float(level + 1) * rarity_mult)


func get_battle_stats(char_id: String) -> Dictionary:
	var c: Dictionary = get_character(char_id)
	var level: int = get_upgrade_level(char_id)
	var mult: float = 1.0 + float(level) * UPGRADE_STAT_BONUS
	var base := {
		"hp": int(c["hp"] * mult),
		"ce": int(c["ce"] * mult),
		"atk": int(c["atk"] * mult),
		"def": int(c["def"] * mult),
		"upgrade_level": level,
	}
	if char_id == SaveData.selected_character:
		return LootData.apply_stat_bonuses(base)
	return base


func get_unlocked_skills(char_id: String, wins: int) -> Array:
	var char_data: Dictionary = get_character(char_id)
	if char_data.is_empty():
		return []
	var result: Array = []
	for skill in char_data["skills"]:
		if wins >= skill["unlock_wins"]:
			result.append(skill)
	return result


func get_next_skill(char_id: String, wins: int) -> Dictionary:
	var char_data: Dictionary = get_character(char_id)
	for skill in char_data.get("skills", []):
		if wins < skill["unlock_wins"]:
			return skill
	return {}


func calc_yen_reward(winner_id: String, loser_id: String, is_bot: bool) -> int:
	var loser: Dictionary = get_character(loser_id)
	var winner: Dictionary = get_character(winner_id)
	var base: float = 300.0 + float(get_reward_value(loser_id)) * 0.01
	if get_reward_value(winner_id) > 50000:
		base *= 0.5
	if is_bot:
		base *= 0.7
	return maxi(100, int(base))


func pick_random_bot_character() -> String:
	var ids: Array = get_all_ids()
	var total_weight: int = 0
	var weights: Array[int] = []
	for id in ids:
		var price: int = get_reward_value(id)
		var w: int = 1
		if price == 0:
			w = 8
		elif price < 5000:
			w = 5
		elif price < 20000:
			w = 3
		elif price < 80000:
			w = 2
		weights.append(w)
		total_weight += w
	var roll: int = randi() % total_weight
	for i in range(ids.size()):
		roll -= weights[i]
		if roll < 0:
			return ids[i]
	return ids[0]
