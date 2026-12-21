
local frame = CreateFrame("Frame")
local labels = {}
local elapsed = 0

local function Update()
    for _, label in pairs(labels) do
        label:Hide()
    end

    local page = ProfessionsFrame
        and ProfessionsFrame.CraftingPage

    local form = page and page.SchematicForm
    local container = form and form.Reagents

    if not container or not container:IsVisible() then
        return
    end

    local reagents = {}
    local potential

    for _, slot in ipairs({container:GetChildren()}) do
        if slot:IsVisible() then
            local objects = {slot:GetRegions()}

            if slot.Button then
                for _, region in ipairs(
                    {slot.Button:GetRegions()}
                ) do
                    table.insert(objects, region)
                end
            end

            for _, region in ipairs(objects) do
                if region:GetObjectType() == "FontString" then
                    local text = region:GetText() or ""

                    text = text:gsub("|c%x%x%x%x%x%x%x%x", "")
                    text = text:gsub("|r", "")

                    local owned, needed =
                        text:match("(%d+)%s*/%s*(%d+)")

                    owned = tonumber(owned)
                    needed = tonumber(needed)

                    if owned and needed and needed > 0 then
                        table.insert(reagents, {
                            slot = slot,
                            owned = owned,
                            needed = needed
                        })

                        local count = math.floor(owned / needed)

                        if count > 0 then
                            potential = math.max(potential or 0, count)
                        end

                        break
                    end
                end
            end
        end
    end

    if not potential then return end

    for _, reagent in ipairs(reagents) do
        local missing = math.max(
            0,
            potential * reagent.needed - reagent.owned
        )

        if missing > 0 then
            local button = reagent.slot.Button or reagent.slot
            local label = labels[button]

            if not label then
                local icon = button.Icon or button.icon or button
                -- An icon can belong to a child frame above the button's draw layers.
                local owner = icon.GetFrameLevel and icon or icon:GetParent()
                local overlay = CreateFrame("Frame", nil, owner)
                overlay:SetAllPoints(icon)
                overlay:SetFrameLevel(math.max(button:GetFrameLevel(), owner:GetFrameLevel()) + 5)
                overlay:EnableMouse(false)
                label = overlay:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
                label:SetPoint("BOTTOMLEFT", icon, "BOTTOMLEFT", 2, 2)
                label:SetTextColor(1, 0.65, 0.25)
                label:SetShadowColor(0, 0, 0, 1)
                label:SetShadowOffset(1, -1)
                labels[button] = label
            end

            label:SetText("[" .. missing .. "]")
            label:Show()
        end
    end
end

frame:SetScript("OnUpdate", function(_, delta)
    elapsed = elapsed + delta

    if elapsed >= 0.75 then
        elapsed = 0
        Update()
    end
end)
