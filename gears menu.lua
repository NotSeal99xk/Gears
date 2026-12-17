--@ArceusMetadata:OnAmITwnMCUUXjByOwNfMHZAY1VmDUc8YXUGcHgUCwhaBkgaZ0BDRQcQPF1nCgt2Q0QLR3BkSEZoFyAjKAwWZkJSEU11WEEoNzQgMXFlZgFdfGRkQgFjZVZjBSZAGDYkZQkyaR1OAA1FShp6Vw8BB1VHDHwDWX0SRFhPZXlYATdQNwctR0B3QUAAAmlNBnNgb2cwPj4+WkZxcnEJGnYyGzcLJkYZLTNlCT05AFxFSwQCXSoWX1kMQE8IcgkPe0RBDkB2KA==
-- ==========================================
-- DUSCK | GEARS MENU
-- English · 2-column grid · 3D per gear · Toggles
-- ==========================================
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Debris = game:GetService("Debris")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local playerGui = LocalPlayer:WaitForChild("PlayerGui")
local camera = workspace.CurrentCamera

for _, name in ipairs({"DUSCKGearsMenu", "CustomAdminPanel", "LanguageSelectorGui"}) do
	local old = playerGui:FindFirstChild(name)
	if old then old:Destroy() end
end

-- No global inventory sweeper: each toggle must only manage its own Tool.

local function triggerWaterExplosion(point)
	if not point then return end
	local scale = 8 + (4 * math.random(1, 3))
	pcall(function()
		workspace.Terrain:FillBall(point, scale, Enum.Material.Water)
		task.delay(7, function()
			pcall(function()
				workspace.Terrain:FillBall(point, scale, Enum.Material.Air)
			end)
		end)
	end)
end

local function giveRocketLauncher()
	local DECAL_ID = 114668885487967
	local LAUNCHER_MODEL_ID = 32356064
	local EXPLOSION_SOUND_ID = "rbxassetid://12221984"
	local LAUNCH_SPEED, COOLDOWN = 120, 0.8
	local mouse = LocalPlayer:GetMouse()
	local backpack = LocalPlayer:FindFirstChildOfClass("Backpack") or LocalPlayer:WaitForChild("Backpack", 5)
	if not backpack then return end
	if backpack:FindFirstChild("RocketLauncher") then backpack.RocketLauncher:Destroy() end
	if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("RocketLauncher") then
		LocalPlayer.Character.RocketLauncher:Destroy()
	end
	local tool = Instance.new("Tool")
	tool.Name = "RocketLauncher"
	tool.TextureId = "rbxassetid://" .. DECAL_ID
	tool.RequiresHandle = true
	local handle
	local ok, objs = pcall(function() return game:GetObjects("rbxassetid://" .. LAUNCHER_MODEL_ID) end)
	if ok and objs then
		local loaded = next(objs) and select(2, next(objs))
		if loaded then
			if loaded:IsA("Tool") then
				for _, c in ipairs(loaded:GetChildren()) do
					if not c:IsA("Script") and not c:IsA("LocalScript") then c.Parent = tool end
				end
				handle = tool:FindFirstChild("Handle")
				loaded:Destroy()
			elseif loaded:IsA("BasePart") then
				loaded.Name = "Handle"
				loaded.Parent = tool
				handle = loaded
			elseif loaded:IsA("Model") then
				handle = loaded.PrimaryPart or loaded:FindFirstChildWhichIsA("BasePart", true)
				if handle then
					handle.Name = "Handle"
					for _, p in ipairs(loaded:GetDescendants()) do
						if p:IsA("BasePart") then
							p.Anchored = false
							if p ~= handle then
								local w = Instance.new("WeldConstraint")
								w.Part0, w.Part1, w.Parent = handle, p, handle
							end
						end
					end
					for _, c in ipairs(loaded:GetChildren()) do c.Parent = tool end
				end
				loaded:Destroy()
			end
		end
	end
	if not handle then
		handle = Instance.new("Part")
		handle.Name = "Handle"
		handle.Size = Vector3.new(3.8, 1.1, 1.1)
		handle.BrickColor = BrickColor.new("Dark green")
		handle.Material = Enum.Material.Metal
		handle.CanCollide = false
		handle.Parent = tool
	end
	tool.Grip = CFrame.new(0.85, 0, 0) * CFrame.Angles(0, math.rad(-90), 0) * CFrame.Angles(math.rad(90), 0, 0)
	local canShoot = true
	tool.Activated:Connect(function()
		if not canShoot then return end
		canShoot = false
		local character = LocalPlayer.Character
		local currentHandle = tool:FindFirstChild("Handle")
		if not character or not currentHandle then canShoot = true return end
		local direction = (mouse.Hit.Position - currentHandle.Position).Unit
		local bomb = Instance.new("Part")
		bomb.Name = "FuseBomb"
		bomb.Shape = Enum.PartType.Ball
		bomb.Size = Vector3.new(2, 2, 2)
		bomb.BrickColor = BrickColor.new("Really black")
		bomb.Material = Enum.Material.SmoothPlastic
		bomb.CanCollide = true
		bomb.CFrame = CFrame.new(currentHandle.Position + direction * 3.5)
		bomb.Parent = workspace
		local fire = Instance.new("Fire")
		fire.Size, fire.Heat, fire.Parent = 5, 12, bomb
		bomb.AssemblyLinearVelocity = direction * LAUNCH_SPEED + Vector3.new(0, 10, 0)
		local exploded = false
		local function detonate()
			if exploded then return end
			exploded = true
			local sound = Instance.new("Sound")
			sound.SoundId, sound.Volume, sound.Parent = EXPLOSION_SOUND_ID, 1.5, bomb
			sound:Play()
			local exp = Instance.new("Explosion")
			exp.Position, exp.BlastRadius, exp.BlastPressure = bomb.Position, 14, 50000
			exp.DestroyJointRadiusPercent = 0
			exp.Parent = workspace
			bomb.Transparency, bomb.Anchored, bomb.CanCollide = 1, true, false
			fire.Enabled = false
			Debris:AddItem(bomb, 2)
		end
		bomb.Touched:Connect(function(hit)
			if hit and not hit:IsDescendantOf(character) and not hit:IsDescendantOf(tool) then detonate() end
		end)
		task.delay(5, detonate)
		task.wait(COOLDOWN)
		canShoot = true
	end)
	tool.Parent = backpack
end

local function removeRocketLauncher()
	for _, container in ipairs({LocalPlayer:FindFirstChildOfClass("Backpack"), LocalPlayer.Character}) do
		if container then
			local t = container:FindFirstChild("RocketLauncher")
			if t then t:Destroy() end
		end
	end
end

local function giveGoldenCarpet()
	local backpack = LocalPlayer:FindFirstChildOfClass("Backpack") or LocalPlayer:WaitForChild("Backpack", 5)
	if not backpack then return end
	if backpack:FindFirstChild("GoldenCarpet") then backpack.GoldenCarpet:Destroy() end
	if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("GoldenCarpet") then
		LocalPlayer.Character.GoldenCarpet:Destroy()
	end
	local tool
	local success, objects = pcall(function() return game:GetObjects("rbxassetid://402305186") end)
	if success and objects and #objects > 0 then
		tool = objects[1]
		for _, v in ipairs(tool:GetDescendants()) do
			if v:IsA("Script") or v:IsA("LocalScript") or v:IsA("ModuleScript") then v:Destroy() end
		end
	else
		tool = Instance.new("Tool")
		local h = Instance.new("Part")
		h.Name, h.Size, h.BrickColor, h.Material, h.CanCollide = "Handle", Vector3.new(4, 0.2, 6), BrickColor.new("Bright yellow"), Enum.Material.Neon, false
		h.Parent = tool
	end
	tool.Name = "GoldenCarpet"
	tool.TextureId = "rbxassetid://1014109561"
	local handle = tool:FindFirstChild("Handle")
	if handle then
		local mesh = handle:FindFirstChildOfClass("SpecialMesh") or Instance.new("SpecialMesh", handle)
		mesh.MeshType = Enum.MeshType.FileMesh
		mesh.MeshId = "rbxassetid://223079737"
		mesh.TextureId = "rbxassetid://1014108463"
		mesh.Scale = Vector3.new(1.4, 1.4, 1.4)
	end
	local GRIP_DOC = CFrame.new(-1.47, 0.35, -1.65, 0, 0, -1, -1, 0, 0, 0, 1, 0)
	local GRIP_NGANG = CFrame.new(-1.5, 0.8, -1.65, -1, 0, 0, 0, 0, 1, 0, 1, 0)
	tool.Grip = GRIP_DOC
	local equipped, isFlying = false, false
	local FLY_SPEED = 70
	local bodyVel, bodyGyro, lastTrailPos, currentAnimTrack
	local GoldenColors = {
		Color3.fromRGB(255, 240, 100), Color3.fromRGB(255, 223, 0),
		Color3.fromRGB(255, 215, 0), Color3.fromRGB(238, 201, 0), Color3.fromRGB(255, 230, 50)
	}
	local function createRainbow(fromPos, toPos)
		local dist = (toPos - fromPos).Magnitude
		if dist < 1 then return end
		local mid = fromPos:Lerp(toPos, 0.5)
		local lookCF = CFrame.lookAt(mid, toPos)
		local model = Instance.new("Model", workspace)
		for i, color in ipairs(GoldenColors) do
			local p = Instance.new("Part")
			p.Size = Vector3.new(0.65, 0.5, dist + 2)
			p.Anchored, p.CanCollide, p.Material = true, false, Enum.Material.Neon
			p.Color, p.Transparency = color, 0.02
			p.CFrame = lookCF * CFrame.new((i - 3) * 0.65, -2.2, 0)
			local light = Instance.new("PointLight", p)
			light.Color, light.Brightness, light.Range = color, 15, 18
			p.Parent = model
		end
		Debris:AddItem(model, 1.5)
	end
	local function cleanupMovers()
		if bodyVel then bodyVel:Destroy() bodyVel = nil end
		if bodyGyro then bodyGyro:Destroy() bodyGyro = nil end
	end
	local function stopFlying()
		isFlying = false
		tool.Grip = GRIP_DOC
		lastTrailPos = nil
		cleanupMovers()
		if currentAnimTrack then currentAnimTrack:Stop() currentAnimTrack:Destroy() currentAnimTrack = nil end
		local char = LocalPlayer.Character
		if char and char:FindFirstChild("Humanoid") then
			char.Humanoid.PlatformStand = false
			char.Humanoid.AutoRotate = true
		end
	end
	local function startFlying()
		local char = LocalPlayer.Character
		if not char then return end
		local hrp, humanoid = char:FindFirstChild("HumanoidRootPart"), char:FindFirstChild("Humanoid")
		if not hrp or not humanoid then return end
		isFlying = true
		tool.Grip = GRIP_NGANG
		lastTrailPos = hrp.Position
		humanoid.PlatformStand = true
		humanoid.AutoRotate = false
		cleanupMovers()
		local animator = humanoid:FindFirstChildOfClass("Animator")
		if animator then
			local animObj = Instance.new("Animation", animator)
			animObj.AnimationId = "rbxassetid://855828754"
			currentAnimTrack = animator:LoadAnimation(animObj)
			currentAnimTrack.Priority = Enum.AnimationPriority.Action
			currentAnimTrack:Play()
		end
		bodyVel = Instance.new("BodyVelocity", hrp)
		bodyVel.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
		bodyVel.Velocity = Vector3.zero
		bodyGyro = Instance.new("BodyGyro", hrp)
		bodyGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
		bodyGyro.P, bodyGyro.CFrame = 12000, hrp.CFrame
		hrp.AssemblyLinearVelocity = Vector3.new(0, 25, 0)
	end
	tool.Activated:Connect(function()
		if equipped then if isFlying then stopFlying() else startFlying() end end
	end)
	tool.Equipped:Connect(function() equipped = true tool.Grip = GRIP_DOC end)
	tool.Unequipped:Connect(function() equipped = false stopFlying() end)
	local trailCooldown = 0
	local renderConn
	renderConn = RunService.RenderStepped:Connect(function(dt)
		if not tool or not tool.Parent then
			stopFlying()
			if renderConn then renderConn:Disconnect() end
			return
		end
		if not (equipped and isFlying and LocalPlayer.Character) then return end
		local hrp = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		if not hrp or not bodyVel or not bodyGyro then return end
		bodyGyro.CFrame = camera.CFrame
		local moveDir = Vector3.zero
		if LocalPlayer.Character.Humanoid.MoveDirection.Magnitude > 0.05 then
			local localMove = camera.CFrame:VectorToObjectSpace(LocalPlayer.Character.Humanoid.MoveDirection)
			moveDir = Vector3.new(localMove.X, 0, localMove.Z)
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveDir += Vector3.new(0, 1, 0) end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then moveDir += Vector3.new(0, -1, 0) end
		if moveDir.Magnitude > 0 then
			bodyVel.Velocity = (camera.CFrame.RightVector * moveDir.X + Vector3.new(0, 1, 0) * moveDir.Y + camera.CFrame.LookVector * -moveDir.Z).Unit * FLY_SPEED
		else
			bodyVel.Velocity = Vector3.zero
		end
		trailCooldown -= dt
		if trailCooldown <= 0 then
			trailCooldown = 0.05
			local currentPos = hrp.Position
			if lastTrailPos and (currentPos - lastTrailPos).Magnitude > 1.5 then
				createRainbow(lastTrailPos, currentPos)
				lastTrailPos = currentPos
			end
		end
	end)
	tool.Parent = backpack
end

local function removeGoldenCarpet()
	for _, container in ipairs({LocalPlayer:FindFirstChildOfClass("Backpack"), LocalPlayer.Character}) do
		if container then
			local t = container:FindFirstChild("GoldenCarpet")
			if t then t:Destroy() end
		end
	end
end

