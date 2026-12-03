--!strict
-- Sons du jeu, lus dans Config.Sounds (0 = silence). Les boucles changent de volume en douceur.
-- API : Sfx.play(name, pitch?), Sfx.loop(name, volume)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage.Shared.Config)

local FADE = 2 -- secondes de fondu des boucles

local Sfx = {}

local loops: { [string]: Sound } = {}

local function id(name: string): number
	return (Config.Sounds :: any)[name] or 0
end

function Sfx.play(name: string, pitch: number?)
	local soundId = id(name)
	if soundId == 0 then
		return
	end
	local sound = Instance.new("Sound")
	sound.SoundId = `rbxassetid://{soundId}`
	sound.Volume = Config.SoundVolume.Effects
	sound.PlaybackSpeed = pitch or 1
	sound.Parent = SoundService
	sound.Ended:Once(function()
		sound:Destroy()
	end)
	sound:Play()
end

-- Règle le volume d'une boucle (0 = arrêt en fondu). La boucle est créée au premier appel.
function Sfx.loop(name: string, volume: number)
	local soundId = id(name)
	if soundId == 0 then
		return
	end
	local sound = loops[name]
	if not sound then
		if volume <= 0 then
			return
		end
		sound = Instance.new("Sound")
		sound.Name = name
		sound.SoundId = `rbxassetid://{soundId}`
		sound.Looped = true
		sound.Volume = 0
		sound.Parent = SoundService
		loops[name] = sound
	end
	if volume > 0 and not sound.IsPlaying then
		sound:Play()
	end
	TweenService:Create(sound, TweenInfo.new(FADE), { Volume = volume }):Play()
end

return Sfx
