--[[
  Adds mouse hovering abilities to an object.
  This is simple mixin that sets .hot to true when the mouse is hovering over the object, and false otherwise.
  The object must have .w and .h attributes set to some value before the first update is run.
--]]
mouse_hover = class:class_new()
function mouse_hover:mouse_hover()
  self.tags.mouse_hover = true
  self.hot = false
  return self
end

function mouse_hover:mouse_hover_update(dt)
  if math.point_rectangle(lun.mouse.x, lun.mouse.y, self.x, self.y, self.w, self.h) then
    self.hot = true
  else self.hot = false end
end
