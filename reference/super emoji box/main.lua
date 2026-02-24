require 'lun.object'

function init()
  lun:engine_start('super emoji box', 640, 360, 2.5, 2.5, 'twitter_emoji', 'rough', true)
  lun:input_bind_all()

  back = object():layer()
  back_2 = object():layer()
  shadow = object():layer()
  game = object():layer()
  game_2 = object():layer()
  front = object():layer()
  front_2 = object():layer()
  effects = object():layer()
  effects_2 = object():layer()
  ui_back = object():layer()
  ui = object():layer()
  ui_2 = object():layer()
  back_2:layer_add_canvas('outline')
  game:layer_add_canvas('outline')
  game_2:layer_add_canvas('outline')
  front:layer_add_canvas('outline')
  front_2:layer_add_canvas('outline')
  effects:layer_add_canvas('outline')
  effects_2:layer_add_canvas('outline')
  front:layer_add_canvas('outline')
  ui:layer_add_canvas('outline')
  ui_2:layer_add_canvas('outline')

  lun:input_bind('left', {'key:left', 'key:a', 'axis:leftx-', 'button:dpleft'})
  lun:input_bind('right', {'key:right', 'key:d', 'axis:leftx+', 'button:dpright'})
  lun:input_bind('up', {'key:up', 'key:w', 'axis:lefty-', 'button:dpup'})
  lun:input_bind('down', {'key:down', 'key:s', 'axis:lefty+', 'button:dpdown'})
  lun:input_bind('action_1', {'key:z', 'key:enter', 'mouse:1', 'button:fleft', 'button:fdown'})
  lun:input_bind('action_2', {'key:x', 'key:escape', 'mouse:2', 'button:fright', 'button:fup'})
  love.mouse.setVisible(false)

  lun:shader('combine', nil, 'assets/combine.frag')
  lun:shader('shadow', nil, 'assets/shadow.frag')
  lun:shader('outline', nil, 'assets/outline.frag')

  lun:image('hit1', 'assets/hit1.png')
  lun:animation_frames('hit1', 'hit1', 96, 48)
  lun:image('slight_smile', 'assets/slight_smile.png')
  lun:image('dash', 'assets/dash.png')
  lun:image('index', 'assets/index.png')
  lun:image('tulip', 'assets/tulip.png')
  lun:image('sheaf', 'assets/sheaf.png')
  lun:image('seedling', 'assets/seedling.png')
  lun:image('blossom', 'assets/blossom.png')
  lun:image('four_leaf_clover', 'assets/four_leaf_clover.png')
  lun:image('hit', 'assets/hit.png')
  lun:image('dagger', 'assets/dagger.png')
  lun:image('a', 'assets/a.png')
  lun:image('b', 'assets/b.png')
  lun:image('c', 'assets/c.png')
  lun:image('d', 'assets/d.png')
  lun:image('e', 'assets/e.png')
  lun:image('f', 'assets/f.png')
  lun:image('g', 'assets/g.png')
  lun:image('h', 'assets/h.png')
  lun:image('i', 'assets/i.png')
  lun:image('j', 'assets/j.png')
  lun:image('k', 'assets/k.png')
  lun:image('l', 'assets/l.png')
  lun:image('m', 'assets/m.png')
  lun:image('n', 'assets/n.png')
  lun:image('o', 'assets/o.png')
  lun:image('p', 'assets/p.png')
  lun:image('q', 'assets/q.png')
  lun:image('r', 'assets/r.png')
  lun:image('s', 'assets/s.png')
  lun:image('t', 'assets/t.png')
  lun:image('u', 'assets/u.png')
  lun:image('v', 'assets/v.png')
  lun:image('w', 'assets/w.png')
  lun:image('x', 'assets/x.png')
  lun:image('y', 'assets/y.png')
  lun:image('z', 'assets/z.png')
  lun:image('star', 'assets/star.png')
  lun:image('alien', 'assets/alien.png')

  lun:font('fusion_pixel_8', 'assets/fusion-pixel-8px-monospaced-latin.ttf', 8)
  lun:font('fusion_pixel_10', 'assets/fusion-pixel-10px-monospaced-latin.ttf', 10)
  lun:font('fusion_pixel_12', 'assets/fusion-pixel-12px-monospaced-latin.ttf', 12)
  lun:font('lana_pixel', 'assets/LanaPixel.ttf', 11)

  lun:sound_tag('sfx', 0.5)
  lun:sound_tag('music', 0.5)
  lun:sound('hop', 'assets/hop.ogg', 'sfx')
  lun:sound('grass_land1', 'assets/grass_land1.ogg', 'sfx')
  lun:sound('grass_land2', 'assets/grass_land2.ogg', 'sfx')
  lun:sound('grass_land3', 'assets/grass_land3.ogg', 'sfx')
  lun:sound('grass_impact1', 'assets/grass_impact1.ogg', 'sfx')
  lun:sound('grass_impact2', 'assets/grass_impact2.ogg', 'sfx')
  lun:sound('grass_impact3', 'assets/grass_impact3.ogg', 'sfx')
  lun:sound('land_impact', 'assets/land_impact.ogg', 'sfx')
  lun:sound('dagger_thrown1', 'assets/dagger_thrown1.ogg', 'sfx')
  lun:sound('dagger_thrown2', 'assets/dagger_thrown2.ogg', 'sfx')
  lun:sound('dagger_wall', 'assets/dagger_wall.ogg', 'sfx')
  lun:sound('enemy_hit', 'assets/enemy_hit.ogg', 'sfx')
  lun:sound('enemy_die1', 'assets/enemy_die1.ogg', 'sfx')
  lun:sound('enemy_die2', 'assets/enemy_die2.ogg', 'sfx')
  lun:sound('enemy_shoot', 'assets/enemy_shoot.ogg', 'sfx')

  lun:tiled_map('basic', 'assets.basic')

  lun:physics_world_set_meter(32)
  lun:physics_world_set_gravity(0, 256)
  lun:physics_world_set_physics_tags({'player', 'solid', 'ghost', 'projectile', 'collectable', 'weapon'})
  lun:physics_world_disable_collision_between('player', {'ghost', 'projectile', 'collectable', 'weapon'})
  lun:physics_world_disable_collision_between('projectile', {'projectile', 'ghost', 'weapon'})
  lun:physics_world_disable_collision_between('ghost', {'ghost', 'solid', 'collectable', 'weapon'})
  lun:physics_world_enable_trigger_between('player', {'player', 'ghost', 'projectile', 'collectable'})
  lun:physics_world_enable_trigger_between('projectile', {'ghost'})

  function lun:draw_layers()
    back:layer_draw_commands()
    back_2:layer_draw_commands()
    game:layer_draw_commands()
    game_2:layer_draw_commands()
    front:layer_draw_commands()
    front_2:layer_draw_commands()
    effects:layer_draw_commands()
    effects_2:layer_draw_commands()
    ui_back:layer_draw_commands()
    ui:layer_draw_commands()
    ui_2:layer_draw_commands()

    back_2:layer_draw_to_canvas('outline', function() back_2:layer_draw('main', 0, 0, 0, 1, 1, lun.colors.white[0], lun.shaders.outline) end)
    game:layer_draw_to_canvas('outline', function() game:layer_draw('main', 0, 0, 0, 1, 1, lun.colors.white[0], lun.shaders.outline) end)
    game_2:layer_draw_to_canvas('outline', function() game_2:layer_draw('main', 0, 0, 0, 1, 1, lun.colors.white[0], lun.shaders.outline) end)
    front:layer_draw_to_canvas('outline', function() front:layer_draw('main', 0, 0, 0, 1, 1, lun.colors.white[0], lun.shaders.outline) end)
    front_2:layer_draw_to_canvas('outline', function() front_2:layer_draw('main', 0, 0, 0, 1, 1, lun.colors.white[0], lun.shaders.outline) end)
    effects:layer_draw_to_canvas('outline', function() effects:layer_draw('main', 0, 0, 0, 1, 1, lun.colors.white[0], lun.shaders.outline) end)
    effects_2:layer_draw_to_canvas('outline', function() effects_2:layer_draw('main', 0, 0, 0, 1, 1, lun.colors.white[0], lun.shaders.outline) end)
    ui:layer_draw_to_canvas('outline', function() ui:layer_draw('main', 0, 0, 0, 1, 1, lun.colors.white[0], lun.shaders.outline) end)
    ui_2:layer_draw_to_canvas('outline', function() ui_2:layer_draw('main', 0, 0, 0, 1, 1, lun.colors.white[0], lun.shaders.outline) end)

    shadow:layer_draw_to_canvas('main', function()
      game:layer_draw('main', 0, 0, 0, 1, 1, lun.colors.white[0], lun.shaders.shadow, true)
      effects:layer_draw('main', 0, 0, 0, 1, 1, lun.colors.white[0], lun.shaders.shadow, true)
    end)

    self:layer_draw_to_canvas('main', function()
      back:layer_draw()
      back_2:layer_draw('outline')
      back_2:layer_draw()
      shadow.x, shadow.y = 2*lun.sx, 2*lun.sy
      shadow:layer_draw()
      game:layer_draw('outline')
      game:layer_draw()
      game_2:layer_draw('outline')
      game_2:layer_draw()
      front:layer_draw('outline')
      front:layer_draw()
      front_2:layer_draw('outline')
      front_2:layer_draw()
      effects:layer_draw('outline')
      effects:layer_draw()
      effects_2:layer_draw('outline')
      effects_2:layer_draw()
      ui_back:layer_draw()
      ui:layer_draw('outline')
      ui:layer_draw()
      ui_2:layer_draw('outline')
      ui_2:layer_draw()
    end)

    self:layer_draw('main', 0, 0, 0, self.sx, self.sy)
  end

  player_attack_speed_to_attack_rate = {4, 3, 2, 1.5, 1, 0.9, 0.8, 0.7, 0.6, 0.5, 0.45, 0.4, 0.35, 0.3, 0.25, 0.22, 0.19, 0.16, 0.13, 0.1}
  player_attack_speed_to_attack_rate[0] = 5

  enemy_attack_speed_to_attack_rate = {18, 16, 14, 12, 10, 8, 7, 6, 5, 4, 3.5, 3, 2.66, 2.33, 2, 1.7, 1.4, 1.1, 0.8, 0.5}
  enemy_attack_speed_to_attack_rate[0] = 20

  enemy_to_color = {
    ['alien'] = object():color_255(204, 214, 221, 255, 0.01),
    ['clown'] = object():color_255(254, 231, 184, 255, 0.01),
  }

  enemy_and_level_to_attack_speed = {
    ['alien'] = {
      [1] = 8,
      [2] = 8,
      [3] = 9,
      [4] = 9,
      [5] = 10,
    },

    ['cloud'] = {
      [1] = 4,
      [2] = 4,
      [3] = 5,
      [4] = 5,
      [5] = 6,
    }
  }

  enemy_and_level_to_hp = {
    ['alien'] = {
      [1] = 6,
      [2] = 6,
      [3] = 9,
      [4] = 6,
      [5] = 12,
    },

    ['clown'] = {
      [1] = 6,
      [2] = 6,
      [3] = 8,
      [4] = 8,
      [5] = 10,
    },

    ['cloud'] = {
      [1] = 8,
      [2] = 8,
      [3] = 12,
      [4] = 12,
      [5] = 16,
    }
  }

  enemy_and_level_to_damage = {
    ['alien'] = {
      [1] = 2,
      [2] = 2,
      [3] = 3,
      [4] = 3,
      [5] = 4,
    },

    ['clown'] = {
      [1] = 3,
      [2] = 3,
      [3] = 4,
      [4] = 4,
      [5] = 5,
    },

    ['cloud'] = {
      [1] = 2,
      [2] = 2,
      [3] = 3,
      [4] = 3,
      [5] = 4,
    }
  }

  lun:action(function(self, dt) back:rectangle(lun.w/2, lun.h/2, 2*lun.w, 2*lun.h, 0, 0, lun.colors.fg[0]) end)
  lun:add(pointer())
  lun:add(arena())
