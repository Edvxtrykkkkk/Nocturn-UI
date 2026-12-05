-- Nocturn UI | Core ShortcutController Module
return function(Context: { [string]: any })
	local Services = Context.Services
	local Environment = Context.Environment
	local Theme = Context.Theme
	local Utilities = Context.Utilities

	local UserInputService = Services.UserInputService or Environment.GetService("UserInputService")
	local GuiService = Services.GuiService or Environment.GetService("GuiService")

	local playTween = Utilities.PlayTween
	local safeCall = Utilities.SafeCall
	local clearArray = Utilities.ClearArray

	local ShortcutController = {}
	ShortcutController.__index = ShortcutController

	function ShortcutController.new(config: { [string]: any })
		if type(config) ~= "table" or typeof(config.Target) ~= "Instance" then
			warn("[Nocturn] ShortcutController requires a valid Target")
			return nil
		end

		local self = setmetatable({}, ShortcutController)
		self._target = config.Target
		self._bounds = config.Bounds or config.Target
		self._key = config.Key or Enum.KeyCode.RightShift
		self._gesture = if config.Gesture == nil then true else config.Gesture
		self._tapWindow = config.TapWindow or 0.35
		self._startWindow = config.StartWindow or 0.25
		self._moveTolerance = config.MoveTolerance or 24
		self._onChanged = config.OnChanged
		self._onBeforeHide = config.OnBeforeHide
		self._destroyed = false
		self._connections = {}
		self._openState = true
		self._animating = false
		self._animToken = 0
		self._windowTween = nil :: Tween?
		self._openPos = UDim2.fromScale(0.5, 0.5)
		self._offscreenYOffset = (Theme.WindowHeight * 0.5) + 40

		local touches: { [InputObject]: { startPos: Vector2, currentPos: Vector2, ended: boolean } } = {}
		local touchOrder: { InputObject } = {}
		local gestureInvalid = false
		local firstStartTime = 0

		local function resetTouches()
			touches = {}
			touchOrder = {}
			gestureInvalid = false
			firstStartTime = 0
		end

		local function toScreenPos(pos: Vector3): Vector2
			local okInset, inset = pcall(function()
				return GuiService:GetGuiInset()
			end)
			if okInset and typeof(inset) == "Vector2" then
				return Vector2.new(pos.X + inset.X, pos.Y + inset.Y)
			end
			return Vector2.new(pos.X, pos.Y)
		end

		local function isOutsideBounds(pt: Vector2): boolean
			local bounds = self._bounds
			if not bounds then
				return true
			end
			local bPos = bounds.AbsolutePosition
			local bSize = bounds.AbsoluteSize
			return pt.X < bPos.X or pt.X > (bPos.X + bSize.X) or pt.Y < bPos.Y or pt.Y > (bPos.Y + bSize.Y)
		end

		if UserInputService then
			table.insert(self._connections, UserInputService.InputBegan:Connect(function(input: InputObject)
				if self._destroyed then
					return
				end
				if UserInputService.KeyboardEnabled and input.UserInputType == Enum.UserInputType.Keyboard then
					if UserInputService:GetFocusedTextBox() ~= nil then
						return
					end
					if input.KeyCode == self._key then
						self:Toggle()
					end
				end
			end))

			if UserInputService.TouchEnabled and self._gesture then
				table.insert(self._connections, UserInputService.TouchStarted:Connect(function(input: InputObject)
					if self._destroyed then
						return
					end
					local now = os.clock()
					local screenPos = toScreenPos(input.Position)
					if #touchOrder == 0 then
						gestureInvalid = false
						firstStartTime = now
					elseif #touchOrder == 1 then
						if (now - firstStartTime) > self._startWindow then
							gestureInvalid = true
						end
					else
						gestureInvalid = true
					end
					touches[input] = {
						startPos = screenPos,
						currentPos = screenPos,
						ended = false,
					}
					table.insert(touchOrder, input)
				end))

				table.insert(self._connections, UserInputService.TouchMoved:Connect(function(input: InputObject)
					if self._destroyed then
						return
					end
					local rec = touches[input]
					if not rec then
						return
					end
					local screenPos = toScreenPos(input.Position)
					rec.currentPos = screenPos
					if (screenPos - rec.startPos).Magnitude > self._moveTolerance then
						gestureInvalid = true
					end
				end))

				table.insert(self._connections, UserInputService.TouchEnded:Connect(function(input: InputObject)
					if self._destroyed then
						return
					end
					local rec = touches[input]
					if not rec then
						return
					end
					local now = os.clock()
					rec.ended = true
					rec.currentPos = toScreenPos(input.Position)
					if (rec.currentPos - rec.startPos).Magnitude > self._moveTolerance then
						gestureInvalid = true
					end

					local allEnded = true
					for _, item in ipairs(touchOrder) do
						local itemRec = touches[item]
						if itemRec and not itemRec.ended then
							allEnded = false
							break
						end
					end

					if allEnded then
						local valid = (not gestureInvalid) and (#touchOrder == 2) and ((now - firstStartTime) <= self._tapWindow)
						if valid then
							local first = touches[touchOrder[1]]
							local second = touches[touchOrder[2]]
							if first and second then
								if not self:IsVisible() then
									self:Show()
								else
									local bothOutside = isOutsideBounds(first.startPos)
										and isOutsideBounds(second.startPos)
										and isOutsideBounds(first.currentPos)
										and isOutsideBounds(second.currentPos)
									if bothOutside then
										self:Hide()
									end
								end
							end
						end
						resetTouches()
					end
				end))

				pcall(function()
					table.insert(self._connections, UserInputService.WindowFocusReleased:Connect(function()
						resetTouches()
					end))
				end)
			end
		end

		return self
	end

	function ShortcutController:_cancelWindowTween()
		if self._windowTween then
			pcall(function()
				self._windowTween:Cancel()
			end)
			self._windowTween = nil
		end
	end

	function ShortcutController:_getOffscreenPosition(): UDim2
		return UDim2.new(self._openPos.X.Scale, self._openPos.X.Offset, 1, self._offscreenYOffset)
	end

	function ShortcutController:SyncOpenPosition()
		if self._destroyed or not self._target then
			return
		end
		if self._openState and not self._animating and self._target.Visible then
			self._openPos = self._target.Position
		end
	end

	function ShortcutController:IsVisible(): boolean
		if self._destroyed or not self._target then
			return false
		end
		return self._openState
	end

	function ShortcutController:SetVisible(visible: boolean)
		if self._destroyed or not self._target then
			return
		end
		if type(visible) ~= "boolean" then
			warn("[Nocturn] ShortcutController:SetVisible expects a boolean")
			return
		end
		if visible then
			self:Show()
		else
			self:Hide()
		end
	end

	function ShortcutController:Show(forceFromBottom: boolean?)
		if self._destroyed or not self._target then
			return
		end
		self:_cancelWindowTween()
		self._animToken = self._animToken + 1
		local token = self._animToken
		local wasHidden = (not self._target.Visible) or (forceFromBottom == true)
		self._openState = true
		self._animating = true

		if wasHidden then
			self._target.Position = self:_getOffscreenPosition()
			self._target.Visible = true
		end

		local tw = playTween(self._target, Theme.WindowOpenDuration, {
			Position = self._openPos,
		})
		self._windowTween = tw

		if tw then
			local conn: RBXScriptConnection
			conn = tw.Completed:Connect(function(state: Enum.PlaybackState)
				if conn.Connected then
					conn:Disconnect()
				end
				if self._destroyed or self._animToken ~= token then
					return
				end
				if state == Enum.PlaybackState.Completed then
					self._target.Position = self._openPos
					self._animating = false
					self._windowTween = nil
				end
			end)
			table.insert(self._connections, conn)
			task.delay(Theme.WindowOpenDuration + 0.1, function()
				if not self._destroyed and self._animToken == token and self._animating and self._openState then
					self._target.Position = self._openPos
					self._animating = false
					self._windowTween = nil
				end
			end)
		else
			self._target.Position = self._openPos
			self._animating = false
		end

		if self._onChanged then
			safeCall(self._onChanged, true)
		end
	end

	function ShortcutController:Hide()
		if self._destroyed or not self._target then
			return
		end
		if UserInputService then
			local focused = UserInputService:GetFocusedTextBox()
			if focused then
				pcall(function()
					focused:ReleaseFocus()
				end)
			end
		end
		if self._onBeforeHide then
			safeCall(self._onBeforeHide)
		end
		self:SyncOpenPosition()
		self:_cancelWindowTween()
		self._animToken = self._animToken + 1
		local token = self._animToken
		self._openState = false
		self._animating = true

		local closePos = self:_getOffscreenPosition()
		local tw = playTween(self._target, Theme.WindowCloseDuration, {
			Position = closePos,
		})
		self._windowTween = tw

		if tw then
			local conn: RBXScriptConnection
			conn = tw.Completed:Connect(function(state: Enum.PlaybackState)
				if conn.Connected then
					conn:Disconnect()
				end
				if self._destroyed or self._animToken ~= token then
					return
				end
				if state == Enum.PlaybackState.Completed and not self._openState then
					self._target.Visible = false
					self._animating = false
					self._windowTween = nil
				end
			end)
			table.insert(self._connections, conn)
			task.delay(Theme.WindowCloseDuration + 0.1, function()
				if not self._destroyed and self._animToken == token and self._animating and not self._openState then
					self._target.Visible = false
					self._animating = false
					self._windowTween = nil
				end
			end)
		else
			self._target.Visible = false
			self._animating = false
		end

		if self._onChanged then
			safeCall(self._onChanged, false)
		end
	end

	function ShortcutController:Toggle()
		if self:IsVisible() then
			self:Hide()
		else
			self:Show()
		end
	end

	function ShortcutController:SetKey(keyCode: Enum.KeyCode)
		if self._destroyed then
			return
		end
		if typeof(keyCode) ~= "EnumItem" or keyCode.EnumType ~= Enum.KeyCode then
			warn("[Nocturn] SetKey expects an Enum.KeyCode")
			return
		end
		self._key = keyCode
		if self._onChanged then
			safeCall(self._onChanged, self:IsVisible())
		end
	end

	function ShortcutController:GetKey(): Enum.KeyCode
		return self._key
	end

	function ShortcutController:Destroy()
		if self._destroyed then
			return
		end
		self._destroyed = true
		self:_cancelWindowTween()
		for _, conn in ipairs(self._connections) do
			if conn.Connected then
				conn:Disconnect()
			end
		end
		clearArray(self._connections)
	end

	Context.ShortcutController = ShortcutController
	return ShortcutController
end
