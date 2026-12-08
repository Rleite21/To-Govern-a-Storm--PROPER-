class_name EconomyCalibration
extends RefCounted

const MARKUP := 1.0
const ITERATIONS := 40
const STEP := 0.5
const MIN_PRICE := 0.5
const WRITE := true


static func suggest_prices() -> Dictionary:
	var prices := {}

	for sector in EconomyEnums.Sector.values():
		prices[sector] = EconomicSectorDatabase.get_data(sector).base_price

	for i in ITERATIONS:
		for sector in EconomyEnums.Sector.values():
			var cost := _unit_cost(EconomicSectorDatabase.get_data(sector), prices)
			if cost > 0.0:
				prices[sector] = maxf(snappedf(cost * MARKUP, STEP), MIN_PRICE)

	return prices


static func apply_prices() -> void:
	var prices := suggest_prices()

	print("")
	print("--- Calibracao de precos (arredondados a %.1f) ---" % STEP)

	for sector in EconomyEnums.Sector.values():
		var data := EconomicSectorDatabase.get_data(sector)
		var old: float = data.base_price
		var new_price: float = prices[sector]

		var status := "igual"
		if not is_equal_approx(old, new_price):
			status = "alterado"
			if WRITE:
				data.base_price = new_price
				var err := ResourceSaver.save(data, data.resource_path)
				if err != OK:
					status = "ERRO %d ao gravar" % err

		print(Economy.display_name(sector).rpad(24) + "%8.3f -> %8.3f  %s" % [old, new_price, status])


static func _unit_cost(data: EconomicSectorData, prices: Dictionary) -> float:
	var cost := 0.0

	for social_class in data.required_labour:
		var multiplier: float = SocialClass.get_template(social_class).wage_multiplier
		cost += data.required_labour[social_class] * data.base_wage * multiplier

	for product in data.required_raw_materials:
		if TradeEnums.is_tradable(product):
			cost += data.required_raw_materials[product] * prices[product]

	return cost
