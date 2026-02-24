-- Require external libraries.
utf8 = require 'lun.external.utf8'
profile = require 'lun.external.profile'
sort = require 'lun.external.sort'

-- Require all modules.
require 'lun.class'
require 'lun.math'
require 'lun.string'
require 'lun.animation'
require 'lun.array'
require 'lun.camera'
require 'lun.collider'
require 'lun.color'
require 'lun.grid'
require 'lun.input'
require 'lun.joint'
require 'lun.layer'
require 'lun.mover'
require 'lun.mouse_hover'
require 'lun.music_player'
require 'lun.physics_world'
require 'lun.random'
require 'lun.sensor'
require 'lun.sensor_world'
require 'lun.shake'
require 'lun.sound'
require 'lun.spring'
require 'lun.stats'
require 'lun.text'
require 'lun.tiled_map'
require 'lun.timer'
require 'lun.ui'

engine = class:class_new()
function engine:engine()
  self.tags.engine = true
  self.time = 0
  self.step = 0
  self.frame = 0
  self.timescale = 1
  self.framerate = 60
  self.sleep = .001
  self.lag = 0
  self.rate = 1/144
  self.max_frame_skip = 25
  self.last_frame = 0

  self.fonts = {}
  self.images = {}
  self.layers = {}
  self.shaders = {}
  self.sounds = {}
  self.sound_tags = {}
  self._animation_frames = {}
  self.tiled_maps = {}
  return self
end

--[[
  Starts the engine. This must be called at the top of the init function in main.yue or things won't work.
  Arguments passed in are:
    title           - the game's title, this is also the name of the game's save data folder in AppData/Roaming/LOVE
    w               - the game's internal width, by default every canvas is created with this value as its width
    h               - the game's internal height
    sx              - the game's horizontal scale that will multiply by internal width to target the desired window size
    sy              - the game's vertical scale
    theme           - the colors that will populate the lun.colors table
    visual_mode - can be 'rough' or 'smooth'; all fonts, images and canvases get loaded and displayed differently based on it
    force_first_run - forces the game to run as if it was the first time on the user's computer

  This function does these things in this order:
    1. Load any previously saved state for this game
    2. If it's the first time the game is running, set graphics and window state to default values based on what was passed in
    3. If it's not the first time, set graphics and window state to values that were saved on previous runs of the game
]]--
function engine:engine_start(title, w, h, sx, sy, theme, visual_mode, force_first_run)
  self.title = title or 'Lun'
  self.w = w or 480
  self.h = h or 270
  self.sx = sx or 3
  self.sy = sy or 3
  self.theme = theme or 'default'
  self.visual_mode = visual_mode or 'rough'
  self.force_first_run = force_first_run or true

  love.filesystem.setIdentity(self.title)
  if not self.force_first_run then
    self:engine_load_state()
  else
    self.device_state = {first_run = true}
    self.game_state = {first_run = true}
  end

  love.window.setTitle(self.title)
  if self.visual_mode == 'rough' then
    love.graphics.setLineStyle('rough')
    love.graphics.setDefaultFilter('nearest', 'nearest', 0)
  else
    love.graphics.setLineStyle('smooth')
    love.graphics.setDefaultFilter('linear', 'linear', 8)
  end

  if self.device_state.first_run then
    self.rx, self.ry = 0, 0
    _, _, flags = love.window.getMode()
    desktop_w, desktop_h = love.window.getDesktopDimensions(flags.display)
    self.framerate = flags.refreshrate == 0 and 60 or flags.refreshrate
    self.display = flags.display
    self.borderless = true
    self.resizable = false
    self:engine_resize(self.w*self.sx, self.h*self.sy)
    self:camera(self.w/2, self.h/2):normal_shake():spring_shake()
  else
    self.sx, self.sy = self.device_state.sx, self.device_state.sy
    self.rx, self.ry = self.device_state.rx, self.device_state.ry
    _, _, flags = love.window.getMode()
    self.framerate = self.device_state.framerate
    self.display = self.device_state.display
    self.borderless = self.device_state.borderless
    self.resizable = self.device_state.resizable
    love.window.updateMode(self.w*self.sx, self.h*self.sy)
    self:camera(self.w/2, self.h/2):normal_shake():spring_shake()
  end
  self:engine_set_theme(self.theme)
  self:layer()
  self:font('default', 'lun/assets/Quicksand-Regular.ttf', 18)