local function runRainbowCarpetScript()
	-- Original Magic Carpet V3 Remake supplied by the user.
	-- Its embedded server/client controllers are initialized by the source itself.
	-- AI was used on this only on finding errors
	-- Original Magic Carpet By Luckymaxer and Roblox
	-- Original Script Style By ttyyuu12345
	-- Open Source For Anyone to use
	-- This Gear Made Me Started Scripting
	-- Added Animation Playing And Stopping Support and bugs should be fixed now 👍👍

	function sandbox(var,func)
	        local env = getfenv(func)
	        local newenv = setmetatable({},{
	                __index = function(self,k)
	                        if k=="script" then
	                                return var
	                        else
	                                return env[k]
	                        end
	                end,
	        })
	        setfenv(func,newenv)
	        return func
	end
	cors = {}
	mas = Instance.new("Model",game:GetService("Lighting"))
	Tool0 = Instance.new("Tool")
	Part1 = Instance.new("Part")
	Sound2 = Instance.new("Sound")
	SpecialMesh3 = Instance.new("SpecialMesh")
	Script6 = Instance.new("Script")
	Script7 = Instance.new("Script")
	LocalScript8 = Instance.new("LocalScript")
	LocalScript9 = Instance.new("LocalScript")
	RF1 = Instance.new("RemoteFunction")
	RF2 = Instance.new("RemoteFunction")
	A1 = Instance.new("Animation")
	A2 = Instance.new("Animation")
	Tool0.Name = "RainbowMagicCarpet"
	Tool0.Parent = mas
	Tool0.TextureId = "http://www.roblox.com/asset/?id=223080070"
	Tool0.Grip = CFrame.new(-1.5, 0, 0, 1.91068547e-15, -4.37113883e-08, -1, -1, -4.37113883e-08, -0, -4.37113883e-08, 1, -4.37113883e-08)
	Part1.Name = "Handle"
	Part1.Size = Vector3.new(3, 0.5, 3.5)
	Part1.Parent = Tool0
	Part1.Size = Vector3.new(1, 3.6000001430511475, 1)
	SpecialMesh3.Parent = Part1
	SpecialMesh3.MeshId = "http://www.roblox.com/asset/?id=223079737"
	SpecialMesh3.TextureId = "http://www.roblox.com/asset/?id=223080038"
	SpecialMesh3.Scale = Vector3.new(1.125, 1.125, 1.125)
	SpecialMesh3.MeshType = Enum.MeshType.FileMesh
	RF1.Name = "ServerControl"
	RF1.Parent = Tool0
	RF2.Name = "ClientControl"
	RF2.Parent = Tool0
	A1.Name = "Sit"
	A1.AnimationId = "http://www.roblox.com/asset/?id=225279725"
	A1.Parent = Tool0
	A2.Name = "SitR15"
	A2.AnimationId = "rbxassetid://1239927101"
	A2.Parent = Tool0
	Script6.Parent = Tool0
	table.insert(cors,sandbox(Script6,function()
	--Made by Luckymaxer

	Tool = script.Parent
	Handle = Tool:WaitForChild("Handle")

	player = Tool.Parent.Parent
	hum = player.Character.Humanoid
	local anim
	local anim2

	if hum.RigType == Enum.HumanoidRigType.R6 then
	  A3 = Instance.new("Animation")
	  A3.AnimationId = "http://www.roblox.com/asset/?id=225279725"
	  A3.Parent = script
	  anim = hum:LoadAnimation(A3)
	  anim.Looped = true
	else
	  A4 = Instance.new("Animation")
	  A4.AnimationId = "rbxassetid://1239927101"
	  A4.Parent = script
	  anim2 = hum:LoadAnimation(A4)
	  anim2.Looped = true
	end

	Players = game:GetService("Players")
	Debris = game:GetService("Debris")

	RemovalMonitor = script:WaitForChild("RemovalMonitor")

	CarpetPieces = {
		{MeshId = 223079795, Angle = 160},
		{MeshId = 223079835, Angle = 100},
		{MeshId = 223079888, Angle = 100},
		{MeshId = 223079981, Angle = 160},
	}

	CarpetSize = Vector3.new(3, 0.5, 6.5)

	BaseUrl = "http://www.roblox.com/asset/?id="

	Rate = (1 / 10)

	BasePart = Instance.new("Part")
	BasePart.Material = Enum.Material.Plastic
	BasePart.Shape = Enum.PartType.Block
	BasePart.TopSurface = Enum.SurfaceType.Smooth
	BasePart.BottomSurface = Enum.SurfaceType.Smooth
	BasePart.FormFactor = Enum.FormFactor.Custom
	BasePart.Size = Vector3.new(0.2, 0.2, 0.2)
	BasePart.CanCollide = false
	BasePart.Locked = true

	ColorPart = BasePart:Clone()
	ColorPart.Name = "ColorPart"
	ColorPart.Reflectance = 0.25
	ColorPart.Transparency = 0.1
	ColorPart.Material = Enum.Material.SmoothPlastic
	ColorPart.FrontSurface = Enum.SurfaceType.SmoothNoOutlines
	ColorPart.BackSurface = Enum.SurfaceType.SmoothNoOutlines
	ColorPart.TopSurface = Enum.SurfaceType.SmoothNoOutlines
	ColorPart.BottomSurface = Enum.SurfaceType.SmoothNoOutlines
	ColorPart.LeftSurface = Enum.SurfaceType.SmoothNoOutlines
	ColorPart.RightSurface = Enum.SurfaceType.SmoothNoOutlines
	ColorPart.Size = Vector3.new(1, 1, 1)
	ColorPart.Anchored = true
	ColorPart.CanCollide = false
	ColorMesh = Instance.new("SpecialMesh")
	ColorMesh.Name = "Mesh"
	ColorMesh.MeshType = Enum.MeshType.FileMesh
	ColorMesh.MeshId = (BaseUrl .. "9856898")
	ColorMesh.TextureId = (BaseUrl .. "1361097")
	ColorMesh.Scale = (ColorPart.Size * 2) --Default mesh scale is 1/2 the size of a 1x1x1 brick.
	ColorMesh.Offset = Vector3.new(0, 0, 0)
	ColorMesh.VertexColor = Vector3.new(1, 1, 1)
	ColorMesh.Parent = ColorPart
	ColorLight = Instance.new("PointLight")
	ColorLight.Name = "Light"
	ColorLight.Brightness = 50
	ColorLight.Range = 8
	ColorLight.Shadows = false
	ColorLight.Enabled = true
	ColorLight.Parent = ColorPart

	RainbowColors = {
		Vector3.new(1, 0, 0),
		Vector3.new(1, 0.5, 0),
		Vector3.new(1, 1, 0),
		Vector3.new(0, 1, 0),
		Vector3.new(0, 1, 1),
		Vector3.new(0, 0, 1),
		Vector3.new(0.5, 0, 1)
	}

	Animations = {
		Sit = {Animation = Tool:WaitForChild("Sit"), FadeTime = nil, Weight = nil, Speed = nil, Duration = nil},
	}

	Grips = {
		Normal = CFrame.new(-1.5, 0, -1.64999998, 0, 0, -1, -1, 8.90154915e-05, 0, 8.90154915e-05, 1, 0),
		Flying = CFrame.new(-1.5, 0.5, -1.64999998, -1, 0, -8.99756625e-09, -8.99756625e-09, 8.10000031e-08, 1, 7.28802977e-16, 0.99999994, -8.10000103e-08)
	}

	Flying = false
	ToolEquipped = false

	ServerControl = (Tool:FindFirstChild("ServerControl") or Instance.new("RemoteFunction"))
	ServerControl.Name = "ServerControl"
	ServerControl.Parent = Tool

	ClientControl = (Tool:FindFirstChild("ClientControl") or Instance.new("RemoteFunction"))
	ClientControl.Name = "ClientControl"
	ClientControl.Parent = Tool

	Handle.Transparency = 0
	Tool.Grip = Grips.Normal
	Tool.Enabled = true

	function Clamp(Number, Min, Max)
		return math.max(math.min(Max, Number), Min)
	end

	function TransformModel(Objects, Center, NewCFrame, Recurse)
		local Objects = ((type(Objects) ~= "table" and {Objects}) or Objects)
		for i, v in pairs(Objects) do
			if v:IsA("BasePart") then
				v.CFrame = NewCFrame:toWorldSpace(Center:toObjectSpace(v.CFrame))
			end
			if Recurse then
				TransformModel(v:GetChildren(), Center, NewCFrame, true)
			end
		end
	end

	function Weld(Parent, PrimaryPart)
		local Parts = {}
		local Welds = {}
		local function WeldModel(Parent, PrimaryPart)
			for i, v in pairs(Parent:GetChildren()) do
				if v:IsA("BasePart") then
					if v ~= PrimaryPart then
						local Weld = Instance.new("Weld")
						Weld.Name = "Weld"
						Weld.Part0 = PrimaryPart
						Weld.Part1 = v
						Weld.C0 = PrimaryPart.CFrame:inverse()
						Weld.C1 = v.CFrame:inverse()
						Weld.Parent = PrimaryPart
						table.insert(Welds, Weld)
					end
					table.insert(Parts, v)
				end
				WeldModel(v, PrimaryPart)
			end
		end
		WeldModel(Parent, PrimaryPart)
		return Parts, Welds
	end

	function CleanUp()

		for i, v in pairs(Tool:GetChildren()) do
			if v:IsA("BasePart") and v ~= Handle then
				v:Destroy()
			end
		end
	end

	function CreateRainbow(Length)
		local RainbowModel = Instance.new("Model")
		RainbowModel.Name = "RainbowPart"
		for i, v in pairs(RainbowColors) do
			local Part = ColorPart:Clone()
			Part.Name = "Part"
			Part.Size = Vector3.new(0.5, 0.5, Length)
			Part.CFrame = Part.CFrame * CFrame.new((Part.Size.X * (i - 1)), 0, 0)
			Part.Mesh.Scale = (Part.Size * 2)
			Part.Mesh.VertexColor = v
			Part.Light.Color = Color3.new(v.X, v.Y, v.Z)
			Part.Parent = RainbowModel
		end
		local RainbowBoundingBox = BasePart:Clone()
		RainbowBoundingBox.Name = "BoundingBox"
		RainbowBoundingBox.Transparency = 1
		RainbowBoundingBox.Size = RainbowModel:GetModelSize()
		RainbowBoundingBox.Anchored = true
		RainbowBoundingBox.CanCollide = false
		RainbowBoundingBox.CFrame = RainbowModel:GetModelCFrame()
		RainbowBoundingBox.Parent = RainbowModel
		return RainbowModel
	end

	function GetRainbowModel()
		local ModelName = (Player.Name .. "'s Rainbow")
		local Model = game:GetService("Workspace"):FindFirstChild(ModelName)
		if not Model then
			Model = Instance.new("Model")
			Model.Name = ModelName
			local RemovalMonitorClone = RemovalMonitor:Clone()
			RemovalMonitorClone.Disabled = false
			RemovalMonitorClone.Parent = Model
		end
		return Model
	end

	function CheckIfAlive()
		return (((Character and Character.Parent and Humanoid and Humanoid.Parent and Humanoid.Health > 0 and Torso and Torso.Parent and Player and Player.Parent) and true) or false)
	end

	function Activated()
		if not Tool.Enabled then
			return
		end
		Tool.Enabled = false
		Flying = not Flying
		if Flying then
			Handle.Transparency = 1
			CleanUp()
			local CarpetParts = {}
			for i, v in pairs(CarpetPieces) do
				local CarpetPart = BasePart:Clone()
				CarpetPart.CanCollide = false
				CarpetPart.Size = Vector3.new(CarpetSize.X, CarpetSize.Y, (CarpetSize.Z / #CarpetPieces))
				local Mesh = Instance.new("SpecialMesh")
				Mesh.MeshType = Enum.MeshType.FileMesh
				Mesh.MeshId = (BaseUrl .. v.MeshId)
				Mesh.TextureId = (BaseUrl .. "223080038")
				Mesh.Scale = Vector3.new(1.125, 1.125, 1.125)
				Mesh.VertexColor = Vector3.new(1, 1, 1)
				Mesh.Offset = Vector3.new(0, 0, 0)
				Mesh.Parent = CarpetPart
				local Weld = Instance.new("Weld")
				Weld.Part0 = Handle
				Weld.Part1 = CarpetPart
				local XOffset = (((i == 1 or i == #CarpetPieces) and -0.005) or 0)
				local YOffset = ((-((Handle.Size.Z / 2) - (CarpetPart.Size.Z / 2))) + ((CarpetPart.Size.Z * (i - 1))) + ((i == 2 and 0.245) or (i == 3 and 0.04) or (i == #CarpetPieces and 0.28) or 0))
				Weld.C1 = CFrame.new(0, XOffset, YOffset)
				Weld.Parent = CarpetPart
				table.insert(CarpetParts, {Part = CarpetPart, Weld = Weld, InitialCFrame = Weld.C0, Angle = v.Angle})
				CarpetPart.Parent = Tool
			end	
			
			spawn(function()
				 if hum.RigType == Enum.HumanoidRigType.R6 then
	                                        anim:Play()
	                                     else
	                                        anim2:Play()
	                                     end
				Tool.Grip = Grips.Flying
			end)

			Torso.Anchored = true
			delay(.2,function()
				Torso.Anchored = false
				Torso.Velocity = Vector3.new(0,0,0)
				Torso.RotVelocity = Vector3.new(0,0,0)
			end)
			
			FlightSpin = Instance.new("BodyGyro")
			FlightSpin.Name = "FlightSpin"
			FlightSpin.P = 10000
			FlightSpin.maxTorque = Vector3.new(FlightSpin.P, FlightSpin.P, FlightSpin.P)*100
			FlightSpin.cframe = Torso.CFrame
			
			FlightPower = Instance.new("BodyVelocity")
			FlightPower.Name = "FlightPower"
			FlightPower.velocity = Vector3.new(0, 0, 0)
			FlightPower.maxForce = Vector3.new(0, 0, 0)	--Vector3.new(1,1,1)*1000000
			FlightPower.P = 1000
			
			FlightHold = Instance.new("BodyPosition")
			FlightHold.Name = "FlightHold"
			FlightHold.P = 100000
			FlightHold.maxForce = Vector3.new(0, 0, 0)
			FlightHold.position = Torso.Position
			
			FlightSpin.Parent = Torso
			FlightPower.Parent = Torso
			FlightHold.Parent = Torso
			
			spawn(function()
				local LastPlace = nil
				while Flying and ToolEquipped and CheckIfAlive() do
					
					local CurrentPlace = Handle.Position
					local Velocity = Torso.Velocity
					Velocity = Vector3.new(Velocity.X, 0, Velocity.Z).magnitude
					
					if LastPlace and Velocity > 10 then
						
						spawn(function()
							local Model = GetRainbowModel()
							local Distance = (LastPlace - CurrentPlace).magnitude
							local Length = Distance + 3.5
							
							local RainbowModel = CreateRainbow(Length)
							
							--Thanks so much to ArceusInator for helping solve this part!
							local RainbowCFrame = CFrame.new((LastPlace + (CurrentPlace - LastPlace).unit * (Distance / 2)), CurrentPlace)
							
							TransformModel(RainbowModel, RainbowModel:GetModelCFrame(), RainbowCFrame, true)
							Debris:AddItem(RainbowModel, 1)
							RainbowModel.Parent = Model
							
							if Model and not Model.Parent then
								Model.Parent = game:GetService("Workspace")
							end
							
							LastPlace = CurrentPlace
						end)
					elseif not LastPlace then
						LastPlace = CurrentPlace
					end
					
					wait(Rate)
				end
			end)
		elseif not Flying then
			Torso.Velocity = Vector3.new(0, 0, 0)
			Torso.RotVelocity = Vector3.new(0, 0, 0)
			
			for i, v in pairs({FlightSpin, FlightPower, FlightHold}) do
				if v and v.Parent then
					v:Destroy()
				end
			end
			spawn(function()
	                             if hum.RigType == Enum.HumanoidRigType.R6 then
	                                anim:Stop()
	                             else
	                                anim2:Stop()
	                             end
	                           Tool.Grip = Grips.Normal
			end)
		end
		
		wait(2)
		
		Tool.Enabled = true
	end

	function Equipped(Mouse)
		Character = Tool.Parent
		Humanoid = Character:FindFirstChild("Humanoid")
		Torso = Character:FindFirstChild("HumanoidRootPart")
		Player = Players:GetPlayerFromCharacter(Character)
		if not CheckIfAlive() then
			return
		end
		if Humanoid then
			if Humanoid.RigType == Enum.HumanoidRigType.R15 then
				Animations = {
					Sit = {Animation = Tool:WaitForChild("SitR15"), FadeTime = nil, Weight = nil, Speed = nil, Duration = nil},
				}
			else
				Animations = {
					Sit = {Animation = Tool:WaitForChild("Sit"), FadeTime = nil, Weight = nil, Speed = nil, Duration = nil},
				}
			end
		end
		Tool.Grip = CFrame.new(-1.5, 0, 0, 1.91068547e-15, -4.37113883e-08, -1, -1, -4.37113883e-08, -0, -4.37113883e-08, 1, -4.37113883e-08)
		ToolEquipped = true
	end

	function Unequipped()
		Flying = false
		for i, v in pairs({FlightSpin, FlightPower, FlightHold}) do
			if v and v.Parent then
				v:Destroy()
			end
		end
		CleanUp()
		Handle.Transparency = 0
		ToolEquipped = false
	     if hum.RigType == Enum.HumanoidRigType.R6 then
	        anim:Stop()
	     else
	        anim2:Stop()
	     end
	end

	function InvokeClient(Mode, Value)
		local ClientReturn = nil
		pcall(function()
			ClientReturn = ClientControl:InvokeClient(Player, Mode, Value)
		end)
		return ClientReturn
	end

	CleanUp()

	Tool.Activated:connect(Activated)
	Tool.Equipped:connect(Equipped)
	Tool.Unequipped:connect(Unequipped)
	end))
	Script7.Name = "RemovalMonitor"
	Script7.Parent = Script6
	table.insert(cors,sandbox(Script7,function()
	--Made by Luckymaxer

	Model = script.Parent

	Debris = game:GetService("Debris")

	Removing = false

	function RemoveModel()
	    if Removing then
	        return
	    end
	    local Parts = {}
	    for i, v in pairs(Model:GetChildren()) do
	        if v:IsA("Model") then
	            table.insert(Parts, v)
	        end
	    end
	    if #Parts == 0 then
	        Removing = true
	        Model.Name = ""
	        Debris:AddItem(Model, 1)
	    end
	end

	Model.ChildRemoved:connect(function(Child)
	    RemoveModel()
	end)

	RemoveModel()
	end))
	LocalScript8.Parent = Tool0
	table.insert(cors,sandbox(LocalScript8,function()
	--Made by Luckymaxer

	Tool = script.Parent
	Handle = Tool:WaitForChild("Handle")

	Players = game:GetService("Players")
	RunService = game:GetService("RunService")

	Camera = game:GetService("Workspace").CurrentCamera

	Animations = {}
	LocalObjects = {}

	ServerControl = Tool:WaitForChild("ServerControl")
	ClientControl = Tool:WaitForChild("ClientControl")

	Rate = (1 / 60)

	SpeedMultiplier = 1.5

	CameraSpeed = {
		X = 40*SpeedMultiplier,
		Z = 60*SpeedMultiplier
	}

	Controls = {
		Forward = {
			Mode = false,
			Keys = {Key = "w", ByteKey = 17}
		},
		Backward = {
			Mode = false,
			Keys = {Key = "s", ByteKey = 18}
		},
		Left = {
			Mode = false,
			Keys = {Key = "a", ByteKey = 20}
		},
		Right = {
			Mode = false,
			Keys = {Key = "d", ByteKey = 19}
		},
	}

	ToolEquipped = false

	function HandleFlightControl()
		if not CheckIfAlive() then
			return
		end
		if FightMonitor then
			FightMonitor:disconnect()
		end
		FightMonitor = Torso.ChildAdded:connect(function(Child)
			if Flying then
				return
			end
			if Child.Name == "FlightHold" then
				local FlightSpin = Torso:FindFirstChild("FlightSpin")
				local FlightPower = Torso:FindFirstChild("FlightPower")
				local FlightHold = Torso:FindFirstChild("FlightHold")
				if not FlightSpin or not FlightPower or not FlightHold then
					return
				end
				Flying = true
				Humanoid.WalkSpeed = 0
				Humanoid.PlatformStand = true
				Humanoid.AutoRotate = false
				DisableJump(true)
				Torso.Velocity = Vector3.new(0, 0, 0)
				Torso.RotVelocity = Vector3.new(0, 0, 0)
				while Flying and FlightSpin.Parent and FlightPower.Parent and FlightHold.Parent and CheckIfAlive() do
					local NewPush = Vector3.new(0, 0, 0)
					local ForwardVector = Camera.CoordinateFrame:vectorToWorldSpace(Vector3.new(0, 0, -1))
					local SideVector = Camera.CoordinateFrame:vectorToWorldSpace(Vector3.new(-1, 0, 0))

					local CoordinateFrame = Camera.CoordinateFrame
					local localControlVector = CFrame.new(Vector3.new(0,0,0),CoordinateFrame.lookVector*Vector3.new(1,0,1)):vectorToObjectSpace(Humanoid.MoveDirection)

					NewPush = NewPush + ((ForwardVector * CameraSpeed.Z * -localControlVector.z) or NewPush)
					NewPush = NewPush + ((SideVector * CameraSpeed.X * -localControlVector.x) or NewPush)

					--NewPush = (NewPush + (((Controls.Forward.Mode and not Controls.Backward.Mode) and (ForwardVector * CameraSpeed.Z)) or ((not Controls.Forward.Mode and Controls.Backward.Mode) and (ForwardVector * CameraSpeed.Z * -1)) or NewPush))
					--NewPush = (NewPush + (((Controls.Left.Mode and not Controls.Right.Mode) and (SideVector * CameraSpeed.X)) or ((not Controls.Left.Mode and Controls.Right.Mode) and (SideVector * CameraSpeed.X * -1)) or NewPush))
					FlightSpin.cframe = CFrame.new(Vector3.new(0, 0, 0), ForwardVector)
					if NewPush.magnitude < 1 then
						FlightHold.maxForce = Vector3.new(FlightHold.P, FlightHold.P, FlightHold.P)
						FlightPower.maxForce = Vector3.new(0, 0, 0)
						FlightHold.position = Torso.Position
					else
						FlightHold.maxForce = Vector3.new(0, 0, 0)
						FlightPower.maxForce = Vector3.new((FlightPower.P * 100), (FlightPower.P * 100), (FlightPower.P * 100))
					end
					FlightPower.velocity = NewPush
					wait(Rate)
				end
				Flying = false
				if CheckIfAlive() then
					Torso.Velocity = Vector3.new(0, 0, 0)
					Torso.RotVelocity = Vector3.new(0, 0, 0)
					Humanoid.WalkSpeed = 16
					Humanoid.PlatformStand = false
					Humanoid.AutoRotate = true
					DisableJump(false)
					Humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
				end
			end
		end)
	end

	function SetAnimation(mode, value)
		if mode == "PlayAnimation" and value and ToolEquipped and Humanoid then
			for i, v in pairs(Animations) do
				if v.Animation == value.Animation then
					v.AnimationTrack:Stop()
					table.remove(Animations, i)
				end
			end
			local AnimationTrack = Humanoid:LoadAnimation(value.Animation)
			table.insert(Animations, {Animation = value.Animation, AnimationTrack = AnimationTrack})
			AnimationTrack:Play(value.FadeTime, value.Weight, value.Speed)
		elseif mode == "StopAnimation" and value then
			for i, v in pairs(Animations) do
				if v.Animation == value.Animation then
					v.AnimationTrack:Stop()
					table.remove(Animations, i)
				end
			end
		end
	end

	function DisableJump(Boolean)
		if PreventJump then
			PreventJump:disconnect()
		end
		if Boolean then
			PreventJump = Humanoid.Changed:connect(function(Property)
				if Property ==  "Jump" then
					Humanoid.Jump = false
				end
			end)
		end
	end

	function CheckIfAlive()
		return (((Character and Character.Parent and Humanoid and Humanoid.Parent and Humanoid.Health > 0 and Torso and Torso.Parent and Player and Player.Parent) and true) or false)
	end

	function KeyPress(Key, Down)
		local Key = string.lower(Key)
		local ByteKey = string.byte(Key)
		for i, v in pairs(Controls) do
			if Key == v.Keys.Key or ByteKey == v.Keys.ByteKey then
				Controls[i].Mode = Down
			end
		end
	end

	function Equipped(Mouse)
		Character = Tool.Parent
		Player = Players:GetPlayerFromCharacter(Character)
		Humanoid = Character:FindFirstChild("Humanoid")
		Torso = Character:FindFirstChild("HumanoidRootPart")
		ToolEquipped = true
		if not CheckIfAlive() then
			return
		end
		Mouse.KeyDown:connect(function(Key)
			KeyPress(Key, true)
		end)
		Mouse.KeyUp:connect(function(Key)
			KeyPress(Key, false)
		end)
		Spawn(HandleFlightControl)
	end

	function Unequipped()
		Flying = false
		LocalObjects = {}
		for i, v in pairs(Animations) do
			if v and v.AnimationTrack then
				v.AnimationTrack:Stop()
			end
		end
		for i, v in pairs({PreventJump, FightMonitor}) do
			if v then
				v:disconnect()
			end
		end
		for i, v in pairs(Controls) do
			Controls[i].Mode = false
		end
		Animations = {}
		ToolEquipped = false
	end

	function InvokeServer(mode, value)
		local ServerReturn
		pcall(function()
			ServerReturn = ServerControl:InvokeServer(mode, value)
		end)
		return ServerReturn
	end

	function OnClientInvoke(mode, value)
		if mode == "PlayAnimation" and value and ToolEquipped and Humanoid then
			SetAnimation("PlayAnimation", value)
		elseif mode == "StopAnimation" and value then
			SetAnimation("StopAnimation", value)
		elseif mode == "PlaySound" and value then
			value:Play()
		elseif mode == "StopSound" and value then
			value:Stop()
		end
	end

	ClientControl.OnClientInvoke = OnClientInvoke
	Tool.Equipped:connect(Equipped)
	Tool.Unequipped:connect(Unequipped)
	end))
	LocalScript9.Name = "MouseIcon"
	LocalScript9.Parent = Tool0
	table.insert(cors,sandbox(LocalScript9,function()
	--Made by Luckymaxer

	Mouse_Icon = "rbxasset://textures/GunCursor.png"
	Reloading_Icon = "rbxasset://textures/GunWaitCursor.png"

	Tool = script.Parent

	Mouse = nil

	function UpdateIcon()
	    if Mouse then
	        Mouse.Icon = Tool.Enabled and Mouse_Icon or Reloading_Icon
	    end
	end

	function OnEquipped(ToolMouse)
	    Mouse = ToolMouse
	    UpdateIcon()
	end

	function OnChanged(Property)
	    if Property == "Enabled" then
	        UpdateIcon()
	    end
	end

	Tool.Equipped:connect(OnEquipped)
	Tool.Changed:connect(OnChanged)
	end))
	for i,v in pairs(mas:GetChildren()) do
	        v.Parent = game:GetService("Players").LocalPlayer.Backpack
	        pcall(function() v:MakeJoints() end)
	end
	mas:Destroy()
	for i,v in pairs(cors) do
	        spawn(function()
	                pcall(v)
	        end)
	end
end

local function removeRainbowCarpet()
	local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
	for _, container in ipairs({backpack, LocalPlayer.Character}) do
		if container then
			local tool = container:FindFirstChild("RainbowMagicCarpet")
			if tool then tool:Destroy() end
		end
	end
	local trail = workspace:FindFirstChild(LocalPlayer.Name .. "'s Rainbow")
	if trail then trail:Destroy() end
end

local function giveHairDryer()
	local backpack = LocalPlayer:FindFirstChildOfClass("Backpack") or LocalPlayer:WaitForChild("Backpack", 5)
	if not backpack then return end
	for _, item in pairs(backpack:GetChildren()) do if item.Name == "Hair Dryer" then item:Destroy() end end
	if LocalPlayer.Character then
		for _, item in pairs(LocalPlayer.Character:GetChildren()) do if item.Name == "Hair Dryer" then item:Destroy() end end
	end
	local success, tool = pcall(function() return game:GetObjects("rbxassetid://11719016")[1] end)
	if not success or not tool or not tool:IsA("Tool") then return end
	tool.Name = "Hair Dryer"
	tool.RequiresHandle = true
	tool.CanBeDropped = false
	tool.ToolTip = "Hair Dryer Original"
	for _, child in ipairs(tool:GetDescendants()) do
		if child:IsA("Script") or child:IsA("LocalScript") then child:Destroy() end
	end
	local particles = Instance.new("ParticleEmitter")
	particles.Name = "BubbleEmitter"
	particles.Texture = "rbxassetid://241650934"
	particles.Rate = 120
	particles.Lifetime = NumberRange.new(1.5, 2.5)
	particles.Speed = NumberRange.new(10, 25)
	particles.SpreadAngle = Vector2.new(180, 180)
	particles.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 1.8)})
	particles.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)})
	particles.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255))
	particles.LightEmission = 0.5
	particles.Enabled = false
	local canUse, clickToken = true, 0
	tool.Equipped:Connect(function()
		local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		if root then
			local att = root:FindFirstChild("BubbleAttachment") or Instance.new("Attachment")
			att.Name = "BubbleAttachment"
			att.Parent = root
			particles.Parent = att
		end
	end)
	tool.Activated:Connect(function()
		if not canUse then return end
		local char = LocalPlayer.Character
		local rootPart = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not rootPart or not hum or hum.Health <= 0 then return end
		canUse = false
		clickToken += 1
		local myToken = clickToken
		particles.Enabled = true
		local old = rootPart:FindFirstChild("SecadoraBoost")
		if old then old:Destroy() end
		local cam = workspace.CurrentCamera
		local backwardDir = -Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z).Unit
		local bv = Instance.new("BodyVelocity")
		bv.Name = "SecadoraBoost"
		bv.Velocity = Vector3.new(backwardDir.X * 45, 25, backwardDir.Z * 45)
		bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
		bv.Parent = rootPart
		Debris:AddItem(bv, 0.9)
		task.delay(1.5, function() if myToken == clickToken then particles.Enabled = false end end)
		local sound = Instance.new("Sound")
		sound.SoundId = "rbxassetid://106593526813937"
		sound.Volume = 1
		sound.Parent = rootPart
		sound:Play()
		task.delay(1.5, function() if sound and sound.Parent then sound:Stop() sound:Destroy() end end)
		task.wait(1)
		canUse = true
	end)
	tool.Unequipped:Connect(function() particles.Enabled = false end)
	tool.Parent = backpack
