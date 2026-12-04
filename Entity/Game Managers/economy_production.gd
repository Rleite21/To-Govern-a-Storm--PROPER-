class_name EconomyProduction
extends RefCounted

static func prepare(cities: Array) -> void:
	for city in cities:
		for sector in city.economy.sectors.values():
			_prepare(sector)


static func _prepare(sector: EconomySector) -> void:
	sector.capacity = sector.size * TradeEnums.TURN_FRACTION

	if TradeEnums.is_tradable(sector.type):
		sector.supply = sector.capacity if sector.produced < 0.0 else sector.produced
	else:
		sector.supply = 0.0

	sector.demand.clear()
	sector.received.clear()
	sector.sold.clear()

	for product in sector.data.required_raw_materials:
		if TradeEnums.is_tradable(product):
			sector.demand[product] = (
				sector.data.required_raw_materials[product]
				* sector.capacity
			)


static func finish(cities: Array) -> void:
	for city in cities:
		for sector in city.economy.sectors.values():
			_finish(sector)


static func _finish(sector: EconomySector) -> void:
	var fulfillment := 1.0

	for product in sector.demand:
		var need: float = sector.demand[product]

		if need > 0.0001:
			fulfillment = minf(
				fulfillment,
				sector.get_received(product) / need
			)

	sector.shortage = clampf(1.0 - fulfillment, 0.0, 1.0)
	sector.efficiency = 1.0 - TradeEnums.shortage_debuff(sector.shortage)
	sector.lacks_raw_materials = sector.shortage > 0.001
	sector.produced = sector.capacity * sector.efficiency
