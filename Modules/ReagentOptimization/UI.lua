---@class CraftSim
local CraftSim = select(2, ...)

local GGUI = CraftSim.GGUI
local GUTIL = CraftSim.GUTIL
local f = GUTIL:GetFormatter()
local L = CraftSim.LOCAL:GetLocalizer()

---@class CraftSim.REAGENT_OPTIMIZATION.UI : CraftSim.Module.UI
---@field module CraftSim.REAGENT_OPTIMIZATION
---@field recipeData CraftSim.RecipeData?
---@field Update fun(self: CraftSim.REAGENT_OPTIMIZATION.UI, recipeData: CraftSim.RecipeData)
---@field UpdateReagentDisplay fun(self: CraftSim.REAGENT_OPTIMIZATION.UI, recipeData: CraftSim.RecipeData)
CraftSim.REAGENT_OPTIMIZATION.UI = {}

---@type CraftSim.RecipeData?
CraftSim.REAGENT_OPTIMIZATION.UI.recipeData = nil

function CraftSim.REAGENT_OPTIMIZATION.UI:Init()
    local sizeX = 310
    local sizeY = 380
    local offsetX = -5
    local offsetY = -125

    local frameLevel = CraftSim.UTIL:NextFrameLevel()
    local onClose, onMinimize, onMaximize = CraftSim.MODULES:GetModuleFrameStateCallbacks(self.module)

    local frame = GGUI.Frame({
        parent = ProfessionsFrame,
        anchorParent = ProfessionsFrame,
        sizeX = sizeX,
        sizeY = sizeY,
        frameID = CraftSim.CONST.FRAMES.REAGENT_OPTIMIZATION,
        title = CraftSim.LOCAL:GetText("REAGENT_OPTIMIZATION_TITLE"),
        collapseable = true,
        closeable = true,
        moveable = true,
        anchorA = "BOTTOMLEFT",
        anchorB = "BOTTOMRIGHT",
        offsetX = offsetX,
        offsetY = offsetY,
        backdropOptions = CraftSim.CONST.DEFAULT_BACKDROP_OPTIONS,
        onCloseCallback = onClose,
        onCollapseCallback = onMinimize,
        onCollapseOpenCallback = onMaximize,
        frameTable = CraftSim.INIT.FRAMES,
        frameConfigTable = CraftSim.DB.OPTIONS:Get("GGUI_CONFIG"),
        frameStrata = CraftSim.CONST.MODULES_FRAME_STRATA,
        raiseOnInteraction = true,
        frameLevel = frameLevel
    })
    self.module.frame = frame

    local function createContent(frame)
        frame.content.maxQualityDropdown = CreateFrame("DropdownButton", nil, frame.content,
            "WowStyle1DropdownTemplate")
        frame.content.maxQualityDropdown:SetPoint("TOP", frame.content, "TOP", 15, -30)
        frame.content.maxQualityDropdown:SetSize(65, 25)

        frame.content.highestProfitCheckbox = GGUI.Checkbox {
            parent = frame.content, anchorParent = frame.content.maxQualityDropdown,
            anchorA = "LEFT", anchorB = "RIGHT", offsetX = 5, offsetY = 0,
            initialValue = CraftSim.DB.OPTIONS:Get("REAGENT_OPTIMIZATION_TOP_PROFIT_ENABLED"),
            labelOptions = {
                text = "Top Profit"
            },
            tooltip = "If enabled, all qualities up to the max quality will be optimized, and the one with the highest profit will be shown",
            clickCallback = function(_, checked)
                CraftSim.DB.OPTIONS:Save("REAGENT_OPTIMIZATION_TOP_PROFIT_ENABLED", checked)
                CraftSim.REAGENT_OPTIMIZATION:Update()
            end
        }

        frame.content.maxQualityLabel = GGUI.Text {
            parent = frame.content, anchorPoints = { { anchorParent = frame.content.maxQualityDropdown, anchorA = "RIGHT", anchorB = "LEFT", offsetX = -5, offsetY = 0 } },
            text = CraftSim.LOCAL:GetText("REAGENTS_MAXIMUM_QUALITY"),
            justifyOptions = { type = "H", align = "LEFT" },
        }

        frame.content.qualityText = GGUI.Text {
            parent = frame.content, anchorParent = frame.content.maxQualityLabel.frame, anchorA = "TOPLEFT", anchorB = "BOTTOMLEFT", offsetY = -10,
            justifyOptions = { type = "H", align = "LEFT" },
            text = CraftSim.LOCAL:GetText("REAGENTS_REACHABLE_QUALITY")
        }

        frame.content.qualityIcon = GGUI.QualityIcon({
            parent = frame.content,
            anchorParent = frame.content.qualityText.frame,
            anchorA = "LEFT",
            anchorB = "RIGHT",
            offsetX = 18,
            sizeX = 25,
            sizeY = 25,
        })

        frame.content.averageProfitLabel = GGUI.Text {
            parent = frame.content,
            anchorParent = frame.content.qualityText.frame,
            anchorA = "TOPRIGHT", anchorB = "BOTTOMRIGHT", offsetY = -10,
            justifyOptions = { type = "H", align = "RIGHT" },
            text = CraftSim.LOCAL:GetText("REAGENTS_AVERAGE_PROFIT_LABEL"),
            tooltipOptions = {
                anchor = "ANCHOR_CURSOR_RIGHT",
                text = CraftSim.LOCAL:GetText("REAGENTS_AVERAGE_PROFIT_TOOLTIP"),
            },
        }

        frame.content.averageProfitValue = GGUI.Text {
            parent = frame.content,
            anchorPoints = {
                { anchorParent = frame.content.averageProfitLabel.frame, anchorA = "LEFT", anchorB = "RIGHT", offsetX = 5 },
            },
            justifyOptions = { type = "H", align = "LEFT" },
        }

        frame.content.concentrationCostLabel = GGUI.Text {
            parent = frame.content,
            anchorParent = frame.content.averageProfitLabel.frame,
            anchorA = "TOPRIGHT", anchorB = "BOTTOMRIGHT", offsetY = -10,
            justifyOptions = { type = "H", align = "RIGHT" },
            text = CraftSim.LOCAL:GetText("REAGENTS_CONCENTRATION_LABEL"),
        }

        frame.content.concentrationCostValue = GGUI.Text {
            parent = frame.content,
            anchorPoints = {
                { anchorParent = frame.content.concentrationCostLabel.frame, anchorA = "LEFT", anchorB = "RIGHT", offsetX = 5 },
            },
            justifyOptions = { type = "H", align = "LEFT" },
        }

        frame.content.concentrationValueLabel = GGUI.Text {
            parent = frame.content,
            anchorParent = frame.content.concentrationCostLabel.frame,
            anchorA = "TOPRIGHT", anchorB = "BOTTOMRIGHT", offsetY = -10,
            justifyOptions = { type = "H", align = "RIGHT" },
            text = "Con. Value: ",
        }

        frame.content.concentrationValueValue = GGUI.Text {
            parent = frame.content,
            anchorPoints = {
                { anchorParent = frame.content.concentrationValueLabel.frame, anchorA = "LEFT", anchorB = "RIGHT", offsetX = 5 },
            },
            justifyOptions = { type = "H", align = "LEFT" },
            text = CraftSim.UTIL:FormatMoney(0, true)
        }

        frame.content.allocateButton = GGUI.Button({
            parent = frame.content,
            anchorParent = frame.content.qualityIcon.frame,
            anchorA = "LEFT",
            anchorB = "RIGHT",
            offsetX = 20,
            label = CraftSim.LOCAL:GetText("REAGENTS_ASSIGN"),
            sizeX = 15,
            sizeY = 20,
            adjustWidth = true,
            clickCallback = function()
                CraftSim.SIMULATION_MODE:AllocateReagents(CraftSim.REAGENT_OPTIMIZATION.UI.recipeData)
            end
        })

        local advancedOptimizationButtonLabel = CraftSim.LOCAL:GetText("ADVANCED_OPTIMIZATION_BUTTON")

        frame.content.advancedOptimizationButton = GGUI.Button({
            parent = frame.content,
            anchorParent = frame.content,
            anchorA = "TOP",
            anchorB = "TOP",
            offsetX = 0,
            offsetY = -145,
            label = advancedOptimizationButtonLabel,
            initialStatusID = "ENABLED",
            sizeX = 70,
            sizeY = 20,
            clickCallback = function()
                local reagentOptimizationFrame = CraftSim.REAGENT_OPTIMIZATION.UI.module.frame
                if reagentOptimizationFrame then
                    local optimizeFinishingReagents = CraftSim.DB.OPTIONS:Get(
                        "REAGENT_OPTIMIZATION_OPTIMIZE_FINISHING_REAGENTS")
                    local optimizeConcentration = CraftSim.DB.OPTIONS:Get(
                        "REAGENT_OPTIMIZATION_OPTIMIZE_CONCENTRATION_VALUE")
                    local finishingAlgorithm = CraftSim.DB.OPTIONS:Get(
                        "REAGENT_OPTIMIZATION_FINISHING_REAGENTS_ALGORITHM") or "SIMPLE"
                    local usePermutation = optimizeFinishingReagents and finishingAlgorithm == "PERMUTATION"
                    local advancedOptimizationButton = reagentOptimizationFrame.content
                        .advancedOptimizationButton --[[@as GGUI.Button]]
                    advancedOptimizationButton:SetEnabled(false)

                    local function finalizeOptimization()
                        -- Display the mutated snapshot. Calling module Update() would copy the
                        -- live schematic again and discard finishing/concentration results.
                        if CraftSim.REAGENT_OPTIMIZATION.UI.recipeData then
                            CraftSim.REAGENT_OPTIMIZATION.UI:Update(CraftSim.REAGENT_OPTIMIZATION.UI.recipeData)
                        end
                        advancedOptimizationButton:SetEnabled(false) -- keep disabled until next recipe update
                        advancedOptimizationButton:SetText("Optimized")
                    end

                    if usePermutation then
                        local maxOptimizationQualities = CraftSim.DB.OPTIONS:Get(
                            "REAGENT_OPTIMIZATION_RECIPE_MAX_OPTIMIZATION_QUALITY") or {}
                        local liveRecipeData = CraftSim.REAGENT_OPTIMIZATION.recipeData
                        local maxQuality = (liveRecipeData and maxOptimizationQualities[liveRecipeData.recipeID])
                            or (CraftSim.REAGENT_OPTIMIZATION.UI.recipeData and CraftSim.REAGENT_OPTIMIZATION.UI.recipeData.maxQuality)
                        -- Permutation mode: all sub-optimisations run per-combination inside the method.
                        CraftSim.REAGENT_OPTIMIZATION.UI.recipeData:OptimizeFinishingReagentsPermutation {
                            includeLocked = CraftSim.DB.OPTIONS:Get(
                                "REAGENT_OPTIMIZATION_OPTIMIZE_LOCKED_FINISHING_REAGENTS"),
                            includeSoulbound = CraftSim.DB.OPTIONS:Get(
                                "REAGENT_OPTIMIZATION_OPTIMIZE_SOULBOUND_FINISHING_REAGENTS"),
                            onlyHighestQualitySoulbound = CraftSim.DB.OPTIONS:Get(
                                "REAGENT_OPTIMIZATION_ONLY_HIGHEST_QUALITY_SOULBOUND_FINISHING_REAGENTS"),
                            optimizeReagentOptions = {
                                maxQuality = maxQuality,
                                highestProfit = CraftSim.DB.OPTIONS:Get("REAGENT_OPTIMIZATION_TOP_PROFIT_ENABLED"),
                            },
                            optimizeConcentration = optimizeConcentration,
                            progressUpdateCallback = function(progress)
                                advancedOptimizationButton:SetText(string.format("Optimizing - %.2f%%", progress))
                            end,
                            finally = finalizeOptimization,
                        }
                    elseif optimizeConcentration then
                        CraftSim.REAGENT_OPTIMIZATION.UI.recipeData:OptimizeConcentration({
                            finally = function()
                                if optimizeFinishingReagents then
                                    CraftSim.REAGENT_OPTIMIZATION.UI.recipeData:OptimizeFinishingReagents {
                                        finally = finalizeOptimization,
                                        progressUpdateCallback = function(progress)
                                            advancedOptimizationButton:SetText(string.format("Optimizing - %.2f%%",
                                                progress))
                                        end,
                                        includeLocked = CraftSim.DB.OPTIONS:Get(
                                            "REAGENT_OPTIMIZATION_OPTIMIZE_LOCKED_FINISHING_REAGENTS"),
                                        includeSoulbound = CraftSim.DB.OPTIONS:Get(
                                            "REAGENT_OPTIMIZATION_OPTIMIZE_SOULBOUND_FINISHING_REAGENTS"),
                                        onlyHighestQualitySoulbound = CraftSim.DB.OPTIONS:Get(
                                            "REAGENT_OPTIMIZATION_ONLY_HIGHEST_QUALITY_SOULBOUND_FINISHING_REAGENTS"),
                                    }
                                else
                                    finalizeOptimization()
                                end
                            end,
                            progressUpdateCallback = function(progress)
                                advancedOptimizationButton:SetText(string.format("Optimizing - %.2f%%", progress))
                            end
                        })
                    else
                        if optimizeFinishingReagents then
                            CraftSim.REAGENT_OPTIMIZATION.UI.recipeData:OptimizeFinishingReagents {
                                finally = finalizeOptimization,
                                progressUpdateCallback = function(progress)
                                    advancedOptimizationButton:SetText(string.format("Optimizing - %.2f%%", progress))
                                end,
                                includeLocked = CraftSim.DB.OPTIONS:Get(
                                    "REAGENT_OPTIMIZATION_OPTIMIZE_LOCKED_FINISHING_REAGENTS"),
                                includeSoulbound = CraftSim.DB.OPTIONS:Get(
                                    "REAGENT_OPTIMIZATION_OPTIMIZE_SOULBOUND_FINISHING_REAGENTS"),
                                onlyHighestQualitySoulbound = CraftSim.DB.OPTIONS:Get(
                                    "REAGENT_OPTIMIZATION_ONLY_HIGHEST_QUALITY_SOULBOUND_FINISHING_REAGENTS"),
                            }
                        else
                            finalizeOptimization()
                        end
                    end
                end
            end,
            tooltipOptions = {
                anchor = "ANCHOR_CURSOR_RIGHT",
                text = CraftSim.LOCAL:GetText("REAGENTS_OPTIMIZE_TOOLTIP"),
            }
        })

        frame.content.advancedOptimizationButton:SetStatusList {
            {
                statusID = "ENABLED",
                enabled = true,
                label = advancedOptimizationButtonLabel,
                sizeX = 15,
                adjustWidth = true
            }
        }

        frame.content.advancedOptimizationOptions = CraftSim.WIDGETS.OptionsButton {
            parent = frame.content,
            anchorPoints = { { anchorParent = frame.content.advancedOptimizationButton.frame, anchorA = "LEFT", anchorB = "RIGHT", offsetX = 5 } },
            menuUtilCallback = function(ownerRegion, rootDescription)
                local concentrationCB = rootDescription:CreateCheckbox(
                    "Optimize " .. f.gold("Concentration Value"),
                    function()
                        return CraftSim.DB.OPTIONS:Get("REAGENT_OPTIMIZATION_OPTIMIZE_CONCENTRATION_VALUE")
                    end, function()
                        local value = CraftSim.DB.OPTIONS:Get("REAGENT_OPTIMIZATION_OPTIMIZE_CONCENTRATION_VALUE")
                        CraftSim.DB.OPTIONS:Save("REAGENT_OPTIMIZATION_OPTIMIZE_CONCENTRATION_VALUE", not value)
                        CraftSim.REAGENT_OPTIMIZATION:Update()
                    end)

                concentrationCB:SetTooltip(function(tooltip, elementDescription)
                    GameTooltip_AddInstructionLine(tooltip,
                        "Optimize Profit " .. f.l("per Point") .. " of " .. f.gold("Concentration"));
                end);

                local finishingReagentsCB = rootDescription:CreateCheckbox(
                    "Optimize " .. f.bb("Finishing Reagents"),
                    function()
                        return CraftSim.DB.OPTIONS:Get("REAGENT_OPTIMIZATION_OPTIMIZE_FINISHING_REAGENTS")
                    end, function()
                        local value = CraftSim.DB.OPTIONS:Get("REAGENT_OPTIMIZATION_OPTIMIZE_FINISHING_REAGENTS")
                        CraftSim.DB.OPTIONS:Save("REAGENT_OPTIMIZATION_OPTIMIZE_FINISHING_REAGENTS", not value)
                        CraftSim.REAGENT_OPTIMIZATION:Update()
                    end)

                finishingReagentsCB:SetTooltip(function(tooltip, elementDescription)
                    GameTooltip_AddInstructionLine(tooltip,
                        "Optimize most profitable finishing reagents");
                end);

                local FA = CraftSim.WIDGETS.OptimizationOptions.FINISHING_REAGENTS_ALGORITHM
                local finishingAlgorithmButton = rootDescription:CreateButton(
                    L("OPTIMIZATION_OPTIONS_FINISHING_REAGENTS_ALGORITHM"))

                local simpleRadio = finishingAlgorithmButton:CreateRadio(
                    L("OPTIMIZATION_OPTIONS_FINISHING_REAGENTS_SIMPLE"),
                    function()
                        local algo = CraftSim.DB.OPTIONS:Get("REAGENT_OPTIMIZATION_FINISHING_REAGENTS_ALGORITHM") or
                            FA.SIMPLE
                        return algo ~= FA.PERMUTATION
                    end,
                    function()
                        CraftSim.DB.OPTIONS:Save(
                            "REAGENT_OPTIMIZATION_FINISHING_REAGENTS_ALGORITHM", FA.SIMPLE)
                        CraftSim.REAGENT_OPTIMIZATION:Update()
                    end)
                simpleRadio:SetTooltip(function(tooltip, _)
                    GameTooltip_AddInstructionLine(tooltip, L("OPTIMIZATION_OPTIONS_FINISHING_REAGENTS_SIMPLE_TOOLTIP"))
                end)

                local permutationRadio = finishingAlgorithmButton:CreateRadio(
                    L("OPTIMIZATION_OPTIONS_FINISHING_REAGENTS_PERMUTATION"),
                    function()
                        local algo = CraftSim.DB.OPTIONS:Get("REAGENT_OPTIMIZATION_FINISHING_REAGENTS_ALGORITHM") or
                            FA.SIMPLE
                        return algo == FA.PERMUTATION
                    end,
                    function()
                        CraftSim.DB.OPTIONS:Save("REAGENT_OPTIMIZATION_FINISHING_REAGENTS_ALGORITHM",
                            FA.PERMUTATION)
                        CraftSim.REAGENT_OPTIMIZATION:Update()
                    end)
                permutationRadio:SetTooltip(function(tooltip, _)
                    GameTooltip_AddInstructionLine(tooltip,
                        L("OPTIMIZATION_OPTIONS_FINISHING_REAGENTS_PERMUTATION_TOOLTIP"))
                end)

                local finishingReagentsSoulboundCB = finishingAlgorithmButton:CreateCheckbox(
                    "Include " .. f.e("Soulbound") .. f.bb(" Finishing Reagents"),
                    function()
                        return CraftSim.DB.OPTIONS:Get("REAGENT_OPTIMIZATION_OPTIMIZE_SOULBOUND_FINISHING_REAGENTS")
                    end, function()
                        local value = CraftSim.DB.OPTIONS:Get(
                            "REAGENT_OPTIMIZATION_OPTIMIZE_SOULBOUND_FINISHING_REAGENTS")
                        CraftSim.DB.OPTIONS:Save("REAGENT_OPTIMIZATION_OPTIMIZE_SOULBOUND_FINISHING_REAGENTS",
                            not value)
                        CraftSim.REAGENT_OPTIMIZATION:Update()
                    end)

                finishingReagentsSoulboundCB:SetTooltip(function(tooltip, elementDescription)
                    GameTooltip_AddInstructionLine(tooltip,
                        "Suggest the usage of soulbound finishing reagents if profitable")
                end)

                local onlyHighestQualitySoulboundCB = finishingAlgorithmButton:CreateCheckbox(
                    L("OPTIMIZATION_OPTIONS_ONLY_HIGHEST_QUALITY_SOULBOUND_FINISHING_REAGENTS"),
                    function()
                        return CraftSim.DB.OPTIONS:Get(
                            "REAGENT_OPTIMIZATION_ONLY_HIGHEST_QUALITY_SOULBOUND_FINISHING_REAGENTS")
                    end, function()
                        local value = CraftSim.DB.OPTIONS:Get(
                            "REAGENT_OPTIMIZATION_ONLY_HIGHEST_QUALITY_SOULBOUND_FINISHING_REAGENTS")
                        CraftSim.DB.OPTIONS:Save(
                            "REAGENT_OPTIMIZATION_ONLY_HIGHEST_QUALITY_SOULBOUND_FINISHING_REAGENTS",
                            not value)
                        CraftSim.REAGENT_OPTIMIZATION:Update()
                    end)

                onlyHighestQualitySoulboundCB:SetTooltip(function(tooltip, elementDescription)
                    GameTooltip_AddInstructionLine(tooltip,
                        L("OPTIMIZATION_OPTIONS_ONLY_HIGHEST_QUALITY_SOULBOUND_FINISHING_REAGENTS_TOOLTIP"))
                end)

                local finishingReagentsLockedSlotsCB = rootDescription:CreateCheckbox(
                    "Include " .. f.r("Locked ") .. f.bb("Finishing Slots"),
                    function()
                        return CraftSim.DB.OPTIONS:Get("REAGENT_OPTIMIZATION_OPTIMIZE_LOCKED_FINISHING_REAGENTS")
                    end, function()
                        local value = CraftSim.DB.OPTIONS:Get(
                            "REAGENT_OPTIMIZATION_OPTIMIZE_LOCKED_FINISHING_REAGENTS")
                        CraftSim.DB.OPTIONS:Save("REAGENT_OPTIMIZATION_OPTIMIZE_LOCKED_FINISHING_REAGENTS",
                            not value)
                        CraftSim.REAGENT_OPTIMIZATION:Update()
                    end)

                finishingReagentsLockedSlotsCB:SetTooltip(function(tooltip, elementDescription)
                    GameTooltip_AddInstructionLine(tooltip,
                        "Optimize Finishing Reagent Slots you do not have unlocked yet");
                end);
            end,
        }

        local reagentListQualityIconHeaderSize = 25
        local reagentListQualityIconOffsetY = -3
        local reagentListQualityColumnWidth = 60

        frame.content.reagentList = GGUI.FrameList {
            parent = frame.content,
            anchorPoints = { { anchorParent = frame.content, offsetY = -190, anchorA = "TOP", anchorB = "TOP", offsetX = -13 } },
            sizeY = 150, hideScrollbar = true,
            columnOptions = {
                {
                    width = 50, -- reagentIcon
                },
                {
                    label = GUTIL:GetQualityIconString(1, reagentListQualityIconHeaderSize, reagentListQualityIconHeaderSize, 0, reagentListQualityIconOffsetY),
                    width = reagentListQualityColumnWidth, -- q1
                    justifyOptions = { type = "H", align = "CENTER" },
                },
                {
                    label = GUTIL:GetQualityIconString(2, reagentListQualityIconHeaderSize, reagentListQualityIconHeaderSize, 0, reagentListQualityIconOffsetY),
                    width = reagentListQualityColumnWidth, -- q2
                    justifyOptions = { type = "H", align = "CENTER" },
                },
                {
                    label = GUTIL:GetQualityIconString(3, reagentListQualityIconHeaderSize, reagentListQualityIconHeaderSize, 0, reagentListQualityIconOffsetY),
                    width = reagentListQualityColumnWidth, -- q3
                    justifyOptions = { type = "H", align = "CENTER" },
                },
            },
            rowConstructor = function(columns)
                local iconColumn = columns[1]
                local q1Column = columns[2]
                local q2Column = columns[3]
                local q3Column = columns[4]

                iconColumn.text = GGUI.Text {
                    parent = iconColumn, anchorParent = iconColumn,
                }
                q1Column.text = GGUI.Text {
                    parent = q1Column, anchorParent = q1Column,
                }
                q2Column.text = GGUI.Text {
                    parent = q2Column, anchorParent = q2Column,
                }
                q3Column.text = GGUI.Text {
                    parent = q3Column, anchorParent = q3Column,
                }

                for _, qColumn in ipairs({ q1Column, q2Column, q3Column }) do
                    qColumn:EnableMouse(true)
                    ---@type ItemMixin?
                    qColumn.item = nil
                    GGUI:SetTooltipsByTooltipOptions(qColumn, qColumn)

                    qColumn:SetScript("OnMouseDown", function()
                        if IsShiftKeyDown() and qColumn.item then
                            qColumn.item:ContinueOnItemLoad(function()
                                ChatEdit_InsertLink(qColumn.item:GetItemLink())
                            end)
                        end
                    end)
                end
            end
        }

        frame.content.reagentListSimplified = GGUI.FrameList {
            parent = frame.content,
            anchorPoints = { { anchorParent = frame.content, offsetY = -190, anchorA = "TOP", anchorB = "TOP", offsetX = -20 } },
            sizeY = 150, hideScrollbar = true,
            columnOptions = {
                {
                    width = 50, -- reagentIcon
                },
                {
                    label = GUTIL:GetQualityIconStringSimplified(1, reagentListQualityIconHeaderSize, reagentListQualityIconHeaderSize, 0, reagentListQualityIconOffsetY),
                    width = reagentListQualityColumnWidth, -- q1
                    justifyOptions = { type = "H", align = "CENTER" },
                },
                {
                    label = GUTIL:GetQualityIconStringSimplified(2, reagentListQualityIconHeaderSize, reagentListQualityIconHeaderSize, 0, reagentListQualityIconOffsetY),
                    width = reagentListQualityColumnWidth, -- q2
                    justifyOptions = { type = "H", align = "CENTER" },
                }
            },
            rowConstructor = function(columns)
                local iconColumn = columns[1]
                local q1Column = columns[2]
                local q2Column = columns[3]

                iconColumn.text = GGUI.Text {
                    parent = iconColumn, anchorParent = iconColumn,
                }
                q1Column.text = GGUI.Text {
                    parent = q1Column, anchorParent = q1Column,
                }
                q2Column.text = GGUI.Text {
                    parent = q2Column, anchorParent = q2Column,
                }

                for _, qColumn in ipairs({ q1Column, q2Column }) do
                    qColumn:EnableMouse(true)
                    ---@type ItemMixin?
                    qColumn.item = nil
                    GGUI:SetTooltipsByTooltipOptions(qColumn, qColumn)

                    qColumn:SetScript("OnMouseDown", function()
                        if IsShiftKeyDown() and qColumn.item then
                            qColumn.item:ContinueOnItemLoad(function()
                                ChatEdit_InsertLink(qColumn.item:GetItemLink())
                            end)
                        end
                    end)
                end
            end
        }

        frame.content.infoIcon = GGUI.HelpIcon {
            parent = frame.content,
            anchorParent = frame.content,
            anchorA = "BOTTOMRIGHT", anchorB = "TOPLEFT", offsetX = 45, offsetY = -5,
            text = CraftSim.LOCAL:GetText("REAGENTS_OPTIMIZE_INFO")
        }

        frame.content.sameAllocationText = GGUI.Text {
            parent = frame.content, anchorPoints = { { anchorParent = frame.content } },
            text = f.g(CraftSim.LOCAL:GetText("REAGENTS_OPTIMIZE_BEST_ASSIGNED")), hide = true,
        }

        local finishingReagentIconsOffsetX = 20
        local finishingReagentIconsOffsetY = 10
        local finishingReagentIconsSize = 30

        frame.content.finishingReagentSlots = {
            GGUI.Icon {
                parent = frame.content, anchorParent = frame.content,
                anchorA = "BOTTOMLEFT", anchorB = "BOTTOMLEFT", offsetX = finishingReagentIconsOffsetX, offsetY = finishingReagentIconsOffsetY,
                sizeX = finishingReagentIconsSize, sizeY = finishingReagentIconsSize, qualityIconScale = 1.2,
                texturePath = CraftSim.CONST.ATLAS_TEXTURES.TRADESKILL_ICON_ADD,
            },
            GGUI.Icon {
                parent = frame.content, anchorParent = frame.content, offsetY = finishingReagentIconsOffsetY,
                anchorA = "BOTTOMLEFT", anchorB = "BOTTOMLEFT", offsetX = finishingReagentIconsOffsetX + finishingReagentIconsSize + 5,
                sizeX = finishingReagentIconsSize, sizeY = finishingReagentIconsSize, qualityIconScale = 1.2,
                texturePath = CraftSim.CONST.ATLAS_TEXTURES.TRADESKILL_ICON_ADD,
            }
        }

        frame:Hide()
    end

    createContent(frame)
