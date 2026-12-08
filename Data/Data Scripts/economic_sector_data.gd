class_name EconomicSectorData
extends Resource

@export_group("Identification")
@export var sector: EconomyEnums.Sector
@export var id: int

@export_group("Base Statistics")
@export var baseline_weight: float = 0.0
@export var base_strength: float = 1.0

@export_group("Labour Requirements")
@export var required_labour: Dictionary[SocialClassEnums.Type, float] = {}

@export_group("Production & Distribution")
@export var sector_type: EconomyEnums.Sector_Type
@export var base_price: float = 1.0
@export var required_raw_materials: Dictionary[EconomyEnums.Sector, float] = {}
@export var distribution_cost_per_unit: float = 1.0

@export_group("Property & Distribution")
@export var class_ownership: Dictionary[SocialClassEnums.Type, float] = {}
@export var base_wage: float = 1.0
@export var dividends: float

@export_group("Sector Interactions")
@export var preferred_customers: Dictionary[EconomyEnums.Sector, float] = {}

@export_group("Growth")
@export var growth_rate: float = 0.01
@export var decay_rate: float = 0.01
