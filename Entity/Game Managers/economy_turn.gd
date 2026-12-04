class_name EconomyTurn
extends RefCounted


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

	EconomyProduction.prepare(all_cities)
	EconomyTrade.run(by_province, all_cities)
	EconomyProduction.finish(all_cities)


static func print_summary(provinces: Array) -> void:
	var lacking := 0
	var total_sectors := 0

	for product in TradeEnums.TRADABLE:
		var supply := 0.0
		var exported := 0.0
		var imported := 0.0

		for province in provinces:
			if province == null or province.data == null:
				continue

			for city_name in province.data.cities:
				var city: City = province.data.cities[city_name]

				if city == null:
					continue

				for sector in city.economy.sectors.values():
					if sector.type == product:
						supply += sector.supply
						exported += sector.get_exported()

					imported += EconomyTrade.foreign_received(
						sector,
						product
					)

		print("[Economy] %s: oferta %.1f | exportado %.1f | importado %.1f" % [
			Economy.display_name(product),
			supply,
			exported,
			imported
		])

	for province in provinces:
		if province == null or province.data == null:
			continue

		for city_name in province.data.cities:
			var city: City = province.data.cities[city_name]

			if city == null:
				continue

			for sector in city.economy.sectors.values():
				total_sectors += 1

				if sector.lacks_raw_materials:
					lacking += 1

	print("[Economy] setores em falta de matéria-prima: %d de %d" % [
		lacking,
		total_sectors
	])


static func print_trade_levels(provinces: Array) -> void:
	var level_names := {
		TradeEnums.Level.CITY: "Intra city",
		TradeEnums.Level.PROVINCE: "Intra Province",
		TradeEnums.Level.COUNTRY: "Inter Province",
		TradeEnums.Level.FOREIGN: "Export"
	}

	for product in TradeEnums.TRADABLE:
		var by_level := {}
		var demand := 0.0

		for province in provinces:
			if province == null or province.data == null:
				continue

			for city_name in province.data.cities:
				var city: City = province.data.cities[city_name]

				if city == null:
					continue

				for sector in city.economy.sectors.values():
					demand += sector.demand.get(product, 0.0)

					if sector.type == product:
						for level in sector.sold:
							var level_name: String = level_names.get(
								level,
								"Unknown"
							)

							by_level[level_name] = (
								by_level.get(level_name, 0.0)
								+ sector.sold[level]
							)

		print("[Trade] %s | procura total %.1f | vendas por nível %s" % [
			Economy.display_name(product),
			demand,
			by_level
		])