end

---@param recipeData CraftSim.RecipeData
function CraftSim.REAGENT_OPTIMIZATION.UI:Update(recipeData)
    self:UpdateReagentDisplay(recipeData)
end

---@param recipeData CraftSim.RecipeData
function CraftSim.REAGENT_OPTIMIZATION.UI:UpdateReagentDisplay(recipeData)
    local reagentOptimizationFrame = self.module.frame

    if not reagentOptimizationFrame then return end

    CraftSim.REAGENT_OPTIMIZATION.UI.recipeData = recipeData
    local advancedOptimizationButton = reagentOptimizationFrame.content
        .advancedOptimizationButton --[[@as GGUI.Button]]
    advancedOptimizationButton:SetStatus("ENABLED")

    local maxQualityDropdown = reagentOptimizationFrame.content.maxQualityDropdown
    local finishingSlots = reagentOptimizationFrame.content.finishingReagentSlots

    for _, slot in ipairs(finishingSlots) do
        slot:Hide()
    end

    maxQualityDropdown:SetShown(recipeData.supportsQualities)
    reagentOptimizationFrame.content.maxQualityLabel:SetVisible(recipeData.supportsQualities)
    reagentOptimizationFrame.content.qualityText:SetVisible(recipeData.supportsQualities)
    reagentOptimizationFrame.content.qualityIcon:SetVisible(recipeData.supportsQualities)

    reagentOptimizationFrame.content.averageProfitValue:SetText(CraftSim.UTIL:FormatMoney(recipeData.averageProfitCached,
        true,
        recipeData.priceData.craftingCosts))

    reagentOptimizationFrame.content.concentrationCostValue:SetText(f.gold(recipeData.concentrationCost))
    reagentOptimizationFrame.content.concentrationValueValue:SetText(CraftSim.UTIL:FormatMoney(
        recipeData:GetConcentrationValue(), true))

    if recipeData.supportsQualities then
        local recipeMaxQualities = CraftSim.DB.OPTIONS:Get("REAGENT_OPTIMIZATION_RECIPE_MAX_OPTIMIZATION_QUALITY")
        -- init dropdown
        ---@type GGUI.DropdownData[]
        local dropdownData = {}

        local qualityIconSize = 25

        for i = 1, recipeData.maxQuality do
            local qualityIconLabel
            if recipeData:HasSimplifiedQualityResult() then
                qualityIconLabel = GUTIL:GetQualityIconStringSimplified(i, qualityIconSize, qualityIconSize, 0, -2)
            else
                qualityIconLabel = GUTIL:GetQualityIconString(i, qualityIconSize, qualityIconSize, 0, -2)
            end
            ---@type GGUI.DropdownData
            local dropdownDataElement = {
                label = qualityIconLabel,
                value = i,
            }
            tinsert(dropdownData, dropdownDataElement)
        end

        local initialValue = recipeMaxQualities[recipeData.recipeID] or recipeData.maxQuality
        local initialQualityIconLabel
        if recipeData:HasSimplifiedQualityResult() then
            initialQualityIconLabel = GUTIL:GetQualityIconStringSimplified(initialValue, qualityIconSize, qualityIconSize,
                0, -2)
        else
            initialQualityIconLabel = GUTIL:GetQualityIconString(initialValue, qualityIconSize, qualityIconSize, 0, -2)
        end
        maxQualityDropdown.selectedValue = initialValue
        maxQualityDropdown:SetDefaultText(initialQualityIconLabel)
        maxQualityDropdown:SetupMenu(function(dropdown, rootDescription)
            for _, entry in ipairs(dropdownData) do
                rootDescription:CreateRadio(entry.label, function()
                    return dropdown.selectedValue == entry.value
                end, function()
                    dropdown.selectedValue = entry.value
                    dropdown:SetDefaultText(entry.label)
                    local maxOptimizationQualities = CraftSim.DB.OPTIONS:Get(
                        "REAGENT_OPTIMIZATION_RECIPE_MAX_OPTIMIZATION_QUALITY")
                    local currentRecipeID = CraftSim.INIT.initialRecipeID

                    if currentRecipeID then
                        maxOptimizationQualities[currentRecipeID] = entry.value
                    end

                    CraftSim.REAGENT_OPTIMIZATION:Update()
                end)
            end
        end)

        if recipeData:HasSimplifiedQualityResult() then
            reagentOptimizationFrame.content.qualityIcon:SetQualitySimplified(recipeData.resultData.expectedQuality)
        else
            reagentOptimizationFrame.content.qualityIcon:SetQuality(recipeData.resultData.expectedQuality)
        end
    end

    -- Compare the optimized snapshot against the live schematic allocation from the
    -- last CRAFTSIM_RECIPE_DATA_UPDATED payload, not MODULES.recipeData (often stale or nil).
    local liveRecipeData = CraftSim.REAGENT_OPTIMIZATION.recipeData or CraftSim.MODULES.recipeData
    local isSameAllocation = false
    if liveRecipeData and liveRecipeData.reagentData then
        isSameAllocation = recipeData.reagentData:EqualsQualityReagents(
            GUTIL:Filter(liveRecipeData.reagentData.requiredReagents, function(reagent)
                return reagent.hasQuality
            end))
    end

    local equalsFinishingAllocation = true
    for i, _ in ipairs(recipeData.reagentData.finishingReagentSlots) do
        local slotA = recipeData.reagentData.finishingReagentSlots[i]
        local slotB = liveRecipeData and liveRecipeData.reagentData and
            liveRecipeData.reagentData.finishingReagentSlots[i]
        local itemIDA, itemIDB
        if slotA and slotA.activeReagent then
            if slotA.activeReagent:IsCurrency() then
                itemIDA = slotA.activeReagent.currencyID
            else
                itemIDA = slotA.activeReagent.item:GetItemID()
            end
        end
        if slotB and slotB.activeReagent then
            if slotB.activeReagent:IsCurrency() then
                itemIDB = slotB.activeReagent.currencyID
            else
                itemIDB = slotB.activeReagent.item:GetItemID()
            end
        end
        equalsFinishingAllocation = equalsFinishingAllocation and
            (itemIDA == itemIDB)
    end

    isSameAllocation = isSameAllocation and equalsFinishingAllocation

    reagentOptimizationFrame.content.allocateButton:SetVisible(CraftSim.SIMULATION_MODE.isActive and not isSameAllocation)

    local reagentListQ3 = reagentOptimizationFrame.content.reagentList --[[@as GGUI.FrameList]]
    local reagentListSimplified = reagentOptimizationFrame.content.reagentListSimplified --[[@as GGUI.FrameList]]
    reagentListQ3:Remove()
    reagentListSimplified:Remove()
    reagentListQ3:SetVisible(false)
    reagentListSimplified:SetVisible(false)
    local reagentList
    local isSimplified = recipeData:IsSimplifiedQualityRecipe()
    if isSimplified then
        reagentList = reagentListSimplified
    else
        reagentList = reagentListQ3
    end


    reagentOptimizationFrame.content.sameAllocationText:SetVisible(isSameAllocation)
    reagentOptimizationFrame.content.infoIcon:SetVisible(not isSameAllocation)
    reagentList:SetVisible(not isSameAllocation)

    if not isSameAllocation then
        for i, uiSlot in ipairs(finishingSlots) do
            local slot = recipeData.reagentData.finishingReagentSlots[i]
            if slot then
                if slot.activeReagent and slot.activeReagent:IsCurrency() then
                    local currencyInfo = C_CurrencyInfo.GetCurrencyInfo(slot.activeReagent.currencyID)
                    if currencyInfo then
                        uiSlot.frame:SetNormalTexture(currencyInfo.iconFileID)
                    end
                    if slot.activeReagent.qualityID and slot.activeReagent.qualityID > 0 then
                        uiSlot:SetQuality(slot.activeReagent.qualityID)
                    end
                else
                    uiSlot:SetItem(slot.activeReagent and slot.activeReagent.item:GetItemID())
                end
                uiSlot:Show()
            end
        end
    end

    if not isSameAllocation then
        for _, reagent in ipairs(recipeData.reagentData.requiredReagents) do
            if reagent.hasQuality then
                reagentList:Add(function(_, columns)
                    local iconColumn = columns[1]
                    local qualityColumns = isSimplified and { columns[2], columns[3] } or
                        { columns[2], columns[3], columns[4] }

                    iconColumn.text:SetText(GUTIL:IconToText(reagent.items[1].item:GetItemIcon(), 25, 25))

                    for i, reagentItem in ipairs(reagent.items) do
                        local qColumn = qualityColumns[i]
                        local allocationText = f.grey("-")
                        if reagentItem.quantity > 0 then
                            allocationText = f.white(reagentItem.quantity)
                        end
                        local text = qColumn.text --[[@as GGUI.Text]]
                        text:SetText(allocationText)
                        qColumn.item = reagentItem.item
                        ---@type GGUI.TooltipOptions
                        qColumn.tooltipOptions = {
                            anchor = "ANCHOR_RIGHT",
                            owner = qColumn,
                            itemID = reagentItem.item:GetItemID()
                        }
                    end
                end)
            end
        end
    end
    reagentList:UpdateDisplay()
end

function CraftSim.REAGENT_OPTIMIZATION.UI:VisibleByContext()
    if not CraftSim.DB.OPTIONS:IsModuleEnabled("MODULE_REAGENT_OPTIMIZATION") then
        return false
    end
    if not CraftSim.UTIL:GetSchematicFormByContext() then
        return false
    end
    local selectedTab = CraftSim.UTIL:GetSelectedProfessionTab()
    local isRecipeTab = selectedTab == CraftSim.CONST.PROFESSIONS_TAB.RECIPE
    return CraftSim.UTIL:IsWorkOrder() or isRecipeTab
end

function CraftSim.REAGENT_OPTIMIZATION.UI:RestoreFrameConfig()
    CraftSim.REAGENT_OPTIMIZATION.frame:RestoreSavedConfig(ProfessionsFrame)
end
