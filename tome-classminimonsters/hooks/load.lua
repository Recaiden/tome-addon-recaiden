local class = require"engine.class"
local ActorTemporaryEffects = require "engine.interface.ActorTemporaryEffects"
local Birther = require "engine.Birther"
local DamageType = require "engine.DamageType"
local Talents = require "engine.interface.ActorTalents"
local Zone = require "engine.Zone"
local Map = require "engine.Map"

class:bindHook("ToME:load", function(self, data)
  Talents:loadDefinition('/data-classminimonsters/talents/talents.lua')
  ActorTemporaryEffects:loadDefinition('/data-classminimonsters/effects.lua')
  Birther:loadDefinition("/data-classminimonsters/birth/classes/wilder.lua")
	Birther:loadDefinition("/data-classminimonsters/birth/classes/psionic.lua")
  DamageType:loadDefinition("/data-classminimonsters/damage_types.lua")
end)

-- class:bindHook("Entity:loadList", function(self, data)
-- 		  if data.file == "/data/general/objects/world-artifacts.lua" then
-- 		     self:loadList("/data-classminimonsters/world-artifacts.lua", data.no_default, data.res, data.mod, data.loaded)
-- 		  end
-- 			if data.file == "/data/general/objects/egos/bow.lua" then
-- 		     self:loadList("/data-classminimonsters/egos-bow.lua", data.no_default, data.res, data.mod, data.loaded)
-- 		  end
-- end)
