class_name EconomySector
extends RefCounted

var type: EconomyEnums.Sector
var data: EconomicSectorData

var size: float = 0.0
var workers: Dictionary[SocialClassEnums.Type, int] = {}
var wage_rate: float = 0.0

var ownership: Dictionary[SocialClassEnums.Type, float] = {}
var growth_rate: float = 0.0

var price: float = 0.0
var efficiency: float = 1.0
var capacity: float = 0.0
var produced: float = -1.0
var supply: float = 0.0
var shortage: float = 0.0
var lacks_raw_materials: bool = false
var demand: Dictionary = {}
var received: Dictionary = {}
var sold: Dictionary = {}

var revenue: float = 0.0
var input_cost: float = 0.0
var wage_bill: float = 0.0
var tax: float = 0.0
var profit: float = 0.0


func _init(p_data: EconomicSectorData) -> void:
	data = p_data
	type = data.sector
	ownership = data.class_ownership.duplicate(true)
	growth_rate = data.growth_rate
	price = data.base_price
	wage_rate = data.base_wage


func get_ownership(owner: SocialClassEnums.Type) -> float:
	return ownership.get(owner, 0.0)


func dominant_owner() -> int:
	var best: int = -1
	var best_share: float = 0.0

	for owner in ownership:
		if ownership[owner] > best_share:
			best_share = ownership[owner]
			best = owner

	return best


func get_wage(social_class: SocialClassEnums.Type) -> float:
	return wage_rate * SocialClass.get_template(social_class).wage_multiplier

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


func get_revenue() -> float:
	var total := 0.0
	for level in sold:
		var unit := price
		if level == TradeEnums.Level.FOREIGN:
			unit = data.base_price * TradeEnums.EXPORT_PRICE_FACTOR
		unit *= 1.0 - TradeEnums.DISTRIBUTION_RATE * TradeEnums.TRANSPORT_MULT[level]
		total += sold[level] * maxf(unit, 0.0)
	return total


func get_import_cost() -> float:
	var total := 0.0
	for product in received:
		var amount: float = received[product].get(TradeEnums.Level.FOREIGN, 0.0)
		if amount <= 0.0:
			continue
		var base: float = EconomicSectorDatabase.get_data(product).base_price
		var unit := base * (TradeEnums.IMPORT_PRICE_FACTOR
			+ TradeEnums.DISTRIBUTION_RATE * TradeEnums.TRANSPORT_MULT[TradeEnums.Level.FOREIGN])
		total += amount * unit
	return total