end

--[[
  Loads self.device_state and self.game_state from the device_state.txt and game_state.txt files.
  If it's the first time the game is running, then simply sets those tables accordingly.
]]--
function engine:engine_load_state()
  self.device_state = self:load_table 'device_state.txt'
  self.game_state = self:load_stable 'game_state.txt'
  if not self.device_state then self.device_state = {first_run = true} end
  if not self.game_state then self.game_state = {first_run = true} end
end

--[[
  Recalculates the game's scaling (self.sx, self.sy) and remainder (self.rx, self.ry) variables to fit with the target width and height.
]]--
function engine:engine_resize(w, h)
  if w/self.w == h/self.h then -- can multiply on x and y by the same value
    self.rx, self.ry = 0, 0
    self.sx, self.sy = w/self.w, h/self.h
  else
    scale = math.min(w/self.w, h/self.h)
    self.rx, self.ry = w-scale*self.w, h-scale*self.h -- remainder on both x and y to be used later for letterboxing
    self.sx, self.sy = scale, scale
  end
  self:engine_update_mode_and_set_window_state()
end

--[[
  Recalculates the game's scaling by s (defaults to 1) on both x and y scales.
  If the value passed goes beyond what the current display supports then it wraps down to the lowest value possible.
]]--
function engine:engine_resize_up(s)
  local s = s or 1
  sx, sy = self.sx + s, self.sy + s
  _, _, flags = love.window.getMode()
  wx, wy = love.window.getDesktopDimensions(flags.display)
  if self.w*sx > wx or self.h*sy > wy then sx, sy = 1, 1 end
  self:engine_resize(self.w*sx, self.h*sy)
end

--[[
  Saves self.device_state and self.game_state to the device_state.txt and game_state.txt files.
  These files are located at AppData/Roaming/LOVE/self.title.
]]--
function engine:engine_save_state()
  if self.device_state.first_run then self.device_state.first_run = false end
  if self.game_state.first_run then self.game_state.first_run = false end
  self:save_table('device_state.txt', self.device_state)
  self:save_table('game_state.txt', self.game_state)
end

--[[
  Sets the application's icon.
]]--
function engine:engine_set_icon(filename)
  love.window.setIcon(love.image.newImageData(filename))
end

