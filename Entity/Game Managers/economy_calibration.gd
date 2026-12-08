class_name EconomyCalibration
extends RefCounted

const MARKUP := 1.0
const ITERATIONS := 30


static func suggest_prices() -> Dictionary:
	var prices := {}

	for sector in EconomyEnums.Sector.values():
		prices[sector] = EconomicSectorDatabase.get_data(sector).base_price

	for i in ITERATIONS:
		for sector in EconomyEnums.Sector.values():
			var data := EconomicSectorDatabase.get_data(sector)
			if not data.required_labour.is_empty():
				prices[sector] = _unit_cost(data, prices) * MARKUP

	return prices


static func _unit_cost(data: EconomicSectorData, prices: Dictionary) -> float:
	var cost := 0.0

	for social_class in data.required_labour:
		var multiplier: float = SocialClass.get_template(social_class).wage_multiplier
		cost += data.required_labour[social_class] * data.base_wage * multiplier

	for product in data.required_raw_materials:
		if TradeEnums.is_tradable(product):
			cost += data.required_raw_materials[product] * prices[product]

	return cost


static func print_prices() -> void:
	var prices := suggest_prices()

	print("")
	print("--- Precos sugeridos (copiar para base_price) ---")

	for sector in EconomyEnums.Sector.values():
		var data := EconomicSectorDatabase.get_data(sector)
		var note := "" if not data.required_labour.is_empty() else "  (sem required_labour, mantido)"
		print(Economy.display_name(sector).rpad(24) + "atual %8.3f -> sugerido %8.3f%s" % [
			data.base_price, prices[sector], note])
