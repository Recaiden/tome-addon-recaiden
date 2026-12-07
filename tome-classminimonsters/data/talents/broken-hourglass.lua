newTalent{
	name = "Animate Blade", short_name = "ANIMATE_BLADE_KEEPER",
	type = {"spell/horror", 1},
	cooldown = 1,
	range = 10,
	direct_hit = true,
	tactical = { ATTACK = 2 },
	action = function(self, t)
		-- Find space
		local x, y = util.findFreeGrid(self.x, self.y, 3, true, {[Map.ACTOR]=true})
		if not x then
			game.logPlayer(self, "Not enough space to invoke!")
			return
		end

		-- Find an actor with that filter
		local m = false
		local no_inven = true
		local list = mod.class.NPC:loadList("/data/general/npcs/horror.lua")
		m = list.DISTORTED_BLADE:clone()
		if m then
			m.exp_worth = 0
			m:resolve()
			m:resolve(nil, true)
			if no_inven then m:forgetInven(m.INVEN_INVEN) end

			m.summoner = self
			m.summon_time = 30

			m.ai_real = m.ai
			m.ai = "summoned"

			game.zone:addEntity(game.level, m, "actor", x, y)
			if not self.player and self.ai_target.actor then m:setTarget(self.ai_target.actor) end
		end

		return true
	end,
	info = function(self, t)
		return ([[Open a hole in space, summoning an animated blade for 15 turns.]]):tformat()
	end,
}


newTalent{
	name = "Broken Hourglass", short_name = "REK_EVOLUTION_GRV_AK_GISHIL", image = "talents/quantum_spike.png",
	type = {"uber/willpower", 1},
	uber = true,
	require = {
		stat = {wil = 50},
		level = 25,
		birth_descriptors={{"subclass", "Bladekeeper"}},
	},
	is_class_evolution = "Bladekeeper",
	cant_steal = true,
	no_npc_use = true,
	tactical = { CLOSEIN = 2, ESCAPE = 2 },
	cooldown = 7,
	range = function(self, t) return 7 end,
	requires_target = true,
	target = function(self, t)
		return {type="hit", nolock=true, range=self:getTalentRange(t)}
	end,
	no_energy = true,
	is_teleport = true,
	getDur = function(self, t) return 15 end,
	getChance = function(self, t) return 25 end,
	passives = function(self, t, p)
	end,
	on_learn = function(self, t)
	end,
	callbackOnCombat = function(self, t, state)
		if self:setProc("broken_hourglass") then return end
		self:setProc("broken_hourglass", 15)
		if self.absorbed_rift then
			self:forceUseTalent(self.T_ANIMATE_BLADE_KEEPER, {ignore_cd=true, ignore_energy=true, force_level=1})
		else
			self:forceUseTalent(self.T_ANIMATE_BLADE, {ignore_cd=true, ignore_energy=true, force_level=1})
		end
	end,
	callbackOnActBase = function(self, t)
		if not self.in_combat then return end
		if not rng.percent(t.getChance(self, t)) then return end
		self:forceUseTalent(self.T_ANIMATE_BLADE, {ignore_cd=true, ignore_energy=true, force_level=1})
	end,
	callbackOnWear = function(self, t, o, bypass_set)
		if not o.define_as == "BLADE_RIFT" then return end
		local rift_o, rift_item, rift_inven_id = self:findInAllInventoriesBy("define_as", "BLADE_RIFT")
		if rift_o and rift_inven_id and rift_item then
			self:removeObject(rift_inven_id, rift_item, true)
			rift_o:removed()

			game.bignews:saySimple(180, "#AQUAMARINE#As you touch the bladed rift, it unravels and you absorb its power!")
			game.logPlayer(self, "As you touch the bladed rift, it unravels and you absorb its power!")


			self.absorbed_rift = true
			self:learnTalent(Talents.T_ANIMATE_BLADE, 5)
			self:addTemporaryValue("talent_cd_reduction", { [Talents.T_ANIMATE_BLADE] = -7 })
			self:addTemporaryValue("on_melee_hit", { [DamageType.PHYSICALBLEED]=25} )
			self:addTemporaryValue("melee_project", { [DamageType.PHYSICALBLEED]=25} )
			self:addTemporaryValue("resists", { [DamageType.TEMPORAL]=15} )			
		end
	end,
	action = function(self, t)
		local tg = self:getTalentTarget(t)
		local x, y, target = self:getTarget(tg)
		if not x or not y then return nil end
		if not self:hasLOS(x, y) or game.level.map:checkEntity(x, y, Map.TERRAIN, "block_move") then
			game.logPlayer(self, "You do not have line of sight.")
			return nil
		end
		local _ _, x, y = self:canProject(tg, x, y)
		
		game.level.map:particleEmitter(self.x, self.y, 1, "temporal_teleport")
		if not self:teleportRandom(x, y, 0) then
			game.logSeen(self, "%s's space-time folding fizzles!", self:getName():capitalize())
		else
			game.logSeen(self, "%s emerges from a space-time rift!", self:getName():capitalize())
			game.level.map:particleEmitter(self.x, self.y, 1, "temporal_teleport")
		end
	
		game:playSoundNear(self, "talents/teleport")
		return true
	end,
	info = function(self, t)
		return ([[You have learned to wield a blade with such finesse that you can cut through time and space.

When you enter combat you summon an animated blade through a rift to fight alongside you for %d turns.  There is a %d%% chance to summon another each turn.

Activate this talent to cut through space, teleporting up to %d tiles away with perfect accuracy.%s]]):tformat(t:_getDur(self), t:_getChance(self), self:getTalentRange(t), self.absorbed_rift and [[

The blade you summon at the start of combat will be Distorted with additional powers.]] or "")
	end,
}