end

arena = class:class_new(object)
function arena:new(x, y, args)
  self:object('arena', args)
  self:timer()

  self:add(object('solids'))
  for _, vertices in ipairs(lun.tiled_maps.basic:tiled_map_get_solid_vertices(-40, -40)) do self.solids:add(solid(vertices, lun.colors.green[0])) end
  self:add(object('plants'))
  self:spawn_plants(0, -40)

  self:add(object('players'))
  self:add(object('enemies'))
  self.players:add(player(lun.w/2, lun.h/2))
end

function arena:update(dt)
  if lun:is_pressed('p') then
    lun:timer_every(0.4, function()
      self.enemies:add(alien(lun.w/2, 40, 1))
    end, 5, true)
  end

  for _, c in ipairs(lun:physics_world_get_collision_enter('player', 'solid')) do
    local player, solid, nx, ny = c[1], c[2], c[7], c[8]
    player:collide_with_solid(nx, ny)
  end

  for _, c in ipairs(lun:physics_world_get_collision_enter('projectile', 'solid')) do
    local projectile , solid, x, y, nx, ny = c[1], c[2], c[3], c[4], c[7], c[8]
    if projectile.collide_with_solid then projectile:collide_with_solid(x, y, nx, ny) end
  end

  for _, c in ipairs(lun:physics_world_get_trigger_enter('player', 'ghost')) do
    local player, ghost = c[1], c[2]
    if ghost:is('plant') then
      player:collide_with_plant(ghost)
    end
  end

  for _, c in ipairs(lun:physics_world_get_trigger_enter('projectile', 'ghost')) do
    local projectile, ghost = c[1], c[2]
    if ghost:is('plant') then
      if projectile.collide_with_plant then projectile:collide_with_plant(ghost) end
    end
  end
