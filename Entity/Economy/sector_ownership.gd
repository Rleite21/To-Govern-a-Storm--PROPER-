
class_name SectorOwnership
extends RefCounted

# Quando as public companies existirem, passa a true
const PUBLIC_ENABLED := false

const NOISE := 0.15
const PRESENCE_FULL := 0.02


static func generate(
	data: EconomicSectorData,
	demographics: CityDemographics,
	rng: RandomNumberGenerator,
	shifts: Dictionary = {}
) -> Dictionary:

	var base := data.class_ownership
	var weights := {}
	var total := 0.0

	for owner in OwnershipEnums.Owner.values():
		var noise := 1.0 + rng.randf_range(-NOISE, NOISE)

		if owner == OwnershipEnums.Owner.PUBLIC_COMPANIES and not PUBLIC_ENABLED:
			continue

		var points: float = base.get(owner, 0.0) + shifts.get(owner, 0.0)

		if points <= 0.0:
			continue

		var w: float = points * noise

		if OwnershipEnums.is_social_class(owner):
			w *= _presence(owner, demographics)

		if w <= 0.0:
			continue

		weights[owner] = w
		total += w

	if total <= 0.0:
		return _fallback(demographics)

	var result := {}

	for owner in weights:
		result[owner] = weights[owner] / total

	return result


static func _presence(
	owner: OwnershipEnums.Owner,
	demographics: CityDemographics
) -> float:

	if demographics == null:
		return 1.0

	var share := demographics.get_class_share(
		int(owner) as SocialClassEnums.Type
	)

	return clampf(share / PRESENCE_FULL, 0.0, 1.0)


static func _fallback(demographics: CityDemographics) -> Dictionary:

	if demographics == null or demographics.social_classes.is_empty():
		return {}

	var best = null

	for type in demographics.social_classes:
		if best == null or demographics.social_classes[type].population > demographics.social_classes[best].population:
			best = type

	return {OwnershipEnums.from_class(best): 1.0}