--{{{ engine_set_theme
function engine:engine_set_theme(theme)
  self.theme = theme or 'default'
    if self.theme == 'default' then
      self.colors = {
        white = object():color_255(255, 255, 255, 255, 0.025),
        black = object():color_255(0, 0, 0, 255, 0.025),
        fg = object():color_255(255, 255, 255, 255, 0.025),
        bg = object():color_255(0, 0, 0, 255, 0.025),
        gray1 = object():color_255(20, 20, 20, 255, 0.025),
        gray2 = object():color_255(60, 50, 50, 255, 0.025),
        gray3 = object():color_255(70, 70, 70, 255, 0.025),
        gray4 = object():color_255(162, 162, 162, 255, 0.025),
        gray5 = object():color_255(224, 224, 224, 255, 0.025),
        red = object():color_255(210, 63, 78, 255, 0.025),
        red1 = object():color_255(140, 50, 50, 255, 0.025),
        red2 = object():color_255(192, 63, 46, 255, 0.025),
        red3 = object():color_255(223, 173, 163, 255, 0.025),
      }
    elseif self.theme == 'snkrx' then
      self.colors = {
        white = object():color_255(255, 255, 255, 255, 0.025),
        black = object():color_255(0, 0, 0, 255, 0.025),
        gray = object():color_255(128, 128, 128, 255, 0.025),
        bg = object():color_255(48, 48, 48, 255, 0.025),
        fg = object():color_255(218, 218, 218, 255, 0.025),
        yellow = object():color_255(250, 207, 0, 255, 0.025),
        orange = object():color_255(240, 112, 33, 255, 0.025),
        blue = object():color_255(1, 155, 214, 255, 0.025),
        green = object():color_255(139, 191, 64, 255, 0.025),
        red = object():color_255(233, 29, 57, 255, 0.025),
        purple = object():color_255(142, 85, 158, 255, 0.025),
      }
    elseif self.theme == 'bytepath' then -- https =//coolors.co/191516-f5efed-52b3cb-b26ca1-79b159-ffb833-f4903e-d84654
      self.colors = {
        white = object():color_255(255, 255, 255, 255, 0.025),
        black = object():color_255(0, 0, 0, 255, 0.025),
        gray = object():color_255(128, 128, 128, 255, 0.025),
        bg = object():color_hex('#111111ff', 0.025),
        fg = object():color_hex('#dededeff', 0.025),
        yellow = object():color_hex('#ffb833ff', 0.025),
        orange = object():color_hex('#f4903eff', 0.025),
        blue = object():color_hex('#52b3cbff', 0.025),
        green = object():color_hex('#79b159ff', 0.025),
        red = object():color_hex('#d84654ff', 0.025),
        purple = object():color_hex('#b26ca1ff', 0.025),
      }
    elseif self.theme == 'twitter_emoji' then -- colors taken from twitter emoji set
      self.colors = {
        white = object():color_255(255, 255, 255, 255, 0.01),
        black = object():color_255(0, 0, 0, 255, 0.01),
        gray = object():color_255(128, 128, 128, 255, 0.01),
        bg = object():color_255(48, 49, 50, 255, 0.01),
        fg = object():color_255(231, 232, 233, 255, 0.01),
        fg_dark = object():color_255(201, 202, 203, 255, 0.01),
        yellow = object():color_255(253, 205, 86, 255, 0.01),
        orange = object():color_255(244, 146, 0, 255, 0.01),
        blue = object():color_255(83, 175, 239, 255, 0.01),
        green = object():color_255(122, 179, 87, 255, 0.01),
        red = object():color_255(223, 37, 64, 255, 0.01),
        purple = object():color_255(172, 144, 216, 255, 0.01),
        brown = object():color_255(195, 105, 77, 255, 0.01),
      }
    elseif self.theme == 'google_noto' then -- colors taken from google noto emoji set
      self.colors = {
        white = object():color_255(255, 255, 255, 255, 0.025),
        black = object():color_255(0, 0, 0, 255, 0.025),
        gray = object():color_255(128, 128, 128, 255, 0.025),
        bg = object():color_255(66, 66, 66, 255, 0.025),
        fg = object():color_255(224, 224, 224, 255, 0.025),
        yellow = object():color_255(255, 205, 46, 255, 0.025),
        orange = object():color_255(255, 133, 0, 255, 0.025),
        blue = object():color_255(18, 119, 211, 255, 0.025),
        green = object():color_255(125, 180, 64, 255, 0.025),
        red = object():color_255(244, 65, 51, 255, 0.025),
        purple = object():color_255(172, 69, 189, 255, 0.025),
        brown = object():color_255(184, 109, 83, 255, 0.025),
      }
    elseif self.theme == 'yoru' then -- https =//github.com/rxyhn/yoru/
      self.colors = {
        white = object():color_255(255, 255, 255, 255, 0.025),
        black = object():color_255(0, 0, 0, 255, 0.025),
        gray = object():color_255(128, 128, 128, 255, 0.025),
        fg = object():color_hex('#edeff0ff', 0.01),
        bg = object():color_hex('#0c0e0fff', 0.01),
        white1 = object():color_hex('#e4e6e7ff', 0.01),
        white2 = object():color_hex('#f2f4f5ff', 0.01),
        black1 = object():color_hex('#232526ff', 0.01),
        black2 = object():color_hex('#2c2e2fff', 0.01),
        red1 = object():color_hex('#df5b61ff', 0.01),
        red2 = object():color_hex('#e8646aff', 0.01),
        green1 = object():color_hex('#78b892ff', 0.01),
        green2 = object():color_hex('#81c19bff', 0.01),
        yellow1 = object():color_hex('#de8f78ff', 0.01),
        yellow2 = object():color_hex('#e79881ff', 0.01),
        blue1 = object():color_hex('#6791c9ff', 0.01),
        blue2 = object():color_hex('#709ad2ff', 0.01),
        magenta1 = object():color_hex('#bc83e3ff', 0.01),
        magenta2 = object():color_hex('#c58cecff', 0.01),
        cyan1 = object():color_hex('#67afc1ff', 0.01),
        cyan2 = object():color_hex('#70b8caff', 0.01),
      }
    elseif self.theme == 'isle_of_lore' then -- https =//stevencolling.itch.io/isle-of-lore-2-hex-tiles-regular
      self.colors = {
        white = object():color_hex('#ffffffff', 0.025),
        fg = object():color_hex('#161616ff', 0.025),
        bg = object():color_hex('#efefefff', 0.025),
        bg_dark = object():color_hex('#e6e6e6ff', 0.025),
        cloud_light = object():color_hex('#dadadaff', 0.025),
        cloud_dark = object():color_hex('#797979ff', 0.025),
        dark = object():color_hex('#161616ff', 0.025),
        gray_light = object():color_hex('#262626ff', 0.025),
        gray_dark = object():color_hex('#1f1f1fff', 0.025),
        blue_light = object():color_hex('#56837fff', 0.025),
        blue_medium = object():color_hex('#3c5858ff', 0.025),
        blue_dark = object():color_hex('#263236ff', 0.025),
        brown_light = object():color_hex('#92744dff', 0.025),
        brown_dark = object():color_hex('#644939ff', 0.025),
        green_light = object():color_hex('#e8df63ff', 0.025),
        green_medium = object():color_hex('#889954ff', 0.025),
        green_dark = object():color_hex('#3a5241ff', 0.025),
        red = object():color_hex('#9c4741ff', 0.025),
        orange = object():color_hex('#d09a54ff', 0.025),
        yellow = object():color_hex('#edc95eff', 0.025),
        water_light = object():color_hex('#51c4b9ff', 0.025),
        water_medium = object():color_hex('#35a1a0ff', 0.025),
        water_dark = object():color_hex('#37838bff', 0.025),
        stone = object():color_hex('#a78979ff', 0.025),
        fire = object():color_hex('#ba433aff', 0.025),
        sand_light = object():color_hex('#ffd66cff', 0.025),
        sand_medium = object():color_hex('#dcb95fff', 0.025),
        sand_dark = object():color_hex('#a37f49ff', 0.025),
        snow_light = object():color_hex('#a2e9deff', 0.025),
        snow_medium = object():color_hex('#4b8588ff', 0.025),
        snow_dark = object():color_hex('#28434bff', 0.025),
        -- Unused
        fire_orange = object():color_hex('#df9c45ff', 0.025),
        fire_yellow = object():color_hex('#fbd050ff', 0.025),
        purple = object():color_hex('#5e40a3ff', 0.025),
        red_dark = object():color_hex('#662c2dff', 0.025),
        skin = object():color_hex('#a78979ff', 0.025),
        smoke = object():color_hex('#4a4a4aff', 0.025),
        skyblue_light = object():color_hex('#50b1d8ff', 0.025),
        skyblue_medium = object():color_hex('#3979bcff', 0.025),
      }
    elseif self.theme == 'reff_emoji' then -- https =//reffpixels.itch.io/pixelemoji
      self.colors = {
        white = object():color_255(255, 255, 255, 255, 0.01),
        black = object():color_255(0, 0, 0, 255, 0.01),
        gray = object():color_255(124, 131, 157, 255, 0.01),
        bg = object():color_255(51, 49, 67, 255, 0.01),
        fg = object():color_255(199, 211, 237, 255, 0.01),
        yellow = object():color_255(255, 207, 67, 255, 0.01),
        orange = object():color_255(255, 126, 30, 255, 0.01),
        blue = object():color_255(5, 127, 236, 255, 0.01),
        light_blue = object():color_255(18, 192, 253, 255, 0.01),
        green = object():color_255(99, 225, 46, 255, 0.01),
        red = object():color_255(255, 77, 50, 255, 0.01),
        pink = object():color_255(255, 126, 153, 255, 0.01),
        purple = object():color_255(220, 80, 205, 255, 0.01),
        brown = object():color_255(209, 91, 45, 255, 0.01),
      }
    elseif self.theme == 'sully' then -- https://x.com/artofsully/status/1792308989759279521
      self.colors = {
        white = object():color_255(255, 255, 255, 255, 0.025),
        black = object():color_255(0, 0, 0, 255, 0.025),
        bg = object():color_255(61, 61, 60, 255, 0.01),
        fg = object():color_255(255, 255, 255, 255, 0.01),
        blue = {
          off = object():color_255(250, 55, 65, 255, 0.01),
          [1] = object():color_255(119, 155, 208, 255, 0.01),
          [2] = object():color_255(86, 132, 201, 255, 0.01),
          [3] = object():color_255(53, 100, 177, 255, 0.01),
          [4] = object():color_255(38, 74, 125, 255, 0.01),
        },
        orange = {
          off = object():color_255(255, 125, 165, 255, 0.01),
          [1] = object():color_255(255, 165, 15, 255, 0.01),
          [2] = object():color_255(255, 150, 0, 255, 0.01),
          [3] = object():color_255(251, 120, 0, 255, 0.01),
          [4] = object():color_255(173, 75, 8, 255, 0.01),
        },
        green = {
          off = object():color_255(255, 160, 65, 255, 0.01),
          [1] = object():color_255(138, 165, 86, 255, 0.01),
          [2] = object():color_255(118, 146, 65, 255, 0.01),
          [3] = object():color_255(81, 102, 49, 255, 0.01),
          [4] = object():color_255(70, 77, 46, 255, 0.01),
        },
        purple = {
          off = object():color_255(195, 125, 251, 255, 0.01),
          [1] = object():color_255(211, 208, 240, 255, 0.01),
          [2] = object():color_255(180, 183, 224, 255, 0.01),
          [3] = object():color_255(157, 160, 220, 255, 0.01),
          [4] = object():color_255(114, 88, 180, 255, 0.01),
        },
        aqua = {
          off = object():color_255(131, 158, 242, 255, 0.01),
          [1] = object():color_255(79, 196, 217, 255, 0.01),
          [2] = object():color_255(36, 176, 195, 255, 0.01),
          [3] = object():color_255(31, 145, 167, 255, 0.01),
          [4] = object():color_255(17, 100, 122, 255, 0.01),
        },
        brown = {
          off = object():color_255(107, 120, 80, 255, 0.01),
          [1] = object():color_255(215, 124, 76, 255, 0.01),
          [2] = object():color_255(196, 110, 61, 255, 0.01),
          [3] = object():color_255(144, 78, 47, 255, 0.01),
          [4] = object():color_255(102, 59, 32, 255, 0.01),
        },
      }
    else
      error('theme name "' .. self.theme .. '" does not exist')
    end
  love.graphics.setBackgroundColor(unpack(self.colors.bg:color_to_table()))
  love.graphics.setColor(unpack(self.colors.fg:color_to_table()))
end
--}}}