end

--{{{ player
player = class:class_new(object)
function player:new(x, y, args)
  self:object('player', args)

  self.x, self.y = x, y
  self.image_name = 'slight_smile'
  self:collider('player', 'dynamic', 'rectangle', 22, 22)
  self.sx, self.sy = self.w/512, self.h/512
  self:collider_set_friction(0)
  self:collider_set_restitution(0)
  self:collider_set_fixed_rotation(true)
  self:timer()
  self:spring()
  self:spring_add('hit', 1)
  self:spring_add('act', 1)
  self:spring_add('jump_x', 1)
  self:spring_add('jump_y', 1)

  self.direction = 0
  self.moving_left, self.moving_right = true, true
  self.movement_jumps_left = 1
  self.jumping = true
  self.jumps_left = 1
  self.grounded_time = lun.time
  self.max_v = 128
  self.vx, self.vy = 0, 0
  self.visual_angle = 0
  self.jump_sx, self.jump_sy = 1, 1

  self:stats()
  self:stats_set('attack_speed', 7, 0, 20)

  self:set_weapon('dagger')
end

function player:update(dt)
  self:collider_update_position_and_angle()
  self.attack_rate = player_attack_speed_to_attack_rate[self.stats.attack_speed.x]
  self:timer_set_multiplier('attack', self.attack_rate/self.weapon.attacks_per_second)

  if lun:is_down('left') then
    if self.movement_jumps_left >= 1 and not self.jumping and self.jumps_left >= 1 then
      self.moving_left = true
      self.movement_jumps_left = self.movement_jumps_left - 1
      self.direction = -1
      self.vx = self.max_v
      self.vy = -90
      lun.sounds.hop:sound_play(0.15, lun:random_float(0.95, 1.05))
    else
      self.moving_left = true
      self.direction = -1
      self.vx = self.max_v
    end
  end
  if lun:is_down('right') then
    if self.movement_jumps_left >= 1 and not self.jumping and self.jumps_left >= 1 then
      self.moving_right = true
      self.movement_jumps_left = self.movement_jumps_left - 1
      self.direction = 1
      self.vx = self.max_v
      self.vy = -90
      lun.sounds.hop:sound_play(0.15, lun:random_float(0.95, 1.05))
    else
      self.moving_right = true
      self.direction = 1
      self.vx = self.max_v
    end
  end
  if not lun:is_down('left') then
    if self.moving_left then self.vx = 0 end
    self.moving_left = false
  end
  if not lun:is_down('right') then
    if self.moving_right then self.vx = 0 end
    self.moving_right = false
  end
  if (lun:is_released('left') or lun:is_released('right')) and not self.jumping then
    if self.vy < 0 then self.vy = 0 end
  end

  if lun:is_down('up') then
    if self.jumps_left >= 1 then
      self.jump_y = self.y
      self.jumping = true
      self.jumps_left = self.jumps_left - 1
      self.vy = -300
    end
  end
  if not lun:is_down('up') then
    if self.jumping then
      if self.vy < 0 and math.abs(self.y - (self.jump_y or 0)) > 34 then
        self.vy = -65
        self.jumping = false
      end
    end
  end
  if self.jumping then self.visual_angle = self.visual_angle + self.direction*4*math.pi*dt end

  self.vy = self.vy + 685*dt
  self:collider_set_velocity(self.direction*self.vx, self.vy)

  if self.hidden then return end
  local emoji = self.image_name
  if self.just_landed_from_jump or self.just_hit then emoji = 'hit' end
  local s = self.springs.main.x*self.springs.hit.x*self.springs.act.x
  game:draw_image(emoji, self.x, self.y, self.visual_angle, self.sx*s*self.springs.jump_x.x, self.sy*s*self.springs.jump_y.x, nil, nil, lun.colors.white[0], self.flashing and lun.shaders.combine)
end

function player:set_weapon(weapon)
  if weapon == 'dagger' then
    dagger(self)
    self:timer_cooldown(1, function() return lun:is_down('action_1') end, function() self:attack() end, nil, nil, nil, 'attack')
  end
end

function player:attack()
  self:spring_pull('act', 0.25)
  self.weapon:attack()
  lun.pointer:attack()
end

function player:collide_with_solid(nx, ny)
  if nx == 0 and ny <= (-1 + 1e-6) and lun.time - self.grounded_time > 0.1 then
    self.grounded_time = lun.time
    self.jumps_left = 1
    self.jumping = false
    self:spring_pull('jump_x', math.remap(self.vy, 0, 1000, 0, 1), 200, 10)
    self:spring_pull('jump_y', math.remap(self.vy, 0, 1000, -0.2, 0), 200, 10)
    self:timer_tween(0.05, self, {visual_angle = math.snap(self.visual_angle, 2*math.pi)}, math.linear, nil, 'jump_rotation_end')

    if self.vy > 200 and not lun:is_down('up') then
      lun:s_shake(math.remap(self.vy, 100, 500, 1, 2), math.pi/2)
      self.just_landed_from_jump = true
      self:timer_after(0.2, function() self.just_landed_from_jump = false end, 'jump_land')

      for _, plant in ipairs(self.players.arena:get_nearby_plants(self.x, self.y, 75)) do
        local dx = self.x - plant.x
        plant:apply_direct_force(-math.sign(dx), nil, nil, math.remap(math.abs(dx), 0, 75, 75, 25))
      end

      local r1, r2 = lun:random_float(math.pi - math.pi/24, math.pi + math.pi/24), lun:random_float(-math.pi/24, math.pi/24)
      self.players.arena:add(dash_particle(self.x + 16*math.cos(r1), self.y + 10 + 16*math.sin(r1), {v = lun:random_float(30, 50), r = r1}))
      self.players.arena:add(dash_particle(self.x + 16*math.cos(r2), self.y + 10 + 16*math.sin(r2), {v = lun:random_float(30, 50), r = r2}))

      lun.sounds[array.random({'grass_land1', 'grass_land2', 'grass_land3'})]:sound_play(0.35, lun:random_float(0.95, 1.05))
      lun.sounds.land_impact:sound_play(0.4, lun:random_float(0.95, 1.05))
    end

    if ny >= 1 then self.vy = 0 end
  end

  self.movement_jumps_left = 1
end

function player:collide_with_plant(plant)
  plant:apply_moving_force(self.direction, nil, nil, 0.5*self.vx)
end
--}}}

