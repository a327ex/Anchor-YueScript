--[[
  The joint module is a direct copy of a box2d joint. It works in conjunction with the physics_world and collider modules.
  This should be used whenever there's a need to join two colliders together.
  A joint receives several arguments. 
    joint_type    - can currently only be 'revolute', but could be any Box2D joint, see https://love2d.org/wiki/Joint
    a, b, c, d, e - arguments specific to each individual type of joint
    More details on each joint type:
      'revolute', collider_1, collider_2, x, y, collide_connected (should the bodies collider with each other (boolean))
]]--
joint = class:class_new()
function joint:joint(joint_type, a, b, c, d, e)
  self.tags.joint = true
  self.joint_type = joint_type

  if self.joint_type == 'revolute' then
    self.joint = love.physics.newRevoluteJoint(a.body, b.body, c, d, e)
  end
  return self
end

function joint:joint_draw(layer, color, line_width)
  local color = color or lun.colors.white[0]
  x1, y1, x2, y2 = self.joint:getAnchors()
  layer:circle(x1, y1, 4, color, line_width)
  layer:circle(x2, y2, 4, color, line_width)
end

function joint:joint_destroy()
  self.dead = true
  if self.joint and not self.joint:isDestroyed() then
    self.joint:destroy()
    self.joint = nil
  end
end