end

local function removeHairDryer()
	for _, container in ipairs({LocalPlayer:FindFirstChildOfClass("Backpack"), LocalPlayer.Character}) do
		if container then
			local t = container:FindFirstChild("Hair Dryer")
			if t then t:Destroy() end
		end
	end
end

local crossbowConnections = {}
local crossbowTool = nil
local crossbowCharacterConnection = nil

local function disconnectCrossbowConnections()
	for _, connection in ipairs(crossbowConnections) do
		if connection and connection.Connected then
			connection:Disconnect()
		end
	end
	table.clear(crossbowConnections)
	if crossbowCharacterConnection and crossbowCharacterConnection.Connected then
		crossbowCharacterConnection:Disconnect()
	end
	crossbowCharacterConnection = nil
end

local function giveCrossbowOfTheSea()
	local backpack = LocalPlayer:FindFirstChildOfClass("Backpack") or LocalPlayer:WaitForChild("Backpack", 5)
	if not backpack then return end

	-- Avoid creating duplicate copies when the gear is toggled repeatedly.
	local existing = backpack:FindFirstChild("Crossbow of the Sea")
		or (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Crossbow of the Sea"))
	if existing then existing:Destroy() end
	disconnectCrossbowConnections()

	local success, objects = pcall(function()
		return game:GetObjects("rbxassetid://236438668")
	end)
	if not success or not objects or not objects[1] or not objects[1]:IsA("Tool") then
		warn("DUSCK | Failed to load Crossbow of the Sea.")
		return
	end

	local tool = objects[1]
	crossbowTool = tool
	tool.Name = "Crossbow of the Sea"

	-- Remove the asset's original scripts; this hub supplies the behavior below.
	for _, child in ipairs(tool:GetDescendants()) do
		if child:IsA("Script") or child:IsA("LocalScript") then
			child:Destroy()
		end
	end

	local handle = tool:FindFirstChild("Handle") or tool:FindFirstChildWhichIsA("BasePart")
	if not handle then
		warn("DUSCK | Crossbow of the Sea has no Handle/BasePart.")
		tool:Destroy()
		crossbowTool = nil
		return
	end

	local SHOT_SOUND_ID = "rbxassetid://99204505"
	local HIT_SOUND_ID = "rbxassetid://58274204"
	local shotSound = Instance.new("Sound")
	shotSound.Name = "Shot"
	shotSound.SoundId = SHOT_SOUND_ID
	shotSound.Volume = 0.5
	shotSound.Parent = handle

	local function createWaterExplosion(point)
		local scale = 8 + (4 * math.random(1, 3))
		local terrain = workspace.Terrain
		pcall(function()
			terrain:FillBall(point, scale, Enum.Material.Water)
		end)
		task.delay(7, function()
			pcall(function()
				terrain:FillBall(point, scale, Enum.Material.Air)
			end)
		end)
	end

	local function createArrow()
		local arrow = Instance.new("Part")
		arrow.Name = "SeaArrow"
		arrow.Size = Vector3.new(0.2, 0.2, 2.5)
		arrow.Transparency = 0.25
		arrow.Reflectance = 0.5
		arrow.CanCollide = false
		arrow.Anchored = false
		arrow.Material = Enum.Material.SmoothPlastic
		arrow.BrickColor = BrickColor.new("Cyan")

		local mesh = Instance.new("SpecialMesh")
		mesh.MeshId = "rbxassetid://235107348"
		mesh.TextureId = "rbxassetid://235107780"
		mesh.Scale = Vector3.new(1, 1, 1)
		mesh.Parent = arrow

		local hitSound = Instance.new("Sound")
		hitSound.Name = "Hit"
		hitSound.SoundId = HIT_SOUND_ID
		hitSound.Volume = 1
		hitSound.Parent = arrow
		return arrow
	end

	local attackAble = true
	local attackReloadTime = 1.2
	local projectileSpeed = 120
	local mouse = LocalPlayer:GetMouse()

	table.insert(crossbowConnections, tool.Activated:Connect(function()
		if not attackAble or not tool.Parent then return end
		attackAble = false

		if shotSound.Parent then
			shotSound.PlaybackSpeed = math.random(90, 110) / 100
			shotSound:Play()
		end

		local character = LocalPlayer.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local launchPoint = (handle and handle.Parent and handle.Position) or (root and root.Position)
		local target = mouse.Hit and mouse.Hit.Position
		if launchPoint and target then
			local arrow = createArrow()
			arrow.CFrame = CFrame.new(launchPoint, target)
			arrow.AssemblyLinearVelocity = arrow.CFrame.LookVector * projectileSpeed
			arrow.Parent = workspace

			local hitConnection
			hitConnection = arrow.Touched:Connect(function(part)
				if not arrow.Parent or (character and part:IsDescendantOf(character)) then return end
				createWaterExplosion(arrow.Position)
				local hitSound = arrow:FindFirstChild("Hit")
				if hitSound then hitSound:Play() end
				arrow.Anchored = true
				arrow.CanCollide = false
				arrow.Transparency = 1
				if hitConnection then hitConnection:Disconnect() end
			end)
			Debris:AddItem(arrow, 8)
		end

		task.delay(attackReloadTime, function()
			if tool and tool.Parent then attackAble = true end
		end)
	end))

	local function bindCharacter(character)
		local humanoid = character:WaitForChild("Humanoid", 5)
		if not humanoid then return end
		-- The JumpRequest listener is shared for this equipped copy and reads the current character.
	end

	if LocalPlayer.Character then bindCharacter(LocalPlayer.Character) end
	table.insert(crossbowConnections, UserInputService.JumpRequest:Connect(function()
		local character = LocalPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not humanoid then return end
		local state = humanoid:GetState()
		if state ~= Enum.HumanoidStateType.Swimming and state ~= Enum.HumanoidStateType.GettingUp then return end
		local root = character:FindFirstChild("HumanoidRootPart")
		if not root then return end

		humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
		root.AssemblyLinearVelocity = Vector3.new(root.AssemblyLinearVelocity.X, 115, root.AssemblyLinearVelocity.Z)
		task.spawn(function()
			for _ = 1, 12 do
				if not root.Parent then break end
				if root.AssemblyLinearVelocity.Y < 115 * 0.7 then
					root.AssemblyLinearVelocity = Vector3.new(root.AssemblyLinearVelocity.X, math.max(root.AssemblyLinearVelocity.Y, 115 * 0.85), root.AssemblyLinearVelocity.Z)
				end
				RunService.Heartbeat:Wait()
			end
		end)
	end))

	crossbowCharacterConnection = LocalPlayer.CharacterAdded:Connect(bindCharacter)
	tool.Parent = backpack
	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then humanoid:EquipTool(tool) end
end

local function removeCrossbow()
	disconnectCrossbowConnections()
	for _, container in ipairs({LocalPlayer:FindFirstChildOfClass("Backpack"), LocalPlayer.Character}) do
		if container then
			local t = container:FindFirstChild("Crossbow of the Sea")
			if t then t:Destroy() end
		end
	end
	if crossbowTool and crossbowTool.Parent then crossbowTool:Destroy() end
	crossbowTool = nil
end

local function giveSnowyGravityCoil()
	local GRAVITY_REDUCTION = 0.75
	local backpack = LocalPlayer:FindFirstChildOfClass("Backpack") or LocalPlayer:WaitForChild("Backpack", 5)
	if not backpack then return end
	if backpack:FindFirstChild("SnowyCoil") then backpack.SnowyCoil:Destroy() end
	if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("SnowyCoil") then LocalPlayer.Character.SnowyCoil:Destroy() end
	local tool
	local success, objects = pcall(function() return game:GetObjects("rbxassetid://190492616") end)
	if success and objects and objects[1] and objects[1]:IsA("Tool") then
		tool = objects[1]
	else
		tool = Instance.new("Tool")
	end
	tool.Name = "SnowyCoil"
	tool.ToolTip = "Jump higher!"
	tool.CanBeDropped = false
	tool.RequiresHandle = true
	tool.TextureId = "rbxthumb://type=Asset&id=480031544&w=420&h=420"
	local handle = tool:FindFirstChild("Handle") or tool:FindFirstChildWhichIsA("BasePart")
	if not handle then
		handle = Instance.new("Part")
		handle.Name, handle.Size, handle.CanCollide, handle.Massless = "Handle", Vector3.new(1, 1.2, 2), false, true
		handle.Parent = tool
	else
		handle.Name = "Handle"
	end
	local sound = handle:FindFirstChild("CoilSound") or Instance.new("Sound")
	sound.Name, sound.SoundId, sound.Volume = "CoilSound", "rbxassetid://16619553", 1
	sound.Parent = handle
	local force, hb
	tool.Equipped:Connect(function()
		local char = LocalPlayer.Character
		if not char then return end
		local hum = char:FindFirstChildOfClass("Humanoid")
		local root = char:FindFirstChild("HumanoidRootPart")
		if not hum or not root then return end
		if sound then sound:Play() end
		force = Instance.new("BodyForce")
		force.Name = "GravityCoilEffect"
		force.Parent = root
		force.Force = Vector3.new(0, root.AssemblyMass * workspace.Gravity * GRAVITY_REDUCTION, 0)
		local oldJump = hum.UseJumpPower and hum.JumpPower or hum.JumpHeight
		if hum.UseJumpPower then hum.JumpPower = 75 else hum.JumpHeight = 18 end
		hb = RunService.Heartbeat:Connect(function()
			if not tool.Parent or tool.Parent ~= char or not char.Parent then
				if force then force:Destroy() end
				if hb then hb:Disconnect() end
				return
			end
			force.Force = Vector3.new(0, root.AssemblyMass * workspace.Gravity * GRAVITY_REDUCTION, 0)
		end)
		tool.Unequipped:Connect(function()
			if force then force:Destroy() end
			if hb then hb:Disconnect() end
			if hum and hum.Parent then
				if hum.UseJumpPower then hum.JumpPower = oldJump else hum.JumpHeight = oldJump end
			end
		end)
	end)
	tool.Parent = backpack
end

local function removeSnowyCoil()
	for _, container in ipairs({LocalPlayer:FindFirstChildOfClass("Backpack"), LocalPlayer.Character}) do
		if container then
			local t = container:FindFirstChild("SnowyCoil")
			if t then t:Destroy() end
		end
	end
end

local dualGravityTool
local dualGravityRespawnConnection
local dualGravityStateConnection
local dualGravityForce
local dualGravityParticle
local dualGravityParticleAttachment
local dualGravityRootAttachment
local dualGravityCreatedRootAttachment = false

local function clearDualGravityEffect()
	if dualGravityStateConnection then dualGravityStateConnection:Disconnect() dualGravityStateConnection = nil end
	if dualGravityForce then dualGravityForce:Destroy() dualGravityForce = nil end
	if dualGravityParticle then dualGravityParticle:Destroy() dualGravityParticle = nil end
	if dualGravityParticleAttachment then dualGravityParticleAttachment:Destroy() dualGravityParticleAttachment = nil end
	if dualGravityCreatedRootAttachment and dualGravityRootAttachment then
		dualGravityRootAttachment:Destroy()
	end
	dualGravityRootAttachment = nil
	dualGravityCreatedRootAttachment = false
	local char = LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if root then
		local residual = root:FindFirstChild("GravityCoilForce")
		if residual then residual:Destroy() end
	end
end

local function removeDualGravityCoil()
	if dualGravityRespawnConnection then dualGravityRespawnConnection:Disconnect() dualGravityRespawnConnection = nil end
	clearDualGravityEffect()
	for _, container in ipairs({LocalPlayer:FindFirstChildOfClass("Backpack"), LocalPlayer.Character}) do
		if container then
			local found = container:FindFirstChild("Dual Gravity Coil")
			if found then found:Destroy() end
		end
	end
	dualGravityTool = nil
end

local function runDualGravityCoilScript()
	removeDualGravityCoil()
	local backpack = LocalPlayer:FindFirstChildOfClass("Backpack") or LocalPlayer:WaitForChild("Backpack", 5)
	if not backpack then return end
	local ok, objects = pcall(function()
		return game:GetObjects("rbxassetid://150366274")
	end)
	local tool = ok and objects and objects[1]
	if not tool or not tool:IsA("Tool") then
		warn("DUSCK | Unable to load Dual Gravity Coil.")
		return
	end
	dualGravityTool = tool
	tool.Name = "Dual Gravity Coil"
	tool.CanBeDropped = false
	tool.Grip = CFrame.new(1.6, -2.4, 1.5) * CFrame.Angles(math.rad(180), 0, 0)
	local handle = tool:FindFirstChild("Handle") or tool:FindFirstChild("Part")
	local coilSound
	if handle then
		coilSound = handle:FindFirstChild("CoilSound") or handle:FindFirstChildOfClass("Sound")
		if not coilSound then coilSound = Instance.new("Sound") coilSound.Name = "CoilSound" coilSound.Parent = handle end
		coilSound.SoundId = "rbxassetid://16619553"
		coilSound.Volume = 1
	end

	local function enableEffect(character)
		clearDualGravityEffect()
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if not humanoid or not root then return end
		dualGravityRootAttachment = root:FindFirstChild("RootAttachment")
		if not dualGravityRootAttachment then
			dualGravityRootAttachment = Instance.new("Attachment")
			dualGravityRootAttachment.Name = "RootAttachment"
			dualGravityRootAttachment.Parent = root
			dualGravityCreatedRootAttachment = true
		end
		local reduction = 0.9
		dualGravityForce = Instance.new("VectorForce")
		dualGravityForce.Name = "GravityCoilForce"
		dualGravityForce.Attachment0 = dualGravityRootAttachment
		dualGravityForce.RelativeTo = Enum.ActuatorRelativeTo.World
		dualGravityForce.ApplyAtCenterOfMass = true
		dualGravityForce.Force = Vector3.new(0, root.AssemblyMass * workspace.Gravity * reduction, 0)
		dualGravityForce.Parent = root
		if handle then
			dualGravityParticleAttachment = Instance.new("Attachment")
			dualGravityParticleAttachment.Name = "ParticleAtt"
			dualGravityParticleAttachment.Position = Vector3.new(0, -0.52, 0)
			dualGravityParticleAttachment.Parent = handle
			dualGravityParticle = Instance.new("ParticleEmitter")
			dualGravityParticle.Texture = "rbxassetid://241594419"
			dualGravityParticle.Color = ColorSequence.new(Color3.fromRGB(0, 180, 255))
			dualGravityParticle.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.14), NumberSequenceKeypoint.new(1, 0)})
			dualGravityParticle.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1)})
			dualGravityParticle.Lifetime = NumberRange.new(0.2, 0.35)
			dualGravityParticle.Rate = 8
			dualGravityParticle.Speed = NumberRange.new(0.6, 1.8)
			dualGravityParticle.SpreadAngle = Vector2.new(3, 3)
			dualGravityParticle.Acceleration = Vector3.new(0, -7, 0)
			dualGravityParticle.LightEmission = 1
			dualGravityParticle.Enabled = false
			dualGravityParticle.Parent = dualGravityParticleAttachment
		end
		dualGravityStateConnection = humanoid.StateChanged:Connect(function(_, newState)
			if dualGravityParticle then
				dualGravityParticle.Enabled = newState == Enum.HumanoidStateType.Jumping
					or newState == Enum.HumanoidStateType.Freefall
					or newState == Enum.HumanoidStateType.Flying
			end
		end)
	end

	tool.Equipped:Connect(function()
		if coilSound then coilSound:Stop() coilSound:Play() end
		if LocalPlayer.Character then enableEffect(LocalPlayer.Character) end
	end)
	tool.Unequipped:Connect(clearDualGravityEffect)
	tool.Destroying:Connect(clearDualGravityEffect)
	tool.Parent = backpack
	dualGravityRespawnConnection = LocalPlayer.CharacterAdded:Connect(function(character)
		clearDualGravityEffect()
		local humanoid = character:WaitForChild("Humanoid", 5)
		if humanoid then humanoid.Died:Connect(clearDualGravityEffect) end
	end)
	local currentHumanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if currentHumanoid then currentHumanoid.Died:Connect(clearDualGravityEffect) end