--{{{ bullet
bullet = class:class_new(object)
function bullet:new(x, y, args)
  self:object(nil, args)
  self.x, self.y = x, y
  self:collider('projectile', 'dynamic', 'rectangle', 15, 7)
  self:collider_set_restitution(0.75)
  self:collider_set_friction(1)
  self:collider_set_gravity_scale(0.5)

  self:collider_apply_impulse(self.v*math.cos(self.r), self.v*math.sin(self.r))

  self:timer()
  self:spring()
  self:spring_add('hit', 1)
  self:spring_pull('hit', 0.3)
  self:flash(0.1)

  self.bounces = 0
  self.pierces = 0
  self.max_bullet_hp = 3
  self.bullet_hp = 3
  self.solid_contact_time = lun.time

  if self.dagger then
    self.sx, self.sy = 22/512, 22/512
    self:collider_set_gravity_scale(0.35)
    self:collider_set_restitution(1)
    self.bounces = 1
  end
end

function bullet:update(dt)
  local vx, vy = self:collider_get_velocity()
  self:collider_set_angle(math.atan2(vy, vx))
  self:collider_update_position_and_angle()

  game:push(self.x, self.y, self.r, self.sx*self.springs.main.x*self.springs.hit.x, self.sy*self.springs.main.x*self.springs.hit.x)
    if self.dagger then
      game:draw_image('dagger', self.x, self.y, -3*math.pi/4, nil, nil, nil, nil, lun.colors.white[0], self.flashing and lun.shaders.combine)
    end
  game:pop()
end

function bullet:collide_with_solid(x, y, nx, ny)
  if lun.time - self.solid_contact_time > 0.1 then
    self.solid_contact_time = lun.time
    local arena = self.player.players.arena

    self.bounces = self.bounces - 1
    if self.bounces < 0 then
      self.dead = true
      arena:add(hit_circle(x, y, {rs = lun:random_float(6, 8), duration = lun:random_float(0.2, 0.5)}))
      for i = 1, 4 do arena:add(hit_particle(x, y, {v = lun:random_float(60, 120), r = math.angle(nx, ny) + lun:random_float(-math.pi/4, math.pi/4)})) end
    else
      for i = 1, 2 do arena:add(hit_particle(x, y, {v = lun:random_float(60, 120), r = math.angle(nx, ny) + lun:random_float(-math.pi/4, math.pi/4)})) end
    end
    self:spring_pull('hit', 0.25)
    self:flash(0.15)
    lun.sounds[array.random({'grass_impact1', 'grass_impact2', 'grass_impact3'})]:sound_play(0.1, lun:random_float(0.95, 1.05))

    if self.dagger then
      lun.sounds.dagger_wall:sound_play(0.1, lun:random_float(0.95, 1.05))
      arena:add(hit_effect(x, y))
      if self.dead then
        local v = math.length(self:collider_get_velocity())
        arena:timer_after(0.01, function()
          arena:add(wall_dagger(x, y, {v = 0.4*v, r = self.r, nx = nx, ny = ny}))
        end)
      end
    end
  end
end

function bullet:collide_with_plant(plant)
  local vx, vy = self:collider_get_velocity()
  plant:apply_direct_force(math.sign(vx), nil, nil, 0.25*vx)
end
--}}}

