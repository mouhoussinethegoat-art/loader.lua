-- ===============================
-- UNWALK / NO-ANIMATION SCRIPT
-- Removes all movement (and other) animations from your character.
-- Re-applies automatically on respawn.
-- ===============================

local Players = game:GetService("Players")

-- Wait for the LocalPlayer to exist (script may run before the player loads).
local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do
    task.wait()
    LocalPlayer = Players.LocalPlayer
end

-- ===============================
-- CORE: strip animations from a character
-- ===============================
local function stripAnimations(character)
    if not character then return end

    local humanoid = character:FindFirstChildOfClass("Humanoid")

    -- 1) Disable Roblox's default "Animate" script so it stops
    --    feeding walk/run/jump/idle animations to the Animator.
    local animate = character:FindFirstChild("Animate")
    if animate then
        animate.Disabled = true
    end

    if not humanoid then return end

    -- 2) Stop every animation track currently playing on the Animator.
    local animator = humanoid:FindFirstChildOfClass("Animator")
    if animator then
        for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
            track:Stop(0)
        end
    end

    -- 3) Fallback for Humanoid:GetPlayingAnimationTracks (older API).
    for _, track in ipairs(humanoid:GetPlayingAnimationTracks()) do
        track:Stop(0)
    end
end

-- ===============================
-- KEEP IT OFF: some games re-enable Animate or replay tracks,
-- so keep stopping tracks for a short window after applying.
-- ===============================
local function hardStop(character)
    stripAnimations(character)

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end
    local animator = humanoid:FindFirstChildOfClass("Animator")

    -- Continuously stop any new track that tries to play.
    if animator then
        animator.AnimationPlayed:Connect(function(track)
            track:Stop(0)
        end)
    end
end

-- ===============================
-- APPLY NOW + ON RESPAWN
-- ===============================
if LocalPlayer.Character then
    hardStop(LocalPlayer.Character)
end

LocalPlayer.CharacterAdded:Connect(function(character)
    -- Wait for the Humanoid/Animate to exist before stripping.
    character:WaitForChild("Humanoid", 10)
    character:WaitForChild("Animate", 5)
    task.wait(0.1)
    hardStop(character)
end)