--[[
  Quits the application.
]]--
function engine:engine_quit()
  love.event.quit()
end

--[[
  1. Updates self.borderless, self.resizable and self.logical_fullscreen state based on the window's size.
  2. Updates the window as well as self.device_state with these updated values.
  3. Saves everything to disk.
  self.borderless and self.logical_fullscreen are set to true whenever the window size matches the desktop's resolution.
  self.resizable is set to true whenever the window size doesn't match the desktop's resolution, false otherwise.
]]--
function engine:engine_update_mode_and_set_window_state()
  _, _, flags = love.window.getMode()
  wx, wy = love.window.getDesktopDimensions(flags.display)
  if self.w*self.sx == wx and self.h*self.sy == wy then
    self.borderless = true
    self.resizable = false
    self.logical_fullscreen = true
  else
    self.borderless = false
    self.resizable = true
    self.logical_fullscreen = false
  end
  self.display = flags.display
  love.window.updateMode(self.w*self.sx, self.h*self.sy, {borderless = self.borderless, resizable = self.resizable, display = self.display})

  if self.device_state.first_run then
    _, _, flags = love.window.getMode()
    self.framerate = flags.refreshrate
  end

  self.device_state.sx, self.device_state.sy = self.sx, self.sy
  self.device_state.rx, self.device_state.ry = self.rx, self.ry
  self.device_state.display = self.display
  self.device_state.framerate = self.framerate
  self.device_state.borderless = self.device_state.borderless
  self.device_state.resizable = self.device_state.resizable
  self:engine_save_state()
