class_name TradeEnums
extends RefCounted

# Níveis de mercado, do mais próximo ao mais distante
enum Level { CITY, PROVINCE, COUNTRY, FOREIGN }

# Um turno = 2 semanas; os dados dos .tres são mensais
const TURN_FRACTION := 0.5
# Preços externos relativos ao base_price do setor (provisório)
const EXPORT_PRICE_FACTOR := 0.8
const IMPORT_PRICE_FACTOR := 1.2
# Fração da procura por satisfazer que o estrangeiro consegue cobrir
const IMPORT_CAP := 1.0
# Multiplicador do distribution_cost_per_unit por nível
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
