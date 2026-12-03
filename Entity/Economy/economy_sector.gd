
class_name EconomySector
extends RefCounted

var type: EconomyEnums.Sector
var data: EconomicSectorData

var size: float = 0.0
var production: Dictionary = {}
var workers: Dictionary[SocialClassEnums.Type, int] = {}
var ownership: Dictionary[SocialClassEnums.Type, float] = {}

var growth_rate: float = 0.0


func _init(p_data: EconomicSectorData) -> void:
	data = p_data
	type = data.sector
	ownership = data.class_ownership.duplicate(true)
	production = data.production.duplicate(true)
	growth_rate = data.growth_rate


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


func get_production(product: Variant) -> float:
	return production.get(product, 0.0)


func set_production(product: Variant, amount: float) -> void:
	production[product] = maxf(amount, 0.0)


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
