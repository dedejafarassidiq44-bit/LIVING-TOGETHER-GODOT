extends RefCounted
## All economy and relationship values are game fiction.
const SAVE_PATH = "user://living_together_v1.json"
const LOVE_HOME = 40
const LOVE_MARRIAGE = 150
const LOVE_FAMILY = 250
const ITEMS = {
	"Sayuran": 15000, "Bahan sarapan": 12000, "Bunga": 25000,
	"Hadiah kecil": 40000, "Kondom Sutra": 25000, "Perlengkapan bayi": 60000
}
const OUTFITS = ["Rumah", "Piyama", "Casual", "Kencan", "Kerja", "Pesta", "Formal", "Couple", "Bepergian", "Pantai"]
var gender: String = "Cowok"
var player_name: String = ""
var partner_name: String = ""
var love: int = 0
var money: int = 150000
var day: int = 1
var hour: int = 8
var energy: int = 100
var hunger: int = 20
var stage: String = "Pendekatan"
var approach: int = 0
var inventory: Dictionary = {}
var player_outfit: String = "Rumah"
var partner_outfit: String = "Rumah"
var child: bool = false
var expecting: int = 0
var last_event: String = ""
var checkpoint: Dictionary = {}
var developer_pin_hash: String = "c053549336c2cdc6ba7f923fbc912e28f32a59e2401e3d70f3c0c9c1351b5053"
var pin_attempts: int = 0

func fresh(new_gender: String, p: String, q: String) -> void:
	gender = new_gender
	player_name = p.strip_edges().left(24)
	partner_name = q.strip_edges().left(24)
	love = 0
	money = 150000
	day = 1
	hour = 8
	energy = 100
	hunger = 20
	stage = "Pendekatan"
	approach = 0
	inventory = {}
	player_outfit = "Casual"
	partner_outfit = "Casual"
	child = false
	expecting = 0
	last_event = ""
	mark_checkpoint()
	save_game()

func snapshot() -> Dictionary:
	return {"gender":gender,"player":player_name,"partner":partner_name,"love":love,
		"money":money,"day":day,"hour":hour,"energy":energy,"hunger":hunger,"stage":stage,
		"approach":approach,"inventory":inventory.duplicate(true),"player_outfit":player_outfit,
		"partner_outfit":partner_outfit,"child":child,"expecting":expecting,"last_event":last_event}

func restore(data: Dictionary) -> void:
	gender = str(data.get("gender","Cowok"))
	player_name = str(data.get("player",""))
	partner_name = str(data.get("partner",""))
	love = int(data.get("love",0))
	money = int(data.get("money",150000))
	day = int(data.get("day",1))
	hour = int(data.get("hour",8))
	energy = int(data.get("energy",100))
	hunger = int(data.get("hunger",20))
	stage = str(data.get("stage","Pendekatan"))
	approach = int(data.get("approach",0))
	inventory = Dictionary(data.get("inventory",{})).duplicate(true)
	player_outfit = str(data.get("player_outfit","Rumah"))
	partner_outfit = str(data.get("partner_outfit","Rumah"))
	child = bool(data.get("child",false))
	expecting = int(data.get("expecting",0))
	last_event = str(data.get("last_event",""))

func mark_checkpoint() -> void:
	checkpoint = snapshot()

func retry() -> void:
	if not checkpoint.is_empty():
		restore(checkpoint)
	save_game()

func save_game() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify({"data":snapshot(),"checkpoint":checkpoint,
			"developer_pin_hash":developer_pin_hash,"pin_attempts":pin_attempts}))

func load_game() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var file := FileAccess.open(SAVE_PATH,FileAccess.READ)
	if file == null:
		return false
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary or not parsed.has("data") or not parsed["data"] is Dictionary:
		return false
	restore(parsed["data"])
	checkpoint = parsed.get("checkpoint",{}).duplicate(true)
	developer_pin_hash = str(parsed.get("developer_pin_hash",developer_pin_hash))
	pin_attempts = int(parsed.get("pin_attempts",0))
	return not player_name.is_empty() and not partner_name.is_empty()

func count(item: String) -> int:
	return int(inventory.get(item,0))

func buy(item: String) -> bool:
	if not ITEMS.has(item) or money < int(ITEMS[item]):
		return false
	money -= int(ITEMS[item])
	inventory[item] = count(item)+1
	save_game()
	return true

func consume(item: String) -> bool:
	if count(item) < 1:
		return false
	inventory[item] = count(item)-1
	if int(inventory[item]) == 0:
		inventory.erase(item)
	return true

func apply(love_delta: int, hours: int = 1, money_delta: int = 0, energy_delta: int = -5, hunger_delta: int = 4) -> void:
	love = clampi(love+love_delta,0,999)
	money = maxi(0,money+money_delta)
	energy = clampi(energy+energy_delta,0,100)
	hunger = clampi(hunger+hunger_delta,0,100)
	var old_day := day
	var total := hour + hours
	day += total / 24
	hour = total % 24
	if expecting > 0 and day > old_day:
		expecting = maxi(0,expecting-(day-old_day))
		if expecting == 0:
			child = true
			last_event = "Keluarga kalian menyambut anggota baru."
	save_game()

func rest() -> void:
	var until_morning := (24+7-hour)%24
	if until_morning == 0:
		until_morning = 24
	apply(2,until_morning,0,75,9)
	mark_checkpoint()
	save_game()

func relationship_goal() -> String:
	if stage == "Pendekatan":
		return "Tinggal serumah · %d Love" % LOVE_HOME
	if stage == "Serumah":
		return "Menikah · %d Love" % LOVE_MARRIAGE
	if not child and expecting == 0:
		return "Rencana keluarga · %d Love" % LOVE_FAMILY
	if expecting > 0:
		return "Menanti anggota keluarga · %d hari" % expecting
	return "Membangun kehidupan keluarga"

func complete_approach() -> void:
	approach += 1
	love = mini(LOVE_HOME,love+10)
	if approach >= 4 and love >= LOVE_HOME:
		stage = "Serumah"
		player_outfit = "Rumah"
		partner_outfit = "Rumah"
		hour = 8
		day = 1
	mark_checkpoint()
	save_game()

func marry() -> bool:
	if stage != "Serumah" or love < LOVE_MARRIAGE:
		return false
	stage = "Menikah"
	mark_checkpoint()
	save_game()
	return true

func plan_family(protected: bool) -> String:
	if stage != "Menikah" or love < LOVE_FAMILY or child or expecting > 0:
		return "Rencana keluarga belum tersedia."
	if protected:
		if not consume("Kondom Sutra"):
			return "Kondom tidak tersedia di inventory."
		apply(2,2)
		return "Kalian memutuskan menunda rencana keluarga untuk sekarang."
	expecting = 7
	apply(3,2)
	return "Kalian sepakat memulai rencana keluarga. Ini simulasi fiktif, bukan informasi medis."
