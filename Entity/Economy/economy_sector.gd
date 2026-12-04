class_name EconomySector
extends RefCounted

var type: EconomyEnums.Sector
var data: EconomicSectorData

var size: float = 0.0
var workers: Dictionary[SocialClassEnums.Type, int] = {}
var ownership: Dictionary[SocialClassEnums.Type, float] = {}

var growth_rate: float = 0.0

var price: float = 0.0
var efficiency: float = 1.0
var capacity: float = 0.0          # size x TURN_FRACTION
var produced: float = -1.0         # produção do último turno (-1 = ainda nenhum)
var supply: float = 0.0            # quantidade disponível para vender neste turno
var shortage: float = 0.0          # 0 a 1, défice do input mais em falta
var lacks_raw_materials: bool = false
var demand: Dictionary = {}        # produto -> quantidade necessária
var received: Dictionary = {}      # produto -> { nível -> quantidade }
var sold: Dictionary = {}          # nível -> quantidade vendida

func _init(p_data: EconomicSectorData) -> void:
	data = p_data
	type = data.sector
	ownership = data.class_ownership.duplicate(true)
	growth_rate = data.growth_rate
	price = data.base_price

func get_ownership(owner: SocialClassEnums.Type) -> float:
	return ownership.get(owner, 0.0)

func set_ownership(owner: SocialClassEnums.Type, percentage: float) -> void:
	ownership[owner] = maxf(percentage, 0.0)

func dominant_owner() -> int:
	var best: int = -1
	var best_share: float = 0.0

	for owner in ownership:
		if ownership[owner] > best_share:
			best_share = ownership[owner]
			best = owner

	return best

func total_ownership() -> float:
	var total: float = 0.0

	for owner in ownership:
		total += ownership[owner]

	return total

func get_wage_rate(social_class: SocialClassEnums.Type) -> float:
	return data.wages.get(social_class, 0.0)

func get_dividend_rate() -> float:
	return data.dividends

func get_required_labour(social_class: SocialClassEnums.Type) -> float:
	return data.required_labour.get(social_class, 0.0)

func get_workers(social_class: SocialClassEnums.Type) -> int:
	return workers.get(social_class, 0)

func set_workers(social_class: SocialClassEnums.Type, amount: int) -> void:
	workers[social_class] = maxi(amount, 0)

func total_workers() -> int:
	var total: int = 0

	for social_class in workers:
		total += workers[social_class]

	return total

func get_baseline_weight() -> float:
	return data.baseline_weight

func get_base_strength() -> float:
	return data.base_strength

func get_sector_type() -> EconomyEnums.Sector_Type:
	return data.sector_type

func get_distribution_cost() -> float:
	return data.distribution_cost_per_unit

func get_base_growth_rate() -> float:
	return data.growth_rate

func get_decay_rate() -> float:
	return data.decay_rate

func add_sold(level: int, amount: float) -> void:
	sold[level] = sold.get(level, 0.0) + amount

func add_received(product: int, level: int, amount: float) -> void:
	if not received.has(product):
		received[product] = {}
	received[product][level] = received[product].get(level, 0.0) + amount

func total_sold() -> float:
	var total := 0.0

	for level in sold:
		total += sold[level]

	return total

func get_received(product: int) -> float:
	var total := 0.0
	var by_level: Dictionary = received.get(product, {})
	for level in by_level:
		total += by_level[level]
	return total

func get_exported() -> float:
	return sold.get(TradeEnums.Level.FOREIGN, 0.0)

func get_imported() -> float:
	var total := 0.0
	for product in received:
		total += received[product].get(TradeEnums.Level.FOREIGN, 0.0)
	return total


func get_revenue() -> float:
	var total := 0.0
	for level in sold:
		var unit := price
		if level == TradeEnums.Level.FOREIGN:
			unit = data.base_price * TradeEnums.EXPORT_PRICE_FACTOR
		unit -= data.distribution_cost_per_unit * TradeEnums.TRANSPORT_MULT[level]
		total += sold[level] * maxf(unit, 0.0)
	return total


func get_import_cost() -> float:
	var total := 0.0
	for product in received:
		var amount: float = received[product].get(TradeEnums.Level.FOREIGN, 0.0)
		if amount <= 0.0:
			continue
		var pdata := EconomicSectorDatabase.get_data(product)
		var unit := pdata.base_price * TradeEnums.IMPORT_PRICE_FACTOR \
			+ pdata.distribution_cost_per_unit * TradeEnums.TRANSPORT_MULT[TradeEnums.Level.FOREIGN]
		total += amount * unit
	return total
