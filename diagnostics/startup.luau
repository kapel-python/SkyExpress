-- Load actual instances and embedded server code. Events, players, clock and stores are simulated.
local r, fs, luau = require("@lune/roblox"), require("@lune/fs"), require("@lune/luau")
local function signal()
  local s = {}
  function s:Connect(cb)
    self.fire = cb
  end
  return s
end
local function run(path, mode)
  local place = r.deserializePlace(fs.readFile(path .. ".rbxl"))
  local function object(x)
    if not x then
      return nil
    end
    local t = {}
    function t:FindFirstChild(name)
      if name == mode then
        return nil
      end
      return object(x:FindFirstChild(name))
    end
    function t:WaitForChild(name)
      local obj = self:FindFirstChild(name)
      if not obj then
        coroutine.yield("wait for " .. name)
      end
      return obj
    end
    function t:GetChildren()
      return x:GetChildren()
    end
    function t:GetServerTimeNow()
      return 100
    end
    if x:IsA("RemoteEvent") then
      t.OnServerEvent = signal()
      t.FireClient = function() end
    end
    return setmetatable(t, {
      __index = function(_, k)
        return x[k]
      end,
    })
  end
  local pl = {
    PlayerAdded = signal(),
    PlayerRemoving = signal(),
    GetPlayers = function()
      return {}
    end,
  }
  local db = {
    GetAsync = function()
      if mode == "slow" then
        coroutine.yield("GetAsync")
      end
      return { Coins = 80, Wins = 5, Best1800 = 40 }
    end,
  }
  local services = {
    ReplicatedStorage = object(place:GetService("ReplicatedStorage")),
    Players = pl,
    RunService = { Heartbeat = signal() },
    PhysicsService = {
      IsCollisionGroupRegistered = function()
        return false
      end,
      RegisterCollisionGroup = function() end,
      CollisionGroupSetCollidable = function() end,
    },
    TweenService = {
      Create = function(_, part, info, goal)
        assert(goal.CFrame)
        return { Play = function() end }
      end,
    },
    HttpService = {
      GenerateGUID = function()
        return "dummy"
      end,
    },
    DataStoreService = {
      GetDataStore = function()
        return db
      end,
    },
  }
  local timeouts = {}
  local env = {
    workspace = object(place:GetService("Workspace")),
    game = {
      GetService = function(_, k)
        return services[k]
      end,
      BindToClose = function() end,
    },
    require = function(m)
      return luau.load(m.Source)()
    end,
    DateTime = {
      now = function()
        return { UnixTimestampMillis = 42 }
      end,
    },
    task = {
      wait = function()
        return false
      end,
      spawn = function(fn, ...)
        fn(...)
      end,
      delay = function(_, cb)
        table.insert(timeouts, cb)
      end,
    },
    Instance = {
      new = function()
        return setmetatable({ Triggered = signal() }, {
          __newindex = function(t, k, v)
            rawset(t, k, v)
            if k == "Parent" then
              v[t.Name] = t
            end
          end,
        })
      end,
    },
    TweenInfo = {
      new = function(t)
        assert(t > 0)
        return t
      end,
    },
    Enum = r.Enum,
    CFrame = r.CFrame,
    Vector3 = r.Vector3,
  }
  local function invoke(f, ...)
    local co = coroutine.create(f)
    local ok, res = coroutine.resume(co, ...)
    assert(ok, res)
    return res or "OK"
  end
  local server = invoke(luau.load(place:GetService("ServerScriptService").Dispatch.Source, { environment = env }))
  local root, h = {}, { Health = 100 }
  local ch = {
    HumanoidRootPart = root,
    FindFirstChild = function()
      return root
    end,
    FindFirstChildOfClass = function()
      return h
    end,
    WaitForChild = function(_, key)
      return if key == "Humanoid" then h else root
    end,
    PivotTo = function(_, cf)
      root.Position = cf.Position
    end,
    DescendantAdded = signal(),
    GetDescendants = function()
      return {}
    end,
  }
  local p = {
    Name = "Courier",
    UserId = 1,
    CharacterAdded = signal(),
    Character = ch,
    SetAttribute = function(self, k, v)
      self[k] = v
    end,
  }
  local status = if pl.PlayerAdded.fire then invoke(pl.PlayerAdded.fire, p) else "no callback"
  for _, fn in timeouts do
    fn()
  end
  if p.Loaded and services.RunService.Heartbeat.fire then
    services.RunService.Heartbeat.fire(0.1)
  end
  local affected = path == "v27" or path == "v28"
  local missing = affected and (mode == "Рекорды" or mode == "Display")
  local blocked = mode == "slow" and path ~= "candidate"
  if mode == "slow" and not blocked then
    assert(p.NoSave and p.Coins == 0)
  end
  assert((pl.PlayerAdded.fire == nil) == missing)
  assert((p.Loaded == true) == (not missing and not blocked))
  assert(
    (services.RunService.Heartbeat.fire == nil)
      == (missing or (affected and (mode == "Заказ" or mode == "Подъёмники")))
  )
  if mode == "normal" then
    assert(p.Coins == 80 and h.WalkSpeed > 0)
  end
  print(path, mode, "server", server, "join", status, "loaded", p.Loaded, "movement", h.WalkSpeed, "profile", p.Coins)
end
for _, p in { "v26", "v27", "v28", "candidate" } do
  for _, mode in { "normal", "Рекорды", "Display", "Заказ", "Подъёмники", "slow" } do
    run(p, mode)
  end
end
