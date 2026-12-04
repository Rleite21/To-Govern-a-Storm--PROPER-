class_name EconomyForeign
extends RefCounted

const EPS := 0.0001

static var stats: Dictionary = {}
static var port_count := 0


static func run(by_province: Array, all_cities: Array) -> void:
	var logistics := EconomyLogistics.build(all_cities)
	var national_left := _national_caps(all_cities)

	port_count = logistics.ports.size()
	stats.clear()
	for product in TradeEnums.TRADABLE:
		stats[product] = {"cap": national_left[product], "asked": 0.0, "got": 0.0}

	for city in logistics.priority_order(by_province):
		_import_city(city, logistics, national_left)

	if logistics.has_ports():
		_export(all_cities)


static func _national_caps(cities: Array) -> Dictionary:
	var caps := {}

	for product in TradeEnums.TRADABLE:
		var total := 0.0
		for city in cities:
			for sector in city.economy.sectors.values():
				total += sector.demand.get(product, 0.0)
		caps[product] = total * TradeEnums.IMPORT_CAP

	return caps


static func _import_city(city: City, logistics: EconomyLogistics, national_left: Dictionary) -> void:
	var requests: Array = []
	var asked := 0.0

	for sector in city.economy.sectors.values():
		for product in sector.demand:
			var need := _remaining(sector, product)
			stats[product]["asked"] += need

			var amount := minf(need, national_left[product])
			if amount > EPS:
				requests.append([sector, product, amount])
				asked += amount

	if requests.is_empty():
		return

	var scale := minf(1.0, logistics.budget(city) / asked)
	if scale <= 0.0:
		return

	var moved := 0.0

	for request in requests:
		var product: int = request[1]
		var amount := minf(request[2] * scale, national_left[product])
		if amount <= EPS:
			continue

		national_left[product] -= amount
		request[0].add_received(product, TradeEnums.Level.FOREIGN, amount)
		stats[product]["got"] += amount
		moved += amount

	logistics.spend(city, moved)


static func _export(cities: Array) -> void:
	for product in TradeEnums.TRADABLE:
		for city in cities:
			var seller: EconomySector = city.economy.get_sector(product)
			if seller == null:
				continue

			var available := _surplus(seller)
			if available > EPS:
				seller.add_sold(TradeEnums.Level.FOREIGN, available)


static func _surplus(sector: EconomySector) -> float:
	return maxf(sector.supply - sector.total_sold(), 0.0)


static func _remaining(sector: EconomySector, product: int) -> float:
	return maxf(sector.demand.get(product, 0.0) - sector.get_received(product), 0.0)
