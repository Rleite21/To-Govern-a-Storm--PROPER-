class_name EconomyLogistics
extends RefCounted

const EPS := 0.0001

var port_cap: Dictionary = {}
var port_left: Dictionary = {}
var transport_cap: Dictionary = {}
var transport_left: Dictionary = {}
var port_of: Dictionary = {}
var ports: Array = []


static func build(all_cities: Array) -> EconomyLogistics:
	var l := EconomyLogistics.new()

	for city in all_cities:
		var port: EconomySector = city.economy.get_sector(EconomyEnums.Sector.PORTUARY)
		var transport: EconomySector = city.economy.get_sector(EconomyEnums.Sector.TRANSPORTATION)

		l.port_cap[city] = 0.0
		l.transport_cap[city] = 0.0
		if port != null:
			l.port_cap[city] = port.size * TradeEnums.PORT_PER_SIZE * TradeEnums.TURN_FRACTION
		if transport != null:
			l.transport_cap[city] = transport.size * TradeEnums.TRANSPORT_PER_SIZE * TradeEnums.TURN_FRACTION

		l.port_left[city] = l.port_cap[city]
		l.transport_left[city] = l.transport_cap[city]

		if l.port_cap[city] > EPS:
			l.ports.append(city)

	for city in all_cities:
		if not l.is_port(city):
			l.port_of[city] = l._nearest_port(city)

	return l


func has_ports() -> bool:
	return not ports.is_empty()


func is_port(city: City) -> bool:
	return port_cap.get(city, 0.0) > EPS


func budget(city: City) -> float:
	if ports.is_empty():
		return 0.0
	if is_port(city):
		return port_left[city]
	var port: City = port_of[city]
	return minf(port_left[port], transport_left[city] + transport_left[port])


func spend(city: City, amount: float) -> void:
	if is_port(city):
		port_left[city] -= amount
		return

	var port: City = port_of[city]
	port_left[port] -= amount

	var own := minf(amount, transport_left[city])
	transport_left[city] -= own
	transport_left[port] -= amount - own


func priority_order(by_province: Array) -> Array:
	var order: Array = _rank(by_province, true)
	order.append_array(_rank(by_province, false))
	return order


func _rank(by_province: Array, want_port: bool) -> Array:
	var lists: Array = []

	for cities in by_province:
		var list: Array = cities.filter(func(c): return is_port(c) == want_port)
		list.sort_custom(func(a, b): return transport_cap[a] > transport_cap[b])
		if not list.is_empty():
			lists.append(list)

	var result: Array = []
	var rank := 0

	while true:
		var batch: Array = []
		for list in lists:
			if rank < list.size():
				batch.append(list[rank])
		if batch.is_empty():
			break
		batch.sort_custom(func(a, b): return transport_cap[a] > transport_cap[b])
		result.append_array(batch)
		rank += 1

	return result


func _nearest_port(city: City) -> City:
	var best: City = null
	var best_dist := INF

	for port in ports:
		var d: float = city.global_position.distance_to(port.global_position)
		if d < best_dist:
			best_dist = d
			best = port

	return best
