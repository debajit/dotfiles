--- @sync entry

return {
	entry = function()
		local pref = cx.active.pref
		local reverse = pref.sort_by == "alphabetical" and not pref.sort_reverse
		ya.emit("sort", { "alphabetical", reverse = reverse })
	end,
}
