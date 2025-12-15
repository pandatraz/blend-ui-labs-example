--[[
	@class Currency.story
]]

local ServerScriptService = game:GetService("ServerScriptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local require = 
    require(ServerScriptService:FindFirstChild("LoaderUtils", true).Parent).bootstrapStory(script)

local Blend = require("Blend")
local Maid = require("Maid")

local GameUtils = require("GameUtils")

local UILabs = require(ReplicatedStorage.Packages["ui-labs"])
local CreateControlStates = UILabs.CreateControlStates
local UpdateControlStates = UILabs.UpdateControlStates

local controls = {
    Cash = 1000
}

return {
    controls = controls,
    render = function(props)
        local maid = Maid.new()

        local states = CreateControlStates(props.converted, props.controls, function(value)
            return Blend.State(value)
        end)

        maid:GiveTask(props.subscribe(function(values)
            UpdateControlStates(states, props.converted, values, function(state, value)
                state:SetValue(value)
            end)
        end))

        maid:GiveTask(Blend.mount(props.target, {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),

            Blend.New "UIPadding" {
                PaddingBottom = UDim.new(0, 8),
                PaddingLeft = UDim.new(0, 8),
                PaddingRight = UDim.new(0, 8),
                PaddingTop = UDim.new(0, 8),
            },
            Blend.New "TextLabel" {
                AnchorPoint = Vector2.new(0, 1),
                BackgroundTransparency = 1,
                Position = UDim2.fromScale(0, 1),
                Size = UDim2.fromScale(0.15, 0.1),
                FontFace = Font.fromName("ComicNeueAngular", Enum.FontWeight.Regular, Enum.FontStyle.Italic),
                Text = Blend.Computed(Blend.Spring(states.Cash, 10), function(cash: number)
                    return `${GameUtils.trimDecimalsWithComma(cash, 2)}`
                end),
                TextColor3 = Color3.new(1, 1, 1),
                TextScaled = true,
                TextXAlignment = Enum.TextXAlignment.Left,

                Blend.New "UIStroke" {
                    Thickness = 2,
                }
            },
        }))

        return function()
            maid:DoCleaning()
        end
    end
}