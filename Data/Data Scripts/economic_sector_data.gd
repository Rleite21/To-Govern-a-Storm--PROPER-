class_name EconomicSectorData
extends Resource

@export_group("Identification")
@export var sector: EconomyEnums.Sector
@export var id: int

@export_group("Base Statistics")
@export var baseline_weight: float = 0.0 # baseline weight to calculate the size within a city
@export var base_strength: float = 1.0 # resillience to crisis

@export_group("Labour Requirements")
# Amount of workers per unit of size of a given social class
@export var required_labour: Dictionary[SocialClassEnums.Type, float] = {}

@export_group("Production & Distribution")
@export var sector_type: EconomyEnums.Sector_Type
# Preço base de 1 unidade do produto deste setor
@export var base_price: float = 1.0
# Units of each product needed to make 1 unit of this sector's production
@export var required_raw_materials: Dictionary[EconomyEnums.Sector, float] = {}
@export var distribution_cost_per_unit: float = 1.0

@export_group("Property & Redistribution")
@export var class_ownership: Dictionary[SocialClassEnums.Type, float] = {}
@export var wages: Dictionary[SocialClassEnums.Type, float] = {}
@export var dividends: float


@export_group("Sector Interactions")
# Sectors this one sells to; a higher value means a higher priority
@export var preferred_customers: Dictionary[EconomyEnums.Sector, float] = {}

@export_group("Growth")
@export var growth_rate: float = 0.01
@export var decay_rate: float = 0.01