end

--[[
  Loads and adds an animation's frames to the engine object.
  Added animation frames can be accessed via lun.animation_frames.name.
  Example:
    lun:image('player_spritesheet', 'assets/player_spritesheet.png')
    lun:animation_frames('player_walk', 'player_spritesheet', 32, 32, {{1, 1}, {2, 1}})
]]--
function engine:animation_frames(name, image_name, frame_w, frame_h, frames_list)
  local af = {source = self.images[image_name], frame_w = frame_w, frame_h = frame_h, frames_list = frames_list}
  if type(frames_list) == 'number' then -- the source is a single row spritesheet and the number of frames is specified
    local frames_list = {}
    for i = 1, #af.frames_list do table.insert(frames_list, {i, 1}) end
    af.frames_list = frames_list
  elseif not frames_list then
    frames_list = {}
    for i = 1, math.floor(af.source.w/af.frame_w) do table.insert(frames_list, {i, 1}) end
    af.frames_list = frames_list
  end

  af.frames = {}
  for i, frame in ipairs(af.frames_list) do
    af.frames[i] = {quad = love.graphics.newQuad((frame[1]-1)*af.frame_w, (frame[2]-1)*af.frame_h, af.frame_w, af.frame_h, af.source.w, af.source.h),
      w =  af.frame_w, h = af.frame_h}
  end
  af.size = #af.frames
  self._animation_frames[name] = af
  return self
