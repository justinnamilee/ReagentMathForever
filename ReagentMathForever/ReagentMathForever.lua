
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
                            potential = math.min(
                                potential or count, count
                            )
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

        local slot = reagent.slot

        if not labels[slot] then
            local label = slot:CreateFontString(
                nil, "OVERLAY", "GameFontNormalSmall"
            )

            label:SetPoint("LEFT", slot, "RIGHT", 6, 0)
            label:SetTextColor(1, 0.65, 0.25)
            label:SetJustifyH("LEFT")

            labels[slot] = label
        end

        if missing > 0 then
            labels[slot]:SetText("Buy " .. missing)
            labels[slot]:Show()
        end
    end
end

frame:SetScript("OnUpdate", function(_, delta)
    elapsed = elapsed + delta

    if elapsed >= 0.25 then
        elapsed = 0
        Update()
    end
end)

SLASH_REAGENTMATH1 = "/rmdebug"

SlashCmdList.REAGENTMATH = function()
    local form = ProfessionsFrame.CraftingPage.SchematicForm

    for _, slot in ipairs({form.Reagents:GetChildren()}) do
        if slot:IsVisible() then
            print("ReagentMath: visible slot")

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
                    print("Text:", region:GetText())
                end
            end
        end
    end
end
