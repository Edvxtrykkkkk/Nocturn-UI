-- Nocturn UI | UI Navigator Module
return function(Context: { [string]: any })
	local Theme = Context.Theme
	local Utilities = Context.Utilities

	local playTween = Utilities.PlayTween
	local safeCall = Utilities.SafeCall
	local clearArray = Utilities.ClearArray
	local clearDict = Utilities.ClearDict

	local Navigator = {}
	Navigator.__index = Navigator

	function Navigator.new(config: { [string]: any })
		if type(config) ~= "table" or typeof(config.Home) ~= "Instance" or typeof(config.Content) ~= "Instance" then
			warn("[Nocturn] Navigator requires valid Home and Content frames")
			return nil
		end

		local self = setmetatable({}, Navigator)
		self._home = config.Home
		self._content = config.Content
		self._title = config.Title
		self._backBtn = config.BackButton
		self._scrolling = config.Scrolling
		self._onPageChanged = config.OnPageChanged
		self._pages = {}
		self._history = { "Home" }
		self._forwardStack = {}
		self._currentPage = "Home"
		self._transitioning = false
		self._transitionToken = 0
		self._activeTweens = {}
		self._connections = {}
		self._destroyed = false

		self._home.Visible = true
		self._home.Position = UDim2.fromOffset(0, Theme.TrackHeight)
		self._content.Visible = false
		self._content.Position = UDim2.fromOffset(0, Theme.TrackHeight)
		self._backBtn.Visible = false

		table.insert(self._connections, self._backBtn.MouseButton1Click:Connect(function()
			self:Back()
		end))

		return self
	end

	function Navigator:_clearTweens()
		for _, tw in ipairs(self._activeTweens) do
			pcall(function()
				tw:Cancel()
			end)
		end
		clearArray(self._activeTweens)
	end

	function Navigator:_applyPageImmediate(pageName: string)
		if pageName == "Home" then
			self._home.Position = UDim2.fromOffset(0, Theme.TrackHeight)
			self._home.Visible = true
			self._content.Position = UDim2.fromOffset(0, Theme.TrackHeight)
			self._content.Visible = false
			self._backBtn.Visible = false
			for _, entry in pairs(self._pages) do
				entry.Container.Visible = false
			end
		else
			local target = self._pages[pageName]
			if not target then
				return
			end
			for name, entry in pairs(self._pages) do
				entry.Container.Visible = (name == pageName)
			end
			self._title.Text = target.Title
			if self._scrolling then
				self._scrolling.CanvasPosition = Vector2.new(0, 0)
			end
			self._home.Position = UDim2.fromOffset(0, Theme.TrackHeight)
			self._home.Visible = false
			self._content.Position = UDim2.fromOffset(0, Theme.TrackHeight)
			self._content.Visible = true
			self._backBtn.Visible = true
		end
	end

	function Navigator:_notifyPageChanged(pageName: string)
		if self._onPageChanged then
			safeCall(self._onPageChanged, pageName)
		end
	end

	function Navigator:_transition(fromPage: string, toPage: string, direction: string)
		self._transitioning = true
		self._transitionToken = self._transitionToken + 1
		local token = self._transitionToken
		self._currentPage = toPage
		self:_clearTweens()

		local width = Theme.WindowWidth
		local topY = Theme.TrackHeight
		local isForward = (direction == "forward")

		local safetyDelay = Theme.NavHomeDuration + 0.1
		if fromPage ~= "Home" and toPage ~= "Home" then
			safetyDelay = (Theme.NavTabDuration * 2) + 0.1
		end

		task.delay(safetyDelay, function()
			if self._destroyed or self._transitionToken ~= token or not self._transitioning then
				return
			end
			self:_clearTweens()
			self:_applyPageImmediate(toPage)
			self._transitioning = false
		end)

		if fromPage == "Home" and toPage ~= "Home" then
			local target = self._pages[toPage]
			if not target then
				self._transitioning = false
				return
			end
			for name, entry in pairs(self._pages) do
				entry.Container.Visible = (name == toPage)
			end
			self._title.Text = target.Title
			if self._scrolling then
				self._scrolling.CanvasPosition = Vector2.new(0, 0)
			end
			self._backBtn.Visible = true
			self._home.Visible = true
			self._home.Position = UDim2.fromOffset(0, topY)
			self._content.Position = UDim2.fromOffset(width, topY)
			self._content.Visible = true

			self:_notifyPageChanged(toPage)

			playTween(self._home, Theme.NavHomeDuration, {
				Position = UDim2.fromOffset(-width, topY),
			}, self._activeTweens)
			local inTween = playTween(self._content, Theme.NavHomeDuration, {
				Position = UDim2.fromOffset(0, topY),
			}, self._activeTweens)

			if inTween then
				local doneConn: RBXScriptConnection
				doneConn = inTween.Completed:Connect(function(state: Enum.PlaybackState)
					if doneConn.Connected then
						doneConn:Disconnect()
					end
					if self._destroyed or self._transitionToken ~= token then
						return
					end
					if state == Enum.PlaybackState.Completed then
						self._home.Visible = false
						self._home.Position = UDim2.fromOffset(0, topY)
						self._transitioning = false
					end
				end)
				table.insert(self._connections, doneConn)
			else
				self:_applyPageImmediate(toPage)
				self._transitioning = false
			end
		elseif fromPage ~= "Home" and toPage == "Home" then
			self._home.Position = UDim2.fromOffset(-width, topY)
			self._home.Visible = true
			self._content.Visible = true
			self._content.Position = UDim2.fromOffset(0, topY)

			self:_notifyPageChanged("Home")

			playTween(self._content, Theme.NavHomeDuration, {
				Position = UDim2.fromOffset(width, topY),
			}, self._activeTweens)
			local inTween = playTween(self._home, Theme.NavHomeDuration, {
				Position = UDim2.fromOffset(0, topY),
			}, self._activeTweens)

			if inTween then
				local doneConn: RBXScriptConnection
				doneConn = inTween.Completed:Connect(function(state: Enum.PlaybackState)
					if doneConn.Connected then
						doneConn:Disconnect()
					end
					if self._destroyed or self._transitionToken ~= token then
						return
					end
					if state == Enum.PlaybackState.Completed then
						self._content.Visible = false
						self._content.Position = UDim2.fromOffset(0, topY)
						self._backBtn.Visible = false
						for _, entry in pairs(self._pages) do
							entry.Container.Visible = false
						end
						self._transitioning = false
					end
				end)
				table.insert(self._connections, doneConn)
			else
				self:_applyPageImmediate("Home")
				self._transitioning = false
			end
		else
			local target = self._pages[toPage]
			if not target then
				self._transitioning = false
				return
			end
			local outX = width
			local inStartX = -width
			if isForward then
				outX = -width
				inStartX = width
			end

			self._content.Visible = true
			self._content.Position = UDim2.fromOffset(0, topY)

			local outTween = playTween(self._content, Theme.NavTabDuration, {
				Position = UDim2.fromOffset(outX, topY),
			}, self._activeTweens)

			if outTween then
				local outConn: RBXScriptConnection
				outConn = outTween.Completed:Connect(function(outState: Enum.PlaybackState)
					if outConn.Connected then
						outConn:Disconnect()
					end
					if self._destroyed or self._transitionToken ~= token or outState ~= Enum.PlaybackState.Completed then
						return
					end

					for name, entry in pairs(self._pages) do
						entry.Container.Visible = (name == toPage)
					end
					self._title.Text = target.Title
					self._backBtn.Visible = true
					if self._scrolling then
						self._scrolling.CanvasPosition = Vector2.new(0, 0)
					end
					self:_notifyPageChanged(toPage)

					self._content.Position = UDim2.fromOffset(inStartX, topY)
					local inTween = playTween(self._content, Theme.NavTabDuration, {
						Position = UDim2.fromOffset(0, topY),
					}, self._activeTweens)

					if inTween then
						local inConn: RBXScriptConnection
						inConn = inTween.Completed:Connect(function(inState: Enum.PlaybackState)
							if inConn.Connected then
								inConn:Disconnect()
							end
							if self._destroyed or self._transitionToken ~= token then
								return
							end
							if inState == Enum.PlaybackState.Completed then
								self._transitioning = false
							end
						end)
						table.insert(self._connections, inConn)
					else
						self:_applyPageImmediate(toPage)
						self._transitioning = false
					end
				end)
				table.insert(self._connections, outConn)
			else
				self:_applyPageImmediate(toPage)
				self:_notifyPageChanged(toPage)
				self._transitioning = false
			end
		end
	end

	function Navigator:Register(name: string, pageConfig: { [string]: any })
		if type(name) ~= "string" or name == "" then
			warn("[Nocturn] Navigator:Register invalid page name")
			return
		end
		if type(pageConfig) ~= "table" or typeof(pageConfig.Container) ~= "Instance" then
			warn("[Nocturn] Navigator:Register invalid Container for " .. name)
			return
		end
		pageConfig.Container.Visible = false
		self._pages[name] = {
			Name = name,
			Container = pageConfig.Container,
			Title = pageConfig.Title or name,
		}
	end

	function Navigator:Navigate(name: string)
		if self._destroyed or self._transitioning then
			return
		end
		if type(name) ~= "string" or (name ~= "Home" and not self._pages[name]) then
			warn("[Nocturn] Page tidak ditemukan: " .. tostring(name))
			return
		end
		if name == self._currentPage then
			return
		end
		local prev = self._currentPage
		table.insert(self._history, name)
		clearArray(self._forwardStack)
		self:_transition(prev, name, "forward")
	end

	function Navigator:Back()
		if self._destroyed or self._transitioning then
			return
		end
		if #self._history <= 1 then
			return
		end
		local current = table.remove(self._history) :: string
		table.insert(self._forwardStack, current)
		local target = self._history[#self._history]
		self:_transition(current, target, "backward")
	end

	function Navigator:Forward()
		if self._destroyed or self._transitioning then
			return
		end
		if #self._forwardStack == 0 then
			return
		end
		local current = self._currentPage
		local target = table.remove(self._forwardStack) :: string
		table.insert(self._history, target)
		self:_transition(current, target, "forward")
	end

	function Navigator:CanGoBack(): boolean
		return #self._history > 1
	end

	function Navigator:CanGoForward(): boolean
		return #self._forwardStack > 0
	end

	function Navigator:GetCurrent(): string
		return self._currentPage
	end

	function Navigator:CancelTransition()
		if self._destroyed then
			return
		end
		if self._transitioning then
			self._transitionToken = self._transitionToken + 1
			self:_clearTweens()
			self:_applyPageImmediate(self._currentPage)
			self._transitioning = false
		end
	end

	function Navigator:Destroy()
		if self._destroyed then
			return
		end
		self._destroyed = true
		self:_clearTweens()
		for _, conn in ipairs(self._connections) do
			if conn.Connected then
				conn:Disconnect()
			end
		end
		clearArray(self._connections)
		clearDict(self._pages)
		clearArray(self._history)
		clearArray(self._forwardStack)
	end

	Context.Navigator = Navigator
	return Navigator
end
