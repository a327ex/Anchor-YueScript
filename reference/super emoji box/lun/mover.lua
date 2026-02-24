--[[
  Module responsible for moving the object.
  This is a non-physics version of the collider module, for games where you don't need to the full physics simulation.
  self.a, self.drag, self.max_v and self.i are attributes that you can change yourself and will affect how the mover moves.
  self.v, self.x and self.y are automatically calculated by mover_update before the object's own update function is called.
]]--
mover = class:class_new()
function mover:mover()
  self.tags.mover = true
  self.v = {x = 0, y = 0}
  self.a = {x = 0, y = 0}
  self.i = {x = 0, y = 0} -- this is direct impulse applied to the mover, useful when pushing it strongly in a short period
  self.max_v = {x = 10000, y = 10000}
  self.max_a = 10000
  self.drag = 0
  return self
end

--[[
  Updates mover state for this object.
  This updates this object's self.v.x and self.v.y attributes, as well as its position.
  self.a.x, self.a.y, self.drag, self.max_v.x, self.max_v.y, self.i.x and self.i.y should be set directly by the user to affect how the mover moves.
]]--
function mover:mover_update(dt)
  vd = 0.5*(math.compute_velocity(self.v.x, self.a.x, self.drag, self.max_v.x, dt) - self.v.x)
  self.v.x = self.v.x + vd
  self.x = self.x + self.v.x*dt
  self.v.x = self.v.x + vd

  vd = 0.5*(math.compute_velocity(self.v.y, self.a.y, self.drag, self.max_v.y, dt) - self.v.y)
  self.v.y = self.v.y + vd
  self.y = self.y + self.v.y*dt
  self.v.y = self.v.y + vd

  self.v.x = self.v.x + self.i.x
  self.v.y = self.v.y + self.i.y
end

--[[
  Rotates the object towards its own velocity vector using math.lerp_angle_dt.
  p is the percentage distance covered to the target. A value of 0.9 means 90% will be covered, for instance.
  t is how much it will take until the distance covered is the one specified by p.
  Examples:
    self:move_rotate_towards_velocity(0.9, 1)   -> rotates 90% towards velocity per second
    self:move_rotate_towards_velocity(0.5, 0.5) -> rotates 50% towards velocity per 0.5 seconds
]]--
function mover:mover_rotate_towards_velocity(p, t)
  self.r = math.lerp_angle_dt(p, t, lun.rate*lun.slow_amount, self.r, math.angle_to_point(self.x, self.y, self.x + self.v.x, self.y + self.v.y))
end

--[[
  Seeking steering behavior. Returns the force to be applied to the object.
  Example:
    self.a.x, self.a.y = self:mover_seek(lun.mouse.x, lun.mouse.y)
]]--
function mover:mover_seek(x, y)
  local dx, dy = x - self.x, y - self.y
  dx, dy = math.normalize(dx, dy)
  dx, dy = dx*self.max_v.x, dy*self.max_v.y
  dx, dy = dx - self.v.x, dy - self.v.y
  dx, dy = math.limit(dx, dy, self.max_a)
  return dx, dy
end

--[[
  Follows the given flow field. Returns the force to be applied to the object.
  The flow field is a grid object where each cell has a value in the [0, 2*math.pi] range representing movement direction.
  Example:
    -- Create a flow field where cells swirl in circles around its center:
    flow_field = object():grid(20, 20)
    flow_field:grid_set_dimensions(lun.w/2, lun.h/2, 24, 24)
    for i = 1, flow_field.w do
      for j = 1, flow_field.h do
        local x, y = flow_field:grid_get_cell_position(i, j)
        flow_field:grid_set(i, j, math.angle_to_point(x, y, flow_field.x, flow_field.y) + math.pi/2)
    -- Then in some mover's update function:
    self.a.x, self.a.y = self:mover_follow_flow_field(flow_field)
]]--
function mover:mover_follow_flow_field(flow_field)
  local x, y = math.ceil(self.x/flow_field.cell_w), math.ceil(self.y/flow_field.cell_h)
  local v = flow_field:grid_get(x, y)
  if x >= 1 and x <= 20 and v then
    local dx, dy = self.max_v.x*math.cos(v), self.max_v.y*math.sin(v)
    dx, dy = dx - self.v.x, dy - self.v.y
    dx, dy = math.limit(dx, dy, self.max_a)
    return dx, dy
  end
  return 0, 0
end
