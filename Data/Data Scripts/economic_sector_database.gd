class_name EconomicSectorDatabase
extends RefCounted


const DATA := {
	EconomyEnums.Sector.AGRICULTURE:
		preload("res://Data/tres/Sectors/Agriculture.tres"),

	EconomyEnums.Sector.HEAVY_INDUSTRY:
		preload("res://Data/tres/Sectors/Heavy_Industry.tres"),

	EconomyEnums.Sector.FINANCE:
		preload("res://Data/tres/Sectors/Finance.tres"),

	EconomyEnums.Sector.TRANSPORTATION:
		preload("res://Data/tres/Sectors/Transportation.tres"),

	EconomyEnums.Sector.MINING_RAW_MATERIALS:
		preload("res://Data/tres/Sectors/Mining_Raw_Materials.tres"),

	EconomyEnums.Sector.TRADE_SERVICES:
		preload("res://Data/tres/Sectors/Trade_Services.tres"),

	EconomyEnums.Sector.ARMS_INDUSTRY:
		preload("res://Data/tres/Sectors/Arms_Industry.tres"),

	EconomyEnums.Sector.MANUFACTURING:
		preload("res://Data/tres/Sectors/Manufacturing.tres"),

	EconomyEnums.Sector.FISHING:
		preload("res://Data/tres/Sectors/Fishing.tres"),

	EconomyEnums.Sector.PORTUARY:
		preload("res://Data/tres/Sectors/Portuary.tres"),

	EconomyEnums.Sector.CIVIL_ENGINEERING:
		preload("res://Data/tres/Sectors/Civil_Engineering.tres")
}


static func get_data(sector: EconomyEnums.Sector) -> EconomicSectorData:
	return DATA.get(sector) as EconomicSectorData
