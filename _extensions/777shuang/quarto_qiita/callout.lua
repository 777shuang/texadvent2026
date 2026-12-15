local _anon_func_0 = function(el)
	if el.collapse == "true" then
		return "<details>"
	else
		return "<details open>"
	end
end
Callout = function(el)
	local callout_types = {
		none = "info",
		note = "info",
		important = "info",
		tip = "info",
		warning = "warn",
		caution = "alert"
	}
	local callout_qiita = callout_types[el.type]
	if callout_qiita then
		local content = el.content
		if pandoc.utils.type(content) == "Block" then
			content = {
				content
			}
		end
		local before_blocks = {
			pandoc.RawBlock("markdown", ":::note " .. tostring(callout_qiita))
		}
		local after_blocks = {
			pandoc.RawBlock("markdown", ":::")
		}
		if el.collapse ~= nil then
			do
				local _tab_0 = { }
				local _idx_0 = 1
				for _key_0, _value_0 in pairs(before_blocks) do
					if _idx_0 == _key_0 then
						_tab_0[#_tab_0 + 1] = _value_0
						_idx_0 = _idx_0 + 1
					else
						_tab_0[_key_0] = _value_0
					end
				end
				_tab_0[#_tab_0 + 1] = pandoc.RawBlock("html", _anon_func_0(el))
				_tab_0[#_tab_0 + 1] = pandoc.RawBlock("html", "<summary>")
				_tab_0[#_tab_0 + 1] = el.title
				_tab_0[#_tab_0 + 1] = pandoc.RawBlock("html", "</summary>\n\n")
				before_blocks = _tab_0
			end
			local _tab_0 = {
				pandoc.RawBlock("html", "</details>")
			}
			local _idx_0 = 1
			for _key_0, _value_0 in pairs(after_blocks) do
				if _idx_0 == _key_0 then
					_tab_0[#_tab_0 + 1] = _value_0
					_idx_0 = _idx_0 + 1
				else
					_tab_0[_key_0] = _value_0
				end
			end
			after_blocks = _tab_0
		elseif el.title ~= nil then
			local _tab_0 = { }
			local _idx_0 = 1
			for _key_0, _value_0 in pairs(before_blocks) do
				if _idx_0 == _key_0 then
					_tab_0[#_tab_0 + 1] = _value_0
					_idx_0 = _idx_0 + 1
				else
					_tab_0[_key_0] = _value_0
				end
			end
			_tab_0[#_tab_0 + 1] = el.title
			before_blocks = _tab_0
		end
		local blocks
		do
			local _tab_0 = { }
			local _idx_0 = 1
			for _key_0, _value_0 in pairs(before_blocks) do
				if _idx_0 == _key_0 then
					_tab_0[#_tab_0 + 1] = _value_0
					_idx_0 = _idx_0 + 1
				else
					_tab_0[_key_0] = _value_0
				end
			end
			local _idx_1 = 1
			for _key_0, _value_0 in pairs(content) do
				if _idx_1 == _key_0 then
					_tab_0[#_tab_0 + 1] = _value_0
					_idx_1 = _idx_1 + 1
				else
					_tab_0[_key_0] = _value_0
				end
			end
			local _idx_2 = 1
			for _key_0, _value_0 in pairs(after_blocks) do
				if _idx_2 == _key_0 then
					_tab_0[#_tab_0 + 1] = _value_0
					_idx_2 = _idx_2 + 1
				else
					_tab_0[_key_0] = _value_0
				end
			end
			blocks = _tab_0
		end
		return blocks
	end
	return el
end
