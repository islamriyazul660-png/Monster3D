extends RefCounted
class_name MonsterEvolution

# প্রতিটি starter-এর তিনটি evolution stage:
# Stage 1 = Level 1, Stage 2 = Level 16, Stage 3 = Level 36
const SPECIES := {
    "pyrokit": {
        "name": "Pyrokit",
        "stages": [
            {"name":"Pyrokit", "level":1, "type":"Fire", "scale":1.0, "model":"res://assets/monsters/pyrokit_01.glb"},
            {"name":"Flarelynx", "level":16, "type":"Fire", "scale":1.35, "model":"res://assets/monsters/pyrokit_02.glb"},
            {"name":"Solardrake", "level":36, "type":"Fire", "scale":1.8, "model":"res://assets/monsters/pyrokit_03.glb"}
        ]
    },
    "aquafin": {
        "name": "Aquafin",
        "stages": [
            {"name":"Aquafin", "level":1, "type":"Water", "scale":1.0, "model":"res://assets/monsters/aquafin_01.glb"},
            {"name":"Tideray", "level":16, "type":"Water", "scale":1.35, "model":"res://assets/monsters/aquafin_02.glb"},
            {"name":"Leviacrest", "level":36, "type":"Water", "scale":1.8, "model":"res://assets/monsters/aquafin_03.glb"}
        ]
    },
    "mossling": {
        "name": "Mossling",
        "stages": [
            {"name":"Mossling", "level":1, "type":"Grass", "scale":1.0, "model":"res://assets/monsters/mossling_01.glb"},
            {"name":"Thornbuck", "level":16, "type":"Grass", "scale":1.35, "model":"res://assets/monsters/mossling_02.glb"},
            {"name":"Elderhorn", "level":36, "type":"Grass", "scale":1.8, "model":"res://assets/monsters/mossling_03.glb"}
        ]
    }
}

static func get_stage(species_id: String, level: int) -> Dictionary:
    if not SPECIES.has(species_id):
        return {}
    var stages: Array = SPECIES[species_id]["stages"]
    var chosen: Dictionary = stages[0]
    for stage in stages:
        if level >= int(stage["level"]):
            chosen = stage
    return chosen

static func get_next_evolution(species_id: String, current_level: int) -> Dictionary:
    if not SPECIES.has(species_id):
        return {}
    for stage in SPECIES[species_id]["stages"]:
        if int(stage["level"]) > current_level:
            return stage
    return {}

static func can_evolve(species_id: String, current_level: int) -> bool:
    return not get_next_evolution(species_id, current_level).is_empty()