end

--[[
  Loads and adds a font to the engine object.
  Added fonts can be accessed via lun.fonts.name.
  Example:
    lun:font('quicksand', 'assets/Quicksand-Regular.ttf', 14)
]]--
function engine:font(name, filename, font_size, hinting)
  font = {object = love.graphics.newFont(filename, font_size, lun.visual_mode == 'rough' and 'mono' or 'light')}
  font.h = font.object:getHeight()
  self.fonts[name] = font
  return self
end

--[[
  Returns the width of a given text in pixels with the font of the given name.
  Example:
    lun:font_get_text_width('quicksand', 'Some text') -> returns the width of 'Some text' in pixels using the 'quicksand' font
]]--
function engine:font_get_text_width(name, text)
  return self.fonts[name].object:getWidth(text)
end

--[[
  Loads and adds an image to the engine object.
  Added images can be accessed via lun.images.name.
  If w and h are defined, then the spritesheet is loaded as multiple individual images of size w, h.
  In that case, "name" should contain a list of names for each image (order is left to right, top to bottom).
  A padding value (default 0) can also be defined to specify the amount of empty space between each image on the spritesheet.
  Example:
    lun:image('smile', 'assets/smile.png') -> loads a single image and stores it into lun.images.smile
    lun:image({'player_walk_1', 'player_walk_2', 'player_walk_3'}, 'assets/spritesheet.png', 32, 32, 1)
    -> loads a spritesheet with 3 images, each of size 32x32 and with padding of 1 pixel, into lun.images.player_walk_1,2,3
]]--
function engine:image(name, filename, w, h, padding)
  local padding = padding or 0
  if w and h then
    if type(name) ~= 'table' then error("When loading a spritesheet, 'name' must be a table of names for each image and not a single string.") end
    source = love.graphics.newImage(filename, {mipmaps = lun.visual_mode == 'smooth'})
    source_w, source_h = source:getWidth(), source:getHeight()
    source_columns, source_rows = math.floor((source_w + padding)/(w + padding)), math.floor((source_h + padding)/(h + padding))
    source_image_data = love.image.newImageData(filename)
    new_image_data = love.image.newImageData(w, h)
    local k = 1
    for j = 1, source_rows do
      for i = 1, source_columns do
        local u, v = 0, 0
        for x = (i-1)*(w+padding), (i*w)-1 + (i-1)*padding do
          v = 0
          for y = (j-1)*(h+padding), (j*h)-1 + (j-1)*padding do
            new_image_data:setPixel(u, v, source_image_data:getPixel(x, y))
            v = v + 1
          end
          u = u + 1
        end
        image = {object = love.graphics.newImage(new_image_data, {mipmaps = lun.visual_mode == 'smooth'})}
        image.w, image.h = image.object:getWidth(), image.object:getHeight()
        if not name[k] then return end
        self.images[name[k]] = image
        k = k + 1
      end
    end
    return self
  else
    image = {object = love.graphics.newImage(filename, {mipmaps = lun.visual_mode == 'smooth'})}
    image.w, image.h = image.object:getWidth(), image.object:getHeight()
    self.images[name] = image
    return self
  end