--{{{ enemy
enemy = class:class_new()
function enemy:enemy(x, y, enemy_type, level)
  self.tags.enemy = true
  for k, v in pairs(args or {}) do self[k] = v end
  self.x, self.y = x, y
  self.w, self.h = 22, 22
  self.sx, self.sy = self.w/512, self.h/512
  self.enemy_type = enemy_type
  self:collider('player', 'dynamic', 'rectangle', self.w, self.h)
  self:collider_set_restitution(1)
  self:collider_set_friction(0)
  self:collider_set_gravity_scale(0)
  self:collider_set_damping(1)

  self:stats()
  local hp = enemy_and_level_to_hp[self.enemy_type][level]
  self:stats_set('hp', hp, 0, hp)
  self:stats_set('attack_speed', enemy_and_level_to_attack_speed[self.enemy_type][level], 0, 20)
  self.attack_rate = enemy_attack_speed_to_attack_rate[self.stats.attack_speed.x]
  self:stats_set('damage', enemy_and_level_to_damage[self.enemy_type][level], 0, 100)

  self:timer()
  self:spring_shake()
  self:spring()
  self:spring_add('act', 1)
  self.act_sx, self.act_sy = 1, 1
  self.enemy_contact_time = lun.time
  self.max_v = 125
  self.push_impulse = {x = 0, y = 0}
  return self
end

function enemy:enemy_hit(x, y, damage)
  local arena = self.enemies.arena
  self:spring_pull('main', 0.5)
  self:flash(0.125)
  arena:add(emoji_text(self.x, y - 16, {text = tostring(damage), duration_multiplier = 0.35}))

  self:stats_add(hp, -damage)
  if self.stats.hp.x <= 0 then
    self:enemy_die(x, y)

  else
    arena:add(hit_effect(x, y))
    for i = 1, 2 do arena:add(star_particle(x, y, {flash_on_spawn = true})) end
    self:add(hp_bar(self, self.w/2 + 6))
    lun.sounds.enemy_hit:sound_play(0.5, lun:random_float(0.95, 1.05))
  end
end

function enemy:enemy_die(x, y)
  local arena = self.enemies.arena
  self.dead = true
  lun.sounds[array.random({'enemy_die1', 'enemy_die2'})]:sound_play(0.5, lun:random_float(0.95, 1.05))
  arena:add(hit_circle(x or self.x, y or self.y, {rs = 16, duration = 0.3}))
  for i = 1, 4 do arena:add(hit_particle(x or self.x, y or self.y, {v = lun:random_float(100, 300), duration = lun:random_float(0.2, 0.5)})) end
end

function enemy:enemy_collide_with_enemy(other)
  if lun.time - self.enemy_contact_time > 0.35 then
    self.enemy_contact_time = lun.time
    self:spring_pull('main', 0.1)
  end
end

object:class_add(enemy)


alien = class:class_new(object)
function alien:new(x, y, level, args)
  self:object(nil, args)
  self:enemy(x, y, 'alien', level)
  self:timer_every(1, function() self:shoot(0.2) end, nil, nil, nil, 'attack')
end

function alien:update(dt)
  self.attack_rate = enemy_attack_speed_to_attack_rate[self.stats.attack_speed.x]
  self:timer_set_multiplier('attack', self.attack_rate)

  self:collider_update_position_and_angle()
  local arena = self.enemies.arena
  local player = arena.players.player
  local ax, ay = self:collider_arrive(player.x, player.y, 100, self.max_v)
  local bx, by = self:collider_do_not_go_below(lun.h/2 - 40)
  local rx, ry = self:collider_separate(50, self.enemies.children, self.max_v)
  local sx, sy = self:collider_separate(150, self.enemies.arena.players.children, self.max_v)
  local wx, wy = self:collider_wander(25, 100, 20, self.max_v)
  self:collider_apply_force(math.limit(ax+8*bx+rx+sx+wx, ay+8*by+ry+sy+wy, 1000))
  self.r = math.angle_to_point(self.x, self.y, player.x, player.y)

  local vx, vy = self:collider_get_velocity()
  vx, vy = math.limit(vx, vy, self.max_v)
  self:collider_set_velocity(vx + self.push_impulse.x, vy + self.push_impulse.y)

  local s = self.springs.main.x*self.springs.act.x
  game:draw_image(self.enemy_type, self.x + self.spring_shake_amount.x, self.y + self.spring_shake_amount.y, self.r - math.pi/2,
    self.sx*s*self.act_sx + (self.charging and lun:random_float(0, 0.01) or 0), self.sy*s*self.act_sy + (self.charging and lun:random_float(0, 0.01) or 0), nil, nil,
    self.charging and self.charging_color[0] or lun.colors.white[0], (self.flashing or self.charging) and lun.shaders.combine)
end

function alien:shoot(charge_up_multiplier)
  local d = 2*(charge_up_multiplier or 1)
  self:spring_pull('act', 0.1)
  self.charging = true
  self.charging_color = lun.colors.gray:color_copy(0)
  self:timer_tween(d, self, {act_sx = 1.2, act_sy = 1.2}, math.linear)
  self:timer_tween(d, self.charging_color[0], {r = 1, g = 1, b = 1}, math.linear, function()
    self.charging = false
    self:timer_tween(0.05*d, self, {act_sx = 1, act_sy = 1}, math.cubic_in_out, function() self.act_sx, self.act_sy = 1, 1 end)
    self:spring_pull('main', 0.35, 250, 10)
    self:flash(0.125)
    self:s_shake(8, self.r, 250, 75)
    local x, y = self.x + 0.75*self.w*math.cos(self.r), self.y + 0.75*self.w*math.sin(self.r)
    self.enemies.arena:add(hit_circle(x, y, {rs = 10, duration = 0.35}))
    for i = 1, lun:random_int(2, 3) do
      self.enemies.arena:add(hit_particle(x, y, {v = lun:random_float(400, 500), r = self.r + lun:random_float(-math.pi/4, math.pi/4), duration = lun:random_float(0.15, 0.25)}))
    end
    lun.sounds.enemy_shoot:sound_play(0.1, lun:random_float(0.95, 1.05))
  end)
end
--}}}

--{{{ weapons
function dagger(parent)
  return object('weapon'):build(function(self)
    self.parent = parent
    self.x, self.y = self.parent.x, self.parent.y
    self.w, self.h = 22, 22
    self.sx, self.sy = self.w/512, self.h/512
    self:spring()
    self:timer()
    self.attacks_per_second = 1.25
    self.parent:add(self)
    
  end):action(function(self, dt)
    if self.parent then
      if self.parent.dead then self.dead = true; return end
      self.target_r = math.angle_to_point(self.parent.x, self.parent.y, lun.pointer.x, lun.pointer.y)
      self.x, self.y = self.parent.x + 32*math.cos(self.target_r), self.parent.y + 32*math.sin(self.target_r)
    end
    self.r = self.target_r
    game:draw_image('dagger', self.x, self.y, self.r - 3*math.pi/4, self.sx*self.springs.main.x, self.sy*self.springs.main.x, nil, nil, lun.colors.white[0], self.flashing and lun.shaders.combine)

  end):method('attack', function(self)
    self:spring_pull('main', 0.5)
    self:flash(0.2)
    self.parent:add(hit_circle(self.x + 15*math.cos(self.r), self.y + 15*math.sin(self.r), {rs = 11, layer = effects_2}))
    self.parent:add(bullet(self.x, self.y, {v = lun:random_float(85, 95), r = self.r, dagger = true}))
    lun.sounds[array.random({'dagger_thrown1', 'dagger_thrown2'})]:sound_play(0.5, lun:random_float(0.95, 1.05))
  end)
end

wall_dagger = class:class_new(object)
function wall_dagger:new(x, y, args)
  self:object(nil, args)
  self.x, self.y = x, y
  self.sx, self.sy = 22/512, 22/512
  self:collider('projectile', 'dynamic', 'rectangle', 22, 8)
  self:collider_set_restitution(0.5)
  self:collider_set_friction(1)
  self:collider_set_gravity_scale(1)
  self:collider_set_damping(2.5)

  self.r = math.bounce(self.r, self.nx, self.ny)
  self:collider_apply_impulse(self.v*math.cos(self.r), self.v*math.sin(self.r))
  self:collider_apply_angular_impulse(array.random({lun:random_float(-80*math.pi, -70*math.pi), lun:random_float(70*math.pi, 80*math.pi)}))

  self:timer()
  self:spring()
  self:spring_pull('main', 0.25)
  self:flash(0.2)

  self:timer_after({0.3, 0.45}, function()
    self:timer_every(0.035, function() self.hidden = not self.hidden end, 7, true, function() self.dead = true end)
  end)
end

function wall_dagger:update(dt)
  self:collider_update_position_and_angle()
  if self.hidden then return end
  game:draw_image('dagger', self.x, self.y, self.r - 3*math.pi/4, self.sx*self.springs.main.x, self.sy*self.springs.main.x, nil, nil, lun.colors.white[0], self.flashing and lun.shaders.combine)
end
--}}}