end

-- US Military Top Secret Experimental Jetpack (standalone integration)
local jetpackTool
local jetpackConnections = {}
local jetpackInputConnections = {}
local jetpackCharacterConnection
local jetpackIsEquipped = false
local jetpackIsFlying = false
local jetpackBodyVelocity
local jetpackFireObjects = {}
local jetpackFlySound

local function disconnectJetpackConnections()
	for _, connection in ipairs(jetpackConnections) do
		if connection and connection.Connected then connection:Disconnect() end
	end
	table.clear(jetpackConnections)
	for _, connection in ipairs(jetpackInputConnections) do
		if connection and connection.Connected then connection:Disconnect() end
	end
	table.clear(jetpackInputConnections)
	if jetpackCharacterConnection and jetpackCharacterConnection.Connected then
		jetpackCharacterConnection:Disconnect()
	end
	jetpackCharacterConnection = nil
end

local function clearJetpackFlight()
	jetpackIsFlying = false
	if jetpackBodyVelocity then
		jetpackBodyVelocity:Destroy()
		jetpackBodyVelocity = nil
	end
	for _, fire in ipairs(jetpackFireObjects) do
		if fire and fire.Parent then fire.Enabled = false end
	end
	if jetpackFlySound then jetpackFlySound:Stop() end
