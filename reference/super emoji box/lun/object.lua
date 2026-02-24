require 'lun.lun'

--[[
  TODO: rewrite docs here to be more comprehensive and explain everything about objects but also the tree and how it behaves in various conditions
  topics: object, object name, object tags, object parenting/children, tree, actions, unique names on trees, .dead, tag searching

  Every object in the game, except for Lua's default data types (number, string, table, etc), is an "object" instance.
  Every object has all engine functions injected in it via the mixin feature ("class_add" function in the class module).
  Thus, every object can do everything every other object can, with very few exceptions.
  This is a no-bureaucracy approach to making games that works well for me, someone who enjoys borderless thought and action.

  Objects are created like this:
    player = object()

  This creates "player" as an instance of type 'object':
    print(player:is'object') -> prints true

  To create your own types, create the object while passing a string:
    player = object'player'
    print(player:is'player') -> prints true

  Types are stored as keys in the self.tags attribute. One object may have multiple types:
    player = object'player'
    player.tags.controllable = true
    print(player:is'player' and player:is'controllable') -> prints true

  Behaviors are their own classes, defining their own unique functions that then get added to the object class.
  Generally each behavior should be initialized in the object before it can be used.
  Each behavior also sets itself as true on the object's tags:
    player = object():mover()
    print(player:is'mover') -> prints true

  There are two ways of creating objects. The first, by creating a class an then instantiating the object:
    player = class:class_new(object)
    function player:new() self:object('player'); self.x, self.y = lun.w/2, lun.h/2 end
    function player:update(dt) layer:circle(self.x, self.y, 8, lun.colors.fg[0]) end

    function init()
      objects = object():group()
      player_1 = player()
      objects:group_add(player_1)
    end
  In this example, the "player_1" instance is created and added to the "objects" group.
  All groups are automatically updated by the engine so in this case the player will automatically have its update function called.

  The other way of creating objects is this:
    player = function()
      return objects:group_add(object'player':create(function(self)
        self.x, self.y = lun.w/2, lun.h/2
      end, function(self, dt)
        layer:circle(self.x, self.y, 8, lun.colors.fg[0])
      end)
    end
  This is a more convenient way of defining new types of objects because it can be contained in a single function.
  It is, however, more expensive, due to the usage of two closures. Although if you're using this engine as it is right now,
  performance really shouldn't be your concern (in the sense that the engine is poorly optimized and you should be making games
  with it that don't really need that much processing power).
]]--
object = class:class_new()
object:class_add(animation)
object:class_add(animation_logic)
object:class_add(camera)
object:class_add(collider)
object:class_add(color)
object:class_add(engine)
object:class_add(grid)
object:class_add(input)
object:class_add(joint)
object:class_add(layer)
object:class_add(layout)
object:class_add(mover)
object:class_add(mouse_hover)
object:class_add(music_player)
object:class_add(normal_shake)
object:class_add(physics_world)
object:class_add(random)
object:class_add(sensor)
object:class_add(sensor_world)
object:class_add(shake_1d)
object:class_add(sound)
object:class_add(spring)
object:class_add(spring_1d)
object:class_add(spring_shake)
object:class_add(stats)
object:class_add(text)
object:class_add(tiled_map)
object:class_add(timer)

object.id = 0
-- This is here for when the object can be created directly without a class definition.
function object:new(name, t)
  self.name = name
  for k, v in pairs(t or {}) do self[k] = v end
  self.id = object.id
  object.id = object.id + 1
  self.tags = {}
  self.parents = {}
  self.children = {}
  self.actions = {}
  self.action_tags = {}
  self.actions_marked_for_removal = {}
  self.late_actions = {}
  self.late_action_tags = {}
  self.late_actions_marked_for_removal = {}
  self.dead = false -- removes from parent at the end of the frame when true
  self.slow_amount = 1
  self.step = 0 -- counts how many steps this object has been alive for 
  self.first_step = true -- only true when self.step <= 1, so only true once on its first step
  self.flashing = false
end

-- This is here for when a class needs to be initialized as an object (in the class' constructor).
function object:object(name, t)
  self.name = name
  for k, v in pairs(t or {}) do self[k] = v end
  self.id = object.id
  object.id = object.id + 1
  self.tags = {}
  self.parents = {}
  self.children = {}
  self.actions = {}
  self.action_tags = {}
  self.actions_marked_for_removal = {}
  self.late_actions = {}
  self.late_action_tags = {}
  self.late_actions_marked_for_removal = {}
  self.dead = false -- removes from parent at the end of the frame when true
  self.slow_amount = 1
  self.step = 0 -- counts how many steps this object has been alive for 
  self.first_step = true -- only true when self.step <= 1, so only true once on its first step
  self.flashing = false
  return self
end

--[[
  Attaches an action to the object and returns the object.
  The action function is called exactly once per frame as long as the object its attached to can be traversed to from the root node.
  The action will be run for the first time on the frame after it was attached to the object.
  The action function should accept two arguments: the object its attached to (self) and frame delta value (dt).
  If the action function returns true then the action will automatically be removed from its object at the end of the frame.
  Multiple actions may be attached to one object, and actions may have unique tags to differentiate between them.
  If the tag is omitted then it will be chosen automatically.
  The order in which actions within an object are run is based on the order in which they were attached to it.
--]]
function object:action(action, tag)
  local tag = tag or lun:uid()
  table.insert(self.action_tags, tag)
  self.actions[tag] = action
  return self
end

--[[
  Alias for an immediate action that only runs once. The function passed in will immediately be called.
  This is useful when creating objects locally as using an action that returns true has a delay of one frame before the constructor action is run.
--]]
function object:build(action)
  action(self)
  return self
end

--[[
  Exactly the same as "action" but with late actions instead.
  Late actions are actions that run at the end of the frame, after all actions for all nodes have already been run.
--]]
function object:late_action(action, tag)
  local tag = tag or lun:uid()
  table.insert(self.late_action_tags, tag)
  self.late_actions[tag] = action
  return self
end

--[[
  Adds a method to the object. This is the same as defining "class:method_name".
  This is useful when creating objects locally as you can chain this with build + action/late_action to build the object's behavior.
--]]
function object:method(name, action)
  if self[name] then error('"' .. name .. '" is already used as a field on this object.') end
  self[name] = action
  return self
end

--[[
  Updates this object's state. This is called exactly once per frame per object according to the tree's shape.
  An object may have multiple actions attached to it, and they all get called here in the sequence they were attached to the object.
  Some mixins are updated here, before any actions, for automation/convenience.
  This is named "_update" internally instead of "update" so the user can have his own "update" function named without conflicts.
--]]
function object:_update(dt)
  if not self:is('engine') then self.step = self.step + 1 end
  self.first_step = self.step <= 1

  local dt = dt*self.slow_amount
  self.actions_marked_for_removal = {}
  self.late_actions_marked_for_removal = {}

  if self.tags.timer then self:timer_update(dt) end
  if self.tags.animation_logic then self:animation_logic_update(dt) end
  if self.tags.spring then self:spring_update(dt) end
  if self.tags.normal_shake then self:normal_shake_update(dt) end
  if self.tags.spring_shake then self:spring_shake_update(dt) end
  if self.tags.mover then self:mover_update(dt) end
  if self.tags.mouse_hover then self:mouse_hover_update(dt) end

  if self.update then self:update(dt) end
  for _, action_tag in ipairs(self.action_tags) do
    if self.actions[action_tag](self, dt) then
      table.insert(self.actions_marked_for_removal, action_tag)
    end
  end
end

--[[
  Exactly the same as "_update" but with late actions instead.
  Some mixins are updated here, after all late actions, for automation/convenience.
--]]
function object:_late_update()
  if self.late_update then self:late_update() end
  for _, late_action_tag in ipairs(self.late_action_tags) do
    if self.late_actions[late_action_tag](self) then
      table.insert(self.late_actions_marked_for_removal, late_action_tag)
    end
  end
  if self.tags.stat then self:stats_post_update() end
end

--[[
  Removes all actions and late actions that were marked for removal in update or late_update.
  An object can have no actions or late actions attached to it and it will simply do nothing.
  To kill it, .dead must explicitly be set to true. When that happens, the object and its children will be removed from the tree.
  Dead objects will be destroyed after "cleanup" is called for all objects in the tree, and will also have their "destroy" function called.
--]]
function object:cleanup()
  while #self.actions_marked_for_removal > 0 do
    local action_tag = table.remove(self.actions_marked_for_removal)
    self.actions[action_tag] = nil
    array.delete(self.action_tags, action_tag)
  end
  while #self.late_actions_marked_for_removal > 0 do
    local late_action_tag = table.remove(self.late_actions_marked_for_removal)
    self.late_actions[action_tag] = nil
    array.delete(self.late_action_tags, late_action_tag)
  end
end

--[[
  Destroys anything created by the object that's not referenced internally.
  For now this is only collider + joint mixins.
--]]
function object:destroy()
  if self.tags.collider then self:collider_destroy() end
  if self.tags.joint then self:joint_destroy() end
  if self.tags.sensor then self:sensor_destroy() end
  self.destroyed = true
end

--[[
  Traverses the tree in DFS left-right order and collects all nodes into a list, then returns it.
  This function is automatically called once per frame on the root object to define the order in which all objects will be updated.
  It's also called to prune dead branches at the end of the frame.
  Maybe later I can try to implement a way to call this less times per frame by reusing results from previous calls, but for now this will do.
]]--
function object:get_all_children()
  local nodes = {}
  local visited = {}
  local stack = {}
  for i = #self.children, 1, -1 do table.insert(stack, self.children[i]) end
  while #stack > 0 do
    local node = table.remove(stack)
    if not visited[node] then
      visited[node] = true
      table.insert(nodes, node)
      for i = #node.children, 1, -1 do table.insert(stack, node.children[i]) end
    end
  end
  return nodes
end

--[[
  Traverses the tree up in DFS left-right order and collects all parents into a list, then returns it.
  I can't think of many uses for this function as usually you only want to find a specific parent with find_parent, but it's here for completion's sake.
--]]
function object:get_all_parents()
  local parents = {}
  local visited = {}
  local stack = {}
  for i = #self.parents, 1, -1 do table.insert(stack, self.parents[i]) end
  while #stack > 0 do
    local parent = table.remove(stack)
    if not visited[parent] then
      visited[parent] = true
      table.insert(parents, parent)
      for i = #parent.parents, 1, -1 do table.insert(stack, parent.parents[i]) end
    end
  end
  return parents
end

--[[
  Traverses the tree in DFS left-right order and returns the first node that has the given name or tag.
  Use this instead of get_all_children when you don't need to iterate over the entire branch and just want the first node that fits.
  Example:
    a = object('a')
    b = object('b')
    c = object('c')
    d = object('d')
    e = object('e')
    f = object('f')
    a:add(b, c)
    b:add(d, e)
    e:add(f)

    a:find_child('a') -> nil, a isn't its own child
    a:find_child('b') -> ref to object b
    a:find_child('e') -> ref to object e
    a:find_child('f') -> ref to object f
    a:find_child('g') -> nil
    b:find_child('c') -> nil, c is only a child of a
--]]
function object:find_child(name_or_tag)
  local stack = {}
  local visited = {}
  for i = #self.children, 1, -1 do table.insert(stack, self.children[i]) end
  while #stack > 0 do
    local node = table.remove(stack)
    if not visited[node] then
      visited[node] = true
      if node.name == name_or_tag or node.tags[name_or_tag] then
        return node
      else
        for i = #node.children, 1, -1 do table.insert(stack, node.children[i]) end
      end
    end
  end
end

--[[
  Traverses the tree up in DFS left-right order and returns the first parent that has the given name or tag.
  Use this instead of get_all_parents when you don't need to iterate over the entire tree and just want the first parent that fits.
  Example:
    a = object('a')
    b = object('b')
    c = object('c')
    d = object('d')
    e = object('e')
    f = object('f')
    a:add(b, c)
    b:add(d, e)
    c:add(d)
    d:add(f)

    f:find_parent('f') -> nil, f isn't its own parent
    f:find_parent('a') -> ref to object a
    f:find_parent('b') -> ref to object b
    f:find_parent('c') -> ref to object c
    f:find_parent('d') -> ref to object d
    f:find_parent('g') -> nil
    f:find_parent('e') -> nil
--]]
function object:find_parent(name_or_tag)
  local stack = {}
  local visited = {}
  for i = #self.parents, 1, -1 do table.insert(stack, self.parents[i]) end
  while #stack > 0 do
    local parent = table.remove(stack)
    if not visited[parent] then
      visited[parent] = true
      if parent.name == name_or_tag or parent.tags[name_or_tag] then
        return parent
      else
        for i = #parent.parents, 1, -1 do table.insert(stack, parent.parents[i]) end
      end
    end
  end
end

--[[
  Returns an iterator over all object's children in DFS left-right order.
  This goes over not only the object's direct children, but also the children's children and so on until leaf nodes are reached.
  Example:
    for i, child in self:child_pairs() do
      -- do something with child
    end
--]]
function object:child_pairs()
  local all_children = self:get_all_children()
  local i = 0
  return function()
    i = i + 1
    return i, all_children[i]
  end
end

--[[
  Removes all objects under this one if it is dead. This removes this entire branch from the tree by disconnecting its parents.
  All objects in this branch have "destroy" called, however internal parent/child links aren't removed, and only the link from self to its parents are.
  This means that if other objects are linking to any objects in this branch, the entire branch will leak. Need to test on how often that will actually happen.
  This function is called at the end of the frame for every .dead object that hasn't already been destroyed.
  Call order should be BFS for better performance, since .dead nodes higher up would be visited first, but in practice I think DFS works just as well.
--]]
function object:remove_dead_objects()
  if self.dead and not self.destroyed then
    local all_children = self:get_all_children()
    for i = #all_children, 1, -1 do
      local object = all_children[i]
      if #object.parents <= 1 then
        object:destroy()
      else
        local any_parent_not_part_of_this_branch = false
        for _, parent in ipairs(object.parents) do
          if not table.has(all_children, parent) and parent ~= self then
            any_parent_not_part_of_this_branch = true
            break
          end
        end
        -- Only destroy this object if all its direct parents are self's children or self itself.
        if not any_parent_not_part_of_this_branch then
          object:destroy()
        end
      end
    end
    for _, child in ipairs(self.children) do -- remove named links to children
      if self[child.name] == child then
        self[child.name] = nil
      end
    end
    self.children = {} -- remove link to all children
    for _, parent in ipairs(self.parents) do
      array.delete(parent.children, self) -- delete link to self on parents
      if parent[self.name] == self then -- remove named links from parents
        parent[self.name] = nil
      end
    end
    self:destroy()
  end
end

--[[
  Adds an object to the end of this object's list of children.
  This is the main way in which objects get updated, and for things to work you need to initially add objects to the tree's root node (lun).
  Self's .children table is added the child object.
  The added object's .parents table is added self.
  If the child object has a .name attribute and that name isn't in use by self's table, then it also gets indexed by it.
  If the parent object (self) has a .name attribute and that name isn't in use by the child's table, then it also gets indexed by it.
  If the name is already in use in either case, a warning message will be printed to the console.
  Example:
    player = object('player_1')
    lun:add(player) -> now lun.children[1] and lun.player_1 points to the player object, and player.parents[1] and player.lun points to lun
--]]
function object:add(...)
  for _, child in ipairs({...}) do
    table.insert(self.children, child)
    table.insert(child.parents, self)
    if child.name then
      if not self[child.name] then self[child.name] = child
      else print('LOG: child.name on object:add is already indexed by self - "' .. child.name .. '"') end
    end
    if self.name then
      if not child[self.name] then child[self.name] = self
      else print('LOG: parent.name on object:add is already indexed by self - "' .. self.name .. '"') end
    end
  end
  return self
end

--[[
  Returns true if this object is of the given type. This is no different from "if self.tags[type]".
  Examples:
    object'player':is'player'         -> true
    object'player':is'enemy'          -> false
    object():collider():is'collider'  -> true -- modules always set self.tags.module_name to true on initialization
    
]]--
function object:is(type)
  return self.tags[type]
end

--[[
  Tags this object with the given tags and returns self.
  This means self:is(tag) will return true for the passed in tags.
  This is useful when you need to identify or search for objects by some non-unique identifier that makes sense for your gameplay.
  Example:
    self:tag('projectile', 'enemy_projectile') -> now self.tags.projectile and self.tags.enemy_projectile are both true
--]]
function object:tag(...)
  for _, tag in ipairs({...}) do
    self.tags[tag] = true
  end
  return self
end

--[[
  Sets self.flashing to true for the given duration.
  This could be a function that change any variable for a duration, but given how often flashing happens it was created for this purpose alone.
  Example:
    lun:flash()     -> sets self.flashing to true for 0.1 seconds
    lun:flash(0.15) -> sets self.flashing to true for 0.15 seconds
  To flash an, as in make it flash white, you'd need to do this:
    game:draw(lun.images.image, self.x, self.y, 0, 1, 1, 0, 0, lun.colors.white[0], self.flashing and lun.shaders.combine)
  Which uses the "combine" shader with a white color to make the object turn white and thus flash as long as self.flashing is true.
]]--
function object:flash(duration)
  if not self.tags.timer then error('object must be initialized as a timer for the flash function to work') end
  self.flashing = true
  self:timer_after(duration or 0.15, function() self.flashing = false end, 'flashing')
end

--[[
  Slows the object by changing self.slow_amount to some value below 1 and then tweening it up to 1 again.
  The delta value passed to an object's function automatically gets multiplied by this value.
  Importantly, the object must be initialized as a timer otherwise the function will not work.
  Calling "lun:slow" will slow all groups, and thus all objects inside any group.
  Examples:
    lun:slow(0, 0)                -> stops the simulation for 1 frame, since on the next it ends and sets self.slow_amount to 1
    lun:slow(1, 1)                -> does nothing
    lun:slow(0.5, 0.5)            -> slows down to 0.5 for 0.5s using the math.cubic_in_out easing method
    lun:slow(0.2, 1, math.linear) -> slows down to 0.2 for 1s using the math.linear easing method
]]--
function object:slow(slow_amount, duration, tween_method)
  if not self.tags.timer then error('object must be initialized as a timer for the slow function to work') end
  local slow_amount = slow_amount or 0.5
  self:timer_tween(duration or 0.5, self, {slow_amount = 1}, tween_method or math.cubic_in_out, function() self.slow_amount = 1 end, 'slow')
end

--[[
  Returns a unique id.
  This just increments object's self.self.id attribute and returns that value.
]]--
function object:uid()
  object.id = object.id + 1
  return object.id
end
