class_name Economy

const BASELINE_WEIGHT := {
	EconomyEnums.Sector.AGRICULTURE: 0.8,
	EconomyEnums.Sector.HEAVY_INDUSTRY: 0.25,
	EconomyEnums.Sector.FINANCE: 0.15,
	EconomyEnums.Sector.TRANSPORTATION: 0.25,
	EconomyEnums.Sector.MINING_RAW_MATERIALS: 0.2,
	EconomyEnums.Sector.TRADE_SERVICES: 0.5,
	EconomyEnums.Sector.ARMS_INDUSTRY: 0.1,
	EconomyEnums.Sector.MANUFACTURING: 0.4,
	EconomyEnums.Sector.FISHING: 0.1,
	EconomyEnums.Sector.PORTUARY: 0.1,
	EconomyEnums.Sector.CIVIL_ENGINEERING: 0.15,
}


# Nome do setor para mostrar na UI
static func display_name(type: EconomyEnums.Sector) -> String:
	match type:
		EconomyEnums.Sector.AGRICULTURE: return "Agriculture"
		EconomyEnums.Sector.HEAVY_INDUSTRY: return "Heavy Industry"
		EconomyEnums.Sector.FINANCE: return "Finance"
		EconomyEnums.Sector.TRANSPORTATION: return "Transportation"
		EconomyEnums.Sector.MINING_RAW_MATERIALS: return "Mining & Raw Materials"
		EconomyEnums.Sector.TRADE_SERVICES: return "Trade & Services"
		EconomyEnums.Sector.ARMS_INDUSTRY: return "Arms Industry"
		EconomyEnums.Sector.MANUFACTURING: return "Manufacturing"
		EconomyEnums.Sector.FISHING: return "Fishing"
		EconomyEnums.Sector.PORTUARY: return "Portuary"
		EconomyEnums.Sector.CIVIL_ENGINEERING: return "Civil Engineering"

	return "Unknown"


static func economic_scale(total_population: float) -> float:
	return 100.0 * pow(total_population / 10000.0, 0.8)


static func base_size(pop: float, sector: EconomyEnums.Sector, suitability: float) -> float:
	return economic_scale(pop) * BASELINE_WEIGHT[sector] * suitability


static func size_potential(
	pop: float,
	sector: EconomyEnums.Sector,
	suitability: float,
	prevalence: float
) -> float:
	return base_size(pop, sector, suitability) * prevalence


static func roll_size(
	pop: float,
	sector: EconomyEnums.Sector,
	suitability: float,
	prevalence: float,
	rng: RandomNumberGenerator = null
) -> float:
	var lo := base_size(pop, sector, suitability)
	var hi := size_potential(pop, sector, suitability, prevalence)

	if rng == null:
		return randf_range(lo, hi)

	return rng.randf_range(lo, hi)
