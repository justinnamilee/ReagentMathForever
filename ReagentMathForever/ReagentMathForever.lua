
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
    if not form or not form:IsVisible() or not form.reagentSlotPool then
        return
    end

    local reagents = {}
    local potential

    for slot in form.reagentSlotPool:EnumerateActive() do
        if slot:IsVisible() and slot:GetParent() == form.Reagents then
            local text = slot.Name:GetText() or ""
            text = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
            local owned, needed = text:match("(%d+)%s*/%s*(%d+)")
            owned = tonumber(owned)
            needed = tonumber(needed)

            if owned and needed and needed > 0 then
                table.insert(reagents, { button = slot.Button, owned = owned, needed = needed })
                local count = math.floor(owned / needed)
                if count > 0 then
                    potential = math.max(potential or 0, count)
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
            local button = reagent.button
            local label = labels[button]

            if not label then
                -- Forever's input overlay covers the full reagent button.
                label = button.InputOverlay:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
                local font, size = label:GetFont()
                label:SetFont(font, size, "OUTLINE")
                label:SetPoint("BOTTOMLEFT", button.InputOverlay, "BOTTOMLEFT", 2, 2)
                label:SetTextColor(0.0, 0.95, 1.0);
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
