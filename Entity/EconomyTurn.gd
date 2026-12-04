class_name EconomyTurn
extends RefCounted

const EPS := 0.0001

static func run(provinces: Array) -> void:
	var by_province: Array = []
	var all_cities: Array = []

	for province in provinces:
		if province == null or province.data == null:
			continue
		var cities: Array = []
		for city_name in province.data.cities:
			var city: City = province.data.cities[city_name]
			if city != null and not city.economy.sectors.is_empty():
				cities.append(city)
		if cities.is_empty():
			continue
		by_province.append(cities)
		all_cities.append_array(cities)

	# 1) Capacidade, oferta e procura de cada setor
	for city in all_cities:
		for sector in city.economy.sectors.values():
			_prepare(sector)

	# 2) Mercado de cada produto: cidade, província, país, estrangeiro
	for product in TradeEnums.TRADABLE:
		for city in all_cities:
			_trade(product, [city], TradeEnums.Level.CITY)
		for cities in by_province:
			_trade(product, cities, TradeEnums.Level.PROVINCE)
		_trade(product, all_cities, TradeEnums.Level.COUNTRY)
		_foreign(product, all_cities)

	# 3) Défice, efficiency e produção do turno
	for city in all_cities:
		for sector in city.economy.sectors.values():
			_finish(sector)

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
			sector.demand[product] = sector.data.required_raw_materials[product] * sector.capacity

static func _trade(product: int, cities: Array, level: int) -> void:
	var prefs: Dictionary = EconomicSectorDatabase.get_data(product).preferred_customers
	var sellers: Array = []
	var surplus: Array = []
	var total_supply := 0.0
	var buyers: Array = []

	for city in cities:
		var seller: EconomySector = city.economy.get_sector(product)
		if seller != null:
			var s := _surplus(seller)
			if s > EPS:
				sellers.append(seller)
				surplus.append(s)
				total_supply += s
		for sector in city.economy.sectors.values():
			if _remaining(sector, product) > EPS:
				buyers.append(sector)

	if total_supply <= EPS or buyers.is_empty():
		return

	var groups := {}
	for b in buyers:
		var pr: float = prefs.get(b.type, 0.0)
		if not groups.has(pr):
			groups[pr] = []
		groups[pr].append(b)
	var priorities: Array = groups.keys()
	priorities.sort()
	priorities.reverse()

	var left := total_supply
	for pr in priorities:
		if left <= EPS:
			break
		var group: Array = groups[pr]
		var need := 0.0
		for b in group:
			need += _remaining(b, product)
		var give := minf(left, need)
		for b in group:
			_receive(b, product, level, give * _remaining(b, product) / need)
		left -= give

	var sold_total := total_supply - left
	for i in sellers.size():
		sellers[i].add_sold(level, sold_total * surplus[i] / total_supply)

static func _foreign(product: int, cities: Array) -> void:
	for city in cities:
		var seller: EconomySector = city.economy.get_sector(product)
		if seller != null:
			var s := _surplus(seller)
			if s > EPS:
				seller.add_sold(TradeEnums.Level.FOREIGN, s)
		for sector in city.economy.sectors.values():
			var r := _remaining(sector, product)
			if r > EPS:
				_receive(sector, product, TradeEnums.Level.FOREIGN, r * TradeEnums.IMPORT_CAP)

static func _finish(sector: EconomySector) -> void:
	var fulfillment := 1.0
	for product in sector.demand:
		var need: float = sector.demand[product]
		if need > EPS:
			fulfillment = minf(fulfillment, sector.get_received(product) / need)

	sector.shortage = clampf(1.0 - fulfillment, 0.0, 1.0)
	sector.efficiency = 1.0 - TradeEnums.shortage_debuff(sector.shortage)
	sector.lacks_raw_materials = sector.shortage > 0.001
	sector.produced = sector.capacity * sector.efficiency

static func _surplus(sector: EconomySector) -> float:
	return sector.supply - sector.total_sold()

static func _remaining(sector: EconomySector, product: int) -> float:
	return sector.demand.get(product, 0.0) - sector.get_received(product)

static func _receive(sector: EconomySector, product: int, level: int, amount: float) -> void:
	if amount > 0.0:
		sector.add_received(product, level, amount)

static func _foreign_received(sector: EconomySector, product: int) -> float:
	return sector.received.get(product, {}).get(TradeEnums.Level.FOREIGN, 0.0)

static func print_summary(provinces: Array) -> void:
	var lacking := 0
	var total_sectors := 0

	for product in TradeEnums.TRADABLE:
		var supply := 0.0
		var exported := 0.0
		var imported := 0.0
		for province in provinces:
			for city_name in province.data.cities:
				var city: City = province.data.cities[city_name]
				for sector in city.economy.sectors.values():
					if sector.type == product:
						supply += sector.supply
						exported += sector.get_exported()
					imported += _foreign_received(sector, product)
		print("[Economy] %s: oferta %.1f | exportado %.1f | importado %.1f" % [
			Economy.display_name(product), supply, exported, imported])

	for province in provinces:
		for city_name in province.data.cities:
			var city: City = province.data.cities[city_name]
			for sector in city.economy.sectors.values():
				total_sectors += 1
				if sector.lacks_raw_materials:
					lacking += 1
	print("[Economy] setores em falta de matéria-prima: %d de %d" % [lacking, total_sectors])

static func print_trade_levels(provinces: Array) -> void:
	for product in TradeEnums.TRADABLE:
		var by_level := {}
		var demand := 0.0
		for province in provinces:
			for city_name in province.data.cities:
				var city: City = province.data.cities[city_name]
				for sector in city.economy.sectors.values():
					demand += sector.demand.get(product, 0.0)
					if sector.type == product:
						for level in sector.sold:
							by_level[level] = by_level.get(level, 0.0) + sector.sold[level]
		print("[Trade] %s | procura total %.1f | vendas por nível %s" % [
			Economy.display_name(product), demand, by_level])
