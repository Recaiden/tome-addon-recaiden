newTalent{
	name = "Saw Horror", short_name = "REK_EVOLUTION_GRV_SAW_HORROR", image = "talents/sawfield.png",
	type = {"uber/cunning", 1},
	uber = true,
	require = {
		stat = {cun = 50},
		level = 25,
		birth_descriptors={{"subclass", "Bladekeeper"}},
	},
	is_class_evolution = "Bladekeeper",
	cant_steal = true,
	mode = "sustained",
	drain_steam = 10,
	no_npc_use = true,
	learnAndMaster = function(self, cat, unlocked, mastery)
		self:learnTalentType(cat, unlocked)
		self:setTalentTypeMastery(cat, mastery)
	end,
	getSpeedBoost = function(self, t) return 0.35 end,
	getDamage = function(self, t) return 30 end,
	getPercentInc = function(self, t)
		local t2 = self:getTalentFromId(self.T_KNIFE_MASTERY)
		return math.sqrt(self:getTalentLevel(t2) / 5) / 1.5
	end,
	passives = function(self, t, p)
		self:talentTemporaryValue(t, "sawblade_unity", 1)
	end,
	on_learn = function(self, t)
		t.learnAndMaster(self, "steamtech/physics", true, 1.0)
		t.learnAndMaster(self, "steamtech/chemistry", true, 1.0)
		t.learnAndMaster(self, "steamtech/sawmaiming", false, 1.0)
		game.state.birth.merge_tinkers_data = true
		self:learnTalent(self.T_SMITH, true, 2)
		self:learnTalent(self.T_MECHANICAL, true)
		game.party:learnTinker("STEAMSAW")
	end,
	callbackOnActBase = function(self, t)
		if self:getSteam() < 0.1 then
			self:forceUseTalent(t.id, {ignore_energy=true})
			return
		end
	end,
	activate = function(self, t)
		local ret = { }
		self:talentTemporaryValue(ret, "combat_phys_speed", t:_getSpeedBoost(self))
		return ret
	end,
	deactivate = function(self, t, r)
		return true
	end,
	info = function(self, t)
		return ([[Use advanced orcish technology in pursuit of ever greater cutting power.

Steamsaws count as knives.  Your dagger mastery applies to steamsaws.  
Razor Knife and Knife Storm do substantially increased bleeding damage.
You gain steam in addition to PSI from Dissassemble.

You will learn the tinkering talent trees (Physics and Chemisty) unlocked, and the talents needed to craft your own steamsaws.  You will be able to unlock Sawmaiming with a category point.

Sustain this talent to increase your combat speed by +%d%%.  It will deactivate if you run out of steam.
]]):tformat(t:_getSpeedBoost(self)*100)
	end,
}
