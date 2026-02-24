--[[
  Module that turns the object into a sensor world.
  This works in conjunction with the sensor module.
  This module is nothing more than a manager for all sensors, running the appropriate collision detection functions and setting collision state for each sensor.
  "lun" is automatically a sensor world, and "sensor_world_update" and "sensor_world_post_update" are called for it.
  If you create your own sensor world instead, you must call those two functions manually yourself.
]]--
sensor_world = class:class_new()
function sensor_world:sensor_world()
  self.tags.sensor_world = true
  self.sensors = {}
  return self
end

function sensor_world:sensor_world_update(dt)
  for i = 1, #self.sensors do
    for j = i+1, #self.sensors do
      local sensor_1, sensor_2 = self.sensors[i], self.sensors[j]
      if sensor_1.shape_type == 'rectangle' and sensor_2.shape_type == 'rectangle' then
        if math.rectangle_rectangle(sensor_1.x, sensor_1.y, sensor_1.w, sensor_1.h, sensor_2.x, sensor_2.y, sensor_2.w, sensor_2.h) then
          if not sensor_1.sensor_collisions.active[sensor_2] then sensor_1.sensor_collisions.enter[sensor_2] = true end
          if not sensor_2.sensor_collisions.active[sensor_1] then sensor_2.sensor_collisions.enter[sensor_1] = true end
          sensor_1.sensor_collisions.active[sensor_2] = true
          sensor_2.sensor_collisions.active[sensor_1] = true
        else
          if sensor_1.sensor_collisions.active[sensor_2] then
            sensor_1.sensor_collisions.active[sensor_2] = false
            sensor_1.sensor_collisions.exit[sensor_2] = true
          end
          if sensor_2.sensor_collisions.active[sensor_1] then
            sensor_2.sensor_collisions.active[sensor_1] = false
            sensor_2.sensor_collisions.exit[sensor_1] = true
          end
        end
      elseif sensor_1.shape_type == 'circle' and sensor_2.shape_type == 'circle' then
        if math.circle_circle(sensor_1.x, sensor_1.y, sensor_1.rs, sensor_2.x, sensor_2.y, sensor_2.rs) then
          if not sensor_1.sensor_collisions.active[sensor_2] then sensor_1.sensor_collisions.enter[sensor_2] = true end
          if not sensor_2.sensor_collisions.active[sensor_1] then sensor_2.sensor_collisions.enter[sensor_1] = true end
          sensor_1.sensor_collisions.active[sensor_2] = true
          sensor_2.sensor_collisions.active[sensor_1] = true
        else
          if sensor_1.sensor_collisions.active[sensor_2] then
            sensor_1.sensor_collisions.active[sensor_2] = false
            sensor_1.sensor_collisions.exit[sensor_2] = true
          end
          if sensor_2.sensor_collisions.active[sensor_1] then
            sensor_2.sensor_collisions.active[sensor_1] = false
            sensor_2.sensor_collisions.exit[sensor_1] = true
          end
        end
      elseif (sensor_1.shape_type == 'rectangle' and sensor_2.shape_type == 'circle') then
        if math.circle_rectangle(sensor_2.x, sensor_2.y, sensor_2.rs, sensor_1.x, sensor_1.y, sensor_1.w, sensor_1.h) then
          if not sensor_1.sensor_collisions.active[sensor_2] then sensor_1.sensor_collisions.enter[sensor_2] = true end
          if not sensor_2.sensor_collisions.active[sensor_1] then sensor_2.sensor_collisions.enter[sensor_1] = true end
          sensor_1.sensor_collisions.active[sensor_2] = true
          sensor_2.sensor_collisions.active[sensor_1] = true
        else
          if sensor_1.sensor_collisions.active[sensor_2] then
            sensor_1.sensor_collisions.active[sensor_2] = false
            sensor_1.sensor_collisions.exit[sensor_2] = true
          end
          if sensor_2.sensor_collisions.active[sensor_1] then
            sensor_2.sensor_collisions.active[sensor_1] = false
            sensor_2.sensor_collisions.exit[sensor_1] = true
          end
        end
      elseif (sensor_1.shape_type == 'circle' and sensor_2.shape_type == 'rectangle') then
        if math.circle_rectangle(sensor_1.x, sensor_1.y, sensor_1.rs, sensor_2.x, sensor_2.y, sensor_2.w, sensor_2.h) then
          if not sensor_1.sensor_collisions.active[sensor_2] then sensor_1.sensor_collisions.enter[sensor_2] = true end
          if not sensor_2.sensor_collisions.active[sensor_1] then sensor_2.sensor_collisions.enter[sensor_1] = true end
          sensor_1.sensor_collisions.active[sensor_2] = true
          sensor_2.sensor_collisions.active[sensor_1] = true
        else
          if sensor_1.sensor_collisions.active[sensor_2] then
            sensor_1.sensor_collisions.active[sensor_2] = false
            sensor_1.sensor_collisions.exit[sensor_2] = true
          end
          if sensor_2.sensor_collisions.active[sensor_1] then
            sensor_2.sensor_collisions.active[sensor_1] = false
            sensor_2.sensor_collisions.exit[sensor_1] = true
          end
        end
      end
    end
  end
end

function sensor_world:sensor_world_post_update()
  for _, sensor in ipairs(self.sensors) do
    sensor.sensor_collisions.enter = {}
    sensor.sensor_collisions.exit = {}
  end
  for i = #self.sensors, 1, -1 do
    if self.sensors[i].dead or self.sensors[i].destroyed then
      table.remove(self.sensors, i)
    end
  end
end
