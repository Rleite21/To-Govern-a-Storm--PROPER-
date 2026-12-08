class_name TradeEnums
extends RefCounted

enum Level { CITY, PROVINCE, COUNTRY, FOREIGN }

const TURN_FRACTION := 0.5
const EXPORT_PRICE_FACTOR := 1.0
const IMPORT_PRICE_FACTOR := 1.0
const IMPORT_CAP := 0.80
const TRANSPORT_PER_SIZE := 3.0
const PORT_PER_SIZE := 5.0
const DISTRIBUTION_RATE := 0.05

const TRANSPORT_MULT := {
	Level.CITY: 0.0,
	Level.PROVINCE: 1.0,
	Level.COUNTRY: 2.0,
	Level.FOREIGN: 3.0,
}

const TRADABLE: Array = [
	EconomyEnums.Sector.AGRICULTURE,
	EconomyEnums.Sector.HEAVY_INDUSTRY,
	EconomyEnums.Sector.MINING_RAW_MATERIALS,
	EconomyEnums.Sector.MANUFACTURING,
	EconomyEnums.Sector.FISHING,
]


static func is_tradable(sector: int) -> bool:
	return sector in TRADABLE


static func shortage_debuff(shortage: float) -> float:
	if shortage <= 0.001:
		return 0.0
	if shortage <= 1.0 / 3.0:
		return 0.25
	if shortage <= 2.0 / 3.0:
		return 0.5
	return 0.75