end

--[[
  Loads the contents of file filename into a table and returns it.
  Those contents must have been saved with the "save_table" function previously.
  Example:
    self.device_state = self:load_table('device_state.txt')
]]--
function engine:load_table(filename)
  local t = nil
  local chunk = love.filesystem.load(filename)
  if chunk then t = chunk() end
  return t
end

--[[
  Saves the contents of table t into file filename.
  Any non-basic Lua data types will be saved as strings (i.e. 'function: 0x01a1b2811ec8') and thus lost.
  Example:
    self:save_table('device_state.txt', self.device_state)
]]--
function engine:save_table(filename, t)
  love.filesystem.createDirectory('')
  love.filesystem.write(filename, 'return ' .. table.tostring(t or {}))
end

--[[
  Loads and adds a shader to the engine object.
  Added shaders can be accessed via lun.shaders.name.
  If the second argument isn't passed, assets/default.vert is used as the vertex shader.
  Example:
    lun:shader('outline', nil, 'assets/outline.frag')
]]--
function engine:shader(name, vs, fs)
  shader = {object = love.graphics.newShader(vs or 'lun/assets/default.vert', fs)}
  self.shaders[name] = shader
  return self
end

--[[
  Sends values to the shader with the given name and to the variable with the given identifier.
  See https://love2d.org/wiki/Shader:send for more information.
]]--
function engine:shader_send(name, id, ...)
  self.shaders[name].object:send(id, ...)
end

--[[
  Loads and adds a sound to the engine object.
  Added sounds can be accessed via lun.sounds.name.
  Example:
    lun:sound_tag('sfx', 0.5)
    lun:sound('jump', 'assets/jump.ogg', 'sfx')
    lun.sounds.jump:sound_play()
]]--
function engine:sound(name, filename, sound_tag_name)
  self.sounds[name] = object():_sound(filename, self.sound_tags[sound_tag_name])
  return self
end

--[[
  Adds a sound tag to the engine object.
  Added sound tags can be accessed via lun.sound_tags.name.
  Example:
    lun:sound_tag('sfx', 0.5)
]]--
function engine:sound_tag(name, volume, pitch)
  tag = {volume = volume or 1, pitch = pitch or 1}
  table.insert(self.sound_tags, tag)
  self.sound_tags[name] = tag
  return self
end

--[[
  Sets volume for all sounds and instances attached to this tag.
  Example:
    lun:sound_tag_set_volume('sfx', 0.5)
]]--
function engine:sound_tag_set_volume(name, volume)
  self.sound_tags[name].volume = volume or 1
end

