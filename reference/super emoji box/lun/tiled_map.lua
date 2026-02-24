--[[
  Module that reads a map created with Tiled (and exported as a .lua file).
  This assumes that the map is set up in some very specific ways which are described in each method that makes up this module.
--]]
tiled_map = class:class_new()
function tiled_map:_tiled_map(filename)
  self.tags.tiled_map = true
  self.tiled_map_data = require(filename)
  self.w, self.h = self.tiled_map_data.width, self.tiled_map_data.height
  self.tile_w, self.tile_h = self.tiled_map_data.tilewidth, self.tiled_map_data.tileheight
  return self
end

--[[
  Creates and returns solid vertices based on the map's "solids" layer. If a such a layer isn't defined then nothing will happen.
  ox and oy can optionally be passed in as offsets on all vertices that are read from the map.
  The returned table is list of all vertices with odd = x and even = y.
--]]
function tiled_map:tiled_map_get_solid_vertices(ox, oy)
  local solids = {}
  local objects = self:tiled_map_get_objects_from_layer('solids')
  for _, object in ipairs(objects) do
    if object.shape == 'rectangle' then
      local vertices = math.to_rectangle_vertices(object.x, object.y, object.x + object.width, object.y + object.height)
      for i = 1, #vertices, 2 do
        vertices[i] = vertices[i] + (ox or 0)
        vertices[i+1] = vertices[i+1] + (oy or 0)
      end
      table.insert(solids, vertices)
    elseif object.shape == 'polygon' then
      local vertices = {}
      for i = 1, #object.polygon do
        table.insert(vertices, object.x + object.polygon[i].x + (ox or 0))
        table.insert(vertices, object.y + object.polygon[i].y + (oy or 0))
      end
      table.insert(solids, vertices)
    end
  end
  return solids
end

--[[
  Returns a table of objects from an object layer with the given name. If the layer isn't an object layer then the returned table will be empty.
  Objects returned have the properties set up exactly as they are exported from Tiled.
  To generate the .lua exported file for a given .tmx map, choose "export as" and then ".lua".
--]]
function tiled_map:tiled_map_get_objects_from_layer(layer_name, type_string, ox, oy)
  local objects = {}
  for _, layer in ipairs(self.tiled_map_data.layers) do
    if layer.type == 'objectgroup' and layer.name == layer_name then
      for _, object in ipairs(layer.objects) do
        if not type_string or (type_string and object.type == type_string) then
          for k, v in pairs(object.properties) do object[k] = v end
          object.x = object.x + (ox or 0)
          object.y = object.y + (oy or 0)
          table.insert(objects, object)
        end
      end
    end
  end
  return objects
end
