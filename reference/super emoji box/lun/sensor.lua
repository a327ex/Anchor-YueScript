--[[
  Module responsible for adding collision detection capabilities to an object. It works in conjunction with the sensor_world module.
  For a collision to be reported, both objects have to be sensors.
  Sensors are intented to be cheaper alternatives to using the physics engine when all you need is to know if two objects are colliding.
  To read collisions for a given sensor, use "self.sensor_collisions.enter", "self.sensor_collisions.active" and "self.sensor_collisions.exit".
  Each of these is a table that is populated every frame with other sensors that are engaged in the given collision with this sensor.
  So in an update function you'd do:
    for object, _ in pairs(self.sensor_collisions.enter) do
      -- do something with self and object
    end
  To go through all the "enter" collisions this frame.
  enter and exit collisions are always true only on the frame they happened, while active is true during all frames when the collision is happening.
  A sensor receives its shape, as well as the attributes that make up that shape as its arguments:
    'rectangle', width, height
    'circle', radius
--]]
sensor = class:class_new()
function sensor:sensor(shape_type, a, b)
  self.tags.sensor = true
  self.shape_type = shape_type
  if self.shape_type == 'rectangle' then
    self.w, self.h = a, b
  elseif self.shape_type == 'circle' then
    self.rs = a
    self.w, self.h = 2*self.rs, 2*self.rs
  end
  self.sensor_collisions = {enter = {}, active = {}, exit = {}}
  table.insert(lun.sensors, self)
  return self
end

function sensor:sensor_update(dt)

end

function sensor:sensor_destroy()
  self.sensor_collisions = {enter = {}, active = {}, exit = {}}
end