--[[
  Sets pitch for all sounds and instances attached to this tag.
  Setting the pitch every frame, especially, is useful if you want to slow down or speed up all sounds when something happens.
  "lun:sound_tag_set_pitch('sfx', 0.5)" will set all sounds attached to the 'sfx' tag to 0.5 pitch.
  More generally, if you want to, for instance, slow down everything by a certain amount whenever the player gets hit:
    lun:slow(0.5, 0.5) -- slows everything to 0.5 linearly increasing to 1 during 0.5 seconds
  And then in some update function somewhere:
    lun:sound_tag_set_pitch('sfx', lun.slow_amount)
    lun:sound_tag_set_pitch('music', lun.slow_amount)
  And this would match lun's slow function with sounds and music.
]]--
function engine:sound_tag_set_pitch(name, pitch)
  self.sound_tags[name].pitch = pitch or 1
end

function engine:tiled_map(name, filename)
  self.tiled_maps[name] = object():_tiled_map(filename)
  return self
end

love.run = function()
  lun = object('lun')
  lun:engine():input():music_player():physics_world():timer():random():sensor_world()
  if init then init() end
  love.timer.step()

  return function()
    lun.dt = love.timer.step()*lun.timescale*lun.slow_amount
    lun.lag = math.min(lun.lag + lun.dt, lun.rate*lun.max_frame_skip)

    while lun.lag >= lun.rate do
      if love.event then
        love.event.pump()
        for name, a, b, c, d, e, f in love.event.poll() do
          if name == 'quit' then
            lun:engine_save_state()
            return a or 0
          elseif name == 'resize' then
            lun:engine_resize(a, b)
          elseif name == 'keypressed' then
            lun.input_keyboard_state[a] = true
            lun.input_latest_type = 'keyboard'
          elseif name == 'keyreleased' then
            lun.input_keyboard_state[a] = false
          elseif name == 'mousepressed' then
            lun.input_mouse_state[c] = true
            lun.input_latest_type = 'mouse'
          elseif name == 'mousereleased' then
            lun.input_mouse_state[c] = false
          elseif name == 'mousemoved' then
            lun.input_mouse_state.dx = c
            lun.input_mouse_state.dy = d
          elseif name == 'wheelmoved' then
            if b == 1 then lun.input_mouse_state.wheel_up = true end
            if b == -1 then lun.input_mouse_state.wheel_down = true end
          elseif name == 'gamepadpressed' then
            lun.input_gamepad_state[b] = true
            lun.input_latest_type = 'gamepad'
          elseif name == 'gamepadreleased' then
            lun.input_gamepad_state[b] = false
          elseif name == 'gamepadaxis' then
            lun.input_gamepad_state[b] = c
          elseif name == 'joystickadded' then
            lun.input_gamepad = a
          elseif name == 'joystickremoved' then
            lun.input_gamepad = nil
          end
        end
      end

      local dt = lun.rate
      lun.step = lun.step + 1
      lun.time = lun.time + dt

      local all_nodes = lun:get_all_children()
      table.insert(all_nodes, 1, lun) -- insert root here since we also want actions and everything else in object to work with it
      lun:input_update()
      for _, layer in ipairs(lun.layers) do layer.draw_commands = {} end
      for _, sound in ipairs(lun.sounds) do sound:sound_update(dt) end
      lun:music_player_update(dt)
      lun:physics_world_update(dt)
      lun:sensor_world_update(dt)
      for _, object in ipairs(all_nodes) do object:_update(dt) end
      lun:camera_update(dt)
      for _, object in ipairs(all_nodes) do object:_late_update(dt) end
      lun:physics_world_post_update()
      lun:input_post_update()
      for _, object in ipairs(all_nodes) do object:cleanup() end
      for i = #lun.sounds, 1, -1 do table.remove(lun.sounds, i) end
      for _, object in ipairs(all_nodes) do object:remove_dead_objects() end
      lun:sensor_world_post_update()

      lun.lag = lun.lag - dt
    end

    while lun.framerate and love.timer.getTime() - lun.last_frame < 1/lun.framerate do
      love.timer.sleep(.0005)
    end

    lun.last_frame = love.timer.getTime()
    if love.graphics and love.graphics.isActive() then
      lun.frame = lun.frame + 1
      love.graphics.origin()
      love.graphics.clear()
      lun:draw_layers()
      love.graphics.present()
    end

    love.timer.sleep(lun.sleep)
  end
end
