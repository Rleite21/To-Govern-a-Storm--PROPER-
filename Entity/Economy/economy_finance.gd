class_name EconomyFinance
extends RefCounted

const TAX_RATE := 0.0


static func run(cities: Array) -> void:
	for city in cities:
		for sector in city.economy.sectors.values():
			_compute(sector)


static func _compute(sector: EconomySector) -> void:
	sector.revenue = _revenue(sector)
	sector.input_cost = _input_cost(sector)
	sector.wage_bill = _wage_bill(sector)
	sector.tax = sector.revenue * TAX_RATE
	sector.profit = sector.revenue - sector.input_cost - sector.wage_bill - sector.tax


static func _revenue(sector: EconomySector) -> float:
	if TradeEnums.is_tradable(sector.type):
		return sector.get_revenue()
	return sector.produced * sector.price


static func _input_cost(sector: EconomySector) -> float:
	var total := sector.get_import_cost()

	for product in sector.received:
		var price: float = EconomicSectorDatabase.get_data(product).base_price
		for level in sector.received[product]:
			if level != TradeEnums.Level.FOREIGN:
				total += sector.received[product][level] * price

	return total


static func _wage_bill(sector: EconomySector) -> float:
	var total := 0.0

	for social_class in sector.data.required_labour:
		var workers: float = sector.data.required_labour[social_class] * sector.size
		total += workers * sector.get_wage_rate(social_class)

	return total * TradeEnums.TURN_FRACTION
