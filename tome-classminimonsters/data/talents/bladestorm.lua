newTalent{
	name = "Razor Knife", short_name = "REK_GRV_KNIFE",
	type = {"psionic/bladestorm", 1},	require = cun_req1,	points = 5,
	psi = 8,
	cooldown = 8,
	range = 7,
	random_ego = "attack",
	tactical = { ATTACK = {PHYSICAL = 2} },
	direct_hit = true,
	requires_target = true,
	target = function(self, t)
		return {type="beam", range=self:getTalentRange(t), talent=t}
	end,
	message = function(self) if self:knowTalent(self.T_REK_EVOLUTION_GRV_SAW_HORROR) then return _t"@Source@ uses Razor Saw." else return _t"@Source@ uses Razor Knife." end end,
	getDamageWeapon = function(self, t) return self:combatTalentWeaponDamage(t, 1.0, 1.25) end,
	getDamageBleed = function(self, t)
		if self:knowTalent(self.T_REK_EVOLUTION_GRV_SAW_HORROR) then
			return self:combatTalentMindDamage(t, 30, 300)
		end
		return self:combatTalentMindDamage(t, 20, 200)
	end,
	on_pre_use = function(self, t, silent)
		local weapon = self:getInven(self.INVEN_PSIONIC_FOCUS) and self:getInven(self.INVEN_PSIONIC_FOCUS)[1]
		if type(weapon) == "boolean" then weapon = nil end
		if not weapon or not weapon.combat or self:attr("disarmed") or (weapon.combat.talented ~= "knife" and not (self.sawblade_unity and weapon.combat.talented == "steamsaw")) then
			if not silent then
				game.logPlayer(self, "You cannot do that without a knife in your telekinetic slot.")
			end
			return false
		end
		return true
	end,
	action = function(self, t)
		local tg = self:getTalentTarget(t)
		local x, y = self:getTarget(tg)
		if not x or not y then return nil end
		local tkweapon = nil
		local dam = t.getDamageWeapon(self, t)
		if self:getInven(self.INVEN_PSIONIC_FOCUS) then
			for i, o in ipairs(self:getInven(self.INVEN_PSIONIC_FOCUS)) do
				if o.combat and not o.archery then
					tkweapon = o.combat
					break
				end
			end
		end
		if not tkweapon then return false end
		if tkweapon.talented ~= "knife" and not (self.sawblade_unity and tkweapon.talented == "steamsaw") then return false end
		
		self:project(tg, x, y, DamageType.BLEED, self:mindCrit(t:_getDamageBleed(self)), {type="bones"})
		self:project(
			tg, x, y,
			function(px, py)
				local target = game.level.map(px, py, Map.ACTOR)
				if not target then return end
				self:attackTargetWith(target, tkweapon, nil, dam)
		end)
		game:playSoundNear(self, "talents/arcane")
		return true
	end,
	info = function(self, t)
		return ([[Launches your telekinetically-wielded knife with intense power doing %d%% damage plus %0.2f bleeding damage to all targets in line.
The bleed damage will increase with Mindpower.]]):tformat(100*t:_getDamageWeapon(self), damDesc(self, DamageType.PHYSICAL, t:_getDamageBleed(self)))
	end,
}

newTalent{
	name = "Call of Steel", short_name = "REK_GRV_KNIFEPULL", image="talents/psionic_pull.png",
	type = {"psionic/bladestorm", 2}, require = cun_req2,	points = 5,
	cooldown = 6,
	psi = 30,
	tactical = { ATTACKAREA = {PHYSICAL = 2}, CLOSEIN = 2},
	requires_target = true,
	range = 5,
	target = function(self, t)
		return {type="ball", range=0, friendlyfire=false, radius=self:getTalentRange(t), talent=t}
	end,
	getChance = function(self, t) return self:combatTalentLimit(t, 0.6, 0.1, 0.3) end,
	callbackOnMeleeAttack = function(self, t, target, hitted, crit, weapon, damtype, mult, dam)
		if not hitted or not weapon then return nil end
		if not target or target.dead then return nil end
		if core.fov.distance(self.x, self.y, target.x, target.y) <= 1 then return nil end
		if not rng.percent(t:_getChance(self)) then return nil end
		local tkweapon = nil
		local dam = t.getDamage(self, t)
		if self:getInven(self.INVEN_PSIONIC_FOCUS) then
			for i, o in ipairs(self:getInven(self.INVEN_PSIONIC_FOCUS)) do
				if o.combat and not o.archery then
					tkweapon = o.combat
					break
				end
			end
		end
		if not tkweapon then return false end
		if self.call_of_steel_recursion then return nil end
		if weapon.talented == "knife" or (self.sawblade_unity and weapon.talented == "steamsaw") then
			self.call_of_steel_recursion = true
			self:attackTargetWith(target, tkweapon, nil, 1.0)
			self.call_of_steel_recursion = nil
		end
	end,
	action = function(self, t)
		local tg = self:getTalentTarget(t)
		local tgts = {}
		self:project(tg, self.x, self.y, function(px, py)
			local target = game.level.map(px, py, Map.ACTOR)
			if not target then return end
			if self:reactionToward(target) < 0 and not tgts[target] then
				tgts[target] = true
				local ox, oy = target.x, target.y
				target:pull(self.x, self.y, 2)
				self:project({type="hit", range=10, friendlyfire=false, talent=t}, target.x, target.y, engine.DamageType.PHYSICAL, self:mindCrit(self:combatTalentMindDamage(t, 20, 120)))
				if target.x ~= ox or target.y ~= oy then game.logSeen(target, "%s is pulled in!", target:getName():capitalize()) end
			end
		end)
		return true
	end,
	info = function(self, t)
		return ([[Pull all foes in radius 5 toward you while dealing %d physical damage.
The damage will increase with your mindpower.

Passively, when you hit a non-adjacent target with a knife attack, you have a %d%% chance to follow up with an attack from your telekinetic weapon.  Throwing knives and razor knife are ranged knife attacks.]]):tformat(damDesc(self, DamageType.PHYSICAL, self:combatTalentMindDamage(t, 20, 120)), t:_getChance(self))
	end,

}