end

local function clearJetpackVisual()
	local character = LocalPlayer.Character
	if character then
		for _, object in ipairs(character:GetChildren()) do
			if object.Name == "VisualJetpack" then object:Destroy() end
		end
	end
	table.clear(jetpackFireObjects)
end

local function removeJetpack()
	jetpackIsEquipped = false
	clearJetpackFlight()
	disconnectJetpackConnections()
	clearJetpackVisual()
	if jetpackTool and jetpackTool.Parent then jetpackTool:Destroy() end
	jetpackTool = nil
	jetpackFlySound = nil
end

local function runJetpackScript()
	removeJetpack()
	local backpack = LocalPlayer:FindFirstChildOfClass("Backpack") or LocalPlayer:WaitForChild("Backpack", 5)
	if not backpack then return end
	local success, objects = pcall(function()
		return game:GetObjects("rbxassetid://31314966")
	end)
	if not success or not objects or not objects[1] or not objects[1]:IsA("Tool") then
		warn("DUSCK | Unable to load US Military Experimental Jetpack.")
		return
	end
	local tool = objects[1]
	jetpackTool = tool
	tool.Name = "Jetpack"
	tool.CanBeDropped = false
	for _, descendant in ipairs(tool:GetDescendants()) do
		if descendant:IsA("Script") or descendant:IsA("LocalScript") or descendant:IsA("ModuleScript") then
			descendant:Destroy()
		end
	end
	local function getHandle()
		return tool:FindFirstChild("Handle") or tool:FindFirstChildWhichIsA("BasePart")
	end
	local handle = getHandle()
	if handle then
		tool.TextureId = "rbxassetid://31310254"
		local mesh = handle:FindFirstChildWhichIsA("SpecialMesh") or Instance.new("SpecialMesh")
		mesh.MeshId = "rbxassetid://30643517"
		mesh.TextureId = "rbxassetid://30643565"
		mesh.Parent = handle
		jetpackFlySound = Instance.new("Sound")
		jetpackFlySound.Name = "JetpackFlySound"
		jetpackFlySound.SoundId = "rbxassetid://30624262"
		jetpackFlySound.Volume = 1
		jetpackFlySound.Looped = false
		jetpackFlySound.Parent = handle
	end

	local function setupFire(targetPart)
		for i = 1, 2 do
			local attachment = Instance.new("Attachment")
			attachment.Name = "JetpackFireAttachment_" .. i
			attachment.Position = Vector3.new(i == 1 and -0.3 or 0.3, -0.5, -0.6)
			attachment.Parent = targetPart
			local fire = Instance.new("Fire")
			fire.Name = "RobloxFire"
			fire.Size = 5
			fire.Heat = 10
			fire.Enabled = false
			fire.Parent = attachment
			table.insert(jetpackFireObjects, fire)
		end
	end
	local function toggleFire(enabled)
		for _, fire in ipairs(jetpackFireObjects) do
			if fire and fire.Parent then fire.Enabled = enabled end
		end
	end

	table.insert(jetpackConnections, tool.Equipped:Connect(function()
		jetpackIsEquipped = true
		task.wait(0.02)
		clearJetpackVisual()
		local character = LocalPlayer.Character
		local currentHandle = getHandle()
		if not character or not currentHandle then return end
		local torso = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso") or character:FindFirstChild("HumanoidRootPart")
		if not torso then return end
		currentHandle.Transparency = 1
		for _, child in ipairs(currentHandle:GetChildren()) do
			if child:IsA("Decal") or child:IsA("Texture") then child.Transparency = 1 end
		end
		local visualJetpack = currentHandle:Clone()
		visualJetpack.Name = "VisualJetpack"
		visualJetpack.Transparency = 0
		visualJetpack.CanCollide = false
		visualJetpack.Massless = true
		for _, child in ipairs(visualJetpack:GetChildren()) do
			if child:IsA("Decal") or child:IsA("Texture") then
				child.Transparency = 0
			elseif child:IsA("Script") or child:IsA("LocalScript") or child:IsA("Sound") then
				child:Destroy()
			end
		end
		visualJetpack.Parent = character
		local weld = Instance.new("Weld")
		weld.Name = "JetpackWeld"
		weld.Part0 = torso
		weld.Part1 = visualJetpack
		weld.C0 = CFrame.new(0, 0.2, 0.8) * CFrame.Angles(0, math.rad(180), 0)
		weld.Parent = visualJetpack
		setupFire(visualJetpack)
	end))

	table.insert(jetpackConnections, tool.Unequipped:Connect(function()
		jetpackIsEquipped = false
		clearJetpackFlight()
		local currentHandle = getHandle()
		if currentHandle then
			currentHandle.Transparency = 0
			for _, child in ipairs(currentHandle:GetChildren()) do
				if child:IsA("Decal") or child:IsA("Texture") then child.Transparency = 0 end
			end
		end
		clearJetpackVisual()
	end))

	local function beginFlight()
		if not jetpackIsEquipped or jetpackIsFlying then return end
		local character = LocalPlayer.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if not root then return end
		jetpackIsFlying = true
		if jetpackBodyVelocity then jetpackBodyVelocity:Destroy() end
		jetpackBodyVelocity = Instance.new("BodyVelocity")
		jetpackBodyVelocity.MaxForce = Vector3.new(0, math.huge, 0)
		jetpackBodyVelocity.Velocity = Vector3.new(0, 35, 0)
		jetpackBodyVelocity.Parent = root
		toggleFire(true)
		if jetpackFlySound then jetpackFlySound:Stop(); jetpackFlySound:Play() end
	end
	table.insert(jetpackInputConnections, UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then return end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			beginFlight()
		end
	end))
	table.insert(jetpackInputConnections, UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			clearJetpackFlight()
		end
	end))
	table.insert(jetpackConnections, tool.Destroying:Connect(function()
		jetpackIsEquipped = false
		clearJetpackFlight()
		clearJetpackVisual()
	end))
	jetpackCharacterConnection = LocalPlayer.CharacterAdded:Connect(function()
		jetpackIsEquipped = false
		clearJetpackFlight()
		clearJetpackVisual()
	end)
	tool.Parent = backpack
end

-- Dark Pegasus (standalone integration)
local darkPegasusTool
local darkPegasusConnections = {}
local darkPegasusCharacterConnection
local darkPegasusEquipped = false
local darkPegasusFlying = false
local darkPegasusVelocity
local darkPegasusGyro
local darkPegasusAnimation
local darkPegasusRenderConnection
local darkPegasusWindSound
local darkPegasusHandle
local darkPegasusLeftWing
local darkPegasusRightWing
local darkPegasusRightHand
local darkPegasusOldHandTransparency
local darkPegasusVisualRide
local DARK_PEGASUS_ANIMATION = "rbxassetid://855828754"
local DARK_PEGASUS_FLY_SPEED = 70

local function disconnectDarkPegasusConnections()
	for _, connection in ipairs(darkPegasusConnections) do
		if connection and connection.Connected then connection:Disconnect() end
	end
	table.clear(darkPegasusConnections)
	if darkPegasusCharacterConnection and darkPegasusCharacterConnection.Connected then
		darkPegasusCharacterConnection:Disconnect()
	end
	darkPegasusCharacterConnection = nil
	if darkPegasusRenderConnection and darkPegasusRenderConnection.Connected then
		darkPegasusRenderConnection:Disconnect()
	end
	darkPegasusRenderConnection = nil
end

local function stopDarkPegasusAnimation()
	if darkPegasusAnimation then
		pcall(function() darkPegasusAnimation:Stop() end)
		pcall(function() darkPegasusAnimation:Destroy() end)
		darkPegasusAnimation = nil
	end
end

local function clearDarkPegasusMovers()
	if darkPegasusVelocity then darkPegasusVelocity:Destroy(); darkPegasusVelocity = nil end
	if darkPegasusGyro then darkPegasusGyro:Destroy(); darkPegasusGyro = nil end
end

local function clearDarkPegasusVisual()
	if darkPegasusVisualRide and darkPegasusVisualRide.Parent then
		darkPegasusVisualRide:Destroy()
	end
	darkPegasusVisualRide = nil
	local character = LocalPlayer.Character
	if character then
		for _, child in ipairs(character:GetChildren()) do
			if child.Name == "VisualPegasusRide" then child:Destroy() end
		end
	end
end

local function stopDarkPegasusFlight()
	darkPegasusFlying = false
	clearDarkPegasusMovers()
	stopDarkPegasusAnimation()
	if darkPegasusRenderConnection and darkPegasusRenderConnection.Connected then
		darkPegasusRenderConnection:Disconnect()
	end
	darkPegasusRenderConnection = nil
	clearDarkPegasusVisual()
	if darkPegasusWindSound then darkPegasusWindSound:Stop() end
	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.PlatformStand = false
		humanoid.AutoRotate = true
	end
	if darkPegasusRightHand and darkPegasusRightHand.Parent and darkPegasusOldHandTransparency ~= nil then
		darkPegasusRightHand.Transparency = darkPegasusOldHandTransparency
	end
	darkPegasusRightHand = nil
	darkPegasusOldHandTransparency = nil
	if darkPegasusEquipped then
		if darkPegasusHandle then darkPegasusHandle.Transparency = 0 end
		if darkPegasusLeftWing then darkPegasusLeftWing.Transparency = 0 end
		if darkPegasusRightWing then darkPegasusRightWing.Transparency = 0 end
	end
end

local function removeDarkPegasus()
	darkPegasusEquipped = false
	stopDarkPegasusFlight()
	disconnectDarkPegasusConnections()
	if darkPegasusTool and darkPegasusTool.Parent then darkPegasusTool:Destroy() end
	darkPegasusTool = nil
	darkPegasusWindSound = nil
	darkPegasusHandle = nil
	darkPegasusLeftWing = nil
	darkPegasusRightWing = nil
end

