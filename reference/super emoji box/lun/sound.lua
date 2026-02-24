--[[
  Module responsible for playing a specific sound.
  Sounds should be attached to a soung tag, which can be created by calling lun:sound_tag(name, volume, pitch).
  Sound tags can be accessed via lun.sound_tags.name. So for example:
    lun:sound_tag('sfx', 0.5)
    jump_sound = sound('assets/jump.ogg', lun.sound_tags.sfx)
  Will create the "jump_sound" object attached to the "sfx" sound tag, which was initialized at 0.5 volume,
  which means that all sounds with the 'sfx' tag will be played with their volume multiplied by 0.5.
]]--
sound = class:class_new()
function sound:_sound(filename, sound_tag) -- this is named _sound as otherwise it collides with the lun.sound function.
  self.tags.sound = true
  self.sound_tag = sound_tag
  local info = love.filesystem.getInfo(filename)
  self.sound_source = love.audio.newSource(filename, 'static')
  self.sound_instances = {}
  table.insert(lun.sounds, self)
  return self
end

--[[
  Updates this object's sound state.
  This removes instances that are not playing, and sets all instances' volume/pitch.
  Setting the pitch every frame, especially, is useful if you want to slow down or speed up all sounds when something happens.
  You can use "lun:sound_tag_set_pitch 'sfx', 0.5" and this will set all sounds attached to the 'sfx' tag to 0.5 pitch.
  More generally, if you want to, for instance, slow down everything by a certain amount whenever the player gets hit:
    lun:slow(0.5, 0.5) -- slows everything to 0.5 linearly increasing to 1 during 0.5 seconds
  And then in some update function somewhere:
    lun:sound_tag_set_pitch('sfx', lun.slow_amount)
    lun:sound_tag_set_pitch('music', lun.slow_amount)
  And this would match lun's slow function with sounds and music.
]]--
function sound:sound_update(dt)
  for i = #self.sound_instances, 1, -1 do
    if not self.sound_instances[i].instance:isPlaying() then
      table.remove(self.sound_instances, i)
    end
  end
  for _, instance in ipairs(self.sound_instances) do
    instance.instance:setVolume(instance.volume*self.sound_tag.volume)
    instance.instance:setPitch(instance.pitch*self.sound_tag.pitch)
  end
end

--[[
  Plays a sound.
  This is supposed to play short sounds that don't loop. If you want looping sounds use the music_player module instead.
  Offset is the amount of time in seconds from the start that the sound starts playing from.
  Examples:
    lun:sound('jump', 'assets/jump.ogg', lun.sound_tags.sfx)
    lun.sounds.jump:sound_play(0.5)
]]--
function sound:sound_play(volume, pitch, offset)
  local instance = self.sound_source:clone()
  instance:setVolume((volume or 1)*(self.sound_tag and self.sound_tag.volume or 1))
  instance:setPitch(pitch or 1)
  if offset then instance:seek(offset, 'seconds') end
  instance:play()
  table.insert(self.sound_instances, {instance = instance, volume = volume or 1, pitch = pitch or 1})
  return instance
end

--[[
  Sets the volume for all active instances of this sound.
  Example:
    sounds.jump:sound_set_volume(0)
]]--
function sound:sound_set_volume(volume)
  for _, instance in ipairs(self.sound_instances) do
    instance.volume = volume or 1
  end
end

--[[
  Sets the pitch for all active instances of this sound.
  Similarly to what was mentioned in the comments for sound_update, use this to slow down all instance of a specific sound.
  Example:
    sounds.jump:sound_set_pitch(0.5)
]]--
function sound:sound_set_pitch(pitch)
  for _, instance in ipairs(self.sound_instances) do
    instance.pitch = pitch or 1
  end
end
