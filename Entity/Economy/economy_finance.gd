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
	var usable := 1.0 - sector.shortage
	var total := 0.0

	for product in sector.received:
		var got: float = sector.get_received(product)
		if got <= 0.0:
			continue

		var used := minf(got, sector.demand.get(product, 0.0) * usable)
		var base: float = EconomicSectorDatabase.get_data(product).base_price
		var paid := 0.0

		for level in sector.received[product]:
			paid += sector.received[product][level] * base * _level_factor(level)

		total += used * paid / got

	return total


static func _level_factor(level: int) -> float:
	var factor := TradeEnums.IMPORT_PRICE_FACTOR if level == TradeEnums.Level.FOREIGN else 1.0
	return factor + TradeEnums.DISTRIBUTION_RATE * TradeEnums.TRANSPORT_MULT[level]


static func _wage_bill(sector: EconomySector) -> float:
	var total := 0.0

	for social_class in sector.data.required_labour:
		var workers: float = sector.data.required_labour[social_class] * sector.size
		total += workers * sector.get_wage(social_class)

	return total * TradeEnums.TURN_FRACTION