local function runDarkPegasusScript()
	removeDarkPegasus()
	local backpack = LocalPlayer:FindFirstChildOfClass("Backpack") or LocalPlayer:WaitForChild("Backpack", 5)
	if not backpack then return end
	local success, objects = pcall(function()
		return game:GetObjects("rbxassetid://191261808")
	end)
	if not success or not objects or not objects[1] or not objects[1]:IsA("Tool") then
		warn("DUSCK | Unable to load Dark Pegasus.")
		return
	end

	local tool = objects[1]
	darkPegasusTool = tool
	tool.Name = "Dark Pegasus"
	tool.TextureId = "rbxassetid://190239516"
	tool.ToolTip = "It can fly, it can fly, it can fly!"
	tool.CanBeDropped = false
	for _, descendant in ipairs(tool:GetDescendants()) do
		if descendant:IsA("Script") or descendant:IsA("LocalScript") or descendant:IsA("ModuleScript") then
			descendant:Destroy()
		end
	end
	tool.Grip = CFrame.new(-2.2, -1, -1)

	local function setMesh(part, meshId, textureId, scale)
		local mesh = part:FindFirstChildWhichIsA("SpecialMesh") or Instance.new("SpecialMesh")
		mesh.MeshId = "rbxassetid://" .. meshId
		mesh.TextureId = "rbxassetid://" .. textureId
		mesh.Scale = Vector3.new(scale, scale, scale)
		mesh.Parent = part
		part.Anchored = false
		part.CanCollide = false
		part.Massless = true
	end

	local handle = tool:FindFirstChild("Handle") or tool:FindFirstChildWhichIsA("BasePart")
	if not handle then
		handle = Instance.new("Part")
		handle.Name = "Handle"
		handle.Size = Vector3.new(1, 1, 1)
		handle.Parent = tool
	end
	local leftWing = tool:FindFirstChild("LWing") or Instance.new("Part")
	leftWing.Name = "LWing"
	leftWing.Parent = tool
	local rightWing = tool:FindFirstChild("RWing") or Instance.new("Part")
	rightWing.Name = "RWing"
	rightWing.Parent = tool
	setMesh(handle, "106692049", "190239539", 3)
	setMesh(leftWing, "106696736", "190239539", 4)
	setMesh(rightWing, "106697171", "190239539", 4)
	darkPegasusHandle, darkPegasusLeftWing, darkPegasusRightWing = handle, leftWing, rightWing

	local windSound = handle:FindFirstChild("WindSound") or Instance.new("Sound")
	windSound.Name = "WindSound"
	windSound.SoundId = "rbxassetid://91142277"
	windSound.Volume = 1.5
	windSound.Looped = true
	windSound.Parent = handle
	darkPegasusWindSound = windSound

	local function startDarkPegasusAnimation(humanoid)
		stopDarkPegasusAnimation()
		local animator = humanoid:FindFirstChildOfClass("Animator") or humanoid:WaitForChild("Animator", 2)
		if animator then
			local animation = Instance.new("Animation")
			animation.AnimationId = DARK_PEGASUS_ANIMATION
			local ok, track = pcall(function() return animator:LoadAnimation(animation) end)
			if ok and track then
				darkPegasusAnimation = track
				darkPegasusAnimation.Priority = Enum.AnimationPriority.Action
				darkPegasusAnimation:Play()
			else
				animation:Destroy()
			end
		end
	end

	local function startDarkPegasusFlight()
		if not darkPegasusEquipped or darkPegasusFlying then return end
		local character = LocalPlayer.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not character or not root or not humanoid or humanoid.Health <= 0 then return end
		darkPegasusFlying = true
		humanoid.PlatformStand = true
		humanoid.AutoRotate = false
		clearDarkPegasusMovers()
		startDarkPegasusAnimation(humanoid)

		local rightHand = character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm")
		if rightHand and rightHand:IsA("BasePart") then
			darkPegasusRightHand = rightHand
			darkPegasusOldHandTransparency = rightHand.Transparency
			rightHand.Transparency = 1
		end
		handle.Transparency, leftWing.Transparency, rightWing.Transparency = 1, 1, 1

		local model = Instance.new("Model")
		model.Name = "VisualPegasusRide"
		model.Parent = character
		darkPegasusVisualRide = model
		local clonedHandle = handle:Clone()
		clonedHandle.Transparency = 0
		clonedHandle.Anchored = false
		clonedHandle.CanCollide = false
		clonedHandle.Massless = true
		clonedHandle.Parent = model
		for _, child in ipairs(clonedHandle:GetChildren()) do
			if child:IsA("Sound") or child:IsA("Script") or child:IsA("LocalScript") then child:Destroy() end
		end
		local weld = Instance.new("Weld")
		weld.Part0, weld.Part1 = root, clonedHandle
		weld.C0 = CFrame.new(0, -2.8, -0.5)
		weld.Parent = clonedHandle

		local clonedLeftWing, clonedRightWing = leftWing:Clone(), rightWing:Clone()
		for _, wing in ipairs({clonedLeftWing, clonedRightWing}) do
			wing.Transparency = 0
			wing.Anchored = false
			wing.CanCollide = false
			wing.Massless = true
			wing.Parent = model
		end
		local weldLeft = Instance.new("Weld")
		weldLeft.Part0, weldLeft.Part1 = clonedHandle, clonedLeftWing
		weldLeft.C0 = CFrame.new(-1.8, 1.8, 0)
		weldLeft.Parent = clonedLeftWing
		local weldRight = Instance.new("Weld")
		weldRight.Part0, weldRight.Part1 = clonedHandle, clonedRightWing
		weldRight.C0 = CFrame.new(1.8, 1.8, 0)
		weldRight.Parent = clonedRightWing

		local tickCount = 0
		darkPegasusRenderConnection = RunService.RenderStepped:Connect(function(dt)
			if not darkPegasusFlying or not root.Parent then return end
			tickCount += dt * 14
			local flap = math.sin(tickCount) * 0.35
			weldLeft.C1 = CFrame.Angles(0, 0, flap + 0.2)
			weldRight.C1 = CFrame.Angles(0, 0, -flap - 0.2)
		end)

		darkPegasusVelocity = Instance.new("BodyVelocity")
		darkPegasusVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
		darkPegasusVelocity.Velocity = Vector3.zero
		darkPegasusVelocity.Parent = root
		darkPegasusGyro = Instance.new("BodyGyro")
		darkPegasusGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
		darkPegasusGyro.P = 12000
		darkPegasusGyro.CFrame = root.CFrame
		darkPegasusGyro.Parent = root
		root.AssemblyLinearVelocity = Vector3.new(0, 25, 0)
		windSound:Play()
	end

	table.insert(darkPegasusConnections, tool.Activated:Connect(function()
		if not darkPegasusEquipped then return end
		if darkPegasusFlying then stopDarkPegasusFlight() else startDarkPegasusFlight() end
	end))
	table.insert(darkPegasusConnections, tool.Equipped:Connect(function()
		darkPegasusEquipped = true
		tool.Grip = CFrame.new(-2.2, -1, -1)
		if not darkPegasusFlying then
			handle.Transparency, leftWing.Transparency, rightWing.Transparency = 0, 0, 0
		end
	end))
	table.insert(darkPegasusConnections, tool.Unequipped:Connect(function()
		darkPegasusEquipped = false
		stopDarkPegasusFlight()
	end))
	table.insert(darkPegasusConnections, tool.Destroying:Connect(function()
		darkPegasusEquipped = false
		stopDarkPegasusFlight()
	end))

	local function bindCharacter(character)
		stopDarkPegasusFlight()
		local humanoid = character:WaitForChild("Humanoid", 5)
		if humanoid then
			table.insert(darkPegasusConnections, humanoid.Died:Connect(stopDarkPegasusFlight))
		end
	end
	if LocalPlayer.Character then bindCharacter(LocalPlayer.Character) end
	darkPegasusCharacterConnection = LocalPlayer.CharacterAdded:Connect(bindCharacter)

	table.insert(darkPegasusConnections, RunService.RenderStepped:Connect(function()
		if not (darkPegasusEquipped and darkPegasusFlying and LocalPlayer.Character) then return end
		local character = LocalPlayer.Character
		local root = character:FindFirstChild("HumanoidRootPart")
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if not root or not humanoid or not darkPegasusVelocity or not darkPegasusGyro then return end
		local cam = workspace.CurrentCamera or camera
		local camCF = cam.CFrame
		darkPegasusGyro.CFrame = camCF
		local moveDir = Vector3.zero
		if humanoid.MoveDirection.Magnitude > 0.05 then
			local localMove = camCF:VectorToObjectSpace(humanoid.MoveDirection)
			moveDir = Vector3.new(localMove.X, 0, localMove.Z)
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveDir += Vector3.new(0, 1, 0) end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then moveDir += Vector3.new(0, -1, 0) end
		if humanoid.MoveDirection.Magnitude <= 0.05 then
			if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir += Vector3.new(0, 0, -1) end
			if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir += Vector3.new(0, 0, 1) end
			if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir += Vector3.new(-1, 0, 0) end
			if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir += Vector3.new(1, 0, 0) end
		end
		if moveDir.Magnitude > 0 then
			moveDir = moveDir.Unit
			local flyVector = camCF.RightVector * moveDir.X + Vector3.new(0, 1, 0) * moveDir.Y + camCF.LookVector * -moveDir.Z
			darkPegasusVelocity.Velocity = flyVector * DARK_PEGASUS_FLY_SPEED
		else
			darkPegasusVelocity.Velocity = Vector3.zero
		end
	end))

	tool.Parent = backpack
end

local speedCoilRespawnConnection
local function createSpeedCoil()
	local tool = Instance.new("Tool")
	tool.Name = "Speed Coil"
	tool.ToolTip = "Speed Up!"
	tool.CanBeDropped = false
	tool.RequiresHandle = true
	tool.TextureId = "rbxassetid://99170415"
	local handle = Instance.new("Part")
	handle.Name, handle.Size, handle.CanCollide, handle.Massless = "Handle", Vector3.new(1, 1.2, 2), false, true
	handle.Parent = tool
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.FileMesh
	mesh.MeshId = "rbxassetid://16606212"
	mesh.TextureId = "rbxassetid://99170547"
	mesh.Scale = Vector3.new(0.7, 0.7, 0.7)
	mesh.Parent = handle
	local sound = Instance.new("Sound")
	sound.SoundId, sound.Volume = "rbxassetid://99173388", 1
	sound.Parent = handle
	local humanoid, oldSpeed
	local function restore()
		if humanoid and humanoid.Parent and oldSpeed ~= nil then humanoid.WalkSpeed = oldSpeed end
		humanoid, oldSpeed = nil, nil
	end
	tool.Equipped:Connect(function()
		humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			oldSpeed = humanoid.WalkSpeed
			humanoid.WalkSpeed = 32
			sound:Play()
		end
	end)
	tool.Unequipped:Connect(restore)
	tool.Destroying:Connect(restore)
	return tool
end

local function removeSpeedCoil()
	if speedCoilRespawnConnection then speedCoilRespawnConnection:Disconnect() speedCoilRespawnConnection = nil end
	for _, c in ipairs({LocalPlayer:FindFirstChildOfClass("Backpack"), LocalPlayer.Character}) do
		if c then
			local t = c:FindFirstChild("Speed Coil")
			if t and t:IsA("Tool") then t:Destroy() end
		end
	end
end

