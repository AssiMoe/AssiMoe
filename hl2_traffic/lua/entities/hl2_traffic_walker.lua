AddCSLuaFile()

ENT.Base = "base_nextbot"
ENT.PrintName = "Fußgänger"
ENT.Look = "models/player/Group01/male_01.mdl"

if CLIENT then return end

local RUN_SPEED = 220

local T = HL2Traffic

function ENT:Initialize()
    self:SetModel(self.Look)
    self:SetHealth(50)

    self.Pace = math.Rand(0.85, 1.15)
    self.Side = math.random(10, 35)
    self.PanicUntil, self.PauseUntil, self.DodgeUntil, self.DodgeSide = 0, 0, 0, 1
    self.Hold, self.Crossing = 0, 0
    self.Mark, self.MarkTime = self:GetPos(), CurTime()
    self:HeadFor(self.From, self.Node)
end

function ENT:HeadFor(from, to)
    local node = T.Nodes[to]
    local trip = node and self:GetPos():Distance(node.pos) / (T.Config.walkSpeed * T.KMH) * 2 or 0
    self.From, self.Node = from, to
    self.Deadline = math.max(CurTime(), self.PauseUntil) + trip + T.Config.stuck
end

function ENT:SetGait(act, speed)
    if self.Gait ~= act then
        self.Gait = act
        self:StartActivity(act)
    end
    self.loco:SetDesiredSpeed(speed)
end

function ENT:Panic(danger)
    local from, to = T.Nodes[self.From], T.Nodes[self.Node]
    local calm = CurTime() > self.PanicUntil
    self.PanicUntil = CurTime() + math.Rand(8, 12)
    self.PauseUntil = 0

    if calm and from and to and from.pos:DistToSqr(danger) > to.pos:DistToSqr(danger) then
        self:HeadFor(self.Node, self.From)
    end
end

function ENT:Walk()
    local now, pos = CurTime(), self:GetPos()
    local node = T.Nodes[self.Node]

    if now < self.Hold then self.Deadline = math.max(self.Deadline, now + T.Config.stuck) end
    if not node or now < self.PauseUntil or now < self.Hold then
        self:SetGait(ACT_HL2MP_IDLE, 0)
        self.Mark, self.MarkTime = pos, now
        return
    end

    local from = T.Nodes[self.From]
    local dir = node.pos - (from and from.pos or pos)
    dir.z = 0
    dir = dir:GetNormalized()

    local right = dir:Cross(vector_up)
    local goal = node.pos + right * self.Side
    local scared = now < self.PanicUntil

    if (goal - pos):Dot(dir) < 20 then
        local target = T.PickNext(self.From, self.Node)
        if scared then
            if target == self.From then self.PauseUntil = self.PanicUntil end
        elseif now > self.Crossing and math.random(10) == 1 then
            self.PauseUntil = now + math.Rand(3, 8)
        end
        self:HeadFor(self.Node, target)
        return
    end

    if pos:DistToSqr(self.Mark) > 625 then
        self.Mark, self.MarkTime = pos, now
    elseif now - self.MarkTime > 1.5 then
        self.MarkTime = now
        self.DodgeSide = -self.DodgeSide
        self.DodgeUntil = now + 0.7
        self.loco:ClearStuck()
    end

    if now < self.DodgeUntil then goal = pos + right * (100 * self.DodgeSide) end

    if scared then
        self:SetGait(ACT_HL2MP_RUN, RUN_SPEED)
    else
        self:SetGait(ACT_HL2MP_WALK, T.Config.walkSpeed * T.KMH * self.Pace * (now < self.Crossing and 1.25 or 1))
    end

    self.loco:FaceTowards(goal)
    self.loco:Approach(goal, 1)
end

function ENT:RunBehaviour()
    while true do
        self:Walk()
        coroutine.yield()
    end
end

function ENT:BodyUpdate()
    if self.Gait == ACT_HL2MP_IDLE then self:FrameAdvance() else self:BodyMoveXY() end
end

function ENT:OnInjured(dmg)
    self:Panic(dmg:GetDamagePosition())
end

function ENT:OnKilled(dmg)
    self:BecomeRagdoll(dmg)
end