newTalent{
	name = "Knife Storm", short_name = "REK_GRV_KNIFESTORM",
	type = {"psionic/bladestorm", 3},	require = cun_req3,	points = 5,
	psi = 25,
	cooldown = 10,
	tactical = { ATTACKAREA = { PHYSICAL = 2 } },
	range = 3,
	requires_target = true,
	target = function(self, t)
		return {type="ball", range=0, radius=self:getTalentRange(t), selffire=false}
	end,
	message = function(self) if self:knowTalent(self.T_REK_EVOLUTION_GRV_SAW_HORROR) then return _t"@Source@ uses Saw Storm." else return _t"@Source@ uses Knife Storm." end end,
	getDamage = function(self, t)
		if self:knowTalent(self.T_REK_EVOLUTION_GRV_SAW_HORROR) then
			return self:combatTalentMindDamage(t, 25, 120)
		end
		return self:combatTalentMindDamage(t, 15, 85)
	end,
	getDuration = function(self, t) return
		math.floor(self:combatScale(self:combatMindpower(0.05) + self:getTalentLevel(t)/2, 3, 0, 8.33, 5.33))
	end,
	action = function(self, t)
		local vistype = "knifestorm"
		if self:knowTalent(self.T_REK_EVOLUTION_GRV_SAW_HORROR) then
			vistype = "sawstorm"
		end
		-- Add a lasting map effect
		game.level.map:addEffect(self,
			self.x, self.y, t.getDuration(self, t),
			DamageType.PHYSICALBLEED, t.getDamage(self, t),
			self:getTalentRange(t),
			5, nil,
			{type=vistype, args={rad=self:getTalentRange(t)}, only_one=true},
			function(e)
				e.x = e.src.x
				e.y = e.src.y
				return true
			end,
			false
		)
		game:playSoundNear(self, "talents/icestorm")
		return true
	end,
	info = function(self, t)
		local damage = t.getDamage(self, t)
		local duration = t.getDuration(self, t)
		return ([[Accelerate a storm of swirling blades to slice your foes, inflicting %0.1f physical damage and bleeding to anyone within range each turn for %d turns.
The damage and duration will increase with your Mindpower.]]):tformat(damDesc(self, DamageType.PHYSICAL, damage), duration)
	end,
}

newTalent{
	name = "Disassemble", short_name = "REK_GRV_KNIFEMULTIHIT",
	type = {"psionic/bladestorm", 4},	require = cun_req4,	points = 5,
	psi = 20,
	cooldown = 12,
	range = 1,
	is_melee = true,
	requires_target = true,
	target = function(self, t) return {type="hit", range=self:getTalentRange(t)} end,
	tactical = { ATTACK = 4 },
	getDamage = function(self, t) return self:combatTalentWeaponDamage(t, 0.33, 0.66) end,
	getPsiRecover = function(self, t) return self:combatTalentScale(t, 0.5, 2.0) end,
	callbackOnMeleeAttack = function(self, t, target, hitted, crit, weapon, damtype, mult, dam)
		if hitted and weapon then
			--game.logPlayer(self, "[DEBUG] Hit with %s", weapon.talented)
			if weapon.talented == "knife" or (self.sawblade_unity and weapon.talented == "steamsaw") then
				self:incPsi(t:_getPsiRecover(self, t))
				if self:knowTalent(self.T_REK_EVOLUTION_GRV_SAW_HORROR) then
					self:incSteam(t:_getPsiRecover(self, t))
				end
			end
		end
	end,
	action = function(self, t)
		local tg = self:getTalentTarget(t)
		local x, y, target = self:getTarget(tg)
		if not target or not self:canProject(tg, x, y) then return nil end

		local shield, shield_combat = self:hasShield()
		local weapon = self:hasMHWeapon() and self:hasMHWeapon().combat or self.combat
		local tkweapon = nil
		local dam = t.getDamage(self, t)
		if self:getInven(self.INVEN_PSIONIC_FOCUS) then
			for i, o in ipairs(self:getInven(self.INVEN_PSIONIC_FOCUS)) do
				if o.combat and not o.archery then
					tkweapon = o.combat
					break
				end
			end
		end
		self:attr("use_psi_combat", 1)
		for i = 1, 4 do
			if not shield then
				self:attackTarget(target, DamageType.PHYSICALBLEED, dam, true)
			else
				self:attackTargetWith(target, weapon, DamageType.PHYSICALBLEED, dam)
				self:attackTargetWith(target, shield_combat, DamageType.PHYSICALBLEED, dam)
			end
			if tkweapon then
				self:attackTargetWith(target, tkweapon, DamageType.PHYSICALBLEED, dam)
			end
		end
		self:attr("use_psi_combat", -1)
		return true
	end,

	info = function(self, t)
		return ([[Cut an enemy apart with a series of fast blows; you strike four times each with your main weapon, off weapon or shield, and telekinetic weapon for %d%% physical damage and bleed them for half as much over 5 turns.

Passively, when you hit an enemy with a knife attack, you gain %0.1f psi.  Daggers, throwing knives, and razor knife are knife attacks.]]):format(100*t.getDamage(self, t), t:_getPsiRecover(self))
	end,
}