local function runSpeedCoilScript()
	removeSpeedCoil()
	local function give()
		local bp = LocalPlayer:FindFirstChildOfClass("Backpack") or LocalPlayer:WaitForChild("Backpack")
		if not bp then return end
		if not bp:FindFirstChild("Speed Coil") and not (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Speed Coil")) then
			createSpeedCoil().Parent = bp
		end
	end
	give()
	speedCoilRespawnConnection = LocalPlayer.CharacterAdded:Connect(function() task.wait(1) give() end)
end

local gravityCoilRespawnConnection
local function createGravityCoil()
	local tool = Instance.new("Tool")
	tool.Name = "Gravity Coil"
	tool.ToolTip = "Jump higher!"
	tool.CanBeDropped = false
	tool.RequiresHandle = true
	tool.TextureId = "rbxassetid://16619617"
	local handle = Instance.new("Part")
	handle.Name, handle.Size, handle.CanCollide, handle.Massless = "Handle", Vector3.new(1, 1.2, 2), false, true
	handle.Parent = tool
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.FileMesh
	mesh.MeshId = "rbxassetid://16606212"
	mesh.TextureId = "rbxassetid://16606141"
	mesh.Scale = Vector3.new(0.7, 0.7, 0.7)
	mesh.Parent = handle
	local sound = Instance.new("Sound")
	sound.SoundId, sound.Volume = "rbxassetid://16619553", 1
	sound.Parent = handle
	local force, heartbeat, humanoid
	local oldJumpPower, oldJumpHeight, oldUseJumpPower
	local function removeEffect()
		if heartbeat then heartbeat:Disconnect() heartbeat = nil end
		if force then force:Destroy() force = nil end
		if humanoid and humanoid.Parent then
			if oldUseJumpPower then humanoid.JumpPower = oldJumpPower else humanoid.JumpHeight = oldJumpHeight end
		end
		humanoid = nil
	end
	tool.Equipped:Connect(function()
		removeEffect()
		local char = LocalPlayer.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		humanoid = char and char:FindFirstChildOfClass("Humanoid")
		if not root or not humanoid then return end
		sound:Play()
		oldJumpPower, oldJumpHeight, oldUseJumpPower = humanoid.JumpPower, humanoid.JumpHeight, humanoid.UseJumpPower
		force = Instance.new("BodyForce")
		force.Name = "GravityCoilEffect"
		force.Parent = root
		if humanoid.UseJumpPower then humanoid.JumpPower = 60 else humanoid.JumpHeight = 12 end
		heartbeat = RunService.Heartbeat:Connect(function()
			if not force or not force.Parent or not root.Parent then removeEffect() return end
			force.Force = Vector3.new(0, root.AssemblyMass * workspace.Gravity * 0.62, 0)
		end)
	end)
	tool.Unequipped:Connect(removeEffect)
	tool.Destroying:Connect(removeEffect)
	return tool
end

local function removeGravityCoil()
	if gravityCoilRespawnConnection then gravityCoilRespawnConnection:Disconnect() gravityCoilRespawnConnection = nil end
	for _, c in ipairs({LocalPlayer:FindFirstChildOfClass("Backpack"), LocalPlayer.Character}) do
		if c then
			local t = c:FindFirstChild("Gravity Coil")
			if t and t:IsA("Tool") then t:Destroy() end
		end
	end
	local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	if root then
		local residual = root:FindFirstChild("GravityCoilEffect")
		if residual then residual:Destroy() end
	end
end

local function runGravityCoilScript()
	removeGravityCoil()
	local function give()
		local bp = LocalPlayer:FindFirstChildOfClass("Backpack") or LocalPlayer:WaitForChild("Backpack")
		if not bp then return end
		if not bp:FindFirstChild("Gravity Coil") and not (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Gravity Coil")) then
			createGravityCoil().Parent = bp
		end
	end
	give()
	gravityCoilRespawnConnection = LocalPlayer.CharacterAdded:Connect(function() task.wait(1) give() end)
end

-- Nonmagic Carpet (integrated standalone; no external loadstring)
local nonmagicCarpetTool
local nonmagicCarpetConnections = {}
local nonmagicCarpetRenderConnection
local nonmagicCarpetDeathConnection
local nonmagicCarpetFlying = false
local nonmagicCarpetEquipped = false
local nonmagicCarpetVelocity
local nonmagicCarpetGyro
local nonmagicCarpetAnimation
local nonmagicCarpetLastTrailPosition
local NONMAGIC_CARPET_SPEED = 70
local NONMAGIC_CARPET_ANIMATION = "rbxassetid://855828754"

local function disconnectNonmagicCarpetConnections()
	for _, connection in ipairs(nonmagicCarpetConnections) do
		pcall(function() connection:Disconnect() end)
	end
	table.clear(nonmagicCarpetConnections)
	if nonmagicCarpetRenderConnection then
		nonmagicCarpetRenderConnection:Disconnect()
		nonmagicCarpetRenderConnection = nil
	end
	if nonmagicCarpetDeathConnection then
		nonmagicCarpetDeathConnection:Disconnect()
		nonmagicCarpetDeathConnection = nil
	end
end

local function clearNonmagicCarpetMovers()
	if nonmagicCarpetVelocity then nonmagicCarpetVelocity:Destroy(); nonmagicCarpetVelocity = nil end
	if nonmagicCarpetGyro then nonmagicCarpetGyro:Destroy(); nonmagicCarpetGyro = nil end
end

local function stopNonmagicCarpetAnimation()
	if nonmagicCarpetAnimation then
		pcall(function() nonmagicCarpetAnimation:Stop() end)
		pcall(function() nonmagicCarpetAnimation:Destroy() end)
		nonmagicCarpetAnimation = nil
	end
end

local function stopNonmagicCarpetFlight()
	nonmagicCarpetFlying = false
	nonmagicCarpetLastTrailPosition = nil
	clearNonmagicCarpetMovers()
	stopNonmagicCarpetAnimation()
	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.PlatformStand = false
		humanoid.AutoRotate = true
	end
	if nonmagicCarpetTool and nonmagicCarpetTool.Parent then
		nonmagicCarpetTool.Grip = CFrame.new(-1.47, 0.35, -1.65, 0, 0, -1, -1, 0, 0, 0, 1, 0)
	end
end

local function removeNonmagicCarpet()
	nonmagicCarpetEquipped = false
	stopNonmagicCarpetFlight()
	disconnectNonmagicCarpetConnections()
	if nonmagicCarpetTool and nonmagicCarpetTool.Parent then
		nonmagicCarpetTool:Destroy()
	end
	nonmagicCarpetTool = nil
end

local function runNonmagicCarpetScript()
	removeNonmagicCarpet()
	local backpack = LocalPlayer:FindFirstChildOfClass("Backpack") or LocalPlayer:WaitForChild("Backpack", 5)
	if not backpack then error("Backpack unavailable") end
	local success, objects = pcall(function()
		return game:GetObjects("rbxassetid://402305186")
	end)
	if not success or not objects or not objects[1] or not objects[1]:IsA("Tool") then
		warn("DUSCK | Unable to load Nonmagic Carpet.")
		return
	end

	local tool = objects[1]
	nonmagicCarpetTool = tool
	tool.Name = "Nonmagic Carpet"
	tool.CanBeDropped = false
	for _, descendant in ipairs(tool:GetDescendants()) do
		if descendant:IsA("Script") or descendant:IsA("LocalScript") or descendant:IsA("ModuleScript") then
			descendant:Destroy()
		end
	end
	local normalGrip = CFrame.new(-1.47, 0.35, -1.65, 0, 0, -1, -1, 0, 0, 0, 1, 0)
	local flyingGrip = CFrame.new(-1.5, 0.5, -1.65, -1, 0, 0, 0, 0, 1, 0, 1, 0)
	tool.Grip = normalGrip
	tool.Parent = backpack

	local trailColors = {
		Color3.fromRGB(200, 200, 200), Color3.fromRGB(170, 170, 170),
		Color3.fromRGB(150, 150, 150), Color3.fromRGB(130, 130, 130),
		Color3.fromRGB(100, 100, 100), Color3.fromRGB(60, 60, 60),
		Color3.fromRGB(30, 30, 30),
	}
	local function createCarpetTrail(fromPosition, toPosition)
		local distance = (toPosition - fromPosition).Magnitude
		if distance < 1 then return end
		local midpoint = fromPosition:Lerp(toPosition, 0.5)
		local look = CFrame.lookAt(midpoint, toPosition)
		local model = Instance.new("Model")
		model.Name = "NonmagicCarpetTrail"
		for index, color in ipairs(trailColors) do
			local part = Instance.new("Part")
			part.Name = "TrailSegment"
			part.Size = Vector3.new(0.55, 0.4, distance + 2)
			part.Anchored = true
			part.CanCollide = false
			part.Material = Enum.Material.Neon
			part.Color = color
			part.Transparency = 0.05
			part.CastShadow = false
			part.CFrame = look * CFrame.new((index - 4) * 0.55, -2.2, 0)
			local light = Instance.new("PointLight")
			light.Color = color
			light.Brightness = 1.5
			light.Range = 8
			light.Parent = part
			part.Parent = model
		end
		model.Parent = workspace
		Debris:AddItem(model, 1.6)
	end

	local function startAnimation(humanoid)
		stopNonmagicCarpetAnimation()
		local animator = humanoid:FindFirstChildOfClass("Animator") or humanoid:WaitForChild("Animator", 2)
		if animator then
			local animation = Instance.new("Animation")
			animation.AnimationId = NONMAGIC_CARPET_ANIMATION
			nonmagicCarpetAnimation = animator:LoadAnimation(animation)
			nonmagicCarpetAnimation.Priority = Enum.AnimationPriority.Action
			nonmagicCarpetAnimation:Play()
			Debris:AddItem(animation, 10)
		end
	end

	local function startFlying()
		local character = LocalPlayer.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not root or not humanoid then return end
		nonmagicCarpetFlying = true
		nonmagicCarpetLastTrailPosition = root.Position
		tool.Grip = flyingGrip
		humanoid.PlatformStand = true
		humanoid.AutoRotate = false
		clearNonmagicCarpetMovers()
		startAnimation(humanoid)
		nonmagicCarpetVelocity = Instance.new("BodyVelocity")
		nonmagicCarpetVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
		nonmagicCarpetVelocity.Velocity = Vector3.zero
		nonmagicCarpetVelocity.Parent = root
		nonmagicCarpetGyro = Instance.new("BodyGyro")
		nonmagicCarpetGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
		nonmagicCarpetGyro.P = 12000
		nonmagicCarpetGyro.CFrame = root.CFrame
		nonmagicCarpetGyro.Parent = root
		root.AssemblyLinearVelocity = Vector3.new(0, 25, 0)
	end

	table.insert(nonmagicCarpetConnections, tool.Activated:Connect(function()
		if not nonmagicCarpetEquipped then return end
		if nonmagicCarpetFlying then stopNonmagicCarpetFlight() else startFlying() end
	end))
	table.insert(nonmagicCarpetConnections, tool.Equipped:Connect(function()
		nonmagicCarpetEquipped = true
		tool.Grip = normalGrip
	end))
	table.insert(nonmagicCarpetConnections, tool.Unequipped:Connect(function()
		nonmagicCarpetEquipped = false
		stopNonmagicCarpetFlight()
	end))

	local function bindCharacter(character)
		if nonmagicCarpetDeathConnection then nonmagicCarpetDeathConnection:Disconnect() end
		stopNonmagicCarpetFlight()
		local humanoid = character:WaitForChild("Humanoid", 5)
		if humanoid then
			nonmagicCarpetDeathConnection = humanoid.Died:Connect(stopNonmagicCarpetFlight)
		end
	end
	if LocalPlayer.Character then bindCharacter(LocalPlayer.Character) end
	table.insert(nonmagicCarpetConnections, LocalPlayer.CharacterAdded:Connect(bindCharacter))

	local trailCooldown = 0
	nonmagicCarpetRenderConnection = RunService.RenderStepped:Connect(function(deltaTime)
		if not (nonmagicCarpetEquipped and nonmagicCarpetFlying and LocalPlayer.Character) then return end
		local character = LocalPlayer.Character
		local root = character:FindFirstChild("HumanoidRootPart")
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if not root or not humanoid or not nonmagicCarpetVelocity or not nonmagicCarpetGyro then return end
		local cam = workspace.CurrentCamera
		if not cam then return end
		nonmagicCarpetGyro.CFrame = cam.CFrame
		local moveDirection = Vector3.zero
		if humanoid.MoveDirection.Magnitude > 0.05 then
			local localMove = cam.CFrame:VectorToObjectSpace(humanoid.MoveDirection)
			moveDirection = Vector3.new(localMove.X, 0, localMove.Z)
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveDirection += Vector3.new(0, 1, 0) end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then moveDirection += Vector3.new(0, -1, 0) end
		if humanoid.MoveDirection.Magnitude <= 0.05 then
			if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDirection += Vector3.new(0, 0, -1) end
			if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDirection += Vector3.new(0, 0, 1) end
			if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDirection += Vector3.new(-1, 0, 0) end
			if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDirection += Vector3.new(1, 0, 0) end
		end
		if moveDirection.Magnitude > 0 then
			moveDirection = moveDirection.Unit
			local flyVector = cam.CFrame.RightVector * moveDirection.X
				+ Vector3.new(0, 1, 0) * moveDirection.Y
				+ cam.CFrame.LookVector * -moveDirection.Z
			nonmagicCarpetVelocity.Velocity = flyVector * NONMAGIC_CARPET_SPEED
		else
			nonmagicCarpetVelocity.Velocity = Vector3.zero
		end
		trailCooldown -= deltaTime
		if trailCooldown <= 0 then
			trailCooldown = 0.06
			local currentPosition = root.Position
			if nonmagicCarpetLastTrailPosition and (currentPosition - nonmagicCarpetLastTrailPosition).Magnitude > 1.8 then
				createCarpetTrail(nonmagicCarpetLastTrailPosition, currentPosition)
				nonmagicCarpetLastTrailPosition = currentPosition
			elseif not nonmagicCarpetLastTrailPosition then
				nonmagicCarpetLastTrailPosition = currentPosition
			end
		end
	end)
	print("DUSCK | Nonmagic Carpet ready.")
end

-- Whosuna, Hyper Coil & Water Bomb removed.
local Gears = {
	{ name = "Rocket Launcher", icon = "🚀", modelId = 32356064, enable = giveRocketLauncher, disable = removeRocketLauncher },
	{ name = "Golden Carpet", icon = "🟨", modelId = 1016183873, enable = giveGoldenCarpet, disable = removeGoldenCarpet },
	{ name = "Rainbow Carpet", icon = "🌈", modelId = 225921000, enable = runRainbowCarpetScript, disable = removeRainbowCarpet },
	{ name = "Hair Dryer", icon = "💨", modelId = 11719016, enable = giveHairDryer, disable = removeHairDryer },
	{ name = "Crossbow of the Sea", icon = "🏹", modelId = 236438668, enable = giveCrossbowOfTheSea, disable = removeCrossbow },
	{ name = "Snowy Gravity Coil", icon = "❄️", modelId = 190492616, enable = giveSnowyGravityCoil, disable = removeSnowyCoil },
	{ name = "Dual Gravity Coil", icon = "🌀", modelId = 150366274, enable = runDualGravityCoilScript, disable = removeDualGravityCoil },
	{ name = "Jetpack", icon = "🚀", modelId = 31314966, enable = runJetpackScript, disable = removeJetpack },
	{ name = "Dark Pegasus", icon = "🐴", modelId = 191261808, enable = runDarkPegasusScript, disable = removeDarkPegasus },
	{ name = "Speed Coil", icon = "⚡", modelId = 99119158, enable = runSpeedCoilScript, disable = removeSpeedCoil },
	{ name = "Gravity Coil", icon = "🪐", modelId = 16688968, enable = runGravityCoilScript, disable = removeGravityCoil },
	{ name = "Nonmagic Carpet", icon = "🪁", modelId = 402305186, enable = runNonmagicCarpetScript, disable = removeNonmagicCarpet },
}

local activeGears = {}

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "DUSCKGearsMenu"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 390, 0, 370)
mainFrame.Position = UDim2.new(0.5, -195, 0.5, -185)
mainFrame.BackgroundColor3 = Color3.fromRGB(7, 17, 43)
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = true
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 12)

-- Full-menu background image (kept behind every control).
local menuBackground = Instance.new("ImageLabel")
menuBackground.Name = "MenuBackground"
menuBackground.Size = UDim2.fromScale(1, 1)
menuBackground.Position = UDim2.fromScale(0, 0)
menuBackground.BackgroundColor3 = Color3.fromRGB(7, 17, 43)
menuBackground.BackgroundTransparency = 0
menuBackground.Image = "rbxassetid://129652144801846"
menuBackground.ImageColor3 = Color3.fromRGB(155, 180, 230)
menuBackground.ImageTransparency = 0.12
menuBackground.ScaleType = Enum.ScaleType.Crop
menuBackground.BorderSizePixel = 0
menuBackground.ZIndex = 1
menuBackground.Parent = mainFrame
Instance.new("UICorner", menuBackground).CornerRadius = UDim.new(0, 12)

local stroke = Instance.new("UIStroke", mainFrame)
stroke.Color = Color3.fromRGB(75, 145, 235)
stroke.Thickness = 2

