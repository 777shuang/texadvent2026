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
local get_repo
get_repo = function()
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
local get_latest_commit_hash
get_latest_commit_hash = function(path)
	local ok, out, err = pandoc.system.command("git", {
		"log",
		"-1",
		"--format=%H",
		"--",
		path
	})
	if not out or string.match(out, "^%s*$") then
		return ""
	else
		return string.match(out, "^%s*(.-)%s*$")
	end
end
local repo = get_repo()
Image = function(el)
	el.attr = pandoc.Attr()
	local hash = get_latest_commit_hash(el.src)
	if repo ~= "" and hash ~= "" then
		el.src = "https://raw.githubusercontent.com/" .. tostring(repo) .. "/" .. tostring(hash) .. "/" .. tostring(el.src)
	end
	return el
end
