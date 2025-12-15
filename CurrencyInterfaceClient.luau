--[[
	@class CurrencyInterfaceClient
]]

local Players = game:GetService("Players")

local require = require(script.Parent.loader).load(script)

local ServiceBag = require("ServiceBag")
local Maid = require("Maid")
local Blend = require("Blend")

local RxPlayerDataUtils = require("RxPlayerDataUtils")
local GameUtils = require("GameUtils")

local InterfaceScreenProvider = require("InterfaceScreenProvider")

local CurrencyInterfaceClient = {}
CurrencyInterfaceClient.ServiceName = "CurrencyInterfaceClient"

export type CurrencyInterfaceClient = typeof(setmetatable(
	{} :: {
		_serviceBag: ServiceBag.ServiceBag,
		_maid: Maid.Maid,

		_screen: ScreenGui
	},
	{} :: typeof({ __index = CurrencyInterfaceClient })
))

function CurrencyInterfaceClient:Init(serviceBag: ServiceBag.ServiceBag)
	assert(not self._serviceBag, "Already initialized")
	self._serviceBag = assert(serviceBag, "No serviceBag")
	self._maid = Maid.new()

	self._screen = self._serviceBag:GetService(InterfaceScreenProvider):GetScreen("Currency")
end

function CurrencyInterfaceClient.Start(self: CurrencyInterfaceClient)
	self._maid:GiveTask(Blend.mount(self._screen, {
		Blend.New "Frame" {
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
                Text = Blend.Computed(
					Blend.Spring(
						RxPlayerDataUtils.observeKey(Players.LocalPlayer, "Economy", "Cash", 0),
					10),
					function(cash: number)
                    	return `${GameUtils.trimDecimalsWithComma(cash, 2)}`
                	end
				),
                TextColor3 = Color3.new(1, 1, 1),
                TextScaled = true,
                TextXAlignment = Enum.TextXAlignment.Left,

                Blend.New "UIStroke" {
                    Thickness = 2,
                }
            },
        }
	}))
end

function CurrencyInterfaceClient.Destroy(self: CurrencyInterfaceClient)
	self._maid:DoCleaning()
end

return CurrencyInterfaceClient
