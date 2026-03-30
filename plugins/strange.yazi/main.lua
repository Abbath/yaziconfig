local get_selected_paths = ya.sync(function(state)
	local result = {}
	if cx and cx.active and cx.active.selected then
		for _, url in pairs(cx.active.selected) do
			result[#result + 1] = url
		end
	end
	return result
	-- return { cx.active.current.hovered }
end)
return {
	entry = function(self, job)
		local mode = job.args.mode
		local cwd = fs.cwd()
		local files, err = fs.read_dir(cwd, {})
		local nums = {}
		for _, file in pairs(files) do
			local cha, err = fs.cha(file.url)
			if err ~= nil then
				goto continue
			end
			if mode == "dir" and not cha.is_dir then
				goto continue
			end
			if mode == "file" and cha.is_dir then
				goto continue
			end
			if mode == "dir" then
				local s, e = string.find(file.name, "^%[%d+%]")
				if s ~= nil and e ~= nil then
					local n = tonumber(string.sub(file.name, s + 1, e - 1))
					table.insert(nums, n)
				end
			else
				local s, e = string.find(file.name, "^%d+_")
				ya.dbg({ s, e })
				if s ~= nil and e ~= nil then
					local n = tonumber(string.sub(file.name, s, e - 1))
					table.insert(nums, n)
				end
			end
			::continue::
		end
		table.sort(nums)
		local max = nums[#nums] or 0
		local selected = get_selected_paths()
		local Val = ""
		local event = nil
		if #selected == 1 then
			Val = selected[1].path.name
		else
			Val, event = ya.input({
				pos = { "center", w = 50 },
				title = "Enter name:",
			})
		end
		if #selected == 1 then
			local cha, _ = fs.cha(selected[1])
			local ok, err =
				fs.rename(selected[1], Url(string.format(cha.is_dir and "%s/[%d] %s" or "%s/%d_%s", cwd, max + 1, Val)))
		elseif event == 1 then
			if mode == "dir" then
				local ok, err = fs.create("dir", Url(string.format("%s/[%d] %s", cwd, max + 1, Val)))
			else
				local ok, err = fs.write(Url(string.format("%s/%d_%s", cwd, max + 1, Val)), "")
			end
		end
		-- ya.notify({
		-- 	title = "What...",
		-- 	content = "...the fuck?",
		-- 	timeout = 5,
		-- })
	end,
}
