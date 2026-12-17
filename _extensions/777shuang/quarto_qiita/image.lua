local get_upstream
get_upstream = function()
	local ok, out, err = pandoc.system.command("git", {
		"rev-parse",
		"--abbrev-ref",
		"--symbolic-full-name",
		"@{upstream}"
	})
	if not out or string.match(out, "^%s*$") then
		return ""
	else
		return string.match(out, "^[^/]*")
	end
end
local getRepo
getRepo = function()
	local remote = get_upstream()
	local ok, out, err = pandoc.system.command("git", {
		"remote",
		"get-url",
		remote
	})
	if not out or string.match(out, "^%s*$") then
		return "", ""
	end
	local url = string.match(out, "^%s*(.-)%s*$")
	local repo = string.match(url, "^https?://github%.com/([^%s?#]+)")
	if not repo then
		repo = string.match(url, "^git@github%.com:([^%s?#]+)")
	end
	if not repo then
		repo = string.match(url, "^ssh://git@github%.com/([^%s?#]+)")
	end
	if not repo then
		return "", ""
	end
	return string.gsub(repo, "%.git$", "")
end
local get_branch
get_branch = function()
	local ok, out, err = pandoc.system.command("git", {
		"branch",
		"--show-current"
	})
	if not out or string.match(out, "^%s*$") then
		return ""
	else
		return string.match(out, "^%s*(.-)%s*$")
	end
end
local repo = getRepo()
local branch = get_branch()
Image = function(el)
	el.attr = pandoc.Attr()
	if repo ~= "" and branch ~= "" then
		el.src = "https://raw.githubusercontent.com/" .. tostring(repo) .. "/" .. tostring(branch) .. "/" .. tostring(el.src)
	end
	return el
end
