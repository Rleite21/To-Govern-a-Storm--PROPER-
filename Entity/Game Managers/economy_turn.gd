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
	EconomyForeign.run(by_province, all_cities)
	EconomyProduction.finish(all_cities)
	EconomyFinance.run(all_cities)