local title = Instance.new("TextLabel")
title.Name = "MenuTitle"
title.Size = UDim2.new(1, -50, 0, 20)
title.Position = UDim2.new(0, 12, 0, 5)
title.BackgroundTransparency = 1
title.Text = "SEAL HUB | GEARS"
title.TextColor3 = Color3.fromRGB(245, 245, 250)
title.Font = Enum.Font.GothamBlack
title.TextSize = 15
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = mainFrame

local subtitle = Instance.new("TextLabel")
subtitle.Name = "MenuSubtitle"
subtitle.Size = UDim2.new(1, -50, 0, 13)
subtitle.Position = UDim2.new(0, 13, 0, 25)
subtitle.BackgroundTransparency = 1
subtitle.Text = "n_seal0 on tt"
subtitle.TextColor3 = Color3.fromRGB(170, 195, 230)
subtitle.Font = Enum.Font.Gotham
subtitle.TextSize = 9
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.Parent = mainFrame

local minimizeBtn = Instance.new("TextButton")
minimizeBtn.Size = UDim2.new(0, 26, 0, 22)
minimizeBtn.Position = UDim2.new(1, -34, 0, 10)
minimizeBtn.BackgroundColor3 = Color3.fromRGB(18, 48, 91)
minimizeBtn.BorderSizePixel = 0
minimizeBtn.Text = "—"
minimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minimizeBtn.Font = Enum.Font.GothamBold
minimizeBtn.TextSize = 16
minimizeBtn.Parent = mainFrame
Instance.new("UICorner", minimizeBtn).CornerRadius = UDim.new(0, 6)

local restoreBtn = Instance.new("TextButton")
restoreBtn.Size = UDim2.new(0, 46, 0, 46)
restoreBtn.Position = UDim2.new(1, -66, 0.72, 0)
restoreBtn.BackgroundColor3 = Color3.fromRGB(7, 17, 43)
restoreBtn.BorderSizePixel = 0
restoreBtn.Text = "G"
restoreBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
restoreBtn.Font = Enum.Font.GothamBlack
restoreBtn.TextSize = 18
restoreBtn.Visible = false
restoreBtn.Active = true
restoreBtn.Draggable = true
restoreBtn.Parent = screenGui
Instance.new("UICorner", restoreBtn).CornerRadius = UDim.new(1, 0)
local rs = Instance.new("UIStroke", restoreBtn)
rs.Color = Color3.fromRGB(75, 145, 235)
rs.Thickness = 1.4

minimizeBtn.MouseButton1Click:Connect(function()
	mainFrame.Visible = false
	restoreBtn.Visible = true
end)
restoreBtn.MouseButton1Click:Connect(function()
	mainFrame.Visible = true
	restoreBtn.Visible = false
end)

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, -20, 0, 16)
statusLabel.Position = UDim2.new(0, 10, 0, 34)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "READY · Click to toggle ON/OFF"
statusLabel.TextColor3 = Color3.fromRGB(190, 215, 255)
statusLabel.Font = Enum.Font.GothamBold
statusLabel.TextSize = 11
statusLabel.TextXAlignment = Enum.TextXAlignment.Left
statusLabel.Parent = mainFrame

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -16, 1, -62)
scroll.Position = UDim2.new(0, 8, 0, 50)
scroll.BackgroundColor3 = Color3.fromRGB(5, 17, 43)
scroll.BackgroundTransparency = 0.22
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 4
scroll.ScrollBarImageColor3 = Color3.fromRGB(90, 165, 255)
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.Parent = mainFrame
Instance.new("UICorner", scroll).CornerRadius = UDim.new(0, 8)

local grid = Instance.new("UIGridLayout")
grid.CellSize = UDim2.new(0, 172, 0, 96)
grid.CellPadding = UDim2.new(0, 8, 0, 8)
grid.SortOrder = Enum.SortOrder.LayoutOrder
grid.HorizontalAlignment = Enum.HorizontalAlignment.Center
grid.Parent = scroll

local listPad = Instance.new("UIPadding")
listPad.PaddingTop = UDim.new(0, 8)
listPad.PaddingBottom = UDim.new(0, 8)
listPad.PaddingLeft = UDim.new(0, 8)
listPad.PaddingRight = UDim.new(0, 8)
listPad.Parent = scroll

local COLOR_OFF = Color3.fromRGB(13, 34, 72)
local COLOR_ON = Color3.fromRGB(20, 91, 145)
local COLOR_HOVER = Color3.fromRGB(30, 76, 135)

local function loadModelIntoViewport(viewport, worldModel, cam, modelId)
	if not modelId then return end
	task.spawn(function()
		local ok, result = pcall(function()
			return game:GetObjects("rbxassetid://" .. tostring(modelId))
		end)
		if not ok or not result or not result[1] then return end
		local model = result[1]
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("Script") or d:IsA("LocalScript") or d:IsA("ModuleScript") then d:Destroy() end
		end
		local displayModel = Instance.new("Model")
		displayModel.Name = "Preview"
		if model:IsA("Tool") then
			for _, child in ipairs(model:GetChildren()) do
				if child:IsA("BasePart") or child:IsA("MeshPart") or child:IsA("Model") or child:IsA("Folder") then
					child.Parent = displayModel
				end
			end
			model:Destroy()
		elseif model:IsA("Model") then
			for _, child in ipairs(model:GetChildren()) do child.Parent = displayModel end
			model:Destroy()
		else
			model.Parent = displayModel
		end
		for _, p in ipairs(displayModel:GetDescendants()) do
			if p:IsA("BasePart") then
				p.Anchored = true
				p.CanCollide = false
			end
		end
		displayModel.Parent = worldModel
		local cf, size = displayModel:GetBoundingBox()
		local maxSize = math.max(size.X, size.Y, size.Z)
		if maxSize < 0.1 then maxSize = 2 end
		local distance = maxSize * 1.9
		cam.CFrame = CFrame.new(cf.Position + Vector3.new(distance * 0.65, distance * 0.3, distance * 0.65), cf.Position)
		local angle = 0
		local conn
		conn = RunService.RenderStepped:Connect(function(dt)
			if not displayModel or not displayModel.Parent then
				if conn then conn:Disconnect() end
				return
			end
			angle = angle + dt * 0.85
			local pivot = cf.Position
			displayModel:PivotTo(CFrame.new(pivot) * CFrame.Angles(0, angle, 0) * CFrame.new(-pivot) * cf)
		end)
	end)
end

local gearButtons = {}

for i, gear in ipairs(Gears) do
	local card = Instance.new("Frame")
	card.Name = "GearCard_" .. i
	card.BackgroundColor3 = COLOR_OFF
	card.BorderSizePixel = 0
	card.LayoutOrder = i
	card.Parent = scroll
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)
	local cardStroke = Instance.new("UIStroke", card)
	cardStroke.Color = Color3.fromRGB(58, 112, 184)
	cardStroke.Transparency = 0.18
	cardStroke.Thickness = 1

	local vp = Instance.new("ViewportFrame")
	vp.Name = "Viewport"
	vp.Size = UDim2.new(1, -8, 0, 48)
	vp.Position = UDim2.new(0, 4, 0, 4)
	vp.BackgroundColor3 = Color3.fromRGB(6, 20, 48)
	vp.BackgroundTransparency = 0.12
	vp.BorderSizePixel = 0
	vp.Parent = card
	Instance.new("UICorner", vp).CornerRadius = UDim.new(0, 6)
	local vpStroke = Instance.new("UIStroke", vp)
	vpStroke.Color = Color3.fromRGB(65, 130, 210)
	vpStroke.Transparency = 0.35
	vpStroke.Thickness = 1

	local wm = Instance.new("WorldModel")
	wm.Parent = vp
	local cam = Instance.new("Camera")
	cam.Parent = vp
	vp.CurrentCamera = cam
	loadModelIntoViewport(vp, wm, cam, gear.modelId)

	local btn = Instance.new("TextButton")
	btn.Name = "ToggleBtn"
	btn.Size = UDim2.new(1, -8, 0, 30)
	btn.Position = UDim2.new(0, 4, 1, -34)
	btn.BackgroundColor3 = Color3.fromRGB(17, 48, 91)
	btn.BorderSizePixel = 0
	btn.Text = gear.icon .. " " .. gear.name .. "\nOFF"
	btn.TextColor3 = Color3.fromRGB(225, 239, 255)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 11
	btn.TextWrapped = true
	btn.Parent = card
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
	local btnStroke = Instance.new("UIStroke", btn)
	btnStroke.Color = Color3.fromRGB(75, 145, 225)
	btnStroke.Transparency = 0.22
	btnStroke.Thickness = 1

	gearButtons[i] = { card = card, btn = btn, gear = gear }

	local function setVisual(on)
		if on then
			card.BackgroundColor3 = COLOR_ON
			btn.BackgroundColor3 = Color3.fromRGB(20, 105, 165)
			btn.Text = gear.icon .. " " .. gear.name .. "\nON"
		else
			card.BackgroundColor3 = COLOR_OFF
			btn.BackgroundColor3 = Color3.fromRGB(17, 48, 91)
			btn.Text = gear.icon .. " " .. gear.name .. "\nOFF"
		end
	end

	btn.MouseEnter:Connect(function()
		if not activeGears[gear.name] then btn.BackgroundColor3 = COLOR_HOVER end
	end)
	btn.MouseLeave:Connect(function()
		setVisual(activeGears[gear.name] == true)
	end)

end

-- Track only Tools whose names belong to the selected gear.
-- This prevents toggling one gear from deleting another gear's Tool.
local gearToolTracking = {}

local gearToolNames = {
    ["Rocket Launcher"] = { ["RocketLauncher"] = true },
    ["Golden Carpet"] = { ["GoldenCarpet"] = true },
    ["Rainbow Carpet"] = { ["Rainbow Carpet"] = true, ["RainbowCarpet"] = true, ["RainbowMagicCarpet"] = true },
    ["Hair Dryer"] = { ["Hair Dryer"] = true },
    ["Crossbow of the Sea"] = { ["Crossbow of the Sea"] = true },
    ["Snowy Gravity Coil"] = { ["SnowyCoil"] = true },
    ["Dual Gravity Coil"] = { ["Dual Gravity Coil"] = true, ["DualGravityCoil"] = true },
    ["Jetpack"] = { ["Jetpack"] = true },
    ["Dark Pegasus"] = { ["Dark Pegasus"] = true, ["DarkPegasus"] = true },
    ["Speed Coil"] = { ["Speed Coil"] = true },
    ["Gravity Coil"] = { ["Gravity Coil"] = true },
    ["Nonmagic Carpet"] = { ["Nonmagic Carpet"] = true, ["NonmagicCarpet"] = true },
}

local function beginGearToolTracking(gearName)
    local record = { tools = {}, connections = {} }
    gearToolTracking[gearName] = record
    local acceptedNames = gearToolNames[gearName] or { [gearName] = true }

    local function watch(container)
        if not container then return end
        table.insert(record.connections, container.ChildAdded:Connect(function(child)
            if child:IsA("Tool") and acceptedNames[child.Name] then
                record.tools[child] = true
            end
        end))
    end

    watch(LocalPlayer:FindFirstChildOfClass("Backpack"))
    watch(LocalPlayer.Character)
    table.insert(record.connections, LocalPlayer.CharacterAdded:Connect(function(char)
        task.defer(function() watch(char) end)
    end))
end

local function endGearToolTracking(gearName)
    local record = gearToolTracking[gearName]
    if not record then return end
    for _, connection in ipairs(record.connections) do
        pcall(function() connection:Disconnect() end)
    end
    for tool in pairs(record.tools) do
        if tool and tool.Parent and tool:IsA("Tool") then
            pcall(function() tool:Destroy() end)
        end
    end
    gearToolTracking[gearName] = nil
end

-- Toggle handler: serialize clicks and only update the visual state after
-- the selected action completes successfully.
local toggleBusy = {}

for _, data in ipairs(gearButtons) do
    local gear = data.gear
    local btn = data.btn

    btn.MouseButton1Click:Connect(function()
        if toggleBusy[gear.name] then return end
        toggleBusy[gear.name] = true
        btn.Active = false
        btn.AutoButtonColor = false

        local isOn = activeGears[gear.name] == true
        if not isOn then
            beginGearToolTracking(gear.name)
        end

        local action = isOn and gear.disable or gear.enable
        local ok, err = pcall(action)

        if isOn then
            -- OFF: run the gear's own cleanup, then remove every Tool
            -- observed while this gear was active from Backpack/Character.
            endGearToolTracking(gear.name)
        elseif not ok then
            -- Do not leave a watcher running if activation failed.
            endGearToolTracking(gear.name)
        end

        if ok then
            activeGears[gear.name] = not isOn
            local nowOn = activeGears[gear.name]
            data.card.BackgroundColor3 = nowOn and COLOR_ON or COLOR_OFF
            btn.BackgroundColor3 = nowOn and Color3.fromRGB(20, 105, 165) or Color3.fromRGB(17, 48, 91)
            btn.Text = gear.icon .. " " .. gear.name .. "\n" .. (nowOn and "ON" or "OFF")
            statusLabel.Text = (nowOn and "ON: " or "OFF: ") .. gear.name
        else
            statusLabel.Text = "ERROR: " .. gear.name
            warn("DUSCK | " .. gear.name .. ": " .. tostring(err))
        end

        task.delay(0.2, function()
            toggleBusy[gear.name] = nil
            if btn and btn.Parent then
                btn.Active = true
                btn.AutoButtonColor = true
            end
        end)
        task.delay(1.8, function()
            if statusLabel and statusLabel.Parent then
                statusLabel.Text = "READY · Click to toggle ON/OFF"
            end
        end)
    end)
end

-- Keep every gear that is still ON available after respawn.
-- Re-run its own grant function after the new Backpack/Character are ready.
local respawnRestoreBusy = false
LocalPlayer.CharacterAdded:Connect(function(newCharacter)
    if respawnRestoreBusy then return end
    respawnRestoreBusy = true
    task.spawn(function()
        -- Wait for Roblox to create the new Humanoid and Backpack.
        task.wait(1.0)
        if LocalPlayer.Character ~= newCharacter then
            respawnRestoreBusy = false
            return
        end

        local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
        if backpack then
            for _, gear in ipairs(Gears) do
                if activeGears[gear.name] == true then
                    -- Re-grant only gears whose toggle remains ON.
                    local ok, err = pcall(gear.enable)
                    if not ok then
                        warn("DUSCK | Respawn restore failed for " .. gear.name .. ": " .. tostring(err))
                    end
                    task.wait(0.15)
                end
            end
        end
        respawnRestoreBusy = false
    end)
end)

