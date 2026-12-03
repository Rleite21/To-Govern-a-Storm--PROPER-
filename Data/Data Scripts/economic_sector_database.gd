
class_name EconomicSectorDatabase
extends RefCounted


const DATA := {
	Economy.Sector.AGRICULTURE:
		preload("res://Data/tres/Sectors/Agriculture.tres"),

	Economy.Sector.HEAVY_INDUSTRY:
		preload("res://Data/tres/Sectors/Heavy_Industry.tres"),

	Economy.Sector.FINANCE:
		preload("res://Data/tres/Sectors/Finance.tres"),

	Economy.Sector.TRANSPORTATION:
		preload("res://Data/tres/Sectors/Transportation.tres"),

	Economy.Sector.MINING_RAW_MATERIALS:
		preload("res://Data/tres/Sectors/Mining_Raw_Materials.tres"),

	Economy.Sector.TRADE_SERVICES:
		preload("res://Data/tres/Sectors/Trade_Services.tres"),

	Economy.Sector.ARMS_INDUSTRY:
		preload("res://Data/tres/Sectors/Arms_Industry.tres"),

	Economy.Sector.MANUFACTURING:
		preload("res://Data/tres/Sectors/Manufacturing.tres"),

	Economy.Sector.FISHING:
		preload("res://Data/tres/Sectors/Fishing.tres"),

	Economy.Sector.PORTUARY:
		preload("res://Data/tres/Sectors/Portuary.tres"),

	Economy.Sector.CIVIL_ENGINEERING:
		preload("res://Data/tres/Sectors/Civil_Engineering.tres")
}


static func get_data(sector: Economy.Sector) -> EconomicSectorData:
	return DATA.get(sector) as EconomicSectorData