--{{{ ui
hp_bar = class:class_new(object)
function hp_bar:new(parent, y, duration)
  self:object('hp_bar', args)
  self.parent = parent
  self.y = y
  self.duration = duration or 1
  self:timer()
  self:timer_after(self.duration, function() self.dead = true end)
end

function hp_bar:update(dt)
  if self.parent and self.parent.dead then self.dead = true; return end
  local p = self.parent
  ui:rectangle(p.x + self.x, p.y + self.y, p.w*p.springs.main.x, 4*p.springs.main.x, 2, 2, lun.colors.black[0])
  ui:rectangle_lt(p.x + self.x - p.w*0.5*p.springs.main.x, p.y + self.y - 2*p.springs.main.x, (p.stats.hp.x/p.stats.hp.max)*p.w*p.springs.main.x, 4*p.springs.main.x, 2, 2,
    p.flashing and lun.colors.white[0] or lun.colors.red[0])
end
--}}}

--{{{ effects
star_particle = class:class_new(object)
function star_particle:new(x, y, args)
  self:object(nil, args)
  self.x, self.y = x, y
  self.w, self.h = 14*(self.s or 1), 14*(self.s or 1)
  self.r = self.r or lun:random_angle()
  self.sx, self.sy = self.w/512, self.h/512

  self.v = self.v or lun:random_float(75, 150)
  self.visual_angle = lun:random_angle()
  self.visual_angular_speed = lun:random_float(-2*math.pi, 2*math.pi)
  self.duration = self.duration or lun:random_float(0.4, 0.6)
  self:timer()
  self:timer_tween(self.duration, self, {v = 0, sx = 0, sy = 0}, math.linear, function() self.dead = true end)
  if self.flash_on_spawn then self:flash((self.flash_on_spawn or 0.5)*self.duration) end
end

function star_particle:update(dt)
  self.x = self.x + self.v*math.cos(self.r)*dt
  self.y = self.y + self.v*math.sin(self.r)*dt
  self.visual_angle = self.visual_angle + self.visual_angular_speed*dt
  effects:draw_image('star', self.x, self.y, self.visual_angle, self.sx, self.sy, nil, nil, lun.colors.white[0], self.flashing and lun.shaders.combine)
end


emoji_text = class:class_new(object)
function emoji_text:new(x, y, args)
  self:object(nil, args)
  self.x, self.y = x, y
  self.w, self.h = 14, 14
  self.sx, self.sy = self.w/512, self.h/512

  self.characters = {}
  for i = 1, #self.text do
    local c = utf8.sub(text, i, i)
    local character = {emoji = c, r = lun:random_float(-math.pi/16, math.pi/16), angular_speed = lun:random_float(-math.pi/4, math.pi/4), oy = 0}
    table.insert(self.characters, character)
  end
  self.vy = -24

  self.duration_multiplier = self.duration_multplier or 1
  self:timer()
  self:timer_after(0.5*self.duration_multiplier, function() self:timer_tween(1*self.duration_multiplier, self, {sx = 0, sy = 0}, math.linear, function() self.dead = true end) end)
end

function emoji_text:update(dt)
  for i, c in ipairs(self.characters) do
    c.r = c.r + c.angular_speed*dt
    c.oy = 4*math.sin(lun.time + i)
  end
  self.y = self.y + self.vy*dt

  local w, h = #self.characters*12, 10
  local x, y = self.x - w/2, self.y
  for i, c in ipairs(self.characters) do
    ui:push(x + (i-1)*12 + 5, y + c.oy, 0, self.sx, self.sy)
      ui:draw_image(c.emoji, x + (i-1)*12 + 5 - self.w/2, y + c.oy - self.h/2, c.r)
    ui:pop()
  end
end


hit_effect = class:class_new(object)
function hit_effect:new(x, y, args)
  self:object(nil, args)
  self.x, self.y = x, y
  self.r = lun:random_angle()
  self.layer = (args and args.layer) or effects
  self.sx, self.sy = self.s or 1, self.s or 1
  self:add(object('hit_effect_animation'):animation('hit1', 0.03, 'once', {[0] = function() self.dead = true end}))
end

function hit_effect:update(dt)
  self.layer:draw_animation(self.hit_effect_animation, self.x, self.y, self.r, self.sx*1.35, self.sy*1.35, nil, nil, nil, nil, self.y)
end


hit_particle = class:class_new(object)
function hit_particle:new(x, y, args)
  self:object(nil, args)
  self.x, self.y = x, y
  self.sx, self.sy = 1, 1
  self.layer = args.layer or effects
  self.color = args.color or lun.colors.fg[0]
  self.duration = self.duration or 0.3
  self.w = math.remap(self.v, 0, 250, 0, 14)
  self.h = math.remap(self.v, 0, 250, 0, 7)
  self:timer()
  self:timer_tween(self.duration, self, {v = 0, sx = 0, sy = 0}, math.linear, function() self.dead = true end)
end

function hit_particle:update(dt)
  self.x = self.x + self.v*math.cos(self.r)*dt
  self.y = self.y + self.v*math.sin(self.r)*dt

  self.layer:push(self.x, self.y, self.r, self.sx, self.sy)
    self.layer:rectangle(self.x, self.y, self.w, self.h, self.w/4, self.h/2, self.color)
  self.layer:pop()
end

function hit_particle:change_color(s, color)
  self:timer_after(self.duration*(s or 0.5), function() self.color = color end)
  return self
end


hit_circle = class:class_new(object)
function hit_circle:new(x, y, args)
  self:object(nil, args)
  self.x, self.y = x, y
  self.rs = self.rs or 12
  self.layer = args.layer or effects
  self.color = args.color or lun.colors.fg[0]
  self.duration = self.duration or 0.2
  self:timer()
  self:timer_tween(self.duration, self, {rs = 0}, math.cubic_in_out, function() self.dead = true end)
end

function hit_circle:update(dt)
  self.layer:circle(self.x, self.y, self.rs, self.color)
end

function hit_circle:change_color(s, color)
  self:timer_after(self.duration*(s or 0.5), function() self.color = color end)
  return self
end


function dash_particle(x, y, args)
  return object(nil, args):build(function(self)
    self.x, self.y = x, y
    self.sx, self.sy = 14/512, 14/512
    self:timer()
    self:timer_tween(0.8, self, {v = 0, sx = 0, sy = 0}, math.linear, function() self.dead = true end)
    
  end):action(function(self, dt)
    self.x = self.x + self.v*math.cos(self.r)*dt
    self.y = self.y + self.v*math.sin(self.r)*dt
    effects:draw_image('dash', self.x, self.y, self.r, self.sx, self.sy)
  end)
end
--}}}

