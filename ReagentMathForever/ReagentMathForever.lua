
local frame = CreateFrame("Frame")
local annotations = {}
local badges = {}
local elapsed = 0

local function ClearAnnotation(region, annotation)
    if region:GetText() == annotation.display then
        region:SetText(annotation.original)
    end
    annotations[region] = nil
end

local function ShowMissing(reagent, missing)
    local slot, region = reagent.slot, reagent.region
    local suffix = "[" .. missing .. "]"
    local display = reagent.text .. " |cffffa640" .. suffix .. "|r"

    -- Let the game's font and word wrapping place the suffix after the name.
    if region:GetText() ~= display then
        region:SetText(display)
    end
    annotations[region] = { original = reagent.text, display = display }

    if not region:IsTruncated() and region:GetStringHeight() <= slot:GetHeight() then
        return
    end

    -- A full text box has no spare line. Keep the native name and use the icon corner.
    ClearAnnotation(region, annotations[region])
    local badge = badges[slot]
    if not badge then
        badge = slot:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        badge:SetPoint("BOTTOMLEFT", slot, "BOTTOMLEFT", 2, 2)
        badge:SetTextColor(1, 0.65, 0.25)
        badges[slot] = badge
    end
    badge:SetText(suffix)
    badge:Show()
end

local function Update()
    for _, badge in pairs(badges) do
        badge:Hide()
    end

    local page = ProfessionsFrame
        and ProfessionsFrame.CraftingPage

    local form = page and page.SchematicForm
    local container = form and form.Reagents

    if not container or not container:IsVisible() then
        for region, annotation in pairs(annotations) do
            ClearAnnotation(region, annotation)
        end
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

                    local annotation = annotations[region]
                    if annotation and text == annotation.display then
                        text = annotation.original
                    end
                    local original = text

                    text = text:gsub("|c%x%x%x%x%x%x%x%x", "")
                    text = text:gsub("|r", "")

                    local owned, needed =
                        text:match("(%d+)%s*/%s*(%d+)")

                    owned = tonumber(owned)
                    needed = tonumber(needed)

                    if owned and needed and needed > 0 then
                        table.insert(reagents, {
                            slot = slot,
                            region = region,
                            text = original,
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

    local active = {}

    for _, reagent in ipairs(reagents) do
        local missing = math.max(
            0,
            (potential or 0) * reagent.needed - reagent.owned
        )

        if missing > 0 then
            ShowMissing(reagent, missing)
            active[reagent.region] = true
        end
    end

    for region, annotation in pairs(annotations) do
        if not active[region] then
            ClearAnnotation(region, annotation)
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
