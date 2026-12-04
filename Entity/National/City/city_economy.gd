class_name CityEconomy
extends RefCounted

var sectors: Dictionary[EconomyEnums.Sector, EconomySector] = {}


# Gera os setores da cidade e, depois, a ownership de cada um
func generate(
	population: float,
	traits: Array,
	specializations: Array[SectorSpecialization],
	rng: RandomNumberGenerator,
	demographics: CityDemographics = null,
	province_traits: Array = []
) -> void:

	sectors.clear()

	var prevalence_by_sector := {}

	for spec in specializations:
		prevalence_by_sector[spec.sector] = spec.prevalence

	for s in EconomyEnums.Sector.values():
		var suit := SectorSuitability.get_suitability(traits, s)

		if suit <= 0.0:
			if prevalence_by_sector.has(s):
				push_warning(
					"Specialization on %s ignored: suitability is 0"
					% EconomyEnums.Sector.keys()[s]
				)
			continue

		var prevalence: float = (
			prevalence_by_sector[s]
			if prevalence_by_sector.has(s)
			else rng.randf_range(1.0, 1.3)
		)

		# Obter os dados do ficheiro .tres correspondente
		var data := EconomicSectorDatabase.get_data(s)

		if data == null:
			push_warning(
				"No EconomicSectorData found for %s"
				% EconomyEnums.Sector.keys()[s]
			)
			continue

		# Criar o setor utilizando os seus dados
		var sector := EconomySector.new(data)

		sector.size = Economy.roll_size(
			population,
			s,
			suit,
			prevalence,
			rng
		)

		sectors[s] = sector

	# Ownership inicial
	# Executado depois de todos os tamanhos para não alterar o RNG deles
	for s in sectors:
		var sector := sectors[s]

		var shifts := OwnershipMods.compute(
			s,
			sector.data.class_ownership,
			traits,
			demographics,
			province_traits
		)

		var shares := SectorOwnership.generate(
			sector.data,
			demographics,
			rng,
			shifts
		)

		# Substituir os valores base pelos valores normalizados
		sector.ownership.clear()

		for owner in shares:
			sector.ownership[owner] = shares[owner]


func get_sector(type: EconomyEnums.Sector) -> EconomySector:
	return sectors.get(type)


func has_sector(type: EconomyEnums.Sector) -> bool:
	return sectors.has(type)


func total_size() -> float:
	var total := 0.0

	for sector in sectors.values():
		total += sector.size

	return total
