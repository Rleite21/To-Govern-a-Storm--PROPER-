class_name EconomyDebug
extends RefCounted


static func print_all(provinces: Array) -> void:
	var cities := _cities(provinces)

	print("")
	print("==================== ECONOMIA ====================")
	print("Cidades: %d | Portos: %d" % [cities.size(), EconomyForeign.port_count])

	_print_flow(cities)
	_print_imports()
	_print_health(cities)
	_print_finance(cities)
	print("==================================================")


static func _cities(provinces: Array) -> Array:
	var result: Array = []

	for province in provinces:
		if province == null or province.data == null:
			continue
		for city_name in province.data.cities:
			var city: City = province.data.cities[city_name]
			if city != null and not city.economy.sectors.is_empty():
				result.append(city)

	return result


static func _print_flow(cities: Array) -> void:
	print("")
	print("--- Fluxo por produto (unidades por turno) ---")
	print(_t("Produto", 24) + _h("Oferta") + _h("Procura") + _h("Cidade") + _h("Provincia")
		+ _h("Pais") + _h("Export") + _h("Perdido") + _h("Import") + _h("Falta"))

	var warnings: Array = []

	for product in TradeEnums.TRADABLE:
		var supply := 0.0
		var demand := 0.0
		var sold := [0.0, 0.0, 0.0, 0.0]
		var received := [0.0, 0.0, 0.0, 0.0]

		for city in cities:
			for sector in city.economy.sectors.values():
				demand += sector.demand.get(product, 0.0)
				for level in range(4):
					received[level] += sector.received.get(product, {}).get(level, 0.0)
				if sector.type == product:
					supply += sector.supply
					for level in range(4):
						sold[level] += sector.sold.get(level, 0.0)

		var total_sold: float = sold[0] + sold[1] + sold[2] + sold[3]
		var total_received: float = received[0] + received[1] + received[2] + received[3]
		var product_name := Economy.display_name(product)

		print(_t(product_name, 24) + _n(supply) + _n(demand) + _n(sold[0]) + _n(sold[1])
			+ _n(sold[2]) + _n(sold[3]) + _n(supply - total_sold) + _n(received[3])
			+ _n(demand - total_received))

		var internal_sold: float = sold[0] + sold[1] + sold[2]
		var internal_received: float = received[0] + received[1] + received[2]
		if absf(internal_sold - internal_received) > 0.5:
			warnings.append("%s: vendido internamente %.1f != recebido internamente %.1f" % [product_name, internal_sold, internal_received])

		var got: float = EconomyForeign.stats.get(product, {}).get("got", 0.0)
		if absf(received[3] - got) > 0.5:
			warnings.append("%s: importado nos setores %.1f != EconomyForeign %.1f (EconomyTrade._foreign ainda ativo?)" % [product_name, received[3], got])

		if supply - total_sold < -0.5:
			warnings.append("%s: vendeu mais do que a oferta (%.1f)" % [product_name, total_sold - supply])

	if warnings.is_empty():
		print("Verificacoes: OK")
	else:
		for w in warnings:
			print("AVISO: " + w)


static func _print_imports() -> void:
	print("")
	print("--- Importacao (quota e logistica) ---")
	print(_t("Produto", 24) + _h("Cap") + _h("Pedido") + _h("Importado") + _h("Uso cap %"))

	for product in EconomyForeign.stats:
		var s: Dictionary = EconomyForeign.stats[product]
		var use: float = s["got"] / s["cap"] * 100.0 if s["cap"] > 0.0 else 0.0
		print(_t(Economy.display_name(product), 24) + _n(s["cap"]) + _n(s["asked"])
			+ _n(s["got"]) + _n(use))


static func _print_health(cities: Array) -> void:
	var total := 0
	var lacking := 0
	var eff_sum := 0.0
	var tiers := [0, 0, 0, 0]

	for city in cities:
		for sector in city.economy.sectors.values():
			total += 1
			eff_sum += sector.efficiency
			if sector.lacks_raw_materials:
				lacking += 1
			tiers[int(TradeEnums.shortage_debuff(sector.shortage) * 4.0)] += 1

	print("")
	print("--- Saude dos setores ---")
	print("Setores: %d | Em falta: %d (%.1f%%) | Efficiency media: %.2f"
		% [total, lacking, float(lacking) / maxf(total, 1) * 100.0, eff_sum / maxf(total, 1)])
	print("Debuff: 0%%: %d | -25%%: %d | -50%%: %d | -75%%: %d" % tiers)

static func _print_finance(cities: Array) -> void:
	var totals := {}

	for city in cities:
		for sector in city.economy.sectors.values():
			if not totals.has(sector.type):
				totals[sector.type] = {"rev": 0.0, "inputs": 0.0, "wages": 0.0, "profit": 0.0, "loss": 0, "n": 0, "eff": 0.0}
			var t: Dictionary = totals[sector.type]
			t["rev"] += sector.revenue
			t["inputs"] += sector.input_cost
			t["wages"] += sector.wage_bill
			t["profit"] += sector.profit
			t["eff"] += sector.efficiency
			t["n"] += 1
			if sector.profit < 0.0:
				t["loss"] += 1

	print("")
	print("--- Lucro por setor (por turno) ---")
	print(_t("Setor", 24) + _h("Receita") + _h("Inputs") + _h("Salarios") + _h("Lucro") + _h("Em perda") + _h("Effic."))

	for type in totals:
		var t: Dictionary = totals[type]
		print(_t(Economy.display_name(type), 24) + _n(t["rev"]) + _n(t["inputs"])
			+ _n(t["wages"]) + _n(t["profit"]) + _h("%d/%d" % [t["loss"], t["n"]])
			+ _h("%.2f" % (t["eff"] / t["n"])))

static func _t(text: String, width: int) -> String:
	return text.rpad(width)


static func _h(text: String) -> String:
	return text.lpad(10)


static func _n(value: float) -> String:
	return ("%.0f" % value).lpad(10)
