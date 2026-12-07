local Particles = require "engine.Particles"

newBirthDescriptor{
   type = "subclass",
   name = "Bladekeeper",
   locked = function() return profile.mod.allow_build.psionic_mindslayer end,
	 locked_desc = _t"A thought can inspire; a thought can kill. After centuries of oppression, years of imprisonment, a thought shall break us free and vengeance will strike from our darkest dreams.",	 
   desc = {
		 _t"Bladekeepers specialize in direct and lethal application of telekinetic weaponry.",
		_t"When they do battle, they will rely on telekinetically-wielded weapons hewing nearby foes at the speed of thought, inflicting death by a thousand cuts.",
		_t"Their most important stat is: Cunning",
		_t"#GOLD#Stat modifiers:",
		_t"#GOLD#Stat modifiers:",
		_t"#LIGHT_BLUE# * +1 DEX, +3 WIL, +5 CUN",
		_t"#GOLD#Life per level:#LIGHT_BLUE# -1",
   },
   power_source = {arcane=true, technique=true, nature=true},
   stats = { str=1, cun=5, wil=3, },
   talents_types = {
		 --Class
		 --new base talents
		 ["psionic/bladestorm"]={true, 0.3},
		 
		 --old base talents
		 ["technique/duelist"]={true, 0.3},
		 ["technique/throwing-knives"]={true, 0.3},
		 ["psionic/absorption"]={true, 0.3},
		 ["psionic/psi-fighting"]={true, 0.3},

		 --locked @ level 0
		 ["technique/combat-techniques-active"]={false, 0.0},
		 ["cunning/poisons"]={false, 0.3},
		 
		 --advanced talents
		 ["psionic/kinetic-mastery"]={false, 0.3},
		
		 --new generics
		 --old generics
		 ["cunning/lethality"]={true, 0.3},
		 ["psionic/augmented-mobility"]={true, 0.0},
		 ["technique/combat-training"]={true, 0.3}, 
		 ["cunning/survival"]={true, 0.0},
   },
	 birth_example_particles = {
		function(actor) if core.shader.active(4) then local x, y = actor:attachementSpot("back", true) actor:addParticles(Particles.new("shader_wings", 1, {x=x, y=y, life=18, fade=-0.006, deploy_speed=14})) end end,
		function(actor) if core.shader.active(4) then local x, y = actor:attachementSpot("back", true) actor:addParticles(Particles.new("shader_wings", 1, {x=x, y=y, img="sandwings", life=18, fade=-0.006, deploy_speed=14})) end end,
	},
   talents = {
		 [ActorTalents.T_THROWING_KNIVES] = 1,
		 [ActorTalents.T_TELEKINETIC_SMASH] = 1,
		 [ActorTalents.T_KNIFE_MASTERY] = 1,
		 [ActorTalents.T_WEAPON_COMBAT] = 1,
		 [ActorTalents.T_LIGHT_ARMOUR_TRAINING] = 1,
   },
   
   copy = {
		 max_life = 100,
		 resolvers.auto_equip_filters{
			 MAINHAND = {type="weapon", subtype="dagger"},
			 OFFHAND = {type="weapon", subtype="dagger"},
			 BODY = {type="armor", special=function(e) return e.subtype=="light" or e.subtype=="cloth" or e.subtype=="mummy" end},
		 },
		 equipment = resolvers.equipbirth{ id=true,
																			 {type="weapon", subtype="dagger", name="iron dagger", autoreq=true, ego_chance=-1000},
																			 {type="weapon", subtype="dagger", name="iron dagger", autoreq=true, ego_chance=-1000},
																			 {type="weapon", subtype="dagger", name="iron dagger", autoreq=true, ego_chance=-1000, force_inven = "PSIONIC_FOCUS"},
																			 {type="armor", subtype="light", name="rough leather armour", autoreq=true, ego_chance=-1000}
		 },
	 },
   copy_add = {
		 life_rating = -1,
   },
}

-- Add to metaclass
getBirthDescriptor("class", "Psionic").descriptor_choices.subclass["Bladekeeper"] = "allow"