--{{{ plants
function arena:spawn_plants(x, y)
  local x, y = x or 0, y or 0
  local plant_positions = lun.tiled_maps.basic:tiled_map_get_objects_from_layer('spawns', 'plant_spawn', -40, 0)

  local spawn_plant_set = function(x, y, direction)
    local x, y = x or 0, y or 0
    local n = lun:random_weighted(25, 20, 15, 10, 10, 10, 6, 4)
    local r = (direction == 'up' and -math.pi/2) or (direction == 'left' and math.pi) or (direction == 'right' and 0)
    local cos, sin, pi = math.cos, math.sin, math.pi
    if n == 1 then
      self.plants:add(plant(x + 4*cos(r - pi/2), y + 4*sin(r - pi/2), {image_name = 'seedling', w = 12, h = 12, direction = direction, offset = 2, layer = front}))
      self.plants:add(plant(x + 4*cos(r + pi/2), y + 4*sin(r + pi/2), {image_name = 'sheaf', w = 16, h = 16, direction = direction, offset = 1, layer = front}))
    elseif n == 2 then
      self.plants:add(plant(x + 4*cos(r - pi/2), y + 4*sin(r - pi/2), {image_name = 'seedling', w = 12, h = 12, direction = direction, offset = 2, layer = back_2}))
      self.plants:add(plant(x + 4*cos(r + pi/2), y + 4*sin(r + pi/2), {image_name = 'seedling', w = 16, h = 16, direction = direction, offset = 0, layer = front}))
    elseif n == 3 then
      self.plants:add(plant(x + 8*cos(r - pi/2), y + 8*sin(r - pi/2), {image_name = 'sheaf', w = 12, h = 12, direction = direction, offset = 2, layer = back_2}))
      self.plants:add(plant(x + 0*cos(r - pi/2), y + 0*sin(r - pi/2), {image_name = 'seedling', w = 22, h = 22, direction = direction, offset = 0, layer = back_2}))
      self.plants:add(plant(x + 8*cos(r + pi/2), y + 8*sin(r + pi/2), {image_name = 'sheaf', w = 16, h = 16, direction = direction, offset = 0, layer = back_2}))
    elseif n == 4 then
      self.plants:add(plant(x + 6*cos(r - pi/2), y + 6*sin(r - pi/2), {image_name = 'blossom', w = 22, h = 22, direction = direction, offset = -3, layer = front}))
      self.plants:add(plant(x + 8*cos(r + pi/2), y + 8*sin(r + pi/2), {image_name = 'seedling', w = 12, h = 12, direction = direction, offset = 2, layer = back_2}))
    elseif n == 5 then
      self.plants:add(plant(x + 12*cos(r - pi/2), y + 12*sin(r - pi/2), {image_name = 'sheaf', w = 18, h = 18, direction = direction, offset = 0, layer = back_2}))
      self.plants:add(plant(x + 0*cos(r - pi/2), y + 0*sin(r - pi/2), {image_name = 'tulip', w = 22, h = 22, direction = direction, offset = -3, layer = front}))
      self.plants:add(plant(x + 12*cos(r + pi/2), y + 12*sin(r + pi/2), {image_name = 'seedling', w = 14, h = 14, direction = direction, offset = 1, layer = front}))
    elseif n == 6 then
      self.plants:add(plant(x + 16*cos(r - pi/2), y + 16*sin(r - pi/2), {image_name = 'sheaf', w = 16, h = 16, direction = direction, offset = 0, layer = front}))
      self.plants:add(plant(x + 0*cos(r - pi/2), y + 0*sin(r - pi/2), {image_name = 'four_leaf_clover', w = 19, h = 19, direction = direction, offset = 0, layer = back_2}))
      self.plants:add(plant(x + 12*cos(r + pi/2), y + 12*sin(r + pi/2), {image_name = 'seedling', w = 14, h = 14, direction = direction, offset = 1, layer = front}))
    elseif n == 7 then
      self.plants:add(plant(x + 16*cos(r - pi/2), y + 16*sin(r - pi/2), {image_name = 'sheaf', w = 16, h = 16, direction = direction, offset = -1, layer = front}))
      self.plants:add(plant(x + 0*cos(r - pi/2), y + 0*sin(r - pi/2), {image_name = 'blossom', w = 22, h = 22, direction = direction, offset = -3, layer = back_2}))
      self.plants:add(plant(x + 4*cos(r + pi/2), y + 4*sin(r + pi/2), {image_name = 'seedling', w = 12, h = 12, direction = direction, offset = 2, layer = front}))
      self.plants:add(plant(x + 14*cos(r + pi/2), y + 14*sin(r + pi/2), {image_name = 'seedling', w = 12, h = 12, direction = direction, offset = 2, layer = front}))
      self.plants:add(plant(x + 30*cos(r + pi/2), y + 30*sin(r + pi/2), {image_name = 'sheaf', w = 16, h = 16, direction = direction, offset = 0, layer = front}))
    elseif n == 8 then
      self.plants:add(plant(x + 20*cos(r - pi/2), y + 20*sin(r - pi/2), {image_name = 'tulip', w = 16, h = 16, direction = direction, offset = 0, layer = front}))
      self.plants:add(plant(x + 0*cos(r - pi/2), y + 0*sin(r - pi/2), {image_name = 'tulip', w = 22, h = 22, direction = direction, offset = -3, layer = front}))
      self.plants:add(plant(x + 20*cos(r + pi/2), y + 20*sin(r + pi/2), {image_name = 'tulip', w = 14, h = 14, direction = direction, offset = 0, layer = back_2}))
    end
  end

  for i = 1, lun:random_int(4, 8) do
    local p = array.remove_random(plant_positions)
    spawn_plant_set(x + p.x, y + p.y, p.direction)
  end
end

function arena:get_nearby_plants(x, y, rs)
  local plants = {}
  for _, plant in ipairs(self.plants.children) do
    if math.distance(plant.x, plant.y, x, y) < rs then
      table.insert(plants, plant)
    end
  end
  return plants
end

function plant(x, y, args)
  return object(nil, args):build(function(self)
    self:tag('plant')
    self.x, self.y = x, y
    self.flip_sx = array.random({-1, 1})
    self.sx, self.sy = self.flip_sx*self.w/512, self.h/512
    self:collider('ghost', 'static', 'rectangle', self.w, self.h)
    self:timer()

    if self.direction == 'up' then self.y = self.y + self.offset; self:collider_set_position(self.x, self.y)
    elseif self.direction == 'right' then self.x = self.x + self.offset; self:collider_set_position(self.x, self.y)
    elseif self.direction == 'left' then self.x = self.x - self.offset; self:collider_set_position(self.x, self.y) end
    if self.direction == 'right' then self:collider_set_angle(math.pi/2)
    elseif self.direction == 'left' then self:collider_set_angle(3*math.pi/2) end

    self.constant_wind_r = 0
    self.random_wind_r = 0
    self.random_wind_rv = 0
    self.random_wind_ra = 40
    self.init_max_random_wind_rv = 3
    self.max_random_wind_rv = self.init_max_random_wind_rv
    self.applying_wind_stream = false
    self.moving_wind_force_r = 0
    self.moving_wind_force_rv = 0
    self.moving_wind_force_ra = 40
    self.init_max_moving_wind_force_rv = 4
    self.max_moving_wind_force_rv = self.init_max_moving_wind_force_rv
    self.applying_moving_force = false
    self.direct_wind_force_r = 0
    self.direct_wind_force_rv = 0
    self.direct_wind_force_ra = 200
    self.init_max_direct_wind_force_rv = 6
    self.max_direct_wind_force_rv = self.init_max_direct_wind_force_rv
    self.applying_direct_force = false

  end):action(function(self, dt)
    self:collider_update_position_and_angle()
    self.constant_wind_r = 0.2*math.sin(1.4*lun.time, 0.005*self.x)

    if self.applying_wind_stream then
      self.random_wind_rv = math.min(self.random_wind_rv + lun:random_float(0.6, 1.4)*self.random_wind_ra*dt, self.max_random_wind_rv)
      self.random_wind_r = self.random_wind_r + lun:random_float(0.6, 1.4)*self.random_wind_rv*dt
    end
    self.random_wind_rv = math.damping(0.9, 1, dt, self.random_wind_rv)
    self.random_wind_r = math.damping(0.9, 1, dt, self.random_wind_r)

    if self.applying_moving_force then
      if self.max_moving_wind_force_rv > 0 then self.moving_wind_force_rv = math.min(self.moving_wind_force_rv + self.moving_wind_force_ra*dt, self.max_moving_wind_force_rv)
      else self.moving_wind_force_rv = math.max(self.moving_wind_force_rv - self.moving_wind_force_ra*dt, self.max_moving_wind_force_rv) end
      self.moving_wind_force_r = self.moving_wind_force_r + self.moving_wind_force_rv*dt
    end
    self.moving_wind_force_rv = math.damping(0.9, 1, dt, self.moving_wind_force_rv)
    self.moving_wind_force_r = math.damping(0.9, 1, dt, self.moving_wind_force_r)

    if self.applying_direct_force then
      if self.max_direct_wind_force_rv > 0 then self.direct_wind_force_rv = math.min(self.direct_wind_force_rv + self.direct_wind_force_ra*dt, self.max_direct_wind_force_rv)
      else self.direct_wind_force_rv = math.max(self.direct_wind_force_rv - self.direct_wind_force_ra*dt, self.max_direct_wind_force_rv) end
      self.direct_wind_force_r = self.direct_wind_force_r + self.direct_wind_force_rv*dt
    end
    self.direct_wind_force_rv = math.damping(0.9, 1, dt, self.direct_wind_force_rv)
    self.direct_wind_force_r = math.damping(0.9, 1, dt, self.direct_wind_force_r)

    if self.direction == 'up' then
      self.layer:push(self.x, self.y + self.h/2, self.r + self.constant_wind_r + self.random_wind_r + self.moving_wind_force_r + self.direct_wind_force_r)
        self.layer:draw_image(self.image_name, self.x, self.y, 0, self.sx, self.sy)
      self.layer:pop()
    end

  end):method('apply_wind_stream', function(self, duration, force)
    self:timer_after(0.002*self.x, function()
      self.max_random_wind_rv = force/10
      self.applying_wind_stream = true
      self:timer_after(0.5*duration, function() self:timer_tween(0.5*duration + 0.0004*self.x, self, {max_random_wind_rv = 0}, math.linear) end, 'back')
      self:timer_after(duration + 0.004*self.x, function()
        self.applying_wind_stream = false
        self.max_random_wind_rv = self.init_max_random_wind_rv
      end, 'end')
    end)

  end):method('apply_moving_force', function(self, vx, vy, duration, force)
    local direction
    if self.direction == 'up' then direction = math.sign(vx)
    elseif self.direction == 'left' or self.direction == 'right' then direction = math.sign(vy) end
    force = force + lun:random_float(-force/3, force/3)
    self.applying_moving_force = true
    local f = math.remap(math.abs(force), 0, 100, 0, self.init_max_moving_wind_force_rv)
    self.max_moving_wind_force_rv = direction*f
    self:timer_after(duration or {0.4, 0.6}, function()
      self.applying_moving_force = false
      self.max_moving_wind_force_rv = self.init_max_moving_wind_force_rv
    end)

  end):method('apply_direct_force', function(self, vx, vy, duration, force)
    local direction
    if self.direction == 'up' then direction = math.sign(vx)
    elseif self.direction == 'left' or self.direction == 'right' then direction = math.sign(vy) end
    force = force + lun:random_float(-force/3, force/3)
    self.applying_direct_force = true
    local f = math.remap(math.abs(force), 0, 100, 0, self.init_max_direct_wind_force_rv)
    self.max_direct_wind_force_rv = direction*f
    self:timer_after(duration or {0.1, 0.2}, function()
      self.applying_direct_force = false
      self.max_direct_wind_force_rv = self.init_max_direct_wind_force_rv
    end)
  end)
end
--}}}

--{{{ misc
function pointer()
  return object('pointer'):build(function(self)
    self.x, self.y = lun.w/2, lun.h/2
    self.sx, self.sy = 20/512, 20/512
    self:spring()
    self:sensor('circle', 4)

  end):action(function(self, dt)
    self.x, self.y = lun:camera_get_mouse_position()
    ui:draw_image('index', self.x + 7, self.y + 9, -math.pi/8, self.sx*self.springs.main.x, self.sy*self.springs.main.x)
    -- ui:circle(self.x, self.y, 2, lun.colors.blue[0])
  
  end):method('attack', function(self)
    self:spring_pull('main', 0.5, 250, 20)
  end)
end

function solid(vertices, color)
  return object(nil):build(function(self)
    self:collider('solid', 'static', 'chain', vertices, true)
    self:collider_set_friction(1)
    self.color = color
    self.triangles = love.math.triangulate(vertices)
  end):action(function(self, dt)
    for _, triangle in ipairs(self.triangles) do
      game:polygon(triangle, self.color)
      front_2:polygon(triangle, self.color)
    end
  end)
end
--}}}
