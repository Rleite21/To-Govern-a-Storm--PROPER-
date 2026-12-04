
class_name EconomyTrade
extends RefCounted

const EPS := 0.0001


static func run(by_province: Array, all_cities: Array) -> void:
	for product in TradeEnums.TRADABLE:
		for city in all_cities:
			_trade(product, [city], TradeEnums.Level.CITY)

		for cities in by_province:
			_trade(product, cities, TradeEnums.Level.PROVINCE)

		_trade(product, all_cities, TradeEnums.Level.COUNTRY)

		_foreign(product, all_cities)


static func _trade(product: int, cities: Array, level: int) -> void:
	var prefs: Dictionary = EconomicSectorDatabase.get_data(product).preferred_customers

	var sellers: Array = []
	var surplus: Array = []
	var total_supply := 0.0
	var buyers: Array = []

	for city in cities:
		var seller: EconomySector = city.economy.get_sector(product)

		if seller != null:
			var available := _surplus(seller)

			if available > EPS:
				sellers.append(seller)
				surplus.append(available)
				total_supply += available

		for sector in city.economy.sectors.values():
			if _remaining(sector, product) > EPS:
				buyers.append(sector)

	if total_supply <= EPS or buyers.is_empty():
		return

	var groups := {}

	for buyer in buyers:
		var priority: float = prefs.get(buyer.type, 0.0)

		if not groups.has(priority):
			groups[priority] = []

		groups[priority].append(buyer)

	var priorities: Array = groups.keys()
	priorities.sort()
	priorities.reverse()

	var left := total_supply

	for priority in priorities:
		if left <= EPS:
			break

		var group: Array = groups[priority]
		var need := 0.0

		for buyer in group:
			need += _remaining(buyer, product)

		if need <= EPS:
			continue

		var give := minf(left, need)

		for buyer in group:
			var buyer_need := _remaining(buyer, product)
			var amount := give * buyer_need / need

			_receive(buyer, product, level, amount)

		left -= give

	var sold_total := total_supply - left

	if sold_total <= EPS:
		return

	for i in sellers.size():
		var seller_share: float = surplus[i] / total_supply
		sellers[i].add_sold(level, sold_total * seller_share)


static func _foreign(product: int, cities: Array) -> void:
	for city in cities:
		var seller: EconomySector = city.economy.get_sector(product)

		if seller != null:
			var available := _surplus(seller)

			if available > EPS:
				seller.add_sold(TradeEnums.Level.FOREIGN, available)

		for sector in city.economy.sectors.values():
			var remaining := _remaining(sector, product)

			if remaining > EPS:
				_receive(
					sector,
					product,
					TradeEnums.Level.FOREIGN,
					remaining * TradeEnums.IMPORT_CAP
				)


static func _surplus(sector: EconomySector) -> float:
	return maxf(sector.supply - sector.total_sold(), 0.0)


static func _remaining(sector: EconomySector, product: int) -> float:
	return maxf(
		sector.demand.get(product, 0.0) - sector.get_received(product),
		0.0
	)


static func _receive(
	sector: EconomySector,
	product: int,
	level: int,
	amount: float
) -> void:
	if amount > EPS:
		sector.add_received(product, level, amount)


static func foreign_received(
	sector: EconomySector,
	product: int
) -> float:
	return sector.received.get(product, {}).get(
		TradeEnums.Level.FOREIGN,
		0.0
	)
