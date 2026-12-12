-- ReplicatedStorage.EmberGauntlets.XGWindFX (2026-11-23, user: "add wind pressure to the moves you think would have it").
-- ONLY the user's own wind (WindChargeVFX Pulse / Gale / FeetWind, never recoloured), at the moment and along the line each
-- move really pushes air. Also starts three effects on the beat of their new animations (mantle, Cambio Forma, oath).
return function(ctx)
	local FX, userWind, windLoop, feetOf, charHRP, palmFrame, groundAt, animate = ctx.FX, ctx.userWind, ctx.windLoop, ctx.feetOf, ctx.charHRP, ctx.palmFrame, ctx.groundAt, ctx.animate
	local V, Y = Vector3.new, Vector3.yAxis
	local function after(name, fn) local f = FX[name]; if f then FX[name] = function(d) f(d); fn(d) end end end
	local function late(name, t) local f = FX[name]; if f then FX[name] = function(d) task.delay(t, f, d) end end end
	local function every(dur, gap, fn) local n = 0; animate(dur, function(x) local t = x * dur; if t >= n then n = t + gap; fn(t) end end) end

	after("Beam", function(d)          -- X-Burner: both palms blow, and the ground under you takes it
		local char = d.char; local hrp = charHRP(char); if not hrp then return end
		local function aim() return char:GetAttribute("XGAimDir") or hrp.CFrame.LookVector end
		task.delay(ctx.XB_GAP, function()
			local r, l = palmFrame(char, "R"), palmFrame(char, "L")
			if r then userWind("Gale", r + aim() * 1.2, aim(), 0.22 + d.R * 0.06, 0.05) end
			if l then userWind("Gale", l - aim() * 1.2, -aim(), 0.2 + d.R * 0.05, 0.1) end
			local f = not d.air and feetOf(char); if f then userWind("Gale", f, Y, 0.4, 0.15) end
		end)
		every(d.dur, 0.26, function(t)
			if t < 0.15 or not hrp.Parent then return end
			local r, l = palmFrame(char, "R"), palmFrame(char, "L")
			if r then userWind("Pulse", r + aim() * 1.5, aim(), 0.3 + d.R * 0.05, 0.25) end
			if l then userWind("Pulse", l - aim() * 1.5, -aim(), 0.26 + d.R * 0.04, 0.35) end
		end)
	end)
	after("TwinBurner", function(d)
		task.delay(ctx.XB_GAP + 0.06, function()
			userWind("Gale", d.origin + d.dir * 7, d.dir, 0.35 + d.R * 0.06, 0.05)
			local f = not d.air and feetOf(d.char); if f then userWind("Gale", f, Y, 0.5, 0.1) end
		end)
		for i = 1, 3 do task.delay(0.12 + i * 0.12, function() userWind("Pulse", d.origin + d.dir * (7 + i * 5), d.dir, 0.4 + d.R * 0.06, 0.2) end) end
	end)
	after("Condensed", function(d)
		local dir = d.to - d.from; dir = dir.Magnitude > 0.1 and dir.Unit or Y
		userWind("Pulse", d.from, dir, 0.45, 0.1)
		task.delay(0.28, function() userWind("Gale", d.to, -dir, 0.4 + 0.3 * (d.k or 0.5), 0.1) end)
	end)
	after("Shot", function(d) userWind("Pulse", d.from, d.dir, 0.25 + 0.14 * (d.size or 1), 0.15) end)
	after("ShotHit", function(d) if d.pos then userWind("Pulse", d.pos, Y, 0.3 + 0.12 * (d.size or 1), 0.2) end end)
	after("Bolt", function(d) local p = d.char and palmFrame(d.char, d.side); if p then userWind("Pulse", p, (d.to - p).Unit, 0.2, 0.25) end end)
	after("ZeroFire", function(d) local hrp = charHRP(d.char); if hrp then userWind("Pulse", hrp.Position + hrp.CFrame.LookVector * 2, hrp.CFrame.LookVector, 0.4, 0.2) end end)
	after("NovaDash", function(d)
		local hrp = charHRP(d.char); if not hrp then return end
		userWind("Gale", hrp.Position - hrp.CFrame.LookVector * 1.5, -hrp.CFrame.LookVector, 0.45, 0.1)
		every(d.dur or 0.4, 0.12, function() if hrp.Parent then userWind("Pulse", hrp.Position + hrp.CFrame.LookVector * 2.2, -hrp.CFrame.LookVector, 0.4, 0.25) end end)
	end)
	after("NovaBlast", function(d) task.delay(0.04, function() userWind("Gale", d.pos, d.dir, 0.4 + (d.radius or 9) * 0.04, 0.05) end) end)
	after("Drill", function(d)
		local hrp = charHRP(d.char); if not hrp then return end
		every(d.dur or 0.6, 0.1, function() if hrp.Parent then local v = hrp.AssemblyLinearVelocity; if v.Magnitude > 8 then userWind("Pulse", hrp.Position + v.Unit * 2, -v.Unit, 0.35, 0.2) end end end)
	end)
	after("Meteor", function(d)
		local hrp = charHRP(d.char); if not hrp then return end
		every(0.9, 0.12, function() if hrp.Parent and hrp.AssemblyLinearVelocity.Y < -25 then userWind("Pulse", hrp.Position - Y * 2.4, Y, 0.45, 0.2) end end)
	end)
	after("Rise", function(d)
		local f = feetOf(d.char); if f then userWind("Gale", f, Y, 0.4, 0.15) end
		local hrp = charHRP(d.char); if hrp then task.delay(0.16, function() if hrp.Parent then userWind("Pulse", hrp.Position + Y * 2, -Y, 0.4, 0.2) end end) end
	end)
	after("SunPillar", function(d)
		userWind("Gale", d.pos, Y, 0.3 + d.r * 0.06, 0.05)
		for i = 1, 3 do task.delay(0.1 * i, function() userWind("Pulse", d.pos + Y * (d.h * 0.2 * i), Y, 0.25 + d.r * 0.09, 0.2) end) end
	end)
	after("CycloneEnd", function(d) if d.centre then userWind("Gale", d.centre - Y * 2.5, Y, 0.3 + (d.radius or 8) * 0.04, 0.05) end end)
	after("GuardOn", function(d) local hrp = charHRP(d.char); if hrp then userWind("Pulse", hrp.Position + hrp.CFrame.LookVector * 2.4, hrp.CFrame.LookVector, 0.35, 0.3) end end)
	after("Parry", function(d) local hrp = charHRP(d.char); if hrp then userWind("Gale", hrp.Position + hrp.CFrame.LookVector * 2, hrp.CFrame.LookVector, 0.45, 0.1) end end)
	after("Absorbed", function(d) local hrp = charHRP(d.char); if hrp then userWind("Pulse", hrp.Position, hrp.CFrame.LookVector, 0.6, 0.15) end end)
	-- effects that now start on their animation's beat
	after("MantleOn", function(d) local hrp = charHRP(d.char); if hrp then userWind("Pulse", hrp.Position, hrp.CFrame.RightVector, 0.7, 0.15) end end)
	late("MantleOn", 0.24)
	after("OverdriveOn", function(d) local f = feetOf(d.char); if f then userWind("Gale", f, Y, 0.5, 0.1) end end)
	late("OverdriveOn", 0.7)
	after("OathOn", function(d)
		local f = feetOf(d.char); if not f then return end
		userWind("Gale", f, Y, 0.7, 0.05)
		local w = windLoop(f, 0.45, 0.7)
		animate(d.dur or 6, function() local g = feetOf(d.char); if g then w(g) end end, function() w() end)
	end)
	late("OathOn", 0.66)
end
